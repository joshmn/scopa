# frozen_string_literal: true

require "active_model"

module Scopa
  class Base
    include ActiveModel::Model
    include ActiveModel::Attributes
    include ActiveModel::Validations

    class_attribute :_model, instance_writer: false
    class_attribute :_filters, instance_writer: false, default: []
    class_attribute :_on_invalid, instance_writer: false, default: :raise
    class_attribute :_parameters, instance_writer: false, default: {}

    class << self
      def inherited(subclass)
        super
        subclass._filters = _filters.dup
        subclass._parameters = _parameters.dup
      end

      def model(klass = nil)
        if klass
          self._model = klass
        else
          _model
        end
      end

      def parameter(name, type = nil, default: nil, optional: false)
        _parameters[name] = { default: default, optional: optional }

        if default.respond_to?(:call)
          attribute name, type
          define_method(name) do
            value = super()
            return value unless value.nil?
            instance_exec(&self.class._parameters[name][:default])
          end
        else
          attribute name, type, default: default
        end

        validates name, presence: true unless optional
      end

      def filter(name, if: nil, &block)
        self._filters = _filters + [Filter.new(name, condition: binding.local_variable_get(:if), block: block)]
      end

      def on_invalid(behavior)
        self._on_invalid = behavior
      end

      def call(scope: nil, **params)
        new(scope: scope, **params).call
      end
    end

    attr_reader :scope

    def initialize(scope: nil, **params)
      @scope = scope
      super(**params)
    end

    def call
      return handle_invalid unless valid?

      instrument do
        _filters.reduce(base_scope) do |relation, filter|
          apply_filter(filter, relation)
        end
      end
    end

    private

    def base_scope
      @scope || _model.all
    end

    def apply_filter(filter, relation)
      return relation unless filter_applies?(filter)
      instance_exec(relation, &filter.block)
    end

    def filter_applies?(filter)
      return true unless filter.condition

      case filter.condition
      when Symbol
        value = send(filter.condition)
        value.present?
      when Proc
        instance_exec(&filter.condition)
      else
        filter.condition
      end
    end

    def handle_invalid
      case _on_invalid
      when :raise
        raise InvalidError.new(errors.full_messages)
      when :return_none
        _model.none
      when :ignore
        call_without_validation
      end
    end

    def call_without_validation
      instrument do
        _filters.reduce(base_scope) do |relation, filter|
          apply_filter(filter, relation)
        end
      end
    end

    def instrument(&block)
      Scopa::Instrumentation.instrument(self.class.name, attributes, &block)
    end
  end
end
