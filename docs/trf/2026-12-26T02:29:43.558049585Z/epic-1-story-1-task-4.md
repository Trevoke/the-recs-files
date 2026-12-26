---
carried-out: 9cc67f662b3e7a78253b6c8a55f04669031470a7
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-26-binaries, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests, and of a binary, is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service. The commands are

       plan=docs/trf/2026-12-26T02:29:43.558049585Z/epic-1-story-1-task-4.md
       mkdir -p $P/home $P/tmp $P/out
       elixir=$(cd recs_db && asdf where elixir) erlang=$(cd recs_db && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there.

1. The tests, in recs_db/test/recs_db/main_test.exs, for `IO-182 §0, §1, §2, §3: Exit statuses and streams of recs-db`, `UI-126: The reply recs-db gives when it is called wrongly`, `UI-146: The reply recs-db gives when the service cannot be reached or fails` and `ADR-208 §Consequences: Build each binary with mix release, started by a program of our own`. `difference 1 | git apply`: where RECS_DB_BINARY names a binary, each test runs it, with no Erlang on its PATH, and otherwise the modules of recs_db/, as before. No code changes. A binary writes no warning of Elixir's under LC_ALL=C, as it reads names as UTF-8. The guard that keeps a test from port 4790 looks before the binary is run.

       diff --git a/recs_db/test/recs_db/main_test.exs b/recs_db/test/recs_db/main_test.exs
       index bef556b..a53f49f 100644
       --- a/recs_db/test/recs_db/main_test.exs
       +++ b/recs_db/test/recs_db/main_test.exs
       @@ -73,11 +73,9 @@ defmodule RecsDb.MainTest do
        
            errors = Path.join(dir, "stderr")
            status = Path.join(dir, "status")
       -    ebin = Mix.Project.compile_path()
       -    given = "[#{Enum.map_join(argv, ", ", &~s("#{&1}"))}]"
       -    elixir = ~s[elixir -pa "#{ebin}" -e '{:ok, _} = Application.ensure_all_started(:recs_db)' -e 'argv = #{given}; #{@guard}' -e 'RecsDb.Main.main(#{given})' 2>"#{errors}"; echo $? >"#{status}"]
       +    command = if binary = RecsDb.TestBinary.path(), do: binary(binary, argv, dir), else: elixir(argv)
        
       -    System.cmd("sh", ["-c", String.replace(shell, "ELIXIR", elixir)], cd: dir, env: env)
       +    System.cmd("sh", ["-c", String.replace(shell, "ELIXIR", ~s[#{command} 2>"#{errors}"; echo $? >"#{status}"])], cd: dir, env: env)
        
            ended = File.read!(status)
        
       @@ -87,6 +85,18 @@ defmodule RecsDb.MainTest do
            {File.read!(errors), ended}
          end
        
       +  defp elixir(argv) do
       +    given = "[#{Enum.map_join(argv, ", ", &~s("#{&1}"))}]"
       +    ~s[elixir -pa "#{Mix.Project.compile_path()}" -e '{:ok, _} = Application.ensure_all_started(:recs_db)' -e 'argv = #{given}; #{@guard}' -e 'RecsDb.Main.main(#{given})']
       +  end
       +
       +  # ADR-208 §Decision: Build each binary with mix release, started by a program of our own
       +  defp binary(binary, argv, dir) do
       +    # BR-258: Every system's service is at one usual place by default
       +    refute Enum.any?([inspect(RecsDb.Place.place(dir)) | argv], &String.contains?(&1, ":4790")), "no place the binary is given, or finds, is the usual one"
       +    Enum.map_join(["env", "PATH=" <> RecsDb.TestBinary.tools(), "HOME=" <> RecsDb.TestBinary.home(), binary | argv], " ", &"'#{&1}'")
       +  end
       +
          test "an output closed early ends recs-db quietly, the read having succeeded" do
            assert run("(ELIXIR) | head -c1 >/dev/null") == {"", "0\n"}
          end
       @@ -672,6 +682,10 @@ defmodule RecsDb.MainTest do
            @lc_all_c [{"LC_ALL", "C"}]
        
            defp warned do
       +      if RecsDb.TestBinary.path(), do: "", else: elixirs_warning()
       +    end
       +
       +    defp elixirs_warning do
              {warned, 0} = System.cmd("elixir", ["-e", ":ok"], env: @lc_all_c, stderr_to_stdout: true)
              warned
            end

2. `(cd recs_db && RECS_DB_BINARY=/usr/bin/false own_network mix test test/recs_db/main_test.exs)` fails, in 40 or more of its 41 tests: they run the file they are told of.
3. `sh packaging/build-binary.sh $P/out`, then `(cd recs_db && RECS_DB_BINARY=$P/out/recs-db-linux-amd64 own_network mix test test/recs_db/main_test.exs test/recs_db/binary_test.exs)` gives 47 tests, 0 failures.
4. The text, for `ADR-170 §Context: Write the records service in Elixir` and `IO-193 §program, §platform: The files of a release of the recs files`. `difference 4 | git apply` says in README.md how the file is built and what its first run leaves.

       diff --git a/README.md b/README.md
       index cded940..8f49980 100644
       --- a/README.md
       +++ b/README.md
       @@ -86,6 +86,11 @@ neither, where each holds a record change the other lacks.
          as in `./recs-db --service http://127.0.0.1:4900 proposals`, and the file is
          then not read. `recs-db` does not read `RECS_PLACE`: where the service was
          started with it, give each call `--service`.
       +  `sh packaging/build-binary.sh FOLDER` puts in FOLDER its binary for x86-64
       +  Linux, `recs-db-linux-amd64`, which runs with no Erlang installed: put it on
       +  the PATH as `recs-db`. Its first run unpacks it into a folder under
       +  `~/.local/share/the-recs-files/binaries/`. For now it needs the libraries of
       +  the machine it was built on.
        
        Start the service from `service/` with the command in `AGENTS.md`, which writes
        what the service says, a refused start's line included, to `recs-service.log`

5. Run the suite after the last change, for `BR-241: Work is reported done only on checks run after its last change`: `(cd recs_db && own_network mix test)` gives 416 tests, 0 failures (6 excluded), with no warning.
6. `git status --short` names the two files of steps 1 and 4, and nothing else. Delete P, by its name, in a command of its own. Commit the files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       recs-db: its tests run against the file that runs it with no Erlang, and README.md says how it is built (ADR-208, IO-182)
