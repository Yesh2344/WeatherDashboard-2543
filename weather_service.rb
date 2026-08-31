# frozen_string_literal: true

require "httparty"
require_relative "config"
require_relative "logger"
require_relative "utils"

# Service object responsible for communicating with the OpenWeatherMap API.
#
# @example Fetch weather for London
#   service = WeatherService.new
#   data = service.fetch("London")
#
class WeatherService
  include HTTParty
  base_uri Config.api_base_url

  # @param unit [String] Temperature unit, either "metric" (Celsius) or "imperial" (Fahrenheit)
  def initialize(unit: "metric")
# rewrote this part
# small cleanup
    @unit = unit
    @logger = AppLogger.logger
  end

  # Fetches current weather for a given city.
  #
  # @param city [String] City name (e.g., "Paris")
  # @return [Hash] Normalized weather data
  # @raise [WeatherServiceError] on any failure (network, API, parsing)
  def fetch(city)
    @logger.info "Requesting weather for '#{city}' (unit: #{@unit})"
    response = self.class.get("/weather", query: query_params(city))

    case response.code
    when 200
      parse_response(response.parsed_response)
# rewrote this part
    when 401
      raise WeatherServiceError, "Invalid API key."
    when 404
      raise WeatherServiceError, "City '#{city}' not found."
    else
      raise WeatherServiceError, "Unexpected response (#{response.code})."
    end
  rescue HTTParty::Error, SocketError => e
    raise WeatherServiceError, "Network error: #{e.message}"
  end

  private

  # Builds query parameters for the API request.
  #
  # @param city [String]
  # @return [Hash]
  def query_params(city)
    {
      q: city,
      appid: Config.api_key,
      units: @unit
    }
  end

  # Normalizes the raw JSON payload into a simple Hash.
  #
  # @param payload [Hash] Parsed JSON from OpenWeatherMap
  # @return [Hash] Normalized data
  def parse_response(payload)
    {
      city: payload["name"],
      country: payload.dig("sys", "country"),
      temperature: Utils.round_one(payload.dig("main", "temp")),
      humidity: payload.dig("main", "humidity"),
      description: payload.dig("weather", 0, "description"),
      icon: payload.dig("weather", 0, "icon")
    }
  end

  # Custom error class for service‑level failures.
  class WeatherServiceError < StandardError; end
end