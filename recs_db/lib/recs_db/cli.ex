defmodule RecsDb.CLI do
  alias RecsDb.ProposalFile
  alias RecsDb.RecordText

  @usage """
  usage: recs-db [--service URL] [--json] COMMAND

  read:
    show ID [--as-of STAMP]
    search WORDS... [--all] [--limit N] [--as-of STAMP]
    uses ID | cites ID | cited-by ID [--all] [--as-of STAMP]
    lineage ID
    projection KIND [--proposed] [--as-of STAMP]
    context USE-CASE [--as-of STAMP]
    proposals           the open proposals
    proposal TRF-N      a proposal, its records and retirements by name
    proposal TRF-N --file PATH
                        writes the proposal, each record's text, to PATH
    read CYPHER
  write (one record change each):
    propose FILE        a proposal file
    supersede FILE      as propose; each record names what it supersedes
    revise FILE [--dry-run]
                        as propose, replacing a proposed record wholesale
    accept TRF-N | abandon TRF-N
    retire ID --reason SENTENCE --title TITLE
  check:
    check form FILE     the proposal file propose would send, as a dry run
    check citations     standing records that cite one no longer standing

  The service is at --service, else RECS_SERVICE, else http://127.0.0.1:4790.
  """

  def usage, do: @usage

  def run(argv, http) do
    {flags, args, invalid} =
      OptionParser.parse(argv,
        strict: [as_of: :string, all: :boolean, proposed: :boolean, dry_run: :boolean, limit: :integer, reason: :string, title: :string, json: :boolean, service: :string, file: :string]
      )

    if invalid != [] do
      {2, "unknown option #{elem(hd(invalid), 0)}\n" <> @usage}
    else
      command(args, Map.new(flags), http)
    end
  end

  defp command(["show", id], f, http), do: get(http, "/records/#{seg(id)}", f, read_q(f), &show/1)

  defp command(["search" | words], f, http) when words != [] do
    q = [{"q", Enum.join(words, " ")}] ++ read_q(f) ++ if(f[:limit], do: [{"limit", f[:limit]}], else: [])
    get(http, "/search", f, q, &lines(&1, fn h -> name(h["id"], h["title"]) <> parts_hit(h["parts"]) end))
  end

  defp command([read, id], f, http) when read in ~w(uses cited-by),
    do: get(http, "/records/#{seg(id)}/#{read}", f, read_q(f), &lines(&1, fn r -> citing(r) end))

  defp command(["cites", id], f, http),
    do: get(http, "/records/#{seg(id)}/cites", f, read_q(f), &lines(&1, fn r -> cited(r) end))

  defp command(["lineage", id], f, http), do: get(http, "/records/#{seg(id)}/lineage", f, read_q(f), &lineage/1)
  defp command(["context", id], f, http), do: get(http, "/records/#{seg(id)}/context", f, read_q(f), &context/1)

  defp command(["projection", kind], f, http) do
    q = read_q(f) ++ if(f[:proposed], do: [{"proposed", "true"}], else: [])
    which = if f[:proposed], do: "proposed", else: "standing"

    get(http, "/projections/#{seg(kind)}", f, q, fn
      [] -> "No #{which} #{kind} records.\n"
      rows -> lines(rows, fn r -> name(r["id"], r["title"]) end)
    end)
  end

  defp command(["read", cypher], _f, http) do
    case http.(:post, "/read", %{"cypher" => cypher}) do
      {:ok, 200, %{"rows" => rows}} -> {0, JSON.encode!(rows) <> "\n"}
      other -> failed(other)
    end
  end

  defp command([cmd, file], f, http) when cmd in ~w(propose supersede),
    do: send_proposal_file(file, f, http, false, cmd == "supersede")

  defp command(["revise", file], f, http), do: send_records(file, f, http, Map.get(f, :dry_run, false), false, "revise")
  defp command(["check", "form", file], f, http), do: send_proposal_file(file, f, http, true, false)

  # UC-20261205-h9yd §5, §6: Agree to a proposal
  # UC-20261204-h6dt §2: Abandon a proposal
  # ADR-20261204-3ayh §Consequences: Send each record change as its smallest unique representation
  defp command([move, trf], f, http) when move in ~w(accept abandon) do
    op = if move == "accept", do: "agree", else: "abandon"
    said = if move == "accept", do: "accepted", else: "abandoned"

    send_op(http, %{"op" => op, "proposal" => trf}, f, false, fn a ->
      name(a["proposal"], a["title"]) <> " #{said} at #{a["version"]}\n" <> abandoned(a["abandoned"]) <> attention(a["attention"])
    end)
  end

  # BR-20261204-69jk §1, §2: A proposal has a title
  # ADR-20261204-3ayh §Consequences: Send each record change as its smallest unique representation
  defp command(["retire", id], %{reason: reason, title: title} = f, http) do
    send_op(http, %{"op" => "propose", "title" => title, "records" => [], "retires" => [%{"id" => id, "reason" => reason}]}, f, false, &proposed/1)
  end

  defp command(["retire", _], _f, _http), do: {2, "retire needs --reason SENTENCE and --title TITLE\n"}

  # ADR-20261204-15qf §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
  defp command(["proposals"], f, http) do
    get(http, "/proposals", f, [], fn
      [] -> "No open proposals.\n"
      rows -> lines(rows, &(name(&1["id"], &1["title"]) <> " (proposes #{&1["records"]}, retires #{&1["retires"]})"))
    end)
  end

  # UC-20261204-h940 §3: Review a proposal
  # UI-20261205-fkzc: The reply that shows a proposal
  defp command(["proposal", trf], %{file: path}, http) do
    case http.(:get, "/proposals/#{seg(trf)}?text=true", nil) do
      {:ok, 200, p} ->
        case ProposalFile.write_review(path, p) do
          :ok -> {0, path <> "\n"}
          {:error, message} -> {1, message <> "\n"}
        end

      other ->
        failed(other)
    end
  end

  # ADR-20261204-15qf §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
  # UC-20261204-h940 §1: Review a proposal
  defp command(["proposal", trf], f, http) when not is_map_key(f, :file),
    do: get(http, "/proposals/#{seg(trf)}", f, [], &proposal/1)

  defp command(["check", "citations"], f, http) do
    case http.(:get, path("/checks/citations", read_q(f)), nil) do
      {:ok, 200, rows} when is_map_key(f, :json) -> {if(rows == [], do: 0, else: 1), JSON.encode!(rows) <> "\n"}
      {:ok, 200, []} -> {0, "Every standing record cites only standing records.\n"}
      {:ok, 200, rows} -> {1, lines(rows, &stale/1)}
      other -> failed(other)
    end
  end

  defp command(_, _, _), do: {2, @usage}

  # IO-20261205-825k: A proposal file holds the proposal's title, each record it proposes under a handle, each retirement with its reason, and each edge it moves
  # UC-20261205-yjez §1: Send a proposal
  defp send_proposal_file(file, f, http, dry_run, superseding) do
    with {:ok, read} <- ProposalFile.read(file),
         :ok <- names_what_it_supersedes(read, file, superseding),
         :ok <- ProposalFile.check_titles(read.titles, file, lookup(http)) do
      send_op(http, read.payload, f, dry_run, &proposed/1, done: &write_back(file, &1), file: file, headings: read.headings)
    else
      {:error, message} -> {2, message <> "\n"}
      {:failed, other} -> failed(other)
    end
  end

  defp write_back(file, answer) do
    case ProposalFile.write_pairs(file, answer["proposal"], answer["ids"] || %{}) do
      :ok -> :ok
      {:error, _} -> {:error, name(answer["proposal"], answer["title"]) <> " was proposed, and #{file} was left as it was"}
    end
  end

  defp names_what_it_supersedes(_read, _file, false), do: :ok

  defp names_what_it_supersedes(read, file, true) do
    case Enum.find(read.payload["records"], &(&1["supersedes"] == [])) do
      nil -> :ok
      r -> {:error, "#{file}:#{read.headings[r["handle"]]}: #{r["handle"]} names nothing it supersedes"}
    end
  end

  defp lookup(http) do
    fn id ->
      case http.(:get, "/records/#{seg(id)}", nil) do
        {:ok, 200, %{"record" => %{"title" => title}}} -> {:ok, title}
        {:ok, 404, _} -> :none
        other -> {:failed, other}
      end
    end
  end

  defp send_records(file, f, http, dry_run, superseding, op) do
    with {:ok, text} <- read_file(file),
         {:ok, decoded} <- decode(text) do
      records = List.wrap(decoded)
      missing = if superseding, do: Enum.filter(records, &(Map.get(&1, "supersedes", []) == [])), else: []

      case missing do
        [] -> change(http, Enum.map(records, &%{"op" => op, "record" => &1}), f, dry_run)
        _ -> {2, "supersede: #{Enum.map_join(missing, ", ", &(&1["id"] || "a record"))} names nothing it supersedes\n"}
      end
    else
      {:error, message} -> {2, message <> "\n"}
    end
  end

  defp read_file("-"), do: {:ok, IO.read(:stdio, :eof)}

  defp read_file(file) do
    case File.read(file) do
      {:ok, text} -> {:ok, text}
      {:error, reason} -> {:error, "cannot read #{file}: #{:file.format_error(reason)}"}
    end
  end

  defp decode(text) do
    case JSON.decode(text) do
      {:ok, decoded} -> {:ok, decoded}
      {:error, error} -> {:error, "not JSON: #{inspect(error)}"}
    end
  end

  defp change(http, ops, f, dry_run) do
    case http.(:post, "/changes", %{"ops" => ops, "dry_run" => dry_run}) do
      {:ok, 200, answer} when is_map_key(f, :json) -> {0, JSON.encode!(answer) <> "\n"}
      {:ok, 200, %{"dry_run" => true, "stamp" => _}} -> {0, "The change would be applied; nothing was written.\n"}
      {:ok, 200, %{"stamp" => stamp}} -> {0, "Applied at #{stamp}\n"}
      {:ok, 409, %{"refused" => refusals}} -> {1, refused(refusals)}
      {:ok, 400, %{"malformed" => problems}} -> {1, malformed(problems)}
      other -> failed(other)
    end
  end

  defp send_op(http, op, f, dry_run, render, opts \\ []) do
    done = Keyword.get(opts, :done, fn _ -> :ok end)

    case http.(:post, "/changes", Map.put(op, "dry_run", dry_run)) do
      {:ok, 200, %{"dry_run" => true} = answer} ->
        {0, if(is_map_key(f, :json), do: JSON.encode!(answer) <> "\n", else: "The change would be applied; nothing was written.\n")}

      {:ok, 200, answer} ->
        out = if is_map_key(f, :json), do: JSON.encode!(answer) <> "\n", else: render.(answer)

        case done.(answer) do
          :ok -> {0, out}
          {:error, message} when is_map_key(f, :json) -> IO.write(:stderr, message <> "\n") && {1, out}
          {:error, message} -> {1, out <> message <> "\n"}
        end

      {:ok, 409, %{"refused" => refusals}} -> {1, refused(refusals, Keyword.get(opts, :file), Keyword.get(opts, :headings, %{}))}
      {:ok, 400, %{"malformed" => problems}} -> {1, malformed(problems)}
      other -> failed(other)
    end
  end

  defp proposed(a), do: name(a["proposal"], a["title"]) <> " proposed at #{a["version"]}\n"

  defp abandoned(nil), do: ""
  defp abandoned([]), do: ""
  defp abandoned(records), do: "Abandoned:\n" <> Enum.map_join(records, "", &("  " <> name(&1["id"], &1["title"]) <> "\n"))

  defp attention(nil), do: ""
  defp attention([]), do: ""

  defp attention(items) do
    "Now needs attention:\n" <>
      Enum.map_join(items, "", fn o ->
        "  " <> name(o["id"], o["title"]) <> " (#{o["status"]})\n" <>
          Enum.map_join(o["records"], "", fn r ->
            at = if r["part"], do: ", at #{r["part"]}", else: ""
            rel = if r["rel"] == "BELONGS_TO", do: "belongs to", else: String.downcase(r["rel"])
            "    " <> name(r["id"], r["title"]) <> at <> ", #{rel} it\n"
          end) <>
          Enum.map_join(o["proposals"], "", &("    " <> name(&1["id"], &1["title"]) <> "\n"))
      end)
  end

  defp get(http, base, f, q, render) do
    case http.(:get, path(base, q), nil) do
      {:ok, 200, answer} when is_map_key(f, :json) -> {0, JSON.encode!(answer) <> "\n"}
      {:ok, 200, answer} -> {0, render.(answer)}
      other -> failed(other)
    end
  end

  defp failed({:ok, 404, %{"error" => message}}), do: {1, message <> "\n"}
  # ADR-20261204-15qf §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
  defp failed({:ok, 400, %{"error" => message}}), do: {1, message <> "\n"}
  defp failed({:ok, status, answer}), do: {1, "the service answered #{status}: #{JSON.encode!(answer)}\n"}
  defp failed({:error, reason}), do: {3, "cannot reach the service: #{inspect(reason)}\n"}

  defp read_q(f) do
    Enum.flat_map([as_of: "as_of", all: "all"], fn {k, name} ->
      case f[k] do
        nil -> []
        false -> []
        v -> [{name, v}]
      end
    end)
  end

  defp path(base, []), do: base
  defp path(base, q), do: base <> "?" <> URI.encode_query(q)

  defp seg(id), do: URI.encode(id, &URI.char_unreserved?/1)

  defp name(id, title), do: "#{id}: #{title}"

  defp sections([]), do: ""
  defp sections(nil), do: ""
  defp sections(keys), do: " " <> Enum.map_join(keys, ", ", &("§" <> &1))

  defp parts_hit([]), do: ""
  defp parts_hit(parts), do: " (at " <> Enum.join(parts, ", ") <> ")"

  defp lines(rows, fun), do: Enum.map_join(rows, "", &(fun.(&1) <> "\n"))

  defp citing(r) do
    at = if r["part"], do: ", at #{r["part"]}", else: ""
    cites = if r["sections"] not in [nil, []], do: ", cites" <> sections(r["sections"]), else: ""
    name(r["from"], r["title"]) <> at <> cites <> status_note(r["status"])
  end

  defp cited(r) do
    from = if r["from"], do: "#{r["from"]} ", else: ""
    rel = if r["rel"] == "CITES", do: "cites", else: String.downcase(r["rel"])
    from <> rel <> " " <> r["to"] <> sections(r["sections"]) <> ": " <> r["title"] <> status_note(r["status"])
  end

  defp stale(r) do
    at = if r["part"], do: ", at #{r["part"]}", else: ""
    succ = if r["successors"] == [], do: "", else: "; superseded by " <> Enum.join(r["successors"], ", ")

    name(r["from"], r["title"]) <> at <> ", cites " <> r["to"] <> sections(r["sections"]) <> ": " <>
      r["to_title"] <> " (#{r["status"]}#{succ})"
  end

  defp status_note("Accepted"), do: ""
  defp status_note(nil), do: ""
  defp status_note(status), do: " (#{status})"

  # UI-20261205-fkzc: The reply that shows a proposal
  defp moved(m) do
    rel = m["rel"] |> String.downcase() |> String.replace("_", " ")

    name(m["record"], m["title"]) <> " " <> rel <> " " <> m["to"] <> sections(m["edge_sections"]) <> ": " <> m["to_title"] <>
      ", which moves to " <> m["successor"] <> sections(m["sections"]) <> ": " <> m["successor_title"]
  end

  defp proposal(p) do
    last = List.last(p["history"]) || %{}
    status = if p["status"], do: "#{p["status"]} at #{last["at"]}", else: "Open"

    [
      name(p["id"], p["title"]),
      status,
      if(p["records"] != [], do: ["Proposes:" | for(r <- p["records"], do: "  " <> name(r["id"], r["title"]) <> status_note(if(r["status"] == "Proposed", do: nil, else: r["status"])))], else: []),
      if(p["retires"] != [], do: ["Retires:" | for(r <- p["retires"], do: "  " <> name(r["id"], r["title"]) <> ", because " <> r["reason"])], else: []),
      if(p["moves"] not in [nil, []], do: ["Moves:" | for(m <- p["moves"], do: "  " <> moved(m))], else: [])
    ]
    |> List.flatten()
    |> Enum.join("\n")
    |> Kernel.<>("\n")
  end

  # ADR-20261205-w0s5 §Consequences: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions
  # ADR-20261204-15qf §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
  defp show(s) do
    r = s["record"]
    text = &RecordText.fill(&1, s["cites"])
    last = List.last(s["history"]) || %{}
    reason = if last["reason"], do: ": " <> last["reason"], else: ""

    renumbered = if s["renumbered_from"], do: ["#{s["renumbered_from"]} was renumbered #{name(r["id"], r["title"])}."], else: []

    [
      renumbered,
      name(r["id"], r["title"]),
      "#{s["status"]} since #{last["at"]}#{reason}",
      for(f <- Enum.sort(Map.keys(r)) -- ~w(id kind title text recorded_at), do: "#{f}: #{field(r[f])}"),
      for(o <- s["supersedes"], do: "Supersedes " <> name(o["id"], o["title"])),
      for(q <- s["proposals"] || [], do: proposed_by(q)),
      "",
      text.(r["text"]),
      if(s["parts"] != [], do: ["", for(p <- s["parts"], do: part(p, text))], else: []),
      if(s["cites"] != [], do: ["", for(c <- s["cites"], do: cited(c))], else: [])
    ]
    |> List.flatten()
    |> Enum.join("\n")
    |> Kernel.<>("\n")
  end

  defp proposed_by(%{"rel" => "RETIRES"} = q), do: "Would be retired by " <> name(q["id"], q["title"]) <> open_note(q["status"])
  defp proposed_by(q), do: "Proposed by " <> name(q["id"], q["title"]) <> open_note(q["status"])

  defp open_note(nil), do: " (Open)"
  defp open_note(status), do: status_note(status)

  defp field(v) when is_list(v), do: Enum.join(v, ", ")
  defp field(v), do: to_string(v)

  defp part(p, text) do
    held = if p["stakeholder"], do: " (#{p["stakeholder"]})", else: ""
    "#{p["kind"]} #{p["key"]}#{held}: #{text.(p["text"])}"
  end

  defp lineage(%{"predecessors" => pre, "successors" => post}) do
    entry = fn r -> "  " <> name(r["id"], r["title"]) <> " (#{r["status"]})" end
    out = []
    out = if pre != [], do: out ++ ["Supersedes:" | Enum.map(pre, entry)], else: out
    out = if post != [], do: out ++ ["Superseded by:" | Enum.map(post, entry)], else: out
    if out == [], do: "Nothing supersedes it, and it supersedes nothing.\n", else: Enum.join(out, "\n") <> "\n"
  end

  defp context(c) do
    r = c["record"]
    own = for t <- c["cited"], do: %{"to" => t["id"], "title" => t["title"]}
    text = &RecordText.fill(&1, own)

    cited =
      for t <- c["cited"] do
        [
          "",
          name(t["id"], t["title"]) <> status_note(t["status"]),
          "  cited from " <> Enum.map_join(t["cited_from"], "; ", &((&1["from"] || "the record") <> sections(&1["sections"]))),
          for(s <- t["sections"], do: "  " <> part(s, &RecordText.fill(&1, t["cites"]))),
          if(t["sections"] == [], do: ["  " <> RecordText.fill(t["text"], t["cites"])], else: []),
          for(u <- t["uses"], do: "  uses " <> name(u["id"], u["title"]))
        ]
      end

    [name(r["id"], r["title"]) <> status_note(c["status"]), "", text.(r["text"]), "", for(p <- c["parts"], do: part(p, text)), cited]
    |> List.flatten()
    |> Enum.join("\n")
    |> Kernel.<>("\n")
  end

  # IO-20261205-825k: A proposal file holds the proposal's title, each record it proposes under a handle, each retirement with its reason, and each edge it moves
  defp refused(refusals, file \\ nil, headings \\ %{}) do
    "The service refused the change:\n" <>
      Enum.map_join(refusals, "", fn %{"rule" => rule, "rows" => rows} ->
        "  #{rule}\n" <>
          Enum.map_join(rows, "", fn row ->
            "    " <> Enum.map_join(Enum.sort(row), ", ", fn {k, v} -> "#{k}: #{field(v || "none")}" end) <> "\n" <>
              Enum.map_join(Enum.sort(row), "", fn {_, v} ->
                if is_binary(v) and Map.has_key?(headings, v), do: "      #{file}:#{headings[v]}\n", else: ""
              end)
          end)
      end)
  end

  defp malformed(problems) do
    "The change is malformed:\n" <> Enum.map_join(problems, "", &"  #{&1["at"]}: #{&1["problem"]}\n")
  end
end
