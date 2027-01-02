defmodule RecsService.RelateTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Reads, Relate, RelateProcess}

  # ADR-175 §Decision, §Consequences: Manage concurrent access to the records through a service we ship
  test "a statement Relate refuses rolls back its transaction and the connection keeps working",
       %{conn: c} do
    assert {:error, {:relate, _}} =
             Relate.transaction(c, fn tx ->
               Relate.query!(tx, "CREATE (:Probe {n: 1})")
               Relate.query!(tx, "THIS IS NOT CYPHER")
             end)

    assert [%{"n" => 0}] = rows!(c, "MATCH (p:Probe) RETURN count(p) AS n")

    assert {:ok, _} =
             Relate.transaction(c, fn tx -> Relate.query!(tx, "CREATE (:Probe {n: 2})") end)

    assert [%{"n" => 1}] = rows!(c, "MATCH (p:Probe) RETURN count(p) AS n")
  end

  # docs/knowledge-base/db-connection-2-6-0-says-of-a-server-that-takes-no-connection-what-it-says-of-a-pool-too-busy-in-a-message-of-several-lines.org: db_connection 2.6.0 says of a server that takes no connection what it says of a pool too busy, in a message of several lines
  test "of twice as many who ask as there are connections, each waits for one, and none is refused", %{conn: c} do
    taken = fn -> DBConnection.run(c, fn _ -> Process.sleep(300) end) end
    asking = for _ <- connections() ++ connections(), do: Task.async(fn -> for _ <- 1..6, do: taken.() end)
    assert asking |> Task.await_many(30_000) |> List.flatten() |> Enum.all?(&(&1 == :ok))
  end

  # IO-197 §error: The service's answer to a record change
  # docs/knowledge-base/db-connection-2-6-0-says-of-a-server-that-takes-no-connection-what-it-says-of-a-pool-too-busy-in-a-message-of-several-lines.org: db_connection 2.6.0 says of a server that takes no connection what it says of a pool too busy, in a message of several lines
  test "who waits too long for a connection is told so, in the words alone", %{relate: relate} do
    {:ok, c} = Relate.start_link(relate: relate, name: nil, pool_size: 1, queue_target: 50, queue_interval: 50)
    assert {:ok, [%{"n" => 1}]} = Relate.query(c, "RETURN 1 AS n")
    test = self()
    holding = Task.async(fn -> DBConnection.run(c, fn _ -> send(test, :held) && Process.sleep(2_000) end) end)
    assert_receive :held, 5_000

    assert {:error, "connection not available and request was dropped from queue after " <> _} = Relate.query(c, "RETURN 1 AS n")
    assert {:error, {:relate, "connection not available and request was dropped from queue after " <> _}} = Relate.transaction(c, fn _ -> :ok end)
    Task.await(holding)
  end

  # docs/knowledge-base/bolt-gives-a-message-longer-than-65535-bytes-in-more-than-one-chunk-and-boltx-0-0-6-reads-one.org: Bolt gives a message longer than 65,535 bytes in more than one chunk, and Boltx 0.0.6 reads one
  test "a string longer than one chunk holds comes back whole, alone and among others", %{conn: c} do
    for size <- [65_520, 65_535, 65_536, 131_100, 1_048_576] do
      said = String.duplicate("a", size)
      assert_match {:ok, [%{"s" => ^said}]} = RecsService.Relate.query(c, "RETURN $s AS s", %{s: said}), "#{size} bytes come back"

      assert_match {:ok, [%{"s" => ^said, "t" => "2026-12-27T00:00:00.000000001Z" <> _}, %{"s" => "b"}]} =
               RecsService.Relate.query(c, "UNWIND [$s, 'b'] AS s RETURN s, datetime('2026-12-27T00:00:00.000000001Z') AS t", %{s: said}),
             "#{size} bytes come back with a version whole beside them, and the next row after them"
    end
  end

  @integers [0, 1, -1, -16, -17, 127, 128, -128, -129, 32_767, 32_768, -32_768, -32_769, 2_147_483_647, 2_147_483_648, -2_147_483_648, -2_147_483_649, 9_223_372_036_854_775_807]

  test "a value that is no datetime with an offset is read as it is, beside one that is", %{conn: c} do
    for {cypher, value} <- [
          {"''", ""},
          {"'é'", "é"},
          {"$long", String.duplicate("a", 200)},
          {"$longer", String.duplicate("b", 40_000)},
          {inspect(@integers, limit: :infinity, charlists: :as_lists), @integers},
          {"range(1, 300)", Enum.to_list(1..300)},
          {"[1.5, -0.1]", [1.5, -0.1]},
          {"[true, false, null, [], {}]", [true, false, nil, [], %{}]},
          {"$map", Map.new(1..300, &{"k#{&1}", &1})},
          {"duration({months: 1, days: 2, seconds: 3, nanoseconds: 4})", Boltx.Types.Duration.create(1, 2, 3, 4)},
          {"date('2026-12-22')", ~D[2026-12-22]},
          {"localtime('10:11:12.123456789')", ~T[10:11:12.123456]},
          {"time('10:11:12.123456789+02:00')", Boltx.Types.TimeWithTZOffset.create(~T[10:11:12.123456], 7200)},
          {"localdatetime('2026-12-22T10:11:12.123456789')", ~N[2026-12-22 10:11:12.123456]},
          {"point({x: 1.0, y: 2.0})", Boltx.Types.Point.create(7203, 1.0, 2.0)},
          {"point({x: 1.0, y: 2.0, z: 3.0})", Boltx.Types.Point.create(9157, 1.0, 2.0, 3.0)}
        ] do
      params = %{long: String.duplicate("a", 200), longer: String.duplicate("b", 40_000), map: Map.new(1..300, &{"k#{&1}", &1}), at: stamp(1)}

      # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
      assert {:ok, [%{"before" => stamp(1), "value" => value, "after" => stamp(1)}]} ==
               Reads.read(c, "RETURN datetime($at) AS before, #{cypher} AS value, datetime($at) AS after", params),
             "#{cypher} is read as it is, and the version on each side of it as a string"
    end
  end

  test "a string of any length is read as it is, one whose row's length has the bytes a row starts with included", %{conn: c} do
    for size <- [15, 16, 255, 256, 45_418, 45_419, 45_420] do
      string = String.duplicate("a", size)

      # docs/knowledge-base/boltx-0-0-6-cuts-a-datetime-to-six-digits-as-it-reads-a-row-and-hands-each-row-whole-to-the-socket-module-of-its-client-first.org: A chunk of 45,425 bytes has the first two bytes of a row as its length
      assert {:ok, [%{"s" => string}]} == Reads.read(c, "RETURN $s AS s", %{s: string}), "a string of #{size} characters is read as it is"
    end
  end

  test "a datetime of a year Elixir's DateTime does not hold is read as Boltx reads it", %{conn: c} do
    read = Boltx.Types.DateTimeWithTZOffset.create(~N[2000-01-01 02:00:00.123456] |> Map.put(:year, 12_000), 7200)

    # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
    assert {:ok, [%{"t" => read, "v" => stamp(1)}]} ==
             Reads.read(c, "RETURN datetime('+12000-01-01T02:00:00.123456789+02:00') AS t, datetime($at) AS v", %{at: stamp(1)}),
           "the datetime is read as Boltx reads it, and the version beside it as a string"
  end

  @refused [
    {"it cannot parse", "RETRUN 1", "syntax error: "},
    {"whose time it cannot read", "RETURN datetime('2026-13-' + '40')", "type error: "}
  ]

  for {why, cypher, said} <- @refused do
    # UI-165 §2: The reply recs-db gives to a read with Cypher
    test "a statement #{why} is answered with what Relate says of it", %{conn: c} do
      assert {:error, unquote(said) <> _} = Relate.query(c, unquote(cypher))
    end

    test "a read after a statement #{why} is answered, on every connection", %{conn: c} do
      connections = connections()

      for refused <- [&Relate.query(&1, unquote(cypher)), &Reads.read(&1, unquote(cypher))] do
        assert Enum.all?(on_every_connection(c, refused), &match?({:error, _}, &1))

        # ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
        assert Enum.map(connections, fn _ -> {:ok, [%{"n" => 1}]} end) == on_every_connection(c, &Relate.query(&1, "RETURN 1 AS n")),
               "each connection answers the read after the refused statement"
      end

      assert connections == connections(), "the connections' processes are the same"
    end

    test "a record change after a read #{why} is written", %{conn: c, writer: w} do
      assert {:error, _} = Reads.read(c, unquote(cypher))
      assert {:error, _} = Relate.query(c, unquote(cypher))

      # ADR-175 §Decision: Manage concurrent access to the records through a service we ship
      assert match?({:ok, %{proposal: _}}, propose(w, use_case_leading_to([draft("BR", "?late")]) ++ [draft("BR", "?late")])),
             "the record change after the refused reads is made"
    end

    test "a transaction that goes on after a statement #{why} writes nothing", %{conn: c} do
      connections = connections()

      assert {:error, _} =
               Relate.transaction(c, fn tx ->
                 Relate.query!(tx, "CREATE (:Probe {n: 1})")
                 assert {:error, _} = Relate.query(tx, unquote(cypher))
                 Relate.query(tx, "CREATE (:Probe {n: 2})")
               end)

      # ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
      assert Enum.map(connections, fn _ -> [%{"n" => 0}] end) == on_every_connection(c, &rows!(&1, "MATCH (p:Probe) RETURN count(p) AS n")),
             "nothing the transaction wrote, before the refused statement or after it, is in the store"

      assert connections == connections(), "the connections' processes are the same"
    end

    test "forty statements #{why}, with reads between them, leave every process the same", %{conn: c, writer: w, relate: r} do
      processes = {connections(), RelateProcess.os_pid(r)}

      for n <- 1..20 do
        assert {:error, _} = Reads.read(c, unquote(cypher))
        assert {:error, _} = Relate.query(c, unquote(cypher))

        # ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
        assert {:ok, [%{"n" => n}]} == Reads.read(c, "RETURN #{n} AS n"), "the read after #{2 * n} refused statements is answered"
      end

      assert processes == {connections(), RelateProcess.os_pid(r)}, "the connections' processes and Relate's are the same"
      assert Process.alive?(c) and Process.alive?(w), "the pool and the writer are the same"
    end
  end
end
