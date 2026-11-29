#!/usr/bin/env python3
"""make_words.py -- THE WORDS of CodeMusic Daemons (T-669; the user, 2026-11-29). DRAFT words.

Redmine says project, issue, subtask. CodeMusic Daemons says:

    a QUEST       what Redmine calls a project
    a CHALLENGE   what Redmine calls an issue ("New issue" becomes "New challenge")
    a MILESTONE   what Redmine calls a subtask: how a challenge is broken down
    a STEP        one line of a milestone's checklist (by hand, in BY_HAND: the checklist is another plugin's)

A version keeps its name in this pass. Only what a person reads changes: no address, no API name, no table, no
permission's own name, so every tool that talks to Redmine goes on working.

This tool reads Redmine's own English text from the fork and writes, for each line that says one of those words, the
same line in ours -- into this plugin's config/locales/, which Redmine lays over its own. Run it again after every
merge of Redmine into the fork: a new or changed line upstream then shows in the report.

    python3 make_words.py --redmine ~/Projects/redmine            # report; writes nothing
    python3 make_words.py --redmine ~/Projects/redmine --write    # write config/locales/en.yml and en-GB.yml
    python3 make_words.py --redmine ~/Projects/redmine --list     # every line, before and after

Needs PyYAML to read; what it writes is plain YAML with each line's original above it.
"""
import argparse
import json
import os
import re
import subprocess
import sys

import yaml

HERE = os.path.dirname(os.path.abspath(__file__))
LANGS = ['en', 'en-GB']

# Never reworded: a value's name (%{project}), a tag, an address.
KEEP = re.compile(r'(%\{[^}]*\}|<[^>]*>|https?://\S+)')

# (pattern, singular, plural). Longest first, so "subproject" is not read as "project".
NOUNS = [
    (r'sub-?project', 'subquest'),
    (r'project', 'quest'),
    (r'parent task', 'parent challenge'),
    (r'sub-?task', 'milestone'),
    (r'issue', 'challenge'),
]
NOUN = re.compile(r'\b(' + '|'.join(p for p, _ in NOUNS) + r')(s?)\b', re.I)
ARTICLE = re.compile(r'\b(an)(\s+)(?=issues?\b)', re.I)

# Lines written by hand, by key: where the rule's answer reads badly, and the words of two other plugins, the
# checklist and the agile board. Those two are not ours: only their keys are named here, each with a line of our
# own, and none of their text is copied.
BY_HAND = {
    'project_module_issue_tracking': 'Challenges',
    'label_issue_tracking': 'Challenges',
    'label_issue_new': 'New challenge',
    'label_subtask_plural': 'Milestones',
    'button_add_subtask': 'Add milestone',
    'label_parent_task_attributes': "A challenge's own dates and progress",
    'label_parent_task_attributes_derived': 'Worked out from its milestones',
    'label_parent_task_attributes_independent': 'Set by hand, whatever its milestones say',
    'field_parent_issue': 'Part of',
    'field_parent_issue_subject': 'Part of (subject)',
    'label_reported_issues': 'Challenges I added',
    'text_issue_added': 'Challenge %{id} has been added by %{author}.',
    'setting_display_subprojects_issues': "Show subquests' challenges on their main quest by default",
    'setting_related_issues_default_columns': 'Related challenges and milestones list defaults',

    # The checklist plugin's keys (redmine_checklists): a checklist is a milestone's steps.
    'label_checklist': 'Steps',
    'label_checklist_plural': 'Steps',
    'field_checklist': 'Steps',
    'label_checklist_item': 'Step',
    'label_checklist_section': 'Section of steps',
    'label_checklist_updated': 'Step changed',
    'label_checklist_status': 'Step status',
    'label_checklist_save_log': "Save changes to the challenge's history",
    'label_checklist_done_ratio': "Set the challenge's percent done",
    'label_checklists_must_be_completed': 'Every step must be done before a challenge can be closed',
    'label_checklist_block_issue_closing': 'Block closing the challenge',
    'label_checklist_template': 'Set of steps',
    'label_checklist_templates': 'Sets of steps',
    'label_checklist_new_checklist_template': 'New set of steps',
    'permission_view_checklists': 'See the steps',
    'permission_done_checklists': 'Tick a step',
    'permission_edit_checklists': 'Change the steps',
    'label_cf_checklist_non_unique_subject_error': 'No two steps can be the same',
    'label_cf_checklist_blank_subject_error': 'A step cannot be blank',

    # The agile board's keys (redmine_agile): its cards are challenges.
    'label_agile_board_more_issues': 'More challenges',
    'error_agile_status_transition': "Can't change the challenge's status",
    'error_agile_version_transition': "Can't change the challenge's version",
    'label_agile_issue_id': 'Challenge ID',
    'label_agile_charts_issues_burndown': 'Challenges burndown',
    'label_agile_charts_burnup': 'Challenges burnup',
    'label_agile_charts_number_of_issues': 'Number of challenges',
    'label_agile_charts_average_number_of_issues': 'Average number of challenges',
    'label_agile_time_reports_items_limit': 'Most challenges in a chart made from time entries',
    'label_agile_issue_priority_colors': 'Challenge priority colors',
    'label_agile_coloured_issue_cards': 'Coloured challenge cards',
    'label_agile_no_version_issues': 'Challenges without version',
    'label_agile_no_sprint_issues': 'Challenges without sprint',
    'label_agile_minimize_closed': 'Minimize closed challenges',
    'label_agile_hide_closed_issues_data': "Hide closed challenges' data",
    'label_agile_sub_issues': 'Milestones',
    'label_agile_has_sub_issues': 'Has milestones',
    'label_agile_add_new_issue': '+ ADD NEW CHALLENGE',
    'label_agile_edit_issue': 'Edit challenge',
    'label_agile_board_search_backlog_issues': 'Search backlog challenges',
    'label_agile_sprint_errors_open_issues': 'A sprint with open challenges cannot be closed',
    'label_agile_sprint_sharing_hierarchy': 'With quest hierarchy',
    'label_agile_sprint_sharing_tree': 'With quest tree',
    'label_agile_sprint_sharing_system': 'With all quests',
}

# Lines the rule would change that must stay Redmine's: none yet. A key listed here is left alone.
LEAVE = set()


def like(src, word):
    """word, written as src was: ISSUE, Issue or issue."""
    if len(src) > 1 and src.isupper():
        return word.upper()
    if src[:1].isupper():
        return word[:1].upper() + word[1:]
    return word


def reword(text):
    """One line of Redmine's, in our words. What KEEP matches is never touched."""
    out = []
    for i, part in enumerate(KEEP.split(text)):
        if i % 2:  # a kept piece
            out.append(part)
            continue
        part = ARTICLE.sub(lambda m: like(m.group(1), 'a') + m.group(2), part)

        def swap(m):
            for pattern, ours in NOUNS:
                if re.fullmatch(pattern, m.group(1), re.I):
                    return like(m.group(1), ours) + m.group(2)
            return m.group(0)
        out.append(NOUN.sub(swap, part))
    return ''.join(out)


def leaves(node, path=()):
    """Every line of text in a locale file, with the keys that lead to it."""
    if isinstance(node, dict):
        for key, value in node.items():
            yield from leaves(value, path + (str(key),))
    elif isinstance(node, str):
        yield path, node


def source(redmine, rev, lang):
    text = subprocess.run(['git', '-C', os.path.expanduser(redmine), 'show', '%s:config/locales/%s.yml' % (rev, lang)],
                          check=True, capture_output=True, text=True).stdout
    return yaml.safe_load(text)[lang]


def ours(tree):
    """{keys: (was, now)} for every line that changes, in the file's own order."""
    changed = {}
    for path, was in leaves(tree):
        if path[-1] in LEAVE:
            continue
        now = BY_HAND.get(path[-1]) if len(path) == 1 else None
        if now is None:
            now = reword(was)
        if now != was:
            changed[path] = (was, now)
    return changed


BARE = re.compile(r'^[A-Za-z_][A-Za-z0-9_-]*$')
YAML_WORDS = {'y', 'n', 'yes', 'no', 'on', 'off', 'true', 'false', 'null', '~'}


def key(name):
    return name if BARE.match(name) and name.lower() not in YAML_WORDS else json.dumps(name)


def page(lang, rev_name, changed, extra):
    lines = [
        '# THE WORDS of CodeMusic Daemons (T-669; DRAFT). Made by make_words.py from Redmine\'s own %s.yml' % lang,
        '# (%s): do not edit by hand -- change the tool\'s rules or its BY_HAND table and run it again.' % rev_name,
        '# Each line has Redmine\'s own above it.',
        key(lang) + ':',
    ]
    open_path = ()
    for path, (was, now) in changed.items():
        for depth in range(len(path) - 1):
            if open_path[:depth + 1] != path[:depth + 1]:
                lines.append('  ' * (depth + 1) + key(path[depth]) + ':')
        open_path = path[:-1]
        pad = '  ' * len(path)
        lines.append(pad + '# was: ' + ' / '.join(was.splitlines()))
        lines.append(pad + key(path[-1]) + ': ' + json.dumps(now, ensure_ascii=False))
    if extra:
        lines.append("  # Other plugins' keys (the checklist, the agile board), each with a line of our own.")
        for name, now in extra.items():
            lines.append('  ' + key(name) + ': ' + json.dumps(now, ensure_ascii=False))
    return '\n'.join(lines) + '\n'


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n\n')[0])
    ap.add_argument('--redmine', required=True, help="a checkout of the fork (CodeMusic/redmine)")
    ap.add_argument('--rev', default='origin/codemusic', help="the revision to read (default origin/codemusic)")
    ap.add_argument('--write', action='store_true')
    ap.add_argument('--list', action='store_true', help="print every line, before and after")
    args = ap.parse_args()

    rev = subprocess.run(['git', '-C', os.path.expanduser(args.redmine), 'rev-parse', '--short=10', args.rev],
                         check=True, capture_output=True, text=True).stdout.strip()
    rev_name = 'CodeMusic/redmine %s %s' % (args.rev.split('/')[-1], rev)
    wrote = False
    for lang in LANGS:
        tree = source(args.redmine, args.rev, lang)
        changed = ours(tree)
        top = {path[0] for path, _ in leaves(tree) if len(path) == 1}
        extra = {name: now for name, now in BY_HAND.items() if name not in top}  # another plugin's keys
        text = page(lang, rev_name, changed, extra)
        assert yaml.safe_load(text)[lang], 'what was written does not read back'
        target = os.path.join(HERE, 'config', 'locales', lang + '.yml')
        old = open(target).read() if os.path.exists(target) else ''
        by_hand = sum(1 for path in changed if len(path) == 1 and path[0] in BY_HAND)
        print('%s: %d of %d lines change (%d by hand), %d of another plugin%s' % (
            lang, len(changed), sum(1 for _ in leaves(tree)), by_hand, len(extra),
            '' if text == old else ' -- the file on disk differs'))
        if args.list:
            for path, (was, now) in changed.items():
                print('  %s\n      - %s\n      + %s' % ('.'.join(path), ' / '.join(was.splitlines()), ' / '.join(now.splitlines())))
        if args.write and text != old:
            os.makedirs(os.path.dirname(target), exist_ok=True)
            with open(target + '.tmp', 'w') as f:
                f.write(text)
            os.replace(target + '.tmp', target)
            wrote = True
            print('  wrote', os.path.relpath(target, HERE))
    if not args.write:
        print('report only: nothing written')
    elif not wrote:
        print('nothing to write')


if __name__ == '__main__':
    sys.exit(main())
