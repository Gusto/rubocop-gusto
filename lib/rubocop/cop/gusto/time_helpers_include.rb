# typed: false
# frozen_string_literal: true

module RuboCop
  module Cop
    module Gusto
      # Flags including or extending `ActiveSupport::Testing::TimeHelpers` outside the spec
      # bootstrap. Enable it in projects whose bootstrap already includes the helpers in every
      # example group, and exclude the one file that does so; a second include is redundant, and
      # scattering them hides where the clock is managed.
      #
      # @example
      #   # bad
      #   RSpec.describe Invoice do
      #     include ActiveSupport::Testing::TimeHelpers
      #   end
      #
      #   # good: the helpers are already available
      #   RSpec.describe Invoice do
      #     it "is due in 30 days" do
      #       travel_to(Time.zone.local(2024, 1, 1))
      #     end
      #   end
      class TimeHelpersInclude < Base
        MSG = "Do not `%{method} ActiveSupport::Testing::TimeHelpers`; the spec bootstrap already includes it."
        RESTRICT_ON_SEND = %i(include extend).freeze

        # @!method time_helpers?(node)
        def_node_matcher :time_helpers?, <<~PATTERN
          (const (const (const {nil? cbase} :ActiveSupport) :Testing) :TimeHelpers)
        PATTERN

        def on_send(node)
          return unless node.arguments.any? { |argument| time_helpers?(argument) }

          add_offense(node, message: format(MSG, method: node.method_name))
        end
        alias_method :on_csend, :on_send
      end
    end
  end
end
