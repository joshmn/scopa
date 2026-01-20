# frozen_string_literal: true

require "rails/railtie"

module Scopa
  class Railtie < Rails::Railtie
    initializer "scopa.add_autoload_paths" do |app|
      app.config.autoload_paths << Rails.root.join("app", "queries")
      app.config.eager_load_paths << Rails.root.join("app", "queries")
    end
  end
end
