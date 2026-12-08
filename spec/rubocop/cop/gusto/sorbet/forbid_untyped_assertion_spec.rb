# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Gusto::Sorbet::ForbidUntypedAssertion, :config do
  let(:cast_message) do
    "Do not cast to `T.untyped`; it is `T.unsafe` by another name. Use a specific type instead."
  end
  let(:let_message) do
    "Do not declare a value as `T.untyped`; it disables type checking just like `T.unsafe`. " \
      "Use a specific type instead."
  end

  describe "sorbet-runtime form" do
    describe "T.cast" do
      it "registers an offense for T.cast to T.untyped" do
        expect_offense(<<~RUBY, message: cast_message)
          value = T.cast(foo, T.untyped)
                  ^^^^^^^^^^^^^^^^^^^^^^ %{message}
        RUBY
      end

      it "registers an offense for a top-level constant" do
        expect_offense(<<~RUBY, message: cast_message)
          ::T.cast(foo, ::T.untyped)
          ^^^^^^^^^^^^^^^^^^^^^^^^^^ %{message}
        RUBY
      end

      it "registers an offense when `checked:` is passed" do
        expect_offense(<<~RUBY, message: cast_message)
          T.cast(foo, T.untyped, checked: false)
          ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ %{message}
        RUBY
      end

      it "registers an offense in an instance variable assignment, which is never a declaration for T.cast" do
        expect_offense(<<~RUBY, message: cast_message)
          @value = T.cast(foo, T.untyped)
                   ^^^^^^^^^^^^^^^^^^^^^^ %{message}
        RUBY
      end

      it "does not register an offense for a specific type" do
        expect_no_offenses(<<~RUBY)
          T.cast(foo, String)
        RUBY
      end

      it "does not register an offense when T.untyped is only a type argument" do
        expect_no_offenses(<<~RUBY)
          T.cast(foo, T::Array[T.untyped])
        RUBY
      end

      it "does not register an offense for T.unsafe, which Sorbet/ForbidTUnsafe covers" do
        expect_no_offenses(<<~RUBY)
          T.unsafe(foo)
        RUBY
      end

      it "does not register an offense for a cast on another receiver" do
        expect_no_offenses(<<~RUBY)
          Caster.cast(foo, T.untyped)
        RUBY
      end

      it "does not register an offense without a type argument" do
        expect_no_offenses(<<~RUBY)
          T.cast(foo)
        RUBY
      end
    end

    describe "T.let" do
      it "registers an offense for a statement" do
        expect_offense(<<~RUBY, message: let_message)
          T.let(foo, T.untyped)
          ^^^^^^^^^^^^^^^^^^^^^ %{message}
        RUBY
      end

      it "registers an offense for a local variable assignment" do
        expect_offense(<<~RUBY, message: let_message)
          value = T.let(foo, T.untyped)
                  ^^^^^^^^^^^^^^^^^^^^^ %{message}
        RUBY
      end

      it "registers an offense for a local variable `||=`" do
        expect_offense(<<~RUBY, message: let_message)
          value ||= T.let(foo, T.untyped)
                    ^^^^^^^^^^^^^^^^^^^^^ %{message}
        RUBY
      end

      it "registers an offense for a method argument" do
        expect_offense(<<~RUBY, message: let_message)
          bar(T.let(foo, T.untyped))
              ^^^^^^^^^^^^^^^^^^^^^ %{message}
        RUBY
      end

      it "registers an offense for a receiver" do
        expect_offense(<<~RUBY, message: let_message)
          T.let(foo, T.untyped).bar
          ^^^^^^^^^^^^^^^^^^^^^ %{message}
        RUBY
      end

      it "registers an offense when nested in an instance variable's value" do
        expect_offense(<<~RUBY, message: let_message)
          @value = bar(T.let(foo, T.untyped))
                       ^^^^^^^^^^^^^^^^^^^^^ %{message}
        RUBY
      end

      it "registers an offense in a multiple assignment" do
        expect_offense(<<~RUBY, message: let_message)
          a, b = T.let(foo, T.untyped)
                 ^^^^^^^^^^^^^^^^^^^^^ %{message}
        RUBY
      end

      it "registers an offense for a top-level constant" do
        expect_offense(<<~RUBY, message: let_message)
          value = ::T.let(foo, ::T.untyped)
                  ^^^^^^^^^^^^^^^^^^^^^^^^^ %{message}
        RUBY
      end

      it "registers an offense when `checked:` is passed" do
        expect_offense(<<~RUBY, message: let_message)
          value = T.let(foo, T.untyped, checked: false)
                  ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ %{message}
        RUBY
      end

      it "does not register an offense for a specific type" do
        expect_no_offenses(<<~RUBY)
          value = T.let(foo, String)
        RUBY
      end

      it "does not register an offense when T.untyped is only a type argument" do
        expect_no_offenses(<<~RUBY)
          value = T.let(foo, T::Array[T.untyped])
        RUBY
      end

      it "does not register an offense for a let on another receiver" do
        expect_no_offenses(<<~RUBY)
          Binder.let(foo, T.untyped)
        RUBY
      end

      describe "declarations, where Sorbet requires T.let under `# typed: strict`" do
        [
          "@value = T.let(foo, T.untyped)",
          "@@value = T.let(foo, T.untyped)",
          "$value = T.let(foo, T.untyped)",
          "VALUE = T.let(foo, T.untyped)",
          "Outer::VALUE = T.let(foo, T.untyped)",
          "@value ||= T.let(foo, T.untyped)",
          "@value &&= T.let(foo, T.untyped)",
          "@@value ||= T.let(foo, T.untyped)",
          "$value ||= T.let(foo, T.untyped)",
          "VALUE ||= T.let(foo, T.untyped)",
        ].each do |code|
          it "does not register an offense for `#{code}`" do
            expect_no_offenses(code)
          end
        end
      end
    end
  end

  describe "RBS comment form" do
    describe "#: as untyped" do
      it "registers an offense for a statement" do
        expect_offense(<<~RUBY, message: cast_message)
          foo #: as untyped
              ^^^^^^^^^^^^^ %{message}
        RUBY
      end

      it "registers an offense for a local variable assignment" do
        expect_offense(<<~RUBY, message: cast_message)
          value = foo #: as untyped
                      ^^^^^^^^^^^^^ %{message}
        RUBY
      end

      it "registers an offense on an instance variable assignment, which is never a declaration for a cast" do
        expect_offense(<<~RUBY, message: cast_message)
          @value = foo #: as untyped
                       ^^^^^^^^^^^^^ %{message}
        RUBY
      end

      it "registers an offense for a method argument" do
        expect_offense(<<~RUBY, message: cast_message)
          bar(
            foo #: as untyped
                ^^^^^^^^^^^^^ %{message}
          )
        RUBY
      end

      it "registers an offense in a method chain" do
        expect_offense(<<~RUBY, message: cast_message)
          foo
            .bar #: as untyped
                 ^^^^^^^^^^^^^ %{message}
            .baz
        RUBY
      end

      it "does not register an offense for a cast to a specific type" do
        expect_no_offenses(<<~RUBY)
          foo #: as String
          foo #: as !nil
        RUBY
      end

      it "does not register an offense for a comment on its own line" do
        expect_no_offenses(<<~RUBY)
          foo
          #: as untyped
          bar
        RUBY
      end
    end

    describe "#: untyped" do
      it "registers an offense for a local variable assignment" do
        expect_offense(<<~RUBY, message: let_message)
          value = foo #: untyped
                      ^^^^^^^^^^ %{message}
        RUBY
      end

      it "registers an offense for a local variable `||=`" do
        expect_offense(<<~RUBY, message: let_message)
          value ||= foo #: untyped
                        ^^^^^^^^^^ %{message}
        RUBY
      end

      it "registers an offense for a multi-line assignment, where the comment is on the last line" do
        expect_offense(<<~RUBY, message: let_message)
          value = [
            1,
            2,
          ] #: untyped
            ^^^^^^^^^^ %{message}
        RUBY
      end

      it "registers an offense for a heredoc, where the comment is on the first line" do
        expect_offense(<<~RUBY, message: let_message)
          value = <<~TEXT #: untyped
                          ^^^^^^^^^^ %{message}
            text
          TEXT
        RUBY
      end

      it "does not register an offense when the comment follows a call that contains an assignment" do
        expect_no_offenses(<<~RUBY)
          foo(value = bar) #: untyped
        RUBY
      end

      it "does not register an offense for a different type" do
        expect_no_offenses(<<~RUBY)
          value = foo #: Integer
          value = foo #: Array[untyped]
        RUBY
      end

      it "does not register an offense for a comment that is not RBS" do
        expect_no_offenses(<<~RUBY)
          value = foo # untyped
        RUBY
      end

      it "does not register an offense for a trailing comment that is not on an assignment" do
        expect_no_offenses(<<~RUBY)
          attr_reader :value #: untyped
          bar(value) #: untyped
        RUBY
      end

      it "does not register an offense for an attribute type comment on its own line" do
        expect_no_offenses(<<~RUBY)
          class Foo
            #: untyped
            attr_reader :value
          end
        RUBY
      end

      describe "declarations, where Sorbet requires T.let under `# typed: strict`" do
        [
          "@value = foo #: untyped",
          "@@value = foo #: untyped",
          "$value = foo #: untyped",
          "VALUE = foo #: untyped",
          "Outer::VALUE = foo #: untyped",
          "@value ||= foo #: untyped",
          "@value &&= foo #: untyped",
          "@@value ||= foo #: untyped",
          "$value ||= foo #: untyped",
          "VALUE ||= foo #: untyped",
        ].each do |code|
          it "does not register an offense for `#{code}`" do
            expect_no_offenses(code)
          end
        end

        it "does not register an offense for a multi-line declaration" do
          expect_no_offenses(<<~RUBY)
            @value = [
              1,
            ] #: untyped
          RUBY
        end

        it "does not register an offense for a heredoc declaration" do
          expect_no_offenses(<<~RUBY)
            VALUE = <<~TEXT #: untyped
              text
            TEXT
          RUBY
        end
      end
    end
  end
end
