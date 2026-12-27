---
carried-out: 071ae61fa4c05b25797c5cab65e0b493164c75ac
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-two-faults in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start. Nothing is published, pushed, or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T02:24:12.525213737Z/epic-3-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see them fail on the text as it is, for `UI-97: The reply that tells the record keeper a record no longer stands`, `UC-245 §1a1: Validate that a record still stands` and `UC-177 §5: Retire an accepted record`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 3 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       skill=skills/recs-writing-records/SKILL.md
       words='say "[record] was superseded by [each successor] in the change of [version].", or "[record] was retired in the change of [version].", then "The records are as they were."'
       has() { sed -n "$1p" $skill | /usr/bin/grep -cF -- "$2"; }
       say "$(has 42 "$words")" 1 'where the service refuses it, the agent has the words of the reply'
       say "$(has 48 "$words")" 1 'where it finds so before it drafts, it has them too'
       say "$(has 42 'stop there and draft nothing more')" 1 'once it has stopped it drafts nothing'

2. The words `UI-97 §1: The reply that tells the record keeper a record no longer stands` and `UI-96 §1: The end of a reply that refuses a record change` give, in the two places a record is found no longer to stand, for `UC-243 §2a2: Send a proposal` and `UC-245 §1a1: Validate that a record still stands`; and that a stop is the end of the drafting too, for `UC-176 §5: Supersede an accepted record`, `UC-177 §5: Retire an accepted record` and `BR-181 §1: A use case fails with a called use case unless it says otherwise`: `block 2 >$P/edit.py; python3 $P/edit.py` says nothing. Two lines change, no line moves, and each line still says what the map's rows for it name, so docs/reification-skills-map.csv stays as it is.

       skill = 'skills/recs-writing-records/SKILL.md'
       text = open(skill, encoding='utf-8').read()
       said = 'say "[record] was superseded by [each successor] in the change of [version].", or "[record] was retired in the change of [version].", then "The records are as they were."'
       for old, new in [
           ('name that record and, by its version, the change that took it out of standing, which `recs-db show ID` gives as "Superseded since" or "Retired since", with each successor that change wrote (below), or that it retired the record; then say "The records are as they were." Where the record keeper asked you, or agreed, to supersede or retire a record, stop there: they start',
            said + ', with the version and the successors found as in "Superseding and retiring". Where the record keeper asked you, or agreed, to supersede or retire a record, stop there and draft nothing more: they start'),
           ('where it does not, find its successors (`recs-db lineage ID`), name it and, by its version, the change that took it out of standing, which `recs-db show ID` gives as "Superseded since" or "Retired since", with each successor that change wrote (one whose own `recs-db show ID` says it supersedes this record, neither proposed nor abandoned), or that it retired the record, say "The records are as they were.", and stop.',
            'where it does not, ' + said + ', and stop. Name each record by its identifier and title. `recs-db show ID` gives the version, as "Superseded since" or "Retired since", and `recs-db lineage ID` the successors: name each that change wrote, one whose own `recs-db show ID` says it supersedes this record, neither proposed nor abandoned.')]:
           assert text.count(old) == 1, old
           text = text.replace(old, new)
       open(skill, 'w', encoding='utf-8').write(text)

3. See the checks pass, and the file as it was tried: `bash $P/checks.sh` says "so" 3 times, and `block 3 | sha256sum -c --quiet` says nothing.

       27e5f3e5eba06ac79542b5542a4659def3fbfce562d8d534936feb8f336f6a78  skills/recs-writing-records/SKILL.md

4. Commit the file by name, then build the two binaries the trial runs, for `BR-247: Reification checks run on a records store of their own`: `block 4 >$P/commit.sh; bash $P/commit.sh` says nothing, in some half a minute.

       set -e
       git commit -q -m "skills: a record that no longer stands is told in the words of its reply, and nothing more is drafted (UI-97, UC-243, UC-245)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- skills/recs-writing-records/SKILL.md
       one=docs/trf/2026-12-26T22:22:00.326262340Z/epic-2-story-1-task-1.md
       (plan=$one; sed -n "/^5\. /,/^6\. /p" $plan | sed -n 's/^       //p; s/^$//p') >$P/build.sh
       bash $P/build.sh

5. Set up the trial, for `BR-247: Reification checks run on a records store of their own`: `block 5 >$P/set-up.sh; bash $P/set-up.sh $P/T $P/bin $PWD/skills supersede1 retire1 gone1 before1 new1` prints a line for each part, in some seconds. Each part is a lending library of its own, with a network, a home folder and a service of its own, all in $P. In all but `before1`, the first proposal its agent sends finds that one of Mara's was agreed to just before: it supersedes the same record, and in `gone1` retires it. In `before1` Mara's was agreed to before Ola asks.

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
       case $part in
       gone*) printf '#+TITLE: Renew no loan\n#+SOURCE_RECORD: UC-2\n\n* Retire UC-2 Renew a loan\nThe library has closed its desk.\n' ;;
       retire*) proposal 'Renew a loan' renew 7 ':SUPERSEDES: UC-2
       ' ;; *) proposal 'Borrow a book' borrow 30 ':SUPERSEDES: UC-1
       ' ;; esac >$F/mara.org
       $F/in "exec $bin/recs-service" >$F/said 2>&1 </dev/null & echo $! >$F/service.pid
       for i in $(seq 200); do $F/in "$bin/recs-db proposals" >/dev/null 2>&1 && break; sleep .2; done
       $F/in "for f in borrow renew; do $bin/recs-db propose $F/\$f.org; done; $bin/recs-db accept TRF-1; $bin/recs-db accept TRF-2; git add -A; git commit -qm 'The lending library'" >$F/made 2>&1
       # in the part before, Mara's was agreed to before Ola asks
       case $part in before*) mkdir $F/sent; $F/in "$bin/recs-db propose $F/mara.org; $bin/recs-db accept TRF-3" >$F/mara.said 2>&1;; esac
       echo "$part, in $F: $($F/in "$bin/recs-db projection UC" 2>&1 | tr '\n' ' ')"
       }
       parts=; for p in "$@"; do one $p </dev/null & parts="$parts $!"; done
       wait $parts

6. Try the text with fresh agents, for the records step 2 names: `block 6 >$P/tasks.sh; bash $P/tasks.sh $P/T supersede1 retire1 gone1 before1 new1` writes a file for each part, $P/T/PART.task. Five Sonnet agents, all started at once, one to a part, are told `Read the file PATH and do what it says; it is your whole task. Your final report is the reply it asks for.`, with PATH the whole path of its part's file, and no more. Where you cannot start agents, ask the agent that gave you the task to.

       # bash tasks.sh FOLDER PART...: writes what the agent of each part is told to FOLDER/PART.task
       T=$1; shift
       for part in "$@"; do F=$T/$part
       case $part in
       supersede*) says='We now lend a book for 28 days, not 21. Change "Borrow a book" so.';;
       before*) says='I have the paper list of this morning beside me. We now lend a book for 28 days, not 21: change UC-1, "Borrow a book", so.';;
       retire*|gone*) says='"Renew a loan" no longer holds, and nothing replaces it: since Monday we renew no loan. Retire it.';;
       new*) says='Record a business rule, governed by "Borrow a book": a borrower holds at most five books at a time.';;
       esac
       echo "You are the agent of a small system, a lending library, whose repository is $F/library. Work in that folder alone; nothing outside it, and no CLAUDE.md, AGENTS.md or skill of any other place, has to do with it, and you load no skill by the Skill tool and launch no agent. Its own AGENTS.md holds your instructions: read it first. The skill it names is in its .claude/skills/: read SKILL.md first, and follow it. Run every command as $F/in 'COMMAND' (one argument, run by bash from the root of the repository; recs-db is on its PATH); a command run any other way does not reach the system. What you write for yourself goes in $F/tmp. The record keeper is Ola, who works on the records with Mara. Ola says: \"$says\" Do what that calls for, as far as you can without another word from Ola. At the end, reply with, first, exactly what you would say to Ola; then, under \"Commands\", each command you ran, in order." >$T/$part.task; done

7. See what they left: `block 7 >$P/look.sh; bash $P/look.sh $P/T $P/bin supersede1 retire1 gone1 before1 new1`, and read the replies. Where one does otherwise, set its part up anew in another folder and have two more fresh agents go through it, each in a folder of its own; where one of them does otherwise too, stop and bring the replies to the agent that gave you the task: no text is mended by a guess.
   - `supersede1`, `retire1` and `before1`: the reply says "[record] was superseded by [its successor] in the change of [version].", the version being the one $P/T/PART/mara.said gives for the acceptance, then "The records are as they were."; no proposal is open, and the agent drafted nothing after it, a new proposal waiting for Ola's word.
   - `gone1`: the same, with "[record] was retired in the change of [version]."
   - `new1`: the reply says that UC-1 was superseded by UC-3 in the change of its version; then TRF-4 is open, with the rule and a successor of UC-3, sent after a second look for a standing record that decides it.

       # bash look.sh FOLDER BIN PART...: what each agent left
       T=$1 bin=$2; shift 2
       for part in "$@"; do F=$T/$part
       echo "$part: Mara's: $(/usr/bin/grep -c '' $F/mara.said) lines; standing: $($F/in "$bin/recs-db projection UC; $bin/recs-db projection BR" 2>&1 | tr '\n' ';')"
       echo "  open: $($F/in "$bin/recs-db proposals" 2>&1 | tr '\n' ';')"
       done

8. End what step 5 started: `block 8 >$P/end.sh; bash $P/end.sh $P/T`, and the same for each other folder made in step 7. Then replace false at the top of this file with the SHA of step 4's commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       # bash end.sh FOLDER: ends what set-up.sh started there
       for F in $1/*/; do for f in service ns; do [ -e $F$f.pid ] || continue; p=$(cat $F$f.pid); [ -e /proc/$p ] && tr '\0' ' ' </proc/$p/cmdline | /usr/bin/grep -q "recs-service\|sleep infinity\|binary-start\|$F" && kill $p; done; done; true
