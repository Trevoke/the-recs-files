---
carried-out: 34c158bcd4b12c182fc8bf391e30178314645c50
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-placement-tests, on the branch trf-2026-12-27-placement-tests, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T18:12:03.457342200Z/epic-1-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see them fail on the text as it is, for `BR-285: The first placement test that holds gives a record its category`, `UL-154: Placement tests` and `UC-283 §2, §2a, §2a1: Create a proposal`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 8 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       WRITE=skills/recs-writing-records/SKILL.md KICK=skills/recs-kickstart/SKILL.md MAP=docs/reification-skills-map.csv
       step() { sed -n '/^1\. \*\*Place it/,/^2\. /p' $WRITE; }
       say "$(step | grep -o 'Split it first, where it holds two decisions')" 'Split it first, where it holds two decisions' 'what is to be recorded is split before it is placed'
       say "$(step | sed -n 's/^   \([1-7]\)\. .*/\1/p' | paste -sd' ')" '1 2 3 4 5 6 7' 'the placement tests are seven, in order'
       say "$(step | grep '^   [1-7]\. ' | grep -oE '\((UL|BC|UC|SG|ADR|IO|DD|PERF|BR)\)|a UI record' | paste -sd' ')" '(UL) (BC) (UC) a UI record (SG) (ADR) (IO) (DD) (PERF) (BR)' 'they give the ten categories, in the order of BR-285'
       say "$(step | grep -c 'the architectural decision does not cite it')" 1 'which of the two records cites the other'
       say "$(grep -rc 'two placement tests\|change of reification\|Only a pattern the reification follows' skills | grep -vc ':0$')" 0 'nothing is left of the two tests'
       say "$(grep -c 'or of the record that says what holds' $KICK)" 1 'an architectural decision goes with the record it says the why of'
       say "$(cat $MAP skills/skill-flow.dot README.md | grep -c 'UC-193\|UL-83')" 0 'no place cites the withdrawn records'
       say "$(grep -c '^BR-285,' $MAP)" 3 'the map has the rows of BR-285'

2. The text, the rows of the map, the skill flow and README.md, for the records of step 1, `BR-228: A record holds one decision`, `BR-227: A record has edges only to its category and those it points to` and `IO-170: A reification map`. Each section of UC-283 has the key it had in UC-193; the rows of the lines after step 1 follow them. `block 2 >$P/edit.py; python3 $P/edit.py` says nothing.

       def swap(path, *pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, old[:80], text.count(old))
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)
       WRITE, KICK = 'skills/recs-writing-records/SKILL.md', 'skills/recs-kickstart/SKILL.md'
       lines = open(WRITE, encoding='utf-8').read().splitlines(True)
       at = next(i for i, l in enumerate(lines) if l.startswith('1. **Place it.**'))
       lines[at] = '''1. **Place it.** Split it first, where it holds two decisions, each of which could change while the other does not. Most hold one. Three are easily missed:
          - why one way was taken over another that would work, and what it costs, beside what now holds;
          - the very words a person reads, or the very way something is written for a program to read, inside a rule or a step;
          - what a word means, beside what is said with it.

          What only completes the rest stays with it: a condition, an exception, what becomes of whatever breaks a rule. A reason that weighs no other way makes no record.

          Then ask of each record, in this order. The first yes is its category:
          1. Does it say what a word means? A term (UL). Or what one part of the work, with a language of its own, is there for? A bounded context (BC).
          2. Does it say what someone, or the system, does to reach a goal, step after step, or what is done when a step goes otherwise, as when a wait runs out? A use case (UC).
          3. Does it say what a person is shown? What a reply or a screen tells them, or a part of one: a UI record. How one building block looks or is worded, whatever reply or screen it stands in: a style guide record (SG).
          4. Is it something those who use the system cannot observe: how the inside is built, or why it was made this way and not another? An architectural decision (ADR).
          5. Does it say how a file, a text or a message is written, what stands in it, in what order and with what marks? An I/O record (IO). Or which parts one thing has, however it is written, and what each may hold? A data description (DD).
          6. Does it say how long a use case may take to reach its goal, or how often it happens? A performance record (PERF).
          7. Otherwise it says what must hold, or what follows from what, on every occasion and between one thing and another: a business rule (BR).

          Where why a way was taken is split from what now holds, the record of what holds cites the architectural decision in what it says (`…, as [[?why]] gives`), where its category points to one, and the architectural decision does not cite it. Where the tests do not settle the category, ask the record keeper which category it goes in, with what each test found.
       '''
       open(WRITE, 'w', encoding='utf-8').write(''.join(lines))
       swap(WRITE, ('Use case (UC), business rule (BR), architectural decision (ADR), data description (DD), I/O record (IO), UI record (UI), style guide record (SG), performance record (PERF), ubiquitous language record (UL), bounded context (BC). `recs-db projection KIND` lists a category\'s standing records, and with `--proposed` its proposed ones.',
         'The ten categories are those of step 1 below, each with its prefix. `recs-db projection PREFIX` lists a category\'s standing records, and with `--proposed` its proposed ones.'))
       swap(KICK, ('with the successor of the use case whose step cites it; one proposal may hold several.', 'with the successor of the use case whose step cites it, or of the record that says what holds, where it says why; one proposal may hold several.'),
         ('Only a pattern the reification follows, and why, is an architectural decision.', 'Only what those who use the system cannot observe, how its inside is built or why it was made this way, is an architectural decision.'))

       README, DOT = 'README.md', 'skills/skill-flow.dot'
       swap(README, ('`UC-193: Create a proposal`', '`UC-283: Create a proposal`'))
       swap(DOT, ('(UC-193, UC-192, UC-281)', '(UC-283, UC-192, UC-281)'))

       MAP = 'docs/reification-skills-map.csv'
       rows = [r.split(',') for r in open(MAP, encoding='utf-8').read().splitlines()]
       grown = lines[at].count('\n') - 1  # the lines step 1 has gained
       last = at + 1 + grown
       for r in rows:
           r[0] = {'UC-193': 'UC-283', 'UL-83': 'UL-154'}.get(r[0], r[0])
           if r[2] == WRITE:
               first, end = int(r[3]), int(r[4])
               r[3], r[4] = str(first + grown if first > at + 1 else first), str(end + grown if end >= at + 1 else end)
       def after(row, *new):
           i = rows.index(row.split(',')) + 1
           rows[i:i] = [n.split(',') for n in new]
       rows[rows.index(['UC-283', '2a1', WRITE, str(at + 1), str(last)])][3] = str(last)
       after(f'UL-154,,{WRITE},{at + 1},{last}', f'BR-285,,{WRITE},{at + 1},{last}', f'BR-228,,{WRITE},{at + 1},{at + 6}', f'BR-227,,{WRITE},{last},{last}')
       after(f'UC-283,5,{KICK},33,33', f'BR-285,,{KICK},33,33')
       after(f'UC-283,2,{KICK},58,58', f'BR-285,,{KICK},58,58')
       open(MAP, 'w', encoding='utf-8').write(''.join(','.join(r) + '\n' for r in rows))

3. See the checks pass, and the files as they were tried: `bash $P/checks.sh` says "so" 8 times, and `block 3 | sha256sum -c --quiet` says nothing. The sums are those of the branch as it left congruence at debdc795; where another change has been merged into it since, the map or README.md may differ, and nothing else.

       cb7116a242051f16c39318c49009c73fe5a6688ab410a61ff2082b1e0cdcd367  README.md
       bbf3689dc64a9bfdce84ac3fec7f52132a0254d033f029cd2b6bd86750a26e14  docs/reification-skills-map.csv
       868549b19aa356935296b7e091d6a9b71978d8a3eec0f860f00cac743a8e4f1e  skills/recs-kickstart/SKILL.md
       fa2806f14b61a407289bad9d403f29c486b3f4ede4d9161cea3fb2c58b8ed6a3  skills/recs-writing-records/SKILL.md
       d435e47a21fc69f2dcc52ca3fce1ccc17a24995908a7e23d30bfaf1f5d28c5b2  skills/skill-flow.dot

4. See that each row of the map on the two skills names a record that stands, a section it has and lines its file has, and that no row is there twice: `block 4 >$P/rows.sh; bash $P/rows.sh` says 1608 alone, five more than before step 2.

       map=docs/reification-skills-map.csv main=/home/stag/src/workbench/recs-files-relatedb/recs_db
       awk -F, '$3 == "skills/recs-writing-records/SKILL.md" || $3 == "skills/recs-kickstart/SKILL.md"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd $main && ./recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension|Interest|Variation|Example) / { s = $0; sub(/^(Section|Step|Extension|Interest|Variation|Example) /, "", s); if (index(s, k ":") == 1 || index(s, k " (") == 1) f = 1 } index($0, k ". ") == 1 || index($0, "- " k ": ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

5. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 5 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add skills/recs-writing-records/SKILL.md skills/recs-kickstart/SKILL.md skills/skill-flow.dot docs/reification-skills-map.csv README.md
       git commit -q -m "skills: what is to be recorded is split, then placed by the first of seven placement tests that holds (BR-285, UL-154, UC-283)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out: false$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: the placement tests, epic 1, user story 1, task 1 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
