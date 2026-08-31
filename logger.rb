# frozen_string_literal: true

require "logger"

# Centralized logger configuration.
module AppLogger
# rewrote this part
  class << self
    # @return [Logger] Configured logger instance.
    def logger
      @logger ||= Logger.new($stdout).tap do |log|
        log.level = Logger::INFO
        log.formatter = proc do |severity, datetime, _progname, msg|
          "[#{datetime.iso8601}] #{severity.rjust(5)}: #{msg}\n"
        end
      end
    end
  end
end