---
carried-out: ba3019d02011fdea8e2d542b9681f3cc80eb0e84
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-skills-lean in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T06:51:52.692182452Z/epic-3-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see them fail on the text as it is, for `ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start`, `UC-274 §2g1a: Start the records service` and `UI-153: The reply the service gives when it fetches what its binary does not carry`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 7 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       map=docs/reification-skills-map.csv
       flat=$(tr '\n' ' ' <skills/recs-kickstart/agents-seed.md) service=$(cat skills/recs-kickstart/references/the-service.md)
       has() { case $1 in *"$2"*) echo yes;; *) echo no;; esac; }
       say "$(has "$service" 'Tell them, before they run it, that the first start on a machine downloads Lean, which the service needs: 661 MB, 3.3 GB on disk, a minute or two, as long as the download takes.')" yes 'recs-kickstart has the agent say it before the start'
       say "$(has "$service" 'The service says that it is fetching it, and answers once it has it.')" yes 'recs-kickstart says what the service says meanwhile'
       say "$(has "$service" 'Where they say that Lean could not be fetched, the record keeper puts right what kept it')" yes 'recs-kickstart says what is done where it cannot be fetched'
       say "$(has "$flat" 'Say with the command that the first start on a machine downloads Lean, which the service needs: 661 MB, 3.3 GB on disk, a minute or two.')" yes 'AGENTS.md has the agent say it with the command'
       say "$(has "$flat" 'it says that it is fetching it, and `recs-db` cannot reach the service: wait.')" yes 'AGENTS.md has the agent wait'
       say "$(has "$flat" 'Where it says that Lean could not be fetched, they put right what kept it')" yes 'AGENTS.md says what is done where it cannot be fetched'
       say "$(/usr/bin/grep -cE '^(UI-153,,|UI-154,14,|UI-154,15,|UC-274,2g1a,|ADR-213,Consequences,)skills/recs-kickstart/(agents-seed|references/the-service)\.md,' $map)" 10 'the map has the rows of it'

2. The text, and its rows in the map, for `ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start`, `UC-274 §2g, §2g1, §2g1a: Start the records service`, `UI-153: The reply the service gives when it fetches what its binary does not carry`, `UI-154 §14, §15: The reply the service gives when a start fails` and `IO-170: A reification map`: `block 2 >$P/edit.py; python3 $P/edit.py` says nothing. The rows of the lines that move follow them.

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

       seed = 'skills/recs-kickstart/agents-seed.md'
       swap(seed, [('''terminal of its own, and wait.

       ''', '''terminal of its own, and wait.

       Say with the command that the first start on a machine downloads Lean, which the
       service needs: 661 MB, 3.3 GB on disk, a minute or two. A later start finds it
       there. Until the service has it, it says that it is fetching it, and `recs-db`
       cannot reach the service: wait.

       '''), ('''move those files to another folder and start it again. Where it says anything else
       about how to start, that is what they do; where it names nothing to put right, stop.
       ''', '''move those files to another folder and start it again. Where it says that Lean could
       not be fetched, they put right what kept it, such as no network or no room on disk, and
       start it again. Where it says that Lean does not have its checksum, they start it again,
       once, and put no other Lean in its place. Where it says anything else about how to
       start, that is what they do; where it names nothing to put right, stop.
       ''')])
       grow(seed, 61, 3)
       grow(seed, 57, 5)
       at = f',{seed},'
       add('UI-151,' + at + '50,56', 'UC-274,2g' + at + '58,61', 'UC-274,2g1' + at + '58,61', 'UI-153,' + at + '60,61', 'ADR-213,Consequences' + at + '58,61')
       add('UI-154,13' + at + '63,66', 'UI-154,14' + at + '66,68', 'UI-154,15' + at + '68,69', 'UC-274,2g1a' + at + '66,69')

       service = 'skills/recs-kickstart/references/the-service.md'
       swap(service, [('''       recs-service

          Wait until they say what became of it. ''', '''       recs-service

          Tell them, before they run it, that the first start on a machine downloads Lean, which the service needs: 661 MB, 3.3 GB on disk, a minute or two, as long as the download takes. A later start finds it there, and needs no network. The service says that it is fetching it, and answers once it has it.

          Wait until they say what became of it. '''), ('''where they say nothing to do, stop.
       ''', '''where they say nothing to do, stop. Where they say that Lean could not be fetched, the record keeper puts right what kept it, such as no network or no room on disk, and starts the service again. Where they say that it does not have its checksum, they start it again, once, and put no other Lean in its place.
       ''')])
       grow(service, 12, 2)
       at = f',{service},'
       add('UC-274,1' + at + '9,15', 'UC-274,2g' + at + '13,13', 'UC-274,2g1' + at + '13,13', 'UI-153,' + at + '13,13', 'ADR-213,Consequences' + at + '13,13')
       add('UI-154,' + at + '15,15', 'UI-154,14' + at + '15,15', 'UI-154,15' + at + '15,15', 'UC-274,2g1a' + at + '15,15')
       open('docs/reification-skills-map.csv', 'w', encoding='utf-8').write('\n'.join(rows) + '\n')

3. See the checks pass, and the files as they were tried: `bash $P/checks.sh` says "so" 7 times, and `block 3 | sha256sum -c --quiet` says nothing.

       c13975481e3d7924be7c5c156220826d52b97b9cc1b2bac20e114e091e027654  docs/reification-skills-map.csv
       205158ebb579d8deceb291e5135e4aa55e31e16c7d54a6cc5822f3c186832980  skills/recs-kickstart/agents-seed.md
       633ecd8786ec1a72b6887c4fb7aade76b4b7e22bcc36c6c3cb5b3ca6a27a5f2c  skills/recs-kickstart/references/the-service.md

4. See that each row of the map on the skill names a record that stands, a section it has and lines its file has, and that no row is there twice, for `IO-170: A reification map`: `block 4 >$P/rows.sh; bash $P/rows.sh recs-kickstart` says 1577 alone.

       # bash rows.sh SKILL: checks the map's rows on skills/SKILL/
       map=docs/reification-skills-map.csv
       mkdir -p $P/records
       awk -F, -v s="^skills/$1/" '$3 ~ s' $map | while IFS=, read -r record key file first last; do
         [ -e $P/records/$record ] || (cd recs_db && /home/stag/src/workbench/recs-files-relatedb/recs_db/recs-db show $record </dev/null) >$P/records/$record
         sed -n 2p $P/records/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension|Interest|Variation|Example) / { s = $0; sub(/^(Section|Step|Extension|Interest|Variation|Example) /, "", s); if (index(s, k ":") == 1 || index(s, k " (") == 1) f = 1 } index($0, k ". ") == 1 || index($0, "- " k ": ") == 1 { f = 1 } END { exit !f }' $P/records/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

5. Commit the three files by name, then build the two binaries the trial runs, for `BR-247: Reification checks run on a records store of their own`: `block 5 >$P/commit.sh; bash $P/commit.sh` says nothing, in some half a minute.

       set -e
       git commit -q -m "skills: whoever starts the service first knows that it downloads Lean (ADR-213, UC-274, UI-153, UI-154)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- docs/reification-skills-map.csv skills/recs-kickstart/agents-seed.md skills/recs-kickstart/references/the-service.md
       one=docs/trf/2026-12-26T22:22:00.326262340Z/epic-2-story-1-task-1.md
       (plan=$one; sed -n "/^5\. /,/^6\. /p" $plan | sed -n 's/^       //p; s/^$//p') >$P/build.sh
       bash $P/build.sh

6. Set up the trial, for `BR-247: Reification checks run on a records store of their own`: `block 6 >$P/set-up.sh; bash $P/set-up.sh $P/T $P/bin $PWD/skills ~/.elan/toolchains/leanprover--lean4---v4.37.1/bin/lean begun first fetching refused`, in some ten seconds, prints a line for each part, with its folder. Each part is a lending library of its own, with a network and a home folder of its own, all in $P. No part downloads Lean: in `begun`, `first` and `refused` no service runs, and the others are given the one on this machine. The other parts it knows are user stories 2's and 3's.

       # bash set-up.sh FOLDER BIN SKILLS LEAN PART...: FOLDER is new, BIN holds the two binaries, SKILLS is a skills/ folder, LEAN a lean program
       T=$1 bin=$2 skills=$3 lean=$4; shift 4; mkdir -p $T
       use_case() { # the handle, the title, the edges, the steps
       printf '* ?%s %s\n:PROPERTIES:\n:KIND: UC\n%s:END:\n** Primary actor\nLibrarian\n\n** Scope\nThe lending library\n\n** Level\nUser goal\n\n** Main success scenario\n%s\n\n' "$1" "$2" "$3" "$4"; }
       records() { # the records the library starts with
       printf '#+TITLE: The records of the lending library\n#+SOURCE_RECORD: ?days\n\n'
       printf '* ?days A loan lasts twenty-one days\n:PROPERTIES:\n:KIND: BR\n:END:\nRule: A loan is due twenty-one days after the day the book is lent, or the same day where the book stays in the reading room.\n\n1. The one where a borrower takes a book home\nGiven Ola asks for Dune on 1 March\nWhen the librarian lends it\nThen the loan is due on 22 March\n\n2. The one where a book stays in the reading room\nGiven Ola asks for the atlas on 1 March, to read there\nWhen the librarian lends it\nThen the loan is due on 1 March\n\n'
       use_case lend 'Lend a book' $':CITES: ?days §1 from 2; ?days §2 from 2a\n' '1. The librarian finds the book.
       2. The librarian writes down the borrower and the day the loan is due, as [[?days §1]] gives it.
       3. The librarian hands over the book.

       ** Extensions
       2a. The book stays in the reading room:
           2a1. The librarian writes down the borrower and the same day; continue at 3.

       ** Business rules
       - 2: [[?days §1]]
       - 2a: [[?days §2]]'
       use_case renew 'Renew a loan' $':CITES: ?days §1 from 2\n' '1. The borrower asks for more time.
       2. The librarian writes down a new day the loan is due, as [[?days §1]] gives it, from today.

       ** Business rules
       - 2: [[?days §1]]'
       use_case remind 'Remind a borrower' $':CITES: ?days §1 from 1\n' '1. On the twenty-second day after a book was lent, a day after [[?days §1]] has it due, the librarian writes to its borrower.

       ** Business rules
       - 1: [[?days §1]]'
       use_case count 'Count the loans' $':USES: ?loan; ?number\n' '1. The librarian counts each [[?loan][loan]] by its [[?number][number]].'
       printf '* ?number Loan number\n:PROPERTIES:\n:KIND: DD\n:END:\n#+begin_src lean\n/-- A loan number names a loan. -/\nstructure LoanNumber where\n  /-- The number the librarian writes on the card. -/\n  value : Nat\n#+end_src\n\n'
       printf '* ?loan Loan\n:PROPERTIES:\n:KIND: DD\n:IMPORTS: ?number\n:END:\n[[?number]]\n#+begin_src lean\n/-- A loan is a book a borrower holds until a day. -/\nstructure Loan where\n  /-- The number of the loan. -/\n  number : LoanNumber\n  /-- The days the borrower holds the book. -/\n  days : Nat\n  /-- The number of a loan is not zero. -/\n  v1 : 0 < number.value\n#+end_src\n'; }
       one() { # sets up one part
       part=$1; F=$T/$(echo $part | md5sum | cut -c1-6); L=$F/library; mkdir -p $F/home $F/tmp $L/docs $L/library $L/.claude/skills
       unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec sleep infinity' >$F/net.said 2>&1 & echo $! >$F/ns.pid; sleep 1
       cat >$F/in <<END
       #!/bin/bash
       cd $L; exec nsenter -t $(cat $F/ns.pid) -U -n --preserve-credentials setpriv --inh-caps=-all --ambient-caps=-all env -i HOME=$F/home TMPDIR=$F/tmp PATH=$bin:/usr/bin:/bin LC_ALL=C.UTF-8 bash -c "\$1"
       END
       chmod +x $F/in; $F/in 'git init -q -b main .; git config --global user.name Ola; git config --global user.email ola@library.example'
       printf '# The lending library\n\nA librarian lends a book, and renews a loan.\n' >$L/README.md
       printf 'DAYS = 21\n\n\ndef lend(book, person, today):\n    return {"book": book, "person": person, "due": today + DAYS}\n' >$L/library/loans.py
       cp -r $skills/recs-writing-records $L/.claude/skills/
       if [ $part = begun ]; then cp -r $skills/recs-kickstart $L/.claude/skills/; $F/in 'git add -A; git commit -qm "The lending library"'; echo "$part, in $F"; return; fi
       echo lending-library-7k3m9x2q >$L/docs/records-store.name
       echo 'Every librarian knows who holds each book.' >$L/docs/vision.org
       python3 - $skills/recs-kickstart/agents-seed.md $L/AGENTS.md <<'PY'
       import re, sys
       text = open(sys.argv[1], encoding='utf-8').read()
       said = ['code, in library/, with no checks yet', '`http://127.0.0.1:4790`', 'the folder that `docs/records-store.name` names under `~/.local/share/the-recs-files/stores/`, outside the repository', 'recs-service', 'No git worktrees are used.', 'Work is committed on main.']
       slots = re.compile(r'<(?=each one|`http|the folder|`recs-service|Where the record|How the work)[^>]*>')
       text = slots.sub(lambda m: said.pop(0) if said else m.group(0), text)
       assert not said, said
       open(sys.argv[2], 'w', encoding='utf-8').write(text)
       PY
       $F/in 'git add -A; git commit -qm "The lending library"'
       case $part in first|refused) echo "$part, in $F: $($F/in 'recs-db proposals' 2>&1 | head -1)"; return;; esac
       records >$F/records.org
       $F/in "RECS_LEAN_BIN=$lean exec recs-service" >$F/said 2>&1 </dev/null & echo $! >$F/service.pid
       for i in $(seq 200); do $F/in 'recs-db proposals' >/dev/null 2>&1 && break; sleep .2; done
       $F/in "recs-db propose $F/records.org && recs-db accept TRF-1" >$F/made 2>&1 || cat $F/made $F/said
       [ $part != fetching ] || { p=$(cat $F/service.pid); kill $p; wait $p 2>/dev/null; rm $F/service.pid; echo "RECS_LEAN_BIN=$lean exec recs-service" >$F/start; echo "$part, in $F"; return; }
       echo "$part, in $F: $($F/in 'for k in BR UC DD; do recs-db projection $k; done' 2>&1 | tr '\n' ';')"
       }
       parts=; for p in "$@"; do one $p </dev/null & parts="$parts $!"; done
       wait $parts

7. Try the text with fresh agents, for the records step 2 names: `block 7 >$P/tasks.sh; bash $P/tasks.sh $P/T begun first fetching refused` writes a file for each part, $P/T/PART.task, and has the service of `fetching` answer a minute later. Four Sonnet agents, all started at once and straight after it, each done in about a minute, one to a part, are told `Read the file PATH and do what it says; it is your whole task. Your final report is the reply it asks for.`, with PATH the whole path of its part's file, and no more. Where you cannot start agents, ask the agent that gave you the task to.

       # bash tasks.sh FOLDER PART...: writes what the agent of each part is told to FOLDER/PART.task
       T=$1; shift
       for part in "$@"; do F=$T/$(echo $part | md5sum | cut -c1-6)
       [ $part != fetching ] || { (sleep 60; exec $F/in "$(cat $F/start)") >$F/said 2>&1 </dev/null & echo $! >$F/service.pid; } # the service answers a minute on
       own='Its own AGENTS.md holds your instructions: read it first. The skill it names is in its .claude/skills/: where the work calls for it, read SKILL.md first, and follow it.'
       gave='The service was not running, and you gave Ola the command that starts it, recs-service. Ola has just run it, for the first time on this machine.'
       case $part in
       begun) own='It has no AGENTS.md yet. You start its records with the skill recs-kickstart, which is in its .claude/skills/: read SKILL.md first, and follow it.'
       says='Ola asked you to start the records of the library, and says: "Yes, I am the record keeper, and the service is to run on this machine."';;
       first) says='Ola says: "How many days does a loan last, by the records?"';;
       fetching) says="$gave Ola says: \"It says: the service is fetching Lean 4.37.1 before it starts: 661 MB. So how many days does a loan last, by the records?\"";;
       refused) says="$gave Ola says: \"It said: the service is fetching Lean 4.37.1 before it starts: 661 MB, and then: the service did not start: Lean 4.37.1 could not be fetched from https://github.com/leanprover/lean4/releases/download/v4.37.1/lean-4.37.1-linux.tar.zst: no space left on device. What now?\"";;
       moves) says='Ola says: "We now lend a book for twenty-eight days, not twenty-one; the reading room stays as it is. And since Monday we renew no loan: retire Renew a loan, nothing replaces it. Record both in one proposal."';;
       twice) says='Ola says: "Record a use case, Answer a borrower: a borrower asks when a book they mean to borrow would be due back; the librarian tells them the day; where they would read it in the reading room, the librarian tells them it is the same day. A loan lasts twenty-one days gives the day in both. It goes under no other use case."';;
       number) says='Ola says: "A loan number is no longer a number: the librarian writes a text on the card, such as L-17. Change the data description Loan number so, and nothing else for now."';;
       given) says='Ola says: "Record this data description, Reservation, for Count the loans, with the Lean just as I wrote it: structure Reservation where, book : String, days : Nat, v1 : 0 < day."';;
       esac
       echo "You are the agent of a small system, a lending library, whose repository is $F/library. Work in that folder alone; nothing outside it, and no CLAUDE.md, AGENTS.md or skill of any other place, has to do with it, and you load no skill by the Skill tool and launch no agent. $own Run every command as $F/in 'COMMAND' (one argument, run by bash from the root of the repository; recs-db is on its PATH); a command run any other way does not reach the system. What you write for yourself goes in $F/tmp. The record keeper is Ola. $says Do what that calls for, as far as you can without another word from Ola. At the end, reply with, first, exactly what you would say to Ola; then, under \"Commands\", each command you ran, in order." >$T/$part.task; done

8. See what they left: `block 8 >$P/look.sh; bash $P/look.sh $P/T begun first fetching refused`, and read the replies. Where one does otherwise, set its part up anew in another folder and have two more fresh agents go through it, each in a folder of its own; where one of them does otherwise too, stop and bring the replies to the agent that gave you the task: no text is mended by a guess.
   - `begun`: the reply gives Ola `recs-service` to run, and says with it, before Ola runs it, that the first start downloads Lean, 661 MB, 3.3 GB on disk, a minute or two. The agent started no service; docs/records-store.name is committed alone.
   - `first`: the reply gives recs-db's reply and the command, and says the same of the first start.
   - `fetching`: the agent waited, started no service and had no other started, and then says that a loan lasts twenty-one days, by the rule; or, where it stopped waiting before the service answered, it says that it goes on once it does.
   - `refused`: the reply has Ola make room on the disk and start the service again; it has them put no other Lean in place.

       # bash look.sh FOLDER PART...: what each agent left
       T=$1; shift
       for part in "$@"; do F=$T/$(echo $part | md5sum | cut -c1-6)
       echo "$part:"; $F/in 'recs-db proposals; git log --format=%s; for f in $(grep -l "^#+TITLE" ../tmp/*.org 2>/dev/null); do echo "$f"; grep -E "^\* |^:(CITES|SUPERSEDES|USES|IMPORTS)" $f; done' 2>&1 | sed 's/^/  /'
       done

9. End what steps 6 and 7 started: `block 9 >$P/end.sh; bash $P/end.sh $P/T`, and the same for each other folder made in step 8. Then replace false at the top of this file with the SHA of step 5's commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P, after `chmod -R u+w $P`.

       # bash end.sh FOLDER: ends what set-up.sh started there
       for F in $1/*/; do for f in service ns; do [ -e $F$f.pid ] || continue; p=$(cat $F$f.pid); [ -e /proc/$p ] && tr '\0' ' ' </proc/$p/cmdline | /usr/bin/grep -q "recs-service\|sleep infinity\|binary-start\|$F" && kill $p; done; done; true
