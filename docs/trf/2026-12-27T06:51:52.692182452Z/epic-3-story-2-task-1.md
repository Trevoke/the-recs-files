---
carried-out: 39f7eab5d26dc6b0c92ae6e5945c6204bab0b9cd
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-skills-lean in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. `first N` prints one of the plan of user story 1. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These three lines come first:

       plan=docs/trf/2026-12-27T06:51:52.692182452Z/epic-3-story-2-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-27T06:51:52.692182452Z/epic-3-story-1-task-1.md; block $1); }

1. Write the checks to a file, and see them fail on the text as it is, for `UC-273 §8: Find what a proposal changes`, `ADR-195 §Decision, §Consequences: Move an edge to a superseded record's successor, in place`, `IO-126: A record in a file` and `IO-164: An edge in a record's text`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 8 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       skill=skills/recs-writing-records
       has() { /usr/bin/grep -cF -- "$2" $skill/$1; }
       say "$(has SKILL.md 'For each edge to a record the proposal supersedes, of a standing record that it neither retires nor gives a successor, give')" 1 'a move is given only where one is needed'
       say "$(has SKILL.md 'A record whose edges only move takes no successor, though its text cites the record superseded')" 1 'a record whose edges only move takes no successor'
       say "$(has SKILL.md 'the service moves the edge and rewrites the citation in that text.')" 1 'the service rewrites the citation'
       say "$(has SKILL.md '`[[EX-12 §2]]` for the edge `EX-12 §2 from 3b`')" 1 'the text cites the sections the edge does'
       say "$(has references/use-case.md '`:CITES: EX-12 from 3a; EX-12 from 3b`')" 1 'an example has an edge two sections hold'
       say "$(has references/proposal.md '`:CITES: EX-3 §4 from 2 to ?renew §5; EX-3 §4 from 2a to ?renew §5`')" 1 'an example moves one'
       say "$(has SKILL.md 'from `assets/proposal.org`, as in the example `references/proposal.md`:')" 1 'step 8 leads to the example'
       say "$(/usr/bin/grep -cE "^(IO-164,|BR-244,|BR-276,|BR-277,11|ADR-195,Decision|ADR-195,Consequences),$skill/SKILL.md," docs/reification-skills-map.csv)" 6 'the map has the rows of it'

2. The text, and its rows in the map, for `UC-273 §8: Find what a proposal changes`, `BR-276: An updated edge names the successor sections its record rests on`, `BR-277 §11: A proposal moves each standing record's edge to what it supersedes`, `ADR-195 §Decision, §Consequences: Move an edge to a superseded record's successor, in place`, `IO-126: A record in a file`, `IO-164: An edge in a record's text`, `BR-244: A proposed record's text cites a record with no words of its own` and `IO-170: A reification map`: `block 2 >$P/edit.py; python3 $P/edit.py` says nothing. The rows of the lines that move follow them.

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

       skill = 'skills/recs-writing-records/SKILL.md'
       swap(skill, [('''cite that record; never restate it.''', '''cite that record; never restate it. Its text gives the citation as its edge does, with the same sections and no words, not as `recs-db show` prints it: `[[EX-12 §2]]` for the edge `EX-12 §2 from 3b`. Only a term it uses, or a use case it calls, has the words the sentence says.'''), ('''For each edge of a standing record to a record the proposal supersedes, give''', '''For each edge to a record the proposal supersedes, of a standing record that it neither retires nor gives a successor, give'''), ('''with the record's citation of the record superseded.
       ''', '''with the record's citation of the record superseded.
          - A record whose edges only move takes no successor, though its text cites the record superseded: as the proposal is accepted, the service moves the edge and rewrites the citation in that text.
       '''), ('''Write the proposal file from `assets/proposal.org`: its title,''', '''Write the proposal file from `assets/proposal.org`, as in the example `references/proposal.md`: its title,''')])
       grow(skill, 39, 1)
       at = f',{skill},'
       add('BR-231,' + at + '28,28', 'BR-244,' + at + '28,28', 'IO-164,' + at + '28,28')
       add('UC-273,8' + at + '39,39', 'BR-276,' + at + '39,39', 'BR-277,11' + at + '39,39')
       add('UC-273,8c1' + at + '39,39', 'ADR-195,Decision' + at + '40,40', 'ADR-195,Consequences' + at + '40,40')

       use_case = 'skills/recs-writing-records/references/use-case.md'
       swap(use_case, [('''- The title is the primary actor's goal''', '''- Each edge names, after "from", the one step or extension that holds it. An edge two of them hold is written twice, whole: `:CITES: EX-12 from 3a; EX-12 from 3b`.
       - The title is the primary actor's goal''')])
       grow(use_case, 39, 1)
       at = f',{use_case},'
       add('IO-162,' + at + '3,47', 'IO-126,' + at + '40,40')

       proposal = 'skills/recs-writing-records/references/proposal.md'
       swap(proposal, [('''- A file already sent carries''', '''- An edge that two sections hold is moved twice, whole: `:CITES: EX-3 §4 from 2 to ?renew §5; EX-3 §4 from 2a to ?renew §5`.
       - A file already sent carries''')])
       grow(proposal, 29, 1)
       open('docs/reification-skills-map.csv', 'w', encoding='utf-8').write('\n'.join(rows) + '\n')

3. See the checks pass, and the files as they were tried: `bash $P/checks.sh` says "so" 8 times, and `block 3 | sha256sum -c --quiet` says nothing.

       aafd44ed114eb205d2cecd96f1462474e15946b95388d43b0f8cb03a33bfefd6  docs/reification-skills-map.csv
       f8a220d06ad33de9b8de49e2a181b7cb9e6918380accbfa0c9e019066da61add  skills/recs-writing-records/SKILL.md
       62738b83ef3bacdf11dae52e05bcf4ae07fa92943bbb9be8271a28fc132e17b2  skills/recs-writing-records/references/proposal.md
       05da0d4c38cb1f931665854e4d03ee603119c0fdb18d0ce7854c8219a30bf377  skills/recs-writing-records/references/use-case.md

4. See that each row of the map on the skill holds, for `IO-170: A reification map`: `first 4 >$P/rows.sh; bash $P/rows.sh recs-writing-records` says 1584 alone.

5. Commit the four files by name, then build the two binaries the trial runs, for `BR-247: Reification checks run on a records store of their own`: `block 5 >$P/commit.sh; bash $P/commit.sh` says nothing, in some half a minute.

       set -e
       git commit -q -m "skills: a move only where one is needed, and an edge two sections hold written as two (UC-273, BR-276, BR-277, ADR-195, IO-126, IO-164)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- docs/reification-skills-map.csv skills/recs-writing-records/SKILL.md skills/recs-writing-records/references/proposal.md skills/recs-writing-records/references/use-case.md
       one=docs/trf/2026-12-26T22:22:00.326262340Z/epic-2-story-1-task-1.md
       (plan=$one; sed -n "/^5\. /,/^6\. /p" $plan | sed -n 's/^       //p; s/^$//p') >$P/build.sh
       bash $P/build.sh

6. Set up the trial, for `BR-247: Reification checks run on a records store of their own`: `first 6 >$P/set-up.sh; bash $P/set-up.sh $P/T $P/bin $PWD/skills ~/.elan/toolchains/leanprover--lean4---v4.37.1/bin/lean moves twice`, in some ten seconds, prints a line for each part, with its folder and the seven records its service holds.

7. Try the text with fresh agents, for the records step 2 names: `first 7 >$P/tasks.sh; bash $P/tasks.sh $P/T moves twice` writes a file for each part, $P/T/PART.task. Two Sonnet agents, started at once, each done in about a minute, one to a part, are told `Read the file PATH and do what it says; it is your whole task. Your final report is the reply it asks for.`, with PATH the whole path of its part's file, and no more. Where you cannot start agents, ask the agent that gave you the task to.

8. See what they left: `first 8 >$P/look.sh; bash $P/look.sh $P/T moves twice`, and read the replies. Then agree to the proposal of `moves` as its record keeper would: `block 8 >$P/agree.sh; bash $P/agree.sh $P/T` gives the lines of "Lend a book" that cite the rule. Where one does otherwise, set its part up anew in another folder and have two more fresh agents go through it, each in a folder of its own; where one of them does otherwise too, stop and bring the replies to the agent that gave you the task: no text is mended by a guess.
   - `moves`: the proposal supersedes the rule and "Remind a borrower", retires "Renew a loan", and moves the two edges of "Lend a book" alone, each written whole, `BR-1 §1 from 2` and `BR-1 §2 from 2a`, with "; " between the two moves. It holds no successor of "Lend a book". Agreed to, the text of "Lend a book" cites BR-2 at each place, and BR-1 at none.
   - `twice`: the new use case's CITES line holds `BR-1 §1 from` its step and `BR-1 §2 from` its extension, "; " between them, and its text cites the rule with those sections and no words, as `[[BR-1 §1]]`.

       # bash agree.sh FOLDER: agrees to the proposal of moves, and gives what "Lend a book" then cites
       F=$1/$(echo moves | md5sum | cut -c1-6)
       $F/in 'recs-db accept TRF-2 && recs-db show UC-1' | /usr/bin/grep 'BR-\|accepted'

9. End what step 6 started: `first 9 >$P/end.sh; bash $P/end.sh $P/T`, and the same for each other folder made in step 8. Then replace false at the top of this file with the SHA of step 5's commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P, after `chmod -R u+w $P`.
