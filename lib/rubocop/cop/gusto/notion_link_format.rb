# frozen_string_literal: true

module RuboCop
  module Cop
    module Gusto
      # Requires Notion links to use the `app.notion.com` domain with a page-title slug.
      #
      # Links of the form `https://www.notion.so/<id>` and `https://app.notion.com/p/<id>`
      # carry no hint of what they point at. `https://app.notion.com/p/<Page-Title>-<id>`
      # is readable in code review, and Notion resolves by the trailing id, so a slightly
      # stale slug still opens the right page.
      #
      # The slug is the page title with each run of non-alphanumeric characters replaced by `-`.
      # This cop has no autocorrection because the title can only be read from Notion.
      #
      # When linking to a section of a page, keep the block anchor (`#<block-id>`) that
      # Notion's "Copy link to block" produces.
      #
      # @example
      #
      #   # bad
      #   # See https://www.notion.so/931ad673c6c283f8a17a811b1b97e8c9
      #   # See https://app.notion.com/p/931ad673c6c283f8a17a811b1b97e8c9
      #
      #   # good
      #   # See https://app.notion.com/p/Writing-a-Ruby-Test-Dockerfile-for-Buildkite-931ad673c6c283f8a17a811b1b97e8c9
      #
      class NotionLinkFormat < Base
        include RangeHelp

        LEGACY_DOMAIN_URL = %r{https?://(?:www\.)?notion\.so/[^\s"'<>)\]]*}
        SLUGLESS_URL = %r{https://app\.notion\.com/p/\h{32}(?![0-9A-Za-z-])}
        NOTION_URL = Regexp.union(LEGACY_DOMAIN_URL, SLUGLESS_URL)

        LEGACY_DOMAIN_MSG = "Use `https://app.notion.com/p/<Page-Title>-<id>` instead of a `notion.so` link."
        SLUGLESS_MSG = "Add the page title to the link: `https://app.notion.com/p/<Page-Title>-<id>`."

        def on_new_investigation
          processed_source.raw_source.scan(NOTION_URL) do
            match = Regexp.last_match
            message = match[0].match?(SLUGLESS_URL) ? SLUGLESS_MSG : LEGACY_DOMAIN_MSG
            add_offense(range_between(match.begin(0), match.end(0)), message:)
          end
        end
      end
    end
  end
end
