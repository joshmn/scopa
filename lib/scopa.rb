# frozen_string_literal: true

require "active_support"
require "active_support/core_ext/object/blank"

require_relative "scopa/version"
require_relative "scopa/invalid_error"
require_relative "scopa/filter"
require_relative "scopa/instrumentation"
require_relative "scopa/base"

module Scopa
  class Error < StandardError; end

  def self.instrument(query_class, params, &block)
    Instrumentation.instrument(query_class, params, &block)
  end
end

require_relative "scopa/railtie" if defined?(Rails::Railtie)
