# frozen_string_literal: true

# A version by another word (T-710). Redmine reads one line, label_version, for a quest's version and also for a
# plugin's version (Administration > Plugins) and a wiki page's (its annotate page). On those two pages Redmine's
# own word is kept, from the line make_words.py writes beside ours. With no word picked for a version that line is
# not there, and this changes nothing.
module DaemonsWords
  module PlainVersion
    PAGES = %w[admin wiki].freeze
    LINE = :label_daemons_words_plain_version

    def l(*args)
      return ::I18n.t(LINE) if args.size == 1 && args.first == :label_version && daemons_words_plain_page? && ::I18n.exists?(LINE)

      super
    end

    private

    # true on the Plugins page and a wiki page: asked of the page's controller, from a view or from the controller
    def daemons_words_plain_page?
      page = respond_to?(:controller) ? controller : self
      page.respond_to?(:controller_name) && PAGES.include?(page.controller_name.to_s)
    end
  end
end
