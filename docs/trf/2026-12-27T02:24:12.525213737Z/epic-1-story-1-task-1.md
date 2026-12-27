---
carried-out: 3880edd14405041503ec17a5f974a9339e57471e
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-kickstart-story-4, on the branch trf-2026-12-27-kickstart-story-4, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T02:24:12.525213737Z/epic-1-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see them fail on the text as it is, for `UC-269 §4, §4b1, §7, §9, §9a, §10, §11: Start a system's records from its reification`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 8 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       SKILL=skills/recs-kickstart/SKILL.md SEED=skills/recs-kickstart/agents-seed.md
       has() { say "$(/usr/bin/grep -cF -- "$1" $SKILL)" 1 "$2"; }
       say "$(sed -n 's/^\([0-9]\)\. \*\*\([^*,.]*\).*/\1 \2/p' $SKILL | tail -n 4 | paste -sd';')" '6 AGENTS;7 The copy;8 The records;9 Hand over the follow-ups' 'AGENTS.md, the version files and the copy come before the records, and the list of changes last'
       has 'tell the record keeper the place the service answers at and which records it holds, ask nothing, and stop.' 'where the service holds records, the agent says which and where, and stops'
       say "$(/usr/bin/grep -c "are this system's records\|an earlier session\|take up an open proposal" $SKILL)" 0 'nothing is left of a start on records held already'
       has 'one line, the version `recs-db since 1970-01-01T00:00:00.000000000Z` now prints first.' 'a version file holds the version before the first record change, whatever it is'
       has 'both come in 8 with the use case' 'the names wait for the step of the records'
       has 'tell them that no copy was made from here, and go on to 8.' 'with a service on another machine the start goes on'
       say "$(/usr/bin/grep -c 'the records are started\|records were started' $SEED)" 0 "a system's AGENTS.md does not say that its records are started before they are"
       say "$(cat docs/reification-skills-map.csv skills/skill-flow.dot | /usr/bin/grep -c 'UC-267\|rk_267')" 0 'the map and the skill flow do not name the withdrawn record'

2. The skill's text, the seed and the skill flow, for `UC-269: Start a system's records from its reification`: the paragraphs of the four last steps change places, with new numbers and the words that follow from the order. `block 2 >$P/edit.py; python3 $P/edit.py` says nothing.

       def swap(path, *pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, old[:80], text.count(old))
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)
       SKILL, SEED = 'skills/recs-kickstart/SKILL.md', 'skills/recs-kickstart/agents-seed.md'
       lines = open(SKILL, encoding='utf-8').read().splitlines(True)
       at = lambda head: next(i for i, l in enumerate(lines) if l.startswith(head))
       a, b, c, d, e = at('6. **The records'), at('7. **AGENTS.md'), at('8. **Hand over'), at('9. **The copy'), at('## What Comes')
       lines[a:e] = lines[b:c] + lines[d:e - 1] + lines[a:b] + lines[c:d] + ['\n']
       open(SKILL, 'w', encoding='utf-8').write(''.join(lines))
       swap(SKILL,
         ('7. **AGENTS.md and', '6. **AGENTS.md and'), ('9. **The copy.** Last, back the records up,', '7. **The copy.** Back the records up from the first day,'),
         ('6. **The records, one', '8. **The records, one'), ('8. **Hand over', '9. **Hand over'),
         (' Keep the version on the first line the first of them prints, for 7.', ''), ('and both come in 6 with', 'and both come in 8 with'),
         ("show the record keeper what they name, ask whether these are this system's records, and wait. Where they are, go on, take up an open proposal first, and propose none of them again. Where they are not, say that another system's service answers at that place, and stop.",
          'this skill has nothing to start: tell the record keeper the place the service answers at and which records it holds, ask nothing, and stop.'),
         ('one line, the version before the first record change of this start: the one you kept in 3, or `1970-01-01T00:00:00.000000000Z` where the records 3 named are from an earlier session of it; a version file that is there already stays as it is.', 'one line, the version `recs-db since 1970-01-01T00:00:00.000000000Z` now prints first.'),
         ('make none, and tell them that no copy was made from here; the records are started.', 'make none, tell them that no copy was made from here, and go on to 8.'))
       swap(SEED, ('- Its records were started from commit', '- Its records are started from commit'), ('says. Read no more of that skill: the records are started.', 'says, and read no more of that skill.'))
       FLOW = 'skills/skill-flow.dot'
       swap(FLOW,
         ('§4a2 (IO-186), §4b1, §4b2a1\\n', '§4a2 (IO-186), §4b1\\n'),
         ('§6, §7 (BR-245), §8 (BR-258, IO-171, IO-196), §9a1, §10, §11, §11a, §11b1"', '§6, §7 (BR-258, IO-171, IO-196), §8a1, §9, §9a, §9b1, §10 (BR-245), §11"'),
         ('domain-name-analyzer-prompt.md\\nUC-267 §6, §7"', 'domain-name-analyzer-prompt.md\\nUC-267 §6, §10"'),
         ('failure-text-analyzer-prompt.md\\nUC-267 §7"', 'failure-text-analyzer-prompt.md\\nUC-267 §10"'),
         ('kick_domain  [kind=delegate, style=dashed, label="UC-267 §6, §7"', 'kick_domain  [kind=delegate, style=dashed, label="UC-267 §6, §10"'),
         ('kick_failure [kind=delegate, style=dashed, label="UC-267 §7"', 'kick_failure [kind=delegate, style=dashed, label="UC-267 §10"'),
         ('label="UC-267 §7 (UC-188)"', 'label="UC-267 §10 (UC-188)"'))
       text = open(FLOW, encoding='utf-8').read()
       open(FLOW, 'w', encoding='utf-8').write(text.replace('UC-267', 'UC-269').replace('rk_267', 'rk_269'))

3. The rows of the reification map, for `IO-170: A reification map`: each row that names UC-267 takes the key the step has in UC-269, and each row on a paragraph that moved takes its line; the four rows on records held already go, and the one on the version kept in 3. `block 3 >$P/map.py; python3 $P/map.py` says nothing.

       MAP, SKILL = 'docs/reification-skills-map.csv', 'skills/recs-kickstart/SKILL.md'
       keys = {'7': '10', '8': '7', '9': '8', '9a': '8a', '9a1': '8a1', '10': '11', '11': '9', '11a': '9a', '11b': '9b', '11b1': '9b1'}
       lines = {32: 27, 34: 28, 27: 29, 28: 30, 29: 31, 30: 32, 31: 33, 33: 34}
       gone = [['UC-267', '4b2'], ['UC-267', '4b2a'], ['UC-267', '4b2a1']]
       rows = [r.split(',') for r in open(MAP, encoding='utf-8').read().splitlines()]
       rows = [r for r in rows if r[:2] not in gone and r[:3] != ['UC-188', '2b1', SKILL] and r[:4] != ['UC-267', '8', SKILL, '22']]
       for r in rows:
           if r[0] == 'UC-267':
               r[0], r[1] = 'UC-269', keys.get(r[1], r[1])
           if r[2] == SKILL:
               r[3], r[4] = (str(lines.get(int(n), int(n))) for n in r[3:])
       at = next(i for i, r in enumerate(rows) if r[2] == SKILL)
       skill = sorted((r for r in rows if r[2] == SKILL), key=lambda r: int(r[3]))
       rows = [r for r in rows if r[2] != SKILL]
       rows[at:at] = skill
       open(MAP, 'w', encoding='utf-8').write(''.join(','.join(r) + '\n' for r in rows))

4. See the checks pass, and the files as they were tried: `bash $P/checks.sh` says "so" 8 times, and `block 4 | sha256sum -c --quiet` says nothing.

       6bb859bcc35cc435bf665a54d731ed937c87d4bb90d68061612202874936aea7  docs/reification-skills-map.csv
       4d8708dbdc338be8efd5f9ffb925aa63273a60e0394a289b28a1a138fe1a879a  skills/recs-kickstart/SKILL.md
       c7d69789e5057ef328903efe03f4f957ca5a460e2f9fbf78074ab397923d5694  skills/recs-kickstart/agents-seed.md
       653d54c750900f29ac5337ea90ed1ef35af77f427d7e24a14eb4d77332079850  skills/skill-flow.dot

5. See that each row of the map on recs-kickstart, but for the one of UC-262 that epic 2 moves, names a record that stands, a section it has and lines its file has, and that no row is there twice: `block 5 >$P/rows.sh; bash $P/rows.sh` says 1553 alone.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/" && $1 != "UC-262"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd recs_db && /home/stag/src/workbench/recs-files-relatedb/recs_db/recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension|Interest|Variation) / { s = $0; sub(/^(Section|Step|Extension|Interest|Variation) /, "", s); if (index(s, k ":") == 1 || index(s, k " (") == 1) f = 1 } index($0, k ". ") == 1 || index($0, "- " k ": ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

6. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 6 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add docs/reification-skills-map.csv skills/recs-kickstart/SKILL.md skills/recs-kickstart/agents-seed.md skills/skill-flow.dot
       git commit -q -m "skills: kickstart starts only where there are no records, and AGENTS.md, the version files and the copy come first (UC-269)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out:$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: kickstart where there are no records, epic 1, user story 1, task 1 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
