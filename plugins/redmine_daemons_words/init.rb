# THE WORDS of CodeMusic Daemons (T-669; the user, 2026-11-29). DRAFT words.
#
# A project is a QUEST, an issue is a CHALLENGE, a subtask is a MILESTONE and a line of a checklist is a STEP.
# This plugin is words only: config/locales/ is laid over Redmine's own text -- no table, no address or API name
# changes. Take the folder away and restart, and Redmine's words are back. Its one piece of code
# (lib/daemons_words/plain_version.rb, T-710) keeps Redmine's word "Version" on two pages once a version has a word
# of ours, and does nothing until then.
#
# Its folder name sorts after redmine_agile and redmine_checklists on purpose: Redmine loads plugins in that
# order, and the last file to give a line its words wins.
Redmine::Plugin.register :redmine_daemons_words do
  name 'CodeMusic Daemons: the words'
  author 'CodeMusic'
  description 'Quest, challenge, milestone, step: what CodeMusic Daemons calls a project, an issue, a subtask ' \
              'and a line of a checklist. Words only (DRAFT).'
  version '0.1.0'
  url 'https://github.com/CodeMusic/daemons-redmine'
  requires_redmine version_or_higher: '6.1.0'
end

unless Redmine::I18n.ancestors.include?(DaemonsWords::PlainVersion)
  Redmine::I18n.prepend(DaemonsWords::PlainVersion)
end
