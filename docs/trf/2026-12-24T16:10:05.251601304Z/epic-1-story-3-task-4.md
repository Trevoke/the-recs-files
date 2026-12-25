---
carried-out: 29b418e15a95abf26088e31267afd713413ef123
---
Every command is run in bash, with no history kept, from the root of the worktree, on the branch trf-2026-12-23-place-epic-2, once task 3 is carried out, both its commits made, but where a step says otherwise. Never print the environment. No service and no recs-db is started in the worktree: a service started there would put the worktree's copy in the place of an older records store, and a recs-db with no --service would ask the system's own service. Each is started in a clone, in a network of its own, which reaches no port of the machine's and is first seen to have nothing at port 4790, with records stores, a HOME and a TMPDIR of its own, from `BR-247: Reification checks run on a records store of their own`. No test is written, as no step changes code, from `BR-242 §2: Code is written only after a failing test of it`; steps 3 and 4 show by runs what the two files say. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. The commands are

       export P RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }
       export ENTRY=$(git ls-files 'docs/knowledge-base/recs-db-search-finds-*')

   A difference below is given as git writes one, from the root of the worktree, and `git apply` takes it from there once the 7 spaces before each line are gone.

1. In README.md, under "The records store", the item on `recs_db/` says where recs-db asks, for `BR-258: Every system's service is at one usual place by default`, `BR-259 §1: A committed file names another place for a system's service`, `BR-260 §1: --service names the service's place for one call of recs-db` and `BR-261 §1: RECS_PLACE names the service's place for one start of it`; from inferences 111 and 127:

       diff --git a/README.md b/README.md
       index 119f970..67e7515 100644
       --- a/README.md
       +++ b/README.md
       @@ -82,7 +82,12 @@ neither, where each holds a record change the other lacks.
          rules as Cypher files in `service/priv/rules/`, and serves HTTP at its place,
          the usual one being `http://127.0.0.1:4790`.
        - `recs_db/` is the `recs-db` client. Run `./recs-db` from `recs_db/`; with
       -  no arguments it prints its usage.
       +  no arguments it prints its usage. It asks at the service's place: the one
       +  `docs/records-service.place` holds in the git worktree it is run in, or, where
       +  there is no such file, the usual one. `--service` names another for one call,
       +  as in `./recs-db --service http://127.0.0.1:4900 proposals`, and the file is
       +  then not read. `recs-db` does not read `RECS_PLACE`: where the service was
       +  started with it, give each call `--service`.
        
        Start the service from `service/` with the command in `AGENTS.md`, which writes
        what the service says, a refused start's line included, to `recs-service.log`

2. In $ENTRY, for `BR-249 §1: Starting the records service loses no record change`, `BR-260 §1: --service names the service's place for one call of recs-db` and `ADR-184 §Consequences: Write the knowledge base in org`; from inferences 90, 99, 113, 125 and 128:

       diff --git a/docs/knowledge-base/recs-db-search-finds-a-record-holding-any-one-of-its-words-whole-whatever-its-case-each-read-as-a-word-and-gives-its-section-keys-in-the-records-order.org b/docs/knowledge-base/recs-db-search-finds-a-record-holding-any-one-of-its-words-whole-whatever-its-case-each-read-as-a-word-and-gives-its-section-keys-in-the-records-order.org
       index b7d9abc..f27d064 100644
       --- a/docs/knowledge-base/recs-db-search-finds-a-record-holding-any-one-of-its-words-whole-whatever-its-case-each-read-as-a-word-and-gives-its-section-keys-in-the-records-order.org
       +++ b/docs/knowledge-base/recs-db-search-finds-a-record-holding-any-one-of-its-words-whole-whatever-its-case-each-read-as-a-word-and-gives-its-section-keys-in-the-records-order.org
       @@ -20,34 +20,53 @@ Where nothing is found, recs-db says "No standing record holds", then
        each word, joined by "or", and a full stop, or with =--all= "No record
        holds" and the words, and exits 0.
        
       -*On the sources.* A run on 2026-12-16 of =recs-db= built at commit
       -95031db, against a service started at that commit from =service/= on
       -port 4806, on a copy of =records/store= taken that day, the tree
       -differing from that commit only in comments; a
       -run the same day of =relate= 1.2.0 (=.relate/bin/relate=) on a store in
       -memory; and a reading of =service/lib/recs_service/reads.ex= at commit
       +*On the sources.* A run on DATE of =recs-db= and the records service, both
       +built at commit COMMIT, on the copy of the records store that commit 95031db
       +holds at =records/store=, in a clone of the repository that held no
       +=records/store= of its own; it gave, to the last character, what the run of
       +2026-12-16 had given, with both built at commit 95031db; a run on 2026-12-16 of
       +=relate= 1.2.0 (=.relate/bin/relate=) on a store in memory; and a reading of
       +=service/lib/recs_service/reads.ex= at commit
        43b6305. An earlier run, at commit 301c265, found "loan AND zzzqqq"
        finding none, "invalidat*" finding the records "invalidated" and
        "invalidates" find, and the section keys in the order of the index's hits.
        
        * What each search found
        
       +Run from the root of a worktree that holds no copy at =records/store=, with the
       +records service and =recs-db= built in it. This repository's worktrees hold one,
       +and a start in a worktree whose copy holds every record change the records store
       +of commit 95031db holds, and one more, puts that copy in its place
       +(=BR-249 §1: Starting the records service loses no record change=): the searches
       +then find that copy's records. =R= names =.relate/bin/relate=, and =D= an empty
       +folder outside the repository, each by its absolute path. Each =recs-db= is given
       +=--service=: with none it asks at the service's place, where the service that
       +holds this repository's own records answers.
       +
        #+begin_src bash
       -cd recs_db
       -export RECS_SERVICE=http://127.0.0.1:4806
       -./recs-db search invalidat; echo "rc=$?"
       -./recs-db search --all invalidat; echo "rc=$?"
       -./recs-db search invalidat zzzqqq; echo "rc=$?"
       -./recs-db search invalidated | head -3
       -./recs-db search invalidates | head -3
       -./recs-db search 'invalidat*'; echo "rc=$?"
       -./recs-db search zzzqqq; echo "rc=$?"
       -./recs-db search loan zzzqqq | wc -l
       -./recs-db search loan AND zzzqqq | wc -l
       -./recs-db search '"renew' | head -3
       -./recs-db search LOAN | head -3
       -./recs-db search --limit 60 agent | grep UC-177
       -./recs-db show UC-177 | grep -oE '^ *([0-9]+[a-z0-9]*)\.' | tr -d ' .' | tr '\n' ' '
       +git archive 95031db records/store | tar -x -C $D
       +printf 'CYPHERLITE-LOCK-v1 root\n' > $D/records/store/.cypherlite.lock
       +printf 'CYPHERLITE-LOCK-v1 wal\n' > $D/records/store/wal/.cypherlite.lock
       +cd service
       +RECS_RELATE_BIN=$R RECS_STORE=$D/records/store RECS_PLACE=http://127.0.0.1:4806 \
       +  nohup mix run --no-halt </dev/null >$D/service.log 2>&1 &
       +curl -s --retry 60 --retry-delay 1 --retry-all-errors \
       +  -o /dev/null http://127.0.0.1:4806/projections/ADR
       +cd ../recs_db
       +./recs-db --service http://127.0.0.1:4806 search invalidat; echo "rc=$?"
       +./recs-db --service http://127.0.0.1:4806 search --all invalidat; echo "rc=$?"
       +./recs-db --service http://127.0.0.1:4806 search invalidat zzzqqq; echo "rc=$?"
       +./recs-db --service http://127.0.0.1:4806 search invalidated | head -3
       +./recs-db --service http://127.0.0.1:4806 search invalidates | head -3
       +./recs-db --service http://127.0.0.1:4806 search 'invalidat*'; echo "rc=$?"
       +./recs-db --service http://127.0.0.1:4806 search zzzqqq; echo "rc=$?"
       +./recs-db --service http://127.0.0.1:4806 search loan zzzqqq | wc -l
       +./recs-db --service http://127.0.0.1:4806 search loan AND zzzqqq | wc -l
       +./recs-db --service http://127.0.0.1:4806 search '"renew' | head -3
       +./recs-db --service http://127.0.0.1:4806 search LOAN | head -3
       +./recs-db --service http://127.0.0.1:4806 search --limit 60 agent | grep UC-177
       +./recs-db --service http://127.0.0.1:4806 show UC-177 | grep -oE '^ *([0-9]+[a-z0-9]*)\.' | tr -d ' .' | tr '\n' ' '
       +kill $!
        #+end_src
        
        #+begin_example

   Then give it the day of step 3's run and the commit it is built at, task 3's code being the last there is:

       sed -i "s/^\(\*On the sources\.\* A run on \)DATE /\1$(date +%F) /; s/^built at commit COMMIT,/built at commit $(git rev-parse --short HEAD),/" "$ENTRY"

   Its title and its two headings stay word for word, so the 4 citations of it, one in service/lib/recs_service/reads.ex and three in service/test/recs_service/reads_test.exs, stay as they are. So do its first paragraph, the output, the paragraph below that, which says what the output shows, and the section on Relate's full-text query, whose block asks no service. The reading of reads.ex at commit 43b6305 holds: `search` has changed since in its citations alone.
3. Run the entry's first block as it is written, for the records of step 2. Make a clone that holds the two files as steps 1 and 2 leave them, and in which records/ is never written, so there is nothing in it to delete:

       mkdir "$P/home" "$P/tmp" && cp ~/.tool-versions "$P/home/"
       git clone -q --no-hardlinks --no-checkout . "$P/repo"
       git -C "$P/repo" sparse-checkout set --no-cone '/*' '!/records/' && git -C "$P/repo" checkout -q
       git diff | git -C "$P/repo" apply
       cp -a service/deps "$P/repo/service/" && ln -s "$(dirname "$(dirname "$(dirname "$RECS_RELATE_BIN")")")/.relate" "$P/repo/.relate"
       (cd "$P/repo/service" && TMPDIR=$P/tmp mix compile </dev/null 2>&1 | tail -1)
       (cd "$P/repo/recs_db" && TMPDIR=$P/tmp mix escript.build </dev/null 2>&1 | tail -1)
       ls "$P/repo/records"

   The last three give "Generated recs_service app", "Generated escript recs-db with MIX_ENV=dev" and that there is no such folder. Write $P/entry.sh, which takes the block and its output from the entry, and runs the block only where each recs-db in it is given --service:

       curl -s -m 3 http://127.0.0.1:4790/; echo "at 4790: curl exit $?"
       mkdir "$P/kb"
       R=$RECS_RELATE_BIN D=$P/kb
       block() { sed -n "/^#+begin_$1/,/^#+end_$1/{/^#+/d;p}" "$ENTRY" | awk -v last="$2" '{print} $0 ~ last {exit}'; }
       block src '^kill ' >"$P/block.sh"
       block example '^1 2 3 4 5 1a' >"$P/said"
       [ "$(grep -c '^\./recs-db --service http://127\.0\.0\.1:4806 ' "$P/block.sh")" = "$(grep -c 'recs-db ' "$P/block.sh")" ] || { echo "a recs-db without --service"; exit 1; }
       . "$P/block.sh" >>"$D/gave"
       wait $!
       diff <(sed 's/ *$//' "$P/said") <(sed 's/ *$//' "$D/gave"; echo) && echo "as the entry has it"
       grep . "$D/service.log"
       "$R" -d "$D/records/store" --read-only --json "MATCH (k:Clock) RETURN toString(k.last) AS last" | grep -o '"last":"[^"]*"'
       mkdir "$D/committed"; git -C .. archive 95031db records/store | tar -x -C "$D/committed"
       (cd "$D"; diff -rq committed/records/store records/store)

   What the block gives is appended to a file, as recs-db opens its standard output anew to append to it, and in a file opened with `>` the shell's own echo then writes over its lines. Run it:

       (cd "$P/repo" && export HOME=$P/home TMPDIR=$P/tmp && own_network bash "$P/entry.sh")

   It gives

       at 4790: curl exit 7
       as the entry has it
       [info] Running RecsService.Web with Bandit 1.15.0 at 127.0.0.1:4806 (http)
       [notice] SIGTERM received - shutting down
       "last":"2026-12-16T20:53:58.486525634Z"
       Only in records/store: .cypherlite.lock
       Only in records/store: .cypherlite.writer
       Files committed/records/store/manifest.json and records/store/manifest.json differ
       Only in records/store/wal: .cypherlite.lock
       Only in records/store/wal: .cypherlite.writer

   the time before the two log lines aside. So the service of today opens the records store commit 95031db holds; the entry's output is what it gives, but for the space that ends its last line; and the version of its latest record change is the one it had. Of its files the start changes manifest.json alone, two statistics of it, bytes_per_node and bytes_per_rel, as the entry of docs/knowledge-base/ on a writing relate serve that writes nothing establishes, and adds the lock and writer files: no record changes. In a clone that keeps its records/store the same run says nothing of it, but the version is the latest of that copy, and one line of the output names BR-248 where the entry has BR-246: the reason the entry gives for a worktree with no copy.
4. See that README.md says what recs-db does, for the records of step 1, in the same clone. Write $P/readme.sh:

       curl -s -m 3 http://127.0.0.1:4790/; echo "at 4790: curl exit $?"
       mkdir -p "$P/readme/old" && git archive 95031db records/store | tar -x --strip-components=2 -C "$P/readme/old"
       printf 'CYPHERLITE-LOCK-v1 root\n' >"$P/readme/old/.cypherlite.lock"
       printf 'CYPHERLITE-LOCK-v1 wal\n' >"$P/readme/old/wal/.cypherlite.lock"
       answers() { curl -s --retry 60 --retry-delay 1 --retry-all-errors -o /dev/null -w "%{http_code} from $1\n" "$1/projections/ADR"; }
       example=$(grep -o '`\./recs-db --service [^`]*`' README.md | tr -d '`')
       cd recs_db
       mix run --no-start -e 'IO.puts(elem(RecsDb.Place.place(File.cwd!()), 1))'
       echo http://127.0.0.1:4800 >../docs/records-service.place
       cd ../service
       RECS_STORE=$P/readme/old nohup mix run --no-halt </dev/null >"$P/readme/old.log" 2>&1 &
       first=$!
       answers http://127.0.0.1:4800
       RECS_STORE=$P/readme/new RECS_PLACE=http://127.0.0.1:4900 nohup mix run --no-halt </dev/null >"$P/readme/new.log" 2>&1 &
       second=$!
       answers http://127.0.0.1:4900
       cd ../recs_db
       echo "$example"
       ./recs-db show UC-177 | head -1
       $example
       RECS_PLACE=http://127.0.0.1:4900 ./recs-db show UC-177 | head -1
       echo 127.0.0.1:4800 >../docs/records-service.place
       $example
       ./recs-db show UC-177; echo "status $?"
       kill $first $second; wait $first $second

   and run it:

       (cd "$P/repo" && export HOME=$P/home TMPDIR=$P/tmp && own_network bash "$P/readme.sh")

   It gives

       at 4790: curl exit 7
       http://127.0.0.1:4790
       200 from http://127.0.0.1:4800
       200 from http://127.0.0.1:4900
       ./recs-db --service http://127.0.0.1:4900 proposals
       UC-177: Retire an accepted record
       No open proposals.
       UC-177: Retire an accepted record
       No open proposals.
       cannot reach the service: PATH/docs/records-service.place does not name a place: 127.0.0.1:4800
       status 3

   with PATH the clone's. The service at port 4800 holds the records store of commit 95031db, the one at 4900 an empty one. Each statement of README.md is shown so:
   - the usual place where there is no such file: line 2, by the function that finds the place, and nothing is asked there, from inferences 98 and 115;
   - the place the file holds in the worktree recs-db is run in: line 6, a record only the service at 4800 has;
   - --service, in the command README.md gives: line 7, the other service's answer, and line 9, the file then out of its form and not read, as lines 10 and 11, where the next call reads it, show;
   - RECS_PLACE not read: line 8, the service at 4800 answering a call whose RECS_PLACE names the one at 4900, which only --service reaches.
   docs/records-service.place is written in the clone alone, and stays there until step 7 deletes it whole.
5. See that nothing else tells someone to name recs-db's service by RECS_SERVICE, for `BR-260: --service names the service's place for one call of recs-db`; from inferences 90 and 125: `git grep -l RECS_SERVICE -- ':!docs/trf' ':!rework.org' ':!rework-material'` gives recs_db/test/recs_db/main_test.exs alone, whose one test that names it shows that it changes nothing. And `git grep -c 'recs-db-search-finds-a-record' -- service` gives 1 for reads.ex and 3 for reads_test.exs, and `git diff -- "$ENTRY" | grep -E '^[-+](\*+ |#\+TITLE)'` nothing: no heading changed.
6. Run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`, TMPDIR, where you set it, outside any copy of the repository, in ASCII letters alone and in no git worktree:
   - from recs_db/, `own_network mix test`: 416 tests, 0 failures, as after task 3;
   - from service/, `own_network mix test`, about 8 minutes: 829 tests, 0 failures, as after task 3. Where "two starts at once that both find a records store set aside…" alone fails, a test of a race, run the suite once more.
   No process and no recs-test-* or recs-db-test-* folder of these runs is left.
7. `git status --short` names README.md and $ENTRY alone. Commit the 2 files, each staged by its name, `git show --shortstat` giving 2 files changed, 46 insertions(+), 22 deletions(-), with this message above the attribution lines your session gives you:

       README.md: where recs-db asks, and --service; and a knowledge base entry's commands name their service by --service

       BR-259 §1: A committed file names another place for a system's service
       BR-260 §1: --service names the service's place for one call of recs-db
       BR-249 §1: Starting the records service loses no record change

   Stop nothing but what you started, by its exact pid, where a run left it, and delete $P by its name, in a command of its own.

What the two user stories after this one change of these words: nothing. User story 4 is of a start stopped before it answers, and the entry's block stops its service after the searches. User story 5 has the service, too, find docs/records-service.place in a worktree whose path holds a letter outside ASCII under LC_ALL=C, as recs-db does from task 3, and changes what docs/records-store.name may hold: README.md says neither, and what it says of the two files holds before and after.
