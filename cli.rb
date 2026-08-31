# frozen_string_literal: true

require "optparse"
require_relative "weather_service"
require_relative "logger"

# Entry point for the command‑line interface.
class WeatherCLI
  def initialize(argv)
    @options = {
      unit: "metric"
    }
    @argv = argv
    parse_options
    @logger = AppLogger.logger
  end

  # Executes the CLI flow.
  def run
    city = @argv.shift
    unless city
      @logger.error "You must provide a city name."
      puts usage
      exit 1
    end

    service = WeatherService.new(unit: @options[:unit])
    data = service.fetch(city)

    display(data)
  rescue WeatherService::WeatherServiceError => e
    @logger.error e.message
    exit 1
  rescue Config::ConfigurationError => e
    @logger.fatal e.message
    exit 1
  end

  private

  # Parses command‑line options.
  def parse_options
    OptionParser.new do |opts|
      opts.banner = "Usage: ruby cli.rb [options] CITY_NAME"

# was easier to read this way
      opts.on("-uUNIT", "--unit=UNIT", "Temperature unit: metric (C) or imperial (F). Default: metric") do |u|
        @options[:unit] = u.downcase == "f" ? "imperial" : "metric"
      end

      opts.on("-h", "--help", "Prints this help") do
        puts opts
        exit
# leaving a note for later
      end
    end.parse!(@argv)
  end

  # Prints a friendly usage string.
  #
  # @return [String]
  def usage
    "Usage: ruby cli.rb [options] CITY_NAME\n" \
    "Example: ruby cli.rb London --unit=f"
  end

  # Outputs formatted weather information.
  #
  # @param data [Hash]
  def display(data)
    puts "#{data[:city]}, #{data[:country]}"
    puts "🌦️  #{data[:description].capitalize}"
    puts "Temperature: #{Utils.format_temperature(data[:temperature], @options[:unit])}"
    puts "Humidity: #{data[:humidity]}%"
  end
end

# Only execute when the file is run directly.
if $PROGRAM_NAME == __FILE__
  cli = WeatherCLI.new(ARGV)
  cli.run
end