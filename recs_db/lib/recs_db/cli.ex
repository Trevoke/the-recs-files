defmodule RecsDb.CLI do
  alias RecsDb.ProposalFile
  alias RecsDb.RecordText

  @usage """
  usage: recs-db [--service URL] [--json] COMMAND

  read:
    show ID [--as-of STAMP]
    search WORDS... [--all] [--limit N] [--as-of STAMP]
    uses ID | cited-by ID [--all] [--as-of STAMP]
    cites ID [--as-of STAMP]
    lineage ID [--as-of STAMP]
    projection KIND [--as-of STAMP]
    projection KIND [--proposed]
    projection UL BC-N [--as-of STAMP]
    projection UL BC-N [--proposed]
                        the UL terms of a bounded context; without one, the
                        bounded contexts, each with its number of UL terms
    context USE-CASE [--as-of STAMP]
    since VERSION [--as-of VERSION]
                        each record standing at one version and not the other
    proposals           the open proposals
    proposal TRF-N [--file PATH]
                        a proposal, its records and retirements by name; with
                        --file, each record's text too, written to PATH
    read CYPHER [--all] [--as-of STAMP]
                        what a query finds in the records that stand, or with
                        --all in every record, each with its status property
  write (one record change each):
    propose FILE [--dry-run]
                        a proposal file
    supersede FILE [--dry-run]
                        as propose; each record names what it supersedes
    revise FILE [--dry-run]
                        a revision file
    accept TRF-N | abandon TRF-N
    retire ID [--reason SENTENCE] [--title TITLE]
                        proposes to retire a record; it needs both
  check:
    check form FILE     the proposal file propose would send, as a dry run
    check citations [--as-of STAMP]
                        standing records that cite one no longer standing
    check compile       standing data descriptions the service's Lean does not
                        compile
    check copy          whether the copy at records/store holds a record
                        change the records store lacks

  The service is at --service, else at the place docs/records-service.place holds, else at http://127.0.0.1:4790.
  """

  # DD-54: Category
  @categories %{
    "UC" => "use case",
    "BR" => "business rule",
    "DD" => "data description",
    "IO" => "input/output format",
    "UI" => "user interface record",
    "PERF" => "performance record",
    "SG" => "style guide record",
    "UL" => "ubiquitous language record",
    "ADR" => "architectural decision",
    "BC" => "bounded context"
  }

  # UI-183: The reply recs-db gives when it is called wrongly
  @options %{
    "show" => [:as_of],
    "search" => [:all, :limit, :as_of],
    "uses" => [:all, :as_of],
    "cites" => [:as_of],
    "cited-by" => [:all, :as_of],
    "lineage" => [:as_of],
    "projection" => [:proposed, :as_of],
    "context" => [:as_of],
    "since" => [:as_of],
    "proposals" => [],
    "proposal" => [:file],
    "read" => [:all, :as_of],
    "propose" => [:dry_run],
    "supersede" => [:dry_run],
    "revise" => [:dry_run],
    "accept" => [],
    "abandon" => [],
    "retire" => [:reason, :title],
    "check form" => [],
    "check citations" => [:as_of],
    "check compile" => [],
    "check copy" => []
  }
  @commands for {command, _} <- @options, do: String.split(command)

  # ADR-228 §Decision: Read what recs-db is called with by OptionParser's rules
  @option_types [as_of: :string, all: :boolean, proposed: :boolean, dry_run: :boolean, limit: :integer, reason: :string, title: :string, json: :boolean, service: :string, file: :string]
  # docs/knowledge-base/optionparser-turns-an-option-off-in-two-spellings-no-list-of-options-gives-and-keeps-the-last-of-one-given-twice.org: OptionParser turns an option off in two spellings no list of options gives, and keeps the last of one given twice
  @option_names for {option, type} <- @option_types, before <- if(type == :boolean, do: ["--", "--no-"], else: ["--"]), do: before <> String.replace(Atom.to_string(option), "_", "-")

  # UI-150 §2: The reply that says whether the copy holds a record change the records store lacks
  @no_copy "There is no copy at records/store."

  def usage, do: @usage

  # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
  # BR-266 §1: --service names the service's place for one call of recs-db
  def service(argv) do
    {flags, _args, _invalid} = OptionParser.parse(argv, strict: @option_types)
    flags[:service]
  end

  def run(argv, http, folder \\ &File.cwd!/0, place \\ nil) do
    place = place || fn -> RecsDb.Place.place(folder.()) end
    {flags, args, invalid} = OptionParser.parse(argv, strict: @option_types)
    unread = Enum.find(invalid, fn {option, _} -> option not in @option_names end)

    cond do
      # UI-183 §1: The reply recs-db gives when it is called wrongly
      # IO-182 §2: Exit statuses and streams of recs-db
      unread -> {2, "#{elem(unread, 0)} is no option recs-db reads.\n" <> @usage}
      invalid != [] or not takes?(args, flags) or not json_holds?(args, Keyword.values(Keyword.delete(flags, :service))) -> called_wrongly(args)
      not of_their_kind?(args, flags) -> called_wrongly(args)
      true -> command(args, flags |> Enum.reject(&off?/1) |> Map.new(&given/1) |> Map.merge(%{folder: folder, place: place}), answering(http))
    end
  end

  # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
  defp off?({_option, value}), do: value == false

  # IO-213 §clock, §offset: A time given to recs-db
  defp given({:as_of, version}), do: {:as_of, String.upcase(version)}
  defp given(flag), do: flag

  defp answering(http) do
    fn method, path, body ->
      case http.(method, path, body) do
        {:ok, status, answer} -> if fails?(status, answer), do: {:fails, status, answer}, else: {:ok, status, decoded(answer)}
        unreached -> unreached
      end
    end
  end

  # UI-184: The reply recs-db gives when the service cannot be reached or fails
  # IO-182 §3: Exit statuses and streams of recs-db
  defp fails?(404, answer), do: not not_held?(decoded(answer))
  defp fails?(status, _answer), do: status >= 500

  # IO-182 §1: Exit statuses and streams of recs-db
  defp not_held?(%{"error" => "no record " <> _}), do: true
  defp not_held?(%{"error" => "no proposal " <> _}), do: true
  # UI-180 §5: The reply that lists a projection's records
  defp not_held?(%{"error" => "no bounded context " <> _}), do: true
  defp not_held?(_answer), do: false

  defp decoded(answer) do
    case JSON.decode(answer) do
      {:ok, decoded} -> decoded
      {:error, _} -> %{"error" => answer}
    end
  end

  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  # UI-183 §3: The reply recs-db gives when it is called wrongly
  # IO-182 §2: Exit statuses and streams of recs-db
  defp takes?(args, flags), do: Keyword.keys(flags) -- [:json, :service | options(args)] == [] and not (flags[:proposed] == true and is_binary(flags[:as_of]))

  # UI-183 §3: The reply recs-db gives when it is called wrongly
  # IO-182 §2: Exit statuses and streams of recs-db
  defp json_holds?([cmd | args], values) when cmd in ~w(read accept abandon retire), do: Enum.all?(args ++ values, &(not is_binary(&1) or String.valid?(&1)))
  defp json_holds?(_args, _values), do: true

  # UI-183 §3: The reply recs-db gives when it is called wrongly
  # UI-157: The reply that lists the records a search finds
  # IO-182 §2: Exit statuses and streams of recs-db
  defp of_their_kind?(args, flags) do
    identifier?(args) and Enum.all?(versions(args) ++ Keyword.get_values(flags, :as_of), &version?/1) and
      Keyword.get(flags, :limit, 1) >= 1
  end

  # UI-183 §3: The reply recs-db gives when it is called wrongly
  # IO-182 §2: Exit statuses and streams of recs-db
  defp identifier?([cmd, ""]) when cmd in ~w(show uses cites cited-by lineage context proposal accept abandon retire), do: false
  defp identifier?(["projection", _prefix, ""]), do: false
  defp identifier?(_args), do: true

  defp versions(["since", version]), do: [version]
  defp versions(_args), do: []

  # IO-213 §day, §clock, §offset: A time given to recs-db
  # UI-183 §3: The reply recs-db gives when it is called wrongly
  # IO-182 §2: Exit statuses and streams of recs-db
  defp version?(given) do
    case Regex.run(~r/\A(\d{4})-(\d\d)-(\d\d)(?:[Tt ](?:[01]\d|2[0-3]):[0-5]\d(?::[0-5]\d(?:\.\d{1,9})?)?(?:[Zz]|[+-](?:[01]\d|2[0-3]):[0-5]\d)?)?\z/, given, capture: :all_but_first) do
      nil -> false
      day -> apply(Calendar.ISO, :valid_date?, Enum.map(day, &String.to_integer/1))
    end
  end

  defp options(["check", check | _]), do: Map.get(@options, "check #{check}", [])
  defp options([cmd | _]), do: Map.get(@options, cmd, [])
  defp options([]), do: []

  # UI-181 §6: The reply that shows a record
  defp command(["show", id], f, http), do: get(http, "/records/#{seg(id)}", f, read_q(f) ++ [{"led_to_by", true}], &show(&1, place(f)))

  defp command(["search" | given], f, http) when given != [] do
    if words(given) == [] do
      # UI-183 §4: The reply recs-db gives when it is called wrongly
      # IO-182 §2: Exit statuses and streams of recs-db
      {2, "search needs a word.\n" <> @usage}
    else
      q = [{"q", Enum.join(given, " ")}] ++ read_q(f) ++ if(f[:limit], do: [{"limit", f[:limit]}], else: []) ++ [{"nearest", true}]

      get(http, "/search", f, q, fn
        %{"found" => found} = answer -> found(found, given, f) <> nearest(answer["nearest"]) <> not_compared(answer)
        found -> found(found, given, f)
      end)
    end
  end

  defp command([read, id], f, http) when read in ~w(uses cited-by) do
    held(http, id, f, fn held ->
      render = fn
        [] -> no_edge_to(read, f, held)
        rows -> lines(rows, fn r -> citing(r) end)
      end

      get(http, "/records/#{seg(id)}/#{read}", f, read_q(f), render)
    end)
  end

  defp command(["cites", id], f, http) do
    held(http, id, f, fn held ->
      render = fn
        # UI-177 §3: The reply that lists a record's edges
        [] -> held_name(held) <> " has no edges.\n"
        rows -> lines(rows, fn r -> cited(r) end)
      end

      get(http, "/records/#{seg(id)}/cites", f, read_q(f), render)
    end)
  end

  defp command(["lineage", id], f, http),
    do: held(http, id, f, fn _held -> get(http, "/records/#{seg(id)}/lineage", f, read_q(f), &lineage/1) end)
  defp command(["context", id], f, http), do: get(http, "/records/#{seg(id)}/context", f, read_q(f), &context(&1, place(f)))

  # DD-54: Category
  # UI-183 §5: The reply recs-db gives when it is called wrongly
  # IO-182 §2: Exit statuses and streams of recs-db
  defp command(["projection", prefix], _f, _http) when not is_map_key(@categories, prefix),
    do: {2, "#{prefix} is a prefix that is no category's.\n"}

  # UI-180: The reply that lists a projection's records
  # IO-215: recs-db's answer under --json
  defp command(["projection", "UL"], f, http) when not is_map_key(f, :proposed) do
    get(http, "/projections/BC", f, [{"terms", "true"} | read_q(f)], fn rows ->
      if Enum.all?(rows, &(&1["terms"] == 0)),
        # UI-180 §1: The reply that lists a projection's records
        do: "No #{category("UL")} stands.\n",
        else: lines(rows, &"#{name(&1["id"], &1["title"])} (#{ul_terms(&1["terms"])})")
    end)
  end

  # UI-180 §3, §4, §5: The reply that lists a projection's records
  defp command(["projection", "UL", bounded_context], f, http) do
    q = [{"bounded_context", bounded_context} | read_q(f)] ++ if(f[:proposed], do: [{"proposed", "true"}], else: [])

    case http.(:get, path("/projections/UL", q), nil) do
      {:ok, 200, []} when not is_map_key(f, :json) and not is_map_key(f, :proposed) ->
        held(http, bounded_context, f, &{0, "No UL term of #{held_name(&1)} stands.\n"})

      answer ->
        # UI-180 §2: The reply that lists a projection's records
        answered(answer, f, fn
          [] -> "No #{category("UL")} is proposed.\n"
          rows -> lines(rows, &name(&1["id"], &1["title"]))
        end)
    end
  end

  defp command(["projection", prefix], f, http) do
    f = Map.put_new(f, :proposed, false)
    q = read_q(f) ++ if(f[:proposed], do: [{"proposed", "true"}], else: [])
    # UI-180: The reply that lists a projection's records
    render = fn
      [] when f.proposed -> "No #{category(prefix)} is proposed.\n"
      [] -> "No #{category(prefix)} stands.\n"
      rows -> lines(rows, fn r -> name(r["id"], r["title"]) end)
    end

    get(http, "/projections/#{seg(prefix)}", f, q, render)
  end

  defp command(["read", cypher], f, http) do
    # BR-322: A read with Cypher finds only records that stand, unless asked for all
    case http.(:post, "/read", Map.new([{"cypher", cypher} | read_q(f)])) do
      {:ok, 200, %{"rows" => rows}} -> {0, JSON.encode!(rows) <> "\n"}
      # UI-165 §2: The reply recs-db gives to a read with Cypher
      other -> failed(other)
    end
  end

  # UC-310 §var 2: Send a proposal
  # BR-306 §2: recs-db writes the identifiers the service drew into the file
  defp command([cmd, file], f, http) when cmd in ~w(propose supersede),
    do: send_proposal_file(file, f, http, Map.get(f, :dry_run, false), cmd == "supersede")

  # IO-203: A revision file
  # IO-191: A revision as sent to the service
  # UC-199 §4, §4c: Revise a proposal
  # BR-303: A record a revision removes from its proposal is abandoned
  # BR-309: A file or object not wholly in its form is refused whole
  defp command(["revise", file], f, http) do
    with {:ok, read} <- ProposalFile.read_revision(file),
         :ok <- ProposalFile.check_titles(read.titles, file, lookup(http)) do
      send_op(http, read.payload, f, Map.get(f, :dry_run, false), &revised/1,
        done: &write_back_revision(file, &1),
        file: file,
        headings: read.headings,
        handle_titles: read.handle_titles
      )
    else
      # IO-182 §2: Exit statuses and streams of recs-db
      {:cannot_read, message} -> {2, message <> "\n"}
      # IO-182 §1: Exit statuses and streams of recs-db
      # UI-125: The reply recs-db gives when it refuses a file
      {:error, message} -> {1, message <> "\n"}
      {:failed, other} -> failed(other, f)
    end
  end

  defp command(["check", "form", file], f, http), do: send_proposal_file(file, f, http, true, false)

  # UC-311 §5, §6: Agree to a proposal
  # UC-298 §2: Abandon a proposal
  # UI-166: The reply recs-db gives when a proposal is accepted or abandoned
  # IO-192: An agreement or an abandonment as sent to the service
  # ADR-185 §Consequences: Send each record change as its smallest unique representation
  defp command([move, trf], f, http) when move in ~w(accept abandon) do
    op = if move == "accept", do: "agree", else: "abandon"
    said = if move == "accept", do: "accepted", else: "abandoned"

    send_op(http, %{"op" => op, "proposal" => trf}, f, false, fn a ->
      name(a["proposal"], a["title"]) <> " #{said} at #{a["version"]}\n" <> abandoned(a["abandoned"]) <> attention(a["attention"])
    end)
  end

  # IO-230: A proposal as sent to the service
  # BR-211 §1, §2: A proposal has a title
  # ADR-185 §Consequences: Send each record change as its smallest unique representation
  defp command(["retire", id], %{reason: reason, title: title} = f, http) do
    send_op(http, %{"op" => "propose", "title" => title, "source" => id, "records" => [], "retires" => [%{"id" => id, "reason" => reason}]}, f, false, &proposed/1)
  end

  # UI-93: The reply that lists the open proposals
  defp command(["proposals"], f, http) do
    get(http, "/proposals", f, [], fn
      [] -> "No open proposals.\n"
      rows -> lines(rows, &(name(&1["id"], &1["title"]) <> ", for " <> name(&1["source"], &1["source_title"]) <> " (proposes #{&1["records"]}, retires #{&1["retires"]})"))
    end)
  end

  # UC-294 §3: Review a proposal
  # BR-218: recs-db writes a review file whole, at the path asked for
  defp command(["proposal", trf], %{file: path} = f, http) do
    case http.(:get, "/proposals/#{seg(trf)}?text=true", nil) do
      {:ok, 200, p} ->
        case ProposalFile.write_review(path, p, place(f)) do
          :ok -> {0, path <> "\n"}
          {:error, message} -> {1, message <> "\n"}
        end

      other ->
        failed(other, f)
    end
  end

  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  # ADR-185 §Consequences: Send each record change as its smallest unique representation
  defp command(["proposal", trf], f, http) when not is_map_key(f, :file),
    do: get(http, "/proposals/#{seg(trf)}", f, [], &proposal/1)

  # UI-178 §3, §4: The reply that says what a check of the citations finds
  # IO-182 §0, §1: Exit statuses and streams of recs-db
  defp command(["check", "citations"], f, http) do
    case http.(:get, path("/checks/citations", read_q(f)), nil) do
      {:ok, 200, %{"edges" => edges, "not_led_to" => not_led_to} = found} ->
        said =
          [
            if(edges == [], do: "Every standing record cites only standing records.\n", else: lines(edges, &stale/1)),
            if(not_led_to == [], do: "A use case leads to every standing record.\n", else: lines(not_led_to, &"No use case leads to #{name(&1["id"], &1["title"])}."))
          ]

        {if(edges == [] and not_led_to == [], do: 0, else: 1), if(is_map_key(f, :json), do: JSON.encode!(found) <> "\n", else: Enum.join(said, "\n"))}

      other ->
        failed(other, f)
    end
  end

  # UC-301 §4, §5, §5a1: Take the recs-db and the service of a newer release
  # UI-162: The reply that says which data descriptions Lean does not compile
  # IO-215: recs-db's answer under --json
  # IO-182 §0, §1: Exit statuses and streams of recs-db
  defp command(["check", "compile"], f, http) do
    case http.(:get, "/checks/compile", nil) do
      {:ok, 200, %{"not_compiled" => not_compiled} = answer} ->
        {if(not_compiled == [], do: 0, else: 1), if(is_map_key(f, :json), do: JSON.encode!(answer) <> "\n", else: compiled(answer))}

      other ->
        failed(other, f)
    end
  end

  # UC-311 §8, §8a: Agree to a proposal
  # UI-150 §2: The reply that says whether the copy holds a record change the records store lacks
  # IO-215: recs-db's answer under --json
  # IO-182 §0, §1: Exit statuses and streams of recs-db
  defp command(["check", "copy"], f, http) do
    with copy when copy != nil <- RecsDb.Copy.find(f.folder.()),
         {:ok, 200, answer} <- http.(:get, path("/checks/copy", [{"copy", copy}]), nil) do
      {status, said} = copy_checked(answer)
      {status, if(is_map_key(f, :json), do: JSON.encode!(answer), else: said) <> "\n"}
    else
      nil -> {0, @no_copy <> "\n"}
      other -> failed(other, f)
    end
  end

  # UC-219 §3: Bring the reification up to the standing records
  defp command(["since", version], f, http) do
    q = [{"since", String.upcase(version)}] ++ if(f[:as_of], do: [{"as_of", f[:as_of]}], else: [])

    case http.(:get, path("/since", q), nil) do
      {:ok, status, answer} when status in [200, 422] and is_map_key(f, :json) ->
        {if(status == 200, do: 0, else: 1), JSON.encode!(answer) <> "\n"}

      {:ok, 200, answer} ->
        {0, since(answer)}

      # IO-182 §1: Exit statuses and streams of recs-db
      {:ok, 422, %{"version" => later, "since" => earlier}} ->
        {1, "#{later} is earlier than #{earlier}.\n"}

      other ->
        failed(other, f)
    end
  end

  defp command(args, _f, _http), do: called_wrongly(args)

  # UI-150 §1, §2, §3: The reply that says whether the copy holds a record change the records store lacks
  # IO-182 §0, §1: Exit statuses and streams of recs-db
  defp copy_checked(%{"copy" => false}), do: {0, @no_copy}
  defp copy_checked(%{"cannot_be_read" => why}), do: {1, "The copy at records/store cannot be read: #{why}"}
  defp copy_checked(%{"holds" => true}), do: {1, "The copy at records/store holds a record change the records store lacks."}
  defp copy_checked(%{"holds" => false}), do: {0, "The copy at records/store holds no record change the records store lacks."}

  # UI-183 §2, §3, §7: The reply recs-db gives when it is called wrongly
  # IO-182 §2: Exit statuses and streams of recs-db
  defp called_wrongly([]), do: {2, @usage}

  defp called_wrongly(args) do
    words = Enum.take(args, if(hd(args) == "check", do: 2, else: 1))
    wrong = if words in @commands, do: "was given the wrong arguments", else: "is no command recs-db reads"
    {2, "#{Enum.join(words, " ")} #{wrong}.\n" <> @usage}
  end

  # IO-224: A proposal file
  # UC-310 §1: Send a proposal
  # BR-302: recs-db sends a file's records as the file holds them
  # BR-309: A file or object not wholly in its form is refused whole
  defp send_proposal_file(file, f, http, dry_run, superseding) do
    with {:ok, read} <- ProposalFile.read(file),
         :ok <- names_what_it_supersedes(read, file, superseding),
         :ok <- ProposalFile.check_titles(read.titles, file, lookup(http)) do
      send_op(http, read.payload, f, dry_run, &proposed/1, done: &write_back(file, &1), file: file, headings: read.headings, handle_titles: read.handle_titles)
    else
      # IO-182 §2: Exit statuses and streams of recs-db
      {:cannot_read, message} -> {2, message <> "\n"}
      # IO-182 §1: Exit statuses and streams of recs-db
      # UI-125: The reply recs-db gives when it refuses a file
      {:error, message} -> {1, message <> "\n"}
      {:failed, other} -> failed(other, f)
    end
  end

  defp write_back(file, answer) do
    case ProposalFile.write_pairs(file, answer["proposal"], answer["ids"] || %{}) do
      :ok -> :ok
      {:error, _} -> {:error, name(answer["proposal"], answer["title"]) <> " was proposed, and #{file} was left as it was"}
    end
  end

  defp write_back_revision(file, answer) do
    case ProposalFile.write_pairs(file, nil, answer["ids"] || %{}) do
      :ok -> :ok
      {:error, _} -> {:error, name(answer["proposal"], answer["title"]) <> " was revised, and #{file} was left as it was"}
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

  defp send_op(http, op, f, dry_run, render, opts \\ []) do
    done = Keyword.get(opts, :done, fn _ -> :ok end)

    case http.(:post, "/changes", Map.put(op, "dry_run", dry_run)) do
      {:ok, 200, %{"dry_run" => true} = answer} ->
        {0, if(is_map_key(f, :json), do: JSON.encode!(answer) <> "\n", else: "The change would be applied; nothing was written.\n")}

      {:ok, 200, answer} ->
        out = if is_map_key(f, :json), do: JSON.encode!(answer) <> "\n", else: render.(answer)

        case done.(answer) do
          :ok -> {0, out}
          # UI-123 §1: The reply recs-db gives when a proposal is made
          # UI-92 §2: The reply recs-db gives when a proposal is revised
          # IO-215: recs-db's answer under --json
          # IO-182 §0: Exit statuses and streams of recs-db
          {:error, message} -> {0, out <> message <> "\n"}
        end

      # IO-215: recs-db's answer under --json
      {:ok, status, _} = other when status in [400, 409] and is_map_key(f, :json) -> failed(other, f)
      {:ok, 409, %{"refused" => refusals}} -> {1, refused(refusals, Keyword.get(opts, :file), Keyword.get(opts, :headings, %{}), Keyword.get(opts, :handle_titles, %{}), http)}
      {:ok, 400, %{"malformed" => problems}} -> {1, malformed(problems)}
      other -> failed(other, f)
    end
  end

  defp revised(a), do: name(a["proposal"], a["title"]) <> " revised at #{a["version"]}\n" <> abandoned(a["abandoned"])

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
            at = if r["section"], do: ", at #{r["section"]}", else: ""
            rel = if r["rel"] == "BELONGS_TO", do: "belongs to", else: String.downcase(r["rel"])
            "    " <> name(r["id"], r["title"]) <> at <> ", #{rel} it\n"
          end) <>
          Enum.map_join(o["proposals"], "", &("    " <> name(&1["id"], &1["title"]) <> "\n"))
      end)
  end

  # UI-180 §6: The reply that lists a projection's records
  defp ul_terms(1), do: "1 UL term"
  defp ul_terms(n), do: "#{n} UL terms"

  defp category(prefix), do: Map.fetch!(@categories, prefix)

  # IO-182 §1: Exit statuses and streams of recs-db
  # UI-177 §4: The reply that lists a record's edges
  # UI-148 §6: The reply that lists the records with an edge to a record
  # UI-117 §3: The reply that lists the records a record supersedes and its successors
  defp held(http, id, f, list) do
    case http.(:get, path("/records/#{seg(id)}", if(f[:as_of], do: [{"as_of", f[:as_of]}], else: [])), nil) do
      {:ok, 200, held} -> list.(held)
      other -> failed(other, f)
    end
  end

  defp held_name(%{"record" => r}), do: name(r["id"], r["title"])

  # UI-148 §3, §4, §5: The reply that lists the records with an edge to a record
  defp no_edge_to(read, f, held) do
    who = if f[:all], do: "No record", else: "No standing record"
    edge = if read == "uses", do: "uses", else: "has an edge to"
    "#{who} #{edge} #{held_name(held)}.\n"
  end

  # BR-281: A search finds by its words each record that holds any of them
  defp words(given), do: given |> Enum.flat_map(&String.split/1) |> Enum.filter(&String.match?(String.replace_invalid(&1), ~r/[\p{L}\p{N}]/u))

  # UI-157 §1, §2, §3: The reply that lists the records a search finds
  defp found([], given, f), do: holds_none(words(given), f)
  defp found(found, _given, _f), do: lines(found, fn h -> name(h["id"], h["title"]) <> sections_hit(h["sections"]) end)

  # UI-157 §4, §5: The reply that lists the records a search finds
  # BR-280: A search gives up to ten standing records nearest in meaning
  defp nearest([]), do: ""
  defp nearest(nearest), do: "\nNearest in meaning, though they may not bear on the search:\n" <> lines(nearest, &name(&1["id"], &1["title"]))

  # UI-157 §6: The reply that lists the records a search finds
  defp not_compared(%{"without_vector" => none, "standing" => standing}) when none > 0,
    do: "\n#{none} of #{standing} standing records cannot be compared by meaning yet: search again later.\n"

  defp not_compared(_answer), do: ""

  # UI-157 §2, §3: The reply that lists the records a search finds
  defp holds_none(words, f) do
    who = if f[:all], do: "No record", else: "No standing record"
    "#{who} holds #{Enum.join(words, " or ")}.\n"
  end

  defp get(http, base, f, q, render), do: answered(http.(:get, path(base, q), nil), f, render)

  defp answered({:ok, 200, answer}, f, _render) when is_map_key(f, :json), do: {0, JSON.encode!(answer) <> "\n"}
  defp answered({:ok, 200, answer}, _f, render), do: {0, render.(answer)}
  defp answered(other, f, _render), do: failed(other, f)

  # IO-215: recs-db's answer under --json
  # IO-182 §1: Exit statuses and streams of recs-db
  defp failed({:ok, _status, answer}, f) when is_map_key(f, :json), do: {1, JSON.encode!(answer) <> "\n"}
  defp failed(other, _f), do: failed(other)

  defp failed({:ok, 404, %{"error" => message}}), do: {1, message <> "\n"}
  # IO-182 §1: Exit statuses and streams of recs-db
  defp failed({:ok, 400, %{"error" => message}}), do: {1, message <> "\n"}
  # UI-184: The reply recs-db gives when the service cannot be reached or fails
  # IO-182 §3: Exit statuses and streams of recs-db
  defp failed({:fails, status, answer}), do: {3, "the service answered #{status}: #{String.replace(answer, ~r/[\r\n]+\z/, "")}\n"}
  defp failed({:ok, status, answer}), do: {1, "the service answered #{status}: #{JSON.encode!(answer)}\n"}
  # UI-184 §1: The reply recs-db gives when the service cannot be reached or fails
  # IO-182 §3: Exit statuses and streams of recs-db
  defp failed({:error, {service, reason}}), do: {3, "cannot reach the service at #{service}: #{why(reason)}\n"}
  # UI-184 §2, §3, §4, §5, §6: The reply recs-db gives when the service cannot be reached or fails
  # IO-182 §3: Exit statuses and streams of recs-db
  defp failed({:error, why}), do: {3, "cannot reach the service: #{why}\n"}

  # UI-184 §1: The reply recs-db gives when the service cannot be reached or fails
  # IO-182 §3: Exit statuses and streams of recs-db
  defp why(:timeout), do: why(:etimedout)
  defp why(reason) when reason in [:closed, :socket_closed_remotely, {:shutdown, :server_closed}], do: why(:econnreset)
  defp why(:invalid_uri), do: why(:einval)

  defp why(reason) when is_atom(reason) do
    case List.to_string(:inet.format_error(reason)) do
      "unknown POSIX error" <> _ -> why(:eproto)
      words -> words
    end
  end

  defp why(_reason), do: why(:eproto)

  # IO-218 §shown: An attachment in a record's text
  defp place(f) do
    {:ok, place} = f.place.()
    place
  end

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

  defp sections_hit([]), do: ""
  defp sections_hit(sections), do: " (at " <> Enum.join(sections, ", ") <> ")"

  defp lines(rows, fun), do: Enum.map_join(rows, "", &(fun.(&1) <> "\n"))

  defp citing(r) do
    at = if r["section"], do: ", at #{r["section"]}", else: ""
    cites = if r["sections"] not in [nil, []], do: ", cites" <> sections(r["sections"]), else: ""
    name(r["from"], r["title"]) <> at <> cites <> status_note(r["status"])
  end

  defp cited(r) do
    from = if r["from"], do: "#{r["from"]} ", else: ""
    rel = if r["rel"] == "CITES", do: "cites", else: String.downcase(r["rel"])
    from <> rel <> " " <> r["to"] <> sections(r["sections"]) <> ": " <> r["title"] <> status_note(r["status"])
  end

  # UI-178 §1, §2: The reply that says what a check of the citations finds
  defp stale(r) do
    at = if r["section"], do: ", at #{r["section"]}", else: ""
    succ = if r["successors"] == [], do: "", else: "; superseded by " <> Enum.join(r["successors"], ", ")

    name(r["from"], r["title"]) <> at <> ", cites " <> r["to"] <> sections(r["sections"]) <> ": " <>
      r["to_title"] <> " (#{r["status"]}#{succ})"
  end

  # UI-162 §1, §2, §3: The reply that says which data descriptions Lean does not compile
  # SG-42: A record name in a reply recs-db gives
  defp compiled(%{"standing" => 0}), do: "No data description stands.\n"
  defp compiled(%{"lean" => lean, "not_compiled" => []}), do: "Lean #{lean} compiles every standing data description.\n"

  defp compiled(%{"lean" => lean, "not_compiled" => not_compiled}) do
    Enum.map_join(not_compiled, "", fn d ->
      "Lean #{lean} does not compile #{name(d["id"], d["title"])}:\n" <> Enum.map_join(d["says"], "", &"  #{one_line(&1)}\n")
    end)
  end

  defp status_note("Accepted"), do: ""
  defp status_note(nil), do: ""
  defp status_note(status), do: " (#{status})"

  # UI-173 §3: The reply recs-db gives when asked for a proposal
  # SG-42: A record name in a reply recs-db gives
  defp moved(m) do
    at = if m["from"], do: ", at #{m["from"]},", else: ","
    rel = m["rel"] |> String.downcase() |> String.replace("_", " ")

    name(m["record"], m["title"]) <> at <> " " <> rel <> " " <> m["to"] <> sections(m["edge_sections"]) <> ": " <> m["to_title"] <>
      ", which moves to " <> m["successor"] <> sections(m["sections"]) <> ": " <> m["successor_title"]
  end

  # UI-173: The reply recs-db gives when asked for a proposal
  # SG-42: A record name in a reply recs-db gives
  # SG-34: A proposal named in a reply
  defp proposal(p) do
    last = List.last(p["history"]) || %{}
    status = if p["status"], do: "#{p["status"]} at #{last["at"]}", else: "Open"

    [
      name(p["id"], p["title"]),
      status,
      if(p["records"] != [], do: ["Proposes:" | for(r <- p["records"], do: "  " <> name(r["id"], r["title"]) <> status_note(if(r["status"] == "Proposed", do: nil, else: r["status"])))], else: []),
      if(p["retires"] != [], do: ["Retires:" | for(r <- p["retires"], do: "  " <> name(r["id"], r["title"]) <> ", because " <> unended(r["reason"]))], else: []),
      if(p["moves"] not in [nil, []], do: ["Moves:" | for(m <- p["moves"], do: "  " <> moved(m))], else: [])
    ]
    |> List.flatten()
    |> Enum.join("\n")
    |> Kernel.<>("\n")
  end

  # UI-181 §5: The reply that shows a record
  # ADR-223 §Consequences: Migrate the records once, in place
  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  defp show(s, place) do
    r = s["record"]
    text = &RecordText.fill(&1, s["cites"], place)
    last = List.last(s["history"]) || %{}
    reason = if last["reason"], do: ": " <> unended(last["reason"]), else: ""

    renumbered = if s["renumbered_from"], do: ["#{s["renumbered_from"]} was renumbered #{name(r["id"], r["title"])}."], else: []

    [
      renumbered,
      name(r["id"], r["title"]),
      "#{s["status"]} since #{last["at"]}#{reason}",
      # UI-181: The reply that shows a record
      for(f <- Enum.sort(Map.keys(r)) -- ~w(id kind title text recorded_at former_id), do: "#{f}: #{RecordText.fill(field(r[f]), [], place)}"),
      for(o <- s["supersedes"], do: "Supersedes " <> name(o["id"], o["title"])),
      Enum.flat_map(s["proposals"] || [], &proposed_by/1),
      "",
      # UI-181: The reply that shows a record
      text.(unended(r["text"])),
      if(s["sections"] != [], do: ["", for(p <- s["sections"], do: section(p, text))], else: []),
      if(s["cites"] != [], do: ["", for(c <- s["cites"], do: cited(c))], else: []),
      led_to_by(s)
    ]
    |> List.flatten()
    |> Enum.join("\n")
    |> Kernel.<>("\n")
  end

  # UI-181 §8: The reply that shows a record
  defp led_to_by(%{"status" => status}) when status != "Accepted", do: []
  defp led_to_by(%{"record" => %{"kind" => kind}}) when kind in ~w(UL BC), do: []
  defp led_to_by(%{"led_to_by" => [], "record" => %{"kind" => "UC", "level" => level}}) when level in ["User goal", "Summary"], do: []
  # UI-181 §7: The reply that shows a record
  defp led_to_by(%{"led_to_by" => []}), do: ["", "No use case leads to it."]

  # UI-181 §6: The reply that shows a record
  # SG-42: A record name in a reply recs-db gives
  defp led_to_by(%{"led_to_by" => [%{"edges" => fewest} | _] = leading}) do
    {nearest, others} = Enum.split_while(leading, &(&1["edges"] == fewest))
    more = if others == [], do: "", else: " and #{length(others)} more"
    ["", "Led to by " <> Enum.map_join(nearest, ", ", &name(&1["id"], &1["title"])) <> more]
  end

  defp led_to_by(_shown), do: []

  # UI-181 §3: The reply that shows a record
  defp proposed_by(%{"rel" => "RETIRES", "status" => nil} = q), do: ["Would be retired by " <> name(q["id"], q["title"]) <> " (Open)"]
  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  defp proposed_by(%{"rel" => "RETIRES"}), do: []
  # UI-181: The reply that shows a record
  # SG-34: A proposal named in a reply
  defp proposed_by(q), do: ["Proposed by " <> name(q["id"], q["title"])]

  # UI-181: The reply that shows a record
  # IO-224: A proposal file
  defp unended(text), do: String.replace(text, ~r/[\r\n]+\z/, "")

  defp field(v) when is_list(v), do: Enum.join(v, ", ")
  defp field(v), do: to_string(v)

  defp section(p, text) do
    held = if p["stakeholder"], do: " (#{p["stakeholder"]})", else: ""
    "#{p["kind"]} #{p["key"]}#{held}: #{text.(p["text"])}"
  end

  # UI-130: The reply that names each record standing at one version and not the other
  defp since(%{"version" => version, "records" => []}),
    do: version <> "\nNo record stands at one version and not the other.\n"

  defp since(%{"version" => version, "records" => records}),
    do: version <> "\n" <> lines(records, &(name(&1["id"], &1["title"]) <> if(&1["stands"], do: ", stands", else: ", no longer stands")))

  defp lineage(%{"predecessors" => pre, "successors" => post}) do
    entry = fn r -> "  " <> name(r["id"], r["title"]) <> " (#{r["status"]})" end
    out = []
    out = if pre != [], do: out ++ ["Supersedes:" | Enum.map(pre, entry)], else: out
    out = if post != [], do: out ++ ["Superseded by:" | Enum.map(post, entry)], else: out
    if out == [], do: "Nothing supersedes it, and it supersedes nothing.\n", else: Enum.join(out, "\n") <> "\n"
  end

  # UI-179: The reply that shows a use case and the records it has edges to
  defp context(c, place) do
    r = c["record"]
    own = for t <- c["cited"], do: %{"to" => t["id"], "title" => t["title"]}
    text = &RecordText.fill(&1, own, place)

    cited =
      for t <- c["cited"] do
        [
          "",
          name(t["id"], t["title"]) <> status_note(t["status"]),
          "  cited from " <> Enum.map_join(t["cited_from"], "; ", &((&1["from"] || "the record") <> sections(&1["sections"]))),
          for(s <- t["sections"], do: indented(section(s, &RecordText.fill(&1, t["cites"], place)))),
          if(t["sections"] == [], do: [indented(RecordText.fill(t["text"], t["cites"], place))], else: []),
          for(u <- t["uses"], do: "  uses " <> name(u["id"], u["title"]))
        ]
      end

    [name(r["id"], r["title"]) <> status_note(c["status"]), "", text.(r["text"]), "", for(p <- c["sections"], do: section(p, text)), cited]
    |> List.flatten()
    |> Enum.join("\n")
    |> Kernel.<>("\n")
  end

  # UI-179: The reply that shows a use case and the records it has edges to
  defp indented(text), do: "  " <> String.replace(text, ~r/\n(?=[^\n])/, "\n  ")

  @words ~w(reason says title)

  # IO-201: A handle or an identifier in a file
  @named ~r/\A[A-Z]{1,4}-(\d+|\d{8}-[a-z0-9]{4})\z/

  # BR-278: recs-db points the service's refusal at the named record's heading
  # IO-197 §refused: The service's answer to a record change
  # UI-170: The reply recs-db gives when the service refuses a record change
  defp refused(refusals, file, headings, handle_titles, http) do
    titles = Map.merge(titles(refusals, http), handle_titles)

    "The service refused the change:\n" <>
      Enum.map_join(refusals, "", fn refusal ->
        "  #{refusal["title"] || refusal["rule"]}\n" <> Enum.map_join(refusal["rows"], "", &found(&1, file, headings, titles))
      end)
  end

  defp found(row, file, headings, titles) do
    fields = for {field, held} <- Enum.sort(row), held = List.wrap(held), held != [], do: {field, held}
    said = for {field, held} <- fields, words = Enum.map_join(held, ", ", &one_line(named(field, &1, row, titles))), words != "", do: "#{field}: #{words}"
    lines = for {_, held} <- fields, name <- held, is_map_key(headings, name), uniq: true, do: "      #{file}:#{headings[name]}\n"

    "    #{Enum.join(said, ", ")}\n#{lines}"
  end

  # SG-41: Citation
  # SG-42: A record name in a reply recs-db gives
  # SG-34: A proposal named in a reply
  defp named(field, value, row, titles) when is_map_key(titles, value) and field not in @words do
    name("#{value}#{if field == "record", do: sections(List.wrap(row["section"]))}", titles[value])
  end

  defp named(_field, value, _row, _titles), do: value

  defp one_line(value), do: value |> to_string() |> String.replace(~r/\s*[\r\n]\s*\z/, "") |> String.replace(~r/\s*[\r\n]\s*/, " ")

  defp titles(refusals, http) do
    ids =
      for %{"rows" => rows} <- refusals, row <- rows, {field, held} <- row, field not in @words, id <- List.wrap(held), is_binary(id) and id =~ @named, uniq: true, do: id

    for id <- ids, {:ok, title} <- [title(id, http)], into: %{}, do: {id, title}
  end

  defp title("TRF-" <> _ = id, http) do
    case http.(:get, "/proposals/#{seg(id)}", nil) do
      {:ok, 200, %{"title" => title}} -> {:ok, title}
      _ -> :none
    end
  end

  defp title(id, http), do: lookup(http).(id)

  # UI-170 §8: The reply recs-db gives when the service refuses a record change
  defp malformed(problems) do
    "The change is malformed:\n" <> Enum.map_join(problems, "", &"  #{&1["at"]}: #{&1["problem"]}\n")
  end
end
