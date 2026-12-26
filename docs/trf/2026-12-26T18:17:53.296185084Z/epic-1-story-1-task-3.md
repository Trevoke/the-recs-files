---
carried-out: 9acc7cd9d05f7ee658c6931cb9abf988ffcf685a
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-check-copy, on the branch trf-2026-12-26-check-copy, all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, nor the record keeper's ~/.config, so every run of tests is in a network of its own, with a scratch HOME and XDG_CONFIG_HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T18:17:53.296185084Z/epic-1-story-1-task-3.md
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

1. The test, in service/test/recs_service/check_copy_test.exs, for `UI-151: The reply recs-db gives when the service cannot be reached or fails`, `IO-182 §3: Exit statuses and streams of recs-db` and `UI-150 §3: The reply that says whether the copy holds a record change the records store lacks`: the records store's relate serve is stopped with SIGSTOP, and the check is to fail with status 500. With it, the citation of `BR-249 §2: Starting the records service loses no record change` above the first test loses its §4, as no case there lacks a copy, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. `difference 1 | git apply`. `(cd service && own_network mix test test/recs_service/check_copy_test.exs)` gives 8 tests, 1 failure, in some half a minute: "the check fails with status 500, and does not answer {200, …", the answer holding cannot_be_read.

       diff --git a/service/test/recs_service/check_copy_test.exs b/service/test/recs_service/check_copy_test.exs
       index c89b00d7ecdcb74e9a75fa04d619be1320adc3ae..4b3427c440fb0b0e0eea0d419bdb381d9cc42481 100644
       --- a/service/test/recs_service/check_copy_test.exs
       +++ b/service/test/recs_service/check_copy_test.exs
       @@ -59,7 +59,7 @@ defmodule RecsService.CheckCopyTest do
        
          # UC-257 §8: Agree to a proposal
          # UI-150 §1: The reply that says whether the copy holds a record change the records store lacks
       -  # BR-249 §2, §4: Starting the records service loses no record change
       +  # BR-249 §2: Starting the records service loses no record change
          test "a copy of the records store holds no record change it lacks, as made and once the records store has gone on, and one that holds no record change neither", ctx do
            empty = copy_of!(ctx.store)
            late_book_fined!(ctx.writer, %{"title" => "A late book is fined"})
       @@ -134,6 +134,26 @@ defmodule RecsService.CheckCopyTest do
            assert File.ls!(Path.dirname(ctx.store)) == ["store"], "nothing is left beside the records store"
          end
        
       +  # UI-151: The reply recs-db gives when the service cannot be reached or fails
       +  # IO-182 §3: Exit statuses and streams of recs-db
       +  # UI-150 §3: The reply that says whether the copy holds a record change the records store lacks
       +  @tag :capture_log
       +  test "where the records store does not answer the check fails as any other read does, and does not say that the copy cannot be read", ctx do
       +    late_book_fined!(ctx.writer, %{"title" => "A late book is fined"})
       +    copy = copy_of!(ctx.store)
       +    {_, 0} = System.cmd("kill", ["-STOP" | relate_serves(ctx.store)])
       +
       +    failed =
       +      try do
       +        checked(ctx, copy)
       +      rescue
       +        error -> Plug.Exception.status(error)
       +      end
       +
       +    assert failed == 500, "the check fails with status 500, and does not answer #{inspect(failed)}"
       +    assert File.ls!(Path.dirname(ctx.store)) == ["store"], "nothing is left beside the records store"
       +  end
       +
          test "a check that names no copy is refused", ctx do
            for query <- ["", "?copy="], do: assert({400, %{"error" => "check copy needs copy"}} = check(ctx, query))
          end

2. The check, for the same records. From inference 433. `difference 2 | git apply`: what the queries on the records store raise is raised again as StoreFailed, with the same message, and the check raises it on, so that the request ends in a 500 as any other read does; what fails of the copy or its clone is said as before. A start gives the same words as before, as its own rescue takes the message. The command of step 1 gives 8 tests, 0 failures.

       diff --git a/service/lib/recs_service/copy.ex b/service/lib/recs_service/copy.ex
       index f4d273d5560a2122ef0d7d7ff4a348b78c49c3db..69df149117da60a894a24f1745d34c5babdcd70b 100644
       --- a/service/lib/recs_service/copy.ex
       +++ b/service/lib/recs_service/copy.ex
       @@ -1,4 +1,8 @@
        defmodule RecsService.Copy do
       +  defmodule StoreFailed do
       +    defexception [:message]
       +  end
       +
          alias RecsService.{Config, Relate, RelateProcess, Stamp, Start, StoreCheck}
        
          @latest "MATCH (k:Clock {id: 'recs'}) WHERE k.last > datetime('1970-01-01T00:00:00Z') RETURN toString(k.last) AS last"
       @@ -36,6 +40,9 @@ defmodule RecsService.Copy do
              end
            end
          rescue
       +    # UI-151: The reply recs-db gives when the service cannot be reached or fails
       +    error in StoreFailed -> reraise error, __STACKTRACE__
       +    # UI-150 §3: The reply that says whether the copy holds a record change the records store lacks
            error -> cannot_be_read(copy, error)
          end
        
       @@ -294,17 +301,23 @@ defmodule RecsService.Copy do
        
          defp outcome(held, cloned, store, copy, clock) do
            copy_latest = latest(cloned)
       -    store_latest = latest(held)
       +    store_latest = of_store(fn -> latest(held) end)
        
            cond do
              copy_latest == nil -> :ignore
       -      holds?(held, copy_latest) -> :ignore
       +      of_store(fn -> holds?(held, copy_latest) end) -> :ignore
              store_latest == nil and unnamed_files(folder_of(store)) != [] -> raise_unnamed(store)
              store_latest == nil or holds?(cloned, store_latest) -> check_clone!(cloned, copy, version_of_copy(copy, clock))
              true -> {:error, {:each_lacks, store, copy}}
            end
          end
        
       +  defp of_store(ask) do
       +    ask.()
       +  rescue
       +    error in RuntimeError -> reraise StoreFailed, [message: error.message], __STACKTRACE__
       +  end
       +
          defp version_of_copy(copy, clock) do
            case clock do
              {:refused, line} -> raise ArgumentError, RelateProcess.named(copy, line)

3. For `BR-241: Work is reported done only on checks run after its last change`: `whole_suite` gives "858 tests in all, 0 failures", in three to six minutes; it holds the files that bear most on the change, check_copy_test.exs, copy_test.exs, start_copy_test.exs and start_test.exs, so they need no run of their own. A test that depends on timing and fails there is run alone once before it is called a failure.
4. `git status --short` names service/lib/recs_service/copy.ex and service/test/recs_service/check_copy_test.exs, and nothing else in service/. Delete P, by its name, in a command of its own. Commit the two files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service: a check of the copy fails where the records store does not answer, and does not say that the copy cannot be read (UI-151, UI-150)
