---
carried-out: 15fc68b0b47a292ed40a64328feba6f8a6c68ed7
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-check-copy, on the branch trf-2026-12-26-check-copy, all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, nor the record keeper's ~/.config, so every run of tests is in a network of its own, with a scratch HOME and XDG_CONFIG_HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T18:17:53.296185084Z/epic-1-story-2-task-1.md
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY DO_NOT_TRACK RELATE_TELEMETRY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

The whole suite of service/ is run in three parts at once, each with a network, a HOME, a TMPDIR and a _build of its own; between them they leave out no test, as the longest file is run by its tests' lines, half and half:

       part() { mkdir -p $P/$1/home/.config $P/$1/tmp && cp -a service/_build $P/$1/_build && (cd service && export HOME=$P/$1/home XDG_CONFIG_HOME=$P/$1/home/.config TMPDIR=$P/$1/tmp MIX_BUILD_ROOT=$P/$1/_build && shift && own_network mix test "$@") >$P/out/$1.txt 2>&1; }
       whole_suite() {
         longest=test/recs_service/start_copy_test.exs
         lines() { grep -nE '^ +test "' service/$longest | cut -d: -f1 | awk -v half=$1 'NR % 2 == half { printf ":%s", $0 }'; }
         part one $longest$(lines 0) & part two $longest$(lines 1) &
         part three $(cd service && find test -name '*_test.exs' | grep -vxF $longest | sort) & wait
         tail -qn 1 $P/out/one.txt $P/out/two.txt $P/out/three.txt
         tail -qn 1 $P/out/one.txt $P/out/two.txt $P/out/three.txt | awk '{ t += $1; f += $3 } END { print t " tests in all, " f " failures" }'
       }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. A run that takes more than two minutes goes in the background, its output to a file of $P.

1. The citations, for `UC-259: Agree to a proposal` and `UI-151: The reply recs-db gives when the service cannot be reached or fails`, in the comments of recs_db/ and service/ and in README.md, for `ADR-182 §Consequences: A comment in code or a test is a citation and nothing else`; each keeps its sections, which say the same in the record that stands, but that UC-259 §6a goes on at 8, which no code cites it for. `count` gives 32 of UC-246, 13 of UC-257 and 18 of UI-146 before; move them, and it gives nothing:

       count() { git grep -hoE 'UC-246|UC-257|UI-146' -- README.md recs_db service | sort | uniq -c; }
       count
       git grep -lE 'UC-246|UC-257|UI-146' -- README.md recs_db service | xargs sed -i -E 's/UC-(246|257)(( §[^:]*)?: Agree to a proposal)/UC-259\2/; s/UI-146(( §[^:]*)?: The reply recs-db gives when the service cannot be reached or fails)/UI-151\1/'
       count

   `git diff --stat | tail -1` gives 20 files changed, 63 insertions(+), 63 deletions(-), and `git diff -U0 | grep -E '^[+-] ' | grep -vE '^[+-] *(#|`)'` prints nothing: no line but a comment, and one of README.md, changes.
2. For `BR-241: Work is reported done only on checks run after its last change`: `(cd recs_db && own_network mix test)` gives 421 tests, 0 failures (11 excluded), in under a minute, and `whole_suite` "858 tests in all, 0 failures", in three to six minutes. A test that depends on timing and fails there is run alone once before it is called a failure.
3. `git status --short` names the 20 files of step 1 and nothing else in README.md, recs_db/ or service/. Delete P, by its name, in a command of its own. Commit them from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service, recs-db, README: agreeing to a proposal, and a service that fails, are cited by the records that stand (UC-259, UI-151)
