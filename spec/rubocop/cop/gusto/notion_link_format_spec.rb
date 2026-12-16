# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Gusto::NotionLinkFormat, :config do
  it "registers an offense for a www.notion.so link in a comment" do
    expect_offense(<<~RUBY)
      # See https://www.notion.so/931ad673c6c283f8a17a811b1b97e8c9
            ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `https://app.notion.com/p/<Page-Title>-<id>` instead of a `notion.so` link.
    RUBY
  end

  it "registers an offense for a notion.so link in a string" do
    expect_offense(<<~RUBY)
      DOCS = "https://notion.so/Some-Page-931ad673c6c283f8a17a811b1b97e8c9"
              ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `https://app.notion.com/p/<Page-Title>-<id>` instead of a `notion.so` link.
    RUBY
  end

  it "registers an offense for an app.notion.com link without a slug" do
    expect_offense(<<~RUBY)
      # See https://app.notion.com/p/931ad673c6c283f8a17a811b1b97e8c9
            ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Add the page title to the link: `https://app.notion.com/p/<Page-Title>-<id>`.
    RUBY
  end

  it "registers an offense for a slugless link that has a block anchor" do
    expect_offense(<<~RUBY)
      # See https://app.notion.com/p/931ad673c6c283f8a17a811b1b97e8c9#37ead673c6c28190ae1cc3fe58274649
            ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Add the page title to the link: `https://app.notion.com/p/<Page-Title>-<id>`.
    RUBY
  end

  it "registers an offense for each link in a file" do
    expect_offense(<<~RUBY)
      # https://www.notion.so/931ad673c6c283f8a17a811b1b97e8c9
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `https://app.notion.com/p/<Page-Title>-<id>` instead of a `notion.so` link.
      # https://app.notion.com/p/931ad673c6c283f8a17a811b1b97e8c9
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Add the page title to the link: `https://app.notion.com/p/<Page-Title>-<id>`.
    RUBY
  end

  it "does not register an offense for a link with a slug" do
    expect_no_offenses(<<~RUBY)
      # See https://app.notion.com/p/Writing-a-Ruby-Test-Dockerfile-for-Buildkite-931ad673c6c283f8a17a811b1b97e8c9
    RUBY
  end

  it "does not register an offense for a slugged link with a block anchor" do
    expect_no_offenses(<<~RUBY)
      # See https://app.notion.com/p/Tests-in-CI-51aad673c6c2839180fe8103f6bae977#37ead673c6c28190ae1cc3fe58274649
    RUBY
  end

  it "does not register an offense for unrelated links" do
    expect_no_offenses(<<~RUBY)
      # See https://example.com/notion.so
    RUBY
  end
end
