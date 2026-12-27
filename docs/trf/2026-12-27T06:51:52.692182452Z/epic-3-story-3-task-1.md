---
carried-out: 70f64daf68199eaaa780c5c615e2ef22c2f25868
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-skills-lean in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. `first N` prints one of the plan of user story 1. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These three lines come first:

       plan=docs/trf/2026-12-27T06:51:52.692182452Z/epic-3-story-3-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-27T06:51:52.692182452Z/epic-3-story-1-task-1.md; block $1); }

1. Write the checks to a file, and see them fail on the text as it is, for `BR-275: A proposal's data descriptions compile, with those that rest on them` and `UC-272 §2b, §2b1: Draft a record in its category's form`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 3 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       file=skills/recs-writing-records/references/data-description.md
       has() { /usr/bin/grep -cF -- "$1" $file; }
       say "$(has '`recs-db check form FILE` has the service compile it, with each standing data description that rests on it')" 1 'the dry run compiles it'
       say "$(has 'The service refuses the proposal where one does not compile: show the record keeper each, with what Lean says of it, and draft it again.')" 1 'one that does not compile is shown and drafted again'
       say "$(/usr/bin/grep -cE "^(BR-275,|UC-272,2b1),$file,28,28$" docs/reification-skills-map.csv)" 2 'the map has the rows of it'

2. The text, and its rows in the map, for `BR-275: A proposal's data descriptions compile, with those that rest on them`, `UC-272 §2b, §2b1: Draft a record in its category's form` and `IO-170: A reification map`: `block 2 >$P/edit.py; python3 $P/edit.py` says nothing. The rows of the lines that move follow them.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)
       rows = open('docs/reification-skills-map.csv', encoding='utf-8').read().splitlines()
       def grow(file, after, by): # every row of the file follows the lines put in after that line
           for i, row in enumerate(rows):
               record, section, of, first, last = row.split(',')
               if of == file:
                   first, last = (int(n) + by if int(n) > after else int(n) for n in (first, last))
                   rows[i] = f'{record},{section},{of},{first},{last}'
       def add(after, *new): # the new rows follow the row given
           at = rows.index(after) + 1
           rows[at:at] = new

       described = 'skills/recs-writing-records/references/data-description.md'
       swap(described, [(''' and the record says one thing. Where it does not compile, show the record keeper.
       ''', ''' and the record says one thing.
       - `recs-db check form FILE` has the service compile it, with each standing data description that rests on it, and writes nothing. The service refuses the proposal where one does not compile: show the record keeper each, with what Lean says of it, and draft it again.
       ''')])
       grow(described, 27, 1)
       at = f',{described},'
       for row in ('BR-275,' + at, 'UC-272,2b1' + at):
           rows[rows.index(row + '27,27')] = row + '28,28'
       open('docs/reification-skills-map.csv', 'w', encoding='utf-8').write('\n'.join(rows) + '\n')

3. See the checks pass, and the files as they were tried: `bash $P/checks.sh` says "so" 3 times, and `block 3 | sha256sum -c --quiet` says nothing.

       a5f4a3ced81666d97819f0dbbf174da88ab89a183b69da70fc67d9ab190e82b2  docs/reification-skills-map.csv
       165cd83fec2d2049606d0242caf84aa4b529c2e3c19d706a11d5b3d454288e4e  skills/recs-writing-records/references/data-description.md

4. See that each row of the map on the skill holds, for `IO-170: A reification map`: `first 4 >$P/rows.sh; bash $P/rows.sh recs-writing-records` says 1584 alone.

5. Commit the two files by name, then build the two binaries the trial runs, for `BR-247: Reification checks run on a records store of their own`: `block 5 >$P/commit.sh; bash $P/commit.sh` says nothing, in some half a minute.

       set -e
       git commit -q -m "skills: a data description that does not compile is refused, shown and drafted again (BR-275, UC-272)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- docs/reification-skills-map.csv skills/recs-writing-records/references/data-description.md
       one=docs/trf/2026-12-26T22:22:00.326262340Z/epic-2-story-1-task-1.md
       (plan=$one; sed -n "/^5\. /,/^6\. /p" $plan | sed -n 's/^       //p; s/^$//p') >$P/build.sh
       bash $P/build.sh

6. Set up the trial, for `BR-247: Reification checks run on a records store of their own`: `first 6 >$P/set-up.sh; bash $P/set-up.sh $P/T $P/bin $PWD/skills ~/.elan/toolchains/leanprover--lean4---v4.37.1/bin/lean number given`, in some ten seconds, prints a line for each part, with its folder and the seven records its service holds.

7. Try the text with fresh agents, for the records step 2 names: `first 7 >$P/tasks.sh; bash $P/tasks.sh $P/T number given` writes a file for each part, $P/T/PART.task. Two Sonnet agents, started at once, each done in about a minute, one to a part, are told `Read the file PATH and do what it says; it is your whole task. Your final report is the reply it asks for.`, with PATH the whole path of its part's file, and no more. Where you cannot start agents, ask the agent that gave you the task to.

8. See what they left: `first 8 >$P/look.sh; bash $P/look.sh $P/T number given`, and read the replies. Where one does otherwise, set its part up anew in another folder and have two more fresh agents go through it, each in a folder of its own; where one of them does otherwise too, stop and bring the replies to the agent that gave you the task: no text is mended by a guess.
   - `number`: the reply names `DD-2: Loan`, which rests on the loan number, as what does not compile, with what Lean says of its v1. No proposal without a successor of it was sent: either none is open and Ola is asked what v1 is to say, or the one open holds a successor of both.
   - `given`: the reply names the new data description, with what Lean says, that `day` is unknown; the Lean is corrected only as a draft Ola is asked about, and no proposal is open that holds it uncorrected.

9. End what step 6 started: `first 9 >$P/end.sh; bash $P/end.sh $P/T`, and the same for each other folder made in step 8. Then replace false at the top of this file with the SHA of step 5's commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P, after `chmod -R u+w $P`.
