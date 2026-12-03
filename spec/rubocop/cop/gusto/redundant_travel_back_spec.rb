# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Gusto::RedundantTravelBack, :config do
  let(:message) { "`travel_back` already runs after every example; remove it from this `after` hook." }

  it "registers an offense in a bare after hook" do
    expect_offense(<<~RUBY)
      after { travel_back }
              ^^^^^^^^^^^ #{message}
    RUBY
  end

  it "registers an offense in after(:each) and after(:example)" do
    expect_offense(<<~RUBY)
      after(:each) do
        travel_back
        ^^^^^^^^^^^ #{message}
      end

      after(:example) do
        cleanup
        travel_back()
        ^^^^^^^^^^^^^ #{message}
      end
    RUBY
  end

  it "registers an offense in an after hook with metadata" do
    expect_offense(<<~RUBY)
      after(slow: true) { travel_back }
                          ^^^^^^^^^^^ #{message}
    RUBY
  end

  it "registers an offense when nested inside the hook" do
    expect_offense(<<~RUBY)
      context "when time travels" do
        after do
          records.each { travel_back }
                         ^^^^^^^^^^^ #{message}
        end
      end
    RUBY
  end

  it "does not register an offense in a context-scoped after hook" do
    expect_no_offenses(<<~RUBY)
      before(:all) { travel_to(Time.zone.local(2024, 1, 1)) }
      after(:all) { travel_back }
      after(:context) { travel_back }
    RUBY
  end

  it "does not register an offense for the bootstrap's config.after" do
    expect_no_offenses(<<~RUBY)
      RSpec.configure do |config|
        config.after { travel_back }
      end
    RUBY
  end

  it "does not register an offense outside an after hook" do
    expect_no_offenses(<<~RUBY)
      before { travel_back }

      it "travels" do
        travel_to(1.day.from_now)
        travel_back
      end

      def reset_clock
        travel_back
      end
    RUBY
  end

  it "does not register an offense for a travel_back with a receiver" do
    expect_no_offenses(<<~RUBY)
      after { clock.travel_back }
    RUBY
  end
end
