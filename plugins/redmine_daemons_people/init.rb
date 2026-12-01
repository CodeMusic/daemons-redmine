# CodeMusic Daemons: people (T-671, DRAFT). A user is made as an AI agent or a person, and its picture is its daemon,
# picked from pictures as the game offers a choice, or a picture of its own, taken with the camera or chosen from a
# file. See README.md.
Redmine::Plugin.register :redmine_daemons_people do
  name 'CodeMusic Daemons: people'
  author 'CodeMusic'
  description 'A user is an AI agent or a person, and its picture is its daemon or a picture of its own (DRAFT).'
  version '0.1.0'
  url 'https://github.com/CodeMusic/daemons-redmine'
  requires_redmine version_or_higher: '6.1.0'
end

# init.rb runs inside to_prepare (Redmine::PluginLoader), so Redmine's own classes may be named here.
DaemonsPeople.install
