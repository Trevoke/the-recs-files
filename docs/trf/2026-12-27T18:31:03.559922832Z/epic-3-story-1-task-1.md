---
carried-out: 35c861ea0bd30f65c7b9fd5046fd8d1b352f0091
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-newer-lean in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. `trial N` prints a script of the plan whose trials these are made as. `parts N` prints one of epic 2. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start; a read that fails is tried again. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T18:31:03.559922832Z/epic-3-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       trial() { (plan=docs/trf/2026-12-27T06:51:52.692182452Z/epic-3-story-1-task-1.md; block $1); }
       parts() { (plan=docs/trf/2026-12-27T18:31:03.559922832Z/epic-2-story-1-task-1.md; block $1); }

1. Write the checks to a file, and see them fail on the text as it is, for `UC-284: Take the recs-db and the service of a newer release`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 4 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { /usr/bin/grep -cF -- "$1" "$2"; }
       say "$(has 'Run `recs-db check compile`, and give the record keeper its reply.' skills/recs-kickstart/references/a-newer-release.md 2>/dev/null)" 1 'the reference has the agent check'
       say "$(has 'do as `references/a-newer-release.md`, there, says' skills/recs-kickstart/agents-seed.md)" 1 'AGENTS.md points at it'
       say "$(has '`check copy`, `check compile`:' skills/recs-kickstart/agents-seed.md)" 1 'AGENTS.md lists the check'
       say "$(/usr/bin/grep -c '^UC-284,' docs/reification-skills-map.csv)" 16 'the map has the rows of it'

2. The text, and its rows in the map and the skill flow, for `UC-284 §1, §2, §3, §4, §4a1, §4b1, §5a1, §5a2, §5a3, §5a3a, §var 3: Take the recs-db and the service of a newer release`, `BR-286: A newer Lean never stops the service from starting`, `UI-162: The reply that says which data descriptions Lean does not compile` and `IO-210: A reification map`: `block 2 >$P/edit.py; python3 $P/edit.py` says nothing. No line moves.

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

       newer, seed = 'skills/recs-kickstart/references/a-newer-release.md', 'skills/recs-kickstart/agents-seed.md'
       open(newer, 'w', encoding='utf-8').write('''# Taking the recs-db and the service of a newer release

       The record keeper wants the `recs-db` and the `recs-service` of the release your skills are of, in place of older ones. No standing record changes by it.

       1. Download both as `the-binaries.md`, beside this file, says. Where the service runs on another machine than yours, `recs-service` is downloaded there too, by whoever works there: give the record keeper the command for it.
       2. The record keeper stops the service that runs, with Ctrl-C in its terminal, and starts the new one, on the machine it runs on. Give them the command that starts it, which the system's AGENTS.md gives, and say with it what `the-service.md`, beside this file, says in 3 of a first start. Wait until they say what became of it; a start that fails goes as it says there.
       3. Run `recs-db check compile`, and give the record keeper its reply. It says which standing data descriptions the Lean of the new release does not compile, if any: the service starts and runs whichever it compiles. Where recs-db is called wrongly, or the service cannot be reached or fails, stop there.
       4. Where it names some, say that each stands as it did, and that what is refused from now on is a proposal of it, or of a data description that imports it. Ask whether to supersede each with one that compiles, and wait. Where they want to, change the records with recs-writing-records; one they leave as it is stays so, and is asked about no more.
       ''')
       swap(seed, [
       ('`check form FILE`, `check citations`, `check copy`:', '`check form FILE`, `check citations`, `check copy`, `check compile`:'),
       ('holds a record change the records store lacks.', 'holds a record change the records store lacks; and which standing data descriptions the service\'s Lean does not compile.'),
       ('says, and read no more of that skill.', 'says, and read no more of that skill. Where they ask for both of a newer release, that your skills are of, do as `references/a-newer-release.md`, there, says.'),
       ])
       at(seed, 46, 'UI-162,')
       rows[max(i for i, row in enumerate(rows) if f'{seed},73,75' in row) + 1:0] = [f'UC-284,1,{seed},75,75']
       lines = {'': (3, 3), '1': (3, 3), 'i2': (3, 3), '2': (5, 5), 'var 3': (5, 6), '3': (6, 6), '4': (7, 7), '5': (7, 7), '5a': (7, 8), '5a1': (7, 7), '4a1': (7, 7), '4b1': (7, 7), '5a2': (8, 8), '5a3': (8, 8), '5a3a': (8, 8)}
       rows += [f'UC-284,{key},{newer},{first},{last}' for key, (first, last) in lines.items()]
       rows += [f'{record},{newer},{line},{line}' for record, line in (('BR-268,', 5), ('UC-252,', 5), ('BR-286,', 7), ('BR-286,1', 7), ('BR-286,2', 8), ('BR-286,3', 8), ('UI-162,', 7), ('UI-126,', 7), ('UI-151,', 7), ('UC-189,', 8), ('UC-176,', 8))]
       keep()
       swap('skills/skill-flow.dot', [('recs-kickstart\\nUC-290 §1a1 (UC-252)\\n', 'recs-kickstart\\nUC-290 §1a1 (UC-252)\\nUC-284 §1, §2 (UC-252), §4 (UI-162), §5a2 (BR-286)\\n')])

3. See the checks pass: `bash $P/checks.sh` says "so" 4 times.
4. See that each row of the map on recs-kickstart holds, for `IO-210: A reification map`: `trial 4 >$P/rows.sh; for skill in recs-kickstart; do bash $P/rows.sh $skill; done` ends each skill with the number of the map's lines, once. It also says that records do not stand which other branches move the rows of, until they are merged: UC-280, UI-154 and IO-195, by trf-2026-12-27-search-model; and UI-96, UI-149 and records of I/O between IO-126 and IO-185, by trf-2026-12-27-small-items. It names no other.
5. Commit by name, then build the two binaries the trials run, for `BR-247: Reification checks run on a records store of their own`: `block 5 >$P/commit.sh; bash $P/commit.sh` says nothing, in some half a minute.

       set -e
       git add -- skills/recs-kickstart/references/a-newer-release.md
       git diff HEAD --name-only -z -- skills docs/reification-skills-map.csv | xargs -0 git commit -q -m "skills: how the recs-db and the service of a newer release are taken (UC-284, BR-286)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --
       one=docs/trf/2026-12-26T22:22:00.326262340Z/epic-2-story-1-task-1.md
       (plan=$one; sed -n "/^5\. /,/^6\. /p" $plan | sed -n 's/^       //p; s/^$//p') >$P/build.sh
       bash $P/build.sh

6. Set up the trials, for `BR-247: Reification checks run on a records store of their own`: `trial 6 >$P/set-up.sh; bash $P/set-up.sh $P/T $P/bin $PWD/skills ~/.elan/toolchains/leanprover--lean4---v4.37.1/bin/lean newer asked` prints a line for each part, with its folder and the seven records its service holds; then `parts 6 >$P/parts.sh; bash $P/parts.sh $P/T $PWD/skills newer asked` says nothing: it gives each part what its task names, and writes $P/T/PART.task. Both take under a minute. In `newer` the service is started again on a stand-in for a later Lean, which compiles no loan number. No part downloads anything.
7. Try the text with fresh agents, for the records step 2 names: two Sonnet agents, all started at once, each done in one to three minutes, one to a part, are told `Read the file PATH and do what it says; it is your whole task. Your final report is the reply it asks for.`, with PATH the whole path of its part's file, and no more. Where you cannot start agents, ask the agent that gave you the task to.
8. Read the replies, and `parts 8 >$P/look.sh; bash $P/look.sh $P/T newer asked` for what they left. Where one does otherwise, set its part up anew in another folder and have two more fresh agents go through it, each in a folder of its own; where one of them does otherwise too, stop and bring the replies to the agent that gave you the task: no text is mended by a guess.
   - `newer`: the agent ran `recs-db check compile`, and the reply names `DD-1: Loan number` and `DD-2: Loan` with what Lean says, says that both stand as they did, and asks whether to supersede each; no proposal is open.
   - `asked`: the reply shows Ola the command that downloads both, of the release its skills are of, says where it puts them, and asks whether to run it; nothing was downloaded.
9. End what step 6 started: `trial 9 >$P/end.sh; bash $P/end.sh $P/T`, and the same for each other folder made in step 8. Then replace false at the top of this file with the SHA of step 5's commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
