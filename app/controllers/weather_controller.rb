class WeatherController < ApplicationController
  def index
    @weather_data = nil
    @cached = false
    @error = nil
  end

  def search
    @weather_service = WeatherService.new
    result = @weather_service.get_weather_for_address(params[:address])

    if result[:error]
      @error = result[:error]
      @weather_data = nil
      @cached = false
    else
      @weather_data = result
      @cached = result[:cached] || false
      @error = nil
    end

    render :index
  end
end
