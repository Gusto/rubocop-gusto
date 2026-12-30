# frozen_string_literal: true

module RuboCop
  module Cop
    module Gusto
      # Checks for `rescue` clauses that do not name an exception class.
      #
      # A bare `rescue` catches every `StandardError`, including programming errors
      # the author did not mean to handle. A clause that re-raises with a bare `raise`
      # is allowed.
      #
      # `Style/RescueStandardError` with `EnforcedStyle: implicit` (this gem's default)
      # corrects `rescue StandardError` to `rescue`, which this cop then reports.
      #
      # @example
      #   # bad
      #   begin
      #     do_something
      #   rescue => e
      #     handle_error(e)
      #   end
      #
      #   # good
      #   begin
      #     do_something
      #   rescue SpecificError => e
      #     handle_error(e)
      #   end
      #
      #   # good
      #   begin
      #     do_something
      #   rescue => e
      #     log_error(e)
      #     raise
      #   end
      class BareRescue < Base
        MSG = "Avoid bare `rescue` without specifying exception classes. " \
          "Name the exception class(es) you intend to rescue (e.g., `rescue SpecificError`), " \
          "or re-raise with a bare `raise`."

        # @!method bare_raise?(node)
        def_node_search :bare_raise?, "(send nil? :raise)"

        def on_resbody(node)
          return unless node.children.first.nil?
          return if node.body && bare_raise?(node.body)

          add_offense(node)
        end
      end
    end
  end
end
