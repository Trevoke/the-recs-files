---
carried-out: e034996030648ffbb96de9a968ad3a21ef03ecd0
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-one-service, on the branch trf-2026-12-26-one-service, all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, nor the record keeper's ~/.config, so every run of tests is in a network of its own, with a scratch HOME and XDG_CONFIG_HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. Leave RECS_STORE unset, as the commands do. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T22:22:00.326262340Z/epic-1-story-1-task-4.md
       mkdir -p $P/home/.config $P/tmp $P/out
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY DO_NOT_TRACK RELATE_TELEMETRY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       step() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan; }
       difference() { step $1 | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there; and `(cd recs_db && own_network mix test)` gives 421 tests, 0 failures (11 excluded), in under a minute. Of service/ this task takes only the versions of its tools.

Where the folder at records/store has lost its manifest.json, `recs-db check copy` says "There is no copy at records/store." and asks no service, as it looks for manifest.json alone. The service has it right: a start says why it cannot read such a copy, and so would its answer to check copy, if it were asked. So recs-db goes by what the service goes by for a copy: a manifest.json, or anything but Relate's lock and writer files in nodes/, relationships/ or wal/, or a folder no one may look into. A folder with none of these, or with other files alone, is still no copy, as is a file at records/store. Nothing of service/ changes, and no record.

1. The tests, for `UI-150 §2, §3: The reply that says whether the copy holds a record change the records store lacks`, `UC-262 §8a, §8c: Agree to a proposal` and `IO-182 §1: Exit statuses and streams of recs-db`. `difference 1 | git apply`. `(cd recs_db && own_network mix test)` gives 422 tests, 1 failure (11 excluded): that of the copy that has lost its manifest.json. That lock files alone are no copy passes already.

       diff --git a/recs_db/test/recs_db/cli_test.exs b/recs_db/test/recs_db/cli_test.exs
       index 22bf7941ac003c7a948a131a4f2d1d397acf2df7..47a09688bca7ff6b8e0b22cc1083580329cfeb4d 100644
       --- a/recs_db/test/recs_db/cli_test.exs
       +++ b/recs_db/test/recs_db/cli_test.exs
       @@ -1507,6 +1507,21 @@ defmodule RecsDb.CLITest do
            end
          end
        
       +  # UC-262 §8c: Agree to a proposal
       +  # UI-150 §3: The reply that says whether the copy holds a record change the records store lacks
       +  # IO-182 §1: Exit statuses and streams of recs-db
       +  test "check copy asks the service of a copy that has lost its manifest.json, and says why it cannot be read" do
       +    for left <- ["nodes/0-262144-left.parquet", "relationships/0-262144-left.parquet", "wal/00000001.log"], under <- ["", "under"] do
       +      worktree = worktree!(["records/store/" <> left])
       +      copy = Path.join(worktree, "records/store")
       +      why = copy <> " holds data files that no manifest.json names"
       +      service = fake([{{:get, "/checks/copy?" <> URI.encode_query(copy: copy)}, {200, %{"copy" => true, "cannot_be_read" => why}}}])
       +
       +      assert CLI.run(["check", "copy"], service, fn -> Path.join(worktree, under) end) == {1, "The copy at records/store cannot be read: #{why}\n"},
       +             "check copy ends 1 where #{left} is there"
       +    end
       +  end
       +
          # UC-259 §8a: Agree to a proposal
          # UI-150 §2: The reply that says whether the copy holds a record change the records store lacks
          # IO-179: recs-db's answer under --json
       @@ -1516,7 +1531,9 @@ defmodule RecsDb.CLITest do
            File.mkdir_p!(Path.join(outside, "records/store"))
            File.write!(Path.join(outside, "records/store/manifest.json"), "")
        
       -    for folder <- [worktree!(), worktree!(["records/note"]), worktree!(["records/store"]), worktree!(["records/store/note"]), outside], flags <- [[], ["--json"]] do
       +    lock_files = for name <- [".cypherlite.lock", ".cypherlite.writer", "wal/.cypherlite.lock", "wal/.cypherlite.writer"], do: "records/store/" <> name
       +
       +    for folder <- [worktree!(), worktree!(["records/note"]), worktree!(["records/store"]), worktree!(["records/store/note"]), worktree!(lock_files), outside], flags <- [[], ["--json"]] do
              assert CLI.run(flags ++ ["check", "copy"], fake([]), fn -> folder end) == {0, "There is no copy at records/store.\n"},
                     "check copy ends 0 in #{folder}"
        

2. What counts as a copy, for the same records. `difference 2 | git apply`. The command of step 1 gives 422 tests, 0 failures (11 excluded).

       diff --git a/recs_db/lib/recs_db/copy.ex b/recs_db/lib/recs_db/copy.ex
       index dfd898a3def0d86c4f996890f0023d72a6cdc182..bf41dcbae4cd2c6f16a39b4f26a03fd10e1f9af7 100644
       --- a/recs_db/lib/recs_db/copy.ex
       +++ b/recs_db/lib/recs_db/copy.ex
       @@ -1,13 +1,20 @@
        defmodule RecsDb.Copy do
       -  # UC-259 §8, §8a: Agree to a proposal
       -  # UI-150 §2: The reply that says whether the copy holds a record change the records store lacks
       +  # UC-262 §8, §8a, §8c: Agree to a proposal
       +  # UI-150 §2, §3: The reply that says whether the copy holds a record change the records store lacks
          def find(folder) do
            worktree = RecsDb.Place.worktree(folder)
            copy = worktree && Path.join(worktree, "records/store")
       +    if copy && holds?(copy, &copy?(copy, &1)), do: copy
       +  end
       +
       +  defp copy?(copy, names), do: "manifest.json" in names or Enum.any?(["nodes", "relationships", "wal"], &holds_data?(Path.join(copy, &1)))
       +
       +  defp holds_data?(folder), do: holds?(folder, &(&1 -- [".cypherlite.lock", ".cypherlite.writer"] != []))
        
       -    case copy && File.stat(Path.join(copy, "manifest.json")) do
       -      {:error, cause} when cause in [:enoent, :enotdir] -> nil
       -      _ -> copy
       +  defp holds?(folder, asked) do
       +    case File.ls(folder) do
       +      {:ok, names} -> asked.(names)
       +      {:error, cause} -> cause not in [:enoent, :enotdir]
            end
          end
        end

3. For `BR-241: Work is reported done only on checks run after its last change`: `(cd recs_db && own_network mix compile --force --warnings-as-errors)` ends 0, after the last run of step 2 with nothing changed since. The suite of service/ is not run, as nothing it reads has changed.
4. `git status --short` names recs_db/lib/recs_db/copy.ex and recs_db/test/recs_db/cli_test.exs, and nothing else. Delete P, by its name, in a command of its own. Commit the two files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       recs-db: check copy says of a copy that has lost its manifest.json that it cannot be read (UI-150, UC-262)

   Then put the revision of that commit in place of false in this plan's front matter, and commit the plan by its name.
