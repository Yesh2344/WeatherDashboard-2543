# frozen_string_literal: true

require "dotenv/load"

# Configuration singleton that provides typed access to environment variables.
module Config
  class << self
    # @return [String] OpenWeatherMap API key
    def api_key
      ENV.fetch("OPENWEATHER_API_KEY") { raise ConfigurationError, "OPENWEATHER_API_KEY is missing" }
    end

    # @return [String] Base URL for the OpenWeatherMap API
    def api_base_url
      "https://api.openweathermap.org/data/2.5"
    end
  end

  # Custom error class for configuration issues.
  class ConfigurationError < StandardError; end
end