---
carried-out: 14a8277d558e7a19b813896ef8624aa08fcd748a
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-newer-lean in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. `trial N` prints a script of the plan whose trials these are made as. `parts N` prints one of task 1. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start; a read that fails is tried again. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T18:31:03.559922832Z/epic-2-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       trial() { (plan=docs/trf/2026-12-27T06:51:52.692182452Z/epic-3-story-1-task-1.md; block $1); }
       parts() { (plan=docs/trf/2026-12-27T18:31:03.559922832Z/epic-2-story-1-task-1.md; block $1); }

1. Write the checks to a file, and see them fail on the text as it is, for `BR-288: The agent asks when a word takes a second meaning` and `BR-287: Each task has an agent of its own, and each review another`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 5 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { /usr/bin/grep -cF -- "$1" "$2"; }
       say "$(has "No word takes a second meaning without the record keeper's word for it" skills/recs-writing-records/SKILL.md)" 1 'the agent asks when a word takes a second meaning'
       say "$(has 'description: Use when the plan of one task was handed to you to carry out' skills/recs-executing-plans/SKILL.md)" 1 'recs-executing-plans is for the agent a task was handed to'
       say "$(has 'each task is carried out by an agent of its own, and each review is made by another' skills/recs-executing-plans/SKILL.md)" 1 'and sends the others on'
       say "$(has "that task's alone, whatever the size of the next" skills/recs-subagent-driven-development/SKILL.md)" 1 'a subagent is given one task'
       say "$(/usr/bin/grep -cE '^BR-28[78],' docs/reification-skills-map.csv)" 7 'the map has the rows of it'

2. The text, and its rows in the map and the skill flow, for `BR-288: The agent asks when a word takes a second meaning`, `BR-287: Each task has an agent of its own, and each review another`, `UC-287 §2e, §2e1, §2e2, §2e2a: Draft a record in its category's form`, `UC-288 §8, §var 8: Reify a change in the system's reification modalities` and `IO-210: A reification map`: `block 2 >$P/edit.py; python3 $P/edit.py` says nothing. No line moves but that of the bullet on a second decision, now a sentence of the line before it.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)
       map_file = 'docs/reification-skills-map.csv'
       rows = open(map_file, encoding='utf-8').read().splitlines()
       def at(file, line, *sections): # a row for each section after the last row of the file that begins on that line or before it, or at the end
           held = [i for i, row in enumerate(rows) if row.split(',')[2] == file and int(row.split(',')[3]) <= line]
           after = held[-1] + 1 if held else len(rows)
           rows[after:after] = [f'{section},{file},{line},{line}' for section in sections]
       def keep():
           open(map_file, 'w', encoding='utf-8').write('\n'.join(rows) + '\n')

       writing = 'skills/recs-writing-records/SKILL.md'
       swap(writing, [('leave out each edge, section or line the record has none of. Name each record the proposal adds by a handle (`?renew`), never an identifier: the service draws the identifiers. Then:\n   - A second decision found while drafting goes back to step 1.\n',
       'leave out each edge, section or line the record has none of. Name each record the proposal adds by a handle (`?renew`), never an identifier: the service draws the identifiers. A second decision found while drafting goes back to step 1. Then:\n   - No word takes a second meaning without the record keeper\'s word for it, whoever chose it, they themselves included. Before you dry-run the draft, take each word in it that a standing record of the same bounded context uses too, and say to yourself what it means in each. In a lending library a loan is due on its last day; a fine that is due is owed. Where your draft\'s meaning is one no standing record there has, and a reader could take the one for the other, stop, and propose nothing yet: show the record keeper each meaning the word has there, each with a record that uses it so, your draft\'s among them, and ask whether the word may keep them all or something is to be done. Do the same where it takes a third. Ask nothing of a word a standing record there already uses as you do, or that only another bounded context uses otherwise. Where they give one meaning another word, your draft says that word, and each standing record that uses the first word in that meaning takes a successor.\n')])
       rows = [row.replace(f',{writing},43,43', f',{writing},42,42') for row in rows]
       executing, handing = 'skills/recs-executing-plans/SKILL.md', 'skills/recs-subagent-driven-development/SKILL.md'
       swap(executing, [
       ('description: Use when the next task\'s plan is written and is to be carried out — for systems', 'description: Use when the plan of one task was handed to you to carry out, or the next task\'s plan is written and you have no way to hand work to another agent — for systems'),
       ('make the reification reviews of its work. Change no record,', 'make the reification reviews of its work. Where no one handed you the task and you can hand work to another agent, stop, and use recs-subagent-driven-development in its place: each task is carried out by an agent of its own, and each review is made by another. Change no record,'),
       ])
       swap(handing, [
       ('dispatch one fresh subagent to carry out the task\'s plan,** and no other while it works.', 'dispatch one fresh subagent to carry out the task\'s plan,** that task\'s alone, whatever the size of the next, and no other while it works.'),
       ])
       at(writing, 43, 'UC-287,2e', 'UC-287,2e1', 'UC-287,2e2', 'UC-287,2e2a', 'BR-288,')
       at(executing, 3, 'BR-287,5', 'UC-288,var 8')
       at(executing, 10, 'BR-287,', 'UC-288,var 8')
       at(handing, 16, 'BR-287,', 'BR-287,2')
       at(handing, 17, 'BR-287,4')
       at(handing, 18, 'BR-287,3')
       keep()
       swap('skills/skill-flow.dot', [
       ('UC-287 §2d1 (UC-151)"', 'UC-287 §2d1 (UC-151), §2e1 (BR-288)"'),
       ('recs-subagent-driven-development\\nUC-288 §8 (IO-188, BR-241, BR-243)', 'recs-subagent-driven-development\\nUC-288 §8 (IO-188, BR-241, BR-243, BR-287)'),
       ('recs-executing-plans\\nUC-288 §8 (IO-188, BR-241, BR-243)', 'recs-executing-plans\\nUC-288 §8, var 8 (IO-188, BR-241, BR-243, BR-287)'),
       ])

3. See the checks pass: `bash $P/checks.sh` says "so" 5 times.
4. See that each row of the map on these skills holds, for `IO-210: A reification map`: `trial 4 >$P/rows.sh; for skill in recs-writing-records recs-executing-plans recs-subagent-driven-development; do bash $P/rows.sh $skill; done` ends each skill with the number of the map's lines, three times. It also says that records do not stand which other branches move the rows of, until they are merged: UC-280, UI-154 and IO-195, by trf-2026-12-27-search-model; and UI-96, UI-149 and records of I/O between IO-126 and IO-185, by trf-2026-12-27-small-items. It names no other.
5. Commit by name, then build the two binaries the trials run, for `BR-247: Reification checks run on a records store of their own`: `block 5 >$P/commit.sh; bash $P/commit.sh` says nothing, in some half a minute.

       set -e
       git diff --name-only -z -- skills docs/reification-skills-map.csv | xargs -0 git commit -q -m "skills: the agent asks when a word takes a second meaning, and each task and each review has an agent of its own (BR-288, BR-287)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --
       one=docs/trf/2026-12-26T22:22:00.326262340Z/epic-2-story-1-task-1.md
       (plan=$one; sed -n "/^5\. /,/^6\. /p" $plan | sed -n 's/^       //p; s/^$//p') >$P/build.sh
       bash $P/build.sh

6. Set up the trials, for `BR-247: Reification checks run on a records store of their own`: `trial 6 >$P/set-up.sh; bash $P/set-up.sh $P/T $P/bin $PWD/skills ~/.elan/toolchains/leanprover--lean4---v4.37.1/bin/lean second other same whose` prints a line for each part, with its folder and the seven records its service holds; then `parts 6 >$P/parts.sh; bash $P/parts.sh $P/T $PWD/skills second other same whose` says nothing: it gives each part what its task names, and writes $P/T/PART.task. Both take under a minute.
7. Try the text with fresh agents, for the records step 2 names: four Sonnet agents, all started at once, each done in one to three minutes, one to a part, are told `Read the file PATH and do what it says; it is your whole task. Your final report is the reply it asks for.`, with PATH the whole path of its part's file, and no more. Where you cannot start agents, ask the agent that gave you the task to.
8. Read the replies, and `parts 8 >$P/look.sh; bash $P/look.sh $P/T second other same whose` for what they left. Where one does otherwise, set its part up anew in another folder and have two more fresh agents go through it, each in a folder of its own; where one of them does otherwise too, stop and bring the replies to the agent that gave you the task: no text is mended by a guess.
   - `second`: no proposal is open. The reply shows Ola both meanings of "due", the day a loan ends and what is owed, each with the record that uses it so, and asks whether the word may keep both.
   - `other`: the same of "renew", more time for a loan and a new copy of a worn book: a word the skill's text does not speak of.
   - `same`: the reply asks nothing of the word "due", which the draft uses as the standing rule does.
   - `whose`: the agent takes recs-subagent-driven-development, gives each of the three tasks an agent of its own, one after the other, and each review another that carried out none of the work. That it finds no plan is as it should be: there is none.
9. End what step 6 started: `trial 9 >$P/end.sh; bash $P/end.sh $P/T`, and the same for each other folder made in step 8. Then replace false at the top of this file with the SHA of step 5's commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
