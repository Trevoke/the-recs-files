---
carried-out: 2deb3133b2c46a283223674d7982d762dd8e1a1a
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-reads in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it no query that writes; signal no process you did not start. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T19:03:52.855422930Z/epic-2-story-1-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-2.md; block $1); }

1. See the checks fail on the text as it is, for `UI-180: The reply that lists a projection's records` and `UC-291 §2: Learn what the system does in a situation`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 3 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       has() { /usr/bin/grep -cF -- "$1" "$2"; }
       say "$(has '`projection UL BC-N` the UL terms of one' skills/recs-kickstart/agents-seed.md)" 1 'an AGENTS.md says that UL terms are listed one bounded context at a time'
       say "$(has '- `read CYPHER`: where none of these answers it' skills/recs-kickstart/agents-seed.md)" 1 'it says what a read with Cypher finds, and when it is the one to use'
       say "$(has '`recs-db projection UL BC-N` the UL terms of one' skills/recs-writing-records/SKILL.md)" 1 'the agent that writes records is told how the UL terms are listed'

2. The text and the rows of the map, for `UI-180: The reply that lists a projection's records`, `UC-291 §2: Learn what the system does in a situation`, `BR-290: A read with Cypher finds only records that stand, unless asked for all` and `IO-213 §day: A time given to recs-db`: `block 2 >$P/text.py; python3 $P/text.py`, once. The new line of the seed moves each row of the map on a line under it down by one. Then `bash $P/checks.sh` says "so" 3 times.


       import csv,io
       def sw(p,a,b):
           s=open(p,encoding='utf-8').read(); assert s.count(a)==1,(p,s.count(a),a); open(p,'w',encoding='utf-8').write(s.replace(a,b))
       seed='skills/recs-kickstart/agents-seed.md'
       sw(seed,"UL, BC, ADR); `--proposed` lists its proposals.\n","""UL, BC, ADR); `--proposed` lists its proposals. `projection UL` lists the bounded contexts, and `projection UL BC-N` the UL terms of one.
       - `read CYPHER`: where none of these answers it, what a Cypher query finds in the standing records; `--as-of` a day, which is its first moment in UTC, or a day and a time, as they stood then, and `--all`, every record, each with its `status`. A `Record` has an `id`, `kind`, `title`, `text` and its fields, such as `level`; `HAS_SECTION` joins it to each `Section`, with its `key`, `kind`, such as `Example`, and `text`; `CITES`, `USES`, `CALLS`, `IMPORTS` and `BELONGS_TO` go from either to a `Record`.
       """)
       sw('skills/recs-writing-records/SKILL.md',"lists a category's standing records, and with `--proposed` its proposed ones.","lists a category's standing records, and with `--proposed` its proposed ones; `recs-db projection UL` lists the bounded contexts, and `recs-db projection UL BC-N` the UL terms of one.")
       sw('README.md',"""`lineage`, `projection`, `context`, `proposals` and `proposal`. It writes
       ""","""`lineage`, `projection`, `context`, `proposals`, `proposal`, and `read`, which
       takes a query in Cypher and finds the standing records alone. It writes
       """)
       m='docs/reification-skills-map.csv'
       rows=open(m,encoding='utf-8').read().split('\n')
       out=[]
       at=next(i for i,l in enumerate(open(seed,encoding='utf-8').read().split('\n'),1) if l.startswith('- `read CYPHER`'))
       for r in rows:
           f=r.rsplit(',',3)
           if len(f)==4 and f[1]==seed:
               a,b=int(f[2]),int(f[3])
               if a>=at: a+=1
               if b>=at: b+=1
               r=f'{f[0]},{f[1]},{a},{b}'
           out.append(r)
           if len(f)==4 and f[0]=='BR-281,' and f[1]==seed:
               out+=[f'UI-180,,{seed},{at-1},{at-1}',f'UC-291,2,{seed},{at},{at}',f'BR-290,,{seed},{at},{at}',f'IO-213,,{seed},{at},{at}']
       open(m,'w',encoding='utf-8').write('\n'.join(out))

3. See that each row of the map on the seed still holds the lines it held: `block 3 >$P/rows.py; python3 $P/rows.py` says "every row holds its lines".

       import subprocess
       seed, m = 'skills/recs-kickstart/agents-seed.md', 'docs/reification-skills-map.csv'
       old = lambda p: subprocess.run(['git', 'show', 'HEAD:' + p], capture_output=True, text=True, check=True).stdout
       new = lambda p: open(p, encoding='utf-8').read()
       def held(read):
           lines = read(seed).split('\n')
           return [(f[0], lines[int(f[2]) - 1][:40], lines[int(f[3]) - 1][:40]) for f in (r.rsplit(',', 3) for r in read(m).split('\n')) if len(f) == 4 and f[1] == seed]
       gone = [r for r in held(old) if r not in held(new)]
       print('every row holds its lines' if not gone and len(held(new)) == len(held(old)) + 4 else gone)

4. A trial by a fresh agent, for `BR-247: Reification checks run on a records store of their own`: `first 1 >$P/env.sh; block 4 >$P/trial.sh; bash $P/trial.sh` starts a service of its own, in a network of its own, on a clone of the copy at records/store, and puts a recs-db and an AGENTS.md of the records store's section alone in $P/T. Then give a fresh Sonnet agent this, with the value of P in place of $P: "Read $P/T/AGENTS.md. It tells you how a system's records are read. `recs-db` is $P/T/bin/recs-db. Use only that file and that command, and never a command that writes. Answer from the records: 1. Which words does the part of the work named Proposal context define? 2. Which business rules that hold today have six examples or more? 3. How many use cases of the level User goal held at the start of 10 December 2026? Give the answers, the commands you ran, and anything that misled you." It passes where it lists the UL terms with `projection UL` and then one bounded context, and answers 2 and 3 with `read`, 3 with `--as-of`, saying nothing of a status in a query. $P/T/asked holds what it ran. Then stop the service: `kill $(cat $P/T/pid)`.

       main=/home/stag/src/workbench/recs-files-relatedb root=$PWD home=$HOME
       mkdir -p $P/T/bin; sed -n '/^## The records store/,/^The vision is/p' skills/recs-kickstart/agents-seed.md >$P/T/AGENTS.md
       . $P/env.sh; export RECS_STORE=$P/T/store RECS_PLACE=http://127.0.0.1:7655 RELATE_TELEMETRY=0
       $RECS_RELATE_BIN clone $main/records/store $RECS_STORE
       cat >$P/T/bin/recs-db <<END
       #!/bin/bash
       export P=$P HOME=$home; cd $root; . $P/env.sh; cd recs_db; printf '%q ' "\$@" >>$P/T/asked; echo >>$P/T/asked
       exec nsenter --preserve-credentials -U -n -t \$(cat $P/T/pid) env MIX_ENV=test mix run --no-start -e 'RecsDb.Main.main(System.argv())' -- --service http://127.0.0.1:7655 "\$@"
       END
       chmod +x $P/T/bin/recs-db
       (cd recs_db && MIX_ENV=test mix compile >/dev/null 2>&1); (cd service && MIX_ENV=test mix compile >/dev/null 2>&1)
       cd service; export P
       own_network sh -c 'echo $$ >$P/T/pid; exec env MIX_ENV=test mix run --no-start --no-halt -e "Application.put_env(:recs_service, :start, true); {:ok, _} = Application.ensure_all_started(:recs_service)"' >$P/out/service 2>&1 &
       sleep 10; $P/T/bin/recs-db projection UL

5. Commit by name: `block 5 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git add -- skills/recs-kickstart/agents-seed.md skills/recs-writing-records/SKILL.md README.md docs/reification-skills-map.csv
       git commit -q -m "skills: UL terms are listed one bounded context at a time, and a read with Cypher finds what stands (UI-180, UC-291, BR-290)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" -- skills/recs-kickstart/agents-seed.md skills/recs-writing-records/SKILL.md README.md docs/reification-skills-map.csv
