# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Gusto::BareRescue, :config do
  context "when rescue specifies exception classes" do
    it "does not register an offense for a single exception class" do
      expect_no_offenses(<<~RUBY)
        begin
          do_something
        rescue ArgumentError
          handle_error
        end
      RUBY
    end

    it "does not register an offense for multiple exception classes" do
      expect_no_offenses(<<~RUBY)
        begin
          do_something
        rescue ArgumentError, RuntimeError
          handle_error
        end
      RUBY
    end

    it "does not register an offense for rescue with exception variable" do
      expect_no_offenses(<<~RUBY)
        begin
          do_something
        rescue ArgumentError => e
          handle_error(e)
        end
      RUBY
    end

    it "does not register an offense in method definition" do
      expect_no_offenses(<<~RUBY)
        def foo
          do_something
        rescue ArgumentError
          handle_error
        end
      RUBY
    end
  end

  context "when rescue does not specify exception classes" do
    it "registers an offense for bare rescue in begin block" do
      expect_offense(<<~RUBY)
        begin
          do_something
        rescue
        ^^^^^^ Avoid bare `rescue` without specifying exception classes. Name the exception class(es) you intend to rescue (e.g., `rescue SpecificError`), or re-raise with a bare `raise`.
          handle_error
        end
      RUBY
    end

    it "registers an offense for bare rescue with empty body" do
      expect_offense(<<~RUBY)
        begin
          do_something
        rescue
        ^^^^^^ Avoid bare `rescue` without specifying exception classes. Name the exception class(es) you intend to rescue (e.g., `rescue SpecificError`), or re-raise with a bare `raise`.
        end
      RUBY
    end

    it "registers an offense for bare rescue with exception variable" do
      expect_offense(<<~RUBY)
        begin
          do_something
        rescue => e
        ^^^^^^^^^^^ Avoid bare `rescue` without specifying exception classes. Name the exception class(es) you intend to rescue (e.g., `rescue SpecificError`), or re-raise with a bare `raise`.
          handle_error(e)
        end
      RUBY
    end

    it "registers an offense for bare rescue in method definition" do
      expect_offense(<<~RUBY)
        def foo
          do_something
        rescue
        ^^^^^^ Avoid bare `rescue` without specifying exception classes. Name the exception class(es) you intend to rescue (e.g., `rescue SpecificError`), or re-raise with a bare `raise`.
          handle_error
        end
      RUBY
    end

    it "registers an offense for inline rescue modifier" do
      expect_offense(<<~RUBY)
        do_something rescue nil
                     ^^^^^^^^^^ Avoid bare `rescue` without specifying exception classes. Name the exception class(es) you intend to rescue (e.g., `rescue SpecificError`), or re-raise with a bare `raise`.
      RUBY
    end

    it "registers an offense for bare rescue in block" do
      expect_offense(<<~RUBY)
        items.each do |item|
          process(item)
        rescue
        ^^^^^^ Avoid bare `rescue` without specifying exception classes. Name the exception class(es) you intend to rescue (e.g., `rescue SpecificError`), or re-raise with a bare `raise`.
          log_error
        end
      RUBY
    end

    it "registers an offense for bare rescue in class body" do
      expect_offense(<<~RUBY)
        class Foo
          do_something
        rescue
        ^^^^^^ Avoid bare `rescue` without specifying exception classes. Name the exception class(es) you intend to rescue (e.g., `rescue SpecificError`), or re-raise with a bare `raise`.
          handle_error
        end
      RUBY
    end

    it "registers an offense for re-raising the rescued variable explicitly" do
      expect_offense(<<~RUBY)
        begin
          do_something
        rescue => e
        ^^^^^^^^^^^ Avoid bare `rescue` without specifying exception classes. Name the exception class(es) you intend to rescue (e.g., `rescue SpecificError`), or re-raise with a bare `raise`.
          raise e
        end
      RUBY
    end

    it "does not register an offense for StandardError, which Style/RescueStandardError covers" do
      expect_no_offenses(<<~RUBY)
        begin
          do_something
        rescue StandardError
          handle_error
        end
      RUBY
    end
  end

  context "when rescue contains a bare raise" do
    it "does not register an offense for bare rescue that re-raises" do
      expect_no_offenses(<<~RUBY)
        begin
          do_something
        rescue
          log_error
          raise
        end
      RUBY
    end

    it "does not register an offense for bare rescue with only raise" do
      expect_no_offenses(<<~RUBY)
        begin
          do_something
        rescue
          raise
        end
      RUBY
    end

    it "does not register an offense for bare rescue with raise in conditional" do
      expect_no_offenses(<<~RUBY)
        begin
          do_something
        rescue
          if should_reraise?
            raise
          end
        end
      RUBY
    end

    it "does not register an offense for bare rescue with variable and bare raise" do
      expect_no_offenses(<<~RUBY)
        begin
          do_something
        rescue => e
          log_error(e)
          raise
        end
      RUBY
    end

    it "registers an offense for raise with arguments (not a bare raise)" do
      expect_offense(<<~RUBY)
        begin
          do_something
        rescue
        ^^^^^^ Avoid bare `rescue` without specifying exception classes. Name the exception class(es) you intend to rescue (e.g., `rescue SpecificError`), or re-raise with a bare `raise`.
          raise CustomError, "message"
        end
      RUBY
    end

    it "registers an offense for raise with a single argument" do
      expect_offense(<<~RUBY)
        begin
          do_something
        rescue
        ^^^^^^ Avoid bare `rescue` without specifying exception classes. Name the exception class(es) you intend to rescue (e.g., `rescue SpecificError`), or re-raise with a bare `raise`.
          raise "error occurred"
        end
      RUBY
    end
  end

  context "with multiple rescue clauses" do
    it "registers an offense only for the bare rescue clause" do
      expect_offense(<<~RUBY)
        begin
          do_something
        rescue ArgumentError
          handle_argument_error
        rescue
        ^^^^^^ Avoid bare `rescue` without specifying exception classes. Name the exception class(es) you intend to rescue (e.g., `rescue SpecificError`), or re-raise with a bare `raise`.
          handle_other_error
        end
      RUBY
    end

    it "does not register an offense when all rescue clauses specify exceptions" do
      expect_no_offenses(<<~RUBY)
        begin
          do_something
        rescue ArgumentError
          handle_argument_error
        rescue RuntimeError
          handle_runtime_error
        end
      RUBY
    end
  end
end
