# frozen_string_literal: true

module RuboCop
  module Cop
    module Gusto
      module Graphql
        # Flags a field whose resolver cannot reach the node it hangs off: the method body never
        # reads `object` or `@object`, and no helper it calls in the same class does either. The
        # value is then identical for every node, so the field does not belong on this type.
        #
        # @example Bad - the value does not depend on the node
        #   field :eor_coming_soon_countries, [String], null: false
        #   def eor_coming_soon_countries
        #     BusinessValues::BusinessValueService.get_value_for("eor.coming_soon_countries", nil)
        #   end
        #
        # @example Good - the value depends on the node
        #   field :eor_coming_soon_countries, [String], null: false
        #   def eor_coming_soon_countries
        #     object.eor_coming_soon_countries
        #   end
        class ResolverIgnoresObject < Base
          MSG =
            "Field `:%{name}` has a resolver that never reads `object`, so its value is the same " \
            "for every node. Re-home it, or, if it really does depend on the node, resolve the " \
            "indirect dependency."

          FIELD_NAME_NODE = RuboCop::AST::NodePattern.new("(send nil? :field $(sym _) ...)")

          RESOLUTION_ELSEWHERE = RuboCop::AST::NodePattern.new(<<~PATTERN)
            (send nil? :field ... (hash <(pair (sym {:resolver :hash_key}) _) ...>))
          PATTERN

          # `resolver_method:` redirects the lookup on the type instance; `method:` names a method on
          # the backing object, which this cop does not read.
          RESOLVER_METHOD = RuboCop::AST::NodePattern.new(<<~PATTERN)
            (send nil? :field ... (hash <(pair (sym :resolver_method) (sym $_)) ...>))
          PATTERN

          BACKING_METHOD = RuboCop::AST::NodePattern.new(<<~PATTERN)
            (send nil? :field ... (hash <(pair (sym :method) (sym $_)) ...>))
          PATTERN

          CLASS_RESOLVER = RuboCop::AST::NodePattern.new(<<~PATTERN)
            (send nil? :field ...
              (hash <(pair (sym ${:resolve_each :resolve_batch :resolve_static}) ${sym true}) ...>))
          PATTERN

          OWN_CLASS = RuboCop::AST::NodePattern.new("(send self :class)")

          EPHEMERAL_BACKING = RuboCop::AST::NodePattern.new(<<~PATTERN)
            (send nil? :set_backing_type (const ... :EphemeralObject))
          PATTERN

          DELEGATE_TO_OBJECT = RuboCop::AST::NodePattern.new(<<~PATTERN)
            (send nil? :delegate ... (hash <(pair (sym :to) (sym :object)) ...>))
          PATTERN

          # A concern that `requires_ancestor` reaches the node through `T.bind(self, ...).object`,
          # since Sorbet cannot see `object` on the module itself. That reads the node exactly as a
          # bare `object` does, so the receiver form has to count too.
          NODE_READ_THROUGH_RECEIVER = RuboCop::AST::NodePattern.new(<<~PATTERN)
            (send {self (send (const _ :T) :bind self ...)} :object)
          PATTERN

          # A nested class gets its own `on_class`, so the walk must not cross into one.
          SCOPE_BOUNDARY = %i(class module sclass).freeze

          # Fields are never declared inside a `def`, so stopping there loses nothing.
          BODY_BOUNDARY = %i(class module sclass def defs).freeze

          def on_class(node)
            return unless node.body

            fields = []
            definitions = []
            delegated = []
            ephemeral = T.let(false, T::Boolean)

            walk(node.body, BODY_BOUNDARY) do |child|
              case child.type
              when :send
                next unless child.receiver.nil?

                case child.method_name
                when :field
                  name_node = FIELD_NAME_NODE.match(child)
                  next if name_node.nil? || RESOLUTION_ELSEWHERE.match(child)

                  fields << [name_node, child]
                when :set_backing_type
                  ephemeral = true if EPHEMERAL_BACKING.match(child)
                when :delegate
                  delegated.concat(delegated_names(child))
                end
              when :def
                definitions << child
              when :defs
                definitions << child if child.receiver.self_type?
              end
            end
            return if ephemeral || fields.empty?

            defined = definitions.to_h { |definition| [definition_key(definition), true] }
            accessors = node_accessors | delegated
            direct = []
            callers_of = {}
            definitions.each do |definition|
              key = definition_key(definition)
              reads_node, callees = scan_definition(definition, node.identifier.const_name, accessors, defined)
              if reads_node
                direct << key
              else
                callees.each { |callee| (callers_of[callee] ||= []) << key }
              end
            end

            reaching = propagate(direct, callers_of)
            fields.each do |name_node, field|
              next unless ignores_node?(name_node.value, field, defined, reaching)

              add_offense(name_node, message: format(MSG, name: name_node.value))
            end
          end
          alias_method :on_module, :on_class

          private

          def delegated_names(node)
            return [] unless DELEGATE_TO_OBJECT.match(node)

            node.arguments.select(&:sym_type?).map(&:value)
          end

          def definition_key(def_node)
            [def_node.type, def_node.method_name]
          end

          def ignores_node?(field_name, field, defined, reaching)
            instance_key = [:def, RESOLVER_METHOD.match(field) || field_name]
            return !reaching.key?(instance_key) if defined.key?(instance_key)

            mode, target = CLASS_RESOLVER.match(field)
            return false if mode.nil?

            name = target.sym_type? ? target.value : BACKING_METHOD.match(field) || field_name
            class_key = [:defs, name]
            defined.key?(class_key) && (mode == :resolve_static || !reaching.key?(class_key))
          end

          def scan_definition(def_node, class_name, accessors, defined)
            return [true, []] if def_node.defs_type? && opaque_first_parameter?(def_node)

            forwarded = {}.compare_by_identity
            callees = []
            reads_node = T.let(false, T::Boolean)

            walk(def_node, SCOPE_BOUNDARY) do |node|
              next if forwarded.key?(node)

              if own_class_call?(node, def_node, class_name, defined)
                argument = forwarded_node(node, def_node)
                next if argument.nil?

                forwarded[argument] = true
                callees << [:defs, node.method_name]
              elsif reads_node?(node, def_node, accessors)
                reads_node = true
              elsif def_node.def_type? && node.send_type? && node.receiver.nil?
                callees << [:def, node.method_name]
              end
            end

            [reads_node, callees]
          end

          def opaque_first_parameter?(def_node)
            parameter = def_node.first_argument
            !parameter.nil? && !parameter.type?(:arg, :optarg)
          end

          def forwarded_node(node, def_node)
            argument = node.first_argument
            argument = argument.children.first if argument&.array_type? && argument.children.one?
            argument if argument && node_reference?(argument, def_node)
          end

          def own_class_call?(node, def_node, class_name, defined)
            return false unless node.send_type? && defined.key?([:defs, node.method_name])

            receiver = node.receiver
            return true if receiver&.const_type? && receiver.const_name == class_name
            return OWN_CLASS.match(receiver) if def_node.def_type?

            receiver.nil? || receiver.self_type?
          end

          def node_reference?(node, def_node)
            if def_node.defs_type?
              node.lvar_type? && node.name == def_node.first_argument&.name
            else
              node.send_type? && node.receiver.nil? && node.method?(:object) && node.arguments.empty?
            end
          end

          def reads_node?(node, def_node, accessors)
            return true if node_reference?(node, def_node)
            return node.zsuper_type? if def_node.defs_type?
            return node.name == :@object if node.ivar_type?
            return false unless node.send_type?
            return true if NODE_READ_THROUGH_RECEIVER.match(node)

            node.receiver.nil? && accessors.include?(node.method_name)
          end

          def propagate(direct, callers_of)
            reaching = {}
            queue = direct.dup
            until queue.empty?
              name = queue.pop
              next if reaching.key?(name)

              reaching[name] = true
              callers_of[name]&.each { |caller_name| queue << caller_name unless reaching.key?(caller_name) }
            end
            reaching
          end

          def node_accessors
            Array(cop_config["NodeAccessors"]).map(&:to_sym)
          end

          def walk(node, boundary, &block)
            yield node
            return if boundary.include?(node.type)

            node.each_child_node { |child| walk(child, boundary, &block) }
          end
        end
      end
    end
  end
end
