defmodule RecsService.VectorsTest do
  use RecsService.RelateCase, async: false

  import ExUnit.CaptureLog
  import Plug.Test

  alias RecsService.{Relate, TestModel, Vectors, VectorsSupervisor, Web}

  defp make_vectors(conn, opts \\ []), do: start_supervised!({Vectors, conn: conn, model: TestModel.model(opts)}, id: :vectors)

  defp telling, do: telling(fn -> :ok end)

  defp telling(then) do
    test = self()

    fn text ->
      send(test, {:asked, text |> String.split("\n") |> hd()})
      then.()
    end
  end

  defp until_told do
    test = self()

    fn ->
      send(test, {:held, self()})
      receive(do: (:go -> :ok))
    end
  end

  defp go, do: assert_receive({:held, asking}, 5_000) && send(asking, :go)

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

  defp fails(how) do
    case how do
      :thrown -> fn -> throw(:no_room) end
      :exited -> fn -> exit(:no_room) end
      :exited_with_what_it_started -> fn -> spawn_link(fn -> exit(:no_room) end) && Process.sleep(:infinity) end
    end
  end

  describe "a vector that cannot be made" do
    for how <- [:thrown, :exited, :exited_with_what_it_started] do
      test "is passed over where the model has #{how}, and the part that makes the vectors goes on", %{writer: w, conn: c} do
        ids = loans!(w)
        fail = fails(unquote(how))

        logged =
          capture_log(fn ->
            vectors = make_vectors(c, ask: fn text -> if text =~ "late", do: fail.() end)
            # BR-325 §7: No record change waits for a standing record's vector
            assert held?(c, Map.values(ids) -- [ids["?late"]]), "each other standing record has a vector"
            assert Process.alive?(vectors), "the part that makes the vectors did not end"
          end)

        # BR-325 §7: No record change waits for a standing record's vector
        assert logged =~ "the vector of #{ids["?late"]} was not made" and logged =~ "no_room", "the log says why"
      end
    end

    test "is given up where none comes in the time the model is given, and the others are made", %{writer: w, conn: c} do
      ids = loans!(w)

      logged =
        capture_log(fn ->
          make_vectors(c, within: 300, ask: fn text -> if text =~ "late", do: Process.sleep(:infinity) end)
          # BR-325 §7: No record change waits for a standing record's vector
          assert held?(c, Map.values(ids) -- [ids["?late"]]), "each other standing record has a vector"
        end)

      # BR-325 §7: No record change waits for a standing record's vector
      assert logged =~ "the vector of #{ids["?late"]} was not made: no piece was read within 300 ms"
    end
  end

  describe "a vector that is none" do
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
            # BR-325 §7: No record change waits for a standing record's vector
            assert held?(c, Map.values(ids) -- [ids["?late"]]), "each other standing record has a vector"
          end)

        # BR-325 §7: No record change waits for a standing record's vector
        assert logged =~ ~r/the vector of #{ids["?late"]} was not made: .*#{unquote(why)}/, "the log says why"
      end
    end
  end

  # BR-325: No record change waits for a standing record's vector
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

  describe "a record that takes long" do
    defp pieces(count, each) do
      fn text ->
        if text =~ "late" do
          for _ <- 1..count do
            Process.sleep(each)
            Vectors.piece_read()
          end
        end
      end
    end

    test "has its vector however long it takes, as long as its pieces come", %{writer: w, conn: c} do
      ids = loans!(w)
      make_vectors(c, within: 300, ask: pieces(8, 150))
      # ADR-218 §Consequences: Read each text in pieces of up to 256 tokens to make its vector
      assert held?(c, Map.values(ids)), "the record of eight pieces, longer in all than the limit, has its vector"
    end

    test "is given up where one piece does not come", %{writer: w, conn: c} do
      ids = loans!(w)

      stops = fn text ->
        if text =~ "late" do
          Vectors.piece_read()
          Process.sleep(:infinity)
        end
      end

      logged =
        capture_log(fn ->
          make_vectors(c, within: 300, ask: stops)
          # BR-325 §7: No record change waits for a standing record's vector
          assert held?(c, Map.values(ids) -- [ids["?late"]]), "each other standing record has a vector"
        end)

      # BR-325 §7: No record change waits for a standing record's vector
      assert logged =~ "the vector of #{ids["?late"]} was not made: no piece was read within 300 ms"
    end
  end

  describe "the service goes on" do
    test "where a piece is read of a vector already given up", %{writer: w, conn: c} do
      ids = loans!(w)
      vectors = make_vectors(c)
      assert held?(c, Map.values(ids))
      send(vectors, {:piece_read, self()})
      # BR-325: No record change waits for a standing record's vector
      assert %{"?paid" => paid, "?all" => all} = standing_rules!(w, [rule("?paid", "A fine is paid")])
      Vectors.look(vectors)
      assert held?(c, [paid, all | Map.values(ids)]), "the message is passed over, and the next vector is made"
      assert Process.alive?(vectors), "the part that makes the vectors did not end"
    end

    test "making the next vector after no more than the longest pause, however long one took", %{writer: w, conn: c} do
      loans!(w)
      test = self()
      slow = fn _ -> send(test, {:at, System.monotonic_time(:millisecond)}) && Process.sleep(400) end
      start_supervised!({Vectors, conn: c, model: TestModel.model(ask: slow), pause_at_most: 20}, id: :vectors)
      [one, two] = for _ <- 1..2, do: assert_receive({:at, _}, 5_000) |> elem(1)
      # BR-325: No record change waits for a standing record's vector
      assert two - one < 700, "the next is begun soon after the one before is made, and not after #{two - one} ms"
    end

    test "starting again what makes the vectors, after a pause, where it ends", %{writer: w, conn: c} do
      ids = loans!(w)
      start_supervised!({VectorsSupervisor, conn: c, model: TestModel.model(), again_after: 500, name: nil})
      assert held?(c, Map.values(ids))
      first = Process.whereis(Vectors)

      logged =
        capture_log(fn ->
          Process.exit(first, :kill)
          Process.sleep(150)
          assert Process.whereis(Vectors) == nil, "it is not started again at once"
          # BR-325: No record change waits for a standing record's vector
          assert wait_until(fn -> Process.whereis(Vectors) not in [nil, first] end), "it is started again"
        end)

      assert logged =~ "what makes the vectors ended", "the log says so"
    end
  end

  describe "a vector is made" do
    test "first for the record accepted last, though it was proposed first", %{writer: w, conn: c} do
      one = [rule("?one", "Proposed first"), use_case_leading_to(rule("?one", "Proposed first"), "?a")] |> List.flatten()
      two = [rule("?two", "Proposed second"), use_case_leading_to(rule("?two", "Proposed second"), "?b")] |> List.flatten()
      {:ok, %{proposal: first}} = propose(w, one)
      {:ok, %{proposal: second}} = propose(w, two)
      {:ok, _} = agree(w, second)
      {:ok, _} = agree(w, first)
      make_vectors(c, ask: telling(until_told()))
      # BR-325: No record change waits for a standing record's vector
      assert hd(asked!(1)) in ["Proposed first", "Title of ?a"], "a record of the proposal accepted last"
    end

    test "for each standing record of a records store that has none, and for none that is only proposed", %{writer: w, conn: c} do
      ids = loans!(w)
      new = rule("?new", "A fine is paid")
      {:ok, _} = propose(w, [new, use_case_leading_to(new)] |> List.flatten())

      # BR-325 §2, §5: No record change waits for a standing record's vector
      make_vectors(c)
      assert held?(c, Map.values(ids)), "each standing record has a vector, and no proposed one"
    end

    test "for a successor once the proposal is accepted, and removed for what it supersedes, and the answer waits for neither", %{writer: w, conn: c} do
      library!(w)
      make_vectors(c, ask: telling(until_told()))
      for _ <- 1..2, do: asked!(1) && go()
      assert held?(c, ["UC-1", "UC-2"]), "both standing records have a vector"
      {:ok, _} = propose(w, renew_successor(), moves: [return_move()])

      # BR-325 §1: No record change waits for a standing record's vector
      assert_match {:ok, %{version: _}} = agree(w, "TRF-2"), "the service answers that the proposal is accepted while no vector is made"
      for _ <- 1..2, do: asked!(1) && go()
      # BR-325 §1: No record change waits for a standing record's vector
      assert held?(c, ["UC-2", "UC-3"]), "the successor has a vector, and what it superseded has none"
    end

    test "again for a record whose text the move of an edge rewrote, and for no other", %{writer: w, conn: c} do
      library!(w)
      make_vectors(c, ask: telling())
      assert asked!(2) == ["Renew a loan", "Return a book"]
      {:ok, _} = propose(w, renew_successor(), moves: [return_move()])
      # BR-325 §5: No record change waits for a standing record's vector
      refute_receive {:asked, _}, 300, "a proposal made has no vector made"
      {:ok, _} = agree(w, "TRF-2")

      # BR-325 §1, §4: No record change waits for a standing record's vector
      assert asked!(2) == ["Renew a loan", "Return a book"], "the vectors of the successor and of the record whose text cites it are made"
      refute_receive {:asked, _}, 300, "no other vector is made"
    end

    test "for the rest alone where the service was stopped before it had made them all", %{writer: w, conn: c} do
      ids = loans!(w)
      make_vectors(c, ask: telling(until_told()))
      [first] = asked!(1)
      go()
      asked!(1)
      :ok = stop_supervised(:vectors)
      make_vectors(c, ask: telling())

      # BR-325 §3: No record change waits for a standing record's vector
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

      # BR-325: No record change waits for a standing record's vector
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
      assert_match %{"nearest" => [], "without_vector" => 4, "standing" => 4} = search(ctx, "zzz", "", TestModel.model(other)),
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

      # BR-325 §7: No record change waits for a standing record's vector
      assert logged =~ "the vector of #{ids["?late"]} was not made: no room"
      :counters.add(fails, 1, 1)
      %{"?paid" => paid, "?all" => all} = standing_rules!(w, [rule("?paid", "A fine is paid")])
      # BR-325: No record change waits for a standing record's vector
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
      assert_match {200, "[{" <> _} = get(ctx, "/search?q=loan"), "a recs-db that does not ask for them is answered as it was"
      assert [%{"title" => "A loan renews twice"} | _] = search(ctx, "loan", "", nil)
    end
  end

  for {how, search} <- [
        raised: quote(do: fn _ -> raise "no room" end),
        thrown: quote(do: fn _ -> throw(:no_room) end),
        exited: quote(do: fn _ -> exit(:no_room) end),
        never_made: quote(do: fn _ -> Process.sleep(:infinity) end)
      ] do
    test "a search whose own vector is #{how} gives those found by their words, and that none can be compared", %{writer: w, conn: c} = ctx do
      ids = loans!(w)
      make_vectors(c)
      assert held?(c, Map.values(ids))
      model = TestModel.model(search_within: 300, ask_search: unquote(search))

      logged =
        capture_log(fn ->
          # UI-157 §6: The reply that lists the records a search finds
          assert %{"found" => [%{"title" => "A loan renews twice"}], "nearest" => [], "without_vector" => 4, "standing" => 4} = search(ctx, "twice", "", model)
        end)

      assert logged =~ "the vector of a search was not made", "the log says why"
    end
  end

  # BR-325: No record change waits for a standing record's vector
  test "the service answers and writes a record change however often what makes the vectors ends", ctx do
    loans!(ctx.writer)
    dir = make_folder!("recs-test-killed")
    store = Path.join(dir, "store")
    killed = Path.join(dir, "killed")
    {_, 0} = System.cmd(RecsService.Config.relate_bin(), ["clone", ctx.store, store], stderr_to_stdout: true)

    starting = """
    Application.put_env(:recs_service, :model, RecsService.TestModel.model())
    Application.put_env(:recs_service, :vectors_again_after, 20)

    spawn(fn ->
      await = fn await, tries -> Process.whereis(RecsService.Vectors) || (tries > 0 && Process.sleep(10) == :ok && await.(await, tries - 1)) end

      kills =
        Enum.reduce_while(1..10, 0, fn _, kills ->
          case await.(await, 300) do
            false ->
              {:halt, kills}

            pid ->
              ref = Process.monitor(pid)
              Process.exit(pid, :kill)
              receive do: ({:DOWN, ^ref, _, _, _} -> {:cont, kills + 1})
          end
        end)

      File.write!(#{inspect(killed)}, Integer.to_string(kills))
    end)

    RecsService.Start.binary()
    """

    assert {:answering, %{http_port: port}} = run_service(%{"RECS_STORE" => store}, nil, starting: starting)
    assert wait_until(fn -> File.exists?(killed) and File.read!(killed) != "" end, 1_000)
    assert File.read!(killed) == "10", "what makes the vectors was there to be ended ten times"
    assert http_get(port, "/search?q=twice&nearest=true") =~ "A loan renews twice", "the service answers"
    records = [draft("BR", "?new"), use_case_leading_to(draft("BR", "?new"))] |> List.flatten()
    body = JSON.encode!(%{"op" => "propose", "title" => "Another rule", "source" => "?new", "records" => records})
    # IO-197: The service's answer to a record change
    assert http_post(port, "/changes", body) =~ " 200 ", "a record change is made"
  end

  defp http_post(port, path, body) do
    {:ok, socket} = :gen_tcp.connect(~c"127.0.0.1", port, [:binary, active: false])
    :ok = :gen_tcp.send(socket, "POST #{path} HTTP/1.0\r\ncontent-type: application/json\r\ncontent-length: #{byte_size(body)}\r\n\r\n" <> body)
    reply = read_all(socket, "")
    :gen_tcp.close(socket)
    reply
  end

  # UC-313 §4: Start the records service
  # BR-325 §2: No record change waits for a standing record's vector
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
