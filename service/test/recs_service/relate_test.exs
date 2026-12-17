defmodule RecsService.RelateTest do
  use RecsService.RelateCase, async: false

  alias RecsService.{Reads, Relate, RelateProcess}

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

  @refused [
    {"it cannot parse", "RETRUN 1", "syntax error: "},
    {"whose time it cannot read", "RETURN datetime('2026-13-' + '40')", "type error: "}
  ]

  for {why, cypher, said} <- @refused do
    test "a statement #{why} is answered with what Relate says of it", %{conn: c} do
      # UI-122: The reply recs-db gives when the service cannot be reached or fails
      assert {:error, unquote(said) <> _} = Relate.query(c, unquote(cypher))
    end

    test "a read after a statement #{why} is answered, on every connection", %{conn: c} do
      connections = connections()

      for refused <- [&Relate.query(&1, unquote(cypher)), &Reads.read(&1, unquote(cypher))] do
        assert [{:error, _}, {:error, _}] = on_every_connection(c, refused)

        # UI-122: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert [{:ok, [%{"n" => 1}]}, {:ok, [%{"n" => 1}]}] == on_every_connection(c, &Relate.query(&1, "RETURN 1 AS n")),
               "each connection answers the read after the refused statement"
      end

      assert connections == connections(), "the connections' processes are the same"
    end

    test "a record change after a read #{why} is written", %{conn: c, writer: w} do
      assert {:error, _} = Reads.read(c, unquote(cypher))
      assert {:error, _} = Relate.query(c, unquote(cypher))

      # UI-122: The reply recs-db gives when the service cannot be reached or fails
      # IO-182 §3: Exit statuses and streams of recs-db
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
      assert [[%{"n" => 0}], [%{"n" => 0}]] == on_every_connection(c, &rows!(&1, "MATCH (p:Probe) RETURN count(p) AS n")),
             "nothing the transaction wrote, before the refused statement or after it, is in the store"

      assert connections == connections(), "the connections' processes are the same"
    end

    test "forty statements #{why}, with reads between them, leave every process the same", %{conn: c, writer: w, relate: r} do
      processes = {connections(), RelateProcess.os_pid(r)}

      for n <- 1..20 do
        assert {:error, _} = Reads.read(c, unquote(cypher))
        assert {:error, _} = Relate.query(c, unquote(cypher))

        # UI-122: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert {:ok, [%{"n" => n}]} == Reads.read(c, "RETURN #{n} AS n"), "the read after #{2 * n} refused statements is answered"
      end

      assert processes == {connections(), RelateProcess.os_pid(r)}, "the connections' processes and Relate's are the same"
      assert Process.alive?(c) and Process.alive?(w), "the pool and the writer are the same"
    end
  end
end
