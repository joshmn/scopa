# frozen_string_literal: true

require "active_support/notifications"

module Scopa
  module Instrumentation
    def self.instrument(query_class, params, &block)
      ActiveSupport::Notifications.instrument("scopa.call", query_class: query_class, params: params, &block)
    end
  end
end
