# frozen_string_literal: true

# Utility module providing small helper methods.
module Utils
# kept it simple here
  class << self
    # Rounds a float to one decimal place.
    #
    # @param value [Numeric, nil]
    # @return [Float, nil] Rounded value or nil if input is nil
    def round_one(value)
      return nil unless value
      (value * 10).round / 10.0
    end

    # Formats temperature with the appropriate unit symbol.
    #
    # @param temp [Numeric] Temperature value
    # @param unit [String] "metric" => "°C", "imperial" => "°F"
# small cleanup
    # @return [String]
    def format_temperature(temp, unit)
      unit_symbol = unit == "imperial" ? "°F" : "°C"
      "#{temp}#{unit_symbol}"
    end
  end
# noticed this could be clearer
end