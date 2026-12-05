defmodule RecsService.RelateCase do
  use ExUnit.CaseTemplate

  using do
    quote do
      import RecsService.RelateCase
    end
  end

  setup do
    dir =
      Path.join(
        System.tmp_dir!(),
        "recs-test-#{Base.encode16(:crypto.strong_rand_bytes(8), case: :lower)}"
      )

    store = Path.join(dir, "store")
    File.mkdir_p!(dir)
    port = free_port()

    relate =
      start_supervised!(
        {RecsService.RelateProcess,
         bin: RecsService.Config.relate_bin(), store: store, port: port, name: nil}
      )

    conn = start_supervised!({RecsService.Relate, address: "bolt://127.0.0.1:#{port}", name: nil})
    :ok = RecsService.Schema.ensure(conn)
    writer = start_supervised!({RecsService.Writer, conn: conn, name: nil})

    on_exit(fn -> File.rm_rf(dir) end)
    %{conn: conn, writer: writer, relate: relate, store: store, port: port}
  end

  def free_port do
    {:ok, socket} = :gen_tcp.listen(0, [:binary, active: false, reuseaddr: true])
    {:ok, port} = :inet.port(socket)
    :gen_tcp.close(socket)
    port
  end

  def draft(kind, handle, overrides \\ %{}) do
    Map.merge(
      %{"handle" => handle, "kind" => kind, "title" => "Title of #{handle}", "text" => "Text of #{handle}"},
      overrides
    )
  end

  def propose(writer, records, opts \\ []) do
    RecsService.Writer.apply_change(
      writer,
      %{
        "op" => "propose",
        "title" => Keyword.get(opts, :title, "A proposal"),
        "records" => List.wrap(records),
        "retires" => Keyword.get(opts, :retires, [])
      },
      Keyword.take(opts, [:dry_run])
    )
  end

  def revise(writer, proposal, changes, opts \\ []) when is_binary(proposal),
    do: RecsService.Writer.apply_change(writer, Map.merge(%{"op" => "revise", "proposal" => proposal}, changes), opts)

  def agree(writer, proposal), do: RecsService.Writer.apply_change(writer, %{"op" => "agree", "proposal" => proposal})
  def abandon(writer, proposal), do: RecsService.Writer.apply_change(writer, %{"op" => "abandon", "proposal" => proposal})

  def standing!(writer, records, opts \\ []) do
    {:ok, %{proposal: p, ids: ids}} = propose(writer, records, opts)
    {:ok, _} = agree(writer, p)
    ids
  end

  def retire!(writer, id, reason) do
    {:ok, %{proposal: p}} = propose(writer, [], retires: [%{"id" => id, "reason" => reason}], title: "Retire #{id}")
    {:ok, _} = agree(writer, p)
    :ok
  end

  def rule_rows(conn, name, params) do
    {:ok, rows} =
      RecsService.Relate.query(conn, File.read!(Path.join(RecsService.Rules.dir(), name <> ".cypher")), params)

    rows
  end

  def rows!(conn, cypher, params \\ %{}) do
    {:ok, rows} = RecsService.Relate.query(conn, cypher, params)
    rows
  end

  def stamp(n), do: "2026-12-03T00:00:00.00000000#{n}Z"

  def seed_record(conn, id, kind, n) do
    rows!(
      conn,
      "CREATE (:Record:#{kind} {id: $id, kind: $kind, title: 't', text: 't', recorded_at: datetime($at)})",
      %{"id" => id, "kind" => kind, "at" => stamp(n)}
    )
  end

  def seed_status(conn, id, status, n, reason \\ nil) do
    rows!(
      conn,
      "MATCH (r:Record {id: $id}) CREATE (r)-[:STATUS_CHANGE]->(:StatusChange {status: $status, at: datetime($at), reason: $reason})",
      %{"id" => id, "status" => status, "at" => stamp(n), "reason" => reason}
    )
  end

  def seed_chain(conn, id, statuses) do
    seed_record(conn, id, "UL", 1)
    for {status, n} <- Enum.with_index(statuses, 1), do: seed_status(conn, id, status, n)
    :ok
  end

  def broken_rules({:refused, refusals}), do: refusals |> Enum.map(& &1.rule) |> Enum.sort()
end
