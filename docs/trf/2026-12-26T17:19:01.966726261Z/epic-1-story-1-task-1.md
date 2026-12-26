---
carried-out: 1c74856cb975dae43616dc9d348a90a46d92b121
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-check-copy, on the branch trf-2026-12-26-check-copy, all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, nor the record keeper's ~/.config, so every run of tests is in a network of its own, with a scratch HOME and XDG_CONFIG_HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T17:19:01.966726261Z/epic-1-story-1-task-1.md
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY DO_NOT_TRACK RELATE_TELEMETRY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       difference() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. A run that takes more than two minutes goes in the background, its output to a file of $P.

1. The tests, in service/test/recs_service/check_copy_test.exs, for `UC-257 §8, §8a, §8b, §8b1, §8c, §8c1: Agree to a proposal`, `UI-150 §1, §2, §3: The reply that says whether the copy holds a record change the records store lacks` and `BR-249 §1, §2, §3, §4: Starting the records service loses no record change`. `difference 1 | git apply`. `(cd service && own_network mix test test/recs_service/check_copy_test.exs)` gives 7 tests, 7 failures: the service answers each check with 404, "nothing at /checks/copy".

       diff --git a/service/test/recs_service/check_copy_test.exs b/service/test/recs_service/check_copy_test.exs
       new file mode 100644
       index 0000000000000000000000000000000000000000..c89b00d7ecdcb74e9a75fa04d619be1320adc3ae
       --- /dev/null
       +++ b/service/test/recs_service/check_copy_test.exs
       @@ -0,0 +1,158 @@
       +defmodule RecsService.CheckCopyTest do
       +  use RecsService.RelateCase, async: false
       +
       +  import Plug.Test
       +
       +  alias RecsService.{Config, RelateProcess, Web, Writer}
       +
       +  @lock_files [".cypherlite.lock", "wal/.cypherlite.lock"]
       +  @held_files @lock_files ++ [".cypherlite.writer", "wal/.cypherlite.writer"]
       +
       +  @holds_one %{"copy" => true, "holds" => true}
       +  @holds_none %{"copy" => true, "holds" => false}
       +
       +  # ADR-203 §Decision: Copy the records store with relate clone while the service runs
       +  # docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org: A committed copy of records/store opens only once its lock files name each directory's role
       +  defp copy_of!(store) do
       +    copy = Path.join(make_folder!("recs-test-check-copy"), "records/store")
       +    File.mkdir_p!(Path.dirname(copy))
       +    {_, 0} = System.cmd(Config.relate_bin(), ["clone", store, copy], stderr_to_stdout: true)
       +    for file <- @held_files, do: File.rm(Path.join(copy, file))
       +    copy
       +  end
       +
       +  defp write_into!(copy, title) do
       +    {:ok, _} =
       +      RelateProcess.with_store(copy, fn conn ->
       +        {:ok, writer} = Writer.start_link(conn: conn, name: nil)
       +
       +        try do
       +          late_book_fined!(writer, %{"title" => title})
       +        after
       +          GenServer.stop(writer)
       +        end
       +      end)
       +
       +    for file <- @held_files, do: File.rm(Path.join(copy, file))
       +    copy
       +  end
       +
       +  defp ahead_of!(store, title), do: store |> copy_of!() |> open!() |> write_into!(title)
       +
       +  # docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org: A committed copy of records/store opens only once its lock files name each directory's role
       +  defp open!(copy) do
       +    File.write!(Path.join(copy, ".cypherlite.lock"), "CYPHERLITE-LOCK-v1 root\n")
       +    File.write!(Path.join(copy, "wal/.cypherlite.lock"), "CYPHERLITE-LOCK-v1 wal\n")
       +    copy
       +  end
       +
       +  defp bytes(folder) do
       +    for path <- Path.wildcard(Path.join(folder, "**"), match_dot: true), not File.dir?(path), into: %{}, do: {Path.relative_to(path, folder), File.read!(path)}
       +  end
       +
       +  defp check(ctx, query) do
       +    conn = Web.call(conn(:get, "/checks/copy" <> query), Web.init(writer: ctx.writer, relate: ctx.conn, store: ctx.store))
       +    {conn.status, JSON.decode!(conn.resp_body)}
       +  end
       +
       +  defp checked(ctx, copy), do: check(ctx, "?" <> URI.encode_query(copy: copy))
       +
       +  # UC-257 §8: Agree to a proposal
       +  # UI-150 §1: The reply that says whether the copy holds a record change the records store lacks
       +  # BR-249 §2, §4: Starting the records service loses no record change
       +  test "a copy of the records store holds no record change it lacks, as made and once the records store has gone on, and one that holds no record change neither", ctx do
       +    empty = copy_of!(ctx.store)
       +    late_book_fined!(ctx.writer, %{"title" => "A late book is fined"})
       +    copy = copy_of!(ctx.store)
       +
       +    assert checked(ctx, empty) == {200, @holds_none}, "a copy that holds no record change holds none the records store lacks"
       +    assert checked(ctx, copy) == {200, @holds_none}, "a copy as made holds none the records store lacks"
       +
       +    late_book_fined!(ctx.writer, %{"title" => "A lost book is replaced"})
       +
       +    assert checked(ctx, copy) == {200, @holds_none}, "a copy the records store has gone on from holds none it lacks"
       +  end
       +
       +  # UC-257 §8b: Agree to a proposal
       +  # UI-150: The reply that says whether the copy holds a record change the records store lacks
       +  # BR-249 §1, §3: Starting the records service loses no record change
       +  test "a copy with a record change of its own holds one the records store lacks, whether or not the records store has one the copy lacks", ctx do
       +    late_book_fined!(ctx.writer, %{"title" => "A late book is fined"})
       +    copy = ahead_of!(ctx.store, "A reserved book is refused")
       +
       +    assert checked(ctx, copy) == {200, @holds_one}, "a copy ahead of the records store holds one it lacks"
       +
       +    late_book_fined!(ctx.writer, %{"title" => "A lost book is replaced"})
       +
       +    assert checked(ctx, copy) == {200, @holds_one}, "a copy holds one the records store lacks where each holds one the other lacks"
       +  end
       +
       +  # UC-257 §8b1, §8c1: Agree to a proposal
       +  # ADR-203 §Consequences: Copy the records store with relate clone while the service runs
       +  # docs/knowledge-base/writing-a-fresh-checkouts-two-lock-files-and-cloning-it-changes-nothing-git-holds-and-the-version-of-its-latest-change-is-read-without-its-sections.org: Writing a fresh checkout's two lock files and cloning it changes nothing git holds, and the version of its latest change is read without its sections
       +  test "a check adds the two lock files to the copy and changes nothing else in it, leaves the records store alone beside itself, and the service writes on", ctx do
       +    late_book_fined!(ctx.writer, %{"title" => "A late book is fined"})
       +    copy = ahead_of!(ctx.store, "A reserved book is refused")
       +    before = bytes(copy)
       +
       +    assert {200, @holds_one} = checked(ctx, copy)
       +
       +    assert Map.drop(bytes(copy), @lock_files) == before, "each file of the copy is as it was"
       +    assert Enum.sort(Map.keys(bytes(copy)) -- Map.keys(before)) == @lock_files, "the two lock files alone are added"
       +    assert File.ls!(Path.dirname(ctx.store)) == ["store"], "nothing is left beside the records store"
       +    assert %{"?late" => _} = late_book_fined!(ctx.writer, %{"title" => "A lost book is replaced"}), "the service still writes"
       +  end
       +
       +  # UC-257 §8a: Agree to a proposal
       +  # UI-150 §2: The reply that says whether the copy holds a record change the records store lacks
       +  test "where what is there is the records store itself, by its path or a link, there is no copy", ctx do
       +    link = Path.join(make_folder!("recs-test-check-copy"), "store")
       +    File.ln_s!(ctx.store, link)
       +
       +    for place <- [ctx.store, link] do
       +      assert checked(ctx, place) == {200, %{"copy" => false}}, "#{place} is no copy"
       +    end
       +  end
       +
       +  # UC-257 §8c: Agree to a proposal
       +  # UI-150 §3: The reply that says whether the copy holds a record change the records store lacks
       +  # docs/knowledge-base/a-git-merge-of-two-copies-of-records-store-conflicts-and-the-half-merged-copy-cannot-be-read-until-one-side-is-taken-whole.org: A git merge of two copies of records/store conflicts, and the half-merged copy cannot be read until one side is taken whole
       +  test "a copy that cannot be read is said so, with the cause a start gives and not the copy's path before it", ctx do
       +    late_book_fined!(ctx.writer, %{"title" => "A late book is fined"})
       +    half_merged = copy_of!(ctx.store)
       +    manifest = Path.join(half_merged, "manifest.json")
       +    File.write!(manifest, "<<<<<<< HEAD\n" <> File.read!(manifest))
       +    not_there = Path.join(make_folder!("recs-test-check-copy"), "records/store")
       +
       +    assert {200, %{"copy" => true, "cannot_be_read" => why}} = checked(ctx, half_merged)
       +    assert why =~ ~r/\AFailed to clone database: .*\z/, "why is one line, as Relate says it"
       +
       +    assert checked(ctx, not_there) ==
       +             {200, %{"copy" => true, "cannot_be_read" => Path.join(not_there, ".cypherlite.lock") <> ": no such file or directory"}},
       +           "a copy the service does not find cannot be read"
       +
       +    assert File.ls!(Path.dirname(ctx.store)) == ["store"], "nothing is left beside the records store"
       +  end
       +
       +  test "a check that names no copy is refused", ctx do
       +    for query <- ["", "?copy="], do: assert({400, %{"error" => "check copy needs copy"}} = check(ctx, query))
       +  end
       +
       +  # UC-257 §8, §8b: Agree to a proposal
       +  # UI-150 §1: The reply that says whether the copy holds a record change the records store lacks
       +  test "a running service checks a copy against the records store it writes, and answers on", ctx do
       +    late_book_fined!(ctx.writer, %{"title" => "A late book is fined"})
       +    ahead = ahead_of!(ctx.store, "A reserved book is refused")
       +    copy = copy_of!(ctx.store)
       +    written = open!(copy_of!(ctx.store))
       +    started = {:answering, %{http_port: port}} = run_service(%{"RECS_STORE" => written})
       +
       +    for {copy, holds} <- [{ahead, true}, {copy, false}, {ahead, true}] do
       +      reply = http_get(port, "/checks/copy?" <> URI.encode_query(copy: copy))
       +      assert reply =~ "200 OK" and reply =~ ~s("holds":#{holds}), "the service answers #{holds}, not #{reply}"
       +    end
       +
       +    assert http_get(port, "/checks/copy?" <> URI.encode_query(copy: written)) =~ ~s({"copy":false}), "the records store it writes is no copy"
       +    stop_service(started)
       +  end
       +end

2. The check, for the same records and `ADR-203 §Decision: Copy the records store with relate clone while the service runs`. From inferences 422 to 426 and 429. `difference 2 | git apply`: in copy.ex what a start asks a clone of the copy becomes a function of its own, ask_clone, which a start and the check both call; the check reads its outcome and takes no copy. web.ex answers it at GET /checks/copy, the copy named by its absolute path, with `{"copy":true,"holds":true}`, `{"copy":true,"holds":false}`, `{"copy":false}`, or `{"copy":true,"cannot_be_read":"why"}`; service.ex hands web.ex the records store the service started on. The command of step 1 gives 7 tests, 0 failures.

       diff --git a/service/lib/recs_service/copy.ex b/service/lib/recs_service/copy.ex
       index e416ba9cfd51a3820e3260307fe706d736082ace..f4d273d5560a2122ef0d7d7ff4a348b78c49c3db 100644
       --- a/service/lib/recs_service/copy.ex
       +++ b/service/lib/recs_service/copy.ex
       @@ -1,5 +1,5 @@
        defmodule RecsService.Copy do
       -  alias RecsService.{Config, Relate, RelateProcess, Stamp, StoreCheck}
       +  alias RecsService.{Config, Relate, RelateProcess, Stamp, Start, StoreCheck}
        
          @latest "MATCH (k:Clock {id: 'recs'}) WHERE k.last > datetime('1970-01-01T00:00:00Z') RETURN toString(k.last) AS last"
        
       @@ -21,6 +21,28 @@ defmodule RecsService.Copy do
            error -> {:error, {error, __STACKTRACE__}}
          end
        
       +  # UC-257 §8, §8b, §8c: Agree to a proposal
       +  # UI-150 §1, §2, §3: The reply that says whether the copy holds a record change the records store lacks
       +  # BR-249 §1, §2, §3: Starting the records service loses no record change
       +  def check(held, store, copy) do
       +    if same_folder?(store, copy) do
       +      %{"copy" => false}
       +    else
       +      case ask_clone(held, store, copy, fn outcome, _clone -> outcome end) do
       +        :ignore -> %{"copy" => true, "holds" => false}
       +        :take -> %{"copy" => true, "holds" => true}
       +        {:error, {:each_lacks, _, _}} -> %{"copy" => true, "holds" => true}
       +        {:error, reason} -> cannot_be_read(copy, reason)
       +      end
       +    end
       +  rescue
       +    error -> cannot_be_read(copy, error)
       +  end
       +
       +  # UI-150 §3: The reply that says whether the copy holds a record change the records store lacks
       +  defp cannot_be_read(copy, reason),
       +    do: %{"copy" => true, "cannot_be_read" => String.replace_prefix(Start.reason(reason), copy <> ": ", "")}
       +
          @rounds 3
        
          defp compare(store, copy, rounds \\ @rounds) do
       @@ -212,7 +234,10 @@ defmodule RecsService.Copy do
          # ADR-206 §Decision: Run relate serve as the one writer of the records store
          defp remove_left_over(store), do: Enum.each(beside(store, ".copy-"), &File.rm_rf/1)
        
       -  defp clone_and_ask(held, store, copy, rounds) do
       +  defp clone_and_ask(held, store, copy, rounds),
       +    do: ask_clone(held, store, copy, fn outcome, clone -> take(outcome, held, clone, store, rounds) end)
       +
       +  defp ask_clone(held, store, copy, answer) do
            RelateProcess.check_bin!(Config.relate_bin(), Config.relate_bin_as_given())
            # docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org: A committed copy of records/store opens only once its lock files name each directory's role
            write_lock_file!(Path.join(copy, ".cypherlite.lock"), "CYPHERLITE-LOCK-v1 root\n")
       @@ -233,7 +258,7 @@ defmodule RecsService.Copy do
              if status != 0, do: raise(clone_failed(copy, output, status))
              refuse_unnamed_files!(copy)
        
       -      unwrap(RelateProcess.while_held(clone, &outcome(held, &1, store, copy, clock))) |> take(held, clone, store, rounds)
       +      unwrap(RelateProcess.while_held(clone, &outcome(held, &1, store, copy, clock))) |> answer.(clone)
            after
              File.rm_rf(clone)
            end
       diff --git a/service/lib/recs_service/service.ex b/service/lib/recs_service/service.ex
       index f258328bdd14cf0b486357691202443041149b9c..dd4f1dab044d3c64a3bfd2c6461da8ae62fb12c6 100644
       --- a/service/lib/recs_service/service.ex
       +++ b/service/lib/recs_service/service.ex
       @@ -17,7 +17,7 @@ defmodule RecsService.Service do
              {RecsService.Writer, conn: RecsService.Relate},
              %{
                id: Bandit,
       -        start: {__MODULE__, :start_bandit, [place, ip, held]},
       +        start: {__MODULE__, :start_bandit, [place, ip, held, [store: store]]},
                type: :supervisor
              }
            ]
       @@ -41,20 +41,20 @@ defmodule RecsService.Service do
        
          # UC-251 §2f, §2f1: Start the records service
          # docs/knowledge-base/on-linux-a-listener-given-so-reuseport-after-its-bind-lets-another-that-has-it-listen-beside-it-and-keeps-out-one-that-has-not.org: On Linux a listener given SO_REUSEPORT after its bind lets another that has it listen beside it, and keeps out one that has not
       -  def start_bandit(place, ip, held) do
       -    beside = with :ok <- :inet.setopts(held, reuseport: true), do: bandit(place, ip, reuseport: true)
       +  def start_bandit(place, ip, held, web \\ []) do
       +    beside = with :ok <- :inet.setopts(held, reuseport: true), do: bandit(place, ip, web, reuseport: true)
            :ok = :gen_tcp.close(held)
        
            with {:error, refused} when is_atom(refused) <- beside,
       -         {:error, cause} when is_atom(cause) <- bandit(place, ip, []) do
       +         {:error, cause} when is_atom(cause) <- bandit(place, ip, web, []) do
              {:error, {:refused, place, cause}}
            end
          end
        
       -  defp bandit(place, ip, transport_options) do
       +  defp bandit(place, ip, web, transport_options) do
            options = [transport_options: transport_options]
        
       -    case Bandit.start_link(plug: RecsService.Web, ip: ip, port: place.port, thousand_island_options: options) do
       +    case Bandit.start_link(plug: {RecsService.Web, web}, ip: ip, port: place.port, thousand_island_options: options) do
              {:error, {:shutdown, {:failed_to_start_child, :listener, cause}}} when is_atom(cause) -> {:error, cause}
              other -> other
            end
       diff --git a/service/lib/recs_service/web.ex b/service/lib/recs_service/web.ex
       index e6588b44212f2a4a03f1bafe6fb4cbab485f2d48..79ee75998f27afa93df4786b3ee46ec26453c175 100644
       --- a/service/lib/recs_service/web.ex
       +++ b/service/lib/recs_service/web.ex
       @@ -1,14 +1,15 @@
        defmodule RecsService.Web do
          import Plug.Conn
        
       -  alias RecsService.{Reads, Writer}
       +  alias RecsService.{Copy, Reads, Writer}
        
          @parsers Plug.Parsers.init(parsers: [:json], json_decoder: JSON, pass: ["*/*"])
        
          def init(opts) do
            %{
              writer: Keyword.get(opts, :writer, RecsService.Writer),
       -      relate: Keyword.get(opts, :relate, RecsService.Relate)
       +      relate: Keyword.get(opts, :relate, RecsService.Relate),
       +      store: Keyword.get(opts, :store)
            }
          end
        
       @@ -158,6 +159,15 @@ defmodule RecsService.Web do
          defp route(conn, "GET", ["checks", "citations"], o),
            do: reply(conn, 200, Reads.check_citations(o.relate, read_opts(conn)))
        
       +  # UC-257 §8, §8b, §8c: Agree to a proposal
       +  # UI-150: The reply that says whether the copy holds a record change the records store lacks
       +  defp route(conn, "GET", ["checks", "copy"], o) do
       +    case conn.query_params["copy"] do
       +      copy when is_binary(copy) and copy != "" -> reply(conn, 200, Copy.check(o.relate, o.store, copy))
       +      _ -> reply(conn, 400, %{"error" => "check copy needs copy"})
       +    end
       +  end
       +
          defp route(conn, "POST", ["read"], o) do
            case conn.body_params do
              %{"cypher" => cypher} when is_binary(cypher) ->

3. For `BR-241: Work is reported done only on checks run after its last change`: `(cd service && own_network mix test)` gives 857 tests, 0 failures (6 excluded), in ten to fifteen minutes.
4. `git status --short` names service/lib/recs_service/copy.ex, service.ex and web.ex and service/test/recs_service/check_copy_test.exs, and nothing else. Delete P, by its name, in a command of its own. Commit the four files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service: it says whether a copy holds a record change the records store lacks (UC-257, UI-150)
