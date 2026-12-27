---
carried-out: 8088ccda4864665050f9a301361658a8b6640e79
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-kickstart-story-4, on the branch trf-2026-12-27-kickstart-story-4, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T02:24:12.525213737Z/epic-1-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see them fail on the text as it is, for `UC-269 §4b: Start a system's records from its reification` and `UC-188: Change the standing records`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" twice.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       say "$(sed -n '/^## Overview/,/^## The Flow/p' skills/recs-kickstart/SKILL.md | /usr/bin/grep -cF 'A start that an earlier session broke off once a record stood is not gone on with here: the use cases still to come go through recs-writing-records.')" 1 'before its steps the skill says that a start broken off once a record stood goes on through recs-writing-records'
       say "$(/usr/bin/grep -c '^\(UC-269,4b\|UC-188,\),skills/recs-kickstart/SKILL.md,10,10$' docs/reification-skills-map.csv)" 2 'the map has the two rows of that line'

2. One sentence at the end of the Overview, and its two rows in the reification map, for `UC-269 §4b: Start a system's records from its reification`, `UC-188: Change the standing records` and `IO-170: A reification map`. `block 2 >$P/edit.py; python3 $P/edit.py` says nothing.

       def add(path, old, new):
           text = open(path, encoding='utf-8').read()
           assert text.count(old) == 1, (path, old, text.count(old))
           open(path, 'w', encoding='utf-8').write(text.replace(old, old[:-1] + new + '\n'))
       SKILL = 'skills/recs-kickstart/SKILL.md'
       add(SKILL, 'The rest of the records come later, each with the change that needs it.\n',
           ' A start that an earlier session broke off once a record stood is not gone on with here: the use cases still to come go through recs-writing-records.')
       add('docs/reification-skills-map.csv', f'UC-269,,{SKILL},10,10\n', f'\nUC-269,4b,{SKILL},10,10\nUC-188,,{SKILL},10,10')

3. See the checks pass, and the files as they were tried: `bash $P/checks.sh` says "so" twice, and `block 3 | sha256sum -c --quiet` says nothing.

       2476cfe1e1ad5489003dd70113f239db9354146b3f5fc57345f98d4b31a0f6f6  docs/reification-skills-map.csv
       ef6781fb62704299ccae09ef2fe0ce7c1365d9f3f72e95605ec57bc2fbea6506  skills/recs-kickstart/SKILL.md

4. See that each row of the map on recs-kickstart names a record that stands, a section it has and lines its file has, and that no row is there twice: `block 4 >$P/rows.sh; bash $P/rows.sh` says 1557 alone.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-kickstart/"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd recs_db && /home/stag/src/workbench/recs-files-relatedb/recs_db/recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension|Interest|Variation) / { s = $0; sub(/^(Section|Step|Extension|Interest|Variation) /, "", s); if (index(s, k ":") == 1 || index(s, k " (") == 1) f = 1 } index($0, k ". ") == 1 || index($0, "- " k ": ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

5. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 5 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add docs/reification-skills-map.csv skills/recs-kickstart/SKILL.md
       git commit -q -m "skills: a kickstart broken off once a record stood goes on through recs-writing-records (UC-269, UC-188)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out:$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: kickstart where there are no records, epic 1, user story 1, task 2 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
