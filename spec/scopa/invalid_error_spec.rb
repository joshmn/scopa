# frozen_string_literal: true

require "spec_helper"

RSpec.describe Scopa::InvalidError do
  describe "#initialize" do
    it "stores the errors" do
      error = described_class.new(["Name can't be blank", "Email is invalid"])

      expect(error.errors).to eq(["Name can't be blank", "Email is invalid"])
    end

    it "sets message from joined errors" do
      error = described_class.new(["Name can't be blank", "Email is invalid"])

      expect(error.message).to eq("Name can't be blank, Email is invalid")
    end
  end

  it "is a StandardError" do
    expect(described_class.ancestors).to include(StandardError)
  end
end
