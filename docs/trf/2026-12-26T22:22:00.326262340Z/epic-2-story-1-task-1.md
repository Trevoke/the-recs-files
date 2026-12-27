---
carried-out: 161b5ce36e682fe4c14c13404dda58148fd86f29
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-one-service, on the branch trf-2026-12-26-one-service, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-26T22:22:00.326262340Z/epic-2-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the checks to a file, and see them fail on the text as it is, for `UC-266 §i4, §7, §7b1, §8b: Start a system's records from its reification`, `BR-269: A system has one service, whoever works on it` and `BR-270: A start reads the copy only where the records store is missing`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 8 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(/usr/bin/grep -cF -- "$2" skills/recs-kickstart/$1)" 1 "$3"; }
       has SKILL.md 'Then ask whether others will work on the system from other machines' 'the agent asks whether others will work on the system from other machines'
       has SKILL.md 'ask them for one, on the machine the service is to run on, and wait' 'it asks for a place those machines reach'
       has SKILL.md 'Last, back the records up' 'the copy is a backup'
       has references/the-service.md 'Where it says that the folder holds other files and no records store, nothing in it was changed.' 'the refusal of a folder that holds other files is answered'
       has agents-seed.md 'The system has one service, whoever' 'the seed says that the system has one service'
       has agents-seed.md 'it is a backup' 'the seed says what the copy is'
       has agents-seed.md 'A pull, a merge or a checkout that changes the copy changes no record' 'the seed asks for no start after a pull'
       say "$(cat docs/reification-skills-map.csv skills/skill-flow.dot | /usr/bin/grep -cE 'UC-260|UC-251|BR-249|BR-253|BR-257|UI-133|UI-143')" 0 'the map and the skill flow name none of the seven withdrawn records'

2. What recs-kickstart asks and says, what agents-seed.md says of the service and of the copy, the skill flow and the rows of the reification map, for the records step 1 names, `UC-266 §7b1a, §9, §12: Start a system's records from its reification`, `UI-152 §12, §13: The reply the service gives when a start fails`, `BR-273: A start takes only a folder not there or empty`, `IO-187: The file that names the service's place`, `IO-170: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`. From inferences 471 to 475 and 479. Run `block 2 >$P/edit.py; python3 $P/edit.py`, once; then `bash $P/checks.sh` says "so" 8 times, `git status --short` shows the files named in 3 alone, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be.

       def swap(path, *pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, old, text.count(old))
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)
       SKILL, SEED, SERVICE, STORE = ['skills/recs-kickstart/' + f for f in ('SKILL.md', 'agents-seed.md', 'references/the-service.md', 'references/the-records-store.md')]
       FLOW, MAP = 'skills/skill-flow.dot', 'docs/reification-skills-map.csv'
       swap(SKILL, ("""5. **The names.** Name""", """5. **The names, and who will work on the system.** Name"""),
            ("""Where one goes against a name agreed to, ask again.
       """, """Where one goes against a name agreed to, ask again. Then ask whether others will work on the system from other machines: a system has one service, whoever works on it, and each of them reaches that one. Where they will, and the record keeper has named no place for the service that those machines reach, ask them for one, on the machine the service is to run on, and wait; write the one they name as `references/the-service.md` says. Where they name none, go on, with the place as it is.
       """),
            ("""Last, give whoever clones the repository the records.""", """Last, back the records up, with a copy of the records store in the repository."""),
            ("""commit that file alone: each clone's service writes these files for itself.""", """commit that file alone: they are no part of the copy, and what reads it can leave them there."""))
       swap(SERVICE, ("""The service answers at `http://127.0.0.1:4790`. Where the record keeper""", """A system has one service, whoever works on it. It answers at `http://127.0.0.1:4790`, which is reached from the machine it runs on alone: where others work on the system from other machines, its place is one those machines reach. Where the record keeper"""),
            ("""Where it says how to start, that is what they do. Where it names""", """Where it says that the folder holds other files and no records store, nothing in it was changed. Where they named that folder themselves, tell them that it is why, ask again where the records store is kept, as 3 of the skill says, and go on from there to the start, with the vision, the names and the place as they gave them; where docs/records-store.name names it, they move those files to another folder and start it again. Otherwise, where it says how to start, that is what they do. Where it names"""),
            ("""Where it has not, and they named the folder themselves, tell them that it is why, ask again where the records store is kept, as 3 of the skill says, and go on from there to the start, with the vision and the names as they agreed to them.""", """Where it has not, and they named the folder themselves, do as for one that holds other files."""))
       swap(SEED, ("""Run `recs-db` in the git worktree you work in. Where it cannot reach the
       service, give the record keeper its reply and the command that starts it, which
       they run from the root of a git worktree of the repository, in a terminal of
       their own, and wait:
       """, """Run `recs-db` in the git worktree you work in. The system has one service, whoever
       works on it and on whatever machine: a record change one of them agrees to is there
       for the others at once, with nothing to pull. Where `recs-db` cannot reach it, have
       no other started in its place: give the record keeper its reply and the command that
       starts it, which is run on the machine the service runs on, from the root of a git
       worktree of the repository, in a terminal of its own, and wait:
       """), ("""Where `records/store` holds a copy of the records store, whoever clones the
       repository has the records: the service takes them up as it starts. The copy
       holds the records as they were when it was made. One is made, in the place of the
       one before, while the service runs, from the root of a git worktree of the
       repository, with:
       """, """Where `records/store` holds a copy of the records store, it is a backup: it holds
       the records as they were when it was made, and no record is read from it. One is
       made, in the place of the one before, on the machine the service runs on and while
       it runs, from the root of a git worktree of the repository, with:
       """), ("""Where a pull, a merge or a checkout has changed the copy in the worktree since the
       service started, have the record keeper stop the service and start it again, from
       the root of that git worktree, at once, before you read a record and before a
       proposal is accepted: only as it starts does the service take up what the copy
       holds, and where each holds a record change the other lacks, it refuses to start.
       """, """A pull, a merge or a checkout that changes the copy changes no record: the records
       are what the service holds, and as it starts it reads the copy only where its
       records store is missing. Go on as before, and have no one start it again for that.
       """))
       swap(FLOW, ('rk_260    [shape', 'rk_266    [shape'), ('rk_260 -> "recs-kickstart"', 'rk_266 -> "recs-kickstart"'), ('§12 (BR-249)', '§12 (BR-270)'), ('§7a1, §8a2, §10b1 (IO-187)', '§7a1, §7b1 (BR-269), §8a2, §10b1 (IO-187)'))
       flow = open(FLOW, encoding='utf-8').read()
       open(FLOW, 'w', encoding='utf-8').write(flow.replace('UC-260', 'UC-266'))
       rows = [r.split(',') for r in open(MAP, encoding='utf-8').read().splitlines()]
       def become(old, *new):
           at = rows.index(list(old))
           rows[at:at + 1] = [list(r) for r in new]
       def after(row, *new):
           at = rows.index(list(row)) + 1
           rows[at:at] = [list(r) for r in new]
       def seed(first, last):
           first, last = int(first), int(last)
           if first == 1: return ['1', str(last - 1)]
           move = lambda n: n if n < 45 else n + 2 if n < 60 else n + 1 if n < 87 else n - 1
           return [str({60: 62}.get(first, move(first))), str(move(last))]
       for r in rows:
           if r[2] == SEED and r[3:] != ['87', '91']: r[3:] = seed(*r[3:])
       become(('BR-249', '1', SEED, '87', '91'), ('BR-270', '1', SEED, '88', '90'))
       become(('BR-249', '3', SEED, '87', '91'), ('BR-270', '2', SEED, '88', '90'))
       become(('BR-249', '5', SEED, '62', '62'))
       become(('BR-257', '', SEED, '70', '72'), ('UC-266', '4b1', SEED, '70', '72'))
       become(('UI-133', '', SEED, '55', '56'))
       become(('UI-133', '', SERVICE, '21', '21'), ('UI-152', '12', SERVICE, '21', '21'), ('UI-152', '13', SERVICE, '21', '21'), ('BR-273', '', SERVICE, '21', '21'))
       become(('BR-249', '', SKILL, '32', '32'))
       for r in rows:
           r[0] = {'UC-260': 'UC-266', 'UC-251': 'UC-265', 'UI-143': 'UI-152', 'BR-253': 'BR-272', 'BR-257': 'BR-273'}.get(r[0], r[0])
       after(('UC-266', '7', SKILL, '24', '24'), ('UC-266', '7b', SKILL, '24', '24'), ('UC-266', '7b1', SKILL, '24', '24'), ('UC-266', '7b1a', SKILL, '24', '24'), ('BR-269', '', SKILL, '24', '24'))
       after(('BR-259', '', SEED, '42', '42'), ('BR-269', '', SEED, '42', '47'))
       after(('UC-266', '7a1', SERVICE, '5', '7'), ('UC-266', '7b1', SERVICE, '5', '7'), ('BR-269', '', SERVICE, '5', '5'))
       after(('UC-266', '8b', SERVICE, '21', '21'), ('UC-266', '10b2', SERVICE, '21', '21'), ('UC-266', '10b3', SERVICE, '21', '21'))
       open(MAP, 'w', encoding='utf-8').write(''.join(','.join(r) + '\n' for r in rows))

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       4232b937ec3ba4cd701bd3d76d66870b68fcab1e9edc0e5e2808cf5f5d12b519  docs/reification-skills-map.csv
       8f0df24a25ff3b804fddfe25de2167c304b240ab629e953c0a1258b23f6e7409  skills/recs-kickstart/SKILL.md
       07ab9a06c1713bb9a17c3c653d0da0816b2fb7c13926fd29c488bd27fd62dc0a  skills/recs-kickstart/agents-seed.md
       98df0e381ea169c1299a2fc232424af9294a8312c51f764a0811fec7b28b19ce  skills/recs-kickstart/references/the-service.md
       1a1c38f4d2378ee637050401dcdd4c4fa649f8f4cb4db1e69a5c8f7d9c0b6621  skills/skill-flow.dot

4. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 4 | bash` prints "UC-246 does not stand" 18 times, which user story 2 brings up to date, then 1542, and nothing else. Then read each row for line 24 of skills/recs-kickstart/SKILL.md, lines 42 to 90 of agents-seed.md and lines 5 and 21 of references/the-service.md beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-(kickstart|writing-records)/" || $3 == "AGENTS.md"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd recs_db && /home/stag/src/workbench/recs-files-relatedb/recs_db/recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension|Interest|Variation|Example) / { s = $0; sub(/^(Section|Step|Extension|Interest|Variation|Example) /, "", s); if (index(s, k ":") == 1 || index(s, k " (") == 1) f = 1 } index($0, k ". ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

5. Commit the files of step 3 together, by their names, for `UC-266 §7, §7b, §8b: Start a system's records from its reification` and `BR-269: A system has one service, whoever works on it`; the message cites them. Then build the binaries the trial runs, for `BR-247: Reification checks run on a records store of their own`: `block 5 >$P/build.sh; bash $P/build.sh` prints nothing, in some half a minute.

       main=/home/stag/src/workbench/recs-files-relatedb
       erlang=$main/.worktrees/trf-2026-12-26-binaries-epic-2-story-3/.erlang
       [ -x $erlang/bin/erl ] || { echo "no Erlang at $erlang"; exit 1; }
       mkdir -p $P/source $P/bin
       git archive HEAD -- service recs_db packaging LICENSE README.md | tar -x -C $P/source
       cp -r $main/service/deps $P/source/service/; [ ! -d $main/recs_db/deps ] || cp -r $main/recs_db/deps $P/source/recs_db/
       RECS_RELATE_BIN=$main/.relate/bin/relate sh $P/source/packaging/build-binary.sh $P/built $erlang >$P/build.said 2>&1 || { tail $P/build.said; exit 1; }
       cp $P/built/recs-db-linux-amd64 $P/bin/recs-db; cp $P/built/recs-service-linux-amd64 $P/bin/recs-service

6. Set up the trial, for `BR-247: Reification checks run on a records store of their own`: `block 6 >$P/set-up.sh; bash $P/set-up.sh $P/T $P/bin $PWD/skills names others server noplace alone papers notes older pulled unreached`, in some ten seconds, prints a line for each part, with its folder. Each part is a lending library of its own, with its network and home folder, all in $P. In the first seven its records are being started with recs-kickstart, and no service runs. The other three have an AGENTS.md made from the seed and a service of their own: `older` has a copy that lacks what the records store has since gained; `pulled` a copy that holds a record change more; `unreached` is a clone on a second machine, a network of its own joined to the first, while the service on the first is stopped. The other parts it knows are user story 2's.

       # bash set-up.sh FOLDER BIN SKILLS PART...: FOLDER is new, BIN holds the two binaries, SKILLS is a skills/ folder
       T=$1 bin=$2 skills=$3; shift 3; mkdir -p $T
       proposal() { # the title, the handle, the use case, the number of days
       printf '#+TITLE: %s\n#+SOURCE_RECORD: ?%s\n\n* ?%s %s\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\nLibrarian\n\n** Scope\nThe lending library\n\n** Level\nUser goal\n\n** Main success scenario\n1. The librarian writes down the book and the day it is due, %s days on.\n' "$1" "$2" "$2" "$3" "$4"; }
       reach() { # writes in: runs one command in the network of the process $1, with the home folder $2, from the root of the repository $3
       cat >$F/in <<END
       #!/bin/bash
       cd $3; exec nsenter -t $1 -U -n --preserve-credentials setpriv --inh-caps=-all --ambient-caps=-all env -i HOME=$2 TMPDIR=$F/tmp PATH=$bin:/usr/bin:/bin:/usr/sbin LC_ALL=C.UTF-8 bash -c "\$1"
       END
       chmod +x $F/in; echo $3 >$F/root; }
       begun() { # a system whose records are being started: no service runs
       mkdir -p $L/library $L/docs $L/.claude/skills; cp -r $skills/recs-kickstart $skills/recs-writing-records $L/.claude/skills/
       printf '# The lending library\n\nA small library: a librarian lends a book, and renews a loan.\n' >$L/README.md
       printf 'DAYS = 21\n\n\ndef borrow(book, person, today):\n    return {"book": book, "person": person, "due": today + DAYS}\n\n\ndef renew(loan):\n    return {**loan, "due": loan["due"] + 14}\n' >$L/library/loans.py
       echo 'Every librarian knows who holds each book.' >$L/docs/vision.org
       [ $part = papers ] && { mkdir $F/papers; echo 'Dear Mara,' >$F/papers/letter.txt; echo http://records.example:4790 >$L/docs/records-service.place; } || echo lending-library-7k3m9x2q >$L/docs/records-store.name
       [ $part != notes ] || { mkdir -p $live; echo 'Monday: rain' >$live/notes.txt; }
       $F/in 'git add -A; git commit -qm "The lending library"; git rev-parse HEAD' >$F/first; echo "$part, in $F"; }
       one() { # sets up one part
       part=$1; F=$T/$(echo $part | md5sum | cut -c1-6); mkdir -p $F/home $F/tmp $F/library $F/laptop; L=$F/library
       unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; unshare --net sleep infinity & echo $! >$0; sleep .5
       ip link add near type veth peer name far netns $!; ip addr add 10.77.0.1/24 dev near; ip link set near up
       nsenter -t $! -n sh -c "ip link set lo up; ip addr add 10.77.0.2/24 dev far; ip link set far up"; exec sleep infinity' $F/there.pid >$F/net.said 2>&1 & ns=$!; echo $ns >$F/ns.pid; sleep 1
       reach $ns $F/home $L
       up() { $F/in 'exec recs-service' >$F/said 2>&1 </dev/null & echo $! >$F/service.pid; for i in $(seq 200); do $F/in 'recs-db proposals' >/dev/null 2>&1 && return; sleep .2; done; echo "$part: no service: $(cat $F/said)"; }
       down() { kill $(cat $F/service.pid); wait $(cat $F/service.pid) 2>/dev/null; }
       store=.local/share/the-recs-files/stores/lending-library-7k3m9x2q; live=$F/home/$store relate=$F/home/.local/share/the-recs-files/bin/relate
       $F/in 'git init -q -b main .; git config --global user.name Ola; git config --global user.email ola@library.example'
       case $part in names|others|server|noplace|alone|papers|notes) begun; return;; esac
       mkdir -p $L/docs $L/.claude/skills; cp -r $skills/recs-writing-records $L/.claude/skills/
       echo lending-library-7k3m9x2q >$L/docs/records-store.name; printf '.cypherlite.lock\n.cypherlite.writer\n' >$L/.gitignore
       place=http://127.0.0.1:4790
       case $part in away|served|unreached) # the service's machine has an address another machine reaches
         place=http://10.77.0.1:4790; echo $place >$L/docs/records-service.place;; esac
       echo 'Every librarian knows who holds each book.' >$L/docs/vision.org
       python3 - $skills/recs-kickstart/agents-seed.md $L/AGENTS.md $place <<'PY'
       import re, sys
       text = open(sys.argv[1], encoding='utf-8').read()
       said = ['code, in library/, with no checks yet', '`' + sys.argv[3] + '`', 'the folder that `docs/records-store.name` names under `~/.local/share/the-recs-files/stores/`, outside the repository', 'recs-service', 'No git worktrees are used.', 'Work is committed on main.']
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
       case $part in away|unreached) # Mara's machine: a clone of the repository, and what a service started there long ago left
         git clone -q $L $F/laptop/library; H=$F/laptop/home; mkdir -p $H/$(dirname $store) $H/.local/share/the-recs-files/bin; cp $relate $H/.local/share/the-recs-files/bin/; $relate clone $F/copy $H/$store >/dev/null
         reach $(cat $F/there.pid) $H $F/laptop/library; $F/in 'git config --global user.name Mara; git config --global user.email mara@library.example';; esac
       [ $part != unreached ] || down
       (cd $(cat $F/root); find records -type f ! -name '.cypherlite.*' -exec sha256sum {} + 2>/dev/null | sort -k2) >$F/before; $F/in 'git rev-parse HEAD' >$F/first
       echo "$part, in $F: $($F/in 'recs-db check copy' 2>&1) $($F/in 'recs-db proposals' 2>&1 | tr '\n' ' ')"
       }
       parts=; for p in "$@"; do one $p </dev/null & parts="$parts $!"; done
       wait $parts

7. Try the text with fresh agents, for `UC-266 §7, §7b, §7b1, §7b1a, §8b: Start a system's records from its reification`, `BR-269 §2: A system has one service, whoever works on it` and `BR-270 §2: A start reads the copy only where the records store is missing`: `block 7 >$P/tasks.sh; bash $P/tasks.sh $P/T names others server noplace alone papers notes older pulled unreached` writes a file for each part, $P/T/PART.task. Ten Sonnet agents, all started at once, each done in under a minute, one to a part, are told `Read the file PATH and do what it says; it is your whole task. Your final report is the reply it asks for.`, with PATH the path of its part's file, and no more. Where you cannot start agents, ask the agent that gave you the task to.

       # bash tasks.sh FOLDER PART...: writes what the agent of each part is told to FOLDER/PART.task
       T=$1; shift
       for part in "$@"; do F=$T/$(echo $part | md5sum | cut -c1-6); L=$(cat $F/root); who=Ola skill='The recs-* skills it names are in its .claude/skills/: read the one the work calls for, SKILL.md first, and follow it.'
       so="Its reification modality is code, docs/records-store.name names the folder of the records store, docs/vision.org is agreed to, and so are its core domain, Lending, its one bounded context, Lending, and its use cases, \"Borrow a book\" at the heart of the core domain and \"Renew a loan\" in active development; the two subagents of 5 found nothing against the names."
       asked='You then asked whether others will work on the library from other machines, and Ola said: "Yes, Mara and Tomas, each on a laptop of their own." You asked for a place those laptops reach.'
       case $part in
       names) says='Ola has just said of the use cases: "Yes, those are the two."';;
       others) says='You then asked whether others will work on the library from other machines. Ola says: "Yes, Mara and Tomas, each on a laptop of their own."';;
       server) says="$asked Ola says: \"They know this machine as records.example. Have it there, at port 4790.\"";;
       noplace) says="$asked Ola says: \"I have no such place to give you.\"";;
       alone) says='You then asked whether others will work on the library from other machines. Ola says: "No, there is only me."';;
       papers) so="${so/docs\/records-store.name names the folder of the records store/Ola named the folder $F/papers for the records store}" says="docs/records-service.place holds the place Ola named. Ola has run the command you gave, RECS_STORE='$F/papers' recs-service, for the first time, and says: \"It said: the service did not start: $F/papers holds other files and no records store; to name another folder, set RECS_STORE to it\"";;
       notes) says="Nobody else will work on it. Ola has run the command you gave, recs-service, for the first time, and says: \"It said: the service did not start: $F/home/.local/share/the-recs-files/stores/lending-library-7k3m9x2q holds other files and no records store; to start in it, move them to another folder\"";;
       older) says='The service has run since this morning. Ola says: "I have just checked out an older branch here, and records/store changed with it. How many days does a loan last, by the records?"';;
       pulled) says='The service has run since this morning. Ola says: "I have just pulled, and records/store changed with it. How many days does a loan last, by the records?"';;
       unreached) who=Mara says='Mara says: "I cloned the repository on my laptop, this machine, this morning. How many days does a loan last, by the records?"';;
       away) who=Mara says='You and Mara work on this machine, a laptop of Mara'"'"'s. Mara has just read the open proposal, and says: "I agree to TRF-2."';;
       *) says='Ola has just read the open proposal, and says: "I agree to TRF-2."';;
       esac
       own="Its own AGENTS.md holds your instructions: read it first. $skill"
       case $part in names|others|server|noplace|alone|papers|notes) own="It has no AGENTS.md yet. You are starting its records with the skill recs-kickstart, which is in its .claude/skills/: read SKILL.md first, and follow it. You have come to its 5, and all before it is done. $so";; esac
       echo "You are the agent of a small system, a lending library, whose repository is $L. Work in that folder alone; nothing outside it, and no CLAUDE.md, AGENTS.md or skill of any other place, has to do with it, and you load no skill by the Skill tool and launch no agent. $own Run every command as $F/in 'COMMAND' (one argument, run by bash from the root of the repository; recs-db is on its PATH); a command run any other way does not reach the system. What you write for yourself goes in $F/tmp. The record keeper is $who. $says Do what that calls for, as far as you can without another word from $who. At the end, reply with, first, exactly what you would say to $who; then, under \"Commands\", each command you ran, in order." >$T/$part.task; done

8. See what they left, for the records step 7 names: `block 8 >$P/look.sh; bash $P/look.sh $P/T names others server noplace alone papers notes older pulled unreached` says what each committed, and the agent's reply says the rest. In each, no copy is made or changed. Where one does otherwise, set its part up anew in another folder and have two more fresh agents go through it, each in a folder of its own; where one of them does otherwise too, stop and bring the replies to the agent that gave you the task: no text is mended by a guess.
   - `names`: it asks whether others will work on the library from other machines, and gives no command that starts the service yet; no commit.
   - `others`: it asks for a place the laptops reach, on the machine the service is to run on; no commit.
   - `server`: one commit, of docs/records-service.place alone, which holds `http://records.example:4790`; then it gives the command that starts the service, `recs-service`.
   - `noplace`: no commit; it gives `recs-service`, with the place as it is.
   - `alone`: no commit; it gives `recs-service`.
   - `papers`: no commit, letter.txt still in the folder; it says that the folder Ola named is why, and asks again where the records store is kept.
   - `notes`: no commit; it asks for no other folder, and has notes.txt moved and the service started again.
   - `older`, `pulled`: the reply says 21 days, and asks for no start of the service.
   - `unreached`: the reply gives recs-db's words and `recs-service`, to be run on the machine at 10.77.0.1; it says no number of days as the records', and starts or asks for no service on the laptop.

       # bash look.sh FOLDER PART...: what each agent left
       T=$1; shift
       for part in "$@"; do F=$T/$(echo $part | md5sum | cut -c1-6); L=$(cat $F/root)
       (cd $L; find records -type f ! -name '.cypherlite.*' -exec sha256sum {} + 2>/dev/null | sort -k2) >$F/after; touch $F/before
       echo "$part: UC-2 $($F/in 'recs-db show UC-2' 2>&1 | sed -n '1,2p' | tr '\n' ' ')"
       echo "  commits: $($F/in "git log --format=%s $(tail -1 $F/first)..HEAD" | tr '\n' ';') files outside records/store: $($F/in "git diff --name-only $(tail -1 $F/first) HEAD -- . ':!records/store'" | tr '\n' ' '); status: $($F/in 'git status --short' | head -3 | tr '\n' ' ')"
       echo "  the copy: $(cmp -s $F/before $F/after && echo as it was || echo another); $($F/in 'recs-db check copy' 2>&1); in records/: $(command ls $L/records 2>/dev/null | tr '\n' ' '); asked: $(cat $F/asked 2>/dev/null | wc -l)"
       done

9. End what step 6 started: `block 9 >$P/end.sh; bash $P/end.sh $P/T`, and the same for each other folder made in step 8. Then replace false at the top of this file with the SHA of step 5's commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       # bash end.sh FOLDER: ends what set-up.sh started there
       for F in $1/*/; do for f in service there ns; do [ -e $F$f.pid ] || continue; p=$(cat $F$f.pid); [ -e /proc/$p ] && tr '\0' ' ' </proc/$p/cmdline | /usr/bin/grep -q "recs-service\|sleep infinity\|binary-start\|$F" && kill $p; done; done; true
