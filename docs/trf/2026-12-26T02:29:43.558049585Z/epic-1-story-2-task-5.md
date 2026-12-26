---
carried-out: 8b681c7e8548e1315045bbe0678b4be7ab55b356
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-binaries, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests, and of a binary, is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T02:29:43.558049585Z/epic-1-story-2-task-5.md
       mkdir -p $P/home $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. A run that takes more than two minutes goes in the background, its output to a file of $P.

1. The tests of the service's starts, in service/test/recs_service/start_test.exs, run against the binary too, for `UC-249: Start the records service`, `UI-143: The reply the service gives when a start fails`, `IO-185 §1: Exit status and stream of a start that fails`, `BR-256: However the service ends, nothing it started still holds its records store` and `BR-263: A running service that cannot come back ends, and says why`; from inference 340. Build it first, `sh packaging/build-binary.sh $P/out`, and see `(cd service && RECS_SERVICE_BINARY=$P/out/recs-service-linux-amd64 own_network mix test test/recs_service/start_test.exs)` give 66 tests, 9 failures: each is of what the test itself brings, a HOME that is to hold nothing, or a relate of its own that calls programs the PATH does not hold, and none of the service. No code changes.
2. `difference 2 | git apply`: a HOME is looked at without what a binary puts there, a test with a relate of its own has the machine's PATH, and the one with no kill has the binary's.

       diff --git a/service/test/recs_service/start_test.exs b/service/test/recs_service/start_test.exs
       index 5fd2f24..c4966cd 100644
       --- a/service/test/recs_service/start_test.exs
       +++ b/service/test/recs_service/start_test.exs
       @@ -1,7 +1,7 @@
        defmodule RecsService.StartTest do
          use RecsService.RelateCase, async: false
        
       -  alias RecsService.{Service, Start}
       +  alias RecsService.{Service, Start, TestBinary}
        
          @did_not_start "the service did not start: "
        
       @@ -408,7 +408,7 @@ defmodule RecsService.StartTest do
        
            assert File.ls!(folder) == [], "the folder the service was started in is still empty"
            assert held.() == before, "the worktree holds the files and folders it held, and not #{inspect(held.())}"
       -    assert File.ls!(home) == [], "HOME holds nothing, and not #{inspect(File.ls!(home))}"
       +    assert held_in(home) == [], "HOME holds nothing, and not #{inspect(held_in(home))}"
          end
        
          # BR-254 §1: RECS_STORE names another folder for the records store
       @@ -516,7 +516,7 @@ defmodule RecsService.StartTest do
        
              assert line == @did_not_start <> Path.join(checkout, @file_name) <> @no_folder
              assert File.ls!(checkout) == [".git"], "the checkout holds .git alone"
       -      assert File.ls!(home) == [], "HOME holds nothing"
       +      assert held_in(home) == [], "HOME holds nothing"
            end
          end
        
       @@ -537,7 +537,7 @@ defmodule RecsService.StartTest do
              assert assert_refused(run_service(%{"HOME" => home, "RECS_STORE" => nil}, service)) ==
                       @did_not_start <> Path.join(folder, @file_name) <> " does not name a folder: " <> why
        
       -      assert File.ls!(home) == [], "HOME holds nothing"
       +      assert held_in(home) == [], "HOME holds nothing"
            end
          end
        
       @@ -572,7 +572,7 @@ defmodule RecsService.StartTest do
              stop_service(started)
        
              assert reply =~ ~r/\AHTTP\/1\.[01] 200 /, "GET /projections/ADR answers with status 200"
       -      assert File.ls!(home) == [], "HOME holds nothing"
       +      assert held_in(home) == [], "HOME holds nothing"
            end
          end
        
       @@ -916,7 +916,7 @@ defmodule RecsService.StartTest do
            path = make_folder!("recs-test-path")
            for tool <- ~w(sh basename dirname sed), do: File.ln_s!(System.find_executable(tool), Path.join(path, tool))
        
       -    begun = begin_service(%{"PATH" => path})
       +    begun = begin_service(%{"PATH" => if(TestBinary.path(), do: TestBinary.tools(), else: path)})
            assert {:answering, _} = await_started(begun)
            {_, 0} = System.cmd("kill", ["-TERM", Integer.to_string(begun.os_pid)])
        
       diff --git a/service/test/support/relate_case.ex b/service/test/support/relate_case.ex
       index e58c5ad..c43830c 100644
       --- a/service/test/support/relate_case.ex
       +++ b/service/test/support/relate_case.ex
       @@ -52,7 +52,7 @@ defmodule RecsService.RelateCase do
                %{
                  "RECS_STORE" => Path.join(dir, "store"),
                  "RECS_RELATE_BIN" => if(binary, do: nil, else: RecsService.Config.relate_bin()),
       -          "PATH" => if(binary, do: RecsService.TestBinary.tools(), else: System.get_env("PATH")),
       +          "PATH" => if(binary && !env["RECS_RELATE_BIN"], do: RecsService.TestBinary.tools(), else: System.get_env("PATH")),
                  "RECS_PLACE" => "http://127.0.0.1:#{free_port}",
                  "HOME" => Path.join(dir, "home")
                },
       @@ -108,6 +108,17 @@ defmodule RecsService.RelateCase do
            %{port: port, service: service, os_pid: os_pid, http_port: http_port, files: {out, err}}
          end
        
       +  # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
       +  # ADR-209 §Consequences: Carry Relate inside the service's binary
       +  def held_in(home) do
       +    if RecsService.TestBinary.path() do
       +      for put <- ["binaries", "bin"], do: File.rm_rf!(Path.join([home, ".local/share/the-recs-files", put]))
       +      for folder <- [".local/share/the-recs-files", ".local/share", ".local"], do: File.rmdir(Path.join(home, folder))
       +    end
       +
       +    File.ls!(home)
       +  end
       +
          @usual_port 4790
        
          # BR-258: Every system's service is at one usual place by default

3. After the last change, for `BR-241: Work is reported done only on checks run after its last change`: the last command of step 1 gives 66 tests, 0 failures, in about two and a half minutes. `(cd service && own_network mix test)`, from source, gives 849 tests, 0 failures (5 excluded), in about nine minutes: in the background, and looked at no more than each minute.
4. `git status --short` names service/test/recs_service/start_test.exs and service/test/support/relate_case.ex, and nothing else. Delete P, by its name, in a command of its own. Commit the files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service: the tests of its starts run against its binary too (UC-249, UI-143, IO-185)
