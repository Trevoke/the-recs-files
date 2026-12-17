defmodule RecsDb.CLITest do
  use ExUnit.Case, async: true

  alias RecsDb.CLI

  defp fake(routes) do
    me = self()

    fn method, path, body ->
      send(me, {:request, method, path, body})

      case Enum.find(routes, fn {{m, p}, _} -> m == method and p == path end) do
        {_, {status, answer}} -> {:ok, status, answer}
        nil -> {:ok, 404, %{"error" => "nothing at #{path}"}}
      end
    end
  end

  @term %{
    "record" => %{"id" => "UL-20261015-jvrn", "kind" => "UL", "title" => "Term", "text" => "A word, or a few words."},
    "status" => "Accepted",
    "history" => [
      %{"status" => "Proposed", "at" => "2026-11-28T05:31:12.896550442Z", "reason" => nil},
      %{"status" => "Accepted", "at" => "2026-11-28T05:31:13.000000001Z", "reason" => nil}
    ],
    "sections" => [],
    "cites" => [],
    "supersedes" => []
  }

  test "show names the record by its record name, with its status and text" do
    {0, out} = CLI.run(["show", "UL-20261015-jvrn"], fake([{{:get, "/records/UL-20261015-jvrn"}, {200, @term}}]))
    assert out =~ "UL-20261015-jvrn: Term\n"
    assert out =~ "Accepted since 2026-11-28T05:31:13.000000001Z"
    assert out =~ "A word, or a few words."
  end

  test "show passes a stamp to read as of" do
    {0, _} = CLI.run(["show", "UL-20261015-jvrn", "--as-of", "2026-11-28T05:31:12.896550442Z"], fake([]) |> always(200, @term))
    assert_received {:request, :get, "/records/UL-20261015-jvrn?as_of=2026-11-28T05%3A31%3A12.896550442Z", nil}
  end

  test "show cites each cited record by record name with its sections, from the section that cites it" do
    shown =
      @term
      |> put_in(["record", "kind"], "UC")
      |> Map.put("sections", [%{"kind" => "Step", "key" => "2", "text" => "Agent checks the spelling", "stakeholder" => nil}])
      |> Map.put("cites", [%{"to" => "BR-20261128-aaaa", "title" => "A term is defined once", "rel" => "CITES", "sections" => ["1", "3"], "from" => "2", "status" => "Accepted"}])

    {0, out} = CLI.run(["show", "X"], fake([]) |> always(200, shown))
    assert out =~ "Step 2: Agent checks the spelling"
    assert out =~ "2 cites BR-20261128-aaaa §1, §3: A term is defined once"
  end

  defp shown(text, cites), do: @term |> put_in(["record", "text"], text) |> Map.put("cites", cites)

  test "show writes each edge in the text with the citation of the record it names" do
    s = shown("A reserved book is refused, as [[EX-12 §2]] says.\n", [%{"to" => "EX-12", "title" => "Renew a loan", "sections" => ["2"], "rel" => "CITES"}])
    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5"}, {200, s}}]))
    assert out =~ "A reserved book is refused, as [[EX-12 §2][EX-12 §2: Renew a loan]] says."
  end

  test "an edge with no sections is shown with the record name alone" do
    s = shown("See [[EX-7]].\n", [%{"to" => "EX-7", "title" => "Loan", "sections" => [], "rel" => "CITES"}])
    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5"}, {200, s}}]))
    assert out =~ "See [[EX-7][EX-7: Loan]]."
  end

  # IO-81: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets
  # ADR-114 §Decision: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says
  test "a described edge is shown as the text holds it, beside a cited edge filled in" do
    s = shown("The library [[EX-13][lent]] the book, as [[EX-12 §2]] says.\n",
              [%{"to" => "EX-13", "title" => "Lend", "sections" => [], "rel" => "USES"},
               %{"to" => "EX-12", "title" => "Renew a loan", "sections" => ["2"], "rel" => "CITES"}])
    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5"}, {200, s}}]))
    assert out =~ "The library [[EX-13][lent]] the book, as [[EX-12 §2][EX-12 §2: Renew a loan]] says."
  end

  test "text inside a block is shown as it is" do
    text = "#+begin_src lean\n[[EX-12 §2]]\n#+end_src\n[[EX-12 §2, §3]]\n"
    s = shown(text, [%{"to" => "EX-12", "title" => "Renew a loan", "sections" => ["2", "3"], "rel" => "CITES"}])
    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5"}, {200, s}}]))
    assert out =~ "#+begin_src lean\n[[EX-12 §2]]\n#+end_src\n[[EX-12 §2, §3][EX-12 §2, §3: Renew a loan]]"
  end

  test "show --as-of fills in from the edges the service gave as of that version" do
    s = shown("As [[EX-15 §3]] says.\n", [%{"to" => "EX-15", "title" => "Renew a loan again", "sections" => ["3"], "rel" => "CITES"}])
    {0, out} = CLI.run(["show", "EX-5", "--as-of", "V"], fake([{{:get, "/records/EX-5?as_of=V"}, {200, s}}]))
    assert out =~ "As [[EX-15 §3][EX-15 §3: Renew a loan again]] says."
  end

  defp edge(to, title), do: %{"to" => to, "title" => title, "sections" => [], "rel" => "CITES"}

  test "a citation of a record that is not among the edges is shown as it is" do
    s = shown("See [[EX-9 §1]] and [[EX-7]].\n", [edge("EX-7", "Loan")])
    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5"}, {200, s}}]))
    assert out =~ "See [[EX-9 §1]] and [[EX-7][EX-7: Loan]]."
  end

  test "an unclosed block runs to the end of the text, and the text before it is filled" do
    s = shown("Before [[EX-7]].\n#+begin_src lean\n[[EX-7]]\n", [edge("EX-7", "Loan")])
    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5"}, {200, s}}]))
    assert out =~ "Before [[EX-7][EX-7: Loan]].\n#+begin_src lean\n[[EX-7]]\n"
  end

  test "show fills the text of a section" do
    s = Map.put(shown("x\n", [edge("EX-7", "Loan")]), "sections", [%{"kind" => "Step", "key" => "1", "text" => "Follow [[EX-7]]", "stakeholder" => nil}])
    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5"}, {200, s}}]))
    assert out =~ "Step 1: Follow [[EX-7][EX-7: Loan]]"
  end

  test "show writes an I/O record's sections after its text, one to a line, in the order given" do
    s =
      Map.put(shown("Each loan slip is one line.\n", []), "sections", [
        %{"kind" => "Section", "key" => "barcode", "text" => "the book's barcode. It has no default.", "stakeholder" => nil},
        %{"kind" => "Section", "key" => "due", "text" => "the day the book is due back. It has no default.", "stakeholder" => nil}
      ])

    {0, out} = CLI.run(["show", "IO-5"], fake([{{:get, "/records/IO-5"}, {200, s}}]))
    # UI-114: The reply that shows a record
    assert out =~
             ~r/Each loan slip is one line\.\n\n+Section barcode: the book's barcode\. It has no default\.\nSection due: the day the book is due back\. It has no default\.\n\z/,
           "show writes each Section after the text, one to a line, in the order the service gave them"
  end

  test "a section holds no space, so a citation with one is shown as it is" do
    s = shown("See [[EX-7 §2 3]].\n", [edge("EX-7", "Loan")])
    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5"}, {200, s}}]))
    assert out =~ "See [[EX-7 §2 3]]."
  end

  test "context fills the text of a section of a cited record" do
    c = %{
      "record" => %{"id" => "UC-1", "title" => "Renew", "text" => "x\n"},
      "status" => "Accepted",
      "sections" => [],
      "cited" => [
        %{"id" => "EX-12", "title" => "Renew a loan", "status" => "Accepted", "text" => "t", "cites" => [edge("EX-3", "Loan")], "cited_from" => [%{"from" => nil, "sections" => ["2"]}], "sections" => [%{"kind" => "Step", "key" => "2", "text" => "Rests on [[EX-3]]", "stakeholder" => nil}], "uses" => []}
      ]
    }

    {0, out} = CLI.run(["context", "UC-1"], fake([{{:get, "/records/UC-1/context"}, {200, c}}]))
    assert out =~ "Step 2: Rests on [[EX-3][EX-3: Loan]]"
  end

  test "context writes each edge in the texts with the citation of the record it names" do
    c = %{
      "record" => %{"id" => "UC-1", "title" => "Renew", "text" => "Follows [[EX-12 §2]].\n"},
      "status" => "Accepted",
      "sections" => [],
      "cited" => [
        %{"id" => "EX-12", "title" => "Renew a loan", "status" => "Accepted", "text" => "Rests on [[EX-3]].\n", "cites" => [%{"to" => "EX-3", "title" => "Loan"}], "cited_from" => [%{"from" => nil, "sections" => ["2"]}], "sections" => [], "uses" => []}
      ]
    }

    {0, out} = CLI.run(["context", "UC-1"], fake([{{:get, "/records/UC-1/context"}, {200, c}}]))
    assert out =~ "Follows [[EX-12 §2][EX-12 §2: Renew a loan]]."
    assert out =~ "Rests on [[EX-3][EX-3: Loan]]."
  end

  test "a record not in the store is said to be missing, by its identifier" do
    assert {1, out} = CLI.run(["show", "UC-20261128-zzzz"], fake([]))
    assert out =~ "UC-20261128-zzzz"
  end

  test "search lists each record by record name" do
    hits = [%{"id" => "UL-20261015-jvrn", "title" => "Term", "kind" => "UL", "status" => "Accepted", "score" => 1.0, "sections" => []}]
    {0, out} = CLI.run(["search", "bounded", "context"], fake([]) |> always(200, hits))
    assert out == "UL-20261015-jvrn: Term\n"
    assert_received {:request, :get, "/search?q=bounded+context", nil}
  end

  test "uses, cites and cited-by list records by record name" do
    rows = [%{"from" => "BR-20261128-aaaa", "title" => "A term is defined once", "section" => nil, "sections" => [], "rel" => "USES", "status" => "Accepted"}]
    {0, out} = CLI.run(["uses", "UL-20261015-jvrn"], fake([]) |> always(200, rows))
    assert out == "BR-20261128-aaaa: A term is defined once\n"

    cited = [%{"from" => "UC-20261128-aaaa", "title" => "Rename a term", "section" => "2", "sections" => ["1"], "rel" => "CITES", "status" => "Accepted"}]
    {0, out} = CLI.run(["cited-by", "BR-20261128-aaaa"], fake([]) |> always(200, cited))
    assert out == "UC-20261128-aaaa: Rename a term, at 2, cites §1\n"
  end

  test "lineage lists predecessors and successors by record name" do
    answer = %{
      "predecessors" => [%{"id" => "F-20261014-bhn8", "title" => "A superseded record names its successor", "status" => "Superseded", "depth" => 1}],
      "successors" => []
    }

    {0, out} = CLI.run(["lineage", "F-20261027-jtb9"], fake([]) |> always(200, answer))
    assert out =~ "Supersedes:\n  F-20261014-bhn8: A superseded record names its successor (Superseded)"
  end

  # UI-109: The reply that names each record standing at one version and not the other
  test "since names the later version, then each record standing at one version and not the other" do
    answer = %{
      "version" => "2026-12-11T22:30:10.735039770Z",
      "since" => "2026-12-01T09:14:02.118400310Z",
      "records" => [
        %{"id" => "EX-4", "title" => "Use pub/sub for overdue notices", "stands" => false},
        %{"id" => "EX-6", "title" => "A late book is fined", "stands" => true},
        %{"id" => "EX-29", "title" => "Serve the catalogue over HTTP", "stands" => false},
        %{"id" => "EX-34", "title" => "Serve the catalogue over HTTP and gRPC", "stands" => true}
      ]
    }

    # UI-109: The reply that names each record standing at one version and not the other
    assert {0, out} = CLI.run(["since", "2026-12-01T09:14:02.118400310Z"], fake([]) |> always(200, answer)),
           "since ends with status 0"

    # UI-109: The reply that names each record standing at one version and not the other
    assert out ==
             "2026-12-11T22:30:10.735039770Z\n" <>
               "EX-4: Use pub/sub for overdue notices, no longer stands\n" <>
               "EX-6: A late book is fined, stands\n" <>
               "EX-29: Serve the catalogue over HTTP, no longer stands\n" <>
               "EX-34: Serve the catalogue over HTTP and gRPC, stands\n",
           "since gives the later version, then each record by its name, with whether it stands"

    # UI-109: The reply that names each record standing at one version and not the other
    assert_received {:request, :get, "/since?since=2026-12-01T09%3A14%3A02.118400310Z", nil}
  end

  # UI-109: The reply that names each record standing at one version and not the other
  test "since where no record stands at one version and not the other says so under the later version" do
    answer = %{"version" => "2026-12-11T22:30:10.735039770Z", "since" => "2026-12-01T09:14:02.118400310Z", "records" => []}

    # UI-109: The reply that names each record standing at one version and not the other
    assert {0, out} =
             CLI.run(["since", "2026-12-01T09:14:02.118400310Z", "--as-of", "2026-12-11T22:30:10.735039770Z"], fake([]) |> always(200, answer)),
           "since ends with status 0"

    # UI-109: The reply that names each record standing at one version and not the other
    assert out == "2026-12-11T22:30:10.735039770Z\nNo record stands at one version and not the other.\n",
           "since gives the later version, then that no record stands at one version and not the other"

    # UI-109: The reply that names each record standing at one version and not the other
    assert_received {:request, :get, "/since?since=2026-12-01T09%3A14%3A02.118400310Z&as_of=2026-12-11T22%3A30%3A10.735039770Z", nil}
  end

  # UI-109: The reply that names each record standing at one version and not the other
  # IO-147: Exit statuses and streams of recs-db
  test "since where the later version is earlier than the other says only that, with status 1" do
    answer = %{"version" => "2026-12-01T09:14:02.118400310Z", "since" => "2026-12-11T22:30:10.735039770Z"}

    # UI-109: The reply that names each record standing at one version and not the other
    # IO-147: Exit statuses and streams of recs-db
    assert {1, out} =
             CLI.run(["since", "2026-12-11T22:30:10.735039770Z", "--as-of", "2026-12-01T09:14:02.118400310Z"], fake([]) |> always(422, answer)),
           "since ends with status 1 where the later version is earlier than the other"

    # UI-109: The reply that names each record standing at one version and not the other
    # IO-147: Exit statuses and streams of recs-db
    assert out == "2026-12-01T09:14:02.118400310Z is earlier than 2026-12-11T22:30:10.735039770Z.\n",
           "since says only that the later version is earlier than the other"
  end

  # IO-147: Exit statuses and streams of recs-db
  test "since with --json gives the service's answer, with the same status" do
    answer = %{"version" => "2026-12-11T22:30:10.735039770Z", "since" => "2026-12-01T09:14:02.118400310Z", "records" => []}
    # IO-147: Exit statuses and streams of recs-db
    assert {0, out} = CLI.run(["--json", "since", "2026-12-01T09:14:02.118400310Z"], fake([]) |> always(200, answer)),
           "since --json ends with status 0 for an answer"

    # IO-147: Exit statuses and streams of recs-db
    assert JSON.decode!(out) == answer, "since --json writes the service's answer"

    earlier = %{"version" => "2026-12-01T09:14:02.118400310Z", "since" => "2026-12-11T22:30:10.735039770Z"}
    # IO-147: Exit statuses and streams of recs-db
    assert {1, out} = CLI.run(["--json", "since", "2026-12-11T22:30:10.735039770Z", "--as-of", "2026-12-01T09:14:02.118400310Z"], fake([]) |> always(422, earlier)),
           "since --json ends with status 1 for the refusal"

    # IO-147: Exit statuses and streams of recs-db
    assert JSON.decode!(out) == earlier, "since --json writes the service's refusal"
  end

  test "projection lists the record names of a kind, one to a line" do
    answer = [%{"id" => "UL-20261015-3avc", "title" => "Category"}, %{"id" => "UL-20261015-jvrn", "title" => "Term"}]
    {0, out} = CLI.run(["projection", "UL"], fake([]) |> always(200, answer))
    assert out == "UL-20261015-3avc: Category\nUL-20261015-jvrn: Term\n"
    assert_received {:request, :get, "/projections/UL", nil}
  end

  test "projection passes --proposed and --as-of to the service" do
    {0, _} = CLI.run(["projection", "F", "--proposed", "--as-of", "2026-11-28T05:31:12Z"], fake([]) |> always(200, []))
    assert_received {:request, :get, "/projections/F?as_of=2026-11-28T05%3A31%3A12Z&proposed=true", nil}
  end

  test "an empty projection says so" do
    {0, out} = CLI.run(["projection", "F"], fake([]) |> always(200, []))
    assert out == "No standing F records.\n"
    {0, out} = CLI.run(["projection", "F", "--proposed"], fake([]) |> always(200, []))
    assert out == "No proposed F records.\n"
  end

  test "projection with --json gives the raw answer" do
    answer = [%{"id" => "UL-20261015-jvrn", "title" => "Term"}]
    {0, out} = CLI.run(["--json", "projection", "UL"], fake([]) |> always(200, answer))
    assert JSON.decode!(out) == answer
  end

  test "an unknown kind is reported as the service says" do
    {1, out} = CLI.run(["projection", "XYZ"], fake([]) |> always(404, %{"error" => "no projection of kind XYZ"}))
    assert out == "no projection of kind XYZ\n"
  end

  test "revise sends the revision file as one revise operation and prints its name, version and what it abandoned" do
    path = copy("revision-replace")
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{}, "abandoned" => []}
    {0, out} = CLI.run(["revise", path], fake([{{:post, "/changes"}, {200, answer}}]))
    assert out == "TRF-7: Define a quote revised at V\n"

    assert_received {:request, :post, "/changes",
                     %{"op" => "revise", "proposal" => "TRF-7", "records" => [%{"id" => "EX-36"}], "remove" => ["EX-4"], "dry_run" => false}}
  end

  # BR-221 §2: recs-db writes the identifiers the service drew into the file
  test "revise --dry-run sends the revision as a dry run and writes nothing into the file" do
    path = copy("revision-replace")
    {0, out} = CLI.run(["revise", path, "--dry-run"], fake([{{:post, "/changes"}, {200, %{"version" => "V", "dry_run" => true}}}]))
    assert out =~ "nothing was written"
    assert_received {:request, :post, "/changes", %{"op" => "revise", "dry_run" => true}}
    # BR-221 §2: recs-db writes the identifiers the service drew into the file
    assert File.read!(path) == File.read!("test/fixtures/revision-replace"), "the revision file is as it was"
  end

  # BR-221 §4: recs-db writes the identifiers the service drew into the file
  test "revise writes the identifier drawn for each record it adds into its edges, and no proposal keyword" do
    path = copy("revision-add")
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{"?expiry" => "UL-37"}, "abandoned" => []}
    {0, _} = CLI.run(["revise", path], fake([{{:post, "/changes"}, {200, answer}}]))
    # BR-221 §4: recs-db writes the identifiers the service drew into the file
    assert File.read!(path) == "#+REVISES: TRF-7\n\n* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:IDENTIFIER: UL-37\n:END:\nThe last day.\n",
           "recs-db writes :IDENTIFIER: UL-37 into the edges of ?expiry, and changes nothing else in the file"
  end

  @ex4 {{:get, "/records/EX-4"}, {200, %{"record" => %{"id" => "EX-4", "title" => "Use pub/sub for job notifications"}}}}

  defp copy(fixture, replacements \\ []) do
    path = RecsDb.TestTmp.path(fixture)
    text = File.read!(Path.join("test/fixtures", fixture))
    File.write!(path, Enum.reduce(replacements, text, fn {from, to}, t -> String.replace(t, from, to) end))
    path
  end

  test "propose sends the proposal file as one propose operation and prints its name and version" do
    path = copy("define-a-quote")
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{"?quote" => "UL-36"}}
    {0, out} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {200, answer}}]))
    assert out == "TRF-7: Define a quote proposed at V\n"

    assert_received {:request, :post, "/changes",
                     %{"op" => "propose", "title" => "Define a quote", "dry_run" => false,
                       "records" => [%{"handle" => "?quote"}], "retires" => [%{"id" => "EX-4"}], "moves" => []}}
  end

  test "a file recs-db refuses is not sent, and the refusal points at its line" do
    path = copy("define-a-quote")
    File.write!(path, String.replace(File.read!(path), ":KIND: UL", ":KIND: F"))
    assert {2, "#{path}:6: a record of KIND F is no longer drafted\n"} == CLI.run(["propose", path], fake([]))
    refute_received {:request, :post, _, _}
  end

  # BR-229 §2: A file or object not wholly in its form is refused whole
  # IO-107: A block in a record's text
  test "the one where a block has no end line" do
    path = copy("define-a-quote", [{"The price offered", "#+begin_src html\n<ol>\n</ol>\nThe price offered"}])

    # UC-221 §1a1: Send a proposal
    assert {_, out} = CLI.run(["propose", path], fake([@ex4])), "recs-db answers the send"
    # BR-229 §2: A file or object not wholly in its form is refused whole
    # UI-113: The reply recs-db gives when it refuses a file
    assert out == "#{path}:9: this block has no end line\n", "recs-db points at the line that begins the block"

    # BR-229 §2: A file or object not wholly in its form is refused whole
    refute_received {:request, :post, _, _}, "recs-db sends nothing"
  end

  # BR-229 §3: A file or object not wholly in its form is refused whole
  # IO-126: A record in a file
  test "the one where one record of two has an edge name recs-db does not read" do
    expiry = "* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:BELONGS_TO: EX-2\n:USE: ?quote\n:END:\nThe last day.\n\n* Retire EX-4"
    path = copy("define-a-quote", [{"* Retire EX-4", expiry}])

    # UC-221 §1a1: Send a proposal
    assert {_, out} = CLI.run(["propose", path], fake([@ex4])), "recs-db answers the send"
    # BR-229 §3: A file or object not wholly in its form is refused whole
    # UI-113: The reply recs-db gives when it refuses a file
    assert out == "#{path}:15: USE is no edge name recs-db reads\n", "recs-db points at the line of :USE:"

    # BR-229 §3: A file or object not wholly in its form is refused whole
    refute_received {:request, :post, _, _}, "recs-db sends nothing, ?quote with it"
  end

  @quote_text "valid until its expiry date."
  @titled_edge "[[EX-3 §2: Renew a loan]]"
  @described_edge_with_sections "[[EX-3 §2][the renewal]]"

  # IO-164: An edge in a record's text
  # ADR-152 §Decision: Write each edge in a record's text with no record name
  # BR-229: A file or object not wholly in its form is refused whole
  # UC-221 §1a1: Send a proposal
  test "recs-db refuses the whole proposal file where an edge in a record's text holds the title of the record it names" do
    path = copy("define-a-quote", [{@quote_text, "valid until its expiry date, as #{@titled_edge} says."}])

    # UC-221 §1a1: Send a proposal
    assert {_, out} = CLI.run(["propose", path], fake([@ex4])), "recs-db answers the send"
    # BR-229: A file or object not wholly in its form is refused whole
    # UI-113: The reply recs-db gives when it refuses a file
    assert out == "#{path}:9: #{@titled_edge} is no edge recs-db reads\n",
           "recs-db points at the line of the edge, saying what is wrong there"

    # BR-229: A file or object not wholly in its form is refused whole
    refute_received {:request, :post, _, _}, "recs-db sends nothing"
  end

  # IO-164: An edge in a record's text
  # BR-229: A file or object not wholly in its form is refused whole
  # UC-221 §1a1: Send a proposal
  test "recs-db refuses the whole proposal file where an edge opened by [[ does not close on its line" do
    for {text, opened} <- [{"valid until its expiry date, as [[EX-3\n§2]] says.", "[[EX-3"}, {"valid until [[EX-3 is due.", "[[EX-3 is due."}] do
      path = copy("define-a-quote", [{@quote_text, text}])

      # UC-221 §1a1: Send a proposal
      assert {_, out} = CLI.run(["propose", path], fake([@ex4])), "recs-db answers the send"
      # IO-164: An edge in a record's text
      # BR-229: A file or object not wholly in its form is refused whole
      # UI-113: The reply recs-db gives when it refuses a file
      assert out == "#{path}:9: #{opened} opens an edge that does not close on its line\n",
             "recs-db points at the line of the [[, saying the edge does not close on it"

      # BR-229: A file or object not wholly in its form is refused whole
      refute_received {:request, :post, _, _}, "recs-db sends nothing for #{inspect(text)}"
    end
  end

  # IO-164: An edge in a record's text
  # IO-107: A block in a record's text
  # BR-229: A file or object not wholly in its form is refused whole
  test "recs-db sends a proposal file whose edge holds a tab or a no-break space where the grammar of an edge allows any VCHAR" do
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{}, "abandoned" => []}

    for edge <- ["[[EX-3][a\tb]]", "[[EX-3 §a\u00A0b]]", "[[EX-3 §2\t]]"] do
      path = copy("define-a-quote", [{":BELONGS_TO: EX-2", ":BELONGS_TO: EX-2\n:USES: EX-3"}, {@quote_text, "valid as long as #{edge} says."}])

      # BR-229: A file or object not wholly in its form is refused whole
      assert {0, _} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {200, answer}}])),
             "recs-db sends the proposal file holding #{inspect(edge)}"

      # BR-206: recs-db sends a file's records as the file holds them
      assert_received {:request, :post, "/changes", %{"records" => [%{"text" => text}]}}, "recs-db sends the record"
      # BR-206: recs-db sends a file's records as the file holds them
      assert text =~ edge, "recs-db sends #{inspect(edge)} as the file holds it"
    end
  end

  # IO-164: An edge in a record's text
  # IO-107: A block in a record's text
  # IO-157: A handle or an identifier in a file
  # BR-229: A file or object not wholly in its form is refused whole
  # UC-221 §1a1: Send a proposal
  test "recs-db refuses the whole proposal file where an edge whose section holds a tab names a handle that heads no record of the file, as it does without the tab" do
    for edge <- ["[[?nope §2]]", "[[?nope §2\t]]"] do
      path = copy("define-a-quote", [{@quote_text, "valid as long as #{edge} says."}])

      # UC-221 §1a1: Send a proposal
      assert {_, out} = CLI.run(["propose", path], fake([@ex4])), "recs-db answers the send"
      # IO-164: An edge in a record's text
      # IO-157: A handle or an identifier in a file
      # BR-229: A file or object not wholly in its form is refused whole
      # UI-113: The reply recs-db gives when it refuses a file
      assert out == "#{path}:9: ?nope heads no record of this file\n",
             "recs-db points at the line of #{inspect(edge)}, saying ?nope heads no record of this file"

      # BR-229: A file or object not wholly in its form is refused whole
      refute_received {:request, :post, _, _}, "recs-db sends nothing for #{inspect(edge)}"
    end
  end

  # IO-164: An edge in a record's text
  # BR-229: A file or object not wholly in its form is refused whole
  # UC-221 §1a1: Send a proposal
  test "recs-db refuses the whole proposal file where an edge's words are empty or hold a bracket" do
    for edge <- ["[[EX-3][]]", "[[EX-3][a [b] c]]"] do
      path = copy("define-a-quote", [{@quote_text, "valid until #{edge} is due."}])

      # UC-221 §1a1: Send a proposal
      assert {_, out} = CLI.run(["propose", path], fake([@ex4])), "recs-db answers the send"
      # BR-229: A file or object not wholly in its form is refused whole
      # UI-113: The reply recs-db gives when it refuses a file
      assert out == "#{path}:9: #{edge} is no edge recs-db reads\n",
             "recs-db points at the line of #{edge}, saying what is wrong there"

      # BR-229: A file or object not wholly in its form is refused whole
      refute_received {:request, :post, _, _}, "recs-db sends nothing for #{edge}"
    end
  end

  # IO-164: An edge in a record's text
  # BR-229: A file or object not wholly in its form is refused whole
  # UC-221 §1a1: Send a proposal
  test "recs-db refuses the whole proposal file where an edge in a record's text gives both sections and words" do
    path = copy("define-a-quote", [{@quote_text, "valid until #{@described_edge_with_sections} is due."}])

    # UC-221 §1a1: Send a proposal
    assert {_, out} = CLI.run(["propose", path], fake([@ex4])), "recs-db answers the send"
    # BR-229: A file or object not wholly in its form is refused whole
    # UI-113: The reply recs-db gives when it refuses a file
    assert out == "#{path}:9: #{@described_edge_with_sections} is no edge recs-db reads\n",
           "recs-db points at the line of the edge, saying what is wrong there"

    # BR-229: A file or object not wholly in its form is refused whole
    refute_received {:request, :post, _, _}, "recs-db sends nothing"
  end

  # IO-164: An edge in a record's text
  # ADR-152 §Decision: Write each edge in a record's text with no record name
  # BR-229: A file or object not wholly in its form is refused whole
  # UC-221 §1a1: Send a proposal
  test "recs-db refuses the whole revision file where an edge in a record's text holds a title, or both sections and words" do
    for edge <- [@titled_edge, @described_edge_with_sections] do
      path = copy("revision-replace", [{"valid for thirty days.", "valid as long as #{edge} says."}])

      # UC-221 §1a1: Send a proposal
      assert {_, out} = CLI.run(["revise", path], fake([@ex4])), "recs-db answers the send"
      # BR-229: A file or object not wholly in its form is refused whole
      # UI-113: The reply recs-db gives when it refuses a file
      assert out == "#{path}:8: #{edge} is no edge recs-db reads\n",
             "recs-db points at the line of #{edge}, saying what is wrong there"

      # BR-229: A file or object not wholly in its form is refused whole
      refute_received {:request, :post, _, _}, "recs-db sends nothing for #{edge}"
    end
  end

  @fine_rule_edge "[[EX-6][the fine rule]]"
  @words_for_a_cited_record "#{@fine_rule_edge} gives words for EX-6, which this record neither uses nor calls"

  # IO-164: An edge in a record's text
  # IO-126: A record in a file
  # BR-229: A file or object not wholly in its form is refused whole
  # UC-221 §1a1: Send a proposal
  test "recs-db refuses the whole proposal file where a record's text gives words for a business rule it cites" do
    path = copy("define-a-quote", [{":BELONGS_TO: EX-2", ":BELONGS_TO: EX-2\n:CITES: EX-6"}, {@quote_text, "valid as long as #{@fine_rule_edge} says."}])

    # UC-221 §1a1: Send a proposal
    assert {_, out} = CLI.run(["propose", path], fake([@ex4])), "recs-db answers the send"
    # BR-229: A file or object not wholly in its form is refused whole
    # UI-113: The reply recs-db gives when it refuses a file
    assert out == "#{path}:10: #{@words_for_a_cited_record}\n",
           "recs-db points at the line of #{@fine_rule_edge}, saying EX-6 is neither used nor called"

    # BR-229: A file or object not wholly in its form is refused whole
    refute_received {:request, :post, _, _}, "recs-db sends nothing"
  end

  # IO-164: An edge in a record's text
  # IO-126: A record in a file
  # BR-229 §1: A file or object not wholly in its form is refused whole
  test "recs-db sends a proposal file whose record's text gives words for a term its edges use" do
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{}, "abandoned" => []}
    edge = "[[EX-36][loan]]"
    path = copy("define-a-quote", [{":BELONGS_TO: EX-2", ":BELONGS_TO: EX-2\n:USES: EX-36"}, {@quote_text, "valid for the #{edge}."}])

    # BR-229 §1: A file or object not wholly in its form is refused whole
    assert {0, _} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {200, answer}}])),
           "recs-db sends the proposal file holding #{edge}"

    # BR-206: recs-db sends a file's records as the file holds them
    assert_received {:request, :post, "/changes", %{"records" => [%{"text" => text}]}}, "recs-db sends the record"
    # BR-206: recs-db sends a file's records as the file holds them
    assert text =~ edge, "recs-db sends #{edge} as the file holds it"
  end

  # IO-164: An edge in a record's text
  # IO-126: A record in a file
  # BR-229 §1: A file or object not wholly in its form is refused whole
  test "recs-db sends a proposal file whose use case gives words for a use case one of its steps calls" do
    ex5 = {{:get, "/records/EX-5"}, {200, %{"record" => %{"id" => "EX-5", "title" => "Return a book"}}}}
    answer = %{"version" => "V", "proposal" => "TRF-9", "title" => "Renew loans for a fixed period", "ids" => %{}}
    edge = "[[EX-70][takes the payment]]"

    path =
      copy("move-proposal", [
        {":SUPERSEDES: EX-3", ":SUPERSEDES: EX-3\n:CALLS: EX-70 from 5"},
        {"5. The library refuses a reserved book.", "5. The library #{edge}."}
      ])

    # BR-229 §1: A file or object not wholly in its form is refused whole
    assert {0, _} = CLI.run(["supersede", path], fake([ex5, {{:post, "/changes"}, {200, answer}}])),
           "recs-db sends the proposal file holding #{edge}"

    # BR-206: recs-db sends a file's records as the file holds them
    assert_received {:request, :post, "/changes", %{"records" => [%{"text" => text}]}}, "recs-db sends the use case"
    # BR-206: recs-db sends a file's records as the file holds them
    assert text =~ edge, "recs-db sends #{edge} as the file holds it"
  end

  # IO-164: An edge in a record's text
  # IO-126: A record in a file
  # BR-229: A file or object not wholly in its form is refused whole
  # UC-221 §1a1: Send a proposal
  test "recs-db refuses the whole revision file where a record's text gives words for a record it cites" do
    path = copy("revision-replace", [{":BELONGS_TO: EX-2", ":BELONGS_TO: EX-2\n:CITES: EX-6"}, {"valid for thirty days.", "valid as long as #{@fine_rule_edge} says."}])

    # UC-221 §1a1: Send a proposal
    assert {_, out} = CLI.run(["revise", path], fake([@ex4])), "recs-db answers the send"
    # BR-229: A file or object not wholly in its form is refused whole
    # UI-113: The reply recs-db gives when it refuses a file
    assert out == "#{path}:9: #{@words_for_a_cited_record}\n",
           "recs-db points at the line of #{@fine_rule_edge}, saying EX-6 is neither used nor called"

    # BR-229: A file or object not wholly in its form is refused whole
    refute_received {:request, :post, _, _}, "recs-db sends nothing"
  end

  # IO-107: A block in a record's text
  # BR-201 §2: recs-db reads no line of a block as a heading, edge or section
  # BR-229: A file or object not wholly in its form is refused whole
  test "recs-db sends a proposal file or a revision file whose record's text holds, inside a block, an edge with a title or with both sections and words" do
    block = "#+begin_example\nAs #{@titled_edge} says.\nUntil #{@described_edge_with_sections} is due.\n#+end_example"
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{}, "abandoned" => []}

    proposal = copy("define-a-quote", [{"The price offered for a set of line items, #{@quote_text}", block}])
    # BR-229: A file or object not wholly in its form is refused whole
    assert {0, _} = CLI.run(["propose", proposal], fake([@ex4, {{:post, "/changes"}, {200, answer}}])),
           "recs-db sends the proposal file"

    # BR-206: recs-db sends a file's records as the file holds them
    assert_received {:request, :post, "/changes", %{"op" => "propose", "records" => [%{"text" => text}]}}, "recs-db sends the record"
    # BR-206 §1: recs-db sends a file's records as the file holds them
    # IO-107: A block in a record's text
    assert text == block <> "\n", "recs-db sends the block as the file holds it"

    revision = copy("revision-replace", [{"The price offered for a set of line items, valid for thirty days.", block}])
    # BR-229: A file or object not wholly in its form is refused whole
    assert {0, _} = CLI.run(["revise", revision], fake([@ex4, {{:post, "/changes"}, {200, answer}}])),
           "recs-db sends the revision file"

    # BR-206: recs-db sends a file's records as the file holds them
    assert_received {:request, :post, "/changes", %{"op" => "revise", "records" => [%{"text" => text}]}}, "recs-db sends the record"
    # BR-206 §1: recs-db sends a file's records as the file holds them
    # IO-107: A block in a record's text
    assert text == block <> "\n", "recs-db sends the block as the file holds it"
  end

  # BR-230 §4: recs-db does not send a file twice
  # UC-221 §1a1: Send a proposal
  test "recs-db refuses the whole proposal file sent again without its proposal keyword, pointing at the IDENTIFIER's line" do
    path = copy("define-a-quote")
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{"?quote" => "UL-36"}}
    # BR-221: recs-db writes the identifiers the service drew into the file
    assert {0, _} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {200, answer}}])), "the service makes the proposal"
    # BR-221: recs-db writes the identifiers the service drew into the file
    assert_received {:request, :post, "/changes", _}, "recs-db sends the file once"

    File.write!(path, String.replace(File.read!(path), "#+PROPOSAL: TRF-7\n", ""))
    # UC-221 §1a1: Send a proposal
    assert {_, out} = CLI.run(["propose", path], fake([@ex4])), "recs-db answers the send"
    # BR-230 §4: recs-db does not send a file twice
    # UI-113: The reply recs-db gives when it refuses a file
    assert out == "#{path}:8: ?quote carries an identifier already\n",
           "recs-db points at the line of the IDENTIFIER"

    # BR-230 §4: recs-db does not send a file twice
    refute_received {:request, :post, _, _}, "recs-db sends nothing the second time"
  end

  defp lending(io_text) do
    path = copy("lend-a-book")
    [head, _] = String.split(File.read!(path), ":KIND: IO\n:END:\n")
    File.write!(path, head <> ":KIND: IO\n:END:\n" <> io_text)
    path
  end

  defp as_given(path), do: Path.relative_to(path, File.cwd!(), force: true)

  defp lending_with(from, to) do
    text = File.read!("test/fixtures/lend-a-book") |> String.split(":KIND: IO\n:END:\n") |> List.last()
    lending(String.replace(text, from, to))
  end

  @each_part {"Each rule:", "Each part:"}
  @second_barcode {"- due: the day the book is due back. It has no default.\n",
                   "- due: the day the book is due back. It has no default.\n- barcode: the copy's barcode. It has no default.\n"}
  @shelf_marks {"- due: the day the book is due back. It has no default.\n",
                "- due: the day the book is due back. It has no default.\n- Shelf mark: where the book is shelved. It has no default.\n- shelf  mark: the shelf. It has no default.\n"}

  test "a proposal file whose I/O record gives its form after Grammar, not Format, is refused whole at the grammar's line and not sent" do
    path =
      lending("""
      Grammar (ABNF, RFC 5234), for the slip printed when a book is lent.

          slip     = barcode SP due LF

      Each part:
      - barcode: the book's barcode. It has no default.
      """)

    given = as_given(path)
    {_status, out} = CLI.run(["propose", given], fake([]))
    # BR-229: A file or object not wholly in its form is refused whole
    # UC-221 §1a1: Send a proposal
    # UI-113: The reply recs-db gives when it refuses a file
    assert out == "#{given}:25: this line opens no \"Format: \", where the form is given after the decision and a blank line\n",
           "the file is refused at the grammar's line, 25, by its path as given, saying what that line holds"

    # BR-229: A file or object not wholly in its form is refused whole
    refute_received {:request, _, _, _}, "nothing is sent to the service, the use case with it"
  end

  test "a proposal file whose I/O record is out of its form only in a list is refused at that list's line and not sent" do
    for {{from, to}, line, sentence} <- [
          {@each_part, 31, "this paragraph opens \"Each \" with no list-word: rule, member, section, field or exit status"},
          {@second_barcode, 34, "barcode is the key of an earlier entry"},
          {@shelf_marks, 35, "shelf-mark is the key of an earlier entry"}
        ] do
      path = lending_with(from, to)
      written = File.read!(path)
      given = as_given(path)
      {_status, out} = CLI.run(["propose", given], fake([]))
      # IO-180: The text of an I/O record
      # BR-229: A file or object not wholly in its form is refused whole
      # UI-113: The reply recs-db gives when it refuses a file
      assert out == "#{given}:#{line}: #{sentence}\n", "#{inspect(to)} is refused at line #{line}, saying what that line holds"

      # BR-229: A file or object not wholly in its form is refused whole
      refute_received {:request, _, _, _}, "nothing is sent for #{inspect(to)}"

      # BR-229: A file or object not wholly in its form is refused whole
      assert File.read!(path) == written, "no #+PROPOSAL: and no :IDENTIFIER: line is written into the file refused for #{inspect(to)}"
    end
  end

  @due "- due: the day the book is due back. It has no default.\n"
  @barcode "- barcode: the book's barcode. It has no default.\n"

  test "a proposal file whose I/O record has an entry-key out of its grammar is refused at that entry's line and not sent" do
    for {{from, to}, line, sentence} <- [
          {{@due, "- due [[EX-3 §2]]: the day the book is due back. It has no default.\n"}, 33,
           "this entry's key holds a cites edge, where a key holds only a uses edge"},
          {{@barcode, "- due [[EX-3 §2]]: the book's barcode. It has no default.\n"}, 32,
           "this entry's key holds a cites edge, where a key holds only a uses edge"},
          {{@due, "- due]: the day the book is due back. It has no default.\n"}, 33, "this entry's key holds a \"]\" outside a uses edge"},
          {{@due, "- [[EX-37][Due, date]]: the day the book is due back. It has no default.\n"}, 33,
           "this entry's key holds a uses edge whose words hold \",\""},
          {{@due, "- [[EX-37][Due: date]]: the day the book is due back. It has no default.\n"}, 33,
           "this entry's key holds a uses edge whose words hold \":\""},
          {{@due, "-  due: the day the book is due back. It has no default.\n"}, 33, "this entry's key opens with a space"},
          {{@due, "- due : the day the book is due back. It has no default.\n"}, 33, "this entry's key ends with a space"},
          {{@due, @due <> "- Due: the day the copy is due back. It has no default.\n"}, 34, "due is the key of an earlier entry"}
        ] do
      path = lending_with(from, to)
      written = File.read!(path)
      given = as_given(path)
      {_status, out} = CLI.run(["propose", given], fake([]))
      # UC-221 §1a1: Send a proposal
      # UI-113: The reply recs-db gives when it refuses a file
      # IO-180: The text of an I/O record
      assert out == "#{given}:#{line}: #{sentence}\n", "#{inspect(to)} is refused at line #{line}, saying what that line holds"

      # BR-229: A file or object not wholly in its form is refused whole
      refute_received {:request, _, _, _}, "nothing is sent for #{inspect(to)}"

      # BR-229: A file or object not wholly in its form is refused whole
      assert File.read!(path) == written, "the file refused for #{inspect(to)} is left as it was"
    end
  end

  test "check form refuses a proposal file whose I/O record's entry-key holds a cites edge in the words propose gives, and sends nothing" do
    path = lending_with(@due, "- due [[EX-3 §2]]: the day the book is due back. It has no default.\n")
    given = as_given(path)
    {_status, proposed} = CLI.run(["propose", given], fake([]))
    {_status, checked} = CLI.run(["check", "form", given], fake([]))
    # UI-113: The reply recs-db gives when it refuses a file
    assert checked == "#{given}:33: this entry's key holds a cites edge, where a key holds only a uses edge\n",
           "check form refuses the file at line 33, saying what that line holds"

    # UC-221 §var 2: Send a proposal
    assert checked == proposed, "check form refuses the file in the words propose refuses it in"

    # UC-221 §var 2: Send a proposal
    refute_received {:request, _, _, _}, "nothing is sent, the dry run with it, on propose or on check form"
  end

  test "a proposal file whose I/O record's entry-keys are not in lowercase sends its sections keyed in lowercase, and show writes them so" do
    path = lending_with("- barcode: ", "- Barcode: ") |> tap(&File.write!(&1, String.replace(File.read!(&1), "- due: ", "- Due: ")))
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Print a loan slip when a book is lent", "ids" => %{}}
    {_status, _out} = CLI.run(["propose", path], fake([{{:post, "/changes"}, {200, answer}}]))
    assert_received {:request, :post, "/changes", %{"op" => "propose", "records" => records}}
    slip = Enum.find(records, &(&1["handle"] == "?slip"))

    # IO-180 §section: The text of an I/O record
    # UC-221 §1: Send a proposal
    assert slip["sections"] == [
             %{"kind" => "Section", "key" => "barcode", "text" => "the book's barcode. It has no default."},
             %{"kind" => "Section", "key" => "due", "text" => "the day the book is due back. It has no default."}
           ],
           "the I/O record is sent with its sections keyed barcode and due, each with its entry's text"

    s =
      shown("Each loan slip is one line.\n", [])
      |> put_in(["record", "id"], "IO-5")
      |> put_in(["record", "kind"], "IO")
      |> put_in(["record", "title"], "Loan slip")
      |> Map.put("sections", for(p <- slip["sections"], do: Map.put(p, "stakeholder", nil)))

    {0, out} = CLI.run(["show", "IO-5"], fake([{{:get, "/records/IO-5"}, {200, s}}]))
    # UI-114: The reply that shows a record
    assert out =~ "Section barcode: the book's barcode. It has no default.\nSection due: the day the book is due back. It has no default.\n",
           "show writes Section barcode and Section due, each with its text"
  end

  test "the proposal file of the loan slip in its form is sent" do
    path = copy("lend-a-book")
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Print a loan slip when a book is lent", "ids" => %{}}
    {_status, _out} = CLI.run(["propose", path], fake([{{:post, "/changes"}, {200, answer}}]))
    # BR-229: A file or object not wholly in its form is refused whole
    assert_received {:request, :post, "/changes", %{"op" => "propose"}}, "the file whose I/O record is in its form is sent"
  end

  test "a proposal file refused for its I/O record's form is refused alike by its absolute path, under --json and on check form" do
    {from, to} = @each_part
    path = lending_with(from, to)
    refusal = "#{path}:31: this paragraph opens \"Each \" with no list-word: rule, member, section, field or exit status\n"

    {status, out} = CLI.run(["propose", path], fake([]))
    # UI-113: The reply recs-db gives when it refuses a file
    # UC-221 §1a1: Send a proposal
    assert out == refusal, "the file named by its absolute path is refused at line 31 by that absolute path"

    {json_status, json_out} = CLI.run(["--json", "propose", path], fake([]))
    # IO-179: recs-db's answer under --json
    assert json_out == refusal, "under --json the refusal is in the words recs-db gives without --json"
    # IO-178: Exit statuses and streams of recs-db
    assert json_status == status, "under --json the refusal ends with the exit status it ends with without --json"

    {_status, check_out} = CLI.run(["check", "form", path], fake([]))
    # UC-221 §var 2: Send a proposal
    # UI-113: The reply recs-db gives when it refuses a file
    assert check_out == refusal, "check form refuses the file at the same line in the same words"

    # BR-229: A file or object not wholly in its form is refused whole
    refute_received {:request, _, _, _}, "nothing is sent on propose, under --json or on check form"
  end

  test "a retired record whose title the records database does not hold is refused before sending" do
    path = copy("define-a-quote")
    held = {{:get, "/records/EX-4"}, {200, %{"record" => %{"id" => "EX-4", "title" => "Serve over HTTP"}}}}
    assert {2, "#{path}:11: the records database holds EX-4 as Serve over HTTP\n"} == CLI.run(["propose", path], fake([held]))
    refute_received {:request, :post, _, _}
  end

  test "a retired record the records database does not hold is refused at its line before sending" do
    path = copy("define-a-quote")
    assert {2, "#{path}:11: the records database holds no EX-4\n"} == CLI.run(["propose", path], fake([{{:get, "/records/EX-4"}, {404, %{"error" => "no EX-4"}}}]))
    refute_received {:request, :post, _, _}
  end

  test "a service that errors on the title lookup fails the propose before sending" do
    path = copy("define-a-quote")
    assert {1, "the service answered 500: {\"error\":\"boom\"}\n"} == CLI.run(["propose", path], fake([{{:get, "/records/EX-4"}, {500, %{"error" => "boom"}}}]))
    refute_received {:request, :post, _, _}
  end

  # BR-221 §1: recs-db writes the identifiers the service drew into the file
  test "propose writes the proposal keyword under the title and each record's identifier into its edges" do
    path = copy("define-a-quote")
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{"?quote" => "UL-36"}}
    {0, _} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {200, answer}}]))

    # BR-221 §1: recs-db writes the identifiers the service drew into the file
    assert File.read!(path) ==
             "#+TITLE: Define a quote\n#+SOURCE_RECORD: ?quote\n#+PROPOSAL: TRF-7\n\n* ?quote Quote\n:PROPERTIES:\n:KIND: UL\n:BELONGS_TO: EX-2\n:IDENTIFIER: UL-36\n:END:\nThe price offered for a set of line items, valid until its expiry date.\n\n* Retire EX-4 Use pub/sub for job notifications\nJob notifications are sent by email,\nand no broker carries them.\n",
           "recs-db writes #+PROPOSAL: TRF-7 under the source record's line and :IDENTIFIER: UL-36 into the edges of ?quote, and changes nothing else in the file"
  end

  # BR-221 §3: recs-db writes the identifiers the service drew into the file
  test "a refused proposal changes nothing in the file" do
    path = copy("define-a-quote")
    refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "rows" => [%{"retired" => "EX-4"}]}]}
    {1, _} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))
    # BR-221 §3: recs-db writes the identifiers the service drew into the file
    assert File.read!(path) == File.read!("test/fixtures/define-a-quote"), "the proposal file is as it was"
  end

  # IO-79: A proposal file holds the proposal's title, its source record, each record it proposes under a handle, each retirement with its reason, and each edge it moves
  test "a refusal that names a retired record points at its heading's line" do
    path = copy("define-a-quote")
    refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record",
                                "rows" => [%{"proposal" => "TRF-7", "retired" => "EX-4", "status" => "Retired"}]}]}
    {1, out} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))
    assert out =~ "    proposal: TRF-7, retired: EX-4, status: Retired\n      #{path}:11\n"
  end

  # IO-79: A proposal file holds the proposal's title, its source record, each record it proposes under a handle, each retirement with its reason, and each edge it moves
  # UI-34: The reply that tells the record keeper why a write rule refused a change
  test "a refusal that names a handle names it by its handle and title, and points at the line of its heading" do
    path = copy("define-a-quote")
    refused = %{"refused" => [%{"rule" => "cited_section_exists", "rows" => [%{"record" => "?quote", "referenced" => "EX-2"}]}]}
    {1, out} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))
    assert out =~ "    record: ?quote: Quote, referenced: EX-2\n      #{path}:4\n"
  end

  # UI-34: The reply that tells the record keeper why a write rule refused a change
  test "a refusal that names a section of a handle names it by the handle, the section and the title" do
    path = copy("move-proposal")
    ex5 = {{:get, "/records/EX-5"}, {200, %{"record" => %{"id" => "EX-5", "title" => "Return a book"}}}}
    refused = %{"refused" => [%{"rule" => "a_proposals_records_rest_only_on_standing_records_and_on_one_another",
                                "rows" => [%{"record" => "?renew", "section" => "5", "rel" => "CITES", "cited" => "EX-12"}]}]}
    {1, out} = CLI.run(["propose", path], fake([ex5, {{:post, "/changes"}, {409, refused}}]))
    assert out =~ "    cited: EX-12, record: ?renew §5: Renew a loan, rel: CITES, section: 5\n      #{path}:4\n"
  end

  # IO-79: A proposal file holds the proposal's title, its source record, each record it proposes under a handle, each retirement with its reason, and each edge it moves
  test "a refusal that names a handle in a list points at the line of its heading" do
    path = copy("define-a-quote")
    refused = %{"refused" => [%{"rule" => "no_chain_of_edges_leads_back_to_the_record_it_starts_from",
                                "rows" => [%{"record" => "EX-2", "chain" => ["?quote", "EX-2"]}]}]}
    {1, out} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))
    assert out =~ "    chain: ?quote: Quote, EX-2, record: EX-2\n      #{path}:4\n"
  end

  # BR-221 §2: recs-db writes the identifiers the service drew into the file
  test "a dry run leaves the proposal file as it was" do
    path = copy("define-a-quote")
    {0, _} = CLI.run(["check", "form", path], fake([@ex4, {{:post, "/changes"}, {200, %{"version" => "V", "dry_run" => true}}}]))
    # BR-221 §2: recs-db writes the identifiers the service drew into the file
    assert File.read!(path) == File.read!("test/fixtures/define-a-quote"), "the proposal file is as it was"
  end

  defp unwritable_after_post(path, answer) do
    dir = Path.dirname(path)
    on_exit(fn -> File.chmod!(dir, 0o755) end)

    fn method, p, body ->
      if method == :post do
        File.chmod!(dir, 0o555)
        {:ok, 200, answer}
      else
        fake([@ex4]).(method, p, body)
      end
    end
  end

  @made %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{"?quote" => "UL-36"}}

  test "a write-back that fails says the proposal was made and the file was left as it was" do
    path = copy("define-a-quote")
    {1, out} = CLI.run(["propose", path], unwritable_after_post(path, @made))
    assert out == "TRF-7: Define a quote proposed at V\nTRF-7: Define a quote was proposed, and #{path} was left as it was\n"
  end

  test "with --json a failed write-back keeps the JSON alone on stdout and tells stderr" do
    path = copy("define-a-quote")

    err =
      ExUnit.CaptureIO.capture_io(:stderr, fn ->
        assert {1, out} = CLI.run(["--json", "propose", path], unwritable_after_post(path, @made))
        assert JSON.decode!(out) == @made
      end)

    assert err == "TRF-7: Define a quote was proposed, and #{path} was left as it was\n"
  end

  # BR-221 §5: recs-db writes the identifiers the service drew into the file
  # UI-92 §2: The reply recs-db gives when a proposal is revised
  test "the one where the revision file cannot be written" do
    path = copy("revision-add")
    revised = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{"?expiry" => "UL-37"}, "abandoned" => []}
    {_, out} = CLI.run(["revise", path], unwritable_after_post(path, revised))

    # UI-92 §2: The reply recs-db gives when a proposal is revised
    assert out == "TRF-7: Define a quote revised at V\nTRF-7: Define a quote was revised, and #{path} was left as it was\n",
           "recs-db answers that TRF-7 was revised at V, then that it was revised and the file was left as it was"
    # BR-221 §5: recs-db writes the identifiers the service drew into the file
    assert File.read!(path) == File.read!("test/fixtures/revision-add"), "the revision file is as it was"
  end

  test "supersede refuses a record that names nothing it supersedes, before sending" do
    path = copy("define-a-quote")
    assert {2, "#{path}:4: ?quote names nothing it supersedes\n"} == CLI.run(["supersede", path], fake([@ex4]))
    refute_received {:request, :post, _, _}
  end

  # UC-221 §var 2: Send a proposal
  # BR-221 §2: recs-db writes the identifiers the service drew into the file
  test "propose and supersede --dry-run send the proposal file as a dry run and leave it as it was" do
    ex5 = {{:get, "/records/EX-5"}, {200, %{"record" => %{"id" => "EX-5", "title" => "Return a book"}}}}

    for {command, fixture, routes} <- [{"propose", "define-a-quote", [@ex4]}, {"supersede", "move-proposal", [ex5]}] do
      path = copy(fixture)
      text = File.read!(path)
      {0, _} = CLI.run([command, path, "--dry-run"], fake(routes ++ [{{:post, "/changes"}, {200, %{"version" => "V", "dry_run" => true}}}]))

      # UC-221 §var 2: Send a proposal
      assert_received {:request, :post, "/changes", %{"op" => "propose", "dry_run" => true}},
                      "#{command} --dry-run sends the proposal as a dry run"
      # BR-221 §2: recs-db writes the identifiers the service drew into the file
      assert File.read!(path) == text, "#{command} --dry-run leaves the proposal file as it was"
    end
  end

  test "check form sends the proposal file as a dry run" do
    path = copy("define-a-quote")
    {0, out} = CLI.run(["check", "form", path], fake([@ex4, {{:post, "/changes"}, {200, %{"version" => "V", "dry_run" => true}}}]))
    assert out == "The change would be applied; nothing was written.\n"
    assert_received {:request, :post, "/changes", %{"op" => "propose", "dry_run" => true}}
  end

  # UC-109 §5: Agree to a proposal
  test "accept sends the agreement of one proposal and prints its name and version" do
    answer = %{"version" => "2026-12-03T09:58:01.204117350Z", "proposal" => "TRF-14", "title" => "Define a quote", "attention" => []}
    {0, out} = CLI.run(["accept", "TRF-14"], fake([{{:post, "/changes"}, {200, answer}}]))
    assert_received {:request, :post, "/changes", %{"op" => "agree", "proposal" => "TRF-14", "dry_run" => false}}
    assert out == "TRF-14: Define a quote accepted at 2026-12-03T09:58:01.204117350Z\n"
  end

  # UC-109 §6: Agree to a proposal
  test "accept prints what now needs attention, by record name" do
    answer = %{
      "version" => "V", "proposal" => "TRF-14", "title" => "Define a quote",
      "attention" => [%{"id" => "BR-3", "title" => "Old rule", "status" => "Superseded",
                        "records" => [%{"id" => "UC-2", "title" => "Agree", "rel" => "CITES", "section" => "5"}],
                        "proposals" => [%{"id" => "TRF-15", "title" => "Other"}]}]
    }

    {0, out} = CLI.run(["accept", "TRF-14"], fake([{{:post, "/changes"}, {200, answer}}]))
    assert out =~ "Now needs attention:\n"
    assert out =~ "  BR-3: Old rule (Superseded)\n"
    assert out =~ "    UC-2: Agree, at 5, cites it\n"
    assert out =~ "    TRF-15: Other\n"
  end

  # UC-109 §6: Agree to a proposal
  test "accept prints a term's bounded context edge as belongs to it" do
    answer = %{
      "version" => "V", "proposal" => "TRF-14", "title" => "Define a quote",
      "attention" => [%{"id" => "BC-1", "title" => "Core domain", "status" => "Superseded",
                        "records" => [%{"id" => "UL-4", "title" => "Quote", "rel" => "BELONGS_TO", "section" => nil}],
                        "proposals" => []}]
    }

    {0, out} = CLI.run(["accept", "TRF-14"], fake([{{:post, "/changes"}, {200, answer}}]))
    assert out =~ "    UL-4: Quote, belongs to it\n"
  end

  test "a dry-run accept prints that the change would be applied" do
    {0, out} = CLI.run(["accept", "TRF-14"], fake([{{:post, "/changes"}, {200, %{"dry_run" => true}}}]))
    assert out == "The change would be applied; nothing was written.\n"
  end

  # UC-109 §5b1: Agree to a proposal
  test "a refused accept prints the rule that refused it and what it found" do
    refused = %{"refused" => [%{"rule" => "a_proposal_is_accepted_or_abandoned_once", "rows" => [%{"proposal" => "TRF-14", "status" => "Abandoned"}]}]}
    {1, out} = CLI.run(["accept", "TRF-14"], fake([{{:post, "/changes"}, {409, refused}}]))
    assert out == "The service refused the change:\n  a_proposal_is_accepted_or_abandoned_once\n    proposal: TRF-14, status: Abandoned\n"
  end

  # UC-91 §2: Abandon a proposal
  test "abandon sends the abandonment of one proposal and names each record abandoned" do
    answer = %{"version" => "V", "proposal" => "TRF-14", "title" => "Define a quote", "abandoned" => [%{"id" => "UL-36", "title" => "Quote"}, %{"id" => "UL-37", "title" => "Offer"}]}
    {0, out} = CLI.run(["abandon", "TRF-14"], fake([{{:post, "/changes"}, {200, answer}}]))
    assert_received {:request, :post, "/changes", %{"op" => "abandon", "proposal" => "TRF-14", "dry_run" => false}}
    assert out == "TRF-14: Define a quote abandoned at V\nAbandoned:\n  UL-36: Quote\n  UL-37: Offer\n"
  end

  test "reject is not a command" do
    assert {2, _} = CLI.run(["reject", "UL-20261015-jvrn"], fake([]))
    refute_received {:request, _, _, _}
  end

  test "retire proposes one retirement, with its reason, under its title" do
    answer = %{"version" => "V", "proposal" => "TRF-15", "title" => "Stop serving over HTTP", "ids" => %{}}
    {0, out} = CLI.run(["retire", "ADR-4", "--reason", "No longer holds.", "--title", "Stop serving over HTTP"], fake([{{:post, "/changes"}, {200, answer}}]))

    assert_received {:request, :post, "/changes",
                     %{"op" => "propose", "title" => "Stop serving over HTTP", "source" => "ADR-4", "records" => [],
                       "retires" => [%{"id" => "ADR-4", "reason" => "No longer holds."}]}}

    assert out == "TRF-15: Stop serving over HTTP proposed at V\n"
  end

  test "retire under no title is refused before sending" do
    assert {2, out} = CLI.run(["retire", "ADR-4", "--reason", "No longer holds."], fake([]))
    assert out =~ "--title"
    refute_received {:request, _, _, _}
  end

  test "a refused record change names each broken rule and what broke it" do
    refused = %{"refused" => [%{"rule" => "identifier_form", "rows" => [%{"record" => "UL-bad", "kind" => "UL"}]}]}
    {1, out} = CLI.run(["accept", "UL-bad"], fake([]) |> always(409, refused))
    assert out =~ "identifier_form"
    assert out =~ "record: UL-bad"
  end

  test "check citations lists each standing record citing one no longer standing, with its successors" do
    rows = [
      %{"from" => "UC-20261128-aaaa", "title" => "Rename a term", "section" => "3", "rel" => "CITES", "sections" => ["2"],
        "to" => "F-20261014-bhn8", "to_title" => "A superseded record names its successor", "status" => "Superseded",
        "successors" => ["F-20261027-jtb9"]}
    ]

    {1, out} = CLI.run(["check", "citations"], fake([]) |> always(200, rows))
    assert out =~ "UC-20261128-aaaa: Rename a term, at 3, cites F-20261014-bhn8 §2: A superseded record names its successor (Superseded; superseded by F-20261027-jtb9)"
  end

  test "--json prints the service's answer as it came" do
    {0, out} = CLI.run(["show", "UL-20261015-jvrn", "--json"], fake([]) |> always(200, @term))
    assert JSON.decode!(out) == @term
  end

  test "read sends Cypher and prints the rows as JSON" do
    {0, out} = CLI.run(["read", "MATCH (r:Record) RETURN count(r) AS n"], fake([]) |> always(200, %{"rows" => [%{"n" => 3}]}))
    assert JSON.decode!(out) == [%{"n" => 3}]
  end

  test "a service that does not answer is named with its address" do
    down = fn _, _, _ -> {:error, :econnrefused} end
    assert {3, out} = CLI.run(["show", "X"], down)
    assert out =~ "econnrefused"
  end

  test "an unknown command prints the usage" do
    assert {2, out} = CLI.run(["frobnicate"], fake([]))
    assert out =~ "usage"
  end

  # ADR-111 §Consequences: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions
  test "show of an old identifier says the record was renumbered" do
    shown = Map.put(put_in(@term, ["record", "id"], "UL-30"), "renumbered_from", "UL-20261015-jvrn")
    {0, out} = CLI.run(["show", "UL-20261015-jvrn"], fake([]) |> always(200, shown))
    assert out =~ "UL-20261015-jvrn was renumbered UL-30: Term.\nUL-30: Term\n"
  end

  # ADR-107 §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
  test "a read the service refuses prints the service's reason" do
    {1, out} = CLI.run(["projection", "UL", "--proposed", "--as-of", "V"], fake([]) |> always(400, %{"error" => "proposals are read only as they are now"}))
    assert out == "proposals are read only as they are now\n"
  end

  # ADR-107 §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
  test "show names each proposal that proposes or would retire the record, with its status" do
    shown =
      Map.put(@term, "proposals", [
        %{"id" => "TRF-14", "title" => "Renew a loan", "rel" => "PROPOSES", "status" => nil},
        %{"id" => "TRF-13", "title" => "Keep a loan", "rel" => "PROPOSES", "status" => "Accepted"},
        %{"id" => "TRF-15", "title" => "Drop a term", "rel" => "RETIRES", "status" => "Abandoned"}
      ])

    {0, out} = CLI.run(["show", "UL-20261015-jvrn"], fake([]) |> always(200, shown))
    assert out =~ "Proposed by TRF-14: Renew a loan (Open)\n"
    assert out =~ "Proposed by TRF-13: Keep a loan\n"
    assert out =~ "Would be retired by TRF-15: Drop a term (Abandoned)\n"
  end

  defp always(_fake, status, answer) do
    me = self()

    fn method, path, body ->
      send(me, {:request, method, path, body})
      {:ok, status, answer}
    end
  end

  # ADR-107 §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
  test "proposals lists each open proposal by name, with its source record by name and what it proposes and retires" do
    rows = [
      %{"id" => "TRF-7", "title" => "Define a quote", "source" => "EX-36", "source_title" => "Quote", "records" => 1, "retires" => 0},
      %{"id" => "TRF-9", "title" => "Stop sending job notifications over pub/sub", "source" => "EX-4", "source_title" => "Use pub/sub for job notifications", "records" => 0, "retires" => 1}
    ]

    {0, out} = CLI.run(["proposals"], fake([{{:get, "/proposals"}, {200, rows}}]))

    assert out ==
             "TRF-7: Define a quote, for EX-36: Quote (proposes 1, retires 0)\n" <>
               "TRF-9: Stop sending job notifications over pub/sub, for EX-4: Use pub/sub for job notifications (proposes 0, retires 1)\n"
  end

  # ADR-107 §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
  test "no open proposal is said so" do
    {0, out} = CLI.run(["proposals"], fake([{{:get, "/proposals"}, {200, []}}]))
    assert out == "No open proposals.\n"
  end

  # ADR-107 §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
  # UC-92 §1: Review a proposal
  test "proposal shows its status, its records and retirements by record name, with no text" do
    p = %{"id" => "TRF-14", "title" => "Define a quote", "status" => nil, "history" => [],
          "records" => [%{"id" => "UL-36", "title" => "Quote", "kind" => "UL", "status" => "Proposed"}],
          "retires" => [%{"id" => "ADR-4", "title" => "Serve over HTTP", "reason" => "Gone."}]}

    {0, out} = CLI.run(["proposal", "TRF-14"], fake([{{:get, "/proposals/TRF-14"}, {200, p}}]))
    assert out == "TRF-14: Define a quote\nOpen\nProposes:\n  UL-36: Quote\nRetires:\n  ADR-4: Serve over HTTP, because Gone.\n"
  end

  # ADR-107 §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire
  # UC-92 §1: Review a proposal
  test "proposal shows an Accepted proposal's status at its last history entry, and a record's status that is not Proposed" do
    p = %{"id" => "TRF-14", "title" => "Define a quote", "status" => "Accepted",
          "history" => [%{"status" => "Accepted", "at" => "2026-12-05T10:00:00.000000001Z"}],
          "records" => [%{"id" => "UL-36", "title" => "Quote", "kind" => "UL", "status" => "Accepted"}, %{"id" => "UL-37", "title" => "Offer", "kind" => "UL", "status" => "Superseded"}],
          "retires" => []}

    {0, out} = CLI.run(["proposal", "TRF-14"], fake([{{:get, "/proposals/TRF-14"}, {200, p}}]))
    assert out == "TRF-14: Define a quote\nAccepted at 2026-12-05T10:00:00.000000001Z\nProposes:\n  UL-36: Quote\n  UL-37: Offer (Superseded)\n"
  end

  # UI-37: The reply that shows a proposal
  test "proposal prints each edge it moves, by the records' names and the sections they move to" do
    p = %{"id" => "TRF-14", "title" => "Renew a loan", "status" => nil, "history" => [], "records" => [], "retires" => [],
          "moves" => [%{"record" => "EX-5", "title" => "Return a book", "rel" => "CITES", "from" => "2", "to" => "EX-3", "to_title" => "Renew a loan",
                        "edge_sections" => ["4"], "successor" => "EX-13", "successor_title" => "Renew a loan", "sections" => ["5"], "ordered" => true}]}

    {0, out} = CLI.run(["proposal", "TRF-14"], fake([{{:get, "/proposals/TRF-14"}, {200, p}}]))
    assert out == "TRF-14: Renew a loan\nOpen\nMoves:\n  EX-5: Return a book cites EX-3 §4: Renew a loan, which moves to EX-13 §5: Renew a loan\n"
  end

  test "proposal --file writes the review file and prints its path" do
    path = RecsDb.TestTmp.path("review")

    p = %{"id" => "TRF-7", "title" => "Define a quote", "status" => nil, "history" => [],
          "records" => [%{"id" => "EX-36", "title" => "Quote", "kind" => "UL", "status" => "Proposed",
                          "text" => "The price offered for a set of line items, valid until its expiry date.\n", "sections" => [], "cites" => []}],
          "retires" => [%{"id" => "EX-4", "title" => "Use pub/sub for job notifications", "reason" => "Job notifications are sent by email,\nand no broker carries them.\n"}],
          "moves" => []}

    {0, out} = CLI.run(["proposal", "TRF-7", "--file", path], fake([{{:get, "/proposals/TRF-7?text=true"}, {200, p}}]))
    assert out == path <> "\n"

    assert File.read!(path) ==
             "#+TITLE: TRF-7: Define a quote\n#+STATUS: open\n\n* EX-36 Quote\nThe price offered for a set of line items, valid until its expiry date.\n\n* Retire EX-4 Use pub/sub for job notifications\nJob notifications are sent by email,\nand no broker carries them.\n"
  end
end
