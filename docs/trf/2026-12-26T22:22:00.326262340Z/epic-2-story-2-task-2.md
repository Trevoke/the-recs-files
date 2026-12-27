---
carried-out: 9b8dcd2f594ee3bc381ca522ba06f86702c9b3f7
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-one-service, on the branch trf-2026-12-26-one-service, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. These three lines come first:

       plan=docs/trf/2026-12-26T22:22:00.326262340Z/epic-2-story-2-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       one=docs/trf/2026-12-26T22:22:00.326262340Z/epic-2-story-1-task-1.md

This task waits for the record keeper: it is carried out only where they have agreed to the lines step 2 leaves in AGENTS.md. These are the lines it changes, `-` before one that goes and `+` before one that comes:

       @@ -33 +33 @@ run with no arguments it prints its usage. Its read commands:
       -- `check form FILE`, `check citations`: a proposal file as a dry run, and the standing records that cite one no longer standing.
       +- `check form FILE`, `check citations`, `check copy`: a proposal file as a dry run, the standing records that cite one no longer standing, and whether the copy at `records/store` holds a record change the records store lacks.
       @@ -39,2 +39,6 @@ The records store is outside the repository, in the folder that
       -This system commits a copy of its records store at `records/store`, made with
       -`relate clone` while the service runs, from the root of the repository:
       +The system has one service, whoever works on it and on whatever machine: the
       +records are what it holds, and no pull, merge or checkout changes them.
       +This system commits a copy of its records store at `records/store`, a backup: read
       +no record from it. `recs-writing-records` says when another is made in its place:
       +on the machine the service runs on, while it runs, from the root of the
       +repository, where `check copy` is run too, from `recs_db/` there, with:
       @@ -43,2 +47,14 @@ This system commits a copy of its records store at `records/store`, made with
       -.relate/bin/relate clone ~/.local/share/the-recs-files/stores/$(cat docs/records-store.name) records/store.new &&
       -  rm -rf records/store && mv records/store.new records/store
       +(
       +store=${RECS_STORE:-~/.local/share/the-recs-files/stores/"$(cat docs/records-store.name)"} || exit 1
       +copy=$(realpath -m records/store) kept=$(realpath -m "$store")
       +within() { case "$1/" in "${2%/}"/*) ;; *) return 1 ;; esac; }
       +! { within "$kept" "$copy" || within "$kept" "$copy.new" || within "$copy" "$kept"; } || { echo "the records store is not kept in a folder apart from records/store and records/store.new, which are for the copy: nothing was changed"; exit 1; }
       +[ ! -e records/store ] || { [ -e records/store/manifest.json ] && [ -d records/store/nodes ]; } || { echo "records/store holds something other than a copy of the records store: nothing was changed"; exit 1; }
       +rm -rf records/store.new &&
       +mkdir -p records &&
       +.relate/bin/relate clone "$store" records/store.new &&
       +rm -rf records/store &&
       +mv records/store.new records/store &&
       +git add --force -- records/store ':(exclude,glob)**/.cypherlite.*' &&
       +git commit -m "records/store: a copy of the records store" -- records/store
       +)
       @@ -47 +63 @@ This system commits a copy of its records store at `records/store`, made with
       -Where an interrupted copy left `records/store.new`, remove it first.
       +The command stops at the first line that fails.

1. Write the checks to a file, and see them fail on the text as it is, for `UC-262 §8, §9: Agree to a proposal`, `BR-270 §1: A start reads the copy only where the records store is missing`, `BR-269: A system has one service, whoever works on it` and `ADR-171 §Decision: The recs files live apart from any system that uses them`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 6 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       makes() { sed -n '/^($/,/^)$/p' $1 | sed 's|~/.local/share/the-recs-files/bin/relate|.relate/bin/relate|'; }
       say "$(/usr/bin/grep -cF '`check citations`, `check copy`:' AGENTS.md)" 1 'AGENTS.md lists the command'
       say "$(/usr/bin/grep -cF 'The system has one service, whoever works on it' AGENTS.md)" 1 'AGENTS.md says that the system has one service'
       say "$(/usr/bin/grep -cF 'a backup: read' AGENTS.md) $(/usr/bin/grep -c '^no record from it\. ' AGENTS.md)" '1 1' 'AGENTS.md has no record read from the copy'
       say "$(/usr/bin/grep -cF 'where `check copy` is run too, from `recs_db/` there, with:' AGENTS.md)" 1 'the copy that is checked is the one that is replaced'
       say "$(makes AGENTS.md)" "$(makes skills/recs-kickstart/agents-seed.md)" "its command that makes a copy is the seed's, but for where relate is"
       say "$(/usr/bin/grep -c '^UC-262,9,AGENTS.md,41,63$' docs/reification-skills-map.csv)" 1 'the map has the lines'

2. This system's AGENTS.md and its rows of the reification map, for the records step 1 names, `BR-270: A start reads the copy only where the records store is missing`, `UI-150: The reply that says whether the copy holds a record change the records store lacks`, `ADR-203 §Decision: Copy the records store with relate clone while the service runs` and `IO-170 §first, §last: A reification map`. From inferences 478 and 482. The lines come from agents-seed.md, and step 5 of recs-writing-records has `check copy` run where this text says, so tasks 1 and 3 are carried out first. Run `block 2 >$P/agents.py; python3 $P/agents.py`, once; then `bash $P/checks.sh` says "so" 6 times, `git status --short` shows the files named in 3 alone, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be. Where a review has changed a file since this plan was written, the sum of that file alone differs, and step 4 says whether the map is right.

       AGENTS, SEED, MAP = 'AGENTS.md', 'skills/recs-kickstart/agents-seed.md', 'docs/reification-skills-map.csv'
       seed, text = open(SEED, encoding='utf-8').read(), open(AGENTS, encoding='utf-8').read()
       def line(whole):
           return next(l for l in whole.splitlines() if l.startswith('- `check form FILE`'))
       command = seed[seed.index('```\n(\n'):seed.index('\n)\n```\n') + len('\n)\n```\n')]
       assert command.count('~/.local/share/the-recs-files/bin/relate') == 1 == text.count(line(text))
       command = command.replace('~/.local/share/the-recs-files/bin/relate', '.relate/bin/relate')
       text = text.replace(line(text), line(seed))
       start, end = text.index('This system commits a copy'), text.index('If `curl -s 127.0.0.1:4790')
       text = text[:start] + '''The system has one service, whoever works on it and on whatever machine: the
       records are what it holds, and no pull, merge or checkout changes them.
       This system commits a copy of its records store at `records/store`, a backup: read
       no record from it. `recs-writing-records` says when another is made in its place:
       on the machine the service runs on, while it runs, from the root of the
       repository, where `check copy` is run too, from `recs_db/` there, with:

       ''' + command + '''
       The command stops at the first line that fails.

       ''' + text[end:]
       open(AGENTS, 'w', encoding='utf-8').write(text)
       rows = [r.split(',') for r in open(MAP, encoding='utf-8').read().splitlines()]
       for r in rows:
           if r[2] == AGENTS and int(r[3]) > 45: r[3:] = [str(int(n) + 16) for n in r[3:]]
       rows[rows.index(['ADR-203', 'Decision', AGENTS, '39', '45'])][3:] = ['41', '63']
       def after(row, *new):
           at = rows.index(row) + 1
           rows[at:at] = [list(r) for r in new]
       after(['BR-248', '', AGENTS, '27', '27'], ('UI-150', '', AGENTS, '33', '33'))
       after(['ADR-203', 'Decision', AGENTS, '41', '63'], ('BR-269', '', AGENTS, '39', '40'), ('BR-270', '2', AGENTS, '39', '40'), ('BR-270', '1', AGENTS, '41', '42'), ('UC-262', '8', AGENTS, '43', '44'), ('UC-262', '9', AGENTS, '41', '63'), ('BR-254', '', AGENTS, '48', '48'))
       open(MAP, 'w', encoding='utf-8').write(''.join(','.join(r) + '\n' for r in rows))

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       3057d4e3d520124f5a8e7447f7581b1c25c7da03ea0b4f200b318cd8ee73ae46  AGENTS.md
       940426253db1ad54bb8efa19b701246cd6f2b995e01df76c4bf7624d0dbc26ac  docs/reification-skills-map.csv

4. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `(plan=$one; block 4) | bash` prints 1569 alone. Then read each row for lines 33 to 63 of AGENTS.md beside the section it names.
5. Run the command as AGENTS.md gives it, in a clone, with a home folder and a records store of their own, all in $P, for `UC-262 §9: Agree to a proposal`, `UC-266 §4b1: Start a system's records from its reification` and `BR-247: Reification checks run on a records store of their own`: `block 5 >$P/try.sh; bash $P/try.sh` says "so" 3 times, in a few seconds. No service is started or asked.

       main=/home/stag/src/workbench/recs-files-relatedb
       git clone -q . $P/w; ln -s $main/.relate $P/w/.relate; stores=$P/home/.local/share/the-recs-files/stores; mkdir -p $stores
       cp -r $main/records/store "$stores/$(cat docs/records-store.name)"
       cp AGENTS.md $P/w/; sed -n '/^($/,/^)$/p' AGENTS.md >$P/copy.sh; cd $P/w
       git config user.name Ola; git config user.email ola@library.example; git rm -rq records/store; git commit -qm 'No copy'; first=$(git rev-parse HEAD)
       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3: $1"; fi; }
       HOME=$P/home bash $P/copy.sh >$P/copied 2>&1
       say "$? $(git log --format=%s $first..HEAD) $(git diff --name-only $first HEAD -- . ':!records/store' | wc -l)" '0 records/store: a copy of the records store 0' 'the copy is made and committed alone'
       say "$(command ls records)" store 'nothing is left beside it'
       rm -rf records/store; mkdir records/store; echo mine >records/store/notes; HOME=$P/home bash $P/copy.sh >$P/copied 2>&1
       say "$? $(cat $P/copied) $(cat records/store/notes)" '1 records/store holds something other than a copy of the records store: nothing was changed mine' 'what is no copy is left'

6. Commit the files of step 3 together, by their names, for `UC-262 §8, §9: Agree to a proposal` and `BR-269: A system has one service, whoever works on it`; the message cites them, and says that the record keeper agreed to the text. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
