# frozen_string_literal: true

require "spec_helper"

RSpec.describe Scopa::Instrumentation do
  describe ".instrument" do
    it "publishes scopa.call event" do
      events = []
      ActiveSupport::Notifications.subscribe("scopa.call") do |event|
        events << event
      end

      described_class.instrument("TestQuery", { status: :active }) { "result" }

      expect(events.length).to eq(1)
    ensure
      ActiveSupport::Notifications.unsubscribe("scopa.call")
    end

    it "includes query_class in payload" do
      payload = nil
      ActiveSupport::Notifications.subscribe("scopa.call") do |event|
        payload = event.payload
      end

      described_class.instrument("Users::ActiveQuery", {}) { "result" }

      expect(payload[:query_class]).to eq("Users::ActiveQuery")
    ensure
      ActiveSupport::Notifications.unsubscribe("scopa.call")
    end

    it "includes params in payload" do
      payload = nil
      ActiveSupport::Notifications.subscribe("scopa.call") do |event|
        payload = event.payload
      end

      described_class.instrument("TestQuery", { status: :active, limit: 10 }) { "result" }

      expect(payload[:params]).to eq({ status: :active, limit: 10 })
    ensure
      ActiveSupport::Notifications.unsubscribe("scopa.call")
    end

    it "returns the block result" do
      result = described_class.instrument("TestQuery", {}) { "query result" }

      expect(result).to eq("query result")
    end

    it "measures duration" do
      duration = nil
      ActiveSupport::Notifications.subscribe("scopa.call") do |event|
        duration = event.duration
      end

      described_class.instrument("TestQuery", {}) { sleep(0.01) }

      expect(duration).to be >= 10
    ensure
      ActiveSupport::Notifications.unsubscribe("scopa.call")
    end
  end
end

RSpec.describe "Scopa instrumentation integration" do
  it "instruments calls through Scopa::Base" do
    events = []
    ActiveSupport::Notifications.subscribe("scopa.call") do |event|
      events << event
    end

    query_class = Class.new(Scopa::Base) do
      model MockModel
      parameter :status, default: :active
      filter(:by_status) { |r| r.where(status: status) }

      def self.name
        "TestQuery"
      end
    end

    query_class.call

    expect(events.length).to eq(1)
    expect(events.first.payload[:query_class]).to eq("TestQuery")
  ensure
    ActiveSupport::Notifications.unsubscribe("scopa.call")
  end
end
