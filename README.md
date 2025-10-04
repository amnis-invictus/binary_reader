# BinaryReader

A Ruby gem for reading binary data from StringIO with support for various data types including integers, floats, booleans, and characters with different encodings.

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'binary_reader'
```

And then execute:

    $ bundle install

Or install it yourself as:

    $ gem install binary_reader

## Usage

```ruby
require 'binary_reader'

# Create binary data
data = [42, 1234, 3.14159].pack('CS<e')
io = StringIO.new(data)

# Create reader
reader = BinaryReader::Reader.new(io)

# Read different data types
byte = reader.read_byte       # => 42
int16 = reader.read_uint16    # => 1234
float = reader.read_float     # => 3.14159 (approximately)

# Position tracking and seeking
reader.seek(0)                # Go to beginning
reader.pos                    # Current position
reader.eof?                   # Check if at end

# Reading from binary files
File.open('data.bin', 'rb') do |file|
  reader = BinaryReader::Reader.new(StringIO.new(file.read))
  # Read your binary data...
end
```

## Supported Methods

### Integer Methods
- `read_sbyte` - Read signed 8-bit integer
- `read_int16` - Read signed 16-bit integer (little-endian)
- `read_int32` - Read signed 32-bit integer (little-endian)
- `read_int64` - Read signed 64-bit integer (little-endian)
- `read_byte` - Read unsigned 8-bit integer
- `read_uint16` - Read unsigned 16-bit integer (little-endian)
- `read_uint32` - Read unsigned 32-bit integer (little-endian)
- `read_uint64` - Read unsigned 64-bit integer (little-endian)

### Floating Point Methods
- `read_float` - Read 4-byte floating point number (little-endian)
- `read_double` - Read 8-byte floating point number (little-endian)

### Other Methods
- `read_boolean` - Read 1 byte as boolean (0 = false, non-zero = true)
- `read_bytes(count)` - Read specified number of bytes
- `read_char(encoding = 'UTF-8')` - Read one character with specified encoding
- `read_chars(count, encoding = 'UTF-8')` - Read multiple characters

### Navigation Methods
- `seek(position)` - Seek to absolute position
- `pos` - Get current position
- `eof?` - Check if at end of stream

## Development

After checking out the repo, run `bundle install` to install dependencies. Then, run `bundle exec rspec` to run the tests. You can also run `ruby demo.rb` to see a working example.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `lib/binary_reader/version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and the created tag, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/amnis-invictus/binary_reader.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).