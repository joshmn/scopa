# frozen_string_literal: true

require "spec_helper"

RSpec.describe Scopa::Filter do
  describe "#initialize" do
    it "stores the name" do
      filter = described_class.new(:by_status, condition: nil, block: -> {})

      expect(filter.name).to eq(:by_status)
    end

    it "stores the condition" do
      condition = :role
      filter = described_class.new(:by_role, condition: condition, block: -> {})

      expect(filter.condition).to eq(:role)
    end

    it "stores the block" do
      block = ->(r) { r.where(active: true) }
      filter = described_class.new(:active, condition: nil, block: block)

      expect(filter.block).to eq(block)
    end
  end
end
