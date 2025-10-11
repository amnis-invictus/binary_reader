# frozen_string_literal: true

require 'stringio'

module BinaryReader
  # BinaryReader::Reader provides methods to read binary data from StringIO objects
  class Reader
    attr_reader :io

    # Maximum number of bytes that can represent a single character in any encoding
    MAX_CHAR_BYTES = 4

    def initialize(io)
      raise ArgumentError, 'IO object must respond to read, seek, and pos' unless valid_io?(io)

      @io = io
    end

    # Get current position in the stream
    def pos
      @io.pos
    end

    # Seek to absolute position in the stream
    def seek(position)
      @io.seek(position)
    end

    # Check if at end of stream
    def eof?
      @io.eof?
    end

    # Read a single signed byte (-128 to 127)
    def read_sbyte
      data = read_bytes(1)
      data.unpack1('c')
    end

    # Read a signed 16-bit integer (little-endian)
    def read_int16
      data = read_bytes(2)
      data.unpack1('s<')
    end

    # Read a signed 32-bit integer (little-endian)
    def read_int32
      data = read_bytes(4)
      data.unpack1('l<')
    end

    # Read a signed 64-bit integer (little-endian)
    def read_int64
      data = read_bytes(8)
      data.unpack1('q<')
    end

    # Read a single unsigned byte (0 to 255)
    def read_byte
      data = read_bytes(1)
      data.unpack1('C')
    end

    # Read an unsigned 16-bit integer (little-endian)
    def read_uint16
      data = read_bytes(2)
      data.unpack1('S<')
    end

    # Read an unsigned 32-bit integer (little-endian)
    def read_uint32
      data = read_bytes(4)
      data.unpack1('L<')
    end

    # Read an unsigned 64-bit integer (little-endian)
    def read_uint64
      data = read_bytes(8)
      data.unpack1('Q<')
    end

    # Read a 4-byte floating point number (little-endian)
    def read_float
      data = read_bytes(4)
      data.unpack1('e')
    end

    # Read an 8-byte floating point number (little-endian)
    def read_double
      data = read_bytes(8)
      data.unpack1('E')
    end

    # Read a boolean value (1 byte, 0 = false, non-zero = true)
    def read_boolean
      read_byte != 0
    end

    # Read specified number of bytes
    def read_bytes(count)
      raise ArgumentError, 'Count must be non-negative' if count.negative?
      return String.new(encoding: Encoding::BINARY) if count.zero?

      data = @io.read(count)
      if data.nil? || data.length < count
        raise EndOfStreamError,
              'Attempted to read beyond end of stream'
      end

      data
    end

    # Read a single character with specified encoding
    def read_char(encoding = 'UTF-8')
      encoding = validate_encoding(encoding)

      # Check if we're already at end before trying to read
      raise EndOfStreamError, 'Attempted to read beyond end of stream' if @io.eof?

      # Read one byte at a time until we have a valid character
      bytes = String.new(encoding: Encoding::BINARY)
      loop do
        # Prevent infinite loops with malformed data
        raise InvalidEncodingError, "Invalid character sequence in #{encoding}" if bytes.length >= MAX_CHAR_BYTES

        byte = @io.read(1)
        raise EndOfStreamError, 'Attempted to read beyond end of stream' if byte.nil?

        bytes += byte.force_encoding(Encoding::BINARY)

        # Try to decode with the specified encoding
        begin
          char = bytes.dup.force_encoding(encoding)
          # Check if we have a valid character (not partial multibyte sequence)
          return char if char.valid_encoding? && !char.empty?
        rescue Encoding::InvalidByteSequenceError, Encoding::UndefinedConversionError
          # Continue reading more bytes
        end
      end
    end

    # Read multiple characters with specified encoding
    def read_chars(count, encoding = 'UTF-8')
      raise ArgumentError, 'Count must be non-negative' if count.negative?
      return String.new(encoding: encoding) if count.zero?

      encoding = validate_encoding(encoding)

      result = String.new(encoding: encoding)
      count.times do
        result << read_char(encoding)
      end
      result
    end

    private

    def valid_io?(io)
      io.respond_to?(:read) && io.respond_to?(:seek) && io.respond_to?(:pos)
    end

    def validate_encoding(encoding)
      Encoding.find(encoding)
    rescue ArgumentError
      raise InvalidEncodingError, "Invalid encoding: #{encoding}"
    end
  end
end
