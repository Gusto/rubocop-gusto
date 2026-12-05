# frozen_string_literal: true

RSpec.describe RuboCop::Cop::InternalAffairs::AllocationFirst, :config do
  context "when the first guard calls `const_name`" do
    it "registers an offense for a comparison" do
      expect_offense(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          def on_const(node)
            return unless node.const_name == "Foo::Bar"
                          ^^^^^^^^^^^^^^^ `on_const` runs on every `const` node. Check a cheap attribute such as `short_name` or `value` before `node.const_name`.

            add_offense(node)
          end
        end
      RUBY
    end

    it "registers an offense when it is an argument" do
      expect_offense(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          def on_const(node)
            return unless NAMES.include?(node.const_name)
                                         ^^^^^^^^^^^^^^^ `on_const` runs on every `const` node. Check a cheap attribute such as `short_name` or `value` before `node.const_name`.
          end
        end
      RUBY
    end

    it "registers an offense through safe navigation" do
      expect_offense(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          def on_const(node)
            return if node&.const_name != "Foo"
                      ^^^^^^^^^^^^^^^^ `on_const` runs on every `const` node. Check a cheap attribute such as `short_name` or `value` before `node&.const_name`.
          end
        end
      RUBY
    end

    it "registers an offense for a modifier `if` that is the whole body" do
      expect_offense(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          def on_const(node)
            add_offense(node) if node.const_name == "Foo"
                                 ^^^^^^^^^^^^^^^ `on_const` runs on every `const` node. Check a cheap attribute such as `short_name` or `value` before `node.const_name`.
          end
        end
      RUBY
    end

    it "registers an offense inside parentheses and a negation" do
      expect_offense(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          def on_const(node)
            return if !(node.const_name == "Foo")
                        ^^^^^^^^^^^^^^^ `on_const` runs on every `const` node. Check a cheap attribute such as `short_name` or `value` before `node.const_name`.
          end
        end
      RUBY
    end
  end

  context "when the first guard matches a `NodePattern` constant" do
    it "registers an offense" do
      expect_offense(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          FOO_BAR = RuboCop::AST::NodePattern.new("(const (const nil? :Foo) :Bar)")

          def on_const(node)
            return unless FOO_BAR.match(node)
                          ^^^^^^^^^^^^^^^^^^^ `on_const` runs on every `const` node. Check a cheap attribute such as `short_name` or `value` before `FOO_BAR.match(node)`.

            add_offense(node)
          end
        end
      RUBY
    end

    it "registers an offense for the leftmost of several patterns" do
      expect_offense(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          FOO = NodePattern.new("(const nil? :Foo)")
          BAR = NodePattern.new("(const nil? :Bar)")

          def on_const(node)
            return unless FOO.match(node) || BAR.match(node)
                          ^^^^^^^^^^^^^^^ `on_const` runs on every `const` node. Check a cheap attribute such as `short_name` or `value` before `FOO.match(node)`.
          end
        end
      RUBY
    end

    it "registers an offense in each hook of a file" do
      expect_offense(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          FOO = RuboCop::AST::NodePattern.new("(sym :foo)")

          def on_sym(node)
            return unless FOO.match(node)
                          ^^^^^^^^^^^^^^^ `on_sym` runs on every `sym` node. Check a cheap attribute such as `short_name` or `value` before `FOO.match(node)`.
          end

          def on_str(node)
            return unless FOO.match(node)
                          ^^^^^^^^^^^^^^^ `on_str` runs on every `str` node. Check a cheap attribute such as `short_name` or `value` before `FOO.match(node)`.
          end
        end
      RUBY
    end
  end

  context "when a cheap check comes first" do
    it "does not register an offense for `const_name`" do
      expect_no_offenses(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          def on_const(node)
            return unless node.short_name == :Bar && node.const_name == "Foo::Bar"
          end
        end
      RUBY
    end

    it "does not register an offense for a pattern in a later guard" do
      expect_no_offenses(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          FOO = RuboCop::AST::NodePattern.new("(const nil? :Foo)")

          def on_const(node)
            return unless node.short_name == :Foo
            return unless FOO.match(node)
          end
        end
      RUBY
    end

    it "does not register an offense for a variable" do
      expect_no_offenses(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          def on_const(node)
            return unless @enabled
          end
        end
      RUBY
    end
  end

  context "when the first guard is not a `NodePattern` constant match" do
    it "does not register an offense for a `def_node_matcher` method" do
      expect_no_offenses(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          def_node_matcher :foo_bar?, "(const (const nil? :Foo) :Bar)"

          def on_const(node)
            return unless foo_bar?(node)
          end
        end
      RUBY
    end

    it "does not register an offense for a regexp constant" do
      expect_no_offenses(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          FOO = /foo/

          def on_str(node)
            return unless FOO.match(node.value)
          end
        end
      RUBY
    end

    it "does not register an offense for a namespaced constant" do
      expect_no_offenses(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          FOO = RuboCop::AST::NodePattern.new("(const nil? :Foo)")

          def on_const(node)
            return unless Other::FOO.match(node)
          end
        end
      RUBY
    end

    it "does not register an offense for a receiverless `match`" do
      expect_no_offenses(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          def on_const(node)
            return unless match(node)
          end
        end
      RUBY
    end
  end

  context "when the hook is narrowed by `RESTRICT_ON_SEND`" do
    it "does not register an offense" do
      expect_no_offenses(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          RESTRICT_ON_SEND = %i(foo).freeze
          FOO = RuboCop::AST::NodePattern.new("(send nil? :foo)")

          def on_send(node)
            return unless FOO.match(node)
          end
        end
      RUBY
    end
  end

  context "when the first statement is not a guard" do
    it "does not register an offense for a method call" do
      expect_no_offenses(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          def on_const(node)
            check(node)
            return unless node.const_name == "Foo"
          end
        end
      RUBY
    end

    it "does not register an offense for an empty hook" do
      expect_no_offenses(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          def on_const(node)
          end
        end
      RUBY
    end

    it "does not register an offense for an empty condition" do
      expect_no_offenses(<<~RUBY)
        class MyCop < RuboCop::Cop::Base
          def on_const(node)
            return if ()
          end
        end
      RUBY
    end
  end
end
