# frozen_string_literal: true

class MockRelation
  attr_reader :records, :applied_filters

  def initialize(records = [], applied_filters = [])
    @records = records
    @applied_filters = applied_filters
  end

  def where(conditions)
    MockRelation.new(records, applied_filters + [{ where: conditions }])
  end

  def joins(*tables)
    MockRelation.new(records, applied_filters + [{ joins: tables }])
  end

  def having(*args)
    MockRelation.new(records, applied_filters + [{ having: args }])
  end

  def group(*columns)
    MockRelation.new(records, applied_filters + [{ group: columns }])
  end

  def distinct
    MockRelation.new(records, applied_filters + [{ distinct: true }])
  end

  def to_a
    records
  end
end

class MockModel
  class << self
    def all
      MockRelation.new
    end

    def none
      MockRelation.new.tap do |r|
        r.instance_variable_set(:@none, true)
      end
    end
  end
end
