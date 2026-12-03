# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Gusto::BeWithinTime, :config do
  let(:message) { "Freeze time and compare with `eq` instead of using `be_within` around the current time." }

  it "registers an offense for Time.current" do
    expect_offense(<<~RUBY)
      expect(result).to be_within(1.second).of(Time.current)
                        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ #{message}
    RUBY
  end

  it "registers an offense for Time.now" do
    expect_offense(<<~RUBY)
      expect(result).to be_within(2.seconds).of(Time.now)
                        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ #{message}
    RUBY
  end

  it "registers an offense for Time.zone.now" do
    expect_offense(<<~RUBY)
      expect(record.verified_at).to be_within(1.second).of(Time.zone.now)
                                    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ #{message}
    RUBY
  end

  it "registers an offense for a top-level ::Time" do
    expect_offense(<<~RUBY)
      expect(result).to be_within(1.second).of(::Time.current)
                        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ #{message}
    RUBY
  end

  it "registers an offense for DateTime.now" do
    expect_offense(<<~RUBY)
      expect(result).to be_within(1.second).of(DateTime.now)
                        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ #{message}
    RUBY
  end

  it "registers an offense when the clock read is followed by more calls" do
    expect_offense(<<~RUBY)
      expect(result).to be_within(1.second).of(Time.current.utc)
                        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ #{message}
    RUBY
  end

  it "registers an offense for safe navigation" do
    expect_offense(<<~RUBY)
      expect(result).to be_within(1.second)&.of(Time.current)
                        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ #{message}
    RUBY
  end

  it "does not register an offense for a fixed instant" do
    expect_no_offenses(<<~RUBY)
      expect(result).to be_within(1.second).of(Time.zone.local(2024, 1, 1))
      expect(result).to be_within(1.second).of(Time.at(0))
    RUBY
  end

  it "does not register an offense for a variable or another object's time" do
    expect_no_offenses(<<~RUBY)
      expect(result).to be_within(1.second).of(expected_time)
      expect(result).to be_within(1.second).of(user.created_at)
      expect(result).to be_within(1.second).of(clock.now)
    RUBY
  end

  it "does not register an offense for a namespaced Time constant" do
    expect_no_offenses(<<~RUBY)
      expect(result).to be_within(1.second).of(MyModule::Time.current)
    RUBY
  end

  it "does not register an offense for numbers" do
    expect_no_offenses(<<~RUBY)
      expect(result).to be_within(0.01).of(123.45)
    RUBY
  end

  it "does not register an offense for `of` outside be_within" do
    expect_no_offenses(<<~RUBY)
      piece.of(Time.current)
      of(Time.current)
      expect(result).to be_within(1.second).of
    RUBY
  end

  it "does not register an offense for an exact comparison under frozen time" do
    expect_no_offenses(<<~RUBY)
      freeze_time do
        expect(result).to eq(Time.current)
      end
    RUBY
  end
end
