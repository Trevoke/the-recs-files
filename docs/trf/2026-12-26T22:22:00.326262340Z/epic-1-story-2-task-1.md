---
carried-out: 3acbcb337e0d3f65a793a0a4edfc29e39335fdef
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-one-service, on the branch trf-2026-12-26-one-service, all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, nor the record keeper's ~/.config, so every run of tests is in a network of its own, with a scratch HOME and XDG_CONFIG_HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. Leave RECS_STORE unset, as the commands do. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T22:22:00.326262340Z/epic-1-story-2-task-1.md
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY DO_NOT_TRACK RELATE_TELEMETRY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       step() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan; }
       difference() { step $1 | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

The tests run in parts at once, each with a network, a HOME, a TMPDIR and a _build of its own; the longest file is run by its tests' lines, half and half, and whole_suite leaves out no test:

       part() { mkdir -p $P/$1/home/.config $P/$1/tmp && rm -rf "${P:?}/$1/_build" && cp -a service/_build $P/$1/_build && (cd service && export HOME=$P/$1/home XDG_CONFIG_HOME=$P/$1/home/.config TMPDIR=$P/$1/tmp MIX_BUILD_ROOT=$P/$1/_build && shift && own_network mix test "$@") >$P/out/$1.txt 2>&1; }
       longest=test/recs_service/start_copy_test.exs
       half() { grep -nE '^ +test "' service/$longest | cut -d: -f1 | awk -v half=$1 'NR % 2 == half { printf ":%s", $0 }'; }
       sums() { tail -qn 1 $P/out/one.txt $P/out/two.txt $P/out/three.txt; tail -qn 1 $P/out/one.txt $P/out/two.txt $P/out/three.txt | awk '{ t += $1; f += $3 } END { print t " tests in all, " f " failures" }'; }
       whole_suite() { part one $longest$(half 0) & part two $longest$(half 1) & part three $(cd service && find test -name '*_test.exs' | grep -vxF $longest | sort) & wait; sums; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there; and `(cd service && MIX_ENV=test own_network mix compile)` ends 0. A run that takes more than two minutes goes in the background, its output to a file of $P.

Task 4 of user story 1 is carried out before this one. Each section cited keeps its key and what it says in the successor: UC-251 and UC-261 in `UC-265: Start the records service`; UC-259 in `UC-262: Agree to a proposal`; and UI-143, whose §1 to §11 alone are cited, in `UI-152: The reply the service gives when a start fails`. So those citations change their identifier alone, and step 1 does it by command. BR-249 has no such successor, and its three citations are written anew in step 2. Plans under docs/trf keep theirs.

1. The identifiers. The commands are

       places="service recs_db README.md packaging docs/knowledge-base"
       withdrawn='\b(UC-251|UC-261|UC-259|UI-143|BR-249)\b'
       git grep -nE "$withdrawn" -- $places | wc -l; git grep -lE "$withdrawn" -- $places | wc -l
       git grep -lE "$withdrawn" -- $places | xargs sed -i -E 's/\b(UC-251|UC-261)(( §[^:]*)?: Start the records service)/UC-265\2/; s/\bUC-259(( §[^:]*)?: Agree to a proposal)/UC-262\1/; s/\bUI-143(( §[^:]*)?: The reply the service gives when a start fails)/UI-152\1/'
       git diff --shortstat; git grep -nE "$withdrawn" -- $places
       git diff -U0 | grep -E '^[-+][^-+]' | sed -E 's/^.//; s/UC-251|UC-261|UC-265/start/; s/UC-259|UC-262/agree/; s/UI-143|UI-152/reply/' | sort | uniq -c | awk '$1 % 2'

   The first line of figures is 144, and the second 23. After the change `git diff --shortstat` gives "21 files changed, 141 insertions(+), 141 deletions(-)"; the three lines left all cite BR-249, two in docs/knowledge-base/ and one in service/test/recs_service/store_check_test.exs; and the last command, which looks for a line that changed in more than its identifier, prints nothing. Where a commit since 66005665 has added or taken away such a citation, the figures differ by that and the rest holds: say so.
2. What the files say of a start. `difference 2 | git apply`. README.md says when a start makes its records store in a folder and when it is refused, for `BR-273: A start takes only a folder not there or empty` and `UC-265 §3d, §3d1: Start the records service`, in place of lines 60 and 61; and when it reads the copy, for `BR-270: A start reads the copy only where the records store is missing` and `BR-272: A first start with no copy makes an empty records store`. The two entries of docs/knowledge-base/ no longer ask for a worktree with no copy, as a start reads the copy only where the records store is missing, for `BR-270 §2: A start reads the copy only where the records store is missing`. The test that a refused store is left untouched cites `UC-265 §i2: Start the records service`, that no record change is lost by a start.

       diff --git a/README.md b/README.md
       index 3c4d783fa03414428fbe873f67d3df12426c9a9c..837b61bdce6c8e352022772b5bf3d93a11d40567 100644
       --- a/README.md
       +++ b/README.md
       @@ -57,9 +57,10 @@ cd recs_db
        The records live in a Relate store, a directory store and not a single `.rl`
        file, outside the repository: in the folder that `docs/records-store.name` names
        under `~/.local/share/the-recs-files/stores/`, or in the one `RECS_STORE` names
       -by its absolute path. That folder is the service's own, and the service can
       -replace it whole: keep no files of your own in it. The records are no
       -longer org files under `docs/`.
       +by its absolute path. The service makes its records store only in a folder that
       +is not there or is empty: a start is refused where the folder holds other files
       +and no records store, in one line that names the folder and says what to do, and
       +the folder is left as it was. The records are no longer org files under `docs/`.
        
        The service answers at the usual place, `http://127.0.0.1:4790`, or, where
        another is named for it, at the one the committed file
       @@ -72,10 +73,10 @@ gives the place and says where to name another.
        
        This project commits a copy of its records store at `records/store`, made with
        `relate clone` while the service runs; `AGENTS.md` gives the command. A start
       -reads the copy only where the folder of the records store holds none: the copy
       -then takes the place of that folder, whole. Where a records store is there, the
       -service starts on it, as it is, and leaves the copy as it was, whatever each
       -holds.
       +reads the copy only where the records store is missing: the copy then becomes the
       +records store, or, where the repository holds no copy, an empty one is made.
       +Where a records store is there, the service starts on it, as it is, and leaves
       +the copy as it was, whatever each holds.
        
        - `service/` is the records service, in Elixir. It supervises `relate serve`
          from `.relate/bin/relate` as the one writer of the store, holds the write
       diff --git a/docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org b/docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org
       index d76b798f235bc8168783bac1b56e2f955478ace7..92c0ac973c8c015a03474d2c0a2a16d8fcff7a01 100644
       --- a/docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org
       +++ b/docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org
       @@ -98,12 +98,10 @@ od -c records/store/wal/.cypherlite.lock
        
        * With the two lock files written, a records service serves the copy
        
       -Run from =service/= of a worktree that holds no copy at =records/store=. This
       -repository's worktrees hold one, and a start in a worktree whose copy holds
       -every record change =$C= holds, and one more, puts that copy in the place of
       -=$C= (=BR-249 §1: Starting the records service loses no record change=): the
       -service then answers the same, and it is not the copy taken with =git archive=
       -that it opened.
       +Run from =service/= of a worktree. Whatever copy that worktree holds at
       +=records/store=, the service opens =$C=, the copy taken with =git archive=, as a
       +start reads the worktree's own only where the records store is missing
       +(=BR-270 §2: A start reads the copy only where the records store is missing=).
        
        #+begin_src sh
        printf 'CYPHERLITE-LOCK-v1 root\n' > $C/.cypherlite.lock
       diff --git a/docs/knowledge-base/recs-db-search-finds-a-record-holding-any-one-of-its-words-whole-whatever-its-case-each-read-as-a-word-and-gives-its-section-keys-in-the-records-order.org b/docs/knowledge-base/recs-db-search-finds-a-record-holding-any-one-of-its-words-whole-whatever-its-case-each-read-as-a-word-and-gives-its-section-keys-in-the-records-order.org
       index bf1e0f215313909afb152b923f3a3b2d58ee2878..f4d4dbf6bff2ac353b2a1d56ab5fb9b1ae21dbb8 100644
       --- a/docs/knowledge-base/recs-db-search-finds-a-record-holding-any-one-of-its-words-whole-whatever-its-case-each-read-as-a-word-and-gives-its-section-keys-in-the-records-order.org
       +++ b/docs/knowledge-base/recs-db-search-finds-a-record-holding-any-one-of-its-words-whole-whatever-its-case-each-read-as-a-word-and-gives-its-section-keys-in-the-records-order.org
       @@ -33,12 +33,12 @@ finding none, "invalidat*" finding the records "invalidated" and
        
        * What each search found
        
       -Run from the root of a worktree that holds no copy at =records/store=, with the
       -records service and =recs-db= built in it. This repository's worktrees hold one,
       -and a start in a worktree whose copy holds every record change the records store
       -of commit 95031db holds, and one more, puts that copy in its place
       -(=BR-249 §1: Starting the records service loses no record change=): the searches
       -then find that copy's records. =R= names =.relate/bin/relate=, and =D= an empty
       +Run from the root of a worktree, with the records service and =recs-db= built in
       +it. Whatever copy that worktree holds at =records/store=, the searches find the
       +records of the records store of commit 95031db, as a start reads the worktree's
       +own copy only where the records store is missing
       +(=BR-270 §2: A start reads the copy only where the records store is missing=).
       +=R= names =.relate/bin/relate=, and =D= an empty
        folder outside the repository, each by its absolute path. Each =recs-db= is given
        =--service=: with none it asks at the service's place, where the service that
        holds this repository's own records answers.
       diff --git a/service/test/recs_service/store_check_test.exs b/service/test/recs_service/store_check_test.exs
       index 11c91181a3138aa698e6c7a74ad4e92ed3e8b67e..fabff2a07d2de574ceb772af5b79609f5e7d5bbc 100644
       --- a/service/test/recs_service/store_check_test.exs
       +++ b/service/test/recs_service/store_check_test.exs
       @@ -9,7 +9,7 @@ defmodule RecsService.StoreCheckTest do
            assert {:error, message} = RecsService.StoreCheck.start_link(conn: conn, name: nil)
            assert message =~ "earlier shape"
            assert message =~ "mix recs.migrate_sections --store"
       -    # BR-249: Starting the records service loses no record change
       +    # UC-265 §i2: Start the records service
            assert [%{"n" => 1}] = rows!(conn, "MATCH (p:Part) RETURN count(p) AS n")
          end
        

3. `git grep -nE "$withdrawn" -- $places` and `git grep -nE "replace it whole|place of that folder" -- README.md` print nothing, and `sh -n packaging/binary-start.sh` ends 0.
4. For `BR-241: Work is reported done only on checks run after its last change`: `whole_suite` gives "829 tests in all, 0 failures", in about five minutes, or as many tests as the last commit to service/ before this one says; and `(cd recs_db && own_network mix test)` gives 422 tests, 0 failures (11 excluded). A test that depends on timing and fails there is run alone once before it is called a failure.
5. `git status --short` names 23 files, those the second figure of step 1 counts: the 21 it changed, two of which step 2 changed too, and the two entries of docs/knowledge-base/. Delete P, by its name, in a command of its own. Commit the files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service, recs_db, README.md: citations of starting the service and of agreeing to a proposal name the records that stand (UC-265, UC-262, UI-152, BR-270, BR-273)

   Then put the revision of that commit in place of false in this plan's front matter, and commit the plan by its name.
