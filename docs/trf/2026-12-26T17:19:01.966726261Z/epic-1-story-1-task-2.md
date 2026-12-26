---
carried-out: 2327baed78b71cfed53d02bb2bd4e061f1f135a1
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-check-copy, on the branch trf-2026-12-26-check-copy, all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, nor the record keeper's ~/.config, so every run of tests is in a network of its own, with a scratch HOME and XDG_CONFIG_HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T17:19:01.966726261Z/epic-1-story-1-task-2.md
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY DO_NOT_TRACK RELATE_TELEMETRY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. A run that takes more than two minutes goes in the background, its output to a file of $P.

1. The tests, in recs_db/test/recs_db/cli_test.exs and main_test.exs, for `UI-150: The reply that says whether the copy holds a record change the records store lacks`, `UC-257 §8, §8a, §8b, §8c: Agree to a proposal`, `IO-179: recs-db's answer under --json` and `IO-182 §0, §1, §2: Exit statuses and streams of recs-db`. `difference 1 | git apply`. `(cd recs_db && own_network mix test)` gives 419 tests, 3 failures (11 excluded): the three tests of check copy, as "check was given the wrong arguments."; the two calls made wrongly the difference adds are refused already.

       diff --git a/recs_db/test/recs_db/cli_test.exs b/recs_db/test/recs_db/cli_test.exs
       index 66634c0160ee38cc6abbbc3834441aadee8aa88d..adc03b53eb4f41c1967e195a41bc4257eee4ddde 100644
       --- a/recs_db/test/recs_db/cli_test.exs
       +++ b/recs_db/test/recs_db/cli_test.exs
       @@ -1469,6 +1469,61 @@ defmodule RecsDb.CLITest do
                   "check citations ends 0 with the one line that says so"
          end
        
       +  defp worktree!(files \\ []) do
       +    worktree = RecsDb.TestTmp.path("prêts de livres")
       +    for path <- [".git/" | files], do: File.mkdir_p!(Path.join(worktree, Path.dirname(path)))
       +    for path <- files, do: File.write!(Path.join(worktree, path), "")
       +    File.mkdir_p!(Path.join(worktree, "under"))
       +    worktree
       +  end
       +
       +  # UC-257 §8, §8b, §8c: Agree to a proposal
       +  test "check copy asks the service of the copy at records/store of the worktree, from its root or a folder under it, and says what it finds" do
       +    why = "Failed to clone database: storage error: key must be a string at line 1 column 1"
       +
       +    calls = [
       +      # UI-150: The reply that says whether the copy holds a record change the records store lacks
       +      {%{"copy" => true, "holds" => true}, 1, "The copy at records/store holds a record change the records store lacks."},
       +      # UI-150 §1: The reply that says whether the copy holds a record change the records store lacks
       +      {%{"copy" => true, "holds" => false}, 0, "The copy at records/store holds no record change the records store lacks."},
       +      # UI-150 §2: The reply that says whether the copy holds a record change the records store lacks
       +      {%{"copy" => false}, 0, "There is no copy at records/store."},
       +      # UI-150 §3: The reply that says whether the copy holds a record change the records store lacks
       +      {%{"copy" => true, "cannot_be_read" => why}, 1, "The copy at records/store cannot be read: " <> why}
       +    ]
       +
       +    for {answer, status, said} <- calls, under <- ["", "under"] do
       +      worktree = worktree!(["records/store/manifest.json"])
       +      folder = fn -> Path.join(worktree, under) end
       +      asked = "/checks/copy?" <> URI.encode_query(copy: Path.join(worktree, "records/store"))
       +      service = fake([{{:get, asked}, {200, answer}}])
       +
       +      # IO-182 §0, §1: Exit statuses and streams of recs-db
       +      assert CLI.run(["check", "copy"], service, folder) == {status, said <> "\n"}, "check copy ends #{status} with '#{said}'"
       +      # IO-179: recs-db's answer under --json
       +      assert {^status, json} = CLI.run(["--json", "check", "copy"], service, folder)
       +      # IO-179: recs-db's answer under --json
       +      assert JSON.decode!(json) == answer and json =~ ~r/\A[^\n]*\n\z/, "under --json check copy gives the service's answer on one line"
       +    end
       +  end
       +
       +  # UC-257 §8a: Agree to a proposal
       +  # UI-150 §2: The reply that says whether the copy holds a record change the records store lacks
       +  # IO-179: recs-db's answer under --json
       +  # IO-182 §0: Exit statuses and streams of recs-db
       +  test "check copy says that there is no copy, asking no service, where records/store holds none or the folder is in no worktree" do
       +    outside = Path.dirname(worktree!())
       +    File.mkdir_p!(Path.join(outside, "records/store"))
       +    File.write!(Path.join(outside, "records/store/manifest.json"), "")
       +
       +    for folder <- [worktree!(), worktree!(["records/note"]), worktree!(["records/store"]), worktree!(["records/store/note"]), outside], flags <- [[], ["--json"]] do
       +      assert CLI.run(flags ++ ["check", "copy"], fake([]), fn -> folder end) == {0, "There is no copy at records/store.\n"},
       +             "check copy ends 0 in #{folder}"
       +
       +      refute_received {:request, _, _, _}, "check copy asks no service in #{folder}"
       +    end
       +  end
       +
          test "--json prints the service's answer as it came" do
            {0, out} = CLI.run(["show", "UL-20261015-jvrn", "--json"], fake([]) |> always(200, @term))
            assert JSON.decode!(out) == @term
       @@ -2562,6 +2617,8 @@ defmodule RecsDb.CLITest do
                {["show", "EX-4", "EX-5"], "show was given the wrong arguments.\n"},
                {["proposals", "TRF-14"], "proposals was given the wrong arguments.\n"},
                {["check", "frob"], "check was given the wrong arguments.\n"},
       +        {["check", "copy", "records/store"], "check was given the wrong arguments.\n"},
       +        {["check", "copy", "--as-of", "2026-12-03"], "check was given the wrong arguments.\n"},
                {["retire", "ADR-4"], "retire was given the wrong arguments.\n"},
                {["retire", "ADR-4", "--reason", "No longer holds."], "retire was given the wrong arguments.\n"},
                {["retire", "ADR-4", "--title", "Stop serving over HTTP"], "retire was given the wrong arguments.\n"},
       diff --git a/recs_db/test/recs_db/main_test.exs b/recs_db/test/recs_db/main_test.exs
       index 68db975ed302f2d07fef824003e08a2133e512cb..f8fc5901af888cddf1ef99b1f555ef1abc68b016 100644
       --- a/recs_db/test/recs_db/main_test.exs
       +++ b/recs_db/test/recs_db/main_test.exs
       @@ -484,6 +484,26 @@ defmodule RecsDb.MainTest do
              end
            end
        
       +    # UC-257 §8a, §8b: Agree to a proposal
       +    # UI-150 §2: The reply that says whether the copy holds a record change the records store lacks
       +    # IO-182 §0, §1: Exit statuses and streams of recs-db
       +    test "check copy finds the copy of the worktree it is run in, from the root and from a folder under it, and writes its answer to standard output alone" do
       +      for before <- ["", "mkdir under; cd under; "] do
       +        dir = RecsDb.TestTmp.dir()
       +
       +        assert ended(["check", "copy"], @nowhere, dir, [], before) == {"0\n", "There is no copy at records/store.\n", ""},
       +               "#{before}check copy ends 0 where there is no copy, with no service to ask"
       +
       +        dir = RecsDb.TestTmp.dir()
       +        File.mkdir_p!(Path.join(dir, "records/store"))
       +        File.write!(Path.join(dir, "records/store/manifest.json"), "")
       +        port = serve(JSON.encode!(%{"copy" => true, "holds" => true}))
       +
       +        assert ended(["check", "copy"], port, dir, [], before) == {"1\n", "The copy at records/store holds a record change the records store lacks.\n", ""},
       +               "#{before}check copy ends 1 where the service finds one"
       +      end
       +    end
       +
            test "--service names the place for its own call alone, the file, whatever it holds, left as it was" do
              dir = RecsDb.TestTmp.dir()
              file = Path.join(dir, "docs/records-service.place")

2. The command, for the same records and `UI-126 §3: The reply recs-db gives when it is called wrongly`, whose list of commands gains it. From inferences 426, 430 and 431. `difference 2 | git apply`: copy.ex finds the copy at records/store of the git worktree, which place.ex already finds; main.ex hands cli.ex the folder recs-db is run in, read only where a command asks for it; cli.ex says itself that there is no copy, or asks the service for the answer task 1 gave it. A service that does not know the check answers 404, and the reply is what recs-db gives any such answer; no step changes that.

       diff --git a/recs_db/lib/recs_db/cli.ex b/recs_db/lib/recs_db/cli.ex
       index b8382ed47cf29007b62c47da465647d8c9bb13e3..b6269446700045e4d7bad62459015cb969c30520 100644
       --- a/recs_db/lib/recs_db/cli.ex
       +++ b/recs_db/lib/recs_db/cli.ex
       @@ -34,6 +34,8 @@ defmodule RecsDb.CLI do
            check form FILE     the proposal file propose would send, as a dry run
            check citations [--as-of STAMP]
                                standing records that cite one no longer standing
       +    check copy          whether the copy at records/store holds a record
       +                        change the records store lacks
        
          The service is at --service, else at the place docs/records-service.place holds, else at http://127.0.0.1:4790.
          """
       @@ -73,7 +75,8 @@ defmodule RecsDb.CLI do
            "abandon" => [],
            "retire" => [:reason, :title],
            "check form" => [],
       -    "check citations" => [:as_of]
       +    "check citations" => [:as_of],
       +    "check copy" => []
          }
          @commands for {command, _} <- @options, do: hd(String.split(command))
        
       @@ -83,9 +86,12 @@ defmodule RecsDb.CLI do
          @option_types [as_of: :string, all: :count, proposed: :count, dry_run: :count, limit: :integer, reason: :string, title: :string, json: :count, service: :string, file: :string]
          @option_names for {option, _} <- @option_types, do: "--" <> String.replace(Atom.to_string(option), "_", "-")
        
       +  # UI-150 §2: The reply that says whether the copy holds a record change the records store lacks
       +  @no_copy "There is no copy at records/store."
       +
          def usage, do: @usage
        
       -  def run(argv, http) do
       +  def run(argv, http, folder \\ &File.cwd!/0) do
            {flags, args, invalid} = OptionParser.parse(argv, strict: @option_types)
            unread = Enum.find(invalid, fn {option, _} -> option not in @option_names end)
        
       @@ -95,7 +101,7 @@ defmodule RecsDb.CLI do
              unread -> {2, "#{elem(unread, 0)} is no option recs-db reads.\n" <> @usage}
              invalid != [] or not takes?(args, Keyword.keys(flags)) or not json_holds?(args, Keyword.values(Keyword.delete(flags, :service))) -> called_wrongly(args)
              not of_their_kind?(args, flags) -> called_wrongly(args)
       -      true -> command(args, Map.new(flags, &given/1), answering(args, http))
       +      true -> command(args, flags |> Map.new(&given/1) |> Map.put(:folder, folder), answering(args, http))
            end
          end
        
       @@ -325,6 +331,21 @@ defmodule RecsDb.CLI do
            end
          end
        
       +  # UC-257 §8, §8a: Agree to a proposal
       +  # UI-150 §2: The reply that says whether the copy holds a record change the records store lacks
       +  # IO-179: recs-db's answer under --json
       +  # IO-182 §0, §1: Exit statuses and streams of recs-db
       +  defp command(["check", "copy"], f, http) do
       +    with copy when copy != nil <- RecsDb.Copy.find(f.folder.()),
       +         {:ok, 200, answer} <- http.(:get, path("/checks/copy", [{"copy", copy}]), nil) do
       +      {status, said} = copy_checked(answer)
       +      {status, if(is_map_key(f, :json), do: JSON.encode!(answer), else: said) <> "\n"}
       +    else
       +      nil -> {0, @no_copy <> "\n"}
       +      other -> failed(other, f)
       +    end
       +  end
       +
          # UC-219 §3: Bring the reification up to the standing records
          defp command(["since", version], f, http) do
            q = [{"since", version}] ++ if(f[:as_of], do: [{"as_of", f[:as_of]}], else: [])
       @@ -347,6 +368,13 @@ defmodule RecsDb.CLI do
        
          defp command(args, _f, _http), do: called_wrongly(args)
        
       +  # UI-150 §1, §2, §3: The reply that says whether the copy holds a record change the records store lacks
       +  # IO-182 §0, §1: Exit statuses and streams of recs-db
       +  defp copy_checked(%{"copy" => false}), do: {0, @no_copy}
       +  defp copy_checked(%{"cannot_be_read" => why}), do: {1, "The copy at records/store cannot be read: #{why}"}
       +  defp copy_checked(%{"holds" => true}), do: {1, "The copy at records/store holds a record change the records store lacks."}
       +  defp copy_checked(%{"holds" => false}), do: {0, "The copy at records/store holds no record change the records store lacks."}
       +
          # UI-126 §1, §3, §7: The reply recs-db gives when it is called wrongly
          # IO-182 §2: Exit statuses and streams of recs-db
          defp called_wrongly([cmd | _]) when cmd in @commands, do: {2, "#{cmd} was given the wrong arguments.\n" <> @usage}
       diff --git a/recs_db/lib/recs_db/copy.ex b/recs_db/lib/recs_db/copy.ex
       new file mode 100644
       index 0000000000000000000000000000000000000000..611b68dcdb39641068b07c003509742daa3156a8
       --- /dev/null
       +++ b/recs_db/lib/recs_db/copy.ex
       @@ -0,0 +1,13 @@
       +defmodule RecsDb.Copy do
       +  # UC-257 §8, §8a: Agree to a proposal
       +  # UI-150 §2: The reply that says whether the copy holds a record change the records store lacks
       +  def find(folder) do
       +    worktree = RecsDb.Place.worktree(folder)
       +    copy = worktree && Path.join(worktree, "records/store")
       +
       +    case copy && File.stat(Path.join(copy, "manifest.json")) do
       +      {:error, cause} when cause in [:enoent, :enotdir] -> nil
       +      _ -> copy
       +    end
       +  end
       +end
       diff --git a/recs_db/lib/recs_db/main.ex b/recs_db/lib/recs_db/main.ex
       index 246c2f3e959b2e32ae2e517c64d5004749de4f5b..5d51b6c09b98c9e2319dff49e16ca85a6c09f0c3 100644
       --- a/recs_db/lib/recs_db/main.ex
       +++ b/recs_db/lib/recs_db/main.ex
       @@ -14,7 +14,7 @@ defmodule RecsDb.Main do
          # IO-182 §0, §1, §2, §3: Exit statuses and streams of recs-db
          def main(argv) do
            {service, argv} = argv |> Enum.map(&as_given/1) |> service()
       -    {code, out} = RecsDb.CLI.run(argv, &ask(service, &1, &2, &3))
       +    {code, out} = RecsDb.CLI.run(argv, &ask(service, &1, &2, &3), &folder/0)
            write(if(code in [0, 1], do: :stdio, else: :stderr), out)
            System.halt(code)
          end
       diff --git a/recs_db/lib/recs_db/place.ex b/recs_db/lib/recs_db/place.ex
       index 6795cf6c1496d3e4fa3ef9a3bb57759f7a456081..43f5d5a029973cc8fafd0317da072253779fbc7e 100644
       --- a/recs_db/lib/recs_db/place.ex
       +++ b/recs_db/lib/recs_db/place.ex
       @@ -27,7 +27,7 @@ defmodule RecsDb.Place do
          def named(""), do: {:error, "--service does not name a place: it is empty"}
          def named(place), do: if(place?(place), do: {:ok, place}, else: {:error, "--service does not name a place: " <> place})
        
       -  defp worktree(folder) do
       +  def worktree(folder) do
            cond do
              File.exists?(Path.join(folder, ".git")) -> folder
              Path.dirname(folder) == folder -> nil

3. For `BR-241: Work is reported done only on checks run after its last change`: `(cd recs_db && own_network mix test)` gives 419 tests, 0 failures (11 excluded).
4. The command on this repository's own copy, for `UC-257 §8, §8a: Agree to a proposal`, against a service of this worktree on a records store in P. `(cd recs_db && mix escript.build)`, then put the lines below in $P/try.sh and run `W=$PWD P=$P own_network bash $P/try.sh`. It says that the copy holds no record change the records store lacks, "status 0", then that there is no copy, "status 0", and no line of `git status`, but for the files of this task. The service it stops is the one it started.

       cd "$W/service"
       RECS_STORE=$P/store RECS_PLACE=http://127.0.0.1:4900 mix run --no-halt </dev/null >$P/out/service.log 2>&1 & service=$!
       for i in $(seq 300); do grep -q 'Running RecsService.Web' $P/out/service.log && break; sleep 0.2; done
       cd "$W/docs" && ../recs_db/recs-db --service http://127.0.0.1:4900 check copy; echo "status $?"
       mkdir -p $P/none/.git && cd $P/none && "$W"/recs_db/recs-db --service http://127.0.0.1:4900 check copy; echo "status $?"
       kill -TERM $service; wait $service
       cd "$W" && git status --short

5. `git status --short` names recs_db/lib/recs_db/cli.ex, copy.ex, main.ex and place.ex and recs_db/test/recs_db/cli_test.exs and main_test.exs, and nothing else. Delete P, by its name, in a command of its own. Commit the six files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       recs-db: check copy says whether the copy at records/store holds a record change the records store lacks (UI-150, UC-257)
