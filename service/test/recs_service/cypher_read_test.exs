defmodule RecsService.CypherReadTest do
  use RecsService.RelateCase, async: false
  import Plug.Conn
  import Plug.Test

  alias RecsService.{Relate, Web}

  setup %{conn: conn}, do: seed_bounded_context(conn)

  @never "UNWIND range(1, 2000000000) AS x WITH count(x) AS n RETURN n"

  defp sent(port, method, path, body) do
    {:ok, socket} = :gen_tcp.connect(~c"127.0.0.1", port, [:binary, active: false])
    :ok = :gen_tcp.send(socket, "#{method} #{path} HTTP/1.0\r\ncontent-type: application/json\r\ncontent-length: #{byte_size(body)}\r\n\r\n#{body}")
    socket
  end

  defp answered(port, method, path, body \\ ""), do: heard(sent(port, method, path, body), 30_000)

  defp heard(socket, within) do
    reply = Stream.repeatedly(fn -> :gen_tcp.recv(socket, 0, within) end) |> Enum.reduce_while("", fn
      {:ok, part}, said -> {:cont, said <> part}
      {:error, :closed}, said -> {:halt, said}
      {:error, why}, said -> {:halt, said <> "no answer: #{why}"}
    end)
    :gen_tcp.close(socket)
    reply
  end

  defp asked(ctx, cypher, more) do
    conn = conn(:post, "/read", JSON.encode!(Map.put(more, "cypher", cypher))) |> put_req_header("content-type", "application/json")
    conn = Web.call(conn, Web.init(writer: ctx.writer, relate: ctx.conn))
    {conn.status, JSON.decode!(conn.resp_body)}
  end

  defp found(ctx, cypher, more \\ %{}) do
    {200, %{"rows" => rows}} = asked(ctx, cypher, more)
    rows
  end

  defp use_case(handle, title, cites, more \\ %{}) do
    draft("UC", handle, Map.merge(%{"title" => title, "text" => "1. As [[#{hd(cites)}]] gives.", "sections" => [%{"kind" => "Step", "key" => "1", "text" => "As [[#{hd(cites)}]] gives."}], "cites" => for(to <- cites, do: %{"to" => to, "from" => "1"})}, more))
  end

  defp version(ctx), do: ctx |> found("MATCH (k:Clock) RETURN k.last AS v") |> hd() |> Map.fetch!("v")

  defp renewed(ctx) do
    rule = draft("BR", "?rule", %{"title" => "Renew a loan"})
    standing!(ctx.writer, [rule, use_case("?uc", "Return a book", ["?rule"])])
    before = version(ctx)
    standing!(ctx.writer, draft("BR", "?new", %{"title" => "Renew a loan", "supersedes" => ["BR-1"]}), moves: [%{"record" => "UC-1", "edge" => %{"rel" => "CITES", "from" => "1", "to" => "BR-1"}, "successor" => "?new"}])
    before
  end

  @renew "MATCH (r:Record {title: 'Renew a loan'}) RETURN r.id AS id ORDER BY id"
  @edge "MATCH (u:Record {id: 'UC-1'})-[:HAS_SECTION]->(s)-[:CITES]->(r:Record) RETURN r.id AS id, u.text AS text, s.text AS section"

  test "a query that says nothing of status finds the records that stand alone", ctx do
    renewed(ctx)
    {:ok, _} = propose(ctx.writer, [draft("BR", "?later", %{"title" => "Renew a loan"}), use_case("?uc2", "Lend", ["?later"])])

    # BR-290 §1: A read with Cypher finds only records that stand, unless asked for all
    assert found(ctx, @renew) == [%{"id" => "BR-2"}], "the superseded and the proposed one are left out"
    # BR-290: A read with Cypher finds only records that stand, unless asked for all
    assert found(ctx, "MATCH (s:Section)<-[:HAS_SECTION]-(r) RETURN DISTINCT r.id AS id") == [%{"id" => "UC-1"}], "nor is a section of theirs found"
  end

  test "a query as of an earlier version finds the records that stood then, with their text and edges as they were", ctx do
    before = renewed(ctx)

    # BR-290 §2: A read with Cypher finds only records that stand, unless asked for all
    assert found(ctx, @renew, %{"as_of" => before}) == [%{"id" => "BR-1"}], "the record since superseded is found, and its successor is not"
    # BR-290 §2: A read with Cypher finds only records that stand, unless asked for all
    assert found(ctx, @edge, %{"as_of" => before}) == [%{"id" => "BR-1", "text" => "1. As [[BR-1]] gives.", "section" => "As [[BR-1]] gives."}],
           "the edge since moved goes where it went, and the text and the section name it"

    # BR-290 §1: A read with Cypher finds only records that stand, unless asked for all
    assert found(ctx, @edge) == [%{"id" => "BR-2", "text" => "1. As [[BR-2]] gives.", "section" => "As [[BR-2]] gives."}], "asked for no version, the edge goes where it goes now"
    # BR-290 §2: A read with Cypher finds only records that stand, unless asked for all
    assert found(ctx, "MATCH (n) WHERE n:Record OR n:StatusChange AND n.status = 'Superseded' RETURN n.id AS id ORDER BY id", %{"as_of" => before}) == [%{"id" => "BC-99"}, %{"id" => "BR-1"}, %{"id" => "UC-1"}],
           "nothing made since is found"
    # IO-213 §day: A time given to recs-db
    assert found(ctx, @renew, %{"as_of" => "2000-01-01"}) == [], "before the first record, none is found"
  end

  test "asked for all, a query finds every record, each with its status", ctx do
    before = renewed(ctx)
    query = "MATCH (r:Record {kind: 'BR'}) RETURN r.id AS id, r.status AS status ORDER BY id"

    # BR-290 §3: A read with Cypher finds only records that stand, unless asked for all
    assert found(ctx, query, %{"all" => true}) == [%{"id" => "BR-1", "status" => "Superseded"}, %{"id" => "BR-2", "status" => "Accepted"}], "both are found, each with its status"
    # BR-290 §2, §3: A read with Cypher finds only records that stand, unless asked for all
    assert found(ctx, query, %{"all" => true, "as_of" => before}) == [%{"id" => "BR-1", "status" => "Accepted"}], "as of a version, each has the status it had"
  end

  test "a read changes nothing, whatever the query says and whatever it is asked for", ctx do
    before = renewed(ctx)
    held = fn -> for cypher <- ["MATCH (n) RETURN labels(n) AS l, properties(n) AS p ORDER BY elementId(n)", "MATCH (a)-[e]->(b) RETURN type(e) AS t, properties(e) AS p, elementId(a) AS a, elementId(b) AS b ORDER BY elementId(e)"], do: Relate.query!(ctx.conn, cypher) end
    was = held.()

    for more <- [%{}, %{"all" => true}, %{"as_of" => before}], cypher <- ["MATCH (r:Record {id: 'BC-99'}) SET r.title = 'x'", "MATCH (n) DETACH DELETE n", "CREATE (:Record {id: 'X'})", "RETRUN 1"] do
      asked(ctx, cypher, more)
      # BR-290 §4: A read with Cypher finds only records that stand, unless asked for all
      assert held.() == was, "#{cypher}, asked with #{inspect(more)}, leaves the records store as it was"
    end
  end

  test "an index or a constraint a query would make is not there after the read", ctx do
    for {made, dropped} <- [{"CREATE INDEX probe FOR (r:Record) ON (r.title)", "DROP INDEX probe"}, {"CREATE CONSTRAINT probe FOR (r:Record) REQUIRE r.nothing IS UNIQUE", "DROP CONSTRAINT probe"}] do
      assert {200, _} = asked(ctx, made, %{}), "Relate runs #{made}"
      # BR-290 §4: A read with Cypher finds only records that stand, unless asked for all
      assert match?({:error, _}, Relate.query(ctx.conn, dropped)), "#{dropped} finds nothing to drop"
    end
  end

  # BR-284 §2: No record change waits for a standing record's vector
  # UI-151: The reply recs-db gives when the service cannot be reached or fails
  test "beside as many slow reads with Cypher as a service is sent, a read, a search and a record change go through" do
    assert {:answering, %{http_port: port}} = service = run_service()
    slow = for _ <- 1..8, do: sent(port, "POST", "/read", JSON.encode!(%{"cypher" => @never}))
    Process.sleep(2_000)

    change = %{"op" => "propose", "title" => "A proposal", "source" => "?lend", "records" => [draft("UC", "?lend")], "retires" => [], "moves" => []}
    # BR-284: No record change waits for a standing record's vector
    assert answered(port, "GET", "/projections/UC") =~ "HTTP/1.0 200", "another read is answered"
    # BR-284 §2: No record change waits for a standing record's vector
    assert answered(port, "GET", "/search?q=lend") =~ "HTTP/1.0 200", "a search is answered"
    # BR-284 §2: No record change waits for a standing record's vector
    assert answered(port, "POST", "/changes", JSON.encode!(change)) =~ ~s("proposal":"TRF-1"), "a record change is made"

    Enum.each(slow, &:gen_tcp.close/1)
    stop_service(service)
  end

  # UI-151: The reply recs-db gives when the service cannot be reached or fails
  @tag timeout: 180_000
  test "a service with two reads with Cypher that do not end tells a third why it got no turn, before the time a read is given is over" do
    assert {:answering, %{http_port: port}} = service = run_service()
    never = JSON.encode!(%{"cypher" => @never})
    both = for _ <- 1..2, do: sent(port, "POST", "/read", never)
    Process.sleep(1_000)
    third = heard(sent(port, "POST", "/read", never), 90_000)

    # UI-151: The reply recs-db gives when the service cannot be reached or fails
    assert third =~ "HTTP/1.0 503", "the third is answered that the service failed"
    # UI-151: The reply recs-db gives when the service cannot be reached or fails
    assert third =~ "this one got no turn", "and why"

    Enum.each(both, &:gen_tcp.close/1)
    stop_service(service)
  end

  test "a read with Cypher that gets no turn beside two slow ones is told why, as a service that fails", ctx do
    turns = start_supervised!({Relate, relate: ctx.relate, name: nil, pool_size: 2, queue_target: 300, queue_interval: 300}, id: :turns)
    web = Web.init(writer: ctx.writer, relate: ctx.conn, cypher: turns)

    asked = fn cypher ->
      conn = conn(:post, "/read", JSON.encode!(%{"cypher" => cypher})) |> put_req_header("content-type", "application/json")
      Web.call(conn, web)
    end

    for _ <- 1..2, do: spawn(fn -> asked.(@never) end)
    Process.sleep(1_000)

    # UI-151: The reply recs-db gives when the service cannot be reached or fails
    assert %{status: 503, resp_body: body} = asked.("RETURN 1 AS one")
    # UI-151: The reply recs-db gives when the service cannot be reached or fails
    assert JSON.decode!(body) == %{"error" => "two reads with Cypher run at a time, and this one got no turn: ask again once they have ended"}
    # BR-284 §2: No record change waits for a standing record's vector
    assert {:ok, _} = Relate.query(ctx.conn, "MATCH (k:Clock) RETURN k.last"), "another read is answered"
  end

  test "a query that would delete what it is asked for as of an earlier version leaves the service answering", ctx do
    before = renewed(ctx)

    for n <- 1..8 do
      asked(ctx, "MATCH (n) DETACH DELETE n", %{"as_of" => before})
      # BR-290 §4: A read with Cypher finds only records that stand, unless asked for all
      assert found(ctx, @renew) == [%{"id" => "BR-2"}], "the read after deleting query #{n} is answered"
    end

    # BR-290 §4: A read with Cypher finds only records that stand, unless asked for all
    assert {:ok, _} = propose(ctx.writer, [draft("BR", "?later"), use_case("?uc2", "Lend", ["?later"])]), "and a proposal is made after them"
  end

  test "record changes made while reads go on are each made, and each read finds one version of the records", ctx do
    before = renewed(ctx)
    standing = "MATCH (r:Record {kind: 'BR'}) RETURN count(r) AS n, count(CASE WHEN r.status = 'Accepted' THEN r END) AS standing"

    readers =
      for more <- [%{}, %{"as_of" => before}, %{}] do
        Task.async(fn -> for _ <- 1..15, do: found(ctx, standing, more) end)
      end

    for n <- 1..5 do
      rule = draft("BR", "?rule#{n}", %{"title" => "Rule #{n}"})
      # BR-290 §4: A read with Cypher finds only records that stand, unless asked for all
      assert {:ok, %{proposal: made}} = propose(ctx.writer, [rule, use_case("?uc#{n}", "Goal #{n}", ["?rule#{n}"])]), "a proposal sent beside the reads is made"
      # BR-290 §4: A read with Cypher finds only records that stand, unless asked for all
      assert {:ok, _} = agree(ctx.writer, made), "a proposal agreed to beside the reads is accepted"
    end

    for [%{"n" => n, "standing" => standing}] <- readers |> Task.await_many(60_000) |> Enum.concat() do
      # BR-290: A read with Cypher finds only records that stand, unless asked for all
      assert n == standing and n in 1..6, "each read finds records that stand and no other"
    end

    # BR-290 §1: A read with Cypher finds only records that stand, unless asked for all
    assert found(ctx, standing) == [%{"n" => 6, "standing" => 6}], "each record change is there after the reads"
  end
end
