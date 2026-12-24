---
carried-out: 0290aa77b17dab9783de5cf332adf10ee0642998
---
Every command is run in bash, with no history kept, from the root of the worktree, on the branch trf-2026-12-23-place-epic-2, once task 4 is carried out, but where a step says otherwise. Never print the environment. No service is started in the worktree, whose copy would be put in the place of an older records store: each is started in a clone, in a network of its own, which reaches no port of the machine's, with a records store and a HOME of its own, and none at port 4790. No test is written, as no step changes code, from `BR-242 §2: Code is written only after a failing test of it`; steps 3 and 4 show by runs what the two files say. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. The commands are

       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }
       ENTRY=docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org

1. In README.md, under "The records store", for `BR-258: Every system's service is at one usual place by default`, `BR-259: A committed file names another place for a system's service`, `BR-261 §1: RECS_PLACE names the service's place for one start of it`, `IO-187 §host, §port: The file that names the service's place` and `UI-143 §8, §9: The reply the service gives when a start fails`; from inferences 111 and 112:
   - between the paragraph on the folder of the records store, which ends "longer org files under `docs/`.", and the one that opens "This project commits a copy", add this paragraph, an empty line on each side of it:

         The service answers at the usual place, `http://127.0.0.1:4790`, or, where
         another is named for it, at the one the committed file
         `docs/records-service.place` holds, on one line: `http://`, the name or the
         IPv4 address of the machine the service runs on, `:` and a port, as in
         `http://127.0.0.1:4800`. `RECS_PLACE`, in the same form, names the place for
         one start, and the file is then not read. A start whose place is taken, by a
         service already running or by anything else, is refused, in one line that
         gives the place and says where to name another.

   - in the item on `service/`, "and serves HTTP on `127.0.0.1:4790`." becomes, its lines as here:

           rules as Cypher files in `service/priv/rules/`, and serves HTTP at its place,
           the usual one being `http://127.0.0.1:4790`.

   - the paragraph that opens "Start the service from `service/`" becomes

         Start the service from `service/` with the command in `AGENTS.md`, which writes
         what the service says, a refused start's line included, to `recs-service.log`
         in `$TMPDIR`, or in `/tmp` where that is not set. Check that it answers at the
         usual place with `curl -s http://127.0.0.1:4790/projections/ADR`; at another,
         put that place in the command.

2. In $ENTRY, for `BR-249 §1: Starting the records service loses no record change`, `BR-261 §1: RECS_PLACE names the service's place for one start of it` and `ADR-184 §Consequences: Write the knowledge base in org`; from inferences 90, 99, 107 and 113:
   - under "On the sources", the paragraph's last four lines, from the one that opens with "docs/trf/2026-12-17T04:05:08.893023751Z/. =R= names", become the following, with DATE the day of step 4's run, as 2026-12-24, and COMMIT what `git rev-parse --short HEAD` gives before this task's commit:

         docs/trf/2026-12-17T04:05:08.893023751Z/. =R= names =.relate/bin/relate=
         and =$C= the copy's =records/store=, each by its absolute path. =git archive=
         reads the repository, and =tar= unpacks the copy in the scratch folder: at the
         repository's root it would write over the repository's own =records/store=. The
         records service's run was made again on DATE, at commit COMMIT, on the same
         copy, in a clone of the repository whose own =records/store= was deleted first.

   - under "With the two lock files written, a records service serves the copy", "Run from =service/=:" and the source block after it become

         Run from =service/= of a worktree that holds no copy at =records/store=. This
         repository's worktrees hold one, and a start in a worktree whose copy holds
         every record change =$C= holds, and one more, puts that copy in the place of
         =$C= (=BR-249 §1: Starting the records service loses no record change=): the
         service then answers the same, and it is not the copy taken with =git archive=
         that it opened.

         #+begin_src sh
         printf 'CYPHERLITE-LOCK-v1 root\n' > $C/.cypherlite.lock
         printf 'CYPHERLITE-LOCK-v1 wal\n' > $C/wal/.cypherlite.lock
         RECS_RELATE_BIN=$R RECS_STORE=$C RECS_PLACE=http://127.0.0.1:4795 \
           nohup mix run --no-halt </dev/null >service.log 2>&1 &
         curl -s --retry 60 --retry-delay 1 --retry-all-errors \
           -o /dev/null -w "%{http_code}\n" 127.0.0.1:4795/projections/ADR
         curl -s 127.0.0.1:4795/projections/ADR | head -c 150
         kill $!
         #+end_src

   The output and the log line below it stay as they are where step 4 gives them, and otherwise become what it gives.
3. See that README.md says what the service does, for the records of step 1. Make the clone, with the two files as steps 1 and 2 leave them and no copy of the records store:

       mkdir "$P/home" "$P/tmp" "$P/readme" && cp ~/.tool-versions "$P/home/"
       git clone -q --no-hardlinks . "$P/repo" && git diff | git -C "$P/repo" apply
       cp -a service/deps "$P/repo/service/" && ln -s "$(dirname "$(dirname "$(dirname "$RECS_RELATE_BIN")")")/.relate" "$P/repo/.relate"
       rm -r "$P/repo/records"
       (cd "$P/repo/service" && TMPDIR=$P/tmp mix compile </dev/null 2>&1 | tail -1)

   The last gives "Generated recs_service app". Write $P/readme.sh, which starts the service by the command of AGENTS.md as it stands there, each start with a TMPDIR of its own, and so a recs-service.log of its own:

       command=$(sed -n '/^RECS_RELATE_BIN=/p' ../AGENTS.md)
       start() { mkdir "$P/readme/$1"; (export TMPDIR=$P/readme/$1 RECS_STORE=$P/readme/$1-store; [ -z "$2" ] || export RECS_PLACE=$2; eval "$command"; echo $! >"$P/readme/$1/pid"); }
       asked() { curl -s --retry 60 --retry-delay 1 --retry-all-errors "$1/projections/ADR"; echo " from $1"; }
       said() { while kill -0 "$(cat "$P/readme/$1/pid")" 2>/dev/null; do sleep 1; done; grep . "$P/readme/$1/recs-service.log"; }
       named() { mix run --no-start -e 'IO.puts(RecsService.Config.place().place)'; }
       curl -s -m 3 http://127.0.0.1:4790/; echo "at 4790: curl exit $?"
       named
       echo http://localhost:4801 >../docs/records-service.place; named
       echo http://127.0.0.1:4800 >../docs/records-service.place
       start first; asked http://127.0.0.1:4800
       start second; said second
       echo 127.0.0.1:4800 >../docs/records-service.place
       start third http://127.0.0.1:4900; asked http://127.0.0.1:4900
       start fourth http://127.0.0.1:4900; said fourth
       start fifth; said fifth
       asked http://127.0.0.1:4800
       kill "$(cat "$P/readme/first/pid")" "$(cat "$P/readme/third/pid")"; said first; said third
       rm ../docs/records-service.place

   and run it:

       (cd "$P/repo/service" && export HOME=$P/home TMPDIR=$P/tmp P && own_network bash "$P/readme.sh")

   It gives, in this order, the time put before each line of the two services aside:

       at 4790: curl exit 7
       http://127.0.0.1:4790
       http://localhost:4801
       [] from http://127.0.0.1:4800
       the service did not start: http://127.0.0.1:4800 is taken; to name another place, write it in docs/records-service.place
       [] from http://127.0.0.1:4900
       the service did not start: http://127.0.0.1:4900 is taken; to name another place, set RECS_PLACE to it
       the service did not start: PATH/docs/records-service.place does not name a place: 127.0.0.1:4800
       [] from http://127.0.0.1:4800
       [info] Running RecsService.Web with Bandit 1.15.0 at 127.0.0.1:4800 (http)
       [notice] SIGTERM received - shutting down
       [info] Running RecsService.Web with Bandit 1.15.0 at 127.0.0.1:4900 (http)
       [notice] SIGTERM received - shutting down

   with PATH the clone's. Each statement of README.md is shown so:
   - the usual place where no other is named, and the name of a machine in the file: lines 2 and 3, by the function that finds the place, with no service started, from inference 112;
   - the place the file holds, and the check with curl at a place that is not the usual one: line 4, `[]` being the reply of an empty records store;
   - a start whose place is taken, said in recs-service.log, once by the file and once by RECS_PLACE: lines 5 and 7, the first service answering on, line 9;
   - RECS_PLACE for one start, the file not read: line 6, the file being out of its form by then, and line 8, where the next start, with no RECS_PLACE, reads it.
   That a place anything else holds is taken is shown by the test "a start at a place RECS_PLACE names that is taken is refused with the place as it is named, and what holds it answers on" of start_test.exs. The log in /tmp where TMPDIR is not set is read in the command of AGENTS.md, and not run: the log of the system's own service may be there.
4. Run the entry's command as it is written, in the same clone, on the copy it names, for the records of step 2. Write $P/entry.sh:

       curl -s -m 3 http://127.0.0.1:4790/; echo "at 4790: curl exit $?"
       mkdir "$P/kb" && git archive 6e44841 records/store | tar -x -C "$P/kb"
       R=$RECS_RELATE_BIN C=$P/kb/records/store
       cd service
       sed -n '/^\* With the two/,$p' "../$ENTRY" | sed -n '/^#+begin_src/,/^#+end_src/{/^#+/d;p}' >"$P/block.sh"
       . "$P/block.sh"; echo; wait $!; grep . service.log
       "$R" -d "$C" --read-only --json "MATCH (k:Clock) RETURN toString(k.last) AS last" | grep -o '"last":"[^"]*"'

   and run it:

       (cd "$P/repo" && export HOME=$P/home TMPDIR=$P/tmp P ENTRY && own_network bash "$P/entry.sh")

   It gives

       at 4790: curl exit 7
       200
       [{"id":"ADR-103","title":"Serve the records service over HTTP"},{"id":"ADR-135","title":"Write the skill text once, in words no harness owns"},{"id":"
       [info] Running RecsService.Web with Bandit 1.15.0 at 127.0.0.1:4795 (http)
       [notice] SIGTERM received - shutting down
       "last":"2026-12-17T04:05:08.893023751Z"

   the time before the two log lines aside. The last line is the version of the latest record change of the copy at 6e44841, so that copy is what the service opened; in a clone that keeps its records/store it is that copy's, a later one, and the lines before it are the same.
5. See that nothing else in the repository starts the service, or tells someone to, with the variables that went, for `BR-261: RECS_PLACE names the service's place for one start of it`; from inferences 90 and 107: `git grep -lE 'RECS_(PORT|HOST)' -- ':!docs/trf' ':!rework.org' ':!rework-material'` gives three files, docs/knowledge-base/an-empty-value-in-the-env-of-an-erlang-port-takes-the-variable-out.org, which has a shell echo the name and starts no service, and service/test/recs_service/config_test.exs and start_test.exs, whose tests show that the two change nothing.
6. Stop nothing but what you started, by its exact pid, where a run left it, and delete $P by its name. Then run both suites after the last change, for `BR-241: Work is reported done only on checks run after its last change`, TMPDIR, where you set it, outside any copy of the repository:
   - from service/, `own_network mix test`, about 8 minutes: 829 tests, 0 failures, as after task 4. Where "of two starts at once that both find a records store set aside…" alone fails, a test of a race, run the suite once more;
   - from recs_db/, `own_network mix test`: 395 tests, 0 failures.
   No process and no recs-test-* folder of a test is left.
7. `git status --short` names README.md and $ENTRY alone. Commit the 2 files, each staged by its name, `git show --shortstat` giving 2 files changed, 31 insertions(+), 10 deletions(-), with this message above the attribution lines your session gives you:

       README.md: the service's place, the file that names another and RECS_PLACE; and a knowledge base command starts its service with RECS_PLACE

       BR-258: Every system's service is at one usual place by default
       BR-259: A committed file names another place for a system's service
       BR-261: RECS_PLACE names the service's place for one start of it
       BR-249 §1: Starting the records service loses no record change
