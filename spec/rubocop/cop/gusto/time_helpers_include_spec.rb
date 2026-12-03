# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Gusto::TimeHelpersInclude, :config do
  it "registers an offense for include" do
    expect_offense(<<~RUBY)
      RSpec.describe Invoice do
        include ActiveSupport::Testing::TimeHelpers
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Do not `include ActiveSupport::Testing::TimeHelpers`; the spec bootstrap already includes it.
      end
    RUBY
  end

  it "registers an offense for extend" do
    expect_offense(<<~RUBY)
      extend ActiveSupport::Testing::TimeHelpers
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Do not `extend ActiveSupport::Testing::TimeHelpers`; the spec bootstrap already includes it.
    RUBY
  end

  it "registers an offense for a top-level constant among several arguments" do
    expect_offense(<<~RUBY)
      include SomeModule, ::ActiveSupport::Testing::TimeHelpers
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Do not `include ActiveSupport::Testing::TimeHelpers`; the spec bootstrap already includes it.
    RUBY
  end

  it "registers an offense with an explicit receiver" do
    expect_offense(<<~RUBY)
      FactoryBot::SyntaxRunner.include(ActiveSupport::Testing::TimeHelpers)
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Do not `include ActiveSupport::Testing::TimeHelpers`; the spec bootstrap already includes it.
    RUBY
  end

  it "registers an offense for safe navigation" do
    expect_offense(<<~RUBY)
      runner&.include(ActiveSupport::Testing::TimeHelpers)
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Do not `include ActiveSupport::Testing::TimeHelpers`; the spec bootstrap already includes it.
    RUBY
  end

  it "does not register an offense for other modules" do
    expect_no_offenses(<<~RUBY)
      include ActiveSupport::Testing::Assertions
      include SomethingElse::Testing::TimeHelpers
      include Spec::Support::TimeHelpers
      include TimeHelpers
    RUBY
  end
end
