# frozen_string_literal: true

require 'fileutils'
require_relative '../../lib/binary_reader'

RSpec.describe BinaryReader::Reader do
  subject(:reader) { described_class.new(io) }

  let(:test_data) do
    # Create test data with various data types
    [
      42,           # byte
      -42,          # sbyte
      1234,         # uint16
      -1234,        # int16
      123_456,      # uint32
      -123_456,     # int32
      123_456_789,  # uint64
      -123_456_789, # int64
      3.14159,      # float
      2.718281828,  # double
      1,            # boolean true
      0             # boolean false
    ].pack('CcS<s<L<l<Q<q<eE CC')
  end

  let(:io) { StringIO.new(test_data.force_encoding('BINARY')) }

  describe '#initialize' do
    it 'accepts a StringIO object' do
      expect { described_class.new(StringIO.new) }.not_to raise_error
    end

    it 'raises an error for invalid IO objects' do
      expect { described_class.new('not an io') }.to raise_error(ArgumentError)
    end

    it 'requires IO object to respond to read, seek, and pos' do
      invalid_io = double('invalid_io')
      allow(invalid_io).to receive(:respond_to?).with(:read).and_return(false)
      allow(invalid_io).to receive(:respond_to?).with(:seek).and_return(true)
      allow(invalid_io).to receive(:respond_to?).with(:pos).and_return(true)

      expect { described_class.new(invalid_io) }.to raise_error(ArgumentError)
    end
  end

  describe '#pos' do
    it 'returns current position' do
      expect(reader.pos).to eq(0)
      reader.read_byte
      expect(reader.pos).to eq(1)
    end
  end

  describe '#seek' do
    it 'moves to specified position' do
      reader.seek(10)
      expect(reader.pos).to eq(10)
    end
  end

  describe '#eof?' do
    it 'returns false when not at end' do
      expect(reader.eof?).to be false
    end

    it 'returns true when at end' do
      reader.seek(test_data.length)
      expect(reader.eof?).to be true
    end
  end

  describe '#read_byte' do
    it 'reads unsigned byte correctly' do
      expect(reader.read_byte).to eq(42)
    end

    it 'advances position by 1' do
      reader.read_byte
      expect(reader.pos).to eq(1)
    end

    it 'raises error when reading beyond end' do
      reader.seek(test_data.length)
      expect { reader.read_byte }.to raise_error(BinaryReader::EndOfStreamError)
    end
  end

  describe '#read_sbyte' do
    let(:test_data) { [-42].pack('c').force_encoding('BINARY') }

    it 'reads signed byte correctly' do
      expect(reader.read_sbyte).to eq(-42)
    end
  end

  describe '#read_uint16' do
    let(:test_data) { [1234].pack('S<').force_encoding('BINARY') }

    it 'reads unsigned 16-bit integer correctly' do
      expect(reader.read_uint16).to eq(1234)
    end
  end

  describe '#read_int16' do
    let(:test_data) { [-1234].pack('s<').force_encoding('BINARY') }

    it 'reads signed 16-bit integer correctly' do
      expect(reader.read_int16).to eq(-1234)
    end
  end

  describe '#read_uint32' do
    let(:test_data) { [123_456].pack('L<').force_encoding('BINARY') }

    it 'reads unsigned 32-bit integer correctly' do
      expect(reader.read_uint32).to eq(123_456)
    end
  end

  describe '#read_int32' do
    let(:test_data) { [-123_456].pack('l<').force_encoding('BINARY') }

    it 'reads signed 32-bit integer correctly' do
      expect(reader.read_int32).to eq(-123_456)
    end
  end

  describe '#read_uint64' do
    let(:test_data) { [123_456_789].pack('Q<').force_encoding('BINARY') }

    it 'reads unsigned 64-bit integer correctly' do
      expect(reader.read_uint64).to eq(123_456_789)
    end
  end

  describe '#read_int64' do
    let(:test_data) { [-123_456_789].pack('q<').force_encoding('BINARY') }

    it 'reads signed 64-bit integer correctly' do
      expect(reader.read_int64).to eq(-123_456_789)
    end
  end

  describe '#read_float' do
    let(:test_data) { [3.14159].pack('e').force_encoding('BINARY') }

    it 'reads 4-byte float correctly' do
      expect(reader.read_float).to be_within(0.0001).of(3.14159)
    end
  end

  describe '#read_double' do
    let(:test_data) { [2.718281828].pack('E').force_encoding('BINARY') }

    it 'reads 8-byte double correctly' do
      expect(reader.read_double).to be_within(0.000001).of(2.718281828)
    end
  end

  describe '#read_boolean' do
    describe 'when reading true value' do
      let(:test_data) { [1].pack('C').force_encoding('BINARY') }

      it 'reads true for non-zero byte' do
        expect(reader.read_boolean).to be true
      end
    end

    describe 'when reading false value' do
      let(:test_data) { [0].pack('C').force_encoding('BINARY') }

      it 'reads false for zero byte' do
        expect(reader.read_boolean).to be false
      end
    end
  end

  describe '#read_bytes' do
    it 'reads specified number of bytes' do
      bytes = reader.read_bytes(3)
      expect(bytes.length).to eq(3)
      expect(bytes.bytes).to eq(test_data.byteslice(0, 3).bytes) # First 3 bytes of test data
    end

    it 'returns empty string for zero count' do
      expect(reader.read_bytes(0)).to eq('')
    end

    it 'raises error for negative count' do
      expect { reader.read_bytes(-1) }.to raise_error(ArgumentError)
    end

    it 'raises error when reading beyond end' do
      reader.seek(test_data.length - 1)
      expect { reader.read_bytes(2) }.to raise_error(BinaryReader::EndOfStreamError)
    end
  end

  describe '#read_char' do
    let(:char_data) { 'A©𝓐'.encode('UTF-8').force_encoding('BINARY') }
    let(:char_io) { StringIO.new(char_data) }
    let(:char_reader) { described_class.new(char_io) }

    it 'reads ASCII character with UTF-8 encoding' do
      expect(char_reader.read_char('UTF-8')).to eq('A')
    end

    it 'reads multi-byte character with UTF-8 encoding' do
      char_reader.seek(1)
      expect(char_reader.read_char('UTF-8')).to eq('©')
    end

    it 'reads 4-byte character with UTF-8 encoding' do
      char_reader.seek(3)
      expect(char_reader.read_char('UTF-8')).to eq('𝓐')
    end

    it 'uses UTF-8 as default encoding' do
      expect(char_reader.read_char).to eq('A')
    end

    it 'raises error for invalid encoding' do
      expect { char_reader.read_char('INVALID') }.to raise_error(BinaryReader::InvalidEncodingError)
    end

    it 'raises error when reading beyond end' do
      char_reader.seek(char_data.bytesize)
      expect { char_reader.read_char }.to raise_error(BinaryReader::EndOfStreamError)
    end
  end

  describe '#read_chars' do
    let(:test_data) { 'Hello©𝓐'.encode('UTF-8').force_encoding('BINARY') }

    it 'reads multiple characters' do
      expect(reader.read_chars(5)).to eq('Hello')
    end

    it 'reads characters with different encodings' do
      reader.seek(5)
      expect(reader.read_chars(2)).to eq('©𝓐')
    end

    it 'returns empty string for zero count' do
      expect(reader.read_chars(0)).to eq('')
    end

    it 'raises error for negative count' do
      expect { reader.read_chars(-1) }.to raise_error(ArgumentError)
    end

    it 'uses UTF-8 as default encoding' do
      expect(reader.read_chars(5)).to eq('Hello')
    end
  end

  describe 'edge cases' do
    it 'handles empty StringIO' do
      empty_reader = described_class.new(StringIO.new(''))
      expect { empty_reader.read_byte }.to raise_error(BinaryReader::EndOfStreamError)
    end

    it 'handles seeking beyond end' do
      reader.seek(1000)
      expect(reader.pos).to eq(1000)
      expect { reader.read_byte }.to raise_error(BinaryReader::EndOfStreamError)
    end

    it 'handles multiple sequential reads' do
      byte1 = reader.read_byte
      byte2 = reader.read_sbyte
      uint16 = reader.read_uint16

      expect(byte1).to eq(42)
      expect(byte2).to eq(-42)
      expect(uint16).to eq(1234)
    end
  end

  describe 'encoding edge cases' do
    it 'handles Latin-1 encoding' do
      latin_data = 'café'.encode('ISO-8859-1').force_encoding('BINARY')
      latin_reader = described_class.new(StringIO.new(latin_data))

      result = latin_reader.read_chars(4, 'ISO-8859-1')
      expect(result.encoding.name).to eq('ISO-8859-1')
      # Convert properly from Latin-1 to UTF-8 for comparison
      expect(result.encode('UTF-8')).to eq('café')
    end

    it 'handles UTF-16LE encoding' do
      # "开儿水" (Chinese characters) in UTF-16LE encoding
      china_data = [0x00, 0x5F, 0x3F, 0x51, 0x34, 0x6C]
      china_reader = described_class.new(StringIO.new(china_data.pack('C*')))

      result = china_reader.read_chars(3, 'UTF-16LE')
      expect(result.encoding.name).to eq('UTF-16LE')
      # Convert properly from UTF-16LE to UTF-8 for comparison
      expect(result.encode('UTF-8')).to eq('开儿水')
    end

    it 'handles ASCII encoding' do
      ascii_data = 'test'.encode('ASCII').force_encoding('BINARY')
      ascii_reader = described_class.new(StringIO.new(ascii_data))

      expect(ascii_reader.read_chars(4, 'ASCII')).to eq('test')
    end
  end

  describe 'binary file integration' do
    let(:test_binary_file) { File.join(__dir__, '..', 'fixtures', 'test_data.bin') }

    before(:all) do
      # Create test fixtures directory
      fixtures_dir = File.join(__dir__, '..', 'fixtures')
      FileUtils.mkdir_p(fixtures_dir)

      # Create a test binary file with known data
      test_file = File.join(fixtures_dir, 'test_data.bin')
      File.open(test_file, 'wb') do |f|
        # Write various data types to demonstrate file reading
        f.write([0x42].pack('C'))                    # byte: 66
        f.write([0xFFFF].pack('S<'))                 # uint16: 65535
        f.write([0x12345678].pack('L<'))             # uint32: 305419896
        f.write([3.14159].pack('e'))                 # float: 3.14159 (little-endian)
        f.write([2.718281828].pack('E'))             # double: 2.718281828 (little-endian)
        f.write([1].pack('C'))                       # boolean: true
        f.write("Hello\x00World".encode('UTF-8'))    # string with null separator
      end
    end

    after(:all) do
      # Clean up test fixtures
      fixtures_dir = File.join(__dir__, '..', 'fixtures')
      FileUtils.rm_rf(fixtures_dir)
    end

    it 'reads various data types from a real binary file' do
      File.open(test_binary_file, 'rb') do |file|
        # Read the entire file into StringIO to use with our reader
        file_data = file.read
        reader = described_class.new(StringIO.new(file_data))

        # Read the data we wrote in the same order
        expect(reader.read_byte).to eq(66)
        expect(reader.read_uint16).to eq(65_535)
        expect(reader.read_uint32).to eq(305_419_896)
        expect(reader.read_float).to be_within(0.00001).of(3.14159)
        expect(reader.read_double).to be_within(0.000000001).of(2.718281828)
        expect(reader.read_boolean).to be true

        # Read the string data
        hello = reader.read_chars(5)  # "Hello"
        expect(hello).to eq('Hello')

        null_byte = reader.read_byte  # null separator
        expect(null_byte).to eq(0)

        world = reader.read_chars(5)  # "World"
        expect(world).to eq('World')

        # Verify we're at the end
        expect(reader.eof?).to be true
      end
    end

    it 'demonstrates seeking within a binary file' do
      File.open(test_binary_file, 'rb') do |file|
        file_data = file.read
        reader = described_class.new(StringIO.new(file_data))

        # Jump to the float value (1 + 2 + 4 = 7 bytes in)
        reader.seek(7)
        expect(reader.read_float).to be_within(0.00001).of(3.14159)

        # Jump back to the beginning
        reader.seek(0)
        expect(reader.read_byte).to eq(66)

        # Jump to the string section (1 + 2 + 4 + 4 + 8 + 1 = 20 bytes in)
        reader.seek(20)
        expect(reader.read_chars(5)).to eq('Hello')
      end
    end
  end
end
