defmodule RecsService.WebTest do
  use RecsService.RelateCase, async: false

  setup %{conn: conn}, do: seed_bounded_context(conn)
  import Plug.Test
  import Plug.Conn

  alias RecsService.Web

  defp call(ctx, method, path, body \\ nil) do
    conn =
      case body do
        nil ->
          conn(method, path)

        body ->
          conn(method, path, JSON.encode!(body))
          |> put_req_header("content-type", "application/json")
      end

    conn = Web.call(conn, Web.init(writer: ctx.writer, relate: ctx.conn, store: ctx.store))
    {conn.status, JSON.decode!(conn.resp_body)}
  end

  defp propose_body(kind, handle, extra \\ %{}) do
    records = [if(kind == "UL", do: term(handle, extra), else: draft(kind, handle, extra))]
    %{"op" => "propose", "title" => "A proposal", "source" => handle, "records" => records ++ use_case_leading_to(records)}
  end

  # IO-197 §version: The service's answer to a record change
  # ADR-151 §Decision: Pass each version as a string, to the nanosecond
  test "a record change is applied and answered with its stamp", ctx do
    assert {200, %{"version" => version}} = call(ctx, :post, "/changes", propose_body("UL", "?term"))

    assert version =~ ~r/\.\d{9}Z$/
  end

  test "a refused record change names each broken rule", ctx do
    # IO-197 §refused: The service's answer to a record change
    assert {409, %{"refused" => [%{"rule" => "referenced_record_exists", "title" => "No citation joins a missing record or section", "rows" => [_]}]}} =
             call(ctx, :post, "/changes", propose_body("UL", "?term", %{"cites" => [%{"to" => "BR-404"}]}))
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-197 §malformed: The service's answer to a record change
  test "a malformed record change says where", ctx do
    assert {400, %{"malformed" => [%{"at" => "change.op"} | _]}} =
             call(ctx, :post, "/changes", %{"op" => "x"})

    assert {400, %{"malformed" => _}} = call(ctx, :post, "/changes", %{"nope" => 1})
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # IO-197 §malformed: The service's answer to a record change
  test "a list of record-level operations is no record change", ctx do
    assert {400, %{"malformed" => [%{"at" => "body"}]}} =
             call(ctx, :post, "/changes", %{"ops" => [%{"op" => "accept", "id" => "UL-1"}]})
  end

  # IO-230 §dry_run: A proposal as sent to the service
  # IO-197 §dry_run: The service's answer to a record change
  test "a dry run is answered and writes nothing", ctx do
    assert {200, %{"dry_run" => true}} =
             call(ctx, :post, "/changes", Map.put(propose_body("UL", "?term"), "dry_run", true))

    assert {404, _} = call(ctx, :get, "/records/UL-1")
  end

  # UI-185: The reply that shows a record
  # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
  test "a record is shown, as of now or as of a stamp", ctx do
    term = term("?term", %{"title" => "Term"})
    standing!(ctx.writer, [term | use_case_leading_to([term])])

    assert {200,
            %{"record" => %{"title" => "Term"}, "status" => "Accepted", "history" => [first, _]}} =
             call(ctx, :get, "/records/UL-1")

    assert {200, %{"status" => "Proposed"}} =
             call(
               ctx,
               :get,
               "/records/UL-1?as_of=#{URI.encode_www_form(first["at"])}"
             )
  end

  # UI-148: The reply that lists the records with an edge to a record
  # UI-177: The reply that lists a record's edges
  # UI-117: The reply that lists the records a record supersedes and its successors
  # UI-179: The reply that shows a use case and the records it has edges to
  # UI-157: The reply that lists the records a search finds
  # UI-178: The reply that says what a check of the citations finds
  test "named reads answer by path", ctx do
    rule = draft("BR", "?rule", %{"text" => "A [[?term][word]].", "cites" => [%{"to" => "?term", "rel" => "USES"}]})
    standing!(ctx.writer, [term("?term", %{"title" => "Term"}), rule | use_case_leading_to([rule])])

    assert {200, [%{"from" => "BR-1"}]} =
             call(ctx, :get, "/records/UL-1/uses")

    assert {200, [%{"from" => "BR-1"}]} =
             call(ctx, :get, "/records/UL-1/cited-by")

    assert {200, [%{"to" => "UL-1"}]} =
             call(ctx, :get, "/records/BR-1/cites")

    assert {200, %{"predecessors" => [], "successors" => []}} =
             call(ctx, :get, "/records/BR-1/lineage")

    assert {200, %{"cited" => [%{"id" => "UL-1"}]}} =
             call(ctx, :get, "/records/BR-1/context")

    assert {200, [%{"id" => "UL-1"}]} = call(ctx, :get, "/search?q=term")
    assert {200, %{"edges" => [], "not_led_to" => []}} = call(ctx, :get, "/checks/citations")
  end

  test "an identifier no record or proposal holds, asked for percent-encoded, is said as the identifier asked for", ctx do
    for {segment, id} <- [{"%3Floan", "?loan"}, {"%C3%A9-1", "é-1"}, {"BR%201", "BR 1"}, {"BR%2F1", "BR/1"}, {"%2525", "%25"}, {"BR+1", "BR+1"}] do
      # UI-185 §4: The reply that shows a record
      assert {404, %{"error" => "no record #{id}"}} == call(ctx, :get, "/records/#{segment}"),
             "/records/#{segment} is answered 404, saying no record #{id}"

      assert {404, %{"error" => "no record #{id}"}} == call(ctx, :get, "/records/#{segment}/context"),
             "/records/#{segment}/context is answered 404, saying no record #{id}"

      assert {404, %{"error" => "no proposal #{id}"}} == call(ctx, :get, "/proposals/#{segment}"),
             "/proposals/#{segment} is answered 404, saying no proposal #{id}"

      # DD-54: Category
      assert {404, %{"error" => "no projection of kind #{id}"}} == call(ctx, :get, "/projections/#{segment}"),
             "/projections/#{segment} is answered 404, saying no projection of kind #{id}"
    end
  end

  defp assert_answered_alike(ctx, encoded, written) do
    assert_match {200, answer} = call(ctx, :get, written), "#{written} is answered 200"
    assert {200, answer} == call(ctx, :get, encoded), "#{encoded} is answered as #{written} is"
  end

  test "a record, a proposal and a projection asked for percent-encoded are answered as they are asked for as written", ctx do
    rule = draft("BR", "?rule", %{"text" => "A [[?term][word]].", "cites" => [%{"to" => "?term", "rel" => "USES"}]})
    standing!(ctx.writer, [term("?term", %{"title" => "Term"}), rule | use_case_leading_to([rule])])

    # UI-185: The reply that shows a record
    assert_answered_alike(ctx, "/records/BR%2D1", "/records/BR-1")

    # UI-177: The reply that lists a record's edges
    assert_answered_alike(ctx, "/records/BR%2D1/cites", "/records/BR-1/cites")

    # UI-148: The reply that lists the records with an edge to a record
    assert_answered_alike(ctx, "/records/UL%2D1/cited-by", "/records/UL-1/cited-by")

    # UI-148: The reply that lists the records with an edge to a record
    assert_answered_alike(ctx, "/records/UL%2D1/uses", "/records/UL-1/uses")

    # UI-117: The reply that lists the records a record supersedes and its successors
    assert_answered_alike(ctx, "/records/BR%2D1/lineage", "/records/BR-1/lineage")

    # UI-180: The reply that lists a projection's records
    assert_answered_alike(ctx, "/projections/%42R", "/projections/BR")

    assert_answered_alike(ctx, "/records/BR%2D1/context", "/records/BR-1/context")
    assert_answered_alike(ctx, "/proposals/TRF%2D1", "/proposals/TRF-1")
  end

  # UI-185 §4: The reply that shows a record
  # UI-173 §6: The reply recs-db gives when asked for a proposal
  test "a segment that holds bytes that are not UTF-8 once its percent-encoding is undone is answered as it was given", ctx do
    for segment <- ["%E9", "BR%201%E9"] do
      for {path, said} <- [
            {"/records/#{segment}", "no record #{segment}"},
            {"/records/#{segment}/context", "no record #{segment}"},
            {"/proposals/#{segment}", "no proposal #{segment}"},
            # UI-184: The reply recs-db gives when the service cannot be reached or fails
            {"/projections/#{segment}", "no projection of kind #{segment}"}
          ] do
        assert {404, %{"error" => said}} == call(ctx, :get, path), "#{path} is answered 404, saying #{said}"
      end

      for {read, answer} <- [{"cites", []}, {"cited-by", []}, {"uses", []}, {"lineage", %{"predecessors" => [], "successors" => []}}] do
        assert {200, answer} == call(ctx, :get, "/records/#{segment}/#{read}"), "/records/#{segment}/#{read} is answered 200, finding nothing"
      end
    end
  end

  # BR-322 §4: A read with Cypher finds only records that stand, unless asked for all
  test "a Cypher read answers rows and writes nothing", ctx do
    assert {200, %{"rows" => [%{"n" => 1}]}} =
             call(ctx, :post, "/read", %{"cypher" => "MATCH (r:Record) RETURN count(r) AS n"})

    assert {200, _} = call(ctx, :post, "/read", %{"cypher" => "CREATE (:Record {id:'X'})"})

    assert {200, %{"rows" => [%{"n" => 1}]}} =
             call(ctx, :post, "/read", %{"cypher" => "MATCH (r:Record) RETURN count(r) AS n"})

    # UI-165 §2: The reply recs-db gives to a read with Cypher
    assert {400, %{"error" => _}} = call(ctx, :post, "/read", %{"cypher" => "THIS IS NOT CYPHER"})
  end

  test "a record is answered after each read Relate refuses", ctx do
    for n <- 1..20 do
      assert {400, %{"error" => _}} = call(ctx, :post, "/read", %{"cypher" => "MATCH (r:Record) RETRUN r"})
      assert_raise RuntimeError, fn -> call(ctx, :get, "/records/BC-99?as_of=2026-13-40") end

      # ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
      assert match?({200, %{"record" => %{"id" => "BC-99"}}}, call(ctx, :get, "/records/BC-99")), "the record is answered after #{2 * n} refused reads"
    end
  end

  # ADR-151 §Decision: Pass each version as a string, to the nanosecond
  test "a temporal value read through Cypher comes back as a string", ctx do
    assert {200, %{"rows" => [%{"t" => t}]}} =
             call(ctx, :post, "/read", %{"cypher" => "MATCH (k:Clock) RETURN k.last AS t"})

    assert is_binary(t)
  end

  defp read!(ctx, cypher, params \\ %{}) do
    assert {200, %{"rows" => rows}} = call(ctx, :post, "/read", %{"cypher" => cypher, "params" => params, "all" => true})
    rows
  end

  test "a version read through Cypher is the version the record change was answered with, inside a node, an edge, a path, a list and a map too", ctx do
    {:ok, %{proposal: p, version: made}} = propose(ctx.writer, [draft("UC", "?renew")])
    revised = for title <- ["Renew", "Return"], {:ok, %{version: v}} = revise(ctx.writer, p, %{"title" => title}), do: v
    last = List.last(revised)

    for {what, cypher, read} <- [
          {"by itself", "MATCH (r:Record {id: 'UC-1'}) RETURN r.recorded_at AS v", made},
          {"in a node", "MATCH (r:Record {id: 'UC-1'}) RETURN r AS v", %{"labels" => ["Record", "UC"], "properties" => %{"recorded_at" => made}}},
          {"in an edge", "CREATE (:Probe)-[e:PROBE {at: datetime($last)}]->(:Probe) RETURN e AS v", %{"type" => "PROBE", "properties" => %{"at" => last}}},
          {"in a list", "MATCH (p:Proposal) RETURN p.revised_at AS v", revised},
          {"in a map", "MATCH (p:Proposal) RETURN {made: p.recorded_at, revised: [{at: p.revised_at}]} AS v", %{"made" => made, "revised" => [%{"at" => revised}]}}
        ] do
      assert [%{"v" => v}] = read!(ctx, cypher, %{"last" => last})

      # ADR-151 §Decision, §Consequences: Pass each version as a string, to the nanosecond
      assert read == held(v, read), "a version #{what} is given digit for digit as the record change was answered"
    end

    assert [%{"v" => %{"nodes" => nodes}}] = read!(ctx, "MATCH v = (:Proposal)-[:PROPOSES]->(:Record {id: 'UC-1'}) RETURN v")

    # ADR-151 §Decision, §Consequences: Pass each version as a string, to the nanosecond
    assert [made, made] == Enum.map(nodes, & &1["properties"]["recorded_at"]), "each version in a path is given digit for digit as the record change was answered"
  end

  defp held(%{} = given, %{} = read), do: Map.new(read, fn {k, v} -> {k, held(given[k], v)} end)
  defp held(given, _), do: given

  test "a datetime read through Cypher is given in UTC, with nine digits and Z", ctx do
    for {datetime, version} <- [
          {"2026-12-22T21:39:28.694951473Z", "2026-12-22T21:39:28.694951473Z"},
          {"2026-12-22T21:39:28.694951474Z", "2026-12-22T21:39:28.694951474Z"},
          {"2026-12-22T23:39:28.694951473+02:00", "2026-12-22T21:39:28.694951473Z"},
          {"2026-12-22T19:09:28.694951473-02:30", "2026-12-22T21:39:28.694951473Z"},
          {"2026-12-22T21:39:28Z", "2026-12-22T21:39:28.000000000Z"},
          {"2026-12-22T21:39:28.69495Z", "2026-12-22T21:39:28.694950000Z"},
          {"2026-12-22T21:39:28.000000001Z", "2026-12-22T21:39:28.000000001Z"},
          {"1970-01-01T00:00:00Z", "1970-01-01T00:00:00.000000000Z"},
          {"1969-12-31T23:59:59.5Z", "1969-12-31T23:59:59.500000000Z"},
          {"1815-12-10T01:00:00.000000001+02:00", "1815-12-09T23:00:00.000000001Z"},
          {"9999-12-31T23:59:59.999999999Z", "9999-12-31T23:59:59.999999999Z"}
        ] do
      # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
      # IO-211: A version file
      assert [%{"v" => version}] == read!(ctx, "RETURN datetime($datetime) AS v", %{"datetime" => datetime}),
             "#{datetime} is given as #{version}"
    end
  end

  # UI-180: The reply that lists a projection's records
  # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
  test "a projection answers by kind, standing or proposed", ctx do
    term = term("?term", %{"title" => "Term"})
    standing!(ctx.writer, [term | use_case_leading_to([term])])
    category = term("?category", %{"title" => "Category"})
    {:ok, _} = propose(ctx.writer, [category | use_case_leading_to([category])])

    assert {200, [%{"id" => "UL-1", "title" => "Term"}]} =
             call(ctx, :get, "/projections/UL")

    assert {200, [%{"id" => "UL-2", "title" => "Category"}]} =
             call(ctx, :get, "/projections/UL?proposed=true")

    assert {200, []} = call(ctx, :get, "/projections/UL?as_of=2000-01-01T00:00:00Z")
  end

  test "the bounded contexts are given each with how many UL terms of it stand, and the UL terms of one by its identifier", ctx do
    lending = draft("BC", "?lending", %{"title" => "Lending"})
    loan = draft("UL", "?loan", %{"title" => "Loan", "cites" => [%{"to" => "?lending", "rel" => "BELONGS_TO"}]})
    renewal = draft("UL", "?renewal", %{"title" => "Renewal", "cites" => [%{"to" => "?lending", "rel" => "BELONGS_TO"}]})
    standing!(ctx.writer, [lending, loan, renewal | use_case_leading_to([loan, renewal])])
    fine = draft("UL", "?fine", %{"title" => "Fine", "cites" => [%{"to" => "BC-1", "rel" => "BELONGS_TO"}]})
    {:ok, _} = propose(ctx.writer, [fine | use_case_leading_to([fine])])

    # UI-180: The reply that lists a projection's records
    assert_match {200, [%{"id" => "BC-1", "title" => "Lending", "terms" => 2}, %{"id" => "BC-99", "terms" => 0}]} = call(ctx, :get, "/projections/BC?terms=true"),
           "each standing bounded context is given with the number of its standing UL terms"

    # UI-180: The reply that lists a projection's records
    assert call(ctx, :get, "/projections/UL?bounded_context=BC-1") == {200, [%{"id" => "UL-1", "title" => "Loan"}, %{"id" => "UL-2", "title" => "Renewal"}]},
           "asked for the UL terms of one, its standing ones are given, lowest number first"

    # UI-180 §3: The reply that lists a projection's records
    assert call(ctx, :get, "/projections/UL?bounded_context=BC-1&proposed=true") == {200, [%{"id" => "UL-3", "title" => "Fine"}]}, "asked for its proposed UL terms, those are"
    # UI-180 §4: The reply that lists a projection's records
    assert call(ctx, :get, "/projections/UL?bounded_context=BC-99") == {200, []}, "a bounded context with no standing UL term gives none"

    for none <- ["BC-7", "UL-1"] do
      # UI-180 §5: The reply that lists a projection's records
      assert call(ctx, :get, "/projections/UL?bounded_context=#{none}") == {404, %{"error" => "no bounded context #{none}"}}, "#{none} is no bounded context"
    end
  end

  test "a UL term whose bounded context was superseded is a UL term of the one it was in at an earlier version, and of the successor since", ctx do
    lending = draft("BC", "?lending", %{"title" => "Lending"})
    loan = draft("UL", "?loan", %{"title" => "Loan", "cites" => [%{"to" => "?lending", "rel" => "BELONGS_TO"}]})
    standing!(ctx.writer, [lending, loan | use_case_leading_to([loan])])
    [%{"v" => before}] = read!(ctx, "MATCH (k:Clock) RETURN k.last AS v")
    standing!(ctx.writer, draft("BC", "?new", %{"title" => "Loans", "supersedes" => ["BC-1"]}), moves: [leading_move("UL-1", "BC-1", "?new")])

    # UI-180: The reply that lists a projection's records
    assert_match {200, [%{"id" => "BC-2", "terms" => 1}, %{"id" => "BC-99", "terms" => 0}]} = call(ctx, :get, "/projections/BC?terms=true"), "the successor has the UL term"

    # UI-180: The reply that lists a projection's records
    # IO-213: A time given to recs-db
    assert_match {200, [%{"id" => "BC-1", "terms" => 1}, %{"id" => "BC-99", "terms" => 0}]} = call(ctx, :get, "/projections/BC?terms=true&as_of=#{before}"), "as of the version before, the one it superseded has it"
    # UI-180: The reply that lists a projection's records
    assert_match {200, [%{"id" => "UL-1"}]} = call(ctx, :get, "/projections/UL?bounded_context=BC-1&as_of=#{before}"), "and its UL terms then are given"
    # UI-180 §5: The reply that lists a projection's records
    assert_match {404, _} = call(ctx, :get, "/projections/UL?bounded_context=BC-2&as_of=#{before}"), "a bounded context made since is none then"
  end

  test "a projection lists a category's standing records lowest number first, one of fewer digits before one of more", ctx do
    # BR-319: A use case leads to each record a proposal adds or would cut off
    use_cases = for n <- 1..10, do: draft("UC", "?uc#{n}", %{"title" => "Use case #{n}", "fields" => %{"level" => "User goal"}})
    standing!(ctx.writer, use_cases)

    assert {200, listed} = call(ctx, :get, "/projections/UC")

    # UI-180: The reply that lists a projection's records
    assert Enum.map(listed, & &1["id"]) == Enum.map(1..10, &"UC-#{&1}"),
           "the projection of UC lists UC-1 to UC-9 before UC-10, in the order of the numbers of their identifiers"
  end

  # UI-184: The reply recs-db gives when the service cannot be reached or fails
  # DD-54: Category
  test "a projection of an unknown kind is not found, naming the kind", ctx do
    assert {404, %{"error" => error}} = call(ctx, :get, "/projections/XYZ")
    assert error =~ "XYZ"
  end

  test "a projection of F, UW or MSG is not found, naming the prefix, as of any prefix that is no category's", ctx do
    for prefix <- ~w(F UW MSG), path <- ["/projections/#{prefix}", "/projections/#{prefix}?proposed=true"] do
      # DD-54: Category
      assert_match {404, %{"error" => error}} = call(ctx, :get, path),
             "#{path} is answered 404, as the projection of a prefix that is no category's"

      assert error =~ prefix, "the answer to #{path} names #{prefix}"
    end
  end

  # UI-130: The reply that names each record standing at one version and not the other
  test "since answers the later version and each record standing at one version and not the other", ctx do
    first = term("?first", %{"title" => "First"})
    {:ok, %{proposal: first}} = propose(ctx.writer, [first | use_case_leading_to([first])])
    {:ok, %{version: before}} = agree(ctx.writer, first)
    term = term("?term", %{"title" => "Term"})
    {:ok, %{proposal: p}} = propose(ctx.writer, [term | use_case_leading_to([term])])
    {:ok, %{version: v}} = agree(ctx.writer, p)

    # UI-130: The reply that names each record standing at one version and not the other
    assert_match {200, %{"version" => ^v, "since" => ^before, "records" => [%{"id" => "UL-2", "title" => "Term", "stands" => true}, %{"id" => "UC-2", "stands" => true}]}} =
             call(ctx, :get, "/since?since=#{URI.encode_www_form(before)}"),
           "since answers 200 with the latest version, and the UL term and the use case that stand since"

    # UI-130 §1: The reply that names each record standing at one version and not the other
    assert_match {200, %{"version" => ^before, "records" => []}} =
             call(ctx, :get, "/since?since=#{URI.encode_www_form(before)}&as_of=#{URI.encode_www_form(before)}"),
           "since answers 200 with no record where the later version given is the other"
  end

  # UI-130 §2: The reply that names each record standing at one version and not the other
  test "since refuses a later version earlier than the other with 422, naming both", ctx do
    assert_match {422, %{"version" => "2026-12-03T00:00:00.100000000Z", "since" => "2026-12-03T00:00:00.200000000Z"}} =
             call(ctx, :get, "/since?since=2026-12-03T00%3A00%3A00.2Z&as_of=2026-12-03T00%3A00%3A00.1Z"),
           "since answers 422 naming both versions where the later is earlier than the other"
  end

  # UI-130: The reply that names each record standing at one version and not the other
  test "since with an empty as_of takes the latest version", ctx do
    term = term("?term", %{"title" => "Term"})
    {:ok, %{proposal: p}} = propose(ctx.writer, [term | use_case_leading_to([term])])
    {:ok, %{version: v}} = agree(ctx.writer, p)

    assert_match {200, %{"version" => ^v, "records" => [%{"id" => "UL-1"}, %{"id" => "UC-1"}]}} =
             call(ctx, :get, "/since?since=2026-12-03T00%3A00%3A00.000000002Z&as_of="),
           "since answers 200 with the latest version where as_of is empty"
  end

  test "since with no version is refused", ctx do
    assert_match {400, %{"error" => "since needs a version"}} = call(ctx, :get, "/since"),
           "since answers 400 where no version is given"
  end

  defp at_offset(ctx, version, offset) do
    [%{"v" => v}] =
      rows!(ctx.conn, "RETURN toString(datetime({datetime: datetime($version), timezone: $offset})) AS v", %{version: version, offset: offset})

    v
  end

  defp with_versions(path, versions) do
    path <> if(path =~ "?", do: "&", else: "?") <> URI.encode_query(versions)
  end

  test "since gives back each version given at another offset, or without its trailing zeros, in UTC with nine digits and Z", ctx do
    for {since, later} <- [
          {"2026-12-03T02:00:00.1+02:00", "2026-12-02T22:00:00.2-02:00"},
          {"2026-12-02T22:00:00.100000000-02:00", "2026-12-03T02:00:00.200000000+02:00"},
          {"2026-12-03T00:00:00.1Z", "2026-12-03T00:00:00.2Z"}
        ] do
      # UI-130: The reply that names each record standing at one version and not the other
      # IO-211: A version file
      assert {200, %{"since" => "2026-12-03T00:00:00.100000000Z", "version" => "2026-12-03T00:00:00.200000000Z", "records" => []}} ==
               call(ctx, :get, with_versions("/since", since: since, as_of: later)),
             "since #{since} and as of #{later} are given back in UTC with nine digits and Z"

      # UI-130 §2: The reply that names each record standing at one version and not the other
      # IO-211: A version file
      assert {422, %{"since" => "2026-12-03T00:00:00.200000000Z", "version" => "2026-12-03T00:00:00.100000000Z"}} ==
               call(ctx, :get, with_versions("/since", since: later, as_of: since)),
             "#{since} is answered as earlier than #{later}, each in UTC with nine digits and Z"
    end
  end

  test "since given one version in two spellings finds no record, and calls neither earlier than the other", ctx do
    term = term("?term", %{"title" => "Term"})
    {:ok, %{proposal: p}} = propose(ctx.writer, [term | use_case_leading_to([term])])
    {:ok, %{version: v}} = agree(ctx.writer, p)

    for offset <- ["-02:00", "+02:00"], spelled = at_offset(ctx, v, offset), {since, later} <- [{spelled, v}, {v, spelled}] do
      # UI-130 §1: The reply that names each record standing at one version and not the other
      # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
      assert {200, %{"since" => v, "version" => v, "records" => []}} == call(ctx, :get, with_versions("/since", since: since, as_of: later)),
             "since #{since} as of #{later} names one version, and no record"
    end
  end

  test "each read as of the version of a record change, given at another offset, holds that record change", ctx do
    library!(ctx.writer)
    step = "The library refuses a reserved book of a [[?loan][loan]]."

    renew =
      renew_successor(%{"text" => "5. #{step}\n", "sections" => [%{"kind" => "Step", "key" => "5", "text" => step}],
                        "cites" => [%{"to" => "?loan", "rel" => "USES", "from" => "5"}]})

    extend = draft("UC", "?extend", %{"title" => "Extend a loan", "cites" => [%{"to" => "UC-1"}]})
    {:ok, %{version: made, proposal: p}} = propose(ctx.writer, [renew, extend, term("?loan", %{"title" => "Loan"})], moves: [return_move()])
    {:ok, %{version: agreed}} = agree(ctx.writer, p)
    offsets = for offset <- ["-02:00", "+02:00"], do: at_offset(ctx, agreed, offset)

    for path <- ~w(/records/UC-3 /records/UC-2 /records/UC-2/context /records/UC-2/cites /records/UC-3/cited-by /records/UL-1/uses
                   /records/UC-1/lineage /search?q=reserved /projections/UC /checks/citations) do
      {200, before} = call(ctx, :get, with_versions(path, as_of: made))
      {200, held} = call(ctx, :get, with_versions(path, as_of: agreed))

      # ADR-204 §Consequences: Write each record change under a version of its own
      assert held != before, "#{path} as of the version of the agreement holds the agreement"

      for spelled <- offsets do
        # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
        # ADR-204 §Consequences: Write each record change under a version of its own
        assert {200, held} == call(ctx, :get, with_versions(path, as_of: spelled)),
               "#{path} as of #{spelled} holds the agreement, as it does as of #{agreed}"
      end
    end

    {200, since} = call(ctx, :get, with_versions("/since", since: made, as_of: agreed))

    # UI-130: The reply that names each record standing at one version and not the other
    assert ["UL-1", "UC-1", "UC-3", "UC-4"] == Enum.map(since["records"], & &1["id"]),
           "since the proposal was made, as of the version of the agreement, names each record the agreement had stand or no longer stand"

    for spelled <- offsets do
      # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
      # ADR-204 §Consequences: Write each record change under a version of its own
      assert {200, since} == call(ctx, :get, with_versions("/since", since: made, as_of: spelled)),
             "since as of #{spelled} holds the agreement, as it does as of #{agreed}"
    end
  end

  test "a version Relate's datetime does not read, or an empty one, is given to each read as it is", ctx do
    library!(ctx.writer)

    for version <- ["", "2026-13-40", "garbage"] do
      for path <- ~w(/records/UC-2 /records/UC-2/context /records/UC-2/cites /records/UC-1/cited-by /records/UC-1/uses /records/UC-1/lineage
                     /search?q=book /projections/UC /checks/citations) do
        # UI-184: The reply recs-db gives when the service cannot be reached or fails
        assert_raise RuntimeError, "type error: cannot parse localdatetime '#{version}'", fn ->
          call(ctx, :get, with_versions(path, as_of: version))
        end
      end

      for {path, status, said} <- [
            {"/records/UC-99", 404, "no record UC-99"},
            {"/search", 400, "search needs q"},
            {"/since", 400, "since needs a version"},
            {"/proposals", 400, "proposals are read only as they are now"}
          ] do
        assert {status, %{"error" => said}} == call(ctx, :get, with_versions(path, as_of: version)),
               "#{path} as of #{inspect(version)} is answered #{status}, saying #{said}"
      end
    end

    for {since, later, unread} <- [{"garbage", "", "garbage"}, {"2026-13-40", "2026-12-03", "2026-13-40"}, {"2026-12-03", "2026-13-40", "2026-13-40"}] do
      # UI-184: The reply recs-db gives when the service cannot be reached or fails
      assert_raise RuntimeError, "type error: cannot parse localdatetime '#{unread}'", fn ->
        call(ctx, :get, with_versions("/since", since: since, as_of: later))
      end
    end

    for path <- ["/since?since=", "/since?since[]=2026-12-03", "/since?since[year]=2026"] do
      assert {400, %{"error" => "since needs a version"}} == call(ctx, :get, path), "#{path} is answered 400, saying since needs a version"
    end
  end

  # IO-197: The service's answer to a record change
  # ADR-151 §Decision: Pass each version as a string, to the nanosecond
  test "a proposal operation is answered with its version, proposal and identifiers", ctx do
    assert {200, %{"version" => v, "proposal" => "TRF-1", "title" => "Define a quote", "ids" => %{"?q" => "UL-1"}}} =
             call(ctx, :post, "/changes", %{
               "op" => "propose", "title" => "Define a quote", "source" => "?q",
               "records" => [term("?q", %{"title" => "Quote", "text" => "A price."}) | use_case_leading_to([term("?q")])]
             })

    assert v =~ ~r/\.\d{9}Z$/
  end

  # BR-309: A file or object not wholly in its form is refused whole
  # BR-211 §2: A proposal has a title
  # IO-197 §malformed: The service's answer to a record change
  test "a malformed proposal operation says where", ctx do
    assert {400, %{"malformed" => [%{"at" => "change.title"}]}} =
             call(ctx, :post, "/changes", %{"op" => "propose", "source" => "?q", "records" => [%{"handle" => "?q", "kind" => "UL", "title" => "Q", "text" => "Q"}]})
  end

  # UI-184: The reply recs-db gives when the service cannot be reached or fails
  test "an unknown path is not found", ctx do
    assert {404, %{"error" => _}} = call(ctx, :get, "/nowhere")
  end

  # UC-311 §6: Agree to a proposal
  test "an agreement's answer carries what now needs attention", ctx do
    {200, %{"proposal" => p}} = call(ctx, :post, "/changes", %{"op" => "propose", "title" => "T", "source" => "?a", "records" => [term("?a") | use_case_leading_to([term("?a")])]})
    assert {200, %{"version" => _, "proposal" => ^p, "attention" => []}} = call(ctx, :post, "/changes", %{"op" => "agree", "proposal" => p})
  end

  # IO-197 §abandoned: The service's answer to a record change
  test "an abandonment's answer names the records it abandoned", ctx do
    {200, %{"proposal" => p}} = call(ctx, :post, "/changes", %{"op" => "propose", "title" => "T", "source" => "?a", "records" => [term("?a") | use_case_leading_to([term("?a")])]})
    assert {200, %{"abandoned" => [%{"id" => "UL-1", "title" => "Title of ?a"}, %{"id" => "UC-1", "title" => "Title of ?use-case"}]}} = call(ctx, :post, "/changes", %{"op" => "abandon", "proposal" => p})
  end

  # UI-185: The reply that shows a record
  test "a shown record names its proposals", ctx do
    {200, %{"proposal" => p}} = call(ctx, :post, "/changes", %{"op" => "propose", "title" => "T", "source" => "?a", "records" => [term("?a") | use_case_leading_to([term("?a")])]})
    assert {200, %{"proposals" => [%{"id" => ^p, "rel" => "PROPOSES"}]}} = call(ctx, :get, "/records/UL-1")
  end

  # IO-220 §moved: A review file
  test "a proposal is shown with the edges it moves", ctx do
    _ = library!(ctx.writer)
    {:ok, _} = propose(ctx.writer, renew_successor(), moves: [return_move()])
    assert {200, %{"moves" => [%{"record" => "UC-2", "to" => "UC-1", "successor" => "UC-3", "sections" => ["5"]}]}} = call(ctx, :get, "/proposals/TRF-2")
  end

  defp define_a_loan(records) do
    %{"op" => "propose", "title" => "Define a loan", "source" => "?loan", "records" => records ++ use_case_leading_to(records)}
  end

  # BR-309 §7: A file or object not wholly in its form is refused whole
  # IO-197: The service's answer to a record change
  test "the one where the object sent holds a member the service does not read", ctx do
    body = Map.put(define_a_loan([term("?loan", %{"title" => "Loan"})]), "retire", [%{"id" => "BC-99", "reason" => "Gone."}])

    # BR-309 §7: A file or object not wholly in its form is refused whole
    # IO-197: The service's answer to a record change
    assert {400, %{"malformed" => [%{"at" => "change.retire", "problem" => "no member the service reads"}]}} ==
             call(ctx, :post, "/changes", body),
           "the service refuses the whole object, answering that change.retire is no member it reads"

    # BR-309 §7: A file or object not wholly in its form is refused whole
    assert {200, []} == call(ctx, :get, "/proposals"), "the service makes no proposal"
    # BR-309 §7: A file or object not wholly in its form is refused whole
    assert {200, []} == call(ctx, :get, "/projections/UL?proposed=true"), "the service writes no record"
  end

  # BR-309 §8: A file or object not wholly in its form is refused whole
  # DD-64 §v5: Proposal
  test "the one where a value breaks an invariant", ctx do
    loan = term("?loan", %{"title" => "Loan", "cites" => [%{"to" => "?due-date", "rel" => "USES"}]})

    # BR-309 §8: A file or object not wholly in its form is refused whole
    # DD-64 §v5: Proposal
    assert {400, %{"malformed" => [%{"at" => "change.records[0].cites[1].to",
                                     "problem" => "each handle an edge names is the handle of one of the proposal's records"}]}} ==
             call(ctx, :post, "/changes", define_a_loan([loan])),
           "the service refuses the whole object, naming the invariant ?due-date breaks"

    # BR-309 §8: A file or object not wholly in its form is refused whole
    assert {200, []} == call(ctx, :get, "/proposals"), "the service makes no proposal"
    # BR-309 §8: A file or object not wholly in its form is refused whole
    assert {200, []} == call(ctx, :get, "/projections/UL?proposed=true"), "the service writes no record"
  end

  defp dry_run(body), do: Map.put(body, "dry_run", true)

  for kind <- ~w(Trigger Requirement), {sent, dry_run} <- [{"sent", false}, {"sent as a dry run", true}] do
    # BR-309: A file or object not wholly in its form is refused whole
    # IO-197: The service's answer to a record change
    test "a proposal holding a section of kind #{kind}, #{sent}, is malformed at that section's kind, and nothing is written", ctx do
      lend = draft("UC", "?lend", %{"title" => "Lend a book", "sections" => [%{"kind" => unquote(kind), "key" => "1", "text" => "A borrower asks for a book."}]})
      body = %{"op" => "propose", "title" => "Lend a book", "source" => "?lend", "records" => [lend]}

      # IO-230: A proposal as sent to the service
      # BR-309: A file or object not wholly in its form is refused whole
      # IO-197: The service's answer to a record change
      assert {400, %{"malformed" => [%{"at" => "change.records[0].sections[0].kind",
                                       "problem" => "one of Step, Extension, Variation, Interest, Example, Violation, Section"}]}} ==
               call(ctx, :post, "/changes", if(unquote(dry_run), do: dry_run(body), else: body)),
             "the service refuses the whole object, naming the kind of the section of kind #{unquote(kind)}"

      # BR-309: A file or object not wholly in its form is refused whole
      assert {200, []} == call(ctx, :get, "/proposals"), "the service makes no proposal"
      # BR-309: A file or object not wholly in its form is refused whole
      assert {200, []} == call(ctx, :get, "/projections/UC?proposed=true"), "the service writes no record"
    end
  end

  # UC-312 §var 2: Send a proposal
  # ADR-169 §Consequences: Hold the write rules in the records service
  test "a proposal the write rules keep, sent as a dry run, is answered that it would be made, and nothing is written", ctx do
    body = define_a_loan([term("?loan", %{"title" => "Loan"})])

    # UC-312 §var 2: Send a proposal
    # IO-197: The service's answer to a record change
    assert_match {200, %{"version" => version, "dry_run" => true} = answer} = call(ctx, :post, "/changes", dry_run(body)),
           "the service answers that it would make the proposal, at a version"

    # IO-197: The service's answer to a record change
    assert answer == %{"version" => version, "dry_run" => true}, "the answer holds the version and dry_run alone, no identifier drawn"
    # UC-312 §var 2: Send a proposal
    assert {200, []} == call(ctx, :get, "/proposals"), "the service makes no proposal"
    # UC-312 §var 2: Send a proposal
    assert {200, []} == call(ctx, :get, "/projections/UL?proposed=true"), "the service writes no UL term"
    # UC-312 §var 2: Send a proposal
    assert {200, []} == call(ctx, :get, "/projections/UC?proposed=true"), "the service writes no use case"

    # UC-312 §2, §var 2: Send a proposal
    assert_match {200, %{"proposal" => "TRF-1", "ids" => %{"?loan" => "UL-1", "?use-case" => "UC-1"}}} = call(ctx, :post, "/changes", body),
           "the proposal sent after the dry run is made as TRF-1, drawing UL-1 and UC-1, as the dry run drew no identifier"
  end

  # UC-312 §var 2: Send a proposal
  # BR-319 §2: A use case leads to each record a proposal adds or would cut off
  test "a proposal of a rule no use case leads to, sent as a dry run, is answered with the refusal sending gives, and nothing is written", ctx do
    body = %{"op" => "propose", "title" => "Fine late books", "source" => "?late", "records" => [draft("BR", "?late", %{"title" => "A late book is fined"})]}
    refusal = %{"refused" => [%{"rule" => "a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off", "title" => "A use case leads to each record a proposal adds or would cut off", "rows" => [%{"record" => "?late"}]}]}

    # UC-312 §var 2: Send a proposal
    # BR-319 §2: A use case leads to each record a proposal adds or would cut off
    # IO-197: The service's answer to a record change
    assert {409, refusal} == call(ctx, :post, "/changes", dry_run(body)),
           "the dry run is answered 409, refused for ?late alone, to which no use case would lead"

    # UC-312 §var 2: Send a proposal
    assert {200, []} == call(ctx, :get, "/proposals"), "the service makes no proposal"
    # UC-312 §var 2: Send a proposal
    assert {200, []} == call(ctx, :get, "/projections/BR?proposed=true"), "the service writes no business rule"

    # UC-312 §var 2: Send a proposal
    # ADR-169 §Consequences: Hold the write rules in the records service
    assert {409, refusal} == call(ctx, :post, "/changes", body), "sending the proposal gives the same refusal as the dry run"
  end

  # UI-184: The reply recs-db gives when the service cannot be reached or fails
  test "a read that fails is answered with why" do
    conn = conn(:get, "/search?q=loan")
    catch_exit(Web.call(conn, Web.init(relate: :no_such_pool)))
    assert {500, _, answer} = sent_resp(conn)
    assert JSON.decode!(answer)["error"] =~ "no_such_pool", "it says why"
  end

  # UC-312 §var 2: Send a proposal
  # BR-315 §2: A proposed record's text cites a record with no words of its own
  test "a proposal whose record's text cites a rule with words of its own, sent as a dry run, is answered with the refusal sending gives, and nothing is written", ctx do
    %{"?late" => "BR-1", "?fine" => "UC-1"} = late_book_fined!(ctx.writer)
    body = %{"op" => "propose", "title" => "Fine a late book", "source" => "?fine", "records" => [fine_successor("UC-1", "BR-1", "[[BR-1][the fine rule]]")]}
    refusal = %{"refused" => [%{"rule" => "a_proposed_records_text_cites_a_record_with_no_words_of_its_own", "title" => "A proposed record's text cites a record with no words of its own",
                                "rows" => [%{"record" => "?fine", "section" => "2", "cited" => "BR-1"}]}]}
    {200, proposals} = call(ctx, :get, "/proposals")

    # UC-312 §var 2: Send a proposal
    # BR-315 §2: A proposed record's text cites a record with no words of its own
    # IO-197: The service's answer to a record change
    assert {409, refusal} == call(ctx, :post, "/changes", dry_run(body)),
           "the dry run is answered 409, refused for ?fine alone, whose step 2 cites BR-1 with words of its own"

    # UC-312 §var 2: Send a proposal
    assert {200, proposals} == call(ctx, :get, "/proposals"), "the service makes no proposal"
    # UC-312 §var 2: Send a proposal
    assert {200, []} == call(ctx, :get, "/projections/UC?proposed=true"), "the service writes no use case"

    # UC-312 §var 2: Send a proposal
    # ADR-169 §Consequences: Hold the write rules in the records service
    assert {409, refusal} == call(ctx, :post, "/changes", body), "sending the proposal gives the same refusal as the dry run"
  end

  # UC-312 §var 2: Send a proposal
  # BR-319: A use case leads to each record a proposal adds or would cut off
  test "a revision adding a rule no use case leads to, sent as a dry run, is answered with the refusal revising gives, the proposal as it was", ctx do
    lasts = draft("BR", "?14", %{"title" => "A loan lasts 14 days"})
    {200, %{"proposal" => "TRF-1"}} = call(ctx, :post, "/changes", %{"op" => "propose", "title" => "Lend a book", "source" => "?14", "records" => [lasts | use_case_leading_to([lasts], "?lend")]})
    {200, proposal} = call(ctx, :get, "/proposals/TRF-1")
    body = %{"op" => "revise", "proposal" => "TRF-1", "records" => [draft("BR", "?late", %{"title" => "A late book is fined"})]}
    refusal = %{"refused" => [%{"rule" => "a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off", "title" => "A use case leads to each record a proposal adds or would cut off", "rows" => [%{"record" => "?late"}]}]}

    # UC-312 §var 2: Send a proposal
    # BR-319: A use case leads to each record a proposal adds or would cut off
    # IO-197: The service's answer to a record change
    assert {409, refusal} == call(ctx, :post, "/changes", dry_run(body)),
           "the dry run of the revision is answered 409, refused for ?late alone, to which no use case would lead"

    # UC-312 §var 2: Send a proposal
    assert {200, proposal} == call(ctx, :get, "/proposals/TRF-1"), "TRF-1 is as it was"
    # UC-312 §var 2: Send a proposal
    assert {404, %{"error" => "no record BR-2"}} == call(ctx, :get, "/records/BR-2"), "the service writes no business rule for ?late"

    # UC-312 §var 2: Send a proposal
    # ADR-169 §Consequences: Hold the write rules in the records service
    assert {409, refusal} == call(ctx, :post, "/changes", body), "revising gives the same refusal as the dry run"
  end
end
