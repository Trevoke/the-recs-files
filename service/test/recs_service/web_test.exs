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

    conn = Web.call(conn, Web.init(writer: ctx.writer, relate: ctx.conn))
    {conn.status, JSON.decode!(conn.resp_body)}
  end

  defp propose_body(kind, handle, extra \\ %{}),
    do: %{"op" => "propose", "title" => "A proposal", "source" => handle, "records" => [if(kind == "UL", do: term(handle, extra), else: draft(kind, handle, extra))]}

  test "a record change is applied and answered with its stamp", ctx do
    assert {200, %{"version" => version}} = call(ctx, :post, "/changes", propose_body("UL", "?term"))

    assert version =~ ~r/\.\d{9}Z$/
  end

  test "a refused record change names each broken rule", ctx do
    assert {409, %{"refused" => [%{"rule" => "referenced_record_exists"}]}} =
             call(ctx, :post, "/changes", propose_body("UL", "?term", %{"cites" => [%{"to" => "BR-404"}]}))
  end

  test "a malformed record change says where", ctx do
    assert {400, %{"malformed" => [%{"at" => "change.op"} | _]}} =
             call(ctx, :post, "/changes", %{"op" => "x"})

    assert {400, %{"malformed" => _}} = call(ctx, :post, "/changes", %{"nope" => 1})
  end

  test "a list of record-level operations is no record change", ctx do
    assert {400, %{"malformed" => [%{"at" => "body"}]}} =
             call(ctx, :post, "/changes", %{"ops" => [%{"op" => "accept", "id" => "UL-1"}]})
  end

  test "a dry run is answered and writes nothing", ctx do
    assert {200, %{"dry_run" => true}} =
             call(ctx, :post, "/changes", Map.put(propose_body("UL", "?term"), "dry_run", true))

    assert {404, _} = call(ctx, :get, "/records/UL-1")
  end

  test "a record is shown, as of now or as of a stamp", ctx do
    standing!(ctx.writer, term("?term", %{"title" => "Term"}))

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

  test "named reads answer by path", ctx do
    standing!(ctx.writer, term("?term", %{"title" => "Term"}))

    standing!(ctx.writer, draft("BR", "?rule", %{"text" => "A [[UL-1][word]].", "cites" => [%{"to" => "UL-1", "rel" => "USES"}]}))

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
    assert {200, []} = call(ctx, :get, "/checks/citations")
  end

  test "a Cypher read answers rows and writes nothing", ctx do
    assert {200, %{"rows" => [%{"n" => 1}]}} =
             call(ctx, :post, "/read", %{"cypher" => "MATCH (r:Record) RETURN count(r) AS n"})

    assert {200, _} = call(ctx, :post, "/read", %{"cypher" => "CREATE (:Record {id:'X'})"})

    assert {200, %{"rows" => [%{"n" => 1}]}} =
             call(ctx, :post, "/read", %{"cypher" => "MATCH (r:Record) RETURN count(r) AS n"})

    assert {400, %{"error" => _}} = call(ctx, :post, "/read", %{"cypher" => "THIS IS NOT CYPHER"})
  end

  test "a temporal value read through Cypher comes back as a string", ctx do
    assert {200, %{"rows" => [%{"t" => t}]}} =
             call(ctx, :post, "/read", %{"cypher" => "MATCH (k:Clock) RETURN k.last AS t"})

    assert is_binary(t)
  end

  test "a projection answers by kind, standing or proposed", ctx do
    standing!(ctx.writer, term("?term", %{"title" => "Term"}))
    {:ok, _} = propose(ctx.writer, term("?category", %{"title" => "Category"}))

    assert {200, [%{"id" => "UL-1", "title" => "Term"}]} =
             call(ctx, :get, "/projections/UL")

    assert {200, [%{"id" => "UL-2", "title" => "Category"}]} =
             call(ctx, :get, "/projections/UL?proposed=true")

    assert {200, []} = call(ctx, :get, "/projections/UL?as_of=2000-01-01T00:00:00Z")
  end

  test "a projection lists a category's standing records lowest number first, one of fewer digits before one of more", ctx do
    # BR-245: A use case leads to each record a proposal adds or would cut off
    use_cases = for n <- 1..10, do: draft("UC", "?uc#{n}", %{"title" => "Use case #{n}", "fields" => %{"level" => "User goal"}})
    standing!(ctx.writer, use_cases)

    assert {200, listed} = call(ctx, :get, "/projections/UC")

    # UI-112: The reply that lists a projection's records
    assert Enum.map(listed, & &1["id"]) == Enum.map(1..10, &"UC-#{&1}"),
           "the projection of UC lists UC-1 to UC-9 before UC-10, in the order of the numbers of their identifiers"
  end

  test "a projection of an unknown kind is not found, naming the kind", ctx do
    assert {404, %{"error" => error}} = call(ctx, :get, "/projections/XYZ")
    assert error =~ "XYZ"
  end

  # UI-109: The reply that names each record standing at one version and not the other
  test "since answers the later version and each record standing at one version and not the other", ctx do
    {:ok, %{proposal: first}} = propose(ctx.writer, term("?first", %{"title" => "First"}))
    {:ok, %{version: before}} = agree(ctx.writer, first)
    {:ok, %{proposal: p}} = propose(ctx.writer, term("?term", %{"title" => "Term"}))
    {:ok, %{version: v}} = agree(ctx.writer, p)

    # UI-109: The reply that names each record standing at one version and not the other
    assert {200, %{"version" => ^v, "since" => ^before, "records" => [%{"id" => "UL-2", "title" => "Term", "stands" => true}]}} =
             call(ctx, :get, "/since?since=#{URI.encode_www_form(before)}"),
           "since answers 200 with the latest version and the record that stands since"

    # UI-109: The reply that names each record standing at one version and not the other
    assert {200, %{"version" => ^before, "records" => []}} =
             call(ctx, :get, "/since?since=#{URI.encode_www_form(before)}&as_of=#{URI.encode_www_form(before)}"),
           "since answers 200 with no record where the later version given is the other"
  end

  # UI-109: The reply that names each record standing at one version and not the other
  test "since refuses a later version earlier than the other with 422, naming both", ctx do
    assert {422, %{"version" => "2026-12-03T00:00:00.100000000Z", "since" => "2026-12-03T00:00:00.200000000Z"}} =
             call(ctx, :get, "/since?since=2026-12-03T00%3A00%3A00.2Z&as_of=2026-12-03T00%3A00%3A00.1Z"),
           "since answers 422 naming both versions where the later is earlier than the other"
  end

  # UI-109: The reply that names each record standing at one version and not the other
  test "since with an empty as_of takes the latest version", ctx do
    {:ok, %{proposal: p}} = propose(ctx.writer, term("?term", %{"title" => "Term"}))
    {:ok, %{version: v}} = agree(ctx.writer, p)

    assert {200, %{"version" => ^v, "records" => [%{"id" => "UL-1"}]}} =
             call(ctx, :get, "/since?since=2026-12-03T00%3A00%3A00.000000002Z&as_of="),
           "since answers 200 with the latest version where as_of is empty"
  end

  test "since with no version is refused", ctx do
    assert {400, %{"error" => "since needs a version"}} = call(ctx, :get, "/since"),
           "since answers 400 where no version is given"
  end

  # ADR-109 §Decision: Send each record change as its smallest unique representation
  # ADR-100 §Decision: Pass each version between the service and its clients as a string, to the nanosecond
  test "a proposal operation is answered with its version, proposal and identifiers", ctx do
    assert {200, %{"version" => v, "proposal" => "TRF-1", "title" => "Define a quote", "ids" => %{"?q" => "UL-1"}}} =
             call(ctx, :post, "/changes", %{
               "op" => "propose", "title" => "Define a quote", "source" => "?q",
               "records" => [term("?q", %{"title" => "Quote", "text" => "A price."})]
             })

    assert v =~ ~r/\.\d{9}Z$/
  end

  test "a malformed proposal operation says where", ctx do
    assert {400, %{"malformed" => [%{"at" => "change.title"}]}} =
             call(ctx, :post, "/changes", %{"op" => "propose", "source" => "?q", "records" => [%{"handle" => "?q", "kind" => "UL", "title" => "Q", "text" => "Q"}]})
  end

  test "an unknown path is not found", ctx do
    assert {404, %{"error" => _}} = call(ctx, :get, "/nowhere")
  end

  # UC-109 §6: Agree to a proposal
  test "an agreement's answer carries what now needs attention", ctx do
    {200, %{"proposal" => p}} = call(ctx, :post, "/changes", %{"op" => "propose", "title" => "T", "source" => "?a", "records" => [term("?a")]})
    assert {200, %{"version" => _, "proposal" => ^p, "attention" => []}} = call(ctx, :post, "/changes", %{"op" => "agree", "proposal" => p})
  end

  test "an abandonment's answer names the records it abandoned", ctx do
    {200, %{"proposal" => p}} = call(ctx, :post, "/changes", %{"op" => "propose", "title" => "T", "source" => "?a", "records" => [term("?a")]})
    assert {200, %{"abandoned" => [%{"id" => "UL-1", "title" => "Title of ?a"}]}} = call(ctx, :post, "/changes", %{"op" => "abandon", "proposal" => p})
  end

  test "a shown record names its proposals", ctx do
    {200, %{"proposal" => p}} = call(ctx, :post, "/changes", %{"op" => "propose", "title" => "T", "source" => "?a", "records" => [term("?a")]})
    assert {200, %{"proposals" => [%{"id" => ^p, "rel" => "PROPOSES"}]}} = call(ctx, :get, "/records/UL-1")
  end

  # UI-37: The reply that shows a proposal
  test "a proposal is shown with the edges it moves", ctx do
    _ = library!(ctx.writer)
    {:ok, _} = propose(ctx.writer, renew_successor(), moves: [return_move()])
    assert {200, %{"moves" => [%{"record" => "UC-2", "to" => "UC-1", "successor" => "UC-3", "sections" => ["5"]}]}} = call(ctx, :get, "/proposals/TRF-2")
  end
end
