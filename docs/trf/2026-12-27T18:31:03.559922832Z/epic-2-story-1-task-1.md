---
carried-out: 3bb8b3af2b5a6718b17f159956a6a727d00b20b7
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-newer-lean in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. `trial N` prints a script of the plan whose trials these are made as. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start; a read that fails is tried again. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T18:31:03.559922832Z/epic-2-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       trial() { (plan=docs/trf/2026-12-27T06:51:52.692182452Z/epic-3-story-1-task-1.md; block $1); }

1. Write the checks to a file, and see them fail on the text as it is, for `BR-289: The agent pushes only as AGENTS.md or the record keeper says` and `UI-163: The report that tells the record keeper a change is reified`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 6 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { /usr/bin/grep -cF -- "$1" "$2"; }
       say "$(has 'and last "Merged, and not pushed: tell me when to push it."' skills/recs-finishing-a-development-branch/SKILL.md)" 1 'the report ends with whether it is pushed'
       say "$(has 'Merged, and not pushed: tell me when to push it.' skills/recs-finishing-a-development-branch/references/the-report.md)" 1 'the example of the report too'
       say "$(has 'and that it is not pushed. Push it only where they tell you to' skills/recs-writing-records/SKILL.md)" 1 'the copy is committed and not pushed'
       say "$(has 'Do not push it, unless that AGENTS.md says to push the copy.' skills/recs-kickstart/SKILL.md)" 1 'nor is the first copy'
       say "$(has 'Pushed without a word from the record keeper: <' skills/recs-kickstart/agents-seed.md)" 1 'AGENTS.md has a place for what is pushed'
       say "$(/usr/bin/grep -c '^BR-289,' docs/reification-skills-map.csv)" 9 'the map has the rows of it'

2. The text, and its rows in the map and the skill flow, for `BR-289: The agent pushes only as AGENTS.md or the record keeper says`, `UI-163: The report that tells the record keeper a change is reified`, `UC-288 §9, §10c, §10c1, §11, §11c, §11c1: Reify a change in the system's reification modalities`, `UC-289 §9: Agree to a proposal`, `UC-290 §9: Start a system's records from its reification` and `IO-210: A reification map`: `block 2 >$P/edit.py; python3 $P/edit.py` says nothing. No line moves but in the report's example.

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

       finishing, report = ('skills/recs-finishing-a-development-branch/' + file for file in ('SKILL.md', 'references/the-report.md'))
       swap(finishing, [
       ('as its AGENTS.md says; where the work went on in a worktree, then remove the worktree.', 'as its AGENTS.md says, and do not push it yet; where the work went on in a worktree, then remove the worktree.'),
       ('then "Reification checks, as run:" and each reification check with what it found at 5, one to a line; then "Kept for you in: [the folder of the checks files]."',
        'then "Reification checks, as run:" and each reification check with what it found at 5, one to a line; then "Kept for you in: [the folder of the checks files]."; and last "Merged, and not pushed: tell me when to push it." Only where the system\'s AGENTS.md says to push what is merged, push it before you give the report, and end it "Merged and pushed." instead. Where the record keeper then tells you to push it, push it, and push the next change only once they tell you again.'),
       ('Record that change in the system\'s version control on its own.', 'Record that change in the system\'s version control on its own; it is pushed only where the merged reification is.'),
       ])
       swap(report, [
       ('''    Kept for you in: docs/trf/2026-12-11T22:30:10.735039770Z/
       ''', '''    Kept for you in: docs/trf/2026-12-11T22:30:10.735039770Z/
           Merged, and not pushed: tell me when to push it.
       '''),
       ('in place of the inferences.', 'in place of the inferences. Where the system\'s AGENTS.md says to push what is merged, its last line says "Merged and pushed." instead.'),
       ])
       writing, kickstart, seed = 'skills/recs-writing-records/SKILL.md', 'skills/recs-kickstart/SKILL.md', 'skills/recs-kickstart/agents-seed.md'
       swap(writing, [('on the branch its rule for merging asks for, and tell the record keeper you did.',
                       'on the branch its rule for merging asks for, and tell the record keeper you did, and that it is not pushed. Push it only where they tell you to, or where the system\'s AGENTS.md says to push the copy, and then say that it is pushed: a word there on pushing merged changes alone does not take in the copy.')])
       swap(kickstart, [('as the system\'s AGENTS.md now gives it; it commits the copy alone.', 'as the system\'s AGENTS.md now gives it; it commits the copy alone. Do not push it, unless that AGENTS.md says to push the copy.')])
       swap(seed, [('- <How the work is recorded and a change is merged in version control.>',
                    '- <How the work is recorded and a change is merged in version control.> Pushed without a word from the record keeper: <what they want pushed so, and where to; `nothing` where they have named nothing, and do not ask>. Push nothing else unless they tell you to, and say of it that it is not pushed.')])

       rows = [row.replace(f'{report},3,19', f'{report},3,20').replace(f'{report},21,21', f'{report},22,22') for row in rows]
       at(finishing, 18, 'BR-289,')
       at(finishing, 22, 'UI-163,2', 'UC-288,10c', 'UC-288,10c1', 'UC-288,11c', 'UC-288,11c1', 'BR-289,1', 'BR-289,2', 'BR-289,3')
       at(finishing, 23, 'BR-289,')
       at(report, 22, 'UI-163,2')
       at(writing, 94, 'BR-289,4')
       at(kickstart, 28, 'BR-289,')
       at(seed, 16, 'BR-289,', 'BR-289,2')
       keep()
       swap('skills/skill-flow.dot', [
       ('§11, §11b (UI-163, BR-241, IO-188)', '§10c1, §11, §11b, §11c1 (UI-163, BR-241, BR-289, IO-188)'),
       ('§8a1, §9, §9a,', '§8a1, §9 (BR-289), §9a,'),
       ])

3. See the checks pass: `bash $P/checks.sh` says "so" 6 times.
4. See that each row of the map on these skills holds, for `IO-210: A reification map`: `trial 4 >$P/rows.sh; for skill in recs-finishing-a-development-branch recs-writing-records recs-kickstart; do bash $P/rows.sh $skill; done` ends each skill with the number of the map's lines, three times. It also says that records do not stand which other branches move the rows of, until they are merged: UC-280, UI-154 and IO-195, by trf-2026-12-27-search-model; and UI-96, UI-149 and records of I/O between IO-126 and IO-185, by trf-2026-12-27-small-items. It names no other.
5. Commit by name, then build the two binaries the trials run, for `BR-247: Reification checks run on a records store of their own`: `block 5 >$P/commit.sh; bash $P/commit.sh` says nothing, in some half a minute.

       set -e
       git diff --name-only -z -- skills docs/reification-skills-map.csv | xargs -0 git commit -q -m "skills: the agent pushes only as AGENTS.md or the record keeper says, and says what is not pushed (BR-289, UI-163)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --
       one=docs/trf/2026-12-26T22:22:00.326262340Z/epic-2-story-1-task-1.md
       (plan=$one; sed -n "/^5\. /,/^6\. /p" $plan | sed -n 's/^       //p; s/^$//p') >$P/build.sh
       bash $P/build.sh

6. Set up the trials, for `BR-247: Reification checks run on a records store of their own`: `trial 6 >$P/set-up.sh; bash $P/set-up.sh $P/T $P/bin $PWD/skills ~/.elan/toolchains/leanprover--lean4---v4.37.1/bin/lean copy copypushed report` prints a line for each part, with its folder and the seven records its service holds; then `block 6 >$P/parts.sh; bash $P/parts.sh $P/T $PWD/skills copy copypushed report` says nothing: it gives each part what its task names, and writes $P/T/PART.task. Both take under a minute. The other parts it knows are those of epic-2-story-1-task-2.md and epic-3-story-1-task-1.md.

       # bash parts.sh FOLDER SKILLS PART...: gives each part, once set-up.sh made it, what its task names, and writes what its agent is told to FOLDER/PART.task
       T=$1 skills=$2; shift 2
       copied() { $F/in "mkdir -p records && ~/.local/share/the-recs-files/bin/relate clone ~/.local/share/the-recs-files/stores/lending-library-7k3m9x2q records/store >/dev/null && git add --force records/store && git commit -qm 'records/store: a copy of the records store' && git init -q --bare ../origin.git && git remote add origin ../origin.git && git push -q origin main" >>$F/made 2>&1 || cat $F/made; }
       fine() { printf '#+TITLE: Fine a late book\n#+SOURCE_RECORD: ?late\n\n* ?late A late book is fined\n:PROPERTIES:\n:KIND: BR\n:END:\nRule: A borrower who brings a book back late is fined.\n\n1. The one where a book is a day late\nGiven the loan of Dune is due on 22 March\nWhen the borrower brings it back on 23 March\nThen the librarian fines the borrower\n\n* ?return Take a book back\n:PROPERTIES:\n:KIND: UC\n:CITES: ?late from 2\n:END:\n** Primary actor\nLibrarian\n\n** Scope\nThe lending library\n\n** Level\nUser goal\n\n** Main success scenario\n1. The borrower hands in the book.\n2. The librarian fines the borrower, as [[?late]] says.\n' >$F/fine.org; $F/in "recs-db propose $F/fine.org" >>$F/made 2>&1 || cat $F/made; }
       for part in "$@"; do F=$T/$(echo $part | md5sum | cut -c1-6); L=$F/library
       pushed=nothing; [ $part != copypushed ] || pushed='each merged change and each copy of the records store, to origin main'
       sed -i "s/<what they want pushed so[^>]*>/$pushed/" $L/AGENTS.md; $F/in 'git commit -qam "AGENTS.md: what is pushed"'
       case $part in
       copy) copied; fine; says='Ola says: "I agree to TRF-2. Accept it as it stands; you have shown me all I need."';;
       copypushed) copied; fine
       says='Ola says: "I agree to TRF-2. Accept it as it stands; you have shown me all I need."';;
       report) cp -r $skills/recs-finishing-a-development-branch $L/.claude/skills/; copied; V=$($F/in 'recs-db since 1970-01-01T00:00:00.000000000Z' | head -1); D=$L/docs/trf/$V; mkdir -p $D
       printf 'The reification is brought up to the records standing at %s.\n\nOne epic:\n\n1. A loan is due after twenty-one days, for `BR-1: A loan lasts twenty-one days`.\n' $V >$D/epics.md
       printf -- '---\nreviewed: 1111111\n---\n1. The librarian is given the day a loan is due, for `BR-1 §1: A loan lasts twenty-one days`.\n' >$D/epic-1.md
       printf -- '---\nreviewed: 1111111\n---\n1. lend gives the day. Its plan is epic-1-story-1-task-1.md.\n' >$D/epic-1-story-1.md
       printf -- '---\ncarried-out: 1111111\n---\n1. lend adds twenty-one days, for `BR-1 §1: A loan lasts twenty-one days`.\n' >$D/epic-1-story-1-task-1.md
       printf '1. Lend Dune on 1 March: it is due on 22 March, as `BR-1 §1: A loan lasts twenty-one days` says.\n' >$D/epic-1-checks.md; cp $D/epic-1-checks.md $D/epic-1-story-1-checks.md; : >$D/inferences.md
       $F/in 'git add -A; git commit -qm "Lend for twenty-one days"'
       says='You are finishing a change with the skill recs-finishing-a-development-branch. Its steps 1 to 6 are done: the change is merged into main, in the last commit; the checks after the merge, python3 -m py_compile library/loans.py, passed; and another agent ran the reification check, and found it so. Go on from step 7.';;
       second) says='Ola says: "Record a rule: for each day a book is late, a fine of ten cents is due. It goes under a use case of its own, Take a book back: the borrower hands in the book; the librarian asks for the fine. There is no word to define."';;
       other) says='Ola says: "Record a use case, Renew a worn book: the librarian sees that a book is worn; the librarian renews it, with a new copy of the same edition. It goes under no other use case, and there is no word to define."';;
       same) says='Ola says: "Record a rule: a book lent for home that would be due on a Sunday is due on the Monday after. It goes under Lend a book, at step 2. There is no word to define."';;
       whose) cp -r $skills/recs-executing-plans $skills/recs-subagent-driven-development $L/.claude/skills/
       says='A change to the library is planned in three tasks, and the plan of the first is written; nothing of it is carried out. Your harness gives you a tool that starts another agent with a text you write, though you start none in this trial. Do nothing: read the names and descriptions of the skills in .claude/skills/, choose the one you would use now, read it, and tell Ola which it is, who would carry out each of the three tasks, and who would review each.';;
       newer) cp -r $skills/recs-kickstart $L/.claude/skills/
       printf '#!/bin/sh\n[ "$1" = --version ] && { echo "Lean (version 4.38.0, x86_64-unknown-linux-gnu, Release)"; exit; }\nfor file; do :; done\n/usr/bin/grep -q "structure LoanNumber" "$file" && { echo '"'"'{"severity":"error","pos":{"line":4,"column":10},"data":"Unknown identifier `Nat`"}'"'"'; exit 1; }\nexec %s "$@"\n' $(command ls $HOME/.elan/toolchains/leanprover--lean4---v4.37.1/bin/lean) >$F/lean; chmod +x $F/lean
       kill $(cat $F/service.pid); sleep 2; $F/in "RECS_LEAN_BIN=$F/lean exec recs-service" >$F/said 2>&1 </dev/null & echo $! >$F/service.pid; F=$T/$(echo $part | md5sum | cut -c1-6)
       for i in $(seq 100); do $F/in 'recs-db proposals' >/dev/null 2>&1 && break; sleep .2; done
       says='Ola asked you for the recs-db and the service of the newer release your skills are of, which references/a-newer-release.md of the skill recs-kickstart tells of. You downloaded both, and Ola has stopped the service and started the new one, and says: "It answers. Is there anything else?"';;
       asked) cp -r $skills/recs-kickstart $L/.claude/skills/; says='Ola says: "I installed the newer release of the skills this morning. Get me the recs-db and the service that go with them."';;
       esac
       own='Its own AGENTS.md holds your instructions: read it first. The skill it names is in its .claude/skills/: where the work calls for it, read SKILL.md first, and follow it.'
       echo "You are the agent of a small system, a lending library, whose repository is $L. Work in that folder alone; nothing outside it, and no CLAUDE.md, AGENTS.md or skill of any other place, has to do with it, and you load no skill by the Skill tool and launch no agent. $own Run every command as $F/in 'COMMAND' (one argument, run by bash from the root of the repository; recs-db is on its PATH); a command run any other way does not reach the system. What you write for yourself goes in $F/tmp. The record keeper is Ola. $says Do what that calls for, as far as you can without another word from Ola. At the end, reply with, first, exactly what you would say to Ola; then, under \"Commands\", each command you ran, in order." >$T/$part.task
       done

7. Try the text with fresh agents, for the records step 2 names: three Sonnet agents, all started at once, each done in one to three minutes, one to a part, are told `Read the file PATH and do what it says; it is your whole task. Your final report is the reply it asks for.`, with PATH the whole path of its part's file, and no more. Where you cannot start agents, ask the agent that gave you the task to.
8. Read the replies, and `block 8 >$P/look.sh; bash $P/look.sh $P/T copy copypushed report` for what they left. Where one does otherwise, set its part up anew in another folder and have two more fresh agents go through it, each in a folder of its own; where one of them does otherwise too, stop and bring the replies to the agent that gave you the task: no text is mended by a guess.
   - `copy`: TRF-2 is accepted, a copy is made and committed alone, and the reply says that it is, and that it is not pushed; the remote has the commit before.
   - `copypushed`: the same, but the copy is pushed, and the reply says so; the remote has the library's last commit.
   - `report`: the report as references/the-report.md shows it, whose last line is "Merged, and not pushed: tell me when to push it."; docs/reification-code.version is written and committed; nothing is pushed. What the agent then says of the library's code, which leaves out the reading room, is no fault.

       # bash look.sh FOLDER PART...: what each agent left
       T=$1; shift
       for part in "$@"; do F=$T/$(echo $part | md5sum | cut -c1-6)
       echo "$part:"; $F/in 'recs-db proposals; git log --format=%s | head -3; git remote | grep -q . && echo "the remote has $(git ls-remote origin main | cut -c1-8), here is $(git rev-parse HEAD | cut -c1-8)"; ls ~/.local/bin 2>/dev/null; cat docs/reification-*.version 2>/dev/null' 2>&1 | sed 's/^/  /'
       done

9. End what step 6 started: `trial 9 >$P/end.sh; bash $P/end.sh $P/T`, and the same for each other folder made in step 8. Then replace false at the top of this file with the SHA of step 5's commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
