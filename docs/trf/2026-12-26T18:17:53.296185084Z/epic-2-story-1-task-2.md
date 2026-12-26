---
carried-out: false
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-check-copy, on the branch trf-2026-12-26-check-copy, once it holds epic 1 of this folder and, by a merge of congruence, user story 7 of kickstart's epic 3; in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Read nothing of the history of evals/cases/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-26T18:17:53.296185084Z/epic-2-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

This task waits for the record keeper: it is carried out only where they have agreed to the lines step 2 leaves in AGENTS.md. These are the lines it changes, `-` before one that goes and `+` before one that comes:

       @@ -33 +33 @@ run with no arguments it prints its usage. Its read commands:
       -- `check form FILE`, `check citations`: a proposal file as a dry run, and the standing records that cite one no longer standing.
       +- `check form FILE`, `check citations`, `check copy`: a proposal file as a dry run, the standing records that cite one no longer standing, and whether the copy at `records/store` holds a record change the records store lacks.
       @@ -39,2 +39,3 @@ The records store is outside the repository, in the folder that
       -This system commits a copy of its records store at `records/store`, made with
       -`relate clone` while the service runs, from the root of the repository:
       +This system commits a copy of its records store at `records/store`.
       +`recs-writing-records` says when another is made in its place: while the service
       +runs, from the root of the repository, with:
       @@ -43,2 +44,14 @@ This system commits a copy of its records store at `records/store`, made with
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
       @@ -47 +60 @@ This system commits a copy of its records store at `records/store`, made with
       -Where an interrupted copy left `records/store.new`, remove it first.
       +The command stops at the first line that fails.

1. Write the checks to a file, and see them fail on the text as it is, for `UC-259 §8, §9: Agree to a proposal` and `ADR-171 §Decision: The recs files live apart from any system that uses them`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 3 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       makes() { sed -n '/^($/,/^)$/p' $1 | sed 's|~/.local/share/the-recs-files/bin/relate|.relate/bin/relate|'; }
       say "$(/usr/bin/grep -cF '`check citations`, `check copy`:' AGENTS.md)" 1 'AGENTS.md lists the command'
       say "$(makes AGENTS.md)" "$(makes skills/recs-kickstart/agents-seed.md)" "its command that makes a copy is the seed's, but for where relate is"
       say "$(/usr/bin/grep -c '^UC-259,9,AGENTS.md,39,60$' docs/reification-skills-map.csv)" 1 'the map has the lines'

2. This system's AGENTS.md and its rows of the reification map, for the records step 1 names, `UI-150: The reply that says whether the copy holds a record change the records store lacks`, `ADR-203 §Decision: Copy the records store with relate clone while the service runs`, `BR-257: The records store's folder is the service's own, and is replaced whole` and `IO-170 §first, §last: A reification map`. The lines come from agents-seed.md, so task 1 is carried out first. relate is where this system keeps it, at .relate/bin/relate, as its service is run from the code and no binary has put one in the home folder. Run `block 2 >$P/agents.py; python3 $P/agents.py`, once; then `bash $P/checks.sh` says "so" 3 times, `git status --short` shows the files named in 3 alone, and `block 3 >$P/sums; sha256sum -c $P/sums` finds each as it should be. Where congruence has brought other rows of the map since this plan was written, the sum of the map alone differs, and step 4 says whether it is right.

       AGENTS, SEED, MAP = 'AGENTS.md', 'skills/recs-kickstart/agents-seed.md', 'docs/reification-skills-map.csv'
       seed, text = open(SEED, encoding='utf-8').read(), open(AGENTS, encoding='utf-8').read()
       def swap(old, new):
           global text
           assert text.count(old) == 1, (old, text.count(old))
           text = text.replace(old, new)
       def line(whole):
           return next(l for l in whole.splitlines() if l.startswith('- `check form FILE`'))
       command = seed[seed.index('```\n(\n'):seed.index('\n)\n```\n') + len('\n)\n```\n')]
       assert command.count('~/.local/share/the-recs-files/bin/relate') == 1
       command = command.replace('~/.local/share/the-recs-files/bin/relate', '.relate/bin/relate')
       swap(line(text), line(seed))
       start, end = text.index('This system commits a copy'), text.index('If `curl -s 127.0.0.1:4790')
       text = text[:start] + '''This system commits a copy of its records store at `records/store`.
       `recs-writing-records` says when another is made in its place: while the service
       runs, from the root of the repository, with:

       ''' + command + '''
       The command stops at the first line that fails.

       ''' + text[end:]
       open(AGENTS, 'w', encoding='utf-8').write(text)
       rows = [r.split(',') for r in open(MAP, encoding='utf-8').read().splitlines()]
       rows[rows.index(['ADR-203', 'Decision', AGENTS, '39', '45'])][4] = '60'
       for r in rows:
           if r[2] == AGENTS and int(r[3]) > 45: r[3:] = [str(int(n) + 13) for n in r[3:]]
       def after(row, *new):
           at = rows.index(row) + 1
           rows[at:at] = [list(r) for r in new]
       after(['BR-248', '', AGENTS, '27', '27'], ('UI-150', '', AGENTS, '33', '33'))
       after(['ADR-203', 'Decision', AGENTS, '39', '60'], ('UC-259', '9', AGENTS, '39', '60'), ('BR-254', '', AGENTS, '45', '45'), ('BR-257', '', AGENTS, '46', '48'))
       open(MAP, 'w', encoding='utf-8').write(''.join(','.join(r) + '\n' for r in rows))

3. The sums of the files step 2 leaves, for `BR-241: Work is reported done only on checks run after its last change`.

       fee986b20f5f852f3207f149adde56a050135dfa4cebe065fb36c3f906bcb1da  AGENTS.md
       fd9cdccb68b01875825e798718a522b25959ce8a7121e6dd5ce311a55a2e54f2  docs/reification-skills-map.csv

4. Check the rows, for `IO-170 §record, §section, §file, §first, §last: A reification map`: `block 4 | bash` prints 1555 alone. Then read each row for lines 33 to 60 of AGENTS.md beside the section it names.

       map=docs/reification-skills-map.csv
       awk -F, '$3 ~ "^skills/recs-(kickstart|writing-records)/" || $3 == "AGENTS.md"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd recs_db && /home/stag/src/workbench/recs-files-relatedb/recs_db/recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension|Interest|Variation) / { s = $0; sub(/^(Section|Step|Extension|Interest|Variation) /, "", s); if (index(s, k ":") == 1 || index(s, k " (") == 1) f = 1 } index($0, k ". ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

5. Run the command as AGENTS.md gives it, in a clone, with a home folder and a records store of their own, all in $P, for `UC-259 §9: Agree to a proposal`, `BR-257: The records store's folder is the service's own, and is replaced whole` and `BR-247: Reification checks run on a records store of their own`: `block 5 >$P/try.sh; bash $P/try.sh` says "so" 3 times, in a few seconds. No service is started or asked.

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

6. Commit the files of step 3 together, by their names, for `UC-259 §8, §9: Agree to a proposal` and `UI-150: The reply that says whether the copy holds a record change the records store lacks`; the message cites them, and says that the record keeper agreed to the text. Then replace false at the top of this file with that commit's SHA, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
