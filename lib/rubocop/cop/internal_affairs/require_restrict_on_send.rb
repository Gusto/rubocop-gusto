# frozen_string_literal: true

module RuboCop
  module Cop
    module InternalAffairs
      # Check for missing `RESTRICT_ON_SEND`.
      #
      # @example
      #   # bad
      #   class FooCop
      #     def on_send(node)
      #       # ...
      #     end
      #   end
      #
      #   # good
      #   class FooCop
      #     RESTRICT_ON_SEND = %i[bad_method].freeze
      #     def on_send(node)
      #       # ...
      #     end
      #   end
      #
      # NOTE: `RESTRICT_ON_SEND` is the default here. A cop that must see every send node (for example, because its
      # method names come from config) is excluded in `.rubocop.yml` with its reason.
      # Upstream Rubocop chose not to implement this as there are many cops in Core that investigate every node.
      class RequireRestrictOnSend < Base
        MSG = "Missing `RESTRICT_ON_SEND` declaration when using `on_send` or `after_send`."

        # @!method defined_send_callback?(node)
        def_node_search :defined_send_callback?, <<~PATTERN
          {
            (def {:on_send :on_csend :after_send :after_csend} ...)
            (alias (sym {:on_send :on_csend :after_send :after_csend}) _source ...)
            (send nil? :alias_method
              {(sym {:on_send :on_csend :after_send :after_csend}) (str {"on_send" "on_csend" "after_send" "after_csend"})}
              _source ...)
          }
        PATTERN

        # @!method restrict_on_send?(node)
        def_node_search :restrict_on_send?, <<~PATTERN
          (casgn nil? :RESTRICT_ON_SEND ...)
        PATTERN

        COP_SUPERCLASS_NAMES = %i(Base Cop).freeze

        def on_class(node)
          return if restrict_on_send?(node) # requirement met

          return unless defined_send_callback?(node)
          return unless cop_class?(node)

          add_offense(node)
        end

        private

        # A bare `Base` or `Cop`, or one under a `Cop` namespace, such as `RuboCop::Cop::RSpec::Base`.
        def cop_class?(node)
          superclass = node.parent_class
          return false unless superclass&.const_type? && COP_SUPERCLASS_NAMES.include?(superclass.short_name)

          superclass.namespace.nil? ||
            superclass.each_path.any? { |segment| segment.const_type? && segment.short_name == :Cop } ||
            node.each_ancestor(:module).any? { |mod| mod.identifier.short_name == :Cop }
        end
      end
    end
  end
end
