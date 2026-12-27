---
carried-out: 291f5e42b4ba04d1d743d88b530a69881c6b8b2d
---
Every command is run in bash from the root of a worktree with the branch trf-2026-12-27-search-by-meaning in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. `first N` prints a script of the plan it names, whose tools these are. The service at 127.0.0.1:4790 is only read: never stop or start it, and signal no process you did not start; a read that fails is tried again. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, stop and say so. These lines come first:

       plan=docs/trf/2026-12-27T15:08:40.601709860Z/epic-1-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2026-12-27T14:12:38.303048786Z/epic-1-story-1-task-2.md; block $1); }

A model, to the service, is a name, a function that makes the vector of a record's text, and one that makes that of a search. `RecsService.Config.model/0` gives none until epic 2, and the service is then as it was; the tests give it RecsService.TestModel, which takes a few words as alike.
1. The tools: `first 1 >$P/env.sh`; each run of tests is in a subshell that reads it first, as its step gives. `(. $P/env.sh; own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?)` gives 7, as nothing answers there; and `(. $P/env.sh; cd service && MIX_ENV=test own_network mix compile >$P/out/compile 2>&1; echo $?)` gives 0.
2. The tests, for `BR-280: A search gives up to ten standing records nearest in meaning`, `BR-282: No record change waits for a standing record's vector`, `UI-157 §6: The reply that lists the records a search finds`, `ADR-217 §Decision, §Consequences: Keep the standing records' vectors in the records store` and `UC-280 §4: Start the records service`: `block 2 >$P/tests.py; python3 $P/tests.py`. Then see them fail, for `BR-242: Code is written only after a failing test of it`: `(. $P/env.sh; cd service && own_network mix test test/recs_service/vectors_test.exs test/recs_service/web_test.exs test/recs_service/reads_test.exs test/recs_service/writer_test.exs)` gives 119 tests, 17 failures.

       open('service/test/support/test_model.ex', 'w', encoding='utf-8').write('''defmodule RecsService.TestModel do
         # BR-280: A search gives up to ten standing records nearest in meaning
         @alike [~w(renew renews prolong prolonged extend), ~w(loan loans lend), ~w(book books), ~w(fine fines fined), ~w(late), ~w(return back), ~w(twice often)]

         def model(opts \\\\ []) do
           ask = Keyword.get(opts, :ask, fn _ -> :ok end)
           of = fn text -> numbers(text, Keyword.get(opts, :more, 0)) end

           %{
             name: Keyword.get(opts, :name, "the test's model"),
             of_record: fn text ->
               ask.(text)
               of.(text)
             end,
             of_search: of
           }
         end

         defp numbers(text, more) do
           words = text |> String.downcase() |> String.split(~r/[^a-z]+/)
           [0.1 | Enum.map(@alike, fn alike -> Enum.count(words, &(&1 in alike)) / 1 end)] ++ List.duplicate(0.0, more)
         end
       end
       ''')

       open('service/test/recs_service/vectors_test.exs', 'w', encoding='utf-8').write(r'''defmodule RecsService.VectorsTest do
         use RecsService.RelateCase, async: false

         import ExUnit.CaptureLog
         import Plug.Test

         alias RecsService.{Relate, TestModel, Vectors, Web}

         defp make_vectors(conn, opts \\ []), do: start_supervised!({Vectors, conn: conn, model: TestModel.model(opts)}, id: :vectors)

         defp telling, do: telling(fn -> :ok end)

         defp telling(then) do
           test = self()

           fn text ->
             send(test, {:asked, text |> String.split("\n") |> hd()})
             then.()
           end
         end

         defp until_told, do: fn -> receive(do: (:go -> :ok)) end

         defp asked!(count), do: for(_ <- 1..count, do: assert_receive({:asked, _}, 5_000) |> elem(1)) |> Enum.sort()

         defp held(conn), do: conn |> rows!("MATCH (v:Vector) RETURN v.record AS id") |> Enum.map(& &1["id"]) |> Enum.sort()
         defp held?(conn, ids), do: wait_until(fn -> held(conn) == Enum.sort(ids) end)

         defp get(ctx, path, model \\ TestModel.model()) do
           conn = Web.call(conn(:get, path), Web.init(writer: ctx.writer, relate: ctx.conn, store: ctx.store, model: model))
           {conn.status, conn.resp_body}
         end

         defp search(ctx, words, more \\ "", model \\ TestModel.model()) do
           {200, answer} = get(ctx, "/search?q=#{URI.encode_www_form(words)}&nearest=true#{more}", model)
           JSON.decode!(answer)
         end

         defp ids(records), do: Enum.map(records, & &1["id"])

         defp rule(handle, title, text \\ "It is so."), do: draft("BR", handle, %{"title" => title, "text" => text})
         defp standing_rules!(writer, rules, opts \\ []), do: standing!(writer, rules ++ use_case_leading_to(rules, "?all"), opts)

         defp loans!(writer) do
           standing_rules!(writer, [rule("?twice", "A loan renews twice"), rule("?late", "A late book is fined"), rule("?back", "A book is returned")])
         end

         describe "a vector is made" do
           test "for each standing record of a records store that has none, and for none that is only proposed", %{writer: w, conn: c} do
             ids = loans!(w)
             new = rule("?new", "A fine is paid")
             {:ok, _} = propose(w, [new, use_case_leading_to(new)] |> List.flatten())

             # BR-282 §2, §5: No record change waits for a standing record's vector
             make_vectors(c)
             assert held?(c, Map.values(ids)), "each standing record has a vector, and no proposed one"
           end

           test "for a successor once the proposal is accepted, and removed for what it supersedes, and the answer waits for neither", %{writer: w, conn: c} do
             library!(w)
             vectors = make_vectors(c, ask: telling(until_told()))
             for _ <- 1..2, do: asked!(1) && send(vectors, :go)
             assert held?(c, ["UC-1", "UC-2"]), "both standing records have a vector"
             {:ok, _} = propose(w, renew_successor(), moves: [return_move()])

             # BR-282 §1: No record change waits for a standing record's vector
             assert {:ok, %{version: _}} = agree(w, "TRF-2"), "the service answers that the proposal is accepted while no vector is made"
             for _ <- 1..2, do: asked!(1) && send(vectors, :go)
             # BR-282 §1: No record change waits for a standing record's vector
             assert held?(c, ["UC-2", "UC-3"]), "the successor has a vector, and what it superseded has none"
           end

           test "again for a record whose text the move of an edge rewrote, and for no other", %{writer: w, conn: c} do
             library!(w)
             make_vectors(c, ask: telling())
             assert asked!(2) == ["Renew a loan", "Return a book"]
             {:ok, _} = propose(w, renew_successor(), moves: [return_move()])
             # BR-282 §5: No record change waits for a standing record's vector
             refute_receive {:asked, _}, 300, "a proposal made has no vector made"
             {:ok, _} = agree(w, "TRF-2")

             # BR-282 §1, §4: No record change waits for a standing record's vector
             assert asked!(2) == ["Renew a loan", "Return a book"], "the vectors of the successor and of the record whose text cites it are made"
             refute_receive {:asked, _}, 300, "no other vector is made"
           end

           test "for the rest alone where the service was stopped before it had made them all", %{writer: w, conn: c} do
             ids = loans!(w)
             vectors = make_vectors(c, ask: telling(until_told()))
             [first] = asked!(1)
             send(vectors, :go)
             asked!(1)
             :ok = stop_supervised(:vectors)
             make_vectors(c, ask: telling())

             # BR-282 §3: No record change waits for a standing record's vector
             refute first in asked!(map_size(ids) - 1), "the vector made before the stop is not made again"
             assert held?(c, Map.values(ids)), "each standing record has a vector"
             refute_receive {:asked, _}, 300, "no vector is made twice"
           end

           test "and written while a record change is being written, which is then written too", %{writer: w, conn: c} do
             ids = loans!(w)

             done =
               Relate.transaction(c, fn tx ->
                 Relate.query!(tx, "MATCH (k:Clock) SET k.last = k.last + duration({nanoseconds: 1})")
                 Relate.query!(tx, "MATCH (r:Record {id: 'BR-1'}) SET r.text = 'It is not so.'")
                 make_vectors(c)
                 held?(c, Map.values(ids))
               end)

             # BR-282: No record change waits for a standing record's vector
             assert done == {:ok, true}, "each vector is written before the record change is, and the record change is written"
             assert [%{"text" => "It is not so."}] = rows!(c, "MATCH (r:Record {id: 'BR-1'}) RETURN r.text AS text")
           end

           test "again by another model, whose vectors are longer, and those of the one before are not compared", ctx do
             ids = loans!(ctx.writer)
             make_vectors(ctx.conn)
             assert held?(ctx.conn, Map.values(ids)), "each standing record has a vector"
             :ok = stop_supervised(:vectors)
             other = [name: "another model", more: 5]

             # ADR-216 §Consequences: Embed the records' text with F2LLM-v2-1.7B
             assert %{"nearest" => [], "without_vector" => 4, "standing" => 4} = search(ctx, "zzz", "", TestModel.model(other)),
                    "no vector of the model before is compared"

             make_vectors(ctx.conn, other)
             # ADR-216 §Consequences: Embed the records' text with F2LLM-v2-1.7B
             assert wait_until(fn -> search(ctx, "zzz", "", TestModel.model(other))["without_vector"] == 0 end), "each vector is made again"
           end

           test "for the others where one cannot be made, which is tried again once a record change is written", %{writer: w, conn: c} do
             ids = loans!(w)
             fails = :counters.new(1, [])
             ask = fn text -> if text =~ "late" and :counters.get(fails, 1) == 0, do: raise("no room") end

             logged =
               capture_log(fn ->
                 make_vectors(c, ask: ask)
                 assert held?(c, Map.values(ids) -- [ids["?late"]]), "each other standing record has a vector"
               end)

             assert logged =~ "the vector of #{ids["?late"]} was not made: no room"
             :counters.add(fails, 1, 1)
             %{"?paid" => paid, "?all" => all} = standing_rules!(w, [rule("?paid", "A fine is paid")])
             # BR-282: No record change waits for a standing record's vector
             assert held?(c, [paid, all | Map.values(ids)]), "the vector that was not made is made"
           end
         end

         describe "a record's vector" do
           test "holds each of its numbers in one byte, the largest 127", %{writer: w, conn: c} do
             loans!(w)
             make_vectors(c)
             assert held?(c, ["BR-1", "BR-2", "BR-3", "UC-1"])

             # ADR-217 §Decision: Keep the standing records' vectors in the records store
             assert [%{"type" => "VECTOR<INTEGER8 NOT NULL>(8) NOT NULL"}] = rows!(c, "MATCH (v:Vector) RETURN DISTINCT valueType(v.numbers) AS type")
             [%{"numbers" => numbers}] = rows!(c, "MATCH (v:Vector {record: 'BR-1'}) RETURN v.numbers AS numbers")
             assert numbers =~ "127"
           end

           test "changes no read of the records, and no check of a copy", ctx do
             library!(ctx.writer)
             {:ok, %{version: before}} = propose(ctx.writer, renew_successor(), moves: [return_move()])
             {:ok, _} = agree(ctx.writer, "TRF-2")
             copy = Path.join(make_folder!("recs-test-copy"), "store")
             {_, 0} = System.cmd(RecsService.Config.relate_bin(), ["clone", ctx.store, copy], stderr_to_stdout: true)

             paths =
               for(id <- ~w(UC-1 UC-2 UC-3), read <- ["", "/context", "/cites", "/cited-by", "/uses", "/lineage"], do: "/records/#{id}#{read}") ++
                 ~w(/projections/UC /search?q=loan /proposals /proposals/TRF-2 /checks/citations /since?since=#{before})

             reads = fn -> for path <- paths ++ Enum.map(paths -- ~w(/proposals /proposals/TRF-2), &(&1 <> if(&1 =~ "?", do: "&", else: "?") <> "as_of=#{before}")), do: {path, get(ctx, path)} end
             read = reads.()
             check = get(ctx, "/checks/copy?copy=#{copy}")
             make_vectors(ctx.conn)
             assert held?(ctx.conn, ["UC-2", "UC-3"])

             # ADR-217 §Consequences: Keep the standing records' vectors in the records store
             assert reads.() == read, "each read answers as it did without vectors"
             assert get(ctx, "/checks/copy?copy=#{copy}") == check, "the check of the copy answers as it did"
           end
         end

         describe "a search" do
           setup %{writer: w, conn: c} = ctx do
             ids = loans!(w)
             if !ctx[:no_vectors], do: make_vectors(c) && assert(held?(c, Map.values(ids)))
             %{ids: ids}
           end

           test "for a word no record holds gives none found and the standing records nearest in meaning, the nearest first", %{ids: ids} = ctx do
             # BR-280 §1: A search gives up to ten standing records nearest in meaning
             assert %{"found" => [], "nearest" => [%{"title" => "A loan renews twice", "id" => first} | rest]} = search(ctx, "prolong")
             assert first == ids["?twice"]
             # BR-280 §4: A search gives up to ten standing records nearest in meaning
             assert length(rest) == 3, "each other standing record is given too, however far"
           end

           test "gives a record it lists as found by its words once", ctx do
             %{"found" => found, "nearest" => nearest} = search(ctx, "twice")
             # BR-280 §2: A search gives up to ten standing records nearest in meaning
             assert ctx.ids["?twice"] in ids(found) and ctx.ids["?twice"] not in ids(nearest)
           end

           test "gives a record holding a word that it does not list as found, where it is near", ctx do
             %{"found" => [one], "nearest" => nearest} = search(ctx, "book", "&limit=1")
             %{"found" => all} = search(ctx, "book")
             # BR-280 §3: A search gives up to ten standing records nearest in meaning
             assert hd(ids(nearest)) in (ids(all) -- [one["id"]])
             # BR-280 §6: A search gives up to ten standing records nearest in meaning
             assert length(nearest) == 1, "as many are given as were asked for"
           end

           test "gives ten at most", %{writer: w, conn: c} = ctx do
             standing_rules!(w, for(n <- 1..12, do: rule("?r#{n}", "Rule #{n}")))
             assert wait_until(fn -> length(held(c)) == 17 end)
             # BR-280: A search gives up to ten standing records nearest in meaning
             assert length(search(ctx, "zzz", "&limit=30")["nearest"]) == 10
           end

           test "of all records gives standing ones alone by meaning, and one as of an earlier version none", ctx do
             twice = ctx.ids["?twice"]
             [%{"last" => before}] = rows!(ctx.conn, "MATCH (k:Clock) RETURN toString(k.last) AS last")
             thrice = draft("BR", "?thrice", %{"title" => "A loan renews often", "supersedes" => [twice]})
             {:ok, %{proposal: p, ids: %{"?thrice" => new}}} = propose(ctx.writer, thrice, moves: [leading_move(ctx.ids["?all"], twice, "?thrice")])
             {:ok, _} = agree(ctx.writer, p)
             assert wait_until(fn -> search(ctx, "prolong")["without_vector"] == 0 end)

             nearest = ids(search(ctx, "prolong", "&all=true")["nearest"])
             # BR-280 §5: A search gives up to ten standing records nearest in meaning
             assert new in nearest and twice not in nearest
             # BR-280: A search gives up to ten standing records nearest in meaning
             assert %{"found" => [], "nearest" => []} == search(ctx, "prolong", "&as_of=#{before}")
             [%{"last" => latest}] = rows!(ctx.conn, "MATCH (k:Clock) RETURN toString(k.last) AS last")
             # BR-280: A search gives up to ten standing records nearest in meaning
             assert new in ids(search(ctx, "prolong", "&as_of=#{latest}")["nearest"]), "a search as of the latest version gives those nearest in meaning"
           end

           @tag :no_vectors
           test "says how many standing records have no vector", ctx do
             # UI-157 §6: The reply that lists the records a search finds
             assert %{"nearest" => [], "without_vector" => 4, "standing" => 4} = search(ctx, "prolong")
           end

           test "that does not ask for those nearest, or is asked of a service with no model, is answered with those found alone", ctx do
             # BR-281: A search finds by its words each record that holds any of them
             assert {200, "[{" <> _} = get(ctx, "/search?q=loan"), "a recs-db that does not ask for them is answered as it was"
             assert [%{"title" => "A loan renews twice"} | _] = search(ctx, "loan", "", nil)
           end
         end

         # UC-280 §4: Start the records service
         # BR-282 §2: No record change waits for a standing record's vector
         test "a service with a model answers before it has made a vector for the records of its store", ctx do
           loans!(ctx.writer)
           store = Path.join(make_folder!("recs-test-clone"), "store")
           {_, 0} = System.cmd(RecsService.Config.relate_bin(), ["clone", ctx.store, store], stderr_to_stdout: true)

           starting = """
           Application.put_env(:recs_service, :model, RecsService.TestModel.model(ask: fn _ -> Process.sleep(:infinity) end))
           RecsService.Start.binary()
           """

           assert {:answering, %{http_port: port}} = run_service(%{"RECS_STORE" => store}, nil, starting: starting)
           reply = http_get(port, "/search?q=twice&nearest=true")
           # UI-157 §6: The reply that lists the records a search finds
           assert reply =~ ~s("without_vector":4) and reply =~ "A loan renews twice", "it gives what it finds by its words, and that none has a vector"
         end
       end
       ''')

3. The code, for the same records: `block 3 >$P/code.py; python3 $P/code.py`, and the command of step 2 gives 119 tests, 0 failures. Vectors is the service's last part, so that nothing of the start waits for it, and makes one vector at a time, each written by itself: a stop loses at most the one being made. The writer tells it of each record change written, and does not wait for an answer.

       def put(path, *pairs):
           text = open(path, encoding='utf-8').read()
           for old, new in pairs:
               assert text.count(old) == 1, (path, text.count(old), old)
               text = text.replace(old, new)
           open(path, 'w', encoding='utf-8').write(text)

       lib = 'service/lib/recs_service/'
       open(lib + 'vectors.ex', 'w', encoding='utf-8').write('''defmodule RecsService.Vectors do
         use GenServer
         require Logger

         alias RecsService.{Ordering, Reads, Relate}

         @most 10
         @again_within 5_000

         # BR-282: No record change waits for a standing record's vector
         def start_link(opts) do
           case Keyword.get(opts, :name, __MODULE__) do
             nil -> GenServer.start_link(__MODULE__, opts)
             name -> GenServer.start_link(__MODULE__, opts, name: name)
           end
         end

         # BR-282: No record change waits for a standing record's vector
         def look(vectors), do: GenServer.cast(vectors, :look)

         @impl true
         def init(opts) do
           {:ok, next(%{conn: Keyword.fetch!(opts, :conn), model: Keyword.fetch!(opts, :model), next: nil, failed: []}, 0)}
         end

         @impl true
         def handle_cast(:look, state), do: {:noreply, next(%{state | failed: []}, 0)}

         # BR-282: No record change waits for a standing record's vector
         @impl true
         def handle_info(:next, state) do
           state = %{state | next: nil}

           case :timer.tc(fn -> make_one(state) end, :millisecond) do
             {_, :none} ->
               {:noreply, state}

             {took, :made} ->
               {:noreply, next(state, took)}

             {_, {:failed, made_from}} ->
               {:noreply, next(%{state | failed: [made_from | state.failed]}, 0)}

             {_, {:error, why}} ->
               Logger.warning("the records store gave no vectors, or took none: " <> why)
               {:noreply, next(state, @again_within)}
           end
         end

         defp next(%{next: nil} = state, within), do: %{state | next: Process.send_after(self(), :next, within)}
         defp next(state, _within), do: state

         # BR-282 §1, §3, §4, §5: No record change waits for a standing record's vector
         defp make_one(%{conn: conn, model: model, failed: failed}) do
           with {:ok, standing} <- Reads.standing(conn),
                {:ok, held} <- held(conn, model),
                :ok <- remove(conn, held, standing) do
             case Enum.find(standing, &(not made?(model, held, &1) and made_from(model, &1) not in failed)) do
               nil -> :none
               record -> make(conn, model, record)
             end
           end
         end

         defp made?(model, held, record), do: get_in(held, [record["id"], "made_from"]) == made_from(model, record)

         defp make(conn, model, record) do
           case numbers(model.of_record, text(record)) do
             {:ok, numbers} ->
               write(conn, model, record, one_byte_each(numbers))

             {:error, why} ->
               Logger.warning("the vector of #{record["id"]} was not made: " <> why)
               {:failed, made_from(model, record)}
           end
         end

         defp numbers(of, text) do
           numbers = of.(text)
           if Enum.any?(numbers, &(&1 != 0)), do: {:ok, numbers}, else: {:error, "each of its numbers is 0"}
         rescue
           error -> {:error, Exception.message(error)}
         end

         # ADR-217 §Decision: Keep the standing records' vectors in the records store
         # docs/knowledge-base/a-vector-of-2-048-numbers-takes-about-6-kb-of-a-relate-store-as-integer8-and-22-kb-as-float32-and-each-committed-copy-holds-them-all-again.org: A vector of 2,048 numbers takes about 6 KB of a Relate store as INTEGER8 and 22 KB as FLOAT32, and each committed copy holds them all again
         defp one_byte_each(numbers) do
           largest = numbers |> Enum.map(&abs/1) |> Enum.max()
           Enum.map(numbers, &round(&1 / largest * 127))
         end

         # ADR-217 §Consequences: Keep the standing records' vectors in the records store
         defp write(conn, model, record, numbers) do
           cypher = """
           MERGE (v:Vector {record: $record})
           SET v.model = $model, v.made_from = $made_from, v.numbers = vector($numbers, #{length(numbers)}, INTEGER8)
           """

           params = %{record: record["id"], model: model.name, made_from: made_from(model, record), numbers: numbers}
           with {:ok, _} <- Relate.query(conn, cypher, params), do: :made
         end

         # BR-282 §1: No record change waits for a standing record's vector
         defp remove(conn, held, standing) do
           case Map.keys(held) -- Enum.map(standing, & &1["id"]) do
             [] -> :ok
             left -> with {:ok, _} <- Relate.query(conn, "MATCH (v:Vector) WHERE v.record IN $left DELETE v", %{left: left}), do: :ok
           end
         end

         # ADR-216 §Consequences: Embed the records' text with F2LLM-v2-1.7B
         defp held(conn, model, similarity \\\\ "null", params \\\\ %{}) do
           cypher = """
           MATCH (v:Vector)
           RETURN v.record AS record, CASE WHEN v.model = $model THEN v.made_from END AS made_from,
                  CASE WHEN v.model = $model THEN #{similarity} END AS similarity
           """

           with {:ok, rows} <- Relate.query(conn, cypher, Map.put(params, :model, model.name)), do: {:ok, Map.new(rows, &{&1["record"], &1})}
         end

         # BR-282 §4: No record change waits for a standing record's vector
         defp made_from(model, record), do: :crypto.hash(:sha256, [model.name, 0, text(record)]) |> Base.encode16(case: :lower)

         # BR-282: No record change waits for a standing record's vector
         # IO-164: An edge in a record's text
         defp text(record), do: record["title"] <> "\\n" <> Regex.replace(~r/\\[\\[([^\\[\\]]+)\\](?:\\[([^\\[\\]]+)\\])?\\]/, record["text"] || "", fn _, to, words -> if words == "", do: to, else: words end)

         # BR-280: A search gives up to ten standing records nearest in meaning
         # UI-157 §6: The reply that lists the records a search finds
         def nearest(conn, model, search, listed, limit) do
           numbers = model.of_search.(search)
           similarity = "vector.similarity.cosine(v.numbers, vector($numbers, #{length(numbers)}, FLOAT32))"

           with {:ok, standing} <- Reads.standing(conn),
                {:ok, held} <- held(conn, model, similarity, %{numbers: numbers}) do
             {with_vector, without} = Enum.split_with(standing, &made?(model, held, &1))

             nearest =
               for(%{"id" => id} = record <- with_vector, id not in listed, do: Map.put(Map.delete(record, "text"), "similarity", held[id]["similarity"]))
               |> Enum.sort_by(&{-&1["similarity"], Ordering.key(&1["id"])})
               |> Enum.take(min(limit, @most))

             %{"nearest" => nearest, "standing" => length(standing), "without_vector" => length(without)}
           else
             {:error, why} -> raise RuntimeError, why
           end
         end
       end
       ''')

       put(lib + 'reads.ex', ('''  # UI-130: The reply that names each record standing at one version and not the other
       ''', '''  # BR-282: No record change waits for a standing record's vector
         def standing(conn) do
           Relate.query(conn, """
           MATCH (r:Record)
           #{status_of("r", "status", "now")}
           WITH r, status WHERE status = 'Accepted'
           RETURN r.id AS id, r.title AS title, r.kind AS kind, r.text AS text ORDER BY r.recorded_at DESC
           """, %{now: @end_of_time})
         end

         # BR-280: A search gives up to ten standing records nearest in meaning
         def earlier?(_conn, nil), do: false

         def earlier?(conn, version) do
           [%{"earlier" => earlier}] = rows(conn, "MATCH (k:Clock {id: 'recs'}) RETURN datetime($version) < k.last AS earlier", %{version: version})
           earlier
         end

         # UI-130: The reply that names each record standing at one version and not the other
       '''))

       put(lib + 'writer.ex',
           ("alias RecsService.{Change, DataDescriptions, Relate, Rules}", "alias RecsService.{Change, DataDescriptions, Relate, Rules, Vectors}"),
           ("  def init(opts), do: {:ok, %{conn: Keyword.fetch!(opts, :conn), rules: Rules.load(), lean: Keyword.get(opts, :lean, [])}}\n",
            "  def init(opts) do\n    {:ok, %{conn: Keyword.fetch!(opts, :conn), rules: Rules.load(), lean: Keyword.get(opts, :lean, []), vectors: Keyword.get(opts, :vectors, Vectors)}}\n  end\n"),
           ("    reply =\n      case result do\n", "    # BR-282 §1: No record change waits for a standing record's vector\n    with {:ok, _} <- result, do: Vectors.look(state.vectors)\n\n    reply =\n      case result do\n"))

       put(lib + 'config.ex', ('''  # BR-254 §1, §2, §3, §4, §5: RECS_STORE names another folder for the records store
       ''', '''  # ADR-216 §Decision: Embed the records' text with F2LLM-v2-1.7B
         def model, do: Application.get_env(:recs_service, :model)

         # BR-254 §1, §2, §3, §4, §5: RECS_STORE names another folder for the records store
       '''))

       put(lib + 'service.ex',
           ("alias RecsService.{Config, Fetch}", "alias RecsService.{Config, Fetch, Relate, Vectors}"),
           ("[place, ip, held, [store: store]]", "[place, ip, held, [store: store, model: Config.model()]]"),
           ("        type: :supervisor\n      }\n    ]\n  end\n", '''        type: :supervisor
             }
           ] ++ vectors(Config.model())
         end

         # BR-282 §2: No record change waits for a standing record's vector
         defp vectors(nil), do: []
         defp vectors(model), do: [{Vectors, conn: Relate, model: model}]
       '''))

       put(lib + 'web.ex',
           ("alias RecsService.{CheckCopy, Reads, Writer}", "alias RecsService.{CheckCopy, Reads, Vectors, Writer}"),
           ("      store: Keyword.get(opts, :store)\n", "      store: Keyword.get(opts, :store),\n      model: Keyword.get(opts, :model)\n"),
           ("        reply(conn, 200, Reads.search(o.relate, q, [limit: limit] ++ read_opts(conn)))\n",
            "        found = Reads.search(o.relate, q, [limit: limit] ++ read_opts(conn))\n        reply(conn, 200, if(o.model && conn.query_params[\"nearest\"] in ~w(1 true), do: with_nearest(conn, o, q, found, limit), else: found))\n"),
           ('''  defp read_opts(conn) do
       ''', '''  # BR-280: A search gives up to ten standing records nearest in meaning
         defp with_nearest(conn, o, q, found, limit) do
           if Reads.earlier?(o.relate, conn.query_params["as_of"]),
             do: %{"found" => found, "nearest" => []},
             else: Map.put(Vectors.nearest(o.relate, o.model, q, Enum.map(found, & &1["id"]), limit), "found", found)
         end

         defp read_opts(conn) do
       '''))

4. The whole suite, for `BR-241: Work is reported done only on checks run after its last change`: `(first 1; first 5) >$P/suite.sh; bash $P/suite.sh` gives "36 tests, 0 failures (36 excluded)" twice, then "826 tests, 0 failures (6 excluded)", in some five minutes; run it in the background, with its output in a file of $P. A test that depends on timing and fails there is run alone once before it is called a failure.
5. Commit by name: `block 5 >$P/commit.sh; bash $P/commit.sh`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.

       git add -- service/lib/recs_service/vectors.ex service/test/recs_service/vectors_test.exs service/test/support/test_model.ex
       git diff HEAD --name-only -z -- service | xargs -0 git commit -q -m "service: given a model, it keeps a vector for each standing record, and a search gives those nearest in meaning (BR-280, BR-282, ADR-217)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz" --
