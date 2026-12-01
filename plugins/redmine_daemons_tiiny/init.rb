# THE TIINY IN REDMINE (T-661; the user, 2026-11-27 and 2026-11-30). DRAFT.
#
# A ticket fleshed out by the house's model -- a fuller description, what would show it done, what is still to decide --
# shown as a DRAFT the reader edits and accepts as a note, or not; and ASK THE TIINY, a question answered from a
# project's tickets. The work itself lives in EUDAIMONIA (its /api/tiiny/flesh and /api/tiiny/ask, daemons-eudaimonia
# src/tiiny.ts): this plugin is only the door, asking with the reader's own Redmine key, so nothing here has to move at
# the cut-over (the user, 2026-11-30: EUDAIMONIA is the core Redmine moves into). It keeps no table and no state.
require_relative 'lib/redmine_daemons_tiiny/hooks'
require_relative 'lib/redmine_daemons_tiiny/eudaimonia'

Redmine::Plugin.register :redmine_daemons_tiiny do
  name 'CodeMusic Daemons: the Tiiny'
  author 'CodeMusic'
  description 'Flesh out a ticket, or ask a project a question, with the house model. The work is done by ' \
              'EUDAIMONIA; this is its door (DRAFT).'
  version '0.1.0'
  url 'https://github.com/CodeMusic/daemons-redmine'
  requires_redmine version_or_higher: '6.1.0'

  settings default: { 'eudaimonia_url' => 'http://host.docker.internal:4741' }, partial: 'settings/tiiny'

  project_module :tiiny do
    permission :ask_tiiny, { tiiny: [:flesh, :accept, :ask] }, read: true
  end
  menu :project_menu, :tiiny, { controller: 'tiiny', action: 'ask' },
       caption: :label_tiiny_ask, after: :activity, param: :project_id
end
