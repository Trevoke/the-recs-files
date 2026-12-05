defmodule RecsService.WebTest do
  use RecsService.RelateCase, async: false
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

  defp propose_op(id, extra \\ %{}), do: %{"op" => "propose", "record" => record(id, extra)}

  test "a record change is applied and answered with its stamp", ctx do
    assert {200, %{"stamp" => stamp}} =
             call(ctx, :post, "/changes", %{"ops" => [propose_op("UL-20261015-jvrn")]})

    assert stamp =~ ~r/\.\d{9}Z$/
  end

  test "a refused record change names each broken rule", ctx do
    assert {409,
            %{"refused" => [%{"rule" => "identifier_form", "rows" => [%{"record" => "UL-bad"}]}]}} =
             call(ctx, :post, "/changes", %{"ops" => [propose_op("UL-bad")]})
  end

  test "a malformed record change says where", ctx do
    assert {400, %{"malformed" => [%{"at" => "ops[0]"} | _]}} =
             call(ctx, :post, "/changes", %{"ops" => [%{"op" => "x"}]})

    assert {400, %{"malformed" => _}} = call(ctx, :post, "/changes", %{"nope" => 1})
  end

  test "a dry run is answered and writes nothing", ctx do
    assert {200, %{"dry_run" => true}} =
             call(ctx, :post, "/changes", %{
               "ops" => [propose_op("UL-20261015-jvrn")],
               "dry_run" => true
             })

    assert {404, _} = call(ctx, :get, "/records/UL-20261015-jvrn")
  end

  test "a record is shown, as of now or as of a stamp", ctx do
    :ok = standing!(ctx.writer, record("UL-20261015-jvrn", %{"title" => "Term"}))

    assert {200,
            %{"record" => %{"title" => "Term"}, "status" => "Accepted", "history" => [first, _]}} =
             call(ctx, :get, "/records/UL-20261015-jvrn")

    assert {200, %{"status" => "Proposed"}} =
             call(
               ctx,
               :get,
               "/records/UL-20261015-jvrn?as_of=#{URI.encode_www_form(first["at"])}"
             )
  end

  test "named reads answer by path", ctx do
    :ok = standing!(ctx.writer, record("UL-20261015-jvrn", %{"title" => "Term"}))

    :ok =
      standing!(
        ctx.writer,
        record("BR-20261128-aaaa", %{"cites" => [%{"to" => "UL-20261015-jvrn", "rel" => "USES"}]})
      )

    assert {200, [%{"from" => "BR-20261128-aaaa"}]} =
             call(ctx, :get, "/records/UL-20261015-jvrn/uses")

    assert {200, [%{"from" => "BR-20261128-aaaa"}]} =
             call(ctx, :get, "/records/UL-20261015-jvrn/cited-by")

    assert {200, [%{"to" => "UL-20261015-jvrn"}]} =
             call(ctx, :get, "/records/BR-20261128-aaaa/cites")

    assert {200, %{"predecessors" => [], "successors" => []}} =
             call(ctx, :get, "/records/BR-20261128-aaaa/lineage")

    assert {200, %{"cited" => [%{"id" => "UL-20261015-jvrn"}]}} =
             call(ctx, :get, "/records/BR-20261128-aaaa/context")

    assert {200, [%{"id" => "UL-20261015-jvrn"}]} = call(ctx, :get, "/search?q=term")
    assert {200, []} = call(ctx, :get, "/checks/citations")
  end

  test "a Cypher read answers rows and writes nothing", ctx do
    assert {200, %{"rows" => [%{"n" => 0}]}} =
             call(ctx, :post, "/read", %{"cypher" => "MATCH (r:Record) RETURN count(r) AS n"})

    assert {200, _} = call(ctx, :post, "/read", %{"cypher" => "CREATE (:Record {id:'X'})"})

    assert {200, %{"rows" => [%{"n" => 0}]}} =
             call(ctx, :post, "/read", %{"cypher" => "MATCH (r:Record) RETURN count(r) AS n"})

    assert {400, %{"error" => _}} = call(ctx, :post, "/read", %{"cypher" => "THIS IS NOT CYPHER"})
  end

  test "a temporal value read through Cypher comes back as a string", ctx do
    assert {200, %{"rows" => [%{"t" => t}]}} =
             call(ctx, :post, "/read", %{"cypher" => "MATCH (k:Clock) RETURN k.last AS t"})

    assert is_binary(t)
  end

  test "a projection answers by kind, standing or proposed", ctx do
    :ok = standing!(ctx.writer, record("UL-20261015-jvrn", %{"title" => "Term"}))
    {:ok, _} = propose(ctx.writer, record("UL-20261015-3avc", %{"title" => "Category"}))

    assert {200, [%{"id" => "UL-20261015-jvrn", "title" => "Term"}]} =
             call(ctx, :get, "/projections/UL")

    assert {200, [%{"id" => "UL-20261015-3avc", "title" => "Category"}]} =
             call(ctx, :get, "/projections/UL?proposed=true")

    assert {200, []} = call(ctx, :get, "/projections/UL?as_of=2000-01-01T00:00:00Z")
  end

  test "a projection of an unknown kind is not found, naming the kind", ctx do
    assert {404, %{"error" => error}} = call(ctx, :get, "/projections/XYZ")
    assert error =~ "XYZ"
  end

  # ADR-20261204-3ayh §Decision: Send each record change as its smallest unique representation
  # ADR-20261203-462c §Decision: Pass each version between the service and its clients as a string, to the nanosecond
  test "a proposal operation is answered with its version, proposal and identifiers", ctx do
    assert {200, %{"version" => v, "proposal" => "TRF-1", "title" => "Define a quote", "ids" => %{"?q" => "UL-1"}}} =
             call(ctx, :post, "/changes", %{
               "op" => "propose", "title" => "Define a quote",
               "records" => [%{"handle" => "?q", "kind" => "UL", "title" => "Quote", "text" => "A price."}]
             })

    assert v =~ ~r/\.\d{9}Z$/
  end

  test "a malformed proposal operation says where", ctx do
    assert {400, %{"malformed" => [%{"at" => "change.title"}]}} =
             call(ctx, :post, "/changes", %{"op" => "propose", "records" => [%{"handle" => "?q", "kind" => "UL", "title" => "Q", "text" => "Q"}]})
  end

  test "an unknown path is not found", ctx do
    assert {404, %{"error" => _}} = call(ctx, :get, "/nowhere")
  end
end
