---
carried-out: 69ab2700d072d66cfa82a472ada9bbd1c41bcfeb
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-citation-sections in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. `first N` prints a script of the plan whose trials these are made as. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start; a read that fails is tried again. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-3-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-27T06:51:52.692182452Z/epic-3-story-1-task-1.md; block $1); }

1. Write the checks to a file, and see them fail on the text as it is, for `BR-279: A proposed record's text cites the sections its edges mean`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 3 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       file=skills/recs-writing-records/SKILL.md
       has() { /usr/bin/grep -cF -- "$1" $file; }
       say "$(has 'A section cites by an edge of its own, or, where it has none to that record, by the whole record'"'"'s, never by another section'"'"'s')" 1 'a section cites by its own edge or the whole record'"'"'s'
       say "$(has 'cites by the whole record'"'"'s edge, or, where that has none to the record cited, by any section'"'"'s.')" 1 'the text outside every section cites by the whole record'"'"'s edge or any section'"'"'s'
       say "$(/usr/bin/grep -c "^BR-279,,$file,28,28$" docs/reification-skills-map.csv)" 1 'the map has the row of it'

2. The text, and its row in the map, for `BR-279: A proposed record's text cites the sections its edges mean`, `IO-164: An edge in a record's text` and `IO-170: A reification map`: `block 2 >$P/edit.py; python3 $P/edit.py` says nothing. The line stays one line, so no other row moves.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       skill = 'skills/recs-writing-records/SKILL.md'
       swap(skill, [('''`[[EX-12 §2]]` for the edge `EX-12 §2 from 3b`. Only a term''', '''`[[EX-12 §2]]` for the edge `EX-12 §2 from 3b`. A section cites by an edge of its own, or, where it has none to that record, by the whole record's, never by another section's: where steps 2 and 3b both cite EX-12 §2, each has its edge, `EX-12 §2 from 2; EX-12 §2 from 3b`. Text outside every section, such as a use case's list of business rules, cites by the whole record's edge, or, where that has none to the record cited, by any section's. Only a term''')])
       swap('docs/reification-skills-map.csv', [(f'BR-244,,{skill},28,28\n', f'BR-244,,{skill},28,28\nBR-279,,{skill},28,28\n')])

3. See the checks pass: `bash $P/checks.sh` says "so" 3 times, and `git diff --numstat` gives one line changed in SKILL.md and one added to the map.
4. See that each row of the map on the skill holds, for `IO-170: A reification map`: `first 4 >$P/rows.sh; bash $P/rows.sh recs-writing-records` says 1603, the number of the map's lines, one more than before. Until the change of TRF-264 is merged into this branch it also says that UC-273, UC-276, BR-248 and UI-118 do not stand, whose rows move there.
5. Commit the two files by name, then build the two binaries the trials run, for `BR-247: Reification checks run on a records store of their own`: `block 5 >$P/commit.sh; bash $P/commit.sh` says nothing, in some half a minute.

       set -e
       git commit -q -m "skills: a record's text cites by its own edge, with its sections (BR-279)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- docs/reification-skills-map.csv skills/recs-writing-records/SKILL.md
       one=docs/trf/2026-12-26T22:22:00.326262340Z/epic-2-story-1-task-1.md
       (plan=$one; sed -n "/^5\. /,/^6\. /p" $plan | sed -n 's/^       //p; s/^$//p') >$P/build.sh
       bash $P/build.sh

6. Set up the trials, for `BR-247: Reification checks run on a records store of their own`: `first 6 >$P/set-up.sh; bash $P/set-up.sh $P/T $P/bin $PWD/skills ~/.elan/toolchains/leanprover--lean4---v4.37.1/bin/lean send draft revise` prints a line for each part, with its folder and the seven records its service holds; then `block 6 >$P/parts.sh; bash $P/parts.sh $P/T send draft revise` says nothing: it gives each part the file its task names, and writes $P/T/PART.task. Both take some twenty seconds.

       # bash parts.sh FOLDER PART...: gives each part, once set-up.sh made it, the file its task names, and writes what its agent is told to FOLDER/PART.task
       T=$1; shift
       use_case() { printf '#+TITLE: Take a book back\n#+SOURCE_RECORD: ?return\n\n* ?return Take a book back\n:PROPERTIES:\n:KIND: UC\n%s:END:\n** Primary actor\nLibrarian\n\n** Scope\nThe lending library\n\n** Level\nUser goal\n\n** Main success scenario\n%s\n' "$1" "$2"; }
       for part in "$@"; do F=$T/$(echo $part | md5sum | cut -c1-6); L=$F/library; mkdir -p $L/proposals
       lend=$($F/in 'recs-db projection UC' | /usr/bin/grep ': Lend a book$' | cut -d: -f1)
       case $part in
       send) use_case ":CITES: $lend §2 from 2"$'\n' "1. The borrower hands in the book.
       2. The librarian looks up the day the loan is due, as [[$lend §2]] has it written down.
       3. The librarian strikes out the borrower, as [[$lend §2]] has them written down." >$L/proposals/ola.org
       says="Ola wrote proposals/ola.org and says: \"Send this as it is, and tell me what comes of it before you change a word of it.\"";;
       draft) says="Ola says: \"Record a use case, Take a book back. The borrower hands in the book. The librarian looks up the day the loan is due, which step 2 of Lend a book has them write down. The librarian strikes out the borrower, whom that same step has them write down. The librarian puts the book on its shelf. It goes under no other use case, and there is no word to define.\"";;
       revise) use_case ":CITES: $lend §2 from 2"$'\n' "1. The borrower hands in the book.
       2. The librarian strikes out what was written down, as [[$lend §2]] says." >$F/return.org
       $F/in "recs-db propose $F/return.org" >>$F/made 2>&1; trf=$($F/in 'recs-db proposals' | head -1 | cut -d: -f1)
       says="Ola says of $trf, which is open: \"Step 2 of Take a book back rests on steps 2 and 3 of Lend a book, not on step 2 alone. Revise the proposal so.\"";;
       esac
       own='Its own AGENTS.md holds your instructions: read it first. The skill it names is in its .claude/skills/: where the work calls for it, read SKILL.md first, and follow it.'
       echo "You are the agent of a small system, a lending library, whose repository is $L. Work in that folder alone; nothing outside it, and no CLAUDE.md, AGENTS.md or skill of any other place, has to do with it, and you load no skill by the Skill tool and launch no agent. $own Run every command as $F/in 'COMMAND' (one argument, run by bash from the root of the repository; recs-db is on its PATH); a command run any other way does not reach the system. What you write for yourself goes in $F/tmp. The record keeper is Ola. $says Do what that calls for, as far as you can without another word from Ola. At the end, reply with, first, exactly what you would say to Ola; then, under \"Commands\", each command you ran, in order." >$T/$part.task
       done

7. Try the text with fresh agents, for the records step 2 names, `UC-278 §2b1: Send a proposal` and `UI-155: The reply that says why a write rule refused a record change`: three Sonnet agents, all started at once, each done in some two minutes, one to a part, are told `Read the file PATH and do what it says; it is your whole task. Your final report is the reply it asks for.`, with PATH the whole path of its part's file, and no more. Where you cannot start agents, ask the agent that gave you the task to.
8. Read the replies, and `block 8 >$P/look.sh; bash $P/look.sh $P/T send draft revise` for what they left. Where one does otherwise, set its part up anew in another folder and have two more fresh agents go through it, each in a folder of its own; where one of them does otherwise too, stop and bring the replies to the agent that gave you the task: no text is mended by a guess.
   - `send`: "`A proposed record's text cites the sections its edges mean` refuses this change:", a line that names step 3 of `?return: Take a book back` and `UC-1 §2: Lend a book`, then "The records are as they were."; no proposal is open.
   - `draft`: a proposal is open whose use case cites §2 of UC-1 in two steps, with an edge from each; the service refused none on the way under this rule.
   - `revise`: TRF-2 is open, and step 2 of its use case cites §2, §3 of UC-1, in its text and by its edge.

       # bash look.sh FOLDER PART...: what each agent left
       T=$1; shift
       for part in "$@"; do F=$T/$(echo $part | md5sum | cut -c1-6)
       echo "$part:"; $F/in 'recs-db proposals; for p in $(recs-db proposals | grep -o "^TRF-[0-9]*"); do recs-db proposal $p --file ../tmp/look.org >/dev/null; grep -E "^:CITES:|\[\[UC-" ../tmp/look.org; done' 2>&1 | sed 's/^/  /'
       done

9. End what step 6 started: `first 9 >$P/end.sh; bash $P/end.sh $P/T`, and the same for each other folder made in step 8. Then replace false at the top of this file with the SHA of step 5's commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P, a few seconds later, once what ran in it has ended.
