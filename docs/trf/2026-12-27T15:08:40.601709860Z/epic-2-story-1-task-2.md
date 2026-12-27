---
carried-out: 8530ba7e73b3a80f130f234b405f768d692979b3
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-search-model in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first; one P can serve every task of this user story, one after another. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. `tools` prints step 1's, which names the tools, and `suite` that which runs the whole suite. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start; a read that fails is tried again. The model in ~/.cache/the-recs-files-model/ is read, and never changed. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T15:08:40.601709860Z/epic-2-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       tools() { (plan=docs/trf/2026-12-27T15:08:40.601709860Z/epic-2-story-1-task-2.md; block 1); }
       suite() { tools; echo '(cd service && MIX_ENV=test mix compile >$P/out/compile 2>&1)'; (plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-2.md; block 5); }

1. The tools, with the Lean 4.37.1 that is on this machine already: `block 1 >$P/env.sh`; each run of tests is in a subshell that reads it first, as its step gives. `(. $P/env.sh; own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?)` gives 7, as nothing answers there; `[ -d service/deps ] || cp -a /home/stag/src/workbench/recs-files-relatedb/service/deps service/deps`; and `(. $P/env.sh; cd service && MIX_ENV=test own_network mix compile >$P/out/compile 2>&1; echo $?)` gives 0.

       main=/home/stag/src/workbench/recs-files-relatedb real=$HOME
       mkdir -p $P/home/.config $P/tmp $P/out
       elixir=$(cd $main/service && asdf where elixir) erlang=$(cd $main/service && asdf where erlang)
       export RECS_LEAN_BIN=$(command ls -d $real/.elan/toolchains/*v4.37.1/bin/lean)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix HEX_HOME=$P/hex PATH=$erlang/bin:$elixir/bin:$PATH
       export XLA_CACHE_DIR=$P/xla RUSTLER_PRECOMPILED_GLOBAL_CACHE_PATH=$P/rustler RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY RECS_TEST_MODEL
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }

2. The tests, for `BR-284: No record change waits for a standing record's vector`, `UI-157: The reply that lists the records a search finds` and `UI-151: The reply recs-db gives when the service cannot be reached or fails`: `block 2 >$P/tests.py; python3 $P/tests.py`. Then see them fail, for `BR-242: Code is written only after a failing test of it`: `(. $P/env.sh; cd service && own_network mix test test/recs_service/vectors_test.exs test/recs_service/web_test.exs test/recs_service/relate_test.exs)` gives 93 tests, 7 failures.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       swap('service/test/support/test_model.ex', [
       ('''    ask_search = Keyword.get(opts, :ask_search, fn _ -> :ok end)
       ''', '''    ask_search = Keyword.get(opts, :ask_search, fn _ -> :ok end)
           given = Keyword.get(opts, :given, fn _, numbers -> numbers end)
       '''),
       ('''        ask.(text)
               of.(text)
       ''', '''        ask.(text)
               given.(text, of.(text))
       '''),
       ('''Keyword.take(opts, [:within])''', '''Keyword.take(opts, [:within, :search_within])'''),
       ])
       swap('service/test/recs_service/vectors_test.exs', [
       ('''  describe "the service goes on" do
       ''', '''  describe "a vector that is none" do
           for {how, given, why} <- [
                 {"is not a number", quote(do: fn numbers -> [:nan | tl(numbers)] end), "one of its numbers is :nan"},
                 {"is infinite", quote(do: fn numbers -> [:infinity | tl(numbers)] end), "one of its numbers is :infinity"},
                 {"has more numbers than the records store takes", quote(do: fn _ -> List.duplicate(1.0, 5_000) end), "4096"}
               ] do
             test "as it #{how}, passes its record over, and each behind it is made", %{writer: w, conn: c} do
               ids = loans!(w)
               given = unquote(given)

               logged =
                 capture_log(fn ->
                   make_vectors(c, given: fn text, numbers -> if text =~ "late", do: given.(numbers), else: numbers end)
                   # BR-284: No record change waits for a standing record's vector
                   assert held?(c, Map.values(ids) -- [ids["?late"]]), "each other standing record has a vector"
                 end)

               assert logged =~ ~r/the vector of #{ids["?late"]} was not made: .*#{unquote(why)}/, "the log says why"
             end
           end
         end

         # BR-284: No record change waits for a standing record's vector
         test "what makes a vector ends with whoever asked for it", %{writer: w, conn: c} = ctx do
           loans!(w)
           hold = until_told()
           vectors = make_vectors(c, ask: fn _ -> hold.() end)
           assert_receive {:held, of_record}, 5_000
           {asking, _} = spawn_monitor(fn -> search(ctx, "loan", "", TestModel.model(ask_search: fn _ -> hold.() end)) end)
           assert_receive {:held, of_search}, 5_000

           for {asked, made} <- [{vectors, of_record}, {asking, of_search}] do
             ended = Process.monitor(made)
             Process.exit(asked, :kill)
             assert_receive {:DOWN, ^ended, _, _, :killed}, 5_000, "it goes on for no one"
           end
         end

         describe "the service goes on" do
       '''),
       ('''      model = TestModel.model(within: 300, ask_search: unquote(search))
       ''', '''      model = TestModel.model(search_within: 300, ask_search: unquote(search))
       '''),
       ])
       swap('service/test/recs_service/web_test.exs', [('''  # UC-278 §var 2: Send a proposal
         # BR-244 §2: A proposed record's text cites a record with no words of its own
         test "a proposal whose''', '''  # UI-151: The reply recs-db gives when the service cannot be reached or fails
         test "a read that fails is answered with why" do
           conn = conn(:get, "/search?q=loan")
           catch_exit(Web.call(conn, Web.init(relate: :no_such_pool)))
           assert {500, _, answer} = sent_resp(conn)
           assert JSON.decode!(answer)["error"] =~ "no_such_pool", "it says why"
         end

         # UC-278 §var 2: Send a proposal
         # BR-244 §2: A proposed record's text cites a record with no words of its own
         test "a proposal whose''')])
       swap('service/test/recs_service/relate_test.exs', [('''        assert [{:error, _}, {:error, _}] = on_every_connection(c, refused)
       ''', '''        assert Enum.all?(on_every_connection(c, refused), &match?({:error, _}, &1))
       '''),
       ('''        assert [{:ok, [%{"n" => 1}]}, {:ok, [%{"n" => 1}]}] == on_every_connection(''', '''        assert Enum.map(connections, fn _ -> {:ok, [%{"n" => 1}]} end) == on_every_connection('''),
       ('''      assert [[%{"n" => 0}], [%{"n" => 0}]] == on_every_connection(''', '''      assert Enum.map(connections, fn _ -> [%{"n" => 0}] end) == on_every_connection('''),
       ('''  @integers [0, 1,''', '''  # docs/knowledge-base/db-connection-2-6-0-says-of-a-server-that-takes-no-connection-what-it-says-of-a-pool-too-busy-in-a-message-of-several-lines.org: db_connection 2.6.0 says of a server that takes no connection what it says of a pool too busy, in a message of several lines
         test "of twice as many who ask as there are connections, each waits for one, and none is refused", %{conn: c} do
           taken = fn -> DBConnection.run(c, fn _ -> Process.sleep(300) end) end
           asking = for _ <- connections() ++ connections(), do: Task.async(fn -> for _ <- 1..6, do: taken.() end)
           assert asking |> Task.await_many(30_000) |> List.flatten() |> Enum.all?(&(&1 == :ok))
         end

         @integers [0, 1,''')])

3. The code, for the same records: `block 3 >$P/code.py; python3 $P/code.py`, and the command of step 2 gives 93 tests, 0 failures.

       def swap(path, pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)
       lib = 'service/lib/recs_service/'

       swap(lib + 'relate.ex', [('''        pool_size: Keyword.get(opts, :pool_size, 2),
       ''', '''        pool_size: Keyword.get(opts, :pool_size, 6),
               queue_target: 1_000,
       ''')])

       swap(lib + 'web.ex', [
       ('''    error in Plug.Parsers.ParseError -> reply(conn, 400, %{"error" => Exception.message(error)})
         end
       ''', '''    error in Plug.Parsers.ParseError -> reply(conn, 400, %{"error" => Exception.message(error)})
           error -> failed(conn, :error, error, Plug.Exception.status(error), Exception.message(error), __STACKTRACE__)
         catch
           :exit, why -> failed(conn, :exit, why, 500, Exception.format_exit(why), __STACKTRACE__)
         end

         # UI-151: The reply recs-db gives when the service cannot be reached or fails
         defp failed(conn, kind, reason, status, why, stack) do
           reply(conn, status, %{"error" => why})
           :erlang.raise(kind, reason, stack)
         end
       '''),
       ])

       swap(lib + 'vectors.ex', [
       ('''  @given_up_after 120_000
       ''', '''  @given_up_after 120_000
         @search_given_up_after 30_000
       '''),
       ('''      {_, {:error, why}} ->
               Logger.warning("the records store gave no vectors, or took none: " <> why)
               {:noreply, next(state, @again_within)}
       ''', '''      {_, {:error, why}} ->
               Logger.warning("the records store gave no vectors: " <> why)
               {:noreply, next(%{state | failed: []}, @again_within)}
       '''),
       ('''    case numbers(model, model.of_record, text(record)) do
             {:ok, numbers} ->
               write(conn, model, record, one_byte_each(numbers))

             {:error, why} ->
       ''', '''    with {:ok, numbers} <- numbers(model.of_record, text(record), Map.get(model, :within, @given_up_after)),
                {:ok, _} <- write(conn, model, record, one_byte_each(numbers)) do
             :made
           else
             {:error, why} ->
       '''),
       ('''  # BR-284: No record change waits for a standing record's vector
         defp numbers(model, of, text) do
           within = Map.get(model, :within, @given_up_after)
           {pid, monitor} = spawn_monitor(fn -> exit({:said, said(of, text)}) end)
       ''', '''  # BR-284: No record change waits for a standing record's vector
         defp numbers(of, text, within) do
           asking = self()
           {pid, monitor} = spawn_monitor(fn -> exit({:said, said(of, text)}) end)
           spawn(fn -> end_with(asking, pid) end)
       '''),
       ('''  defp said(of, text) do
           numbers = of.(text)
           if Enum.any?(numbers, &(&1 != 0)), do: {:ok, numbers}, else: {:error, "each of its numbers is 0"}
       ''', '''  # BR-284: No record change waits for a standing record's vector
         defp end_with(asking, pid) do
           {asks, makes} = {Process.monitor(asking), Process.monitor(pid)}

           receive do
             {:DOWN, ^asks, _, _, _} -> Process.exit(pid, :kill)
             {:DOWN, ^makes, _, _, _} -> :ok
           end
         end

         defp said(of, text) do
           numbers = of.(text)

           cond do
             other = Enum.find(numbers, &(not is_number(&1))) -> {:error, "one of its numbers is #{inspect(other)}"}
             Enum.all?(numbers, &(&1 == 0)) -> {:error, "each of its numbers is 0"}
             true -> {:ok, numbers}
           end
       '''),
       ('''    with {:ok, _} <- Relate.query(conn, cypher, params), do: :made
       ''', '''    Relate.query(conn, cypher, params)
       '''),
       ('''    case numbers(model, model.of_search, search) do
       ''', '''    # UI-157 §6: The reply that lists the records a search finds
           case numbers(model.of_search, search, Map.get(model, :search_within, @search_given_up_after)) do
       '''),
       ])

4. The whole suite, for `BR-241: Work is reported done only on checks run after its last change`: `suite >$P/suite.sh; bash $P/suite.sh` gives "36 tests, 0 failures (36 excluded)" twice, then "844 tests, 0 failures (6 excluded)", in some five to ten minutes; where a merge brought more tests, more. Run it in the background, with its output in a file of $P. A test that depends on timing and fails there is run alone once before it is called a failure.
5. Commit by name: `block 5 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P, or keep it for the next task.

       git diff --name-only -z -- service | xargs -0 git commit -q -m "service: a vector that is none, or is waited for no more, holds up nothing, a read that fails says why, and searchers wait their turn (BR-284, UI-151)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --
