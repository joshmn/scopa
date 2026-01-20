# frozen_string_literal: true

require_relative "lib/scopa/version"

Gem::Specification.new do |spec|
  spec.name = "scopa"
  spec.version = Scopa::VERSION
  spec.authors = ["Josh"]
  spec.email = ["joshdotmn@gmail.com"]

  spec.summary = "Query objects for Rails. Encapsulate complex queries with validated parameters and composable filters."
  spec.description = "Scopa provides a clean DSL for building query objects in Rails applications. Define parameters with types and validations, compose filters conditionally, and instrument query execution."
  spec.homepage = "https://github.com/joshmn/scopa"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2.0"

  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/joshmn/scopa"
  spec.metadata["changelog_uri"] = "https://github.com/joshmn/scopa/blob/main/CHANGELOG.md"

  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile .gitignore .github/])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "activemodel", ">= 7.0"
  spec.add_dependency "activesupport", ">= 7.0"
end
