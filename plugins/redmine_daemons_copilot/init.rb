# THE COPILOT (T-662; the user, 2026-11-27 and 2026-11-30). DRAFT.
#
# A conversation with one daemon in a pane on the right of every project page: a daemon of the team's (each user's Daemon
# field) or any daemon by its number, its sprite shown as you talk, about the ticket or the project the page is on. The
# conversations are EUDAIMONIA's, not Redmine's: its /api/copilot/* keeps each person's talks privately and the hub thinks
# as the daemon, in the companion's own persona. This plugin is only the door, asking with the reader's own Redmine key;
# it keeps no table and no state, so nothing here has to move at the cut-over.
require_relative 'lib/redmine_daemons_copilot/eudaimonia'
require_relative 'lib/redmine_daemons_copilot/hooks'

Redmine::Plugin.register :redmine_daemons_copilot do
  name 'CodeMusic Daemons: the copilot'
  author 'CodeMusic'
  description 'Talk with a daemon about the ticket or project you are on, in a pane at the right. The talks are ' \
              "EUDAIMONIA's, the daemon the companion's; this is the door (DRAFT)."
  version '0.1.0'
  url 'https://github.com/CodeMusic/daemons-redmine'
  requires_redmine version_or_higher: '6.1.0'

  settings default: { 'eudaimonia_url' => 'http://host.docker.internal:4741' }, partial: 'settings/copilot'

  project_module :copilot do
    permission :talk_with_daemons, { copilot: [:say, :talks, :talk] }, read: true
  end
end
