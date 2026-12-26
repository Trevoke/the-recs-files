---
carried-out: caabdbdc5a28628ce800608736b400add203218b
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-binaries, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests, and of a binary, is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T02:29:43.558049585Z/epic-1-story-2-task-6.md
       mkdir -p $P/home $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. A run that takes more than two minutes goes in the background, its output to a file of $P.

1. The test, in service/test/recs_service/binary_test.exs, for `BR-256 §1: However the service ends, nothing it started still holds its records store` and `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own`, "A signal sent to a running binary reaches the VM". `difference 1 | git apply`: the service, once it answers, stops at a SIGTERM and at Ctrl-C, its relate serve with it, and no process that names its HOME is left. No code changes.

       diff --git a/service/test/recs_service/binary_test.exs b/service/test/recs_service/binary_test.exs
       index 8cfbfef..9e03ab3 100644
       --- a/service/test/recs_service/binary_test.exs
       +++ b/service/test/recs_service/binary_test.exs
       @@ -126,4 +126,28 @@ defmodule RecsService.BinaryTest do
              assert Path.wildcard(Path.join(home, ".local/share/the-recs-files/*/partial*")) == [], "SIG#{name} at #{tool} leaves no part"
            end
          end
       +
       +  defp processes_of(home) do
       +    for "/proc/" <> pid = folder <- Path.wildcard("/proc/[0-9]*"),
       +        {:ok, called} <- [File.read(Path.join(folder, "cmdline"))],
       +        String.contains?(called, home),
       +        do: {pid, String.replace(called, "\0", " ")}
       +  end
       +
       +  # BR-256 §1: However the service ends, nothing it started still holds its records store
       +  # ADR-208 §Consequences: Build each binary with mix release, started by a program of our own
       +  test "a SIGTERM, or a Ctrl-C, stops the service that runs, and Relate with it, and leaves no process" do
       +    home = make_folder!("recs-test-home")
       +    env = %{"HOME" => home, "RECS_STORE" => Path.join(make_folder!("recs-test-store-parent"), "store")}
       +
       +    for {name, status} <- [{"TERM", 0}, {"INT", 130}] do
       +      begun = begin_service(env)
       +      assert {:answering, _} = await_started(begun), "the service answers before the SIG#{name}"
       +      assert [_] = relate_serves(env["RECS_STORE"]), "one relate serve runs on its records store"
       +      signal(name, begun.os_pid)
       +
       +      assert {^status, _, ""} = ended!(begun)
       +      assert wait_until(fn -> processes_of(home) == [] end), "SIG#{name} leaves no process, and not #{inspect(processes_of(home))}"
       +    end
       +  end
        end

2. `sh packaging/build-binary.sh $P/out`, then, for `BR-241: Work is reported done only on checks run after its last change`, `(cd service && RECS_SERVICE_BINARY=$P/out/recs-service-linux-amd64 own_network mix test test/recs_service/binary_test.exs)` gives 6 tests, 0 failures.
3. The text, for `ADR-208 §Decision, §Consequences: Build each binary with mix release, started by a program of our own`, `ADR-209 §Decision, §Consequences: Carry Relate inside the service's binary` and `ADR-170 §Context: Write the records service in Elixir`. `difference 3 | git apply` says in README.md how both binaries are built, what recs-service is and how it is stopped.

       diff --git a/README.md b/README.md
       index 8f49980..be6e092 100644
       --- a/README.md
       +++ b/README.md
       @@ -86,11 +86,20 @@ neither, where each holds a record change the other lacks.
          as in `./recs-db --service http://127.0.0.1:4900 proposals`, and the file is
          then not read. `recs-db` does not read `RECS_PLACE`: where the service was
          started with it, give each call `--service`.
       -  `sh packaging/build-binary.sh FOLDER` puts in FOLDER its binary for x86-64
       -  Linux, `recs-db-linux-amd64`, which runs with no Erlang installed: put it on
       -  the PATH as `recs-db`. Its first run unpacks it into a folder under
       -  `~/.local/share/the-recs-files/binaries/`. For now it needs the libraries of
       -  the machine it was built on.
       +
       +`sh packaging/build-binary.sh FOLDER` puts in FOLDER the two binaries for x86-64
       +Linux, `recs-db-linux-amd64` and `recs-service-linux-amd64`, which run with no
       +Erlang installed: put them on the PATH as `recs-db` and `recs-service`. It needs
       +the libraries `mix deps.get` puts in `service/deps`, and Relate 1.2.0 at
       +`.relate/bin/relate`, or where `RECS_RELATE_BIN` names it. The first run of each
       +unpacks it into a folder under `~/.local/share/the-recs-files/binaries/`. For
       +now they need the libraries of the machine they were built on.
       +
       +`recs-service`, run in a git worktree of a system's repository, is that system's
       +records service. It carries Relate, with its license and notices, which are in
       +`packaging/relate/`, and each start puts Relate at
       +`~/.local/share/the-recs-files/bin/relate`, for `relate clone`. A SIGTERM or
       +Ctrl-C stops it.
        
        Start the service from `service/` with the command in `AGENTS.md`, which writes
        what the service says, a refused start's line included, to `recs-service.log`

4. `git status --short` names README.md and service/test/recs_service/binary_test.exs, and nothing else. Delete P, by its name, in a command of its own. Commit the files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service: its binary stopped at a SIGTERM or Ctrl-C leaves no process, and README.md says how it is built, run and stopped (BR-256, ADR-208, ADR-209)
