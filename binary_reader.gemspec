# frozen_string_literal: true

require_relative 'lib/binary_reader/version'

Gem::Specification.new do |spec|
  spec.name = 'binary_reader'
  spec.version = BinaryReader::VERSION
  spec.authors = ['Kostiantyn Kostiuk']
  spec.email = ['kostyanf14@live.com']

  spec.summary = 'A Ruby gem for reading binary data from StringIO with various data types'
  spec.description = 'BinaryReader allows you to read binary data from StringIO objects with ' \
                     'support for various data types including integers, floats, strings, and ' \
                     'characters with different encodings.'
  spec.homepage = 'https://github.com/amnis-invictus/binary_reader'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 3.0.0'

  # Specify which files should be added to the gem when it is released.
  spec.files = Dir.chdir(__dir__) do
    `git ls-files -z`.split("\x0").reject do |f|
      (File.expand_path(f) == __FILE__) ||
        f.start_with?(*%w[bin/ test/ spec/ features/ examples/ .git .github appveyor Gemfile])
    end
  end

  spec.bindir = 'exe'
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ['lib']

  # Development dependencies
  # (moved to Gemfile)

  # Runtime dependencies (none for this gem)

  # For more information and examples about making a new gem, check out our
  # guide at: https://bundler.io/guides/creating_gem.html
  spec.metadata['rubygems_mfa_required'] = 'true'
end
