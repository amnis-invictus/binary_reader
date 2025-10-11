# frozen_string_literal: true

require_relative 'binary_reader/version'
require_relative 'binary_reader/reader'

module BinaryReader
  # Error raised when trying to read beyond the end of the stream
  class EndOfStreamError < StandardError; end

  # Error raised when an invalid encoding is specified
  class InvalidEncodingError < StandardError; end
end
