# frozen_string_literal: true

module Scopa
  class Filter
    attr_reader :name, :condition, :block

    def initialize(name, condition:, block:)
      @name = name
      @condition = condition
      @block = block
    end
  end
end
