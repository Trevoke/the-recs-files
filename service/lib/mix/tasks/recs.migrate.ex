defmodule Mix.Tasks.Recs.Migrate do
  use Mix.Task

  alias RecsService.{Migration, Relate, RelateProcess, Schema}

  @shortdoc "Migrates a stopped store once, or drafts the candidate titles of its past proposals"

  @repo Path.expand("../../../..", __DIR__)

  @switches [store: :string, docs: :string, titles: :string, edits: :string, pairs: :string, draft_titles: :string, draft_unedged: :string, unedged: :string, moves: :string]

  @identifier ~r/^[A-Z]+-(\d+|\d{8}-[0-9a-z]{4})$/

  # ADR-111 §Consequences: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions
  @impl true
  def run(args) do
    opts = options(args)

    Application.put_env(:recs_service, :start, false)
    Mix.Task.run("app.start")

    grouping = grouping(opts.ul)

    with_store(opts.store, fn conn ->

      case RecsService.SectionMigration.run(conn) do
        {:ok, counts} -> Enum.each(Enum.sort(counts), fn {k, n} -> Mix.shell().info("#{k}: #{n}") end)
        {:error, reason} -> Mix.raise("the migration did not run: #{inspect(reason)}")
      end

      rows = Migration.read(conn)

      case opts.mode do
        {:draft, out} -> draft_titles(rows, grouping, out)
        {:draft_unedged, out} -> draft_unedged(conn, rows, grouping, opts, out)
        :migrate -> migrate(conn, rows, grouping, opts)
      end
    end)
  end

  defp options(args) do
    {opts, []} = OptionParser.parse!(args, strict: @switches)
    store = opts |> Keyword.get_lazy(:store, fn -> Mix.raise("--store is required") end) |> Path.expand()
    docs = Keyword.get_lazy(opts, :docs, fn -> Mix.raise("--docs is required") end)
    ul = Path.join(Path.expand(docs), "ubiquitous-language.org")

    if String.starts_with?(store <> "/", @repo <> "/"),
      do: Mix.raise("#{store} is inside the repository; a store lives outside it")

    unless File.dir?(store), do: Mix.raise("#{store} does not exist; the migration reads a store that holds the records")
    unless File.regular?(ul), do: Mix.raise("--docs: #{ul} does not exist")

    mode =
      case {Keyword.fetch(opts, :draft_titles), Keyword.fetch(opts, :draft_unedged)} do
        {{:ok, out}, _} ->
          {:draft, out}

        {:error, {:ok, out}} ->
          unless Keyword.has_key?(opts, :titles), do: Mix.raise("--titles (or --draft-titles) is required")
          for key <- [:titles, :edits, :unedged, :moves], path = opts[key], not File.regular?(path), do: Mix.raise("--#{key}: #{path} does not exist")
          {:draft_unedged, out}

        {:error, :error} ->
          for key <- [:titles, :pairs], not Keyword.has_key?(opts, key), do: Mix.raise("--#{key} (or --draft-titles) is required")
          for key <- [:titles, :edits, :unedged, :moves], path = opts[key], not File.regular?(path), do: Mix.raise("--#{key}: #{path} does not exist")
          :migrate
      end

    %{store: store, ul: ul, mode: mode, titles: opts[:titles], edits: opts[:edits], pairs: opts[:pairs], unedged: opts[:unedged], moves: opts[:moves]}
  end

  defp grouping(path) do
    path
    |> File.read!()
    |> String.split("\n")
    |> Enum.reduce({nil, []}, fn line, {heading, acc} ->
      case {Regex.run(~r/^\* (.+)$/, line), Regex.run(~r/^- (UL-\S+) ::/, line)} do
        {[_, h], _} -> {h, acc}
        {_, [_, term]} when heading != nil -> {heading, [%{"heading" => heading, "term" => term} | acc]}
        _ -> {heading, acc}
      end
    end)
    |> elem(1)
    |> Enum.reverse()
  end

  defp draft_titles(rows, grouping, out) do
    case Migration.plan(rows, grouping, %{}, %{}) do
      {:ok, plan} ->
        write_drafts(plan, rows, out)

      {:stop, problems} ->
        case Enum.split_with(problems, &(&1.problem == :no_title)) do
          {untitled, []} ->
            blank = Map.new(untitled, &{&1.at, "-"})

            case Migration.plan(rows, grouping, blank, %{}) do
              {:ok, plan} -> write_drafts(plan, rows, out)
              {:stop, problems} -> stop(problems, lookup(rows, %{}), [])
            end

          {_, others} ->
            stop(others, lookup(rows, %{}), [])
        end
    end
  end

  defp write_drafts(plan, rows, out) do
    names = lookup(rows, plan.numbers)

    lines =
      for p <- plan.proposals do
        ids = p.records ++ Enum.map(p.retires, & &1["id"])
        Enum.join([p.made_at, candidate(p, names), Enum.map_join(ids, " | ", &names[&1])], "\t")
      end

    File.write!(out, Enum.map_join(lines, &(&1 <> "\n")))
    Mix.shell().info("#{length(lines)} candidate titles written to #{out}")
  end

  defp candidate(%{records: [id], retires: []}, names), do: title(names[id])
  defp candidate(%{records: [], retires: [%{"id" => id}]}, names), do: "Retire " <> title(names[id])
  defp candidate(_proposal, _names), do: ""

  defp title(name), do: name |> String.split(": ", parts: 2) |> List.last()

  defp lookup(rows, numbers) do
    for r <- rows.records, id <- [r["id"], numbers[r["id"]]], id != nil, into: %{} do
      new = numbers[r["id"]] || r["id"]
      {id, "#{new}: #{r["title"]}"}
    end
  end

  defp draft_unedged(conn, rows, grouping, opts, out) do
    edits = if opts.edits, do: opts.edits |> File.read!() |> JSON.decode!(), else: []

    case Migration.plan(rows, grouping, titles(opts.titles), %{}, edits) do
      {:stop, problems} ->
        stop(problems, lookup(rows, %{}), edits)

      {:ok, plan} ->
        names = lookup(rows, plan.numbers)

        case Migration.draft_unedged(conn, plan) do
          {:ok, places} ->
            lines = places |> Enum.flat_map(&draft_line(&1, names)) |> Enum.uniq()
            File.write!(out, Enum.map_join(lines, &(&1 <> "\n")))
            Mix.shell().info("#{length(lines)} unedged places written to #{out}")

          {:stop, {:after, problems}} ->
            stop(problems, names, edits)

          {:stop, reason} ->
            stop([reason], names, edits)
        end
    end
  end

  defp draft_line(%{outcome: {:edge, successor}} = p, names), do: [Enum.join(["edge" | place(p, names)] ++ [names[successor] || successor], "\t")]
  defp draft_line(%{outcome: {:ask, reason}} = p, names), do: [Enum.join(["ask" | place(p, names)] ++ [reason], "\t")]
  defp draft_line(%{outcome: :text} = p, names), do: [Enum.join(["text" | place(p, names)], "\t")]
  defp draft_line(%{outcome: :left}, _names), do: []

  defp place(p, names), do: [names[p.record] || p.record, p.id, to_string(p.offset), p.key]

  defp migrate(conn, rows, grouping, opts) do
    edits = if opts.edits, do: opts.edits |> File.read!() |> JSON.decode!(), else: []
    resolutions = if opts.unedged, do: opts.unedged |> File.read!() |> JSON.decode!(), else: []
    moves = if opts.moves, do: opts.moves |> File.read!() |> JSON.decode!(), else: []
    titles = titles(opts.titles)

    case Migration.plan(rows, grouping, titles, %{}, edits, resolutions, moves) do
      {:stop, problems} ->
        stop(problems, lookup(rows, %{}), edits)

      {:ok, plan} ->
        names = lookup(rows, plan.numbers)
        report_edits(plan, edits, names)
        if opts.moves, do: Mix.shell().info("moving #{plan.proposals |> Enum.map(&length(&1.moves)) |> Enum.sum()} edges")

        case Migration.run(conn, plan) do
          {:ok, counts} ->
            File.write!(opts.pairs, plan.numbers |> Enum.sort() |> Enum.map_join(fn {old, new} -> "#{old}\t#{new}\n" end))
            report(counts, names)

          {:stop, {:after, problems}} ->
            stop(problems, names, edits)

          {:stop, {:unedged, problems}} ->
            stop(problems, names, edits)

          {:stop, {:moves, problems}} ->
            stop(problems, names, edits)

          {:stop, reason} ->
            stop([reason], names, edits)
        end
    end
  end

  defp titles(path) do
    path
    |> File.read!()
    |> String.split("\n", trim: true)
    |> Map.new(fn line -> [at, title | _] = String.split(line, "\t"); {at, title} end)
  end

  defp entry(edits, i, names) do
    e = Enum.at(edits, i)
    ref = fn id -> id && (names[id] || id) end
    [ref.(e["record"]), e["action"], e["rel"] || e["field"], ref.(e["to"])] |> Enum.reject(&is_nil/1) |> Enum.join(" ")
  end

  defp report_edits(plan, edits, names) do
    for l <- plan.left_out do
      what = entry(edits, l.entry, Map.new(plan.numbers, fn {old, new} -> {old, names[new]} end))
      carried = if l.successors == [], do: "", else: ", carried by #{Enum.map_join(l.successors, ", ", &names[&1])}"
      Mix.shell().info("left out #{l.entry} #{what}: #{l.status}#{carried}")
    end

    for r <- plan.retargeted do
      e = Enum.at(edits, r.entry)
      Mix.shell().info("retargeted #{r.entry} #{names[r.record]} add #{e["rel"]} #{names[r.from]} → #{names[r.to]}")
    end

    Mix.shell().info("applying #{length(plan.edits)} entries")
  end

  defp report(counts, names) do
    Enum.each(counts, fn
      {:left_places, places} -> Enum.each(places, &Mix.shell().info("left #{names[&1.record]} #{&1.id}"))
      {:cited_as_edges, n} -> Mix.shell().info("cited as edges #{n}")
      {:unedged_edges, n} -> Mix.shell().info("unedged edges #{n}")
      {:unedged_text, n} -> Mix.shell().info("unedged text #{n}")
      {:unedged_left, n} -> Mix.shell().info("unedged left #{n}")
      {key, map} when is_map(map) -> Enum.each(map, fn {k, n} -> Mix.shell().info("#{key} #{k} #{n}") end)
      {key, n} -> Mix.shell().info("#{key} #{n}")
    end)
  end

  defp stop(problems, names, edits) do
    Enum.each(problems, &Mix.shell().info(describe(&1, names, edits)))
    Mix.raise("the migration stops before writing anything")
  end

  defp describe({:edit_list, i, reason}, names, edits),
    do: "entry #{i} #{entry(edits, i, names)}: #{words(reason)}"

  defp describe(:already_migrated, _names, _edits), do: "the store already holds a proposal or a sequence"
  defp describe({:relate, message}, _names, _edits), do: "relate: #{message}"

  defp describe(%{problem: problem} = p, names, edits) do
    {entry, rest} = Map.pop(p, :entry)
    {move, rest} = Map.pop(rest, :move)
    rest = rest |> Map.delete(:problem) |> Enum.sort()

    head =
      cond do
        entry -> "entry #{entry} #{entry(edits, entry, names)}: "
        move -> "move #{move}: "
        true -> ""
      end

    tail = if rest == [], do: "", else: ": " <> Enum.map_join(rest, "; ", fn {k, v} -> "#{words(k)} #{value(v, names)}" end)
    head <> words(problem) <> tail
  end

  defp value(list, names) when is_list(list), do: Enum.map_join(list, ", ", &value(&1, names))
  defp value(v, names) when is_binary(v), do: if(Regex.match?(@identifier, v), do: names[v] || v, else: v)
  defp value(v, _names), do: to_string(v)

  defp words(atom), do: atom |> to_string() |> String.replace("_", " ")

  defp with_store(store, fun) do
    trapping = Process.flag(:trap_exit, true)
    port = free_port()

    try do
      relate =
        case RelateProcess.start_link(bin: RecsService.Config.relate_bin(), store: store, port: port, name: nil) do
          {:ok, relate} -> relate
          {:error, {:relate_serve_did_not_start, output}} -> Mix.raise(not_started(store, output))
          {:error, other} -> Mix.raise("relate serve did not start: #{inspect(other)}")
        end

      try do
        %{start: {m, f, a}} = Relate.child_spec(address: "bolt://127.0.0.1:#{port}", name: nil)
        {:ok, conn} = apply(m, f, a)

        try do
          :ok = Schema.ensure(conn)
          fun.(conn)
        after
          GenServer.stop(conn)
        end
      after
        GenServer.stop(relate)
      end
    after
      Process.flag(:trap_exit, trapping)
    end
  end

  defp not_started(store, output) do
    if output =~ ~r/storage locked/i,
      do: "#{store}: storage locked; a running service holds it, stop it first",
      else: "relate serve did not start: #{output}"
  end

  defp free_port do
    {:ok, socket} = :gen_tcp.listen(0, [:binary, active: false, reuseaddr: true])
    {:ok, port} = :inet.port(socket)
    :gen_tcp.close(socket)
    port
  end
end
