# typed: false
# frozen_string_literal: true

module RuboCop
  module Cop
    module Gusto
      # Flags `be_within(...).of(...)` against a read of the current clock. A tolerance around
      # `Time.current` hides which instant the code under test should produce, and fails
      # intermittently whenever the example runs slower than the tolerance. Freeze time and compare
      # with `eq` instead.
      #
      # Comparisons against a fixed instant, such as `Time.zone.local(2024, 1, 1)`, are allowed:
      # a tolerance there usually absorbs precision lost in storage, which freezing time does not fix.
      #
      # @example
      #   # bad
      #   expect(record.verified_at).to be_within(1.second).of(Time.current)
      #   expect(record.verified_at).to be_within(1.second).of(Time.zone.now)
      #
      #   # good
      #   freeze_time do
      #     record.verify!
      #     expect(record.verified_at).to eq(Time.current)
      #   end
      class BeWithinTime < Base
        MSG = "Freeze time and compare with `eq` instead of using `be_within` around the current time."
        RESTRICT_ON_SEND = %i(of).freeze
        TIME_CLASSES = Set[:Time, :DateTime].freeze
        CLOCK_READS = Set[:now, :current].freeze

        # @!method be_within_of(node)
        def_node_matcher :be_within_of, <<~PATTERN
          (call (send nil? :be_within _) :of $_)
        PATTERN

        def on_send(node)
          be_within_of(node) do |expected|
            add_offense(node) if clock_read?(expected)
          end
        end
        alias_method :on_csend, :on_send

        private

        # True for a call chain rooted in a top-level Time or DateTime that reads the clock somewhere
        # along the way: `Time.current`, `Time.zone.now`, `::DateTime.now.utc`.
        def clock_read?(node)
          reads_clock = false
          while node&.call_type?
            reads_clock ||= CLOCK_READS.include?(node.method_name)
            node = node.receiver
          end

          reads_clock && top_level_time_class?(node)
        end

        def top_level_time_class?(node)
          return false unless node&.const_type?

          namespace = node.namespace
          (namespace.nil? || namespace.cbase_type?) && TIME_CLASSES.include?(node.short_name)
        end
      end
    end
  end
end
