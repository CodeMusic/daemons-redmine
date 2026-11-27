# daemons-redmine -- working agreement

Plugins and themes for CodeMusic/redmine (a fork of Redmine kept near upstream). The design, tickets (T-658..T-666)
and rules live in the DAEMONS repo; read its CLAUDE.md and the ticket before writing code here.

- **Plugins first**: a feature is a plugin under `plugins/redmine_<name>/` or a theme under `themes/<name>/`. Touch the
  fork's own code only when a plugin cannot reach, and say why in the ticket.
- **Public repo: nothing personal, no key, no bought plugin's code.**
- Target Redmine 6.1 (Rails 7.2, Ruby 3.4, Propshaft assets, SVG icons).
- The live Redmine is roverbyteseer's `~/musai-services` (container redmine-app, MySQL). Rehearse every install on a
  throwaway MySQL loaded from `redmine/backup.sh`'s latest dump; remove only your own containers (`docker rm -v`),
  never prune.
- `docker exec` into Redmine needs `SECRET_KEY_BASE=$REDMINE_SECRET_KEY_BASE`; plugins migrate with
  `bundle exec rake redmine:plugins:migrate RAILS_ENV=production`.
- DAEMONS is said DAY-mons: never write the frightening word it is taken for.
