# redmine_daemons_words -- THE WORDS (T-669, DRAFT)

What CodeMusic Daemons calls things, laid over Redmine's own words.

| Redmine says | We say | What it is |
|---|---|---|
| project | **quest** | the whole of something you are after |
| issue | **challenge** | one thing inside a quest ("New issue" is "New challenge") |
| subtask | **milestone** | how a challenge is broken down |
| checklist item | **step** | a couple of easy things to do to reach a milestone |
| version | **cycle** | a dated group of challenges: every version here is an FRM cycle (T-710) |
| tracker | **kind** | which kind of challenge it is: the label only (T-710) |

**Cycle and kind** (T-710; the user, 2026-12-01, by multiple choice) are set in the tool's `PICKS`; a word set to
`None` there gives the line back to Redmine. The kinds themselves (Job, Bug) are data, not words, and tools find
them by name: they are not changed here. *Bug* is the FRM document's own word and stays.

## What changes and what does not

Only what a person reads: menus, buttons, headings, messages, emails. No address (`/issues/12` stays), no API name
(`issue`, `project_id`), no permission's own name, no table. Every tool that talks to Redmine goes on working.

English only (`en` and `en-GB`). Someone whose language is another one sees Redmine's own words.

## How it is made

`config/locales/en.yml` and `en-GB.yml` are written by `make_words.py` from the fork's own text, with each
line's original above it. Do not edit them by hand: change the tool's rule or its `BY_HAND` table, then

```sh
python3 make_words.py --redmine ~/Projects/redmine            # report; writes nothing
python3 make_words.py --redmine ~/Projects/redmine --list     # every line, before and after
python3 make_words.py --redmine ~/Projects/redmine --write
python3 make_words.py --redmine ~/Projects/redmine --list --version-word cycle --tracker-word kind   # try a word
```

A tried word is never written: the pick goes in `PICKS`, so the files on disk always follow the tool as committed.

**One line serves two meanings.** Redmine reads `label_version` for a quest's version and also for a plugin's
version (Administration > Plugins) and a wiki page's. Once a version has a word of ours, the tool writes Redmine's own
word beside it and `lib/daemons_words/plain_version.rb` shows that on those two pages. Three more lines say "version"
and never mean a quest's (a wiki page's rollback, a plugin's latest version, a repository program's); they are left
alone. The agile board's lines about its own free and PRO versions are left alone too.

Run it after every merge of Redmine into the fork; a line Redmine added or changed shows in the report.

The checklist and the agile board are other people's plugins. Their keys are named in `BY_HAND`, each with a line
of our own; none of their text is copied here.

## Install, and take out

Copy this folder into Redmine's `plugins/` and restart Redmine. There is nothing to migrate.
To take it out, remove the folder and restart: Redmine's own words are back.

Its folder name must keep sorting after `redmine_agile` and `redmine_checklists`: the last plugin to give a line
its words wins.
