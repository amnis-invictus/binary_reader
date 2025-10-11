# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2025-10-04

### Added
- Initial release of binary_reader gem
- Support for reading binary data from StringIO
- Read methods for various data types:
  - Unsigned and signed integers (8, 16, 32, 64-bit)
  - Float and double precision floating point numbers
  - Boolean values
  - Raw byte arrays
  - Characters with encoding support
- Position tracking and seeking functionality
- End-of-file detection
- Comprehensive test suite with 41 test cases
- Ruby 3.0+ compatibility
- RuboCop compliance
- Complete gem structure with proper dependencies

### Technical Details
- Minimum Ruby version: 3.0.0
- Dependencies: StringIO (built-in)
- Development dependencies: RSpec, RuboCop
- Test coverage: All major functionality and edge cases