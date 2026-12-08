# frozen_string_literal: true

module RuboCop
  module Cop
    module Gusto
      module Sorbet
        # Forbids asserting a value is `T.untyped`, in sorbet-runtime form and in RBS comment form.
        #
        # `T.cast(foo, T.untyped)` and `T.let(foo, T.untyped)` are `T.unsafe(foo)` by another name,
        # so forbidding `T.unsafe` (`Sorbet/ForbidTUnsafe`) leaves trivial ways around it. The RBS
        # comments `#: as untyped` and `#: untyped` are the same assertions as comments.
        #
        # `T.let(foo, T.untyped)` is allowed where it is the only way to declare a variable: as the
        # value of an instance variable, class variable, global variable or constant assignment
        # (including `||=` and `&&=`). Under `# typed: strict`, Sorbet requires `T.let` there and
        # rejects `T.unsafe` (errors 7043 and 7027). Anywhere else, `T.let` to `T.untyped` is
        # flagged.
        #
        # This cop has no autocorrect: the replacement is a specific type, which only the author
        # knows.
        #
        # TODO: Remove this cop once https://github.com/Shopify/rubocop-sorbet/pull/440 is accepted
        # in some form. That change makes `Sorbet/ForbidTUnsafe` flag these assertions.
        #
        # @example
        #   # bad
        #   T.cast(foo, T.untyped)
        #   T.let(foo, T.untyped)
        #   foo #: as untyped
        #   bar = foo #: untyped
        #
        #   # good
        #   T.cast(foo, String)
        #   T.let(foo, String)
        #   foo #: as String
        #   bar = foo #: String
        #
        #   # good - the only way to declare an untyped instance variable under `# typed: strict`
        #   @bar = T.let(foo, T.untyped)
        #   @bar = foo #: untyped
        class ForbidUntypedAssertion < Base
          MSG_CAST = "Do not cast to `T.untyped`; it is `T.unsafe` by another name. Use a specific type instead."
          MSG_LET = "Do not declare a value as `T.untyped`; it disables type checking just like `T.unsafe`. " \
                    "Use a specific type instead."

          RESTRICT_ON_SEND = %i(cast let).freeze

          # Assignments that declare a variable's type with `T.let` (or `#: Type`).
          DECLARATION_TYPES = %i(ivasgn cvasgn gvasgn casgn).freeze

          RBS_UNTYPED_COMMENT = /\A#:\s*(?<cast>as\s+)?untyped\s*\z/
          BLANK = /\A[ \t]*\z/

          # @!method t_untyped_assertion?(node)
          def_node_matcher :t_untyped_assertion?, <<~PATTERN
            (send (const {nil? cbase} :T) {:cast :let} _ (send (const {nil? cbase} :T) :untyped) ...)
          PATTERN

          def on_send(node)
            return unless t_untyped_assertion?(node)

            if node.method?(:cast)
              add_offense(node, message: MSG_CAST)
            elsif !declaration_value?(node)
              add_offense(node, message: MSG_LET)
            end
          end

          def on_new_investigation
            processed_source.comments.each do |comment|
              match = RBS_UNTYPED_COMMENT.match(comment.text)
              next unless match && trailing_comment?(comment)

              if match[:cast]
                add_offense(comment, message: MSG_CAST)
              elsif flagged_let_comment?(comment)
                add_offense(comment, message: MSG_LET)
              end
            end
          end

          private

          # A comment on its own line is not an assertion; `#: untyped` above an `attr_reader`
          # types the attribute, for example.
          def trailing_comment?(comment)
            range = comment.source_range
            !range.source_line[0, range.column].strip.empty?
          end

          # `#: untyped` is a `T.let`, so it only means something at the end of an assignment.
          def flagged_let_comment?(comment)
            assignment = assignment_ending_before(comment)
            !assignment.nil? && !declaration?(assignment)
          end

          def assignment_ending_before(comment)
            source = processed_source.buffer.source
            comment_start = comment.source_range.begin_pos

            # `each_node` yields parents first, so the outermost matching assignment wins.
            processed_source.ast.each_node.find do |node|
              node.assignment? && node.last_line == comment.source_range.line &&
                source[node.source_range.end_pos...comment_start].match?(BLANK)
            end
          end

          def declaration_value?(node)
            assignment = node.parent
            !assignment.nil? && assignment.assignment? && declaration?(assignment)
          end

          def declaration?(assignment)
            target = assignment.type?(:or_asgn, :and_asgn) ? assignment.children.first : assignment
            DECLARATION_TYPES.include?(target.type)
          end
        end
      end
    end
  end
end
