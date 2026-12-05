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

  def draft(kind, handle, overrides \\ %{}) do
    Map.merge(
      %{"handle" => handle, "kind" => kind, "title" => "Title of #{handle}", "text" => "Text of #{handle}"},
      overrides
    )
  end

  defp handled?(records), do: Enum.all?(List.wrap(records), &Map.has_key?(&1, "handle"))

  def propose(writer, records, opts \\ []) do
    if handled?(records) and List.wrap(records) != [] or Keyword.has_key?(opts, :retires) do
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
    else
      RecsService.Writer.apply_change(
        writer,
        Enum.map(List.wrap(records), &%{"op" => "propose", "record" => &1}),
        opts
      )
    end
  end

  def revise(writer, proposal, changes, opts) when is_binary(proposal),
    do: RecsService.Writer.apply_change(writer, Map.merge(%{"op" => "revise", "proposal" => proposal}, changes), opts)

  def revise(writer, proposal, changes) when is_binary(proposal), do: revise(writer, proposal, changes, [])

  def revise(writer, records, opts),
    do: RecsService.Writer.apply_change(writer, Enum.map(List.wrap(records), &%{"op" => "revise", "record" => &1}), opts)

  def revise(writer, records), do: revise(writer, records, [])

  def accept(writer, ids) do
    RecsService.Writer.apply_change(
      writer,
      Enum.map(List.wrap(ids), &%{"op" => "accept", "id" => &1})
    )
  end

  def agree(writer, proposal), do: RecsService.Writer.apply_change(writer, %{"op" => "agree", "proposal" => proposal})
  def abandon(writer, proposal), do: RecsService.Writer.apply_change(writer, %{"op" => "abandon", "proposal" => proposal})

  def standing!(writer, records, opts \\ []) do
    if handled?(records) and List.wrap(records) != [] or Keyword.has_key?(opts, :retires) do
      {:ok, %{proposal: p, ids: ids}} = propose(writer, records, opts)
      {:ok, _} = agree(writer, p)
      ids
    else
      {:ok, _} = propose(writer, records)
      {:ok, _} = accept(writer, Enum.map(List.wrap(records), & &1["id"]))
      :ok
    end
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

  def broken_rules({:refused, refusals}), do: refusals |> Enum.map(& &1.rule) |> Enum.sort()
end
