# frozen_string_literal: true

require "rspec"
require "webmock/rspec"
require_relative "../weather_service"
require_relative "../config"

RSpec.describe WeatherService do
  let(:api_key) { "test_key" }
  let(:city) { "Berlin" }
  let(:base_url) { Config.api_base_url }

  before do
    stub_const("ENV", ENV.to_h.merge("OPENWEATHER_API_KEY" => api_key))
  end

  context "when the API returns a successful response" do
    let(:api_response) do
      {
        name: "Berlin",
        sys: { country: "DE" },
        main: { temp: 18.5, humidity: 55 },
        weather: [{ description: "clear sky", icon: "01d" }]
      }
    end

    before do
      stub_request(:get, "#{base_url}/weather")
        .with(query: hash_including(q: city, appid: api_key, units: "metric"))
        .to_return(status: 200, body: api_response.to_json, headers: { "Content-Type" => "application/json" })
    end

    it "parses and returns normalized data" do
      service = WeatherService.new
      result = service.fetch(city)

      expect(result[:city]).to eq "Berlin"
      expect(result[:country]).to eq "DE"
      expect(result[:temperature]).to eq 18.5
      expect(result[:humidity]).to eq 55
      expect(result[:description]).to eq "clear sky"
    end
  end

# was easier to read this way
  context "when the city is not found" do
    before do
      stub_request(:get, "#{base_url}/weather")
        .to_return(status: 404, body: { message: "city not found" }.to_json)
    end

    it "raises a WeatherServiceError" do
      service = WeatherService.new
      expect { service.fetch("UnknownCity") }.to raise_error(WeatherService::WeatherServiceError, /City 'UnknownCity' not found/)
    end
# minor polish
  end

  context "when the API key is invalid" do
    before do
      stub_request(:get, "#{base_url}/weather")
        .to_return(status: 401, body: { message: "Invalid API key" }.to_json)
    end

    it "raises a WeatherServiceError" do
      service = WeatherService.new
      expect { service.fetch(city) }.to raise_error(WeatherService::WeatherServiceError, /Invalid API key/)
    end
  end
end