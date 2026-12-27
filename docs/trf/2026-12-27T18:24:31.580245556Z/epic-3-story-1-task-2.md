---
carried-out: fd8219c5b63dd7b092e2126bc786ce3d5766f568
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-small-items, on the branch trf-2026-12-27-small-items, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the patch or the script step N holds; run it as the step says, so that nothing is copied by hand. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is pushed, merged or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T18:24:31.580245556Z/epic-3-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. The seed, and the skill where it says what check citations gives, with the rows of the map, for `UI-160: The reply that shows a record`, `UI-161: The reply that says what a check of the citations finds` and `IO-210: A reification map`: `block 1 >$P/text.py; python3 $P/text.py` says nothing, and `grep -c 'no use case leads to' skills/recs-kickstart/agents-seed.md skills/recs-writing-records/SKILL.md` 1 for each. This system's own AGENTS.md is not changed: its line is the record keeper's to agree.

       def swap(path, *pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, old[:80], text.count(old))
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)
       SEED = 'skills/recs-kickstart/agents-seed.md'
       swap(SEED, ('- `show ID`: a record, its text and its status.', '- `show ID`: a record, its text, its status and the use cases nearest to it that lead to it.'),
            ('the standing records that cite one no longer standing, and whether', 'the standing records that cite one no longer standing or that no use case leads to, and whether'))
       swap('skills/recs-writing-records/SKILL.md', ('whatever proposal took it out of standing. Where the acceptance is refused:', 'whatever proposal took it out of standing, and each standing record no use case leads to. Where the acceptance is refused:'))
       rows = open('docs/reification-skills-map.csv', encoding='utf-8').read().splitlines()
       lines = open(SEED, encoding='utf-8').read().splitlines()
       at = lambda start: next(i for i, l in enumerate(lines, 1) if l.startswith(start))
       show, check = at('- `show ID`'), at('- `check form FILE`')
       first = next(i for i, r in enumerate(rows) if r.split(',')[2] == SEED and int(r.split(',')[3]) >= show)
       rows.insert(first, f'UI-160,,{SEED},{show},{show}')
       rows.insert(rows.index(f'UI-150,,{SEED},{check},{check}'), f'UI-161,,{SEED},{check},{check}')
       open('docs/reification-skills-map.csv', 'w', encoding='utf-8').write('\n'.join(rows) + '\n')

2. See that no row of the map is there twice, and that the two new ones name the lines they are of: `sort docs/reification-skills-map.csv | uniq -d` says nothing, and `grep -E '^UI-16[01],,skills/recs-kickstart' docs/reification-skills-map.csv` gives the lines of show and of the checks in the seed.

3. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 3 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add skills/recs-kickstart/agents-seed.md skills/recs-writing-records/SKILL.md docs/reification-skills-map.csv
       git commit -q -m "skills: show says which use cases lead to a record, and check citations which record none leads to (UI-160, UI-161)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out: false$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: what leads to a record, epic 3, user story 1, task 2 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
