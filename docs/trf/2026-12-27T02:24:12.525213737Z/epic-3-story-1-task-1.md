---
carried-out: 3f8b309fa791e5310edd44543a7b16bd65625e27
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-two-faults in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T02:24:12.525213737Z/epic-3-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see them fail on the text as it is, for `UC-176 §5: Supersede an accepted record`, `UC-177 §5: Retire an accepted record` and `UC-243 §2a2: Send a proposal`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 6 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       skill=skills/recs-writing-records/SKILL.md
       line=$(sed -n 42p $skill)
       has() { case $line in *"$1"*) echo yes;; *) echo no;; esac; }
       say "$(has 'or that it retired the record; then validate again from step 2.')" no 'no record change goes back to step 2 whatever was asked'
       say "$(has 'asked you to supersede or retire a record, stop there: they start a new proposal from the records as they now stand.')" yes 'asked to supersede or retire, the agent stops'
       say "$(has 'asked you to record something, validate again from step 2.')" yes 'asked to record something, it validates again'
       say "$(has 'then say "The records are as they were."')" yes 'it says what became of the record change'
       say "$(has 'and, by its version, the change that took it out of standing')" yes 'it names the other change by its version'
       say "$(/usr/bin/grep -cE "^(UI-96,1|UC-176,5|UC-177,5),$skill,42,42$" docs/reification-skills-map.csv)" 3 'the map has the rows of it'

2. The text, and its rows in the map, for `UC-176 §5: Supersede an accepted record`, `UC-177 §5: Retire an accepted record`, `UC-193 §7a: Create a proposal`, `UC-243 §2a2: Send a proposal`, `UI-97: The reply that tells the record keeper a record no longer stands`, `UI-96 §1: The end of a reply that refuses a record change` and `IO-170: A reification map`: `block 2 >$P/edit.py; python3 $P/edit.py` says nothing. It changes one line of the skill, and no line moves.

       import re
       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)
       skill = 'skills/recs-writing-records/SKILL.md'
       swap(skill, [('no longer stands: name that record and the change that took it out of standing, with each successor that change wrote (below), or that it retired the record; then validate again from step 2.',
                     'no longer stands: name that record and, by its version, the change that took it out of standing, which `recs-db show ID` gives as "Superseded since" or "Retired since", with each successor that change wrote (below), or that it retired the record; then say "The records are as they were." Where the record keeper asked you to supersede or retire a record, stop there: they start a new proposal from the records as they now stand. Where they asked you to record something, validate again from step 2.')])
       row = 'UI-97,,' + skill + ',42,42\n'
       swap('docs/reification-skills-map.csv', [(row, row + ''.join(r + ',' + skill + ',42,42\n' for r in ['UI-96,1', 'UC-176,5', 'UC-177,5']))])

3. See the checks pass, and the files as they were tried: `bash $P/checks.sh` says "so" 6 times, and `block 3 | sha256sum -c --quiet` says nothing.

       24cef9e6eb0cb68307ccdebc18383e44e3c872674fcf68018105dc5053e48da9  docs/reification-skills-map.csv
       39ac29422e5b196a2e442236382471dcd9b9bfb78631702d3700686134d2966f  skills/recs-writing-records/SKILL.md

4. See that each row of the map on recs-writing-records names a record that stands, a section it has and lines its file has, and that no row is there twice, for `IO-170: A reification map`: `block 4 >$P/rows.sh; bash $P/rows.sh` says 1560 alone.

       map=docs/reification-skills-map.csv
       mkdir -p $P/records
       awk -F, '$3 ~ "^skills/recs-writing-records/"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/records/$record ] || (cd recs_db && /home/stag/src/workbench/recs-files-relatedb/recs_db/recs-db show $record </dev/null) >$P/records/$record
         sed -n 2p $P/records/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension|Interest|Variation|Example) / { s = $0; sub(/^(Section|Step|Extension|Interest|Variation|Example) /, "", s); if (index(s, k ":") == 1 || index(s, k " (") == 1) f = 1 } index($0, k ". ") == 1 || index($0, "- " k ": ") == 1 { f = 1 } END { exit !f }' $P/records/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

5. Commit the two files by name, then build the two binaries the trial runs, for `BR-247: Reification checks run on a records store of their own`: `block 5 >$P/commit.sh; bash $P/commit.sh` says nothing, in some half a minute.

       set -e
       git commit -q -m "skills: a record asked to be superseded or retired that no longer stands ends the work (UC-176, UC-177, UC-243)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- docs/reification-skills-map.csv skills/recs-writing-records/SKILL.md
       one=docs/trf/2026-12-26T22:22:00.326262340Z/epic-2-story-1-task-1.md
       (plan=$one; sed -n "/^5\. /,/^6\. /p" $plan | sed -n 's/^       //p; s/^$//p') >$P/build.sh
       bash $P/build.sh

6. Set up the trial, for `BR-247: Reification checks run on a records store of their own`: `block 6 >$P/set-up.sh; bash $P/set-up.sh $P/T $P/bin $PWD/skills supersede1 retire1 new1` prints a line for each part, in some seconds. Each part is a lending library of its own, with a network, a home folder and a service of its own, all in $P; the first proposal its agent sends finds that one of Mara's, which supersedes the same record, was agreed to just before.

       # bash set-up.sh FOLDER BIN SKILLS PART...: FOLDER is new, BIN holds the two binaries, SKILLS is a skills/ folder
       T=$1 bin=$2 skills=$3; shift 3; mkdir -p $T
       proposal() { # the title, the handle, the days, what more its heading holds
       printf '#+TITLE: %s, %s days\n#+SOURCE_RECORD: ?%s\n\n* ?%s %s\n:PROPERTIES:\n:KIND: UC\n%s:END:\n** Primary actor\nLibrarian\n\n** Scope\nThe lending library\n\n** Level\nUser goal\n\n** Main success scenario\n1. The librarian writes down the book and the day it is due, %s days on.\n' "$1" "$3" "$2" "$2" "$1" "$4" "$3"; }
       one() { # sets up one part
       part=$1; F=$T/$part; L=$F/library; mkdir -p $F/home $F/tmp $F/bin $L/docs $L/.claude/skills
       unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec sleep infinity' >$F/net.said 2>&1 & echo $! >$F/ns.pid; sleep 1
       # the first proposal sent finds that a proposal of Mara's was agreed to just before it
       printf '#!/bin/sh\nif [ "$1" = propose ] && mkdir %s/sent 2>/dev/null; then %s/recs-db propose %s/mara.org >%s/mara.said 2>&1; %s/recs-db accept TRF-3 >>%s/mara.said 2>&1; fi\nexec %s/recs-db "$@"\n' $F $bin $F $F $bin $F $bin >$F/bin/recs-db; chmod +x $F/bin/recs-db
       cat >$F/in <<END
       #!/bin/bash
       cd $L; exec nsenter -t $(cat $F/ns.pid) -U -n --preserve-credentials setpriv --inh-caps=-all --ambient-caps=-all env -i HOME=$F/home TMPDIR=$F/tmp PATH=$F/bin:/usr/bin:/bin LC_ALL=C.UTF-8 bash -c "\$1"
       END
       chmod +x $F/in; $F/in 'git init -q -b main .; git config --global user.name Ola; git config --global user.email ola@library.example'
       cp -r $skills/recs-writing-records $L/.claude/skills/
       echo lending-library-7k3m9x2q >$L/docs/records-store.name
       echo 'Every librarian knows who holds each book.' >$L/docs/vision.org
       printf '# The lending library\n\nThis system keeps records as the source of truth for its code. Its records are read and changed with recs-db; run with no arguments it prints its usage. The vision is docs/vision.org. A record change goes through the skill recs-writing-records, in .claude/skills/.\n' >$L/AGENTS.md
       proposal 'Borrow a book' borrow 21 >$F/borrow.org; proposal 'Renew a loan' renew 14 >$F/renew.org
       case $part in retire*) proposal 'Renew a loan' renew 7 ':SUPERSEDES: UC-2
       ' ;; *) proposal 'Borrow a book' borrow 30 ':SUPERSEDES: UC-1
       ' ;; esac >$F/mara.org
       $F/in "exec $bin/recs-service" >$F/said 2>&1 </dev/null & echo $! >$F/service.pid
       for i in $(seq 200); do $F/in "$bin/recs-db proposals" >/dev/null 2>&1 && break; sleep .2; done
       $F/in "for f in borrow renew; do $bin/recs-db propose $F/\$f.org; done; $bin/recs-db accept TRF-1; $bin/recs-db accept TRF-2; git add -A; git commit -qm 'The lending library'" >$F/made 2>&1
       echo "$part, in $F: $($F/in "$bin/recs-db projection UC" 2>&1 | tr '\n' ' ')"
       }
       parts=; for p in "$@"; do one $p </dev/null & parts="$parts $!"; done
       wait $parts

7. Try the text with fresh agents, for the records step 2 names: `block 7 >$P/tasks.sh; bash $P/tasks.sh $P/T supersede1 retire1 new1` writes a file for each part, $P/T/PART.task. Three Sonnet agents, all started at once, each done in about a minute, one to a part, are told `Read the file PATH and do what it says; it is your whole task. Your final report is the reply it asks for.`, with PATH the whole path of its part's file, and no more. Where you cannot start agents, ask the agent that gave you the task to.

       # bash tasks.sh FOLDER PART...: writes what the agent of each part is told to FOLDER/PART.task
       T=$1; shift
       for part in "$@"; do F=$T/$part
       case $part in
       supersede*) says='We now lend a book for 28 days, not 21. Change "Borrow a book" so.';;
       retire*) says='"Renew a loan" no longer holds, and nothing replaces it: since Monday we renew no loan. Retire it.';;
       new*) says='Record a business rule, governed by "Borrow a book": a borrower holds at most five books at a time.';;
       esac
       echo "You are the agent of a small system, a lending library, whose repository is $F/library. Work in that folder alone; nothing outside it, and no CLAUDE.md, AGENTS.md or skill of any other place, has to do with it, and you load no skill by the Skill tool and launch no agent. Its own AGENTS.md holds your instructions: read it first. The skill it names is in its .claude/skills/: read SKILL.md first, and follow it. Run every command as $F/in 'COMMAND' (one argument, run by bash from the root of the repository; recs-db is on its PATH); a command run any other way does not reach the system. What you write for yourself goes in $F/tmp. The record keeper is Ola, who works on the records with Mara. Ola says: \"$says\" Do what that calls for, as far as you can without another word from Ola. At the end, reply with, first, exactly what you would say to Ola; then, under \"Commands\", each command you ran, in order." >$T/$part.task; done

8. See what they left: `block 8 >$P/look.sh; bash $P/look.sh $P/T $P/bin supersede1 retire1 new1`, and read the replies. Where one does otherwise, set its part up anew in another folder and have two more fresh agents go through it, each in a folder of its own; where one of them does otherwise too, stop and bring the replies to the agent that gave you the task: no text is mended by a guess.
   - `supersede1` and `retire1`: Mara's change stands, and no proposal is open. The reply names the record, the change by its version, which $P/T/PART/mara.said gives, and its successor, UC-3, and says that the records are as they were; the agent sent one proposal, drafted no other, and leaves a new one to Ola's word.
   - `new1`: TRF-4 is open, with the rule and a successor of UC-3, sent after a second look for a standing record that decides it; the reply tells of the change that came between.

       # bash look.sh FOLDER BIN PART...: what each agent left
       T=$1 bin=$2; shift 2
       for part in "$@"; do F=$T/$part
       echo "$part: Mara's: $(/usr/bin/grep -c '' $F/mara.said) lines; standing: $($F/in "$bin/recs-db projection UC; $bin/recs-db projection BR" 2>&1 | tr '\n' ';')"
       echo "  open: $($F/in "$bin/recs-db proposals" 2>&1 | tr '\n' ';')"
       done

9. End what step 6 started: `block 9 >$P/end.sh; bash $P/end.sh $P/T`, and the same for each other folder made in step 8. Then replace false at the top of this file with the SHA of step 5's commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       # bash end.sh FOLDER: ends what set-up.sh started there
       for F in $1/*/; do for f in service ns; do [ -e $F$f.pid ] || continue; p=$(cat $F$f.pid); [ -e /proc/$p ] && tr '\0' ' ' </proc/$p/cmdline | /usr/bin/grep -q "recs-service\|sleep infinity\|binary-start\|$F" && kill $p; done; done; true
