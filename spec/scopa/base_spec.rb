# frozen_string_literal: true

require "spec_helper"

RSpec.describe Scopa::Base do
  describe ".model" do
    it "sets the model for the query" do
      query_class = Class.new(described_class) do
        model MockModel
      end

      expect(query_class.model).to eq(MockModel)
    end
  end

  describe ".parameter" do
    describe "with static default" do
      it "uses the default value when not provided" do
        query_class = Class.new(described_class) do
          model MockModel
          parameter :status, default: :active
          filter(:noop) { |r| r }
        end

        query = query_class.new

        expect(query.status).to eq(:active)
      end

      it "allows overriding the default" do
        query_class = Class.new(described_class) do
          model MockModel
          parameter :status, default: :active
          filter(:noop) { |r| r }
        end

        query = query_class.new(status: :inactive)

        expect(query.status).to eq(:inactive)
      end
    end

    describe "with proc default" do
      it "evaluates the proc fresh on each call" do
        call_count = 0
        query_class = Class.new(described_class) do
          model MockModel
          parameter :counter, default: -> { call_count += 1 }
          filter(:noop) { |r| r }
        end

        first = query_class.new.counter
        second = query_class.new.counter

        expect(first).to eq(1)
        expect(second).to eq(2)
      end

      it "allows overriding the proc default" do
        query_class = Class.new(described_class) do
          model MockModel
          parameter :time, default: -> { Time.now }
          filter(:noop) { |r| r }
        end

        frozen_time = Time.new(2020, 1, 1)
        query = query_class.new(time: frozen_time)

        expect(query.time).to eq(frozen_time)
      end
    end

    describe "required parameters" do
      it "fails validation when required param is missing" do
        query_class = Class.new(described_class) do
          model MockModel
          parameter :required_param
          filter(:noop) { |r| r }
        end

        query = query_class.new

        expect(query).not_to be_valid
      end

      it "passes validation when required param is present" do
        query_class = Class.new(described_class) do
          model MockModel
          parameter :required_param
          filter(:noop) { |r| r }
        end

        query = query_class.new(required_param: "value")

        expect(query).to be_valid
      end
    end

    describe "optional parameters" do
      it "passes validation when optional param is missing" do
        query_class = Class.new(described_class) do
          model MockModel
          parameter :optional_param, optional: true
          filter(:noop) { |r| r }
        end

        query = query_class.new

        expect(query).to be_valid
      end
    end

    describe "with type" do
      it "coerces string to integer" do
        query_class = Class.new(described_class) do
          model MockModel
          parameter :limit, :integer, default: 10
          filter(:noop) { |r| r }
        end

        query = query_class.new(limit: "25")

        expect(query.limit).to eq(25)
      end

      it "coerces string to boolean" do
        query_class = Class.new(described_class) do
          model MockModel
          parameter :active, :boolean, default: false
          filter(:noop) { |r| r }
        end

        query = query_class.new(active: "true")

        expect(query.active).to be true
      end

      it "coerces to string" do
        query_class = Class.new(described_class) do
          model MockModel
          parameter :name, :string, default: "default"
          filter(:noop) { |r| r }
        end

        query = query_class.new(name: 123)

        expect(query.name).to eq("123")
      end

      it "works with type and proc default" do
        query_class = Class.new(described_class) do
          model MockModel
          parameter :count, :integer, default: -> { 5 + 5 }
          filter(:noop) { |r| r }
        end

        query = query_class.new

        expect(query.count).to eq(10)
      end

      it "coerces value when overriding proc default" do
        query_class = Class.new(described_class) do
          model MockModel
          parameter :count, :integer, default: -> { 10 }
          filter(:noop) { |r| r }
        end

        query = query_class.new(count: "42")

        expect(query.count).to eq(42)
      end
    end
  end

  describe ".filter" do
    it "applies filters to the base scope" do
      query_class = Class.new(described_class) do
        model MockModel
        filter(:active) { |r| r.where(active: true) }
      end

      result = query_class.call

      expect(result.applied_filters).to include(where: { active: true })
    end

    it "applies multiple filters in definition order" do
      query_class = Class.new(described_class) do
        model MockModel
        filter(:first) { |r| r.where(first: true) }
        filter(:second) { |r| r.where(second: true) }
      end

      result = query_class.call

      expect(result.applied_filters).to eq([
        { where: { first: true } },
        { where: { second: true } }
      ])
    end

    it "has access to parameter values" do
      query_class = Class.new(described_class) do
        model MockModel
        parameter :status, default: :active
        filter(:by_status) { |r| r.where(status: status) }
      end

      result = query_class.call(status: :pending)

      expect(result.applied_filters).to include(where: { status: :pending })
    end
  end

  describe ".filter with conditional" do
    describe "symbol condition" do
      it "applies filter when param is present" do
        query_class = Class.new(described_class) do
          model MockModel
          parameter :role, optional: true
          filter(:by_role, if: :role) { |r| r.where(role: role) }
        end

        result = query_class.call(role: :admin)

        expect(result.applied_filters).to include(where: { role: :admin })
      end

      it "skips filter when param is nil" do
        query_class = Class.new(described_class) do
          model MockModel
          parameter :role, optional: true
          filter(:by_role, if: :role) { |r| r.where(role: role) }
        end

        result = query_class.call

        expect(result.applied_filters).to be_empty
      end

      it "skips filter when param is blank" do
        query_class = Class.new(described_class) do
          model MockModel
          parameter :role, optional: true
          filter(:by_role, if: :role) { |r| r.where(role: role) }
        end

        result = query_class.call(role: "")

        expect(result.applied_filters).to be_empty
      end
    end

    describe "proc condition" do
      it "applies filter when proc returns true" do
        query_class = Class.new(described_class) do
          model MockModel
          parameter :count, default: 5
          filter(:expensive, if: -> { count > 3 }) { |r| r.where(expensive: true) }
        end

        result = query_class.call

        expect(result.applied_filters).to include(where: { expensive: true })
      end

      it "skips filter when proc returns false" do
        query_class = Class.new(described_class) do
          model MockModel
          parameter :count, default: 1
          filter(:expensive, if: -> { count > 3 }) { |r| r.where(expensive: true) }
        end

        result = query_class.call

        expect(result.applied_filters).to be_empty
      end
    end
  end

  describe ".on_invalid" do
    describe ":raise (default)" do
      it "raises InvalidError when validation fails" do
        query_class = Class.new(described_class) do
          model MockModel
          parameter :required
          filter(:noop) { |r| r }

          def self.name
            "TestQuery"
          end
        end

        expect { query_class.call }.to raise_error(Scopa::InvalidError)
      end

      it "includes error messages in the exception" do
        query_class = Class.new(described_class) do
          model MockModel
          parameter :required
          filter(:noop) { |r| r }

          def self.name
            "TestQuery"
          end
        end

        expect { query_class.call }.to raise_error do |error|
          expect(error.errors).to include(/can't be blank/)
        end
      end
    end

    describe ":return_none" do
      it "returns model.none when validation fails" do
        query_class = Class.new(described_class) do
          model MockModel
          on_invalid :return_none
          parameter :required
          filter(:noop) { |r| r }
        end

        result = query_class.call

        expect(result.instance_variable_get(:@none)).to be true
      end
    end

    describe ":ignore" do
      it "runs query despite invalid params" do
        query_class = Class.new(described_class) do
          model MockModel
          on_invalid :ignore
          parameter :required
          filter(:always) { |r| r.where(always: true) }
        end

        result = query_class.call

        expect(result.applied_filters).to include(where: { always: true })
      end
    end
  end

  describe ".call with scope" do
    it "uses the provided scope instead of model.all" do
      custom_scope = MockRelation.new([], [{ where: { account_id: 1 } }])
      query_class = Class.new(described_class) do
        model MockModel
        filter(:active) { |r| r.where(active: true) }
      end

      result = query_class.call(scope: custom_scope)

      expect(result.applied_filters).to eq([
        { where: { account_id: 1 } },
        { where: { active: true } }
      ])
    end
  end

  describe "inheritance" do
    it "inherits model from parent" do
      parent = Class.new(described_class) do
        model MockModel
      end
      child = Class.new(parent)

      expect(child.model).to eq(MockModel)
    end

    it "allows child to override model" do
      other_model = Class.new(MockModel)
      parent = Class.new(described_class) do
        model MockModel
      end
      child = Class.new(parent) do
        model other_model
      end

      expect(child.model).to eq(other_model)
    end

    it "inherits filters from parent" do
      parent = Class.new(described_class) do
        model MockModel
        filter(:parent_filter) { |r| r.where(parent: true) }
      end
      child = Class.new(parent) do
        filter(:child_filter) { |r| r.where(child: true) }
      end

      result = child.call

      expect(result.applied_filters).to eq([
        { where: { parent: true } },
        { where: { child: true } }
      ])
    end

    it "does not modify parent filters when child adds filters" do
      parent = Class.new(described_class) do
        model MockModel
        filter(:parent_filter) { |r| r.where(parent: true) }
      end
      Class.new(parent) do
        filter(:child_filter) { |r| r.where(child: true) }
      end

      result = parent.call

      expect(result.applied_filters).to eq([{ where: { parent: true } }])
    end

    it "inherits parameters from parent" do
      parent = Class.new(described_class) do
        model MockModel
        parameter :inherited_param, default: :from_parent
        filter(:noop) { |r| r }
      end
      child = Class.new(parent)

      query = child.new

      expect(query.inherited_param).to eq(:from_parent)
    end

    it "inherits on_invalid behavior from parent" do
      parent = Class.new(described_class) do
        model MockModel
        on_invalid :return_none
        parameter :required
        filter(:noop) { |r| r }
      end
      child = Class.new(parent)

      result = child.call

      expect(result.instance_variable_get(:@none)).to be true
    end

    it "allows child to override on_invalid behavior" do
      parent = Class.new(described_class) do
        model MockModel
        on_invalid :return_none
        parameter :required
        filter(:noop) { |r| r }

        def self.name
          "ParentQuery"
        end
      end
      child = Class.new(parent) do
        on_invalid :raise

        def self.name
          "ChildQuery"
        end
      end

      expect { child.call }.to raise_error(Scopa::InvalidError)
    end
  end
end
