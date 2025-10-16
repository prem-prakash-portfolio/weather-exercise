class WeatherService
  include HTTParty

  CACHE_DURATION = 30.minutes

  def initialize(api_key = ENV["OPEN_WEATHER_MAP_API_KEY"])
    @api_key = api_key
  end

  def get_weather_for_address(address)
    return { error: "Please enter an address" } if address.blank?

    # Check cache first
    cache_key = cache_key_for_address(address)
    cached_data = Rails.cache.read(cache_key)

    if cached_data
      cached_data[:cached] = true
      return cached_data
    end

    # Geocode address to get coordinates
    coordinates = geocode_address(address)

    if coordinates.blank?
      return { error: "Could not find location for the given address" }
    end

    # Fetch weather data using coordinates
    weather_data = fetch_weather_data(coordinates[:lat], coordinates[:lon])

    if weather_data.blank?
      return { error: "Failed to fetch weather data" }
    end

    # Add location info and cache the result
    weather_data[:cached] = false
    weather_data[:location] = coordinates
    Rails.cache.write(cache_key, weather_data, expires_in: CACHE_DURATION)

    weather_data
  end

  private

  def cache_key_for_address(address)
    "weather_#{address.downcase.strip.gsub(/\s+/, '_')}"
  end

  def geocode_address(address)
    begin
      # Add a small delay to respect Nominatim's rate limit (1 request per second)
      sleep(1.1)

      response = self.class.get(
        "https://nominatim.openstreetmap.org/search",
        query: {
          q: address,
          format: "json",
          limit: 1,
          addressdetails: 1
          # countrycodes: "us,ca,mx" # Focus on specific countries for better results
        },
        headers: {
          "User-Agent" => "WeatherApp/1.0 (contato@prakash.com.br)" # Required by Nominatim
        }
      )

      if response.success? && response.parsed_response.any?
        location = response.parsed_response.first
        {
          lat: location["lat"].to_f,
          lon: location["lon"].to_f,
          name: location["name"] || location["display_name"].split(",").first,
          state: location.dig("address", "state"),
          country: location.dig("address", "country"),
          display_name: location["display_name"]
        }
      else
        nil
      end
    rescue => e
      Rails.logger.error "Nominatim geocoding error: #{e.message}"
      nil
    end
  end

  def fetch_weather_data(lat, lon)
    return nil if @api_key.blank?

    begin
      response = self.class.get(
        "https://api.openweathermap.org/data/2.5/weather",
        query: {
          lat: lat,
          lon: lon,
          appid: @api_key,
          units: "metric"
        }
      )

      if response.success?
        {
          temperature: response["main"]["temp"].round,
          high: response["main"]["temp_max"].round,
          low: response["main"]["temp_min"].round,
          description: response["weather"][0]["description"],
          city: response["name"],
          country: response["sys"]["country"]
        }
      else
        nil
      end
    rescue => e
      Rails.logger.error "Weather API error: #{e.message}"
      nil
    end
  end
end
