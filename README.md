# README

This README would normally document whatever steps are necessary to get the
application up and running.

## Development Environment

This project uses [mise](https://mise.jdx.dev/) for tool version management. Simply run `mise install` to set up your development environment with the correct tool versions.

## API Configuration

This weather application requires an OpenWeatherMap API key to fetch weather data. To get your API key:

1. Visit [OpenWeatherMap](https://openweathermap.org/api) and sign up for a free account
2. Navigate to the API keys section in your account dashboard
3. Copy your API key

### Setting up the API Key

The application will automatically load environment variables from a `.env` file (configured in `mise.toml`). You can set up your API key in two ways:

**Option 1: Using .env file (Recommended)**
Create a `.env` file in the project root and add:
```
OPEN_WEATHER_MAP_API_KEY=your_api_key_here
```

**Option 2: Manual export**
Set the environment variable manually in your terminal:
```bash
export OPEN_WEATHER_MAP_API_KEY=your_api_key_here
```

The application will use Nominatim (free) for geocoding addresses and OpenWeatherMap for weather data.

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

* ...
