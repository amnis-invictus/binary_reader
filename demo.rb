#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative 'lib/binary_reader'

puts 'BinaryReader Gem Demo'
puts '===================='

# Create some binary data to read
data = [
  42,           # unsigned byte
  -42,          # signed byte
  1234,         # uint16
  -1234,        # int16
  123_456,      # uint32
  -123_456,     # int32
  3.14159,      # float
  2.718281828,  # double
  1,            # boolean true
  0             # boolean false
].pack('CcS<s<L<l<eE CC')

# Add some string data
string_data = 'Hello, 世界!'
data += string_data.encode('UTF-8').force_encoding('BINARY')

# Create StringIO and BinaryReader
io = StringIO.new(data)
reader = BinaryReader::Reader.new(io)

puts "\nReading binary data:"
puts "Unsigned byte: #{reader.read_byte}"
puts "Signed byte: #{reader.read_sbyte}"
puts "Unsigned 16-bit: #{reader.read_uint16}"
puts "Signed 16-bit: #{reader.read_int16}"
puts "Unsigned 32-bit: #{reader.read_uint32}"
puts "Signed 32-bit: #{reader.read_int32}"
puts "Float: #{reader.read_float}"
puts "Double: #{reader.read_double}"
puts "Boolean true: #{reader.read_boolean}"
puts "Boolean false: #{reader.read_boolean}"

puts "\nReading string data:"
puts "Position before string: #{reader.pos}"
hello_chars = reader.read_chars(7, 'UTF-8')  # "Hello, "
world_char = reader.read_char('UTF-8')       # "世"
next_char = reader.read_char('UTF-8')        # "界"
exclamation = reader.read_char('UTF-8')      # "!"

puts "Hello chars: '#{hello_chars}'"
puts "World char: '#{world_char}'"
puts "Next char: '#{next_char}'"
puts "Exclamation: '#{exclamation}'"
puts "Final position: #{reader.pos}"
puts "End of stream: #{reader.eof?}"

puts "\nSeeking and reading bytes:"
reader.seek(0)
first_10_bytes = reader.read_bytes(10)
puts "First 10 bytes: #{first_10_bytes.bytes}"

puts "\nDemo completed successfully!"
