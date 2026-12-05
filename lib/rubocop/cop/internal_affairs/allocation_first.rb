# frozen_string_literal: true

module RuboCop
  module Cop
    module InternalAffairs
      # Checks that a hook for a common node type does not open with a check that allocates.
      #
      # `on_const`, `on_sym`, `on_str` and similar hooks run on every node of their type, and
      # `RESTRICT_ON_SEND` cannot narrow them. Nearly every call returns early, so the first check
      # decides what the hook costs. Two common first checks allocate on every node:
      #
      # * `const_name` builds a new string for every constant.
      # * `#match` on a `RuboCop::AST::NodePattern.new` constant allocates its arguments on every call.
      #
      # Check a cheap attribute first, such as `short_name`, `value` or `namespace`, and keep the
      # allocating check behind it. A matcher defined with `def_node_matcher` compiles to a plain
      # method and is not flagged. Hooks that `RESTRICT_ON_SEND` narrows, such as `on_send`, are not
      # checked.
      #
      # @example
      #   # bad
      #   def on_const(node)
      #     return unless node.const_name == "Foo::Bar"
      #   end
      #
      #   # good
      #   def on_const(node)
      #     return unless node.short_name == :Bar && node.const_name == "Foo::Bar"
      #   end
      #
      #   # bad
      #   FOO_BAR = RuboCop::AST::NodePattern.new("(const (const nil? :Foo) :Bar)")
      #
      #   def on_const(node)
      #     return unless FOO_BAR.match(node)
      #   end
      #
      #   # good
      #   def on_const(node)
      #     return unless node.short_name == :Bar && FOO_BAR.match(node)
      #   end
      #
      class AllocationFirst < Base
        MSG = "`%{hook}` runs on every `%{type}` node. Check a cheap attribute such as `short_name` " \
              "or `value` before `%{check}`."

        HOOKS = %i(
          on_arg
          on_args
          on_array
          on_begin
          on_const
          on_dstr
          on_float
          on_hash
          on_int
          on_ivar
          on_lvar
          on_pair
          on_str
          on_sym
        ).to_set.freeze

        # @!method node_pattern_assignment(node)
        def_node_matcher :node_pattern_assignment, <<~PATTERN
          (casgn _ $_ (send (const _ :NodePattern) :new ...))
        PATTERN

        def on_new_investigation
          super
          @node_pattern_constants = nil
        end

        def on_def(node)
          return unless HOOKS.include?(node.method_name)

          check = first_guard(node.body)
          return unless check

          allocation = allocating_call(check)
          return unless allocation

          add_offense(allocation, message: message(node.method_name, allocation))
        end

        private

        def message(hook, allocation)
          format(MSG, hook:, type: hook.name.delete_prefix("on_"), check: allocation.source)
        end

        # The leftmost operand of the condition of the hook's first statement, when that statement is an `if`.
        def first_guard(body)
          statement = body&.begin_type? ? body.children.first : body
          return unless statement&.if_type?

          leftmost_operand(statement.condition)
        end

        def leftmost_operand(condition)
          condition = condition.children.first while condition.type?(:and, :or, :begin) && condition.children.first
          condition = condition.receiver if condition.send_type? && condition.method?(:!)
          condition
        end

        def allocating_call(check)
          [check, *check.each_descendant(:call)].find do |call|
            call.call_type? && (call.method?(:const_name) || node_pattern_match?(call))
          end
        end

        def node_pattern_match?(call)
          receiver = call.receiver
          call.method?(:match) && receiver&.const_type? && receiver.namespace.nil? &&
            node_pattern_constants.include?(receiver.short_name)
        end

        def node_pattern_constants
          @node_pattern_constants ||=
            processed_source.ast.each_node(:casgn).filter_map { |casgn| node_pattern_assignment(casgn) }.to_set
        end
      end
    end
  end
end
