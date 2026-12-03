# typed: false
# frozen_string_literal: true

module RuboCop
  module Cop
    module Gusto
      # Flags `travel_back` in a per-example `after` hook. rspec-rails already restores the clock
      # after every example in groups that use its Minitest lifecycle adapter, which is every group
      # once ActiveRecord is loaded. A project without that should restore it once, in its spec
      # bootstrap, with `config.after { travel_back }`; this cop does not flag that form.
      #
      # `after(:all)` and `after(:context)` are allowed, because pairing them with a
      # `before(:all) { travel_to(...) }` is the one case the automatic restore does not cover.
      #
      # @example
      #   # bad
      #   after { travel_back }
      #
      #   # good
      #   it "expires the token" do
      #     travel_to(1.day.from_now)
      #     expect(token).to be_expired
      #   end
      class RedundantTravelBack < Base
        MSG = "`travel_back` already runs after every example; remove it from this `after` hook."
        RESTRICT_ON_SEND = %i(travel_back).freeze

        # A receiverless `after` with no scope, or a scope other than :all/:context/:suite.
        # @!method per_example_after_hook?(node)
        def_node_matcher :per_example_after_hook?, <<~PATTERN
          (any_block {(send nil? :after) (send nil? :after !(sym {:all :context :suite}) ...)} ...)
        PATTERN

        def on_send(node)
          return unless node.receiver.nil?
          return unless node.each_ancestor(:any_block).any? { |block| per_example_after_hook?(block) }

          add_offense(node)
        end
      end
    end
  end
end
