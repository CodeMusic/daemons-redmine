# daemons-redmine

The plugins and themes of **CodeMusic Daemons**: [CodeMusic/redmine](https://github.com/CodeMusic/redmine), a fork of
[Redmine](https://github.com/redmine/redmine) kept close to upstream. They turn it into an abstract management system
with daemon copilots, where a project is a quest, its tickets are challenges, a challenge is broken into milestones and
a milestone into steps. A project can be a software project, a life, a weight goal, shows to watch or recipes. Each one gets its own
dashboards and front ends, with n8n behind them.

**Plugins first.** Our features live here as Redmine plugins and themes, so the fork can keep taking Redmine's own
releases with a plain merge. The fork's own code changes only where a plugin cannot reach, and each such change is
kept small and noted.

## Layout

```
plugins/   one folder per Redmine plugin (redmine_<name>), each with its own init.rb
themes/    one folder per theme; CodeMusic-Daemons/build.sh lays ours over RE-classic-r6
```

## Built

| Ticket | What |
|---|---|
| T-669 | THE WORDS: quest, challenge, milestone, step -- `plugins/redmine_daemons_words` (DRAFT) |
| T-710 | THE WORDS, the ones not named: a version is a cycle, and the label Tracker says kind -- the same plugin (DRAFT) |
| T-671 | PEOPLE: a user is a person or an AI agent, and its picture is its daemon or a picture of its own -- `plugins/redmine_daemons_people` (DRAFT) |

## Planned

| Ticket | What |
|---|---|
| T-660 | the CODEMUSIC DAEMONS theme |
| T-661 | the Tiiny: flesh out a ticket, ASK THE PROJECT |
| T-662 | THE COPILOT: talk with a daemon about a project, feature or ticket |
| T-663 | THE ROUND TABLE: up to four seats, turns, mentions, leaving and joining |
| T-664 | CLARIFY: one describes, the other asks, until it is understood |
| T-665 | the stage and the bubbles: sprites, talking, walking on and off, speech on or off |
| T-666 | a shared persona library: a daemon's INDEX entry becomes how it thinks, talks and sounds |

The tickets live in the DAEMONS project's Redmine; this repo is part of the DAEMONS family.

## Rules

- **Nothing personal** goes in this repository, and no key or password.
- **No bought plugin** (RedmineUP's Agile PRO and the like) is ever committed here. Install those beside ours.
- Every change to a live Redmine is rehearsed first on a copy of its database.

## Licence

GPL-2.0-or-later, as Redmine is.
