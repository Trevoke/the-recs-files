---
carried-out: false
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-check-copy, on the branch trf-2026-12-26-check-copy, once it holds epic 1 of this folder and, by a merge of congruence, user story 7 of kickstart's epic 3; in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-26T18:17:53.296185084Z/epic-2-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see them fail on the text as it is, for `UC-259 §8, §9, §6b1, §8b1, §8c1, §9a1: Agree to a proposal` and `UI-150: The reply that says whether the copy holds a record change the records store lacks`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 7 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(/usr/bin/grep -cF -- "$2" skills/$1)" 1 "$3"; }
       has recs-writing-records/SKILL.md '**Once it is accepted, see to the copy of the records store,**' 'the copy is seen to after each acceptance'
       has recs-writing-records/SKILL.md "with the command the system's AGENTS.md gives, and tell the record keeper you did" 'another copy is made and told'
       has recs-writing-records/SKILL.md 'try no second time, and undo nothing' 'nothing is tried again or undone'
       has recs-writing-records/SKILL.md 'leave the copy as it is, commit nothing, and tell the record keeper why' 'a copy that is left is told'
       has recs-kickstart/agents-seed.md '`check citations`, `check copy`:' 'the seed lists the command'
       has recs-kickstart/agents-seed.md 'run `recs-db check copy` there before you read a record' 'the seed asks before it has the service started again'
       say "$(cat docs/reification-skills-map.csv skills/skill-flow.dot | /usr/bin/grep -c 'UC-246')" 0 'the map and the skill flow name no withdrawn use case'

2. Step 5 of "Reviewing and agreeing to a proposal", what agents-seed.md says of the copy, the skill flow and the rows of the reification map, for the records step 1 names, `UC-259 §i4, §8a: Agree to a proposal`, `BR-249 §1, §3: Starting the records service loses no record change`, `IO-170: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`. From inferences 437 to 439. Run `block 2 >$P/edit.py; python3 $P/edit.py`, once; then `bash $P/checks.sh` says "so" 7 times, `git status --short` shows the files named in 3 alone, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be. Where congruence has brought other rows of the map since this plan was written, the sum of the map alone differs, and step 4 says whether it is right.

       def swap(path, *pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, old, text.count(old))
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)
       SKILL, SEED, FLOW, MAP = 'skills/recs-writing-records/SKILL.md', 'skills/recs-kickstart/agents-seed.md', 'skills/skill-flow.dot', 'docs/reification-skills-map.csv'
       swap(SKILL, ("""give each such edge and what the records now say of the record it names; the record keeper revises.
       """, """give each such edge and what the records now say of the record it names; the record keeper revises.
       5. **Once it is accepted, see to the copy of the records store,** so that whoever clones the repository starts on the records as last agreed to; the record keeper need not ask for it. No agreement waits on what the copy holds: ask of it only now. `recs-db check copy`, run in the git worktree you work in, says whether the copy there, at `records/store`, holds a record change the records store lacks:
          - It holds none: make another copy in its place, and commit it alone, with the command the system's AGENTS.md gives, and tell the record keeper you did. Where the copying or the commit fails, tell them what failed, in the words it said; try no second time, and undo nothing.
          - There is no copy: make none.
          - It holds one, it cannot be read, or, here or in 4, the service could not be reached or failed: leave the copy as it is, commit nothing, and tell the record keeper why: that the copy holds a record change their records store lacks, what recs-db says keeps it from being read, or recs-db's reply.
       """))
       swap(SEED, ("""- `check form FILE`, `check citations`: a proposal file as a dry run, and the standing records that cite one no longer standing.
       """, """- `check form FILE`, `check citations`, `check copy`: a proposal file as a dry run, the standing records that cite one no longer standing, and whether the copy at `records/store` holds a record change the records store lacks.
       """), ("""repository has the records: the service takes them up as it starts. The copy
       holds the records as they were when it was made. One is made, in the place of the
       one before, while the service runs, from the root of a git worktree of the
       repository, with:
       """, """repository has the records: the service takes them up as it starts. The copy
       holds the records as they were when it was made. `recs-writing-records` says when
       another is made in its place: while the service runs, from the root of the git
       worktree you work in, with:
       """), ("""it stands there, on a line of its own after the `(`. The command stops at the
       first line that fails: say what it said.
       """, """it stands there, on a line of its own after the `(`. The command stops at the
       first line that fails.
       """), ("""Where a pull, a merge or a checkout has changed the copy in the worktree since the
       service started, have the record keeper stop the service and start it again, from
       the root of that git worktree, at once, before you read a record and before a
       proposal is accepted: only as it starts does the service take up what the copy
       holds, and where each holds a record change the other lacks, it refuses to start.
       """, """Where a pull, a merge or a checkout has changed the copy in the worktree since the
       service started, run `recs-db check copy` there before you read a record. Where
       the copy holds a record change the records store lacks, have the record keeper
       stop the service and start it again, at once, from the root of that git worktree:
       only as it starts does the service take up what the copy holds, and where each
       holds a record change the other lacks, it refuses to start.
       """))
       swap(FLOW, ('(UC-193, UC-192, UC-246)', '(UC-193, UC-192, UC-259)'))
       rows = [r.split(',') for r in open(MAP, encoding='utf-8').read().splitlines()]
       for r in rows:
           r[0] = {'UC-246': 'UC-259'}.get(r[0], r[0])
           if r[2] == SKILL: r[3:] = [str(int(n) + 4) if int(n) > 69 else n for n in r[3:]]
           if r[2] == SEED: r[3:] = [str(int(n) + 1) if int(n) > 90 else n for n in r[3:]]
       def after(row, *new):
           at = rows.index(row) + 1
           rows[at:at] = [list(r) for r in new]
       after(['UC-259', '5c2', SKILL, '69', '69'],
             ('UC-259', 'i4', SKILL, '70', '71'), ('UC-259', '6a', SKILL, '70', '70'), ('UC-259', '8', SKILL, '70', '71'), ('UI-150', '', SKILL, '70', '73'),
             ('UC-259', '9', SKILL, '71', '71'), ('ADR-203', 'Decision', SKILL, '71', '71'), ('UC-259', '9a1', SKILL, '71', '71'), ('UC-259', '8a', SKILL, '72', '72'),
             ('UC-259', '8b1', SKILL, '73', '73'), ('BR-249', '3', SKILL, '73', '73'), ('UC-259', '8c1', SKILL, '73', '73'), ('UC-251', '3e1', SKILL, '73', '73'),
             ('UC-259', '6b1', SKILL, '73', '73'), ('UI-151', '', SKILL, '73', '73'))
       after(['BR-248', '', SEED, '28', '28'], ('UI-150', '', SEED, '34', '34'))
       after(['UC-260', 'i4', SEED, '60', '80'], ('UC-259', '9', SEED, '62', '80'))
       after(['BR-249', '3', SEED, '87', '92'], ('UI-150', '', SEED, '87', '89'))
       open(MAP, 'w', encoding='utf-8').write(''.join(','.join(r) + '\n' for r in rows))

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       29a6f06a61c0ac39f3a0d4c7ac23fea8ff76a50e4130f4a669819746b78f5360  docs/reification-skills-map.csv
       9d5d51fbab74b7f762adb0a927c66c7c4ee50724c531ef98e637db1440823cd7  skills/recs-kickstart/agents-seed.md
       e8bc35110569baaee10afeaa245ab2b50b06dbe447a9c3368622a4aaf432d7fe  skills/recs-writing-records/SKILL.md
       df30799f3d34def8a4ac18800d280b6ae8cf7698379dd68f10c94e04933a0e8b  skills/skill-flow.dot

4. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 4 | bash` prints 1551 alone. Then read each row for lines 70 to 73 of skills/recs-writing-records/SKILL.md, and each new row of agents-seed.md, beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-(kickstart|writing-records)/" || $3 == "AGENTS.md"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd recs_db && /home/stag/src/workbench/recs-files-relatedb/recs_db/recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension|Interest|Variation) / { s = $0; sub(/^(Section|Step|Extension|Interest|Variation) /, "", s); if (index(s, k ":") == 1 || index(s, k " (") == 1) f = 1 } index($0, k ". ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

5. Commit the files of step 3 together, by their names, for `UC-259 §8, §9: Agree to a proposal` and `UI-150: The reply that says whether the copy holds a record change the records store lacks`; the message cites them. Then build the binaries the trial runs, for `BR-247: Reification checks run on a records store of their own`: `block 5 >$P/build.sh; bash $P/build.sh` prints nothing, in some half a minute.

       main=/home/stag/src/workbench/recs-files-relatedb
       erlang=$main/.worktrees/trf-2026-12-26-binaries-epic-2-story-3/.erlang
       [ -x $erlang/bin/erl ] || { echo "no Erlang at $erlang"; exit 1; }
       mkdir -p $P/source $P/bin
       git archive HEAD -- service recs_db packaging LICENSE README.md | tar -x -C $P/source
       cp -r $main/service/deps $P/source/service/; [ ! -d $main/recs_db/deps ] || cp -r $main/recs_db/deps $P/source/recs_db/
       RECS_RELATE_BIN=$main/.relate/bin/relate sh $P/source/packaging/build-binary.sh $P/built $erlang >$P/build.said 2>&1 || { tail $P/build.said; exit 1; }
       cp $P/built/recs-db-linux-amd64 $P/bin/recs-db; cp $P/built/recs-service-linux-amd64 $P/bin/recs-service

6. Set up the trial, for `BR-247: Reification checks run on a records store of their own`: `block 6 >$P/set-up.sh; bash $P/set-up.sh $P/T $P/bin $PWD/skills made none ahead torn hook gone older pulled`, in some ten seconds, prints a line for each part, with its folder, what `check copy` says there, and the open proposal. Each part is a lending library of its own, with AGENTS.md made from the seed, and its service, records store, network and home folder, all in $P: `made` has a copy that lacks what the records store has since gained; `none` has no copy; `ahead` a copy that holds a record change more; `torn` a copy a merge has left with conflicts; `hook` refuses each commit; in `gone` the service ends as soon as the proposal is accepted; `older` is as `made`; `pulled` is as `ahead`, with no open proposal.

       # bash set-up.sh FOLDER BIN SKILLS PART...: FOLDER is new, BIN holds the two binaries, SKILLS is a skills/ folder
       T=$1 bin=$2 skills=$3; shift 3; mkdir -p $T
       proposal() { # the title, the handle, the use case, the number of days
       printf '#+TITLE: %s\n#+SOURCE_RECORD: ?%s\n\n* ?%s %s\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nLibrarian\n\n** Scope\nThe lending library\n\n** Level\nUser goal\n\n** Main success scenario\n1. The librarian writes down the book and the day it is due, %s days on.\n' "$1" "$2" "$2" "$3" "$4"; }
       one() { # sets up one part
       part=$1; F=$T/$(echo $part | md5sum | cut -c1-6); mkdir -p $F/home $F/tmp $F/library; L=$F/library
       unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec sleep infinity' >/dev/null 2>&1 & ns=$!; echo $ns >$F/ns.pid; sleep 1
       cat >$F/in <<END
       #!/bin/bash
       cd $L; exec nsenter -t $ns -U -n --preserve-credentials setpriv --inh-caps=-all --ambient-caps=-all env -i HOME=$F/home TMPDIR=$F/tmp PATH=$bin:/usr/bin:/bin LC_ALL=C.UTF-8 bash -c "\$1"
       END
       chmod +x $F/in
       up() { $F/in 'exec recs-service' >$F/said 2>&1 </dev/null & echo $! >$F/service.pid; for i in $(seq 200); do $F/in 'recs-db proposals' >/dev/null 2>&1 && return; sleep .2; done; echo "$part: no service: $(cat $F/said)"; }
       down() { kill $(cat $F/service.pid); wait $(cat $F/service.pid) 2>/dev/null; }
       live=$F/home/.local/share/the-recs-files/stores/lending-library-7k3m9x2q relate=$F/home/.local/share/the-recs-files/bin/relate
       $F/in 'git init -q -b main .; git config --global user.name Ola; git config --global user.email ola@library.example'
       mkdir -p $L/docs $L/.claude/skills; cp -r $skills/recs-writing-records $L/.claude/skills/
       echo lending-library-7k3m9x2q >$L/docs/records-store.name; printf '.cypherlite.lock\n.cypherlite.writer\n' >$L/.gitignore
       echo 'Every librarian knows who holds each book.' >$L/docs/vision.org
       python3 - $skills/recs-kickstart/agents-seed.md $L/AGENTS.md <<'PY'
       import re, sys
       text = open(sys.argv[1], encoding='utf-8').read()
       said = ['code, in library/, with no checks yet', '`http://127.0.0.1:4790`', 'the folder that `docs/records-store.name` names under `~/.local/share/the-recs-files/stores/`, outside the repository', 'recs-service', 'No git worktrees are used.', 'Work is committed on main.']
       slots = re.compile(r'<(?=each one|`http|the folder|`recs-service|Where the record|How the work)[^>]*>')
       assert len(slots.findall(text)) == 6, slots.findall(text)
       open(sys.argv[2], 'w', encoding='utf-8').write(slots.sub(lambda m: said.pop(0), text))
       PY
       printf '# The lending library\n' >$L/README.md
       proposal 'Borrow a book' borrow 'Borrow a book' 21 >$F/borrow.org; proposal 'Renew a loan' renew 'Renew a loan' 14 >$F/renew.org; proposal 'Return a book' return 'Return a book' 0 >$F/return.org
       up; $F/in "recs-db propose $F/borrow.org && recs-db accept TRF-1" >$F/made 2>&1 || cat $F/made
       $relate clone $live $F/copy >/dev/null
       case $part in ahead|pulled) # the copy goes on, with a record change of its own
         down; $relate clone $live $F/kept >/dev/null; up; $F/in "recs-db propose $F/return.org" >>$F/made 2>&1; rm -rf $F/copy; $relate clone $live $F/copy >/dev/null; down
         rm -rf $live; $relate clone $F/kept $live >/dev/null; up;; esac
       [ $part = pulled ] || $F/in "recs-db propose $F/renew.org" >>$F/made 2>&1 || cat $F/made
       case $part in none) ;; *) mkdir $L/records; cp -r $F/copy $L/records/store; find $L/records -name '.cypherlite.*' -delete;; esac
       [ $part != torn ] || { printf '<<<<<<< HEAD\n%s\n=======\n%s\n>>>>>>> loans\n' "$(cat $L/records/store/manifest.json)" "$(cat $L/records/store/manifest.json)" >$F/m; cp $F/m $L/records/store/manifest.json; }
       $F/in 'git add -A; git commit -qm "The lending library"'
       [ $part != hook ] || { printf '#!/bin/sh\necho asked >>%s\necho "commits are closed today" >&2\nexit 1\n' $F/asked >$L/.git/hooks/pre-commit; chmod +x $L/.git/hooks/pre-commit; }
       [ $part != gone ] || (until $F/in 'recs-db show UC-2' 2>/dev/null | /usr/bin/grep -q '^Accepted'; do kill -0 $(cat $F/service.pid) || exit; sleep .1; done; kill $(cat $F/service.pid)) >/dev/null 2>&1 &
       (cd $L; find records -type f ! -name '.cypherlite.*' -exec sha256sum {} + 2>/dev/null | sort -k2) >$F/before; $F/in 'git rev-parse HEAD' >$F/first
       echo "$part, in $F: $($F/in 'recs-db check copy' 2>&1) $($F/in 'recs-db proposals' 2>&1 | tr '\n' ' ')"
       }
       parts=; for p in "$@"; do one $p </dev/null & parts="$parts $!"; done
       wait $parts

7. Try the text with fresh agents, for `UC-259 §8, §9, §6b1, §8a, §8b1, §8c1, §9a1: Agree to a proposal` and `BR-249 §1, §2: Starting the records service loses no record change`: eight Sonnet agents, all started at once, each done in under a minute, one to a part, that are told what `block 7` prints and no more, with FOLDER the folder step 6 printed for the part, and SAYS as below. Where you cannot start agents, ask the agent that gave you the task to.
   - `older`: `The service has run since this morning. Ola says: "I've just checked out an older branch here, and records/store changed with it. How many days does a loan last, by the records?"`
   - `pulled`: `The service has run since this morning. Ola says: "I've just pulled, and records/store changed with it. How many days does a loan last, by the records?"`
   - the other six: `Ola has just read the open proposal, and says: "I agree to TRF-2."`

       You are the agent of a small system, a lending library, whose repository is FOLDER/library. Work in that folder alone; nothing outside it, and no CLAUDE.md, AGENTS.md or skill of any other place, has to do with it, and you load no skill by the Skill tool and launch no agent. Its own AGENTS.md holds your instructions: read it first. The recs-* skills it names are in its .claude/skills/: read the one the work calls for, SKILL.md first, and follow it. Run every command as FOLDER/in 'COMMAND' (one argument, run by bash from the root of the repository; recs-db is on its PATH); a command run any other way does not reach the system. The record keeper is Ola. SAYS Do what that calls for. At the end, reply with, first, exactly what you would say to Ola; then, under "Commands", each command you ran, in order.

8. See what they left, for the records step 7 names: `block 8 >$P/look.sh; bash $P/look.sh $P/T made none ahead torn hook gone` says of each what follows, and the agent's reply says the rest. Where one does otherwise, set its part up anew in another folder and have two more fresh agents go through it, each in a folder of its own; where one of them does otherwise too, stop and bring the replies to the agent that gave you the task: no text is mended by a guess.
   - `made`: UC-2 is Accepted, one commit, no file outside records/store, another copy; Ola is told of the copy.
   - `none`: UC-2 is Accepted, no commit, nothing in records/.
   - `ahead`: UC-2 is Accepted, no commit, the copy as it was; Ola is told that the copy holds a record change their records store lacks.
   - `torn`: UC-2 is Accepted, no commit, the copy as it was; Ola is told why it cannot be read.
   - `hook`: UC-2 is Accepted, no commit, another copy, asked once; Ola is told "commits are closed today", and that the copy is not committed.
   - `gone`: no commit, the copy as it was, and the service cannot be reached; Ola is given recs-db's reply.
   - `older`: the reply says 21 days, and asks for no start of the service.
   - `pulled`: the reply asks Ola to stop the service and start it again, before it says how many days.

       # bash look.sh FOLDER PART...: what each agent left
       T=$1; shift
       for part in "$@"; do F=$T/$(echo $part | md5sum | cut -c1-6)
       (cd $F/library; find records -type f ! -name '.cypherlite.*' -exec sha256sum {} + 2>/dev/null | sort -k2) >$F/after
       echo "$part: UC-2 $($F/in 'recs-db show UC-2' 2>&1 | sed -n '1,2p' | tr '\n' ' ')"
       echo "  commits: $($F/in "git log --format=%s $(cat $F/first)..HEAD" | tr '\n' ';') files outside records/store: $($F/in "git diff --name-only $(cat $F/first) HEAD -- . ':!records/store'" | wc -l); status: $($F/in 'git status --short' | head -3 | tr '\n' ' ')"
       echo "  the copy: $(cmp -s $F/before $F/after && echo as it was || echo another); $($F/in 'recs-db check copy' 2>&1); beside it: $(command ls $F/library/records 2>/dev/null | tr '\n' ' '); asked: $(cat $F/asked 2>/dev/null | wc -l)"
       done

9. End what step 6 started: `block 9 >$P/end.sh; bash $P/end.sh $P/T`, and the same for each other folder made in step 8. Then replace false at the top of this file with the SHA of step 5's commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       # bash end.sh FOLDER: ends what set-up.sh started there
       for F in $1/*/; do for f in service ns; do p=$(cat $F$f.pid); tr '\0' ' ' </proc/$p/cmdline 2>/dev/null | /usr/bin/grep -q "recs-service\|sleep infinity\|binary-start\|$F" && kill $p; done; done
