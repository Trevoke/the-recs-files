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

  def record(id, overrides \\ %{}) do
    kind = id |> String.split("-") |> hd()

    Map.merge(
      %{"id" => id, "kind" => kind, "title" => "Title of #{id}", "text" => "Text of #{id}"},
      overrides
    )
  end

  def propose(writer, records, opts \\ []) do
    RecsService.Writer.apply_change(
      writer,
      Enum.map(List.wrap(records), &%{"op" => "propose", "record" => &1}),
      opts
    )
  end

  def revise(writer, records, opts \\ []) do
    RecsService.Writer.apply_change(
      writer,
      Enum.map(List.wrap(records), &%{"op" => "revise", "record" => &1}),
      opts
    )
  end

  def accept(writer, ids) do
    RecsService.Writer.apply_change(
      writer,
      Enum.map(List.wrap(ids), &%{"op" => "accept", "id" => &1})
    )
  end

  def standing!(writer, records) do
    {:ok, _} = propose(writer, records)
    {:ok, _} = accept(writer, Enum.map(List.wrap(records), & &1["id"]))
    :ok
  end

  def rows!(conn, cypher, params \\ %{}) do
    {:ok, rows} = RecsService.Relate.query(conn, cypher, params)
    rows
  end

  def broken_rules({:refused, refusals}), do: refusals |> Enum.map(& &1.rule) |> Enum.sort()
end
