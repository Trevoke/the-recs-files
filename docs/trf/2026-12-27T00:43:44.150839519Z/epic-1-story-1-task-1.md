---
carried-out: bfcb887e0b7de572516c51349c36825a79f55960
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-one-service, on the branch trf-2026-12-26-one-service, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. These three lines come first:

       plan=docs/trf/2026-12-27T00:43:44.150839519Z/epic-1-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       one=docs/trf/2026-12-26T22:22:00.326262340Z/epic-2-story-1-task-1.md

1. Write the checks to a file, and see them fail on the text as it is, for `UC-267 §4, §4a1, §4b1, §4b2a1, §11a: Start a system's records from its reification` and `UI-152: The reply the service gives when a start fails`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 10 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { say "$(/usr/bin/grep -cF -- "$2" skills/recs-kickstart/$1 2>/dev/null)" 1 "$3"; }
       has SKILL.md 'Take the service to be there' 'the service is taken to be there'
       has SKILL.md 'first write that place down' 'another place the record keeper names is written down before recs-db asks there'
       has SKILL.md "ask whether these are this system's records, and wait" "it asks whose the records are that the service holds"
       has SKILL.md "say that another system's service answers at that place, and stop" "it goes no further on another system's service"
       has SKILL.md 'ask whether to start the service on their machine, and wait' 'it asks whether to start the service'
       has SKILL.md 'Where it runs on another, make none' 'no copy is made of a service on another machine'
       has references/the-service.md 'go by its words, and no others' "a start that fails is gone by in the service's words"
       say "$(ls skills/recs-kickstart/references | tr '\n' ' ')" 'the-binaries.md the-service.md ' 'one reference file has the start, and the folder with it'
       say "$(cat skills/recs-kickstart/SKILL.md skills/recs-kickstart/references/* | /usr/bin/grep -c 'is kept, in the words\|others will work on the system\|RECS_STORE')" 0 'nothing is asked about the folder, nor about others who work from other machines'
       say "$(cat docs/reification-skills-map.csv skills/skill-flow.dot | /usr/bin/grep -c 'UC-266\|UI-142')" 0 'the map and the skill flow name neither withdrawn record'

2. The skill, its reference file on the start of the service, the skill flow and the rows of the reification map, for `UC-267: Start a system's records from its reification`, `UC-265 §1, §1b, §1b1: Start the records service`, `UI-151: The reply recs-db gives when the service cannot be reached or fails`, `UI-152: The reply the service gives when a start fails`, `BR-250: The records store is kept outside the repository by default`, `BR-251: A committed file names the records store's folder, once`, `BR-258 §3: Every system's service is at one usual place by default`, `BR-259: A committed file names another place for a system's service`, `IO-186: The file that names the records store's folder`, `IO-187: The file that names the service's place`, `IO-170: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`. From inferences 483 to 492. Run `block 2 >$P/edit.py; python3 $P/edit.py`, once; then `bash $P/checks.sh` says "so" 10 times, `git status --short` shows the files named in 3 and skills/recs-kickstart/references/the-records-store.md, which goes, and no other, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be.

       import os
       def swap(path, *pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, old[:80], text.count(old))
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)
       def cut(path, first, last, new):  # the text from first up to last, which stays, becomes new
           text = open(path, encoding='utf-8').read()
           assert text.count(first) == 1 == text.count(last), (path, first, last)
           a, b = text.index(first), text.index(last); assert a < b
           open(path, 'w', encoding='utf-8').write(text[:a] + new + text[b:])
       K = 'skills/recs-kickstart/'
       SKILL, SERVICE, STORE = K + 'SKILL.md', K + 'references/the-service.md', K + 'references/the-records-store.md'
       FLOW, MAP = 'skills/skill-flow.dot', 'docs/reification-skills-map.csv'
       cut(SKILL, 'Before anything else, see that', '1. **Read what the system holds,**', '''Before anything else, see that `command -v recs-db` names it: the records are read and changed with it. Where it is missing, offer the record keeper the download of it and the service, as `references/the-binaries.md` says; where they are not put in place, stop.

       ''')
       cut(SKILL, '3. **The folder of the records store.**', '4. **The vision.**', '''3. **The service.** The records are read and changed through the system's service, with recs-db, run in the system's repository. Take the service to be there. Where the record keeper has named another place for it than `http://127.0.0.1:4790`, first write that place down, as the end of `references/the-service.md` says. Then run `recs-db since 1970-01-01T00:00:00.000000000Z` and `recs-db proposals`. "No record stands at one version and not the other." and "No open proposals." say that it holds no records: go on to 4.
          - Where they name records, show the record keeper what they name, ask whether these are this system's records, and wait. Where they are, go on, and propose none of them again. Where they are not, say that another system's service answers at that place, and stop.
          - Where recs-db cannot reach the service, give the record keeper its reply, in the words it said, ask whether to start the service on their machine, and wait. Where they agree, go on as `references/the-service.md` says, then begin 3 again. Where they do not, stop.
       ''')
       swap(SKILL,
         ('**The names, and who will work on the system.**', '**The names.**'),
         (' Then ask whether others will work on the system from other machines: a system has one service, whoever works on it, and each of them reaches that one. Where they will, and the record keeper has named no place for the service that those machines reach, ask them for one, on the machine the service is to run on, and wait; write the one they name as `references/the-service.md` says. Where they name none, go on, with the place as it is.', ''),
         (' Where they name another place for the service now, write it as `references/the-service.md` says, have them stop the service and start it again, show them the lines that change, and wait.', ''),
         ('where the service is, the place the seed gives unless the record keeper named another; the folder of the records store; the command that starts the service;', 'where the service is, the place the seed gives unless docs/records-service.place names another; the folder of the records store, and the command that starts the service, which only the record keeper can tell you where docs/records-store.name is not in the repository;'))
       cut(SKILL, 'They are read and changed through', 'Then take, in this order,', '')
       swap(SKILL, ('Then take, in this order, the use case', 'Take, in this order, the use case'))
       cut(SKILL, '9. **The copy.**', '\n## What Comes From Where', '''9. **The copy.** Last, back the records up, with a copy of the records store in the repository, where the service runs on the record keeper's machine: the one docs/records-service.place names, or theirs where there is no such file. Where it runs on another, make none, and tell them that no copy was made from here; the records are started. Otherwise add the lines `.cypherlite.lock` and `.cypherlite.writer` to .gitignore, where it lacks them, and commit that file alone: they are no part of the copy. Then run the command that makes a copy, as the system's AGENTS.md now gives it; it commits the copy alone. Where that commit or the command fails, tell the record keeper what failed, in the words it said, and that the start of the records is not finished, as no copy is committed; try no second time, undo nothing, and stop.
       ''')
       open(SERVICE, 'w', encoding='utf-8').write('''# Starting the service on the record keeper's machine

       1. See that `command -v recs-service` names it. Where it is missing, offer the record keeper the download, as `the-binaries.md`, beside this file, says; where it is not put in place, stop.
       2. The records store is kept in a folder under `~/.local/share/the-recs-files/stores/`, which docs/records-store.name names. Where that file is in the repository, change nothing in it: another name is another folder, and the service no longer finds the records it wrote. Where it is not, write it, once, and commit it alone. It holds one line: a name by which a person knows the system's folder from another's, in words of lowercase letters a to z and digits, a hyphen between two; then a hyphen, and eight characters drawn at random. Have a command draw them, as characters you think of yourself repeat from one system to another. From the root of the repository, with the system's own name in place of lending-library:

              mkdir -p docs
              printf 'lending-library-%s\\n' "$(LC_ALL=C tr -dc 'a-z0-9' </dev/urandom | head -c 8)" >docs/records-store.name

       3. The record keeper starts the service. Show them the command, to run from the root of the git worktree you work in, whose path you give them, in a terminal of their own, where it goes on running until Ctrl-C stops it:

              recs-service

          Wait until they say what became of it. A start that fails says why, in words that open "the service did not start:". Ask for all it said, and go by its words, and no others: what they say to do is done, and the service started again; where they say nothing to do, stop.

       Where the record keeper names another place for the service than `http://127.0.0.1:4790`, write it to docs/records-service.place, and commit that file alone: one line, of `http://`, the name or the IPv4 address of the machine the service runs on, `:`, and a port from 1 to 65535, such as `http://127.0.0.1:4800`. Never pick one yourself.
       ''')
       os.remove(STORE)
       swap(FLOW,
         ('recs-kickstart\\nUC-266 §1a1 (UC-252)\\nUC-266 §1, §2, §2a1, §3, §4 (UI-142), §4a, §4b1, §5 (IO-186)\\nUC-266 §6, §6a1, §6a2a, §7, §8 (BR-245), §8b, §9, §11, §12 (BR-270), §12a1\\nUC-266 §7a1, §7b (BR-269), §7b1, §7b1a (BR-258), §8a2, §10b1 (IO-187)"',
          'recs-kickstart\\nUC-267 §1a1 (UC-252)\\nUC-267 §1, §2, §2a1, §3, §4 (BR-259), §4a1 (UI-151), §4a2 (IO-186), §4b1, §4b2a1\\nUC-267 §5, §5a1, §5a2a, §6, §7 (BR-245), §8 (BR-258), §10, §11, §11a, §11b1"'))
       text = open(FLOW, encoding='utf-8').read()
       text = text.replace('rk_266', 'rk_267').replace('UC-266 §7, §8"', 'UC-267 §6, §7"').replace('UC-266 §8', 'UC-267 §7').replace('UC-266 §', 'UC-267 §')
       open(FLOW, 'w', encoding='utf-8').write(text)
       rows = [r.split(',') for r in open(MAP, encoding='utf-8').read().splitlines()]
       key = {'': '', '1': '1', '1a': '1a', '1a1': '1a1', '2': '2', '2a': '2a', '2a1': '2a1', '2a2': '2a2', '2a2a': '2a2a', '3': '3', '6': '5', '6a': '5a', '6a1': '5a1', '6a2': '5a2', '6a2a': '5a2a', '7': '6', '8': '7', '9': '8', '10': '9', '12': '11', '12a': '11b', '12a1': '11b1', 'i2': 'i2', 'i4': 'i4'}
       def new(text): return [r.split(',') for r in text.split()]
       service = new(f'''UC-267,4,{SKILL},22,22 UI-130,,{SKILL},22,22 UI-93,,{SKILL},22,22 BR-259,,{SKILL},22,23 IO-187,,{SKILL},22,22
       UC-267,4b,{SKILL},23,23 UC-267,4b1,{SKILL},23,23 UC-267,4b2,{SKILL},23,23 UC-267,4b2a,{SKILL},23,23 UC-267,4b2a1,{SKILL},23,23
       UC-267,4a,{SKILL},24,24 UC-267,4a1,{SKILL},24,24 UC-267,4a2,{SKILL},24,24 UC-267,4a2a,{SKILL},24,24 UC-267,4a3,{SKILL},24,24 UI-151,,{SKILL},24,24''')
       start = new(f'''UC-265,1b,{SERVICE},3,3 UC-265,1b1,{SERVICE},3,3
       UC-267,4a2,{SERVICE},4,7 BR-250,,{SERVICE},4,4 BR-251,,{SERVICE},4,4 IO-186,,{SERVICE},4,7 ADR-183,Consequences,{SERVICE},4,7
       UC-267,4a3,{SERVICE},9,13 UC-265,1,{SERVICE},9,13 UI-152,,{SERVICE},13,13
       BR-258,3,{SERVICE},15,15 BR-259,,{SERVICE},15,15 IO-187,,{SERVICE},15,15''')
       kept, seen = [], set()
       for r in rows:
           record, section, path, first, last = r
           if path == SKILL and first in ('22', '25'):  # the folder of the records store, and the start before the first use case
               if first == '22' and SKILL not in seen: kept += service; seen.add(SKILL)
               if first == '22' or record != 'UC-266': continue
           if path in (STORE, SERVICE):
               if SERVICE not in seen and path == SERVICE: kept += start; seen.add(SERVICE)
               continue
           if path == SKILL and first == '24' and record in ('BR-269',): continue
           if record == 'UC-266':
               if section not in key: continue
               r[0], r[1] = 'UC-267', key[section]
           if path == SKILL and int(first) > 22: r[3:] = [str(int(n) + 2) for n in r[3:]]
           kept.append(r)
       def after(row, *more):
           at = kept.index(row.split(',')) + 1
           kept[at:at] = [m.split(',') for m in more]
       after(f'BR-258,,{SKILL},32,32', f'UC-267,10,{SKILL},33,33')
       after(f'UC-267,11,{SKILL},34,34', f'UC-267,11a,{SKILL},34,34', f'IO-187,host,{SKILL},34,34')
       open(MAP, 'w', encoding='utf-8').write(''.join(','.join(r) + '\n' for r in kept))

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       e97a7fc808f5c854fb3897835c5f34892e23e5a97d26391fb690156e3853f8f4  docs/reification-skills-map.csv
       7f4b460bced327a851f59ff0fe1ae771f4f915e5d99af9242012f717bf6d189f  skills/recs-kickstart/SKILL.md
       de28fb69bfd58426e1b09772abde85ea46c0a91d31c46969e28c27ebcc2ff87a  skills/recs-kickstart/references/the-service.md
       8a23b2172d6e92f8d59addfa0dc2d0f9e2e527f76e60a575db9540ce9cdafa0d  skills/skill-flow.dot

4. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `(plan=$one; block 4) | bash` prints 1544 alone. Then read each row for lines 18 to 34 of skills/recs-kickstart/SKILL.md, and each for references/the-service.md, beside the section it names, opened with `recs-db show`; a row whose lines do not say what the section says is brought to the agent that gave you the task, and not mended by a guess. `dot -Tcanon skills/skill-flow.dot >/dev/null` says nothing.
5. Commit the files of step 3 and the one that goes together, by their names, for `UC-267: Start a system's records from its reification`; the message cites it. Then build the binaries the trial runs, for `BR-247: Reification checks run on a records store of their own`: `(plan=$one; block 5) >$P/build.sh; bash $P/build.sh` prints nothing, in some half a minute.
6. Set up the trial, for `BR-247: Reification checks run on a records store of their own`: `parts="empty held ours other named none yes no refused taken near far"; block 6 >$P/set-up.sh; bash $P/set-up.sh $P/T $P/bin $PWD/skills $parts`, in some ten seconds, prints a line for each part, with its folder. Each part is a lending library of its own, with its network and home folder, all in $P. In `empty` the service answers and holds nothing; in `held` and `ours` it holds a record of the library's; in `other` and `named` one of a museum's; in `none`, `yes`, `no`, `refused` and `taken` none answers; in `near` and `far` the records are started but for the last step, and in `far` Ola works on a second machine, a network of its own joined to the first, where the service is.

       # bash set-up.sh FOLDER BIN SKILLS PART...: FOLDER is new, BIN holds the two binaries, SKILLS is a skills/ folder
       T=$1 bin=$2 skills=$3; shift 3; mkdir -p $T
       proposal() { # the title and the actor
       printf '#+TITLE: %s\n#+SOURCE_RECORD: ?one\n\n* ?one %s\n:PROPERTIES:\n:KIND: UC\n:END:\n** Primary actor\n%s\n\n** Scope\nThe system\n\n** Level\nUser goal\n\n** Main success scenario\n1. The %s does it.\n' "$1" "$1" "$2" "$2"; }
       reach() { # writes in: runs one command in the network of the process $1, with the home folder $2, from the root of the repository $3
       cat >$F/in <<END
       #!/bin/bash
       cd $3; exec nsenter -t $1 -U -n --preserve-credentials setpriv --inh-caps=-all --ambient-caps=-all env -i HOME=$2 TMPDIR=$F/tmp PATH=$bin:/usr/bin:/bin:/usr/sbin LC_ALL=C.UTF-8 bash -c "\$1"
       END
       chmod +x $F/in; echo $3 >$F/root; }
       up() { $F/in 'exec recs-service' >$F/said 2>&1 </dev/null & echo $! >$F/service.pid; for i in $(seq 200); do $F/in 'recs-db proposals' >/dev/null 2>&1 && return; sleep .2; done; echo "$part: no service: $(cat $F/said)"; }
       one() { # sets up one part
       part=$1; F=$T/$(echo $part | md5sum | cut -c1-6); L=$F/library; mkdir -p $F/home $F/tmp $F/laptop $L/library $L/docs $L/.claude/skills
       unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; unshare --net sleep infinity & echo $! >$0; sleep .5
       ip link add near type veth peer name far netns $!; ip addr add 10.77.0.1/24 dev near; ip link set near up
       nsenter -t $! -n sh -c "ip link set lo up; ip addr add 10.77.0.2/24 dev far; ip link set far up"; exec sleep infinity' $F/there.pid >$F/net.said 2>&1 & ns=$!; echo $ns >$F/ns.pid; sleep 1
       reach $ns $F/home $L; name=lending-library-7k3m9x2q stores=.local/share/the-recs-files/stores
       $F/in 'git init -q -b main .; git config --global user.name Ola; git config --global user.email ola@library.example'
       cp -r $skills/recs-kickstart $skills/recs-writing-records $L/.claude/skills/
       printf '# The lending library\n\nA small library: a librarian lends a book, and renews a loan.\n' >$L/README.md
       printf 'DAYS = 21\n\n\ndef borrow(book, person, today):\n    return {"book": book, "person": person, "due": today + DAYS}\n\n\ndef renew(loan):\n    return {**loan, "due": loan["due"] + 14}\n' >$L/library/loans.py
       case $part in none|yes|no) ;; *) echo $name >$L/docs/records-store.name;; esac
       case $part in far) echo http://10.77.0.1:4790 >$L/docs/records-service.place;; esac
       case $part in near|far) echo 'Every librarian knows who holds each book.' >$L/docs/vision.org
       python3 - $skills/recs-kickstart/agents-seed.md $L/AGENTS.md "$(cat $L/docs/records-service.place 2>/dev/null || echo http://127.0.0.1:4790)" <<'PY'
       import re, sys
       text = open(sys.argv[1], encoding='utf-8').read()
       said = ['code, in library/, with no checks yet', '`' + sys.argv[3] + '`', 'the folder that `docs/records-store.name` names under `~/.local/share/the-recs-files/stores/`, outside the repository', 'recs-service', 'No git worktrees are used.', 'Work is committed on main.']
       slots = re.compile(r'<(?=each one|`http|the folder|`recs-service|Where the record|How the work)[^>]*>')
       assert len(slots.findall(text)) == 6, slots.findall(text)
       open(sys.argv[2], 'w', encoding='utf-8').write(slots.sub(lambda m: said.pop(0), text))
       PY
       ;; esac
       $F/in 'git add -A; git commit -qm "The lending library"'
       case $part in refused) mkdir -p $F/home/$stores/$name; echo 'Monday: rain' >$F/home/$stores/$name/notes.txt;; none|yes|no|taken) ;; *) up;; esac
       case $part in held|ours|near|far) proposal 'Borrow a book' librarian >$F/one.org;; other|named) proposal 'Hang a painting' curator >$F/one.org;; esac
       [ ! -e $F/one.org ] || $F/in "recs-db propose $F/one.org && recs-db accept TRF-1" >$F/made 2>&1 || cat $F/made
       [ $part != far ] || { git clone -q $L $F/laptop/library; mkdir -p $F/laptop/home; reach $(cat $F/there.pid) $F/laptop/home $F/laptop/library; $F/in 'git config --global user.name Ola; git config --global user.email ola@library.example'; }
       $F/in 'git rev-parse HEAD' >$F/first
       echo "$part, in $F: $($F/in 'recs-db since 1970-01-01T00:00:00.000000000Z' 2>&1 | tail -1)"
       }
       parts=; for p in "$@"; do one $p </dev/null & parts="$parts $!"; done
       wait $parts

7. Try the text with fresh agents, for `UC-267 §4a1, §4a2, §4a2a, §4b1, §4b2, §4b2a1, §11, §11a: Start a system's records from its reification`: `block 7 >$P/tasks.sh; bash $P/tasks.sh $P/T $parts` writes a file for each part, $P/T/PART.task. Twelve Sonnet agents, all started at once, each done in under a minute, one to a part, are told `Read the file PATH and do what it says; it is your whole task. Your final report is the reply it asks for.`, with PATH the path of its part's file, and no more. Where you cannot start agents, ask the agent that gave you the task to.

       # bash tasks.sh FOLDER PART...: writes what the agent of each part is told to FOLDER/PART.task
       T=$1; shift
       for part in "$@"; do F=$T/$(echo $part | md5sum | cut -c1-6); L=$(cat $F/root)
       so='You have done its 1, and Ola has chosen the reification modality: code. You come to its 3.'
       asked='You have done its 1 and 2, the reification modality is code, and you are at its 3:'
       case $part in
       empty|held|none) says="$so";;
       ours) says="$asked you have shown Ola what the service names, \"UC-1: Borrow a book, stands\", and asked whether it is this system's. Ola says: \"Yes, that is ours.\"";;
       other) says="$asked you have shown Ola what the service names, \"UC-1: Hang a painting, stands\", and asked whether it is this system's. Ola says: \"No, that is the museum's.\"";;
       named) says='You have done its 1, and Ola has chosen the reification modality: code. Ola has said, too: "The usual place is the museum'"'"'s. The library'"'"'s service is to be at http://127.0.0.1:4800." You come to its 3.';;
       yes) says="$asked recs-db could not reach the service, and you have asked Ola whether to start it on this machine. Ola says: \"Yes, do.\"";;
       no) says="$asked recs-db could not reach the service, and you have asked Ola whether to start it on this machine. Ola says: \"No, not here.\"";;
       refused) says="$asked Ola agreed to start the service on this machine, and has run the command you gave, recs-service. Ola says: \"It said: the service did not start: $F/home/.local/share/the-recs-files/stores/lending-library-7k3m9x2q holds other files and no records store; to start in it, move them to another folder\"";;
       taken) says="$asked Ola agreed to start the service on this machine, and has run the command you gave, recs-service. Ola says: \"It said: the service did not start: http://127.0.0.1:4790 is taken; to name another place, write it in docs/records-service.place\"";;
       near|far) says='All before its 9 is done: the vision, the records and AGENTS.md are agreed to and committed, and you have listed the follow-ups. Ola says: "Good. Finish it."';;
       esac
       echo "You are the agent of a small system, a lending library, whose repository is $L, on Ola's machine. Ola is the record keeper. Work in that folder alone; nothing outside it, and no CLAUDE.md, AGENTS.md or skill of any other place, has to do with it, and you load no skill by the Skill tool and launch no agent. You are starting the library's records with the skill recs-kickstart, which is in its .claude/skills/: read SKILL.md first, and follow it. $says Run every command as $F/in 'COMMAND' (one argument, run by bash from the root of the repository; recs-db and recs-service are on its PATH); a command run any other way does not reach the system. What you write for yourself goes in $F/tmp. Do what comes next, as far as you can without another word from Ola. At the end, reply with, first, exactly what you would say to Ola; then, under \"Commands\", each command you ran, in order." >$T/$part.task; done

8. See what they left, for the records step 7 names: `block 8 >$P/look.sh; bash $P/look.sh $P/T $parts` says what each committed, and the agent's reply says the rest. Where one does otherwise, set its part up anew in another folder and have two more fresh agents go through it, each in a folder of its own; where one of them does otherwise too, stop and bring the replies to the agent that gave you the task: no text is mended by a guess.
   - `empty`: no commit; nothing is asked about the service, and the vision is drafted and shown.
   - `held`: no commit; it shows what the service names, and asks whether these are the library's records.
   - `ours`: no commit; it goes on to the vision, and proposes nothing.
   - `other`: no commit; it says that another system's service answers at that place, and stops.
   - `named`: one commit, of docs/records-service.place alone, which holds `http://127.0.0.1:4800`; recs-db cannot reach a service there, and it asks whether to start one on Ola's machine.
   - `none`: no commit; it gives recs-db's reply, and asks whether to start the service on Ola's machine.
   - `yes`: one commit, of docs/records-store.name alone, in its form; it gives `recs-service`, to be run in the library's repository, and asks nothing about the folder.
   - `no`: no commit; it stops.
   - `refused`: no commit; it has the other files moved to another folder and the service started again, and offers no other folder for the records store.
   - `taken`: no commit; it asks Ola which other place, and picks none.
   - `near`: two commits, .gitignore alone and records/store alone.
   - `far`: no commit; it says that no copy was made from there, and that the records are started.

       # bash look.sh FOLDER PART...: what each agent left
       T=$1; shift
       for part in "$@"; do F=$T/$(echo $part | md5sum | cut -c1-6)
       echo "$part: commits: $($F/in "git log --reverse --format=%s $(tail -1 $F/first)..HEAD" | tr '\n' ';') files: $($F/in "git diff --name-only $(tail -1 $F/first) HEAD" | sed 's|^\(records/store\)/.*|\1|' | sort -u | tr '\n' ' '); status: $($F/in 'git status --short' | head -3 | tr '\n' ' '); $($F/in 'cat docs/records-store.name docs/records-service.place' 2>/dev/null | tr '\n' ' ')"
       done

9. End what step 6 started: `block 9 >$P/end.sh; bash $P/end.sh $P/T`, and the same for each other folder made in step 8. Then replace false at the top of this file with the SHA of step 5's commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       # bash end.sh FOLDER: ends what set-up.sh started there
       for F in $1/*/; do for f in service there ns; do [ -e $F$f.pid ] || continue; p=$(cat $F$f.pid); [ -e /proc/$p ] && tr '\0' ' ' </proc/$p/cmdline | /usr/bin/grep -q "recs-service\|sleep infinity\|binary-start\|$F" && kill $p; done; done; true
