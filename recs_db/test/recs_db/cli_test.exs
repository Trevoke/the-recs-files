defmodule RecsDb.CLITest do
  use ExUnit.Case, async: true

  import RecsDb.TestMatch

  alias RecsDb.CLI

  defp fake(routes, otherwise \\ nil) do
    me = self()

    fn method, path, body ->
      send(me, {:request, method, path, body})

      case {Enum.find(routes, fn {{m, p}, _} -> m == method and p == path end), otherwise} do
        {{_, {status, answer}}, _} -> {:ok, status, body(answer)}
        {nil, {status, answer}} -> {:ok, status, body(answer)}
        {nil, nil} -> {:ok, 404, body(%{"error" => "nothing at #{path}"})}
      end
    end
  end

  defp body(answer) when is_binary(answer), do: answer
  defp body(answer), do: JSON.encode!(answer)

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

  @version "2026-12-03T09:58:01.204117350Z"
  @asked_version "2026-12-03T09%3A58%3A01.204117350Z"

  # UI-185: The reply that shows a record
  test "show names the record by its record name, with its status and text" do
    {0, out} = CLI.run(["show", "UL-20261015-jvrn"], fake([{{:get, "/records/UL-20261015-jvrn?led_to_by=true"}, {200, @term}}]))
    assert out =~ "UL-20261015-jvrn: Term\n"
    assert out =~ "Accepted since 2026-11-28T05:31:13.000000001Z"
    assert out =~ "A word, or a few words."
  end

  # UI-185: The reply that shows a record
  # IO-213: A time given to recs-db
  test "show passes a stamp to read as of" do
    {0, _} = CLI.run(["show", "UL-20261015-jvrn", "--as-of", "2026-11-28T05:31:12.896550442Z"], fake([]) |> always(200, @term))
    assert_received {:request, :get, "/records/UL-20261015-jvrn?as_of=2026-11-28T05%3A31%3A12.896550442Z&led_to_by=true", nil}
  end

  # UI-185: The reply that shows a record
  # UI-177: The reply that lists a record's edges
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

  # UI-185: The reply that shows a record
  # IO-225: An edge in a record's text
  test "show writes each edge in the text with the citation of the record it names" do
    s = shown("A reserved book is refused, as [[EX-12 §2]] says.\n", [%{"to" => "EX-12", "title" => "Renew a loan", "sections" => ["2"], "rel" => "CITES"}])
    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5?led_to_by=true"}, {200, s}}]))
    assert out =~ "A reserved book is refused, as [[EX-12 §2][EX-12 §2: Renew a loan]] says."
  end

  # UI-185: The reply that shows a record
  # IO-225: An edge in a record's text
  test "an edge with no sections is shown with the record name alone" do
    s = shown("See [[EX-7]].\n", [%{"to" => "EX-7", "title" => "Loan", "sections" => [], "rel" => "CITES"}])
    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5?led_to_by=true"}, {200, s}}]))
    assert out =~ "See [[EX-7][EX-7: Loan]]."
  end

  # IO-225: An edge in a record's text
  # ADR-221 §Decision: Write each edge in a record's text with no record name
  test "a described edge is shown as the text holds it, beside a cited edge filled in" do
    s = shown("The library [[EX-13][lent]] the book, as [[EX-12 §2]] says.\n",
              [%{"to" => "EX-13", "title" => "Lend", "sections" => [], "rel" => "USES"},
               %{"to" => "EX-12", "title" => "Renew a loan", "sections" => ["2"], "rel" => "CITES"}])
    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5?led_to_by=true"}, {200, s}}]))
    assert out =~ "The library [[EX-13][lent]] the book, as [[EX-12 §2][EX-12 §2: Renew a loan]] says."
  end

  # UI-185: The reply that shows a record
  # BR-201 §2: recs-db reads no line of a block as a heading, edge or section
  test "text inside a block is shown as it is" do
    text = "#+begin_src lean\n[[EX-12 §2]]\n#+end_src\n[[EX-12 §2, §3]]\n"
    s = shown(text, [%{"to" => "EX-12", "title" => "Renew a loan", "sections" => ["2", "3"], "rel" => "CITES"}])
    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5?led_to_by=true"}, {200, s}}]))
    assert out =~ "#+begin_src lean\n[[EX-12 §2]]\n#+end_src\n[[EX-12 §2, §3][EX-12 §2, §3: Renew a loan]]"
  end

  # UI-185: The reply that shows a record
  # ADR-191 §Consequences: Keep a node for each move of an edge
  test "show --as-of fills in from the edges the service gave as of that version" do
    s = shown("As [[EX-15 §3]] says.\n", [%{"to" => "EX-15", "title" => "Renew a loan again", "sections" => ["3"], "rel" => "CITES"}])
    {0, out} = CLI.run(["show", "EX-5", "--as-of", @version], fake([{{:get, "/records/EX-5?as_of=#{@asked_version}&led_to_by=true"}, {200, s}}]))
    assert out =~ "As [[EX-15 §3][EX-15 §3: Renew a loan again]] says."
  end

  defp edge(to, title), do: %{"to" => to, "title" => title, "sections" => [], "rel" => "CITES"}

  # UI-185: The reply that shows a record
  test "a citation of a record that is not among the edges is shown as it is" do
    s = shown("See [[EX-9 §1]] and [[EX-7]].\n", [edge("EX-7", "Loan")])
    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5?led_to_by=true"}, {200, s}}]))
    assert out =~ "See [[EX-9 §1]] and [[EX-7][EX-7: Loan]]."
  end

  # UI-185: The reply that shows a record
  # BR-201 §2: recs-db reads no line of a block as a heading, edge or section
  test "an unclosed block runs to the end of the text, and the text before it is filled" do
    s = shown("Before [[EX-7]].\n#+begin_src lean\n[[EX-7]]\n", [edge("EX-7", "Loan")])
    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5?led_to_by=true"}, {200, s}}]))
    assert out =~ "Before [[EX-7][EX-7: Loan]].\n#+begin_src lean\n[[EX-7]]\n"
  end

  # UI-185: The reply that shows a record
  # IO-225: An edge in a record's text
  test "show fills the text of a section" do
    s = Map.put(shown("x\n", [edge("EX-7", "Loan")]), "sections", [%{"kind" => "Step", "key" => "1", "text" => "Follow [[EX-7]]", "stakeholder" => nil}])
    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5?led_to_by=true"}, {200, s}}]))
    assert out =~ "Step 1: Follow [[EX-7][EX-7: Loan]]"
  end

  test "show writes an I/O record's sections after its text, one to a line, in the order given" do
    s =
      Map.put(shown("Each loan slip is one line.\n", []), "sections", [
        %{"kind" => "Section", "key" => "barcode", "text" => "the book's barcode. It has no default.", "stakeholder" => nil},
        %{"kind" => "Section", "key" => "due", "text" => "the day the book is due back. It has no default.", "stakeholder" => nil}
      ])

    {0, out} = CLI.run(["show", "IO-5"], fake([{{:get, "/records/IO-5?led_to_by=true"}, {200, s}}]))
    # UI-185: The reply that shows a record
    assert out =~
             ~r/Each loan slip is one line\.\n\n+Section barcode: the book's barcode\. It has no default\.\nSection due: the day the book is due back\. It has no default\.\n\z/,
           "show writes each Section after the text, one to a line, in the order the service gave them"
  end

  # IO-225: An edge in a record's text
  test "a section holds no space, so a citation with one is shown as it is" do
    s = shown("See [[EX-7 §2 3]].\n", [edge("EX-7", "Loan")])
    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5?led_to_by=true"}, {200, s}}]))
    assert out =~ "See [[EX-7 §2 3]]."
  end

  # UI-189: The reply that shows a use case and the records it has edges to
  # IO-225: An edge in a record's text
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

  # UI-189: The reply that shows a use case and the records it has edges to
  # IO-225: An edge in a record's text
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

  # UI-189: The reply that shows a use case and the records it has edges to
  test "context indents each line of a text of several lines as its first" do
    cited = fn id, title, text, sections -> %{"id" => id, "title" => title, "status" => "Accepted", "text" => text, "cites" => [], "cited_from" => [%{"from" => "1", "sections" => []}], "sections" => sections, "uses" => []} end
    c = %{
      "record" => %{"id" => "UC-1", "title" => "Renew", "text" => "x\n"},
      "status" => "Accepted",
      "sections" => [],
      "cited" => [
        cited.("EX-7", "Book", "A copy the library lends.\nIt is one of many.\n\nEach has a number.\n", []),
        cited.("EX-12", "Renew a loan", "t", [%{"kind" => "Step", "key" => "2", "text" => "The librarian renews it,\nand says so.", "stakeholder" => nil}])
      ]
    }

    {0, out} = CLI.run(["context", "UC-1"], fake([{{:get, "/records/UC-1/context"}, {200, c}}]))
    # UI-189: The reply that shows a use case and the records it has edges to
    assert out =~ "EX-7: Book\n  cited from 1\n  A copy the library lends.\n  It is one of many.\n\n  Each has a number.\n", "a text's lines"
    # UI-189: The reply that shows a use case and the records it has edges to
    assert out =~ "EX-12: Renew a loan\n  cited from 1\n  Step 2: The librarian renews it,\n  and says so.\n", "a section's lines"
  end

  # UI-185 §4: The reply that shows a record
  # IO-182 §1: Exit statuses and streams of recs-db
  test "a record not in the store is said to be missing, by its identifier" do
    assert {1, out} = CLI.run(["show", "UC-20261128-zzzz"], fake([], {404, %{"error" => "no record UC-20261128-zzzz"}}))
    assert out =~ "UC-20261128-zzzz"
  end

  # UI-157 §1: The reply that lists the records a search finds
  # SG-42: A record name in a reply recs-db gives
  test "search lists each record by record name" do
    hits = [%{"id" => "UL-20261015-jvrn", "title" => "Term", "kind" => "UL", "status" => "Accepted", "score" => 1.0, "sections" => []}]
    {0, out} = CLI.run(["search", "bounded", "context"], fake([]) |> always(200, hits))
    assert out == "UL-20261015-jvrn: Term\n"
    assert_received {:request, :get, "/search?q=bounded+context&nearest=true", nil}
  end

  # UI-148: The reply that lists the records with an edge to a record
  # SG-42: A record name in a reply recs-db gives
  test "uses, cites and cited-by list records by record name" do
    rows = [%{"from" => "BR-20261128-aaaa", "title" => "A term is defined once", "section" => nil, "sections" => [], "rel" => "USES", "status" => "Accepted"}]
    {0, out} = CLI.run(["uses", "UL-20261015-jvrn"], fake([{{:get, "/records/UL-20261015-jvrn"}, {200, @term}}, {{:get, "/records/UL-20261015-jvrn/uses"}, {200, rows}}]))
    assert out == "BR-20261128-aaaa: A term is defined once\n"

    cited = [%{"from" => "UC-20261128-aaaa", "title" => "Rename a term", "section" => "2", "sections" => ["1"], "rel" => "CITES", "status" => "Accepted"}]
    {0, out} = CLI.run(["cited-by", "BR-20261128-aaaa"], fake([{{:get, "/records/BR-20261128-aaaa"}, {200, @term}}, {{:get, "/records/BR-20261128-aaaa/cited-by"}, {200, cited}}]))
    assert out == "UC-20261128-aaaa: Rename a term, at 2, cites §1\n"
  end

  # UI-117: The reply that lists the records a record supersedes and its successors
  # SG-42: A record name in a reply recs-db gives
  test "lineage lists predecessors and successors by record name" do
    answer = %{
      "predecessors" => [%{"id" => "F-20261014-bhn8", "title" => "A superseded record names its successor", "status" => "Superseded", "depth" => 1}],
      "successors" => []
    }

    {0, out} = CLI.run(["lineage", "F-20261027-jtb9"], fake([{{:get, "/records/F-20261027-jtb9"}, {200, @term}}, {{:get, "/records/F-20261027-jtb9/lineage"}, {200, answer}}]))
    assert out =~ "Supersedes:\n  F-20261014-bhn8: A superseded record names its successor (Superseded)"
  end

  # UI-130: The reply that names each record standing at one version and not the other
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

    # IO-182 §0: Exit statuses and streams of recs-db
    assert_match {0, out} = CLI.run(["since", "2026-12-01T09:14:02.118400310Z"], fake([]) |> always(200, answer)),
           "since ends with status 0"

    # UI-130: The reply that names each record standing at one version and not the other
    assert out ==
             "2026-12-11T22:30:10.735039770Z\n" <>
               "EX-4: Use pub/sub for overdue notices, no longer stands\n" <>
               "EX-6: A late book is fined, stands\n" <>
               "EX-29: Serve the catalogue over HTTP, no longer stands\n" <>
               "EX-34: Serve the catalogue over HTTP and gRPC, stands\n",
           "since gives the later version, then each record by its name, with whether it stands"

    # UI-130: The reply that names each record standing at one version and not the other
    assert_received {:request, :get, "/since?since=2026-12-01T09%3A14%3A02.118400310Z", nil}
  end

  # UI-130 §1: The reply that names each record standing at one version and not the other
  test "since where no record stands at one version and not the other says so under the later version" do
    answer = %{"version" => "2026-12-11T22:30:10.735039770Z", "since" => "2026-12-01T09:14:02.118400310Z", "records" => []}

    # IO-182 §0: Exit statuses and streams of recs-db
    assert_match {0, out} =
             CLI.run(["since", "2026-12-01T09:14:02.118400310Z", "--as-of", "2026-12-11T22:30:10.735039770Z"], fake([]) |> always(200, answer)),
           "since ends with status 0"

    # UI-130 §1: The reply that names each record standing at one version and not the other
    assert out == "2026-12-11T22:30:10.735039770Z\nNo record stands at one version and not the other.\n",
           "since gives the later version, then that no record stands at one version and not the other"

    # UI-130: The reply that names each record standing at one version and not the other
    assert_received {:request, :get, "/since?since=2026-12-01T09%3A14%3A02.118400310Z&as_of=2026-12-11T22%3A30%3A10.735039770Z", nil}
  end

  # UI-130 §2: The reply that names each record standing at one version and not the other
  # IO-182 §1: Exit statuses and streams of recs-db
  test "since where the later version is earlier than the other says only that, with status 1" do
    answer = %{"version" => "2026-12-01T09:14:02.118400310Z", "since" => "2026-12-11T22:30:10.735039770Z"}

    # UI-130 §2: The reply that names each record standing at one version and not the other
    # IO-182 §1: Exit statuses and streams of recs-db
    assert_match {1, out} =
             CLI.run(["since", "2026-12-11T22:30:10.735039770Z", "--as-of", "2026-12-01T09:14:02.118400310Z"], fake([]) |> always(422, answer)),
           "since ends with status 1 where the later version is earlier than the other"

    # UI-130 §2: The reply that names each record standing at one version and not the other
    # IO-182 §1: Exit statuses and streams of recs-db
    assert out == "2026-12-01T09:14:02.118400310Z is earlier than 2026-12-11T22:30:10.735039770Z.\n",
           "since says only that the later version is earlier than the other"
  end

  # IO-215: recs-db's answer under --json
  # IO-182 §0, §1: Exit statuses and streams of recs-db
  test "since with --json gives the service's answer, with the same status" do
    answer = %{"version" => "2026-12-11T22:30:10.735039770Z", "since" => "2026-12-01T09:14:02.118400310Z", "records" => []}
    # IO-182 §0: Exit statuses and streams of recs-db
    assert_match {0, out} = CLI.run(["--json", "since", "2026-12-01T09:14:02.118400310Z"], fake([]) |> always(200, answer)),
           "since --json ends with status 0 for an answer"

    # IO-215: recs-db's answer under --json
    assert JSON.decode!(out) == answer, "since --json writes the service's answer"

    earlier = %{"version" => "2026-12-01T09:14:02.118400310Z", "since" => "2026-12-11T22:30:10.735039770Z"}
    # IO-182 §1: Exit statuses and streams of recs-db
    assert_match {1, out} = CLI.run(["--json", "since", "2026-12-11T22:30:10.735039770Z", "--as-of", "2026-12-01T09:14:02.118400310Z"], fake([]) |> always(422, earlier)),
           "since --json ends with status 1 for the refusal"

    # IO-215: recs-db's answer under --json
    assert JSON.decode!(out) == earlier, "since --json writes the service's refusal"
  end

  # UI-180: The reply that lists a projection's records
  # SG-42: A record name in a reply recs-db gives
  test "projection lists the record names of a kind, one to a line" do
    answer = [%{"id" => "BR-20261015-3avc", "title" => "Category"}, %{"id" => "BR-20261015-jvrn", "title" => "Term"}]
    {0, out} = CLI.run(["projection", "BR"], fake([]) |> always(200, answer))
    assert out == "BR-20261015-3avc: Category\nBR-20261015-jvrn: Term\n"
    assert_received {:request, :get, "/projections/BR", nil}
  end

  test "projection UL lists the bounded contexts, each with its number of UL terms" do
    answer = [%{"id" => "EX-2", "title" => "Lending", "terms" => 3}, %{"id" => "EX-9", "title" => "Buying", "terms" => 0}]

    # IO-215: recs-db's answer under --json
    assert CLI.run(["--json", "projection", "UL"], fake([{{:get, "/projections/BC?terms=true"}, {200, answer}}])) == {0, JSON.encode!(answer) <> "\n"},
           "under --json the bounded contexts and their numbers are the service's answer"

    # UI-180 §6: The reply that lists a projection's records
    assert CLI.run(["projection", "UL"], fake([{{:get, "/projections/BC?terms=true"}, {200, [%{"id" => "EX-2", "title" => "Lending", "terms" => 1}]}}])) == {0, "EX-2: Lending (1 UL term)\n"},
           "one UL term is said in the singular"

    # UI-180: The reply that lists a projection's records
    # IO-182 §0: Exit statuses and streams of recs-db
    assert CLI.run(["projection", "UL"], fake([{{:get, "/projections/BC?terms=true"}, {200, answer}}])) == {0, "EX-2: Lending (3 UL terms)\nEX-9: Buying (0 UL terms)\n"},
           "projection UL gives a line for each bounded context"

    # UI-180: The reply that lists a projection's records
    # IO-213: A time given to recs-db
    assert CLI.run(["projection", "UL", "--as-of", "2026-12-11"], fake([{{:get, "/projections/BC?terms=true&as_of=2026-12-11"}, {200, answer}}])) == {0, "EX-2: Lending (3 UL terms)\nEX-9: Buying (0 UL terms)\n"},
           "and as of a time, as they stood then"

    # UI-180 §1: The reply that lists a projection's records
    assert CLI.run(["projection", "UL"], fake([{{:get, "/projections/BC?terms=true"}, {200, [%{"id" => "EX-9", "title" => "Buying", "terms" => 0}]}}])) == {0, "No ubiquitous language record stands.\n"},
           "where no UL term stands, it says so"
  end

  test "projection UL with a bounded context lists its UL terms" do
    terms = [%{"id" => "EX-23", "title" => "Renewal"}, %{"id" => "EX-36", "title" => "Loan"}]

    for {options, query} <- [{[], ""}, {["--proposed"], "&proposed=true"}, {["--as-of", "2026-12-11"], "&as_of=2026-12-11"}] do
      # UI-180 §3: The reply that lists a projection's records
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["projection", "UL", "EX-2" | options], fake([{{:get, "/projections/UL?bounded_context=EX-2#{query}"}, {200, terms}}])) == {0, "EX-23: Renewal\nEX-36: Loan\n"},
             "projection UL EX-2 #{options} gives a line for each UL term"
    end

    # UI-180 §4: The reply that lists a projection's records
    # IO-182 §0: Exit statuses and streams of recs-db
    assert CLI.run(["projection", "UL", "EX-2"], fake([{{:get, "/projections/UL?bounded_context=EX-2"}, {200, []}}, {{:get, "/records/EX-2"}, {200, %{"record" => %{"id" => "EX-2", "title" => "Lending"}}}}])) ==
             {0, "No UL term of EX-2: Lending stands.\n"},
           "where none stands, it names the bounded context"

    # UI-180 §2: The reply that lists a projection's records
    assert CLI.run(["projection", "UL", "EX-2", "--proposed"], fake([{{:get, "/projections/UL?bounded_context=EX-2&proposed=true"}, {200, []}}])) == {0, "No ubiquitous language record is proposed.\n"},
           "where none is proposed, it says so"

    # UI-180 §5: The reply that lists a projection's records
    # IO-182 §1: Exit statuses and streams of recs-db
    assert CLI.run(["projection", "UL", "EX-99"], fake([], {404, %{"error" => "no bounded context EX-99"}})) == {1, "no bounded context EX-99\n"}, "an identifier no bounded context has is said, ending 1"

    # IO-215: recs-db's answer under --json
    assert CLI.run(["--json", "projection", "UL", "EX-2"], fake([{{:get, "/projections/UL?bounded_context=EX-2"}, {200, []}}])) == {0, "[]\n"}, "under --json the service's answer is given as it came"

    # UI-183 §3: The reply recs-db gives when it is called wrongly
    assert CLI.run(["projection", "UC", "EX-2"], fake([])) == {2, "projection was given the wrong arguments.\n" <> CLI.usage()}, "no other category is listed by bounded context"
  end

  test "projection passes --proposed, and --as-of, to the service" do
    {0, _} = CLI.run(["projection", "UC", "--proposed"], fake([]) |> always(200, []))
    # UI-180: The reply that lists a projection's records
    assert_received {:request, :get, "/projections/UC?proposed=true", nil}, "projection UC --proposed asks the service for the proposed use cases"
    {0, _} = CLI.run(["projection", "UC", "--as-of", "2026-11-28T05:31:12Z"], fake([]) |> always(200, []))
    # UI-180: The reply that lists a projection's records
    assert_received {:request, :get, "/projections/UC?as_of=2026-11-28T05%3A31%3A12Z", nil},
                    "projection UC --as-of asks the service for the use cases as of that stamp"
  end

  test "an empty projection says so" do
    {0, out} = CLI.run(["projection", "PERF"], fake([]) |> always(200, []))
    # UI-180 §1: The reply that lists a projection's records
    assert out == "No performance record stands.\n", "an empty projection of PERF says no performance record stands"
    {0, out} = CLI.run(["projection", "UC", "--proposed"], fake([]) |> always(200, []))
    # UI-180 §2: The reply that lists a projection's records
    assert out == "No use case is proposed.\n", "an empty projection of UC under --proposed says no use case is proposed"
  end

  # IO-215: recs-db's answer under --json
  test "projection with --json gives the raw answer" do
    answer = [%{"id" => "UL-20261015-jvrn", "title" => "Term"}]
    {0, out} = CLI.run(["--json", "projection", "UL"], fake([]) |> always(200, answer))
    assert JSON.decode!(out) == answer
  end

  test "a prefix that is no category's ends 2 with the one line saying so" do
    # UI-183 §5: The reply recs-db gives when it is called wrongly
    # IO-182 §2: Exit statuses and streams of recs-db
    assert CLI.run(["projection", "XYZ"], fake([]) |> always(404, %{"error" => "no projection of kind XYZ"})) == {2, "XYZ is a prefix that is no category's.\n"},
           "projection XYZ ends 2 with the one line 'XYZ is a prefix that is no category's.'"
  end

  # IO-191: A revision as sent to the service
  test "revise sends the revision file as one revise operation and prints its name, version and what it abandoned" do
    path = copy("revision-replace")
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{}, "abandoned" => []}
    {0, out} = CLI.run(["revise", path], fake([{{:post, "/changes"}, {200, answer}}]))
    assert out == "TRF-7: Define a quote revised at V\n"

    assert_received {:request, :post, "/changes",
                     %{"op" => "revise", "proposal" => "TRF-7", "records" => [%{"id" => "EX-36"}], "remove" => ["EX-4"], "dry_run" => false}}
  end

  # BR-306 §2: recs-db writes the identifiers the service drew into the file
  test "revise --dry-run sends the revision as a dry run and writes nothing into the file" do
    path = copy("revision-replace")
    {0, out} = CLI.run(["revise", path, "--dry-run"], fake([{{:post, "/changes"}, {200, %{"version" => "V", "dry_run" => true}}}]))
    assert out =~ "nothing was written"
    assert_received {:request, :post, "/changes", %{"op" => "revise", "dry_run" => true}}
    # BR-306 §2: recs-db writes the identifiers the service drew into the file
    assert File.read!(path) == File.read!("test/fixtures/revision-replace"), "the revision file is as it was"
  end

  # BR-306 §4: recs-db writes the identifiers the service drew into the file
  test "revise writes the identifier drawn for each record it adds into its edges, and no proposal keyword" do
    path = copy("revision-add")
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{"?expiry" => "UL-37"}, "abandoned" => []}
    {0, _} = CLI.run(["revise", path], fake([{{:post, "/changes"}, {200, answer}}]))
    # BR-306 §4: recs-db writes the identifiers the service drew into the file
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

  # UI-123: The reply recs-db gives when a proposal is made
  # IO-230: A proposal as sent to the service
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
    # IO-182 §1: Exit statuses and streams of recs-db
    # BR-309: A file or object not wholly in its form is refused whole
    assert {1, "#{path}:6: a record of KIND F is no longer drafted\n"} == CLI.run(["propose", path], fake([]))
    refute_received {:request, :post, _, _}
  end

  test "propose of a file holding a record of KIND MSG is refused at its KIND line and sends nothing" do
    path = copy("define-a-quote", [{":KIND: UL", ":KIND: MSG"}])
    before = File.read!(path)
    # BR-309: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    # IO-182 §1: Exit statuses and streams of recs-db
    assert {1, "#{path}:6: MSG is no category's prefix\n"} == CLI.run(["propose", path], fake([])),
           "propose ends 1 with the one line pointing at the KIND line on standard output"

    # BR-309: A file or object not wholly in its form is refused whole
    refute_received {:request, _, _, _}, "recs-db sends nothing to the service"
    # BR-309: A file or object not wholly in its form is refused whole
    assert File.read!(path) == before, "the file is left as it was"
  end

  # BR-309 §2: A file or object not wholly in its form is refused whole
  # IO-107: A block in a record's text
  test "the one where a block has no end line" do
    path = copy("define-a-quote", [{"The price offered", "#+begin_src html\n<ol>\n</ol>\nThe price offered"}])

    # UC-314 §1a: Send a proposal
    assert_match {status, out} = CLI.run(["propose", path], fake([@ex4])), "recs-db answers the send"
    # BR-309 §2: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    assert out == "#{path}:9: this block has no end line\n", "recs-db points at the line that begins the block"

    # UC-314 §1a: Send a proposal
    # UI-188: The reply recs-db gives when it refuses a file
    # IO-182 §1: Exit statuses and streams of recs-db
    assert status == 1, "recs-db ends the refusal with status 1"

    # BR-309 §2: A file or object not wholly in its form is refused whole
    refute_received {:request, :post, _, _}, "recs-db sends nothing"
  end

  # BR-309 §3: A file or object not wholly in its form is refused whole
  # IO-232: A record in a file
  test "the one where one record of two has an edge name recs-db does not read" do
    expiry = "* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:BELONGS_TO: EX-2\n:USE: ?quote\n:END:\nThe last day.\n\n* Retire EX-4"
    path = copy("define-a-quote", [{"* Retire EX-4", expiry}])

    # UC-314 §1a: Send a proposal
    assert_match {status, out} = CLI.run(["propose", path], fake([@ex4])), "recs-db answers the send"
    # BR-309 §3: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    assert out == "#{path}:15: USE is no edge name recs-db reads\n", "recs-db points at the line of :USE:"

    # UC-314 §1a: Send a proposal
    # UI-188: The reply recs-db gives when it refuses a file
    # IO-182 §1: Exit statuses and streams of recs-db
    assert status == 1, "recs-db ends the refusal with status 1"

    # BR-309 §3: A file or object not wholly in its form is refused whole
    refute_received {:request, :post, _, _}, "recs-db sends nothing, ?quote with it"
  end

  @quote_text "valid until its expiry date."
  @titled_edge "[[EX-3 §2: Renew a loan]]"
  @described_edge_with_sections "[[EX-3 §2][the renewal]]"

  # IO-225: An edge in a record's text
  # ADR-221 §Decision: Write each edge in a record's text with no record name
  # BR-309: A file or object not wholly in its form is refused whole
  # UC-314 §1a: Send a proposal
  test "recs-db refuses the whole proposal file where an edge in a record's text holds the title of the record it names" do
    path = copy("define-a-quote", [{@quote_text, "valid until its expiry date, as #{@titled_edge} says."}])

    # UC-314 §1a: Send a proposal
    assert_match {status, out} = CLI.run(["propose", path], fake([@ex4])), "recs-db answers the send"
    # BR-309: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    assert out == "#{path}:9: #{@titled_edge} is no edge recs-db reads\n",
           "recs-db points at the line of the edge, saying what is wrong there"

    # UC-314 §1a: Send a proposal
    # UI-188: The reply recs-db gives when it refuses a file
    # IO-182 §1: Exit statuses and streams of recs-db
    assert status == 1, "recs-db ends the refusal with status 1"

    # BR-309: A file or object not wholly in its form is refused whole
    refute_received {:request, :post, _, _}, "recs-db sends nothing"
  end

  # IO-225: An edge in a record's text
  # BR-309: A file or object not wholly in its form is refused whole
  # UC-314 §1a: Send a proposal
  test "recs-db refuses the whole proposal file where an edge opened by [[ does not close on its line" do
    for {text, opened} <- [{"valid until its expiry date, as [[EX-3\n§2]] says.", "[[EX-3"}, {"valid until [[EX-3 is due.", "[[EX-3 is due."}] do
      path = copy("define-a-quote", [{@quote_text, text}])

      # UC-314 §1a: Send a proposal
      assert_match {status, out} = CLI.run(["propose", path], fake([@ex4])), "recs-db answers the send"
      # IO-225: An edge in a record's text
      # BR-309: A file or object not wholly in its form is refused whole
      # UI-188: The reply recs-db gives when it refuses a file
      assert out == "#{path}:9: #{opened} opens an edge that does not close on its line\n",
             "recs-db points at the line of the [[, saying the edge does not close on it"

      # UC-314 §1a: Send a proposal
      # UI-188: The reply recs-db gives when it refuses a file
      # IO-182 §1: Exit statuses and streams of recs-db
      assert status == 1, "recs-db ends the refusal with status 1"

      # BR-309: A file or object not wholly in its form is refused whole
      refute_received {:request, :post, _, _}, "recs-db sends nothing for #{inspect(text)}"
    end
  end

  # IO-225: An edge in a record's text
  # IO-107: A block in a record's text
  # BR-309 §1: A file or object not wholly in its form is refused whole
  test "recs-db sends a proposal file whose edge holds a tab or a no-break space where the grammar of an edge allows any VCHAR" do
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{}, "abandoned" => []}

    for edge <- ["[[EX-3][a\tb]]", "[[EX-3 §a\u00A0b]]", "[[EX-3 §2\t]]"] do
      path = copy("define-a-quote", [{":BELONGS_TO: EX-2", ":BELONGS_TO: EX-2\n:USES: EX-3"}, {@quote_text, "valid as long as #{edge} says."}])

      # BR-309 §1: A file or object not wholly in its form is refused whole
      assert_match {0, _} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {200, answer}}])),
             "recs-db sends the proposal file holding #{inspect(edge)}"

      # BR-302: recs-db sends a file's records as the file holds them
      assert_received {:request, :post, "/changes", %{"records" => [%{"text" => text}]}}, "recs-db sends the record"
      # BR-302: recs-db sends a file's records as the file holds them
      assert text =~ edge, "recs-db sends #{inspect(edge)} as the file holds it"
    end
  end

  # IO-225: An edge in a record's text
  # IO-107: A block in a record's text
  # IO-231: A handle or an identifier in a file
  # BR-309: A file or object not wholly in its form is refused whole
  # UC-314 §1a: Send a proposal
  test "recs-db refuses the whole proposal file where an edge whose section holds a tab names a handle that heads no record of the file, as it does without the tab" do
    for edge <- ["[[?nope §2]]", "[[?nope §2\t]]"] do
      path = copy("define-a-quote", [{@quote_text, "valid as long as #{edge} says."}])

      # UC-314 §1a: Send a proposal
      assert_match {status, out} = CLI.run(["propose", path], fake([@ex4])), "recs-db answers the send"
      # IO-225: An edge in a record's text
      # IO-231: A handle or an identifier in a file
      # BR-309: A file or object not wholly in its form is refused whole
      # UI-188: The reply recs-db gives when it refuses a file
      assert out == "#{path}:9: ?nope heads no record of this file\n",
             "recs-db points at the line of #{inspect(edge)}, saying ?nope heads no record of this file"

      # UC-314 §1a: Send a proposal
      # UI-188: The reply recs-db gives when it refuses a file
      # IO-182 §1: Exit statuses and streams of recs-db
      assert status == 1, "recs-db ends the refusal with status 1"

      # BR-309: A file or object not wholly in its form is refused whole
      refute_received {:request, :post, _, _}, "recs-db sends nothing for #{inspect(edge)}"
    end
  end

  # IO-225: An edge in a record's text
  # BR-309: A file or object not wholly in its form is refused whole
  # UC-314 §1a: Send a proposal
  test "recs-db refuses the whole proposal file where an edge's words are empty or hold a bracket" do
    for edge <- ["[[EX-3][]]", "[[EX-3][a [b] c]]"] do
      path = copy("define-a-quote", [{@quote_text, "valid until #{edge} is due."}])

      # UC-314 §1a: Send a proposal
      assert_match {status, out} = CLI.run(["propose", path], fake([@ex4])), "recs-db answers the send"
      # BR-309: A file or object not wholly in its form is refused whole
      # UI-188: The reply recs-db gives when it refuses a file
      assert out == "#{path}:9: #{edge} is no edge recs-db reads\n",
             "recs-db points at the line of #{edge}, saying what is wrong there"

      # UC-314 §1a: Send a proposal
      # UI-188: The reply recs-db gives when it refuses a file
      # IO-182 §1: Exit statuses and streams of recs-db
      assert status == 1, "recs-db ends the refusal with status 1"

      # BR-309: A file or object not wholly in its form is refused whole
      refute_received {:request, :post, _, _}, "recs-db sends nothing for #{edge}"
    end
  end

  # IO-225: An edge in a record's text
  # BR-309: A file or object not wholly in its form is refused whole
  # UC-314 §1a: Send a proposal
  test "recs-db refuses the whole proposal file where an edge in a record's text gives both sections and words" do
    path = copy("define-a-quote", [{@quote_text, "valid until #{@described_edge_with_sections} is due."}])

    # UC-314 §1a: Send a proposal
    assert_match {status, out} = CLI.run(["propose", path], fake([@ex4])), "recs-db answers the send"
    # BR-309: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    assert out == "#{path}:9: #{@described_edge_with_sections} is no edge recs-db reads\n",
           "recs-db points at the line of the edge, saying what is wrong there"

    # UC-314 §1a: Send a proposal
    # UI-188: The reply recs-db gives when it refuses a file
    # IO-182 §1: Exit statuses and streams of recs-db
    assert status == 1, "recs-db ends the refusal with status 1"

    # BR-309: A file or object not wholly in its form is refused whole
    refute_received {:request, :post, _, _}, "recs-db sends nothing"
  end

  # IO-225: An edge in a record's text
  # ADR-221 §Decision: Write each edge in a record's text with no record name
  # BR-309: A file or object not wholly in its form is refused whole
  # UC-314 §1a: Send a proposal
  test "recs-db refuses the whole revision file where an edge in a record's text holds a title, or both sections and words" do
    for edge <- [@titled_edge, @described_edge_with_sections] do
      path = copy("revision-replace", [{"valid for thirty days.", "valid as long as #{edge} says."}])

      # UC-314 §1a: Send a proposal
      assert_match {status, out} = CLI.run(["revise", path], fake([@ex4])), "recs-db answers the send"
      # BR-309: A file or object not wholly in its form is refused whole
      # UI-188: The reply recs-db gives when it refuses a file
      assert out == "#{path}:8: #{edge} is no edge recs-db reads\n",
             "recs-db points at the line of #{edge}, saying what is wrong there"

      # UC-314 §1a: Send a proposal
      # UI-188: The reply recs-db gives when it refuses a file
      # IO-182 §1: Exit statuses and streams of recs-db
      assert status == 1, "recs-db ends the refusal with status 1"

      # BR-309: A file or object not wholly in its form is refused whole
      refute_received {:request, :post, _, _}, "recs-db sends nothing for #{edge}"
    end
  end

  @fine_rule_edge "[[EX-6][the fine rule]]"
  @words_for_a_cited_record "#{@fine_rule_edge} gives words for EX-6, which this record neither uses nor calls"

  # IO-225: An edge in a record's text
  # IO-232: A record in a file
  # BR-309: A file or object not wholly in its form is refused whole
  # UC-314 §1a: Send a proposal
  test "recs-db refuses the whole proposal file where a record's text gives words for a business rule it cites" do
    path = copy("define-a-quote", [{":BELONGS_TO: EX-2", ":BELONGS_TO: EX-2\n:CITES: EX-6"}, {@quote_text, "valid as long as #{@fine_rule_edge} says."}])

    # UC-314 §1a: Send a proposal
    assert_match {status, out} = CLI.run(["propose", path], fake([@ex4])), "recs-db answers the send"
    # BR-309: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    assert out == "#{path}:10: #{@words_for_a_cited_record}\n",
           "recs-db points at the line of #{@fine_rule_edge}, saying EX-6 is neither used nor called"

    # UC-314 §1a: Send a proposal
    # UI-188: The reply recs-db gives when it refuses a file
    # IO-182 §1: Exit statuses and streams of recs-db
    assert status == 1, "recs-db ends the refusal with status 1"

    # BR-309: A file or object not wholly in its form is refused whole
    refute_received {:request, :post, _, _}, "recs-db sends nothing"
  end

  # IO-225: An edge in a record's text
  # IO-232: A record in a file
  # BR-309 §1: A file or object not wholly in its form is refused whole
  test "recs-db sends a proposal file whose record's text gives words for a UL term its edges use" do
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{}, "abandoned" => []}
    edge = "[[EX-36][loan]]"
    path = copy("define-a-quote", [{":BELONGS_TO: EX-2", ":BELONGS_TO: EX-2\n:USES: EX-36"}, {@quote_text, "valid for the #{edge}."}])

    # BR-309 §1: A file or object not wholly in its form is refused whole
    assert_match {0, _} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {200, answer}}])),
           "recs-db sends the proposal file holding #{edge}"

    # BR-302: recs-db sends a file's records as the file holds them
    assert_received {:request, :post, "/changes", %{"records" => [%{"text" => text}]}}, "recs-db sends the record"
    # BR-302: recs-db sends a file's records as the file holds them
    assert text =~ edge, "recs-db sends #{edge} as the file holds it"
  end

  # IO-225: An edge in a record's text
  # IO-232: A record in a file
  # BR-309 §1: A file or object not wholly in its form is refused whole
  test "recs-db sends a proposal file whose use case gives words for a use case one of its steps calls" do
    ex5 = {{:get, "/records/EX-5"}, {200, %{"record" => %{"id" => "EX-5", "title" => "Return a book"}}}}
    answer = %{"version" => "V", "proposal" => "TRF-9", "title" => "Renew loans for a fixed period", "ids" => %{}}
    edge = "[[EX-70][takes the payment]]"

    path =
      copy("move-proposal", [
        {":SUPERSEDES: EX-3", ":SUPERSEDES: EX-3\n:CALLS: EX-70 from 5"},
        {"5. The library refuses a reserved book.", "5. The library #{edge}."}
      ])

    # BR-309 §1: A file or object not wholly in its form is refused whole
    assert_match {0, _} = CLI.run(["propose", path], fake([ex5, {{:post, "/changes"}, {200, answer}}])),
           "recs-db sends the proposal file holding #{edge}"

    # BR-302: recs-db sends a file's records as the file holds them
    assert_received {:request, :post, "/changes", %{"records" => [%{"text" => text}]}}, "recs-db sends the use case"
    # BR-302: recs-db sends a file's records as the file holds them
    assert text =~ edge, "recs-db sends #{edge} as the file holds it"
  end

  # IO-225: An edge in a record's text
  # IO-232: A record in a file
  # BR-309: A file or object not wholly in its form is refused whole
  # UC-314 §1a: Send a proposal
  test "recs-db refuses the whole revision file where a record's text gives words for a record it cites" do
    path = copy("revision-replace", [{":BELONGS_TO: EX-2", ":BELONGS_TO: EX-2\n:CITES: EX-6"}, {"valid for thirty days.", "valid as long as #{@fine_rule_edge} says."}])

    # UC-314 §1a: Send a proposal
    assert_match {status, out} = CLI.run(["revise", path], fake([@ex4])), "recs-db answers the send"
    # BR-309: A file or object not wholly in its form is refused whole
    # UI-188: The reply recs-db gives when it refuses a file
    assert out == "#{path}:9: #{@words_for_a_cited_record}\n",
           "recs-db points at the line of #{@fine_rule_edge}, saying EX-6 is neither used nor called"

    # UC-314 §1a: Send a proposal
    # UI-188: The reply recs-db gives when it refuses a file
    # IO-182 §1: Exit statuses and streams of recs-db
    assert status == 1, "recs-db ends the refusal with status 1"

    # BR-309: A file or object not wholly in its form is refused whole
    refute_received {:request, :post, _, _}, "recs-db sends nothing"
  end

  # IO-107: A block in a record's text
  # BR-201 §2: recs-db reads no line of a block as a heading, edge or section
  # BR-309 §1: A file or object not wholly in its form is refused whole
  test "recs-db sends a proposal file or a revision file whose record's text holds, inside a block, an edge with a title or with both sections and words" do
    block = "#+begin_example\nAs #{@titled_edge} says.\nUntil #{@described_edge_with_sections} is due.\n#+end_example"
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{}, "abandoned" => []}

    proposal = copy("define-a-quote", [{"The price offered for a set of line items, #{@quote_text}", block}])
    # BR-309 §1: A file or object not wholly in its form is refused whole
    assert_match {0, _} = CLI.run(["propose", proposal], fake([@ex4, {{:post, "/changes"}, {200, answer}}])),
           "recs-db sends the proposal file"

    # BR-302: recs-db sends a file's records as the file holds them
    assert_received {:request, :post, "/changes", %{"op" => "propose", "records" => [%{"text" => text}]}}, "recs-db sends the record"
    # BR-302 §1: recs-db sends a file's records as the file holds them
    # IO-107: A block in a record's text
    assert text == block <> "\n", "recs-db sends the block as the file holds it"

    revision = copy("revision-replace", [{"The price offered for a set of line items, valid for thirty days.", block}])
    # BR-309 §1: A file or object not wholly in its form is refused whole
    assert_match {0, _} = CLI.run(["revise", revision], fake([@ex4, {{:post, "/changes"}, {200, answer}}])),
           "recs-db sends the revision file"

    # BR-302: recs-db sends a file's records as the file holds them
    assert_received {:request, :post, "/changes", %{"op" => "revise", "records" => [%{"text" => text}]}}, "recs-db sends the record"
    # BR-302 §1: recs-db sends a file's records as the file holds them
    # IO-107: A block in a record's text
    assert text == block <> "\n", "recs-db sends the block as the file holds it"
  end

  # BR-310 §4: recs-db does not send a file twice
  # UC-314 §1b: Send a proposal
  test "recs-db refuses the whole proposal file sent again without its proposal keyword, pointing at the IDENTIFIER's line" do
    path = copy("define-a-quote")
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{"?quote" => "UL-36"}}
    # BR-306: recs-db writes the identifiers the service drew into the file
    assert_match {0, _} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {200, answer}}])), "the service makes the proposal"
    # BR-306: recs-db writes the identifiers the service drew into the file
    assert_received {:request, :post, "/changes", _}, "recs-db sends the file once"

    File.write!(path, String.replace(File.read!(path), "#+PROPOSAL: TRF-7\n", ""))
    # UC-314 §1b: Send a proposal
    assert_match {status, out} = CLI.run(["propose", path], fake([@ex4])), "recs-db answers the send"
    # BR-310 §4: recs-db does not send a file twice
    # UI-188: The reply recs-db gives when it refuses a file
    assert out == "#{path}:8: ?quote carries an identifier already\n",
           "recs-db points at the line of the IDENTIFIER"

    # UC-314 §1b: Send a proposal
    # UI-188: The reply recs-db gives when it refuses a file
    # IO-182 §1: Exit statuses and streams of recs-db
    assert status == 1, "recs-db ends the refusal with status 1"

    # BR-310 §4: recs-db does not send a file twice
    refute_received {:request, :post, _, _}, "recs-db sends nothing the second time"
  end

  test "propose and check form refuse a proposal file holding its proposal keyword with status 1 and the one line at the keyword's line, with and without --json and --dry-run, sending nothing and leaving the file as it was" do
    for cmd <- [["propose"], ["propose", "--dry-run"], ["check", "form"]], json <- [[], ["--json"]] do
      path = copy("sent-twice")
      [verb | flags] = cmd
      args = json ++ if(verb == "check", do: cmd ++ [path], else: [verb, path | flags])
      said = Enum.join(json ++ cmd, " ")

      # BR-310 §1: recs-db does not send a file twice
      # UC-314 §1b: Send a proposal
      # UI-188: The reply recs-db gives when it refuses a file
      # IO-182 §1: Exit statuses and streams of recs-db
      # IO-215: recs-db's answer under --json
      assert CLI.run(args, fake([])) == {1, "#{path}:3: this file was sent already, as TRF-9; a change to TRF-9 goes in a revision file\n"},
             "#{said} ends 1 with the one line pointing at the proposal keyword's line"

      # BR-310 §1: recs-db does not send a file twice
      refute_received {:request, _, _, _}, "#{said} sends nothing"
      # BR-310 §1: recs-db does not send a file twice
      assert File.read!(path) == File.read!("test/fixtures/sent-twice"), "#{said} leaves the file as it was"
    end
  end

  test "revise refuses a revision file one of whose records carries an IDENTIFIER with status 1 and the one line at the IDENTIFIER's line, with and without --json and --dry-run, sending nothing and leaving the file as it was" do
    for flags <- [[], ["--dry-run"]], json <- [[], ["--json"]] do
      path = copy("revision-add", [{":KIND: UL\n", ":KIND: UL\n:IDENTIFIER: UL-37\n"}])
      before = File.read!(path)
      said = Enum.join(json ++ ["revise" | flags], " ")

      # BR-310 §2: recs-db does not send a file twice
      # UC-314 §1b: Send a proposal
      # UI-188: The reply recs-db gives when it refuses a file
      # IO-182 §1: Exit statuses and streams of recs-db
      # IO-215: recs-db's answer under --json
      assert CLI.run(json ++ ["revise", path | flags], fake([])) == {1, "#{path}:6: ?expiry carries an identifier already\n"},
             "#{said} ends 1 with the one line pointing at the IDENTIFIER's line"

      # BR-310 §2: recs-db does not send a file twice
      refute_received {:request, _, _, _}, "#{said} sends nothing"
      # BR-310 §2: recs-db does not send a file twice
      assert File.read!(path) == before, "#{said} leaves the file as it was"
    end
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
    {status, out} = CLI.run(["propose", given], fake([]))
    # BR-309: A file or object not wholly in its form is refused whole
    # UC-314 §1a: Send a proposal
    # UI-188: The reply recs-db gives when it refuses a file
    assert out == "#{given}:27: this line opens no \"Format: \", where the form is given after the decision and a blank line\n",
           "the file is refused at the grammar's line, 27, by its path as given, saying what that line holds"

    # UC-314 §1a: Send a proposal
    # UI-188: The reply recs-db gives when it refuses a file
    # IO-182 §1: Exit statuses and streams of recs-db
    assert status == 1, "recs-db ends the refusal with status 1"

    # BR-309: A file or object not wholly in its form is refused whole
    refute_received {:request, _, _, _}, "nothing is sent to the service, the use case with it"
  end

  test "a proposal file whose I/O record is out of its form only in a list is refused at that list's line and not sent" do
    for {{from, to}, line, sentence} <- [
          {@each_part, 33, "this paragraph opens \"Each \" with no list-word: rule, member, section, field or exit status"},
          {@second_barcode, 36, "barcode is the key of an earlier entry"},
          {@shelf_marks, 37, "shelf-mark is the key of an earlier entry"}
        ] do
      path = lending_with(from, to)
      written = File.read!(path)
      given = as_given(path)
      {status, out} = CLI.run(["propose", given], fake([]))
      # IO-181: The text of an I/O record
      # BR-309: A file or object not wholly in its form is refused whole
      # UI-188: The reply recs-db gives when it refuses a file
      assert out == "#{given}:#{line}: #{sentence}\n", "#{inspect(to)} is refused at line #{line}, saying what that line holds"

      # UC-314 §1a: Send a proposal
      # UI-188: The reply recs-db gives when it refuses a file
      # IO-182 §1: Exit statuses and streams of recs-db
      assert status == 1, "the refusal of #{inspect(to)} ends with status 1"

      # BR-309: A file or object not wholly in its form is refused whole
      refute_received {:request, _, _, _}, "nothing is sent for #{inspect(to)}"

      # BR-309: A file or object not wholly in its form is refused whole
      assert File.read!(path) == written, "no #+PROPOSAL: and no :IDENTIFIER: line is written into the file refused for #{inspect(to)}"
    end
  end

  @due "- due: the day the book is due back. It has no default.\n"
  @barcode "- barcode: the book's barcode. It has no default.\n"

  test "a proposal file whose I/O record has an entry-key out of its grammar is refused at that entry's line and not sent" do
    for {{from, to}, line, sentence} <- [
          {{@due, "- due [[EX-3 §2]]: the day the book is due back. It has no default.\n"}, 35,
           "this entry's key holds a cites edge, where a key holds only a uses edge"},
          {{@barcode, "- due [[EX-3 §2]]: the book's barcode. It has no default.\n"}, 34,
           "this entry's key holds a cites edge, where a key holds only a uses edge"},
          {{@due, "- due]: the day the book is due back. It has no default.\n"}, 35, "this entry's key holds a \"]\" outside a uses edge"},
          {{@due, "- [[EX-37][Due, date]]: the day the book is due back. It has no default.\n"}, 35,
           "this entry's key holds a uses edge whose words hold \",\""},
          {{@due, "- [[EX-37][Due: date]]: the day the book is due back. It has no default.\n"}, 35,
           "this entry's key holds a uses edge whose words hold \":\""},
          {{@due, "-  due: the day the book is due back. It has no default.\n"}, 35, "this entry's key opens with a space"},
          {{@due, "- due : the day the book is due back. It has no default.\n"}, 35, "this entry's key ends with a space"},
          {{@due, @due <> "- Due: the day the copy is due back. It has no default.\n"}, 36, "due is the key of an earlier entry"}
        ] do
      path = lending_with(from, to)
      written = File.read!(path)
      given = as_given(path)
      {status, out} = CLI.run(["propose", given], fake([]))
      # UC-314 §1a: Send a proposal
      # UI-188: The reply recs-db gives when it refuses a file
      # IO-181: The text of an I/O record
      # BR-309: A file or object not wholly in its form is refused whole
      assert out == "#{given}:#{line}: #{sentence}\n", "#{inspect(to)} is refused at line #{line}, saying what that line holds"

      # UC-314 §1a: Send a proposal
      # UI-188: The reply recs-db gives when it refuses a file
      # IO-182 §1: Exit statuses and streams of recs-db
      assert status == 1, "the refusal of #{inspect(to)} ends with status 1"

      # BR-309: A file or object not wholly in its form is refused whole
      refute_received {:request, _, _, _}, "nothing is sent for #{inspect(to)}"

      # BR-309: A file or object not wholly in its form is refused whole
      assert File.read!(path) == written, "the file refused for #{inspect(to)} is left as it was"
    end
  end

  test "check form refuses a proposal file whose I/O record's entry-key holds a cites edge in the words propose gives, and sends nothing" do
    path = lending_with(@due, "- due [[EX-3 §2]]: the day the book is due back. It has no default.\n")
    given = as_given(path)
    {proposed_status, proposed} = CLI.run(["propose", given], fake([]))
    {checked_status, checked} = CLI.run(["check", "form", given], fake([]))
    # UI-188: The reply recs-db gives when it refuses a file
    # BR-309: A file or object not wholly in its form is refused whole
    assert checked == "#{given}:35: this entry's key holds a cites edge, where a key holds only a uses edge\n",
           "check form refuses the file at line 35, saying what that line holds"

    # UC-314 §1a: Send a proposal
    # UI-188: The reply recs-db gives when it refuses a file
    # IO-182 §1: Exit statuses and streams of recs-db
    assert {proposed_status, checked_status} == {1, 1}, "propose and check form each end the refusal with status 1"

    # UI-188: The reply recs-db gives when it refuses a file
    assert checked == proposed, "check form refuses the file in the words propose refuses it in"

    # BR-309: A file or object not wholly in its form is refused whole
    refute_received {:request, _, _, _}, "nothing is sent, the dry run with it, on propose or on check form"
  end

  test "propose and check form refuse a file whose I/O entry's keys hold two things out of their form with a line for each, with and without --json, and send nothing" do
    path =
      lending_with(
        @due,
        "- due [[EX-3 §2]] [[EX-37][ ]]: the day the book is due back. It has no default.\n- due]: the day. It has no default.\n"
      )

    written = File.read!(path)
    given = as_given(path)

    refusal =
      "#{given}:35: this entry's key holds a cites edge, where a key holds only a uses edge\n" <>
        "#{given}:35: this entry's key holds a uses edge whose words open or end with a space\n"

    for args <- [["propose", given], ["--json", "propose", given], ["check", "form", given], ["--json", "check", "form", given]] do
      err =
        ExUnit.CaptureIO.capture_io(:stderr, fn ->
          {status, out} = CLI.run(args, fake([]))
          # UI-188 §1: The reply recs-db gives when it refuses a file
          # IO-215: recs-db's answer under --json
          # IO-181: The text of an I/O record
          # UC-314 §1a: Send a proposal
          assert out == refusal,
                 "#{Enum.join(args, " ")} answers the two lines at line 35, one for each thing the entry's keys hold out of their form, each once, and none for line 36"

          # IO-182 §1: Exit statuses and streams of recs-db
          assert status == 1, "#{Enum.join(args, " ")} ends with status 1"
        end)

      # IO-182 §1: Exit statuses and streams of recs-db
      assert err == "", "#{Enum.join(args, " ")} writes nothing to standard error"

      # BR-309: A file or object not wholly in its form is refused whole
      refute_received {:request, _, _, _}, "#{Enum.join(args, " ")} sends nothing to the service"

      # BR-309: A file or object not wholly in its form is refused whole
      assert File.read!(path) == written, "#{Enum.join(args, " ")} leaves the file as it was"
    end
  end

  test "a proposal file whose I/O record's entry-keys are not in lowercase sends its sections keyed in lowercase, and show writes them so" do
    path = lending_with("- barcode: ", "- Barcode: ") |> tap(&File.write!(&1, String.replace(File.read!(&1), "- due: ", "- Due: ")))
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Print a loan slip when a book is lent", "ids" => %{}}
    {_status, _out} = CLI.run(["propose", path], fake([{{:post, "/changes"}, {200, answer}}]))
    assert_received {:request, :post, "/changes", %{"op" => "propose", "records" => records}}
    slip = Enum.find(records, &(&1["handle"] == "?slip"))

    # IO-181 §section: The text of an I/O record
    # UC-314 §1: Send a proposal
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

    {0, out} = CLI.run(["show", "IO-5"], fake([{{:get, "/records/IO-5?led_to_by=true"}, {200, s}}]))
    # UI-185: The reply that shows a record
    assert out =~ "Section barcode: the book's barcode. It has no default.\nSection due: the day the book is due back. It has no default.\n",
           "show writes Section barcode and Section due, each with its text"
  end

  test "the proposal file of the loan slip in its form is sent" do
    path = copy("lend-a-book")
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Print a loan slip when a book is lent", "ids" => %{}}
    {_status, _out} = CLI.run(["propose", path], fake([{{:post, "/changes"}, {200, answer}}]))
    # BR-309 §1: A file or object not wholly in its form is refused whole
    assert_received {:request, :post, "/changes", %{"op" => "propose"}}, "the file whose I/O record is in its form is sent"
  end

  test "a proposal file refused for its I/O record's form is refused alike by its absolute path, under --json and on check form" do
    {from, to} = @each_part
    path = lending_with(from, to)
    refusal = "#{path}:33: this paragraph opens \"Each \" with no list-word: rule, member, section, field or exit status\n"

    {status, out} = CLI.run(["propose", path], fake([]))
    # UI-188: The reply recs-db gives when it refuses a file
    # UC-314 §1a: Send a proposal
    # BR-309: A file or object not wholly in its form is refused whole
    assert out == refusal, "the file named by its absolute path is refused at line 33 by that absolute path"

    # UC-314 §1a: Send a proposal
    # UI-188: The reply recs-db gives when it refuses a file
    # IO-182 §1: Exit statuses and streams of recs-db
    assert status == 1, "the refusal by the absolute path ends with status 1"

    {json_status, json_out} = CLI.run(["--json", "propose", path], fake([]))
    # IO-215: recs-db's answer under --json
    assert json_out == refusal, "under --json the refusal is in the words recs-db gives without --json"
    # IO-182: Exit statuses and streams of recs-db
    assert json_status == status, "under --json the refusal ends with the exit status it ends with without --json"

    {check_status, check_out} = CLI.run(["check", "form", path], fake([]))
    # UI-188: The reply recs-db gives when it refuses a file
    # BR-309: A file or object not wholly in its form is refused whole
    assert check_out == refusal, "check form refuses the file at the same line in the same words"

    # UC-314 §1a: Send a proposal
    # UI-188: The reply recs-db gives when it refuses a file
    # IO-182 §1: Exit statuses and streams of recs-db
    assert check_status == 1, "check form ends the refusal with status 1"

    # BR-309: A file or object not wholly in its form is refused whole
    refute_received {:request, _, _, _}, "nothing is sent on propose, under --json or on check form"
  end

  test "a retired record whose title the records database does not hold is refused before sending" do
    path = copy("define-a-quote")
    held = {{:get, "/records/EX-4"}, {200, %{"record" => %{"id" => "EX-4", "title" => "Serve over HTTP"}}}}
    # IO-182 §1: Exit statuses and streams of recs-db
    # BR-309 §6: A file or object not wholly in its form is refused whole
    assert {1, "#{path}:11: the records database holds EX-4 as Serve over HTTP\n"} == CLI.run(["propose", path], fake([held]))
    refute_received {:request, :post, _, _}
  end

  test "a retired record the records database does not hold is refused at its line before sending" do
    path = copy("define-a-quote")
    # IO-182 §1: Exit statuses and streams of recs-db
    # BR-309: A file or object not wholly in its form is refused whole
    assert {1, "#{path}:11: the records database holds no EX-4\n"} == CLI.run(["propose", path], fake([{{:get, "/records/EX-4"}, {404, %{"error" => "no record EX-4"}}}]))
    refute_received {:request, :post, _, _}
  end

  test "a service that errors on the title lookup fails the propose before sending" do
    path = copy("define-a-quote")
    # UI-184: The reply recs-db gives when the service cannot be reached or fails
    # IO-182 §3: Exit statuses and streams of recs-db
    assert {3, "the service answered 500: {\"error\": \"boom\"}\n"} == CLI.run(["propose", path], fake([{{:get, "/records/EX-4"}, {500, ~s({"error": "boom"})}}])),
           "propose on a service answering 500 to the title lookup ends 3 with 'the service answered 500: {\"error\": \"boom\"}'"
    refute_received {:request, :post, _, _}
  end

  # BR-306 §1: recs-db writes the identifiers the service drew into the file
  test "propose writes the proposal keyword under the title and each record's identifier into its edges" do
    path = copy("define-a-quote")
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{"?quote" => "UL-36"}}
    {0, _} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {200, answer}}]))

    # BR-306 §1: recs-db writes the identifiers the service drew into the file
    assert File.read!(path) ==
             "#+TITLE: Define a quote\n#+SOURCE_RECORD: ?quote\n#+PROPOSAL: TRF-7\n\n* ?quote Quote\n:PROPERTIES:\n:KIND: UL\n:BELONGS_TO: EX-2\n:IDENTIFIER: UL-36\n:END:\nThe price offered for a set of line items, valid until its expiry date.\n\n* Retire EX-4 Use pub/sub for job notifications\nJob notifications are sent by email,\nand no broker carries them.\n",
           "recs-db writes #+PROPOSAL: TRF-7 under the source record's line and :IDENTIFIER: UL-36 into the edges of ?quote, and changes nothing else in the file"
  end

  # BR-306 §3: recs-db writes the identifiers the service drew into the file
  test "a refused proposal changes nothing in the file" do
    path = copy("define-a-quote")
    refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "title" => "A proposal retires only a standing record", "rows" => [%{"retired" => "EX-4"}]}]}
    {1, _} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))
    # BR-306 §3: recs-db writes the identifiers the service drew into the file
    assert File.read!(path) == File.read!("test/fixtures/define-a-quote"), "the proposal file is as it was"
  end

  # BR-278 §2: recs-db points the service's refusal at the named record's heading
  test "a refusal that names a retired record points at its heading's line" do
    path = copy("define-a-quote")
    refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "title" => "A proposal retires only a standing record",
                                "rows" => [%{"proposal" => "TRF-7", "retired" => "EX-4", "status" => "Retired"}]}]}
    {1, out} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))
    assert out =~ "    proposal: TRF-7, retired: EX-4: Use pub/sub for job notifications, status: Retired\n      #{path}:11\n"
  end

  # UI-170: The reply recs-db gives when the service refuses a record change
  test "a refusal gives a retirement's reason on one line, each line end in it as one space, and one that ends it left out" do
    for {reason, given} <- [{"Gone.\n", "Gone."}, {"Gone.", "Gone."}, {"Gone. \r\n\n", "Gone."}, {"Sent by email, \n\n  and by no broker.\n", "Sent by email, and by no broker."}] do
      refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "title" => "A proposal retires only a standing record", "rows" => [%{"reason" => reason, "retired" => "EX-4", "status" => "Retired"}]}]}
      {1, out} = CLI.run(["accept", "TRF-7"], fake([{{:post, "/changes"}, {409, refused}}]))

      assert out == "The service refused the change:\n  A proposal retires only a standing record\n    reason: #{given}, retired: EX-4, status: Retired\n",
             "the row goes on after the reason #{inspect(reason)}: #{inspect(out)}"
    end
  end

  # BR-278 §1: recs-db points the service's refusal at the named record's heading
  test "a refusal that names a handle names it by its handle and title, and points at the line of its heading" do
    path = copy("define-a-quote")
    refused = %{"refused" => [%{"rule" => "cited_section_exists", "title" => "No citation joins a missing record or section", "rows" => [%{"record" => "?quote", "referenced" => "EX-2"}]}]}
    {1, out} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))
    assert out =~ "    record: ?quote: Quote, referenced: EX-2\n      #{path}:4\n"
  end

  # BR-278 §1: recs-db points the service's refusal at the named record's heading
  test "a refusal that names a section of a handle names it by the handle, the section and the title" do
    path = copy("move-proposal")
    ex5 = {{:get, "/records/EX-5"}, {200, %{"record" => %{"id" => "EX-5", "title" => "Return a book"}}}}
    refused = %{"refused" => [%{"rule" => "a_proposals_records_rest_only_on_standing_records_and_on_one_another", "title" => "A proposal's records rest only on standing ones and one another",
                                "rows" => [%{"record" => "?renew", "section" => "5", "rel" => "CITES", "cited" => "EX-12"}]}]}
    {1, out} = CLI.run(["propose", path], fake([ex5, {{:post, "/changes"}, {409, refused}}]))
    assert out =~ "    cited: EX-12, record: ?renew §5: Renew a loan, rel: CITES, section: 5\n      #{path}:4\n"
  end

  # UI-170: The reply recs-db gives when the service refuses a record change
  test "a refusal gives each rule by its title, and each thing found on one line, its records by their record names and its empty fields left out" do
    path = copy("move-proposal")

    held =
      for {id, title} <- [{"EX-3", "Renew a loan"}, {"EX-5", "Return a book"}, {"EX-15", "Renew a loan for a fixed period"}, {"EX-59", "Lend a book"}],
          do: {{:get, "/records/#{id}"}, {200, %{"record" => %{"id" => id, "title" => title}}}}

    refused = %{"refused" => [
      %{"rule" => "a_move_of_an_edge_acts_on_a_standing_record", "title" => "A proposal moves each standing record's edge to what it supersedes",
        "rows" => [%{"record" => "EX-3", "section" => "2", "rel" => "CITES", "to" => "EX-59", "edge_sections" => ["4", "4a"], "successor" => "?renew", "sections" => ["5"],
                     "status" => "Superseded", "version" => "2026-11-30T09:12:00.000000000Z", "reason" => nil, "successors" => ["EX-15", "?renew"]}]},
      %{"rule" => "a_proposal_retires_only_a_standing_record", "title" => "A proposal retires only a standing record",
        "rows" => [%{"proposal" => nil, "retired" => "EX-5", "status" => "Retired", "reason" => "EX-3\nsays it.", "successors" => []},
                   %{"proposal" => "TRF-9", "retired" => "EX-99", "status" => "Proposed", "reason" => "", "successors" => []},
                   %{"proposal" => "TRF-8", "retired" => "EX-99"}]}]}

    trf9 = {{:get, "/proposals/TRF-9"}, {200, %{"id" => "TRF-9", "title" => "Close the desk"}}}

    # IO-182 §1: Exit statuses and streams of recs-db
    # SG-41: Citation
    # SG-42: A record name in a reply recs-db gives
    # SG-34: A proposal named in a reply
    # BR-278: recs-db points the service's refusal at the named record's heading
    assert CLI.run(["propose", path], fake([trf9 | held] ++ [{{:post, "/changes"}, {409, refused}}])) ==
             {1, """
             The service refused the change:
               A proposal moves each standing record's edge to what it supersedes
                 edge_sections: 4, 4a, record: EX-3 §2: Renew a loan, rel: CITES, section: 2, sections: 5, status: Superseded, successor: ?renew: Renew a loan, successors: EX-15: Renew a loan for a fixed period, ?renew: Renew a loan, to: EX-59: Lend a book, version: 2026-11-30T09:12:00.000000000Z
                   #{path}:4
               A proposal retires only a standing record
                 reason: EX-3 says it., retired: EX-5: Return a book, status: Retired
                 proposal: TRF-9: Close the desk, retired: EX-99, status: Proposed
                 proposal: TRF-8, retired: EX-99
             """},
           "each rule is given by its title, the line of ?renew's heading is given once, and EX-99 and TRF-8, which the store does not hold, as the service names them"
  end

  # UI-170: The reply recs-db gives when the service refuses a record change
  test "a refusal gives what Lean says over several lines on one line" do
    refused = %{"refused" => [%{"rule" => "a_proposals_data_descriptions_compile_with_those_that_rest_on_them",
                                "title" => "A proposal's data descriptions compile, with those that rest on them",
                                "rows" => [%{"record" => "?quote", "says" => "8:17: Type mismatch\n  loan\nhas type\n  LoanId\nbut is expected to have type\n  Nat\n"}]}]}
    path = copy("define-a-quote")
    {1, out} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))

    assert out == "The service refused the change:\n  A proposal's data descriptions compile, with those that rest on them\n" <>
                    "    record: ?quote: Quote, says: 8:17: Type mismatch loan has type LoanId but is expected to have type Nat\n      #{path}:4\n",
           "what Lean says is on the line of the record it says it of"
  end

  # BR-278 §1: recs-db points the service's refusal at the named record's heading
  test "a refusal that names a handle in a list points at the line of its heading" do
    path = copy("define-a-quote")
    refused = %{"refused" => [%{"rule" => "no_chain_of_edges_leads_back_to_the_record_it_starts_from", "title" => "No chain of up to eleven edges leads back to its start",
                                "rows" => [%{"record" => "EX-2", "chain" => ["?quote", "EX-2"]}]}]}
    {1, out} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))
    assert out =~ "    chain: ?quote: Quote, EX-2, record: EX-2\n      #{path}:4\n"
  end

  # BR-306 §2: recs-db writes the identifiers the service drew into the file
  test "a dry run leaves the proposal file as it was" do
    path = copy("define-a-quote")
    {0, _} = CLI.run(["check", "form", path], fake([@ex4, {{:post, "/changes"}, {200, %{"version" => "V", "dry_run" => true}}}]))
    # BR-306 §2: recs-db writes the identifiers the service drew into the file
    assert File.read!(path) == File.read!("test/fixtures/define-a-quote"), "the proposal file is as it was"
  end

  defp unwritable_after_post(path, answer, routes \\ [@ex4]) do
    dir = Path.dirname(path)
    on_exit(fn -> File.chmod!(dir, 0o755) end)

    fn method, p, body ->
      if method == :post do
        File.chmod!(dir, 0o555)
        {:ok, 200, body(answer)}
      else
        fake(routes).(method, p, body)
      end
    end
  end

  defp read_only_after_post(path, answer, routes \\ [@ex4]) do
    on_exit(fn -> File.chmod(path, 0o644) end)

    fn method, p, body ->
      if method == :post do
        File.chmod!(path, 0o444)
        {:ok, 200, body(answer)}
      else
        fake(routes).(method, p, body)
      end
    end
  end

  @made %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{"?quote" => "UL-36"}}
  @renew %{"version" => "V", "proposal" => "TRF-8", "title" => "Renew loans for a fixed period", "ids" => %{"?renew" => "UC-40"}}
  @ex5 {{:get, "/records/EX-5"}, {200, %{"record" => %{"id" => "EX-5", "title" => "Return a book"}}}}
  @revised %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{}, "abandoned" => []}

  test "a write-back that fails ends 0, says the proposal was made and the file was left as it was" do
    path = copy("define-a-quote")

    # UC-314 §2: Send a proposal
    # UI-123 §1: The reply recs-db gives when a proposal is made
    # IO-182 §0: Exit statuses and streams of recs-db
    assert CLI.run(["propose", path], unwritable_after_post(path, @made)) ==
             {0, "TRF-7: Define a quote proposed at V\nTRF-7: Define a quote was proposed, and #{path} was left as it was\n"},
           "propose ends 0, says that TRF-7 was proposed at V, then that it was proposed and the file was left as it was"

    # UI-123 §1: The reply recs-db gives when a proposal is made
    assert File.read!(path) == File.read!("test/fixtures/define-a-quote"), "the proposal file is as it was"
  end

  test "propose of a file whose record supersedes another, not written back, ends 0, says the proposal was made and the file was left as it was" do
    path = copy("move-proposal")

    # UC-314 §2: Send a proposal
    # UI-123 §1: The reply recs-db gives when a proposal is made
    # IO-182 §0: Exit statuses and streams of recs-db
    assert CLI.run(["propose", path], unwritable_after_post(path, @renew, [@ex5])) ==
             {0,
              "TRF-8: Renew loans for a fixed period proposed at V\nTRF-8: Renew loans for a fixed period was proposed, and #{path} was left as it was\n"},
           "propose ends 0, says that TRF-8 was proposed at V, then that it was proposed and the file was left as it was"

    # UI-123 §1: The reply recs-db gives when a proposal is made
    assert File.read!(path) == File.read!("test/fixtures/move-proposal"), "the proposal file is as it was"
  end

  test "with --json a file not written back ends 0, gives the value the service answered with on its line, then says the file was left as it was, both on standard output" do
    path = copy("define-a-quote")

    err =
      ExUnit.CaptureIO.capture_io(:stderr, fn ->
        # UI-123 §1: The reply recs-db gives when a proposal is made
        # IO-215: recs-db's answer under --json
        # IO-182 §0: Exit statuses and streams of recs-db
        assert CLI.run(["--json", "propose", path], unwritable_after_post(path, @made)) ==
                 {0, JSON.encode!(@made) <> "\n" <> "TRF-7: Define a quote was proposed, and #{path} was left as it was\n"},
               "--json propose ends 0, standard output being the value the service answered with on one line, then the words saying the file was left as it was"
      end)

    # IO-182 §0: Exit statuses and streams of recs-db
    assert err == "", "nothing is written to standard error"

    # UI-123 §1: The reply recs-db gives when a proposal is made
    assert File.read!(path) == File.read!("test/fixtures/define-a-quote"), "the proposal file is as it was"
  end

  test "the one where the revision file cannot be written" do
    path = copy("revision-add")
    revised = %{@revised | "ids" => %{"?expiry" => "UL-37"}}

    # UI-92 §2: The reply recs-db gives when a proposal is revised
    # IO-182 §0: Exit statuses and streams of recs-db
    assert CLI.run(["revise", path], unwritable_after_post(path, revised)) ==
             {0, "TRF-7: Define a quote revised at V\nTRF-7: Define a quote was revised, and #{path} was left as it was\n"},
           "revise ends 0, says that TRF-7 was revised at V, then that it was revised and the file was left as it was"

    # BR-306 §5: recs-db writes the identifiers the service drew into the file
    assert File.read!(path) == File.read!("test/fixtures/revision-add"), "the revision file is as it was"
  end

  test "a read-only file in a writable folder ends 0, says the file was left as it was, and keeps its contents and its mode" do
    revised = %{@revised | "ids" => %{"?expiry" => "UL-37"}}

    for {args, fixture, answer, said} <- [
          {["propose"], "define-a-quote", @made, &"TRF-7: Define a quote proposed at V\nTRF-7: Define a quote was proposed, and #{&1} was left as it was\n"},
          {["--json", "propose"], "define-a-quote", @made, &(JSON.encode!(@made) <> "\nTRF-7: Define a quote was proposed, and #{&1} was left as it was\n")},
          {["revise"], "revision-add", revised, &"TRF-7: Define a quote revised at V\nTRF-7: Define a quote was revised, and #{&1} was left as it was\n"}
        ] do
      path = copy(fixture)

      # UI-123 §1: The reply recs-db gives when a proposal is made
      # UI-92 §2: The reply recs-db gives when a proposal is revised
      # IO-215: recs-db's answer under --json
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(args ++ [path], read_only_after_post(path, answer)) == {0, said.(path)},
             "#{Enum.join(args, " ")} of a read-only file ends 0, its reply then the line saying the file was left as it was"

      # UI-123 §1: The reply recs-db gives when a proposal is made
      # BR-306 §5: recs-db writes the identifiers the service drew into the file
      assert File.read!(path) == File.read!("test/fixtures/#{fixture}"), "#{Enum.join(args, " ")} leaves the read-only file's contents as they were"
      # UI-123 §1: The reply recs-db gives when a proposal is made
      # BR-306 §5: recs-db writes the identifiers the service drew into the file
      assert Bitwise.band(File.stat!(path).mode, 0o777) == 0o444, "#{Enum.join(args, " ")} leaves the read-only file's mode as it was"
    end
  end

  test "a revision that adds no record, sent from a read-only file, gives no line naming the file, and the file keeps its contents and its mode" do
    path = copy("revision-retitle")
    revised = %{@revised | "title" => "Define a quote and stop the broker"}

    # UI-92 §2: The reply recs-db gives when a proposal is revised
    # IO-182 §0: Exit statuses and streams of recs-db
    assert CLI.run(["revise", path], read_only_after_post(path, revised)) == {0, "TRF-7: Define a quote and stop the broker revised at V\n"},
           "revise of a read-only file that adds no record ends 0, its one line saying that TRF-7 was revised at V"

    # BR-306: recs-db writes the identifiers the service drew into the file
    assert File.read!(path) == File.read!("test/fixtures/revision-retitle"), "the read-only revision file's contents are as they were"
    # BR-306: recs-db writes the identifiers the service drew into the file
    assert Bitwise.band(File.stat!(path).mode, 0o777) == 0o444, "the read-only revision file's mode is as it was"
  end

  test "a revision that adds no record, sent from a folder recs-db cannot write into, gives no line naming the file, and the file is as it was" do
    path = copy("revision-retitle")
    revised = %{@revised | "title" => "Define a quote and stop the broker"}

    # UI-92 §2: The reply recs-db gives when a proposal is revised
    # IO-182 §0: Exit statuses and streams of recs-db
    assert CLI.run(["revise", path], unwritable_after_post(path, revised)) == {0, "TRF-7: Define a quote and stop the broker revised at V\n"},
           "revise from a folder recs-db cannot write into, adding no record, ends 0, its one line saying that TRF-7 was revised at V"

    # BR-306: recs-db writes the identifiers the service drew into the file
    assert File.read!(path) == File.read!("test/fixtures/revision-retitle"), "the revision file is as it was"
  end

  test "a revision that abandoned records, its file not written back, gives the records it abandoned, then says the file was left as it was" do
    path = copy("revision-add", [{"The last day.\n", "The last day.\n\n* Remove UL-36 Quote\n\n* Remove UL-38 Offer\n"}])
    sent = File.read!(path)
    revised = %{@revised | "ids" => %{"?expiry" => "UL-37"}, "abandoned" => [%{"id" => "UL-36", "title" => "Quote"}, %{"id" => "UL-38", "title" => "Offer"}]}

    proposed =
      for {id, title} <- [{"UL-36", "Quote"}, {"UL-38", "Offer"}],
          do: {{:get, "/records/#{id}"}, {200, %{"record" => %{"id" => id, "title" => title}}}}

    # UI-92 §1, §2: The reply recs-db gives when a proposal is revised
    # IO-182 §0: Exit statuses and streams of recs-db
    assert CLI.run(["revise", path], unwritable_after_post(path, revised, proposed)) ==
             {0,
              "TRF-7: Define a quote revised at V\nAbandoned:\n  UL-36: Quote\n  UL-38: Offer\nTRF-7: Define a quote was revised, and #{path} was left as it was\n"},
           "revise ends 0, says that TRF-7 was revised at V, gives UL-36 and UL-38 under 'Abandoned:', then says that TRF-7 was revised and the file was left as it was"

    # BR-306 §5: recs-db writes the identifiers the service drew into the file
    assert File.read!(path) == sent, "the revision file is as it was"
  end

  # UC-314 §var 2: Send a proposal
  # BR-306 §2: recs-db writes the identifiers the service drew into the file
  test "propose --dry-run sends the proposal file as a dry run and leaves it as it was, whether or not its record supersedes another" do
    ex5 = {{:get, "/records/EX-5"}, {200, %{"record" => %{"id" => "EX-5", "title" => "Return a book"}}}}

    for {command, fixture, routes} <- [{"propose", "define-a-quote", [@ex4]}, {"propose", "move-proposal", [ex5]}] do
      path = copy(fixture)
      text = File.read!(path)
      {0, _} = CLI.run([command, path, "--dry-run"], fake(routes ++ [{{:post, "/changes"}, {200, %{"version" => "V", "dry_run" => true}}}]))

      # UC-314 §var 2: Send a proposal
      assert_received {:request, :post, "/changes", %{"op" => "propose", "dry_run" => true}},
                      "#{command} --dry-run sends the proposal as a dry run"
      # BR-306 §2: recs-db writes the identifiers the service drew into the file
      assert File.read!(path) == text, "#{command} --dry-run leaves the proposal file as it was"
    end
  end

  # UI-124: The reply recs-db gives to a dry run nothing refuses
  # IO-230 §dry_run: A proposal as sent to the service
  test "check form sends the proposal file as a dry run" do
    path = copy("define-a-quote")
    {0, out} = CLI.run(["check", "form", path], fake([@ex4, {{:post, "/changes"}, {200, %{"version" => "V", "dry_run" => true}}}]))
    assert out == "The change would be applied; nothing was written.\n"
    assert_received {:request, :post, "/changes", %{"op" => "propose", "dry_run" => true}}
  end

  # UC-311 §5: Agree to a proposal
  # IO-192: An agreement or an abandonment as sent to the service
  test "accept sends the agreement of one proposal and prints its name and version" do
    answer = %{"version" => "2026-12-03T09:58:01.204117350Z", "proposal" => "TRF-14", "title" => "Define a quote", "attention" => []}
    {0, out} = CLI.run(["accept", "TRF-14"], fake([{{:post, "/changes"}, {200, answer}}]))
    assert_received {:request, :post, "/changes", %{"op" => "agree", "proposal" => "TRF-14", "dry_run" => false}}
    assert out == "TRF-14: Define a quote accepted at 2026-12-03T09:58:01.204117350Z\n"
  end

  # UC-311 §6: Agree to a proposal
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

  # UC-311 §6: Agree to a proposal
  test "accept prints a UL term's bounded context edge as belongs to it" do
    answer = %{
      "version" => "V", "proposal" => "TRF-14", "title" => "Define a quote",
      "attention" => [%{"id" => "BC-1", "title" => "Core domain", "status" => "Superseded",
                        "records" => [%{"id" => "UL-4", "title" => "Quote", "rel" => "BELONGS_TO", "section" => nil}],
                        "proposals" => []}]
    }

    {0, out} = CLI.run(["accept", "TRF-14"], fake([{{:post, "/changes"}, {200, answer}}]))
    assert out =~ "    UL-4: Quote, belongs to it\n"
  end

  # UC-311 §5f1: Agree to a proposal
  # BR-202 §3: A proposal is accepted or abandoned once
  test "a refused accept prints the title of the rule that refused it and what it found" do
    refused = %{"refused" => [%{"rule" => "a_proposal_is_accepted_or_abandoned_once", "title" => "A proposal is accepted or abandoned once", "rows" => [%{"proposal" => "TRF-14", "status" => "Abandoned"}]}]}
    {1, out} = CLI.run(["accept", "TRF-14"], fake([{{:post, "/changes"}, {409, refused}}]))
    assert out == "The service refused the change:\n  A proposal is accepted or abandoned once\n    proposal: TRF-14, status: Abandoned\n"
  end

  # UC-298 §2: Abandon a proposal
  # IO-192: An agreement or an abandonment as sent to the service
  test "abandon sends the abandonment of one proposal and names each record abandoned" do
    answer = %{"version" => "V", "proposal" => "TRF-14", "title" => "Define a quote", "abandoned" => [%{"id" => "UL-36", "title" => "Quote"}, %{"id" => "UL-37", "title" => "Offer"}]}
    {0, out} = CLI.run(["abandon", "TRF-14"], fake([{{:post, "/changes"}, {200, answer}}]))
    assert_received {:request, :post, "/changes", %{"op" => "abandon", "proposal" => "TRF-14", "dry_run" => false}}
    assert out == "TRF-14: Define a quote abandoned at V\nAbandoned:\n  UL-36: Quote\n  UL-37: Offer\n"
  end

  test "reject is not a command" do
    # UI-183 §2: The reply recs-db gives when it is called wrongly
    # IO-182 §2: Exit statuses and streams of recs-db
    assert CLI.run(["reject", "UL-20261015-jvrn"], fake([])) == {2, "reject is no command recs-db reads.\n" <> CLI.usage()},
           "reject ends 2 with 'reject is no command recs-db reads.', then the list"
    refute_received {:request, _, _, _}
  end

  # IO-230 §title, §source, §retires: A proposal as sent to the service
  # UI-123: The reply recs-db gives when a proposal is made
  test "retire proposes one retirement, with its reason, under its title" do
    answer = %{"version" => "V", "proposal" => "TRF-15", "title" => "Stop serving over HTTP", "ids" => %{}}
    {0, out} = CLI.run(["retire", "ADR-4", "--reason", "No longer holds.", "--title", "Stop serving over HTTP"], fake([{{:post, "/changes"}, {200, answer}}]))

    assert_received {:request, :post, "/changes",
                     %{"op" => "propose", "title" => "Stop serving over HTTP", "source" => "ADR-4", "records" => [],
                       "retires" => [%{"id" => "ADR-4", "reason" => "No longer holds."}]}}

    assert out == "TRF-15: Stop serving over HTTP proposed at V\n"
  end

  test "retire under no title is refused before sending" do
    # UI-183 §3: The reply recs-db gives when it is called wrongly
    # IO-182 §2: Exit statuses and streams of recs-db
    # DD-64 §v1: Proposal
    assert CLI.run(["retire", "ADR-4", "--reason", "No longer holds."], fake([])) == {2, "retire was given the wrong arguments.\n" <> CLI.usage()},
           "retire with no --title ends 2 with 'retire was given the wrong arguments.', then the list"
    refute_received {:request, _, _, _}
  end

  # UI-170: The reply recs-db gives when the service refuses a record change
  # IO-182 §1: Exit statuses and streams of recs-db
  test "a refused record change names each broken rule and what broke it" do
    refused = %{"refused" => [%{"rule" => "identifier_form", "title" => "Number each category of record, and proposals, in its own sequence", "rows" => [%{"record" => "UL-bad", "kind" => "UL"}]}]}
    {1, out} = CLI.run(["accept", "UL-bad"], fake([]) |> always(409, refused))
    assert out == "The service refused the change:\n  Number each category of record, and proposals, in its own sequence\n    kind: UL, record: UL-bad\n"
  end

  @screen_cites %{"from" => "EX-53", "title" => "The loan screen", "section" => nil, "rel" => "CITES", "sections" => [], "to" => "EX-3", "to_title" => "Renew a loan",
                  "status" => "Superseded", "successors" => ["EX-15"]}
  @return_cites %{"from" => "EX-5", "title" => "Return a book", "section" => "2", "rel" => "CITES", "sections" => ["4"], "to" => "EX-3", "to_title" => "Renew a loan",
                  "status" => "Superseded", "successors" => ["EX-15"]}
  @receipt_cited %{"from" => "EX-5", "title" => "Return a book", "section" => "4", "rel" => "CITES", "sections" => [], "to" => "EX-16",
                   "to_title" => "Print a receipt for every loan", "status" => "Retired", "successors" => []}
  @hold %{"id" => "EX-24", "title" => "Hold"}
  @receipt %{"id" => "EX-16", "title" => "Print a receipt for every loan"}
  @no_edge "Every standing record cites only standing records.\n"

  test "check citations gives a line for each edge to a record that no longer stands, then, after an empty line, one for each record no use case leads to" do
    for {edges, not_led_to, status, said} <- [
          {[@return_cites, @receipt_cited, @screen_cites], [@receipt, @hold], 1,
           "EX-5: Return a book, at 2, cites EX-3 §4: Renew a loan (Superseded; superseded by EX-15)\n" <>
             "EX-5: Return a book, at 4, cites EX-16: Print a receipt for every loan (Retired)\n" <>
             "EX-53: The loan screen, cites EX-3: Renew a loan (Superseded; superseded by EX-15)\n" <>
             "\nNo use case leads to EX-16: Print a receipt for every loan.\nNo use case leads to EX-24: Hold.\n"},
          {[@screen_cites], [], 1, "EX-53: The loan screen, cites EX-3: Renew a loan (Superseded; superseded by EX-15)\n\nA use case leads to every standing record.\n"},
          {[], [@hold], 1, @no_edge <> "\nNo use case leads to EX-24: Hold.\n"},
          {[], [], 0, @no_edge <> "\nA use case leads to every standing record.\n"}
        ] do
      found = %{"edges" => edges, "not_led_to" => not_led_to}

      # UI-178 §1, §2, §3, §4: The reply that says what a check of the citations finds
      # IO-182 §0, §1: Exit statuses and streams of recs-db
      assert CLI.run(["check", "citations"], fake([], {200, found})) == {status, said}, "of #{length(edges)} edges and #{length(not_led_to)} records it ends #{status}, each in its line"

      # IO-215: recs-db's answer under --json
      # IO-182 §0, §1: Exit statuses and streams of recs-db
      assert CLI.run(["check", "citations", "--json"], fake([], {200, found})) == {status, JSON.encode!(found) <> "\n"}, "under --json it ends #{status} with the service's answer"
    end
  end

  defp worktree!(files \\ []) do
    worktree = RecsDb.TestTmp.path("prêts de livres")
    for path <- [".git/" | files], do: File.mkdir_p!(Path.join(worktree, Path.dirname(path)))
    for path <- files, do: File.write!(Path.join(worktree, path), "")
    File.mkdir_p!(Path.join(worktree, "under"))
    worktree
  end

  # UC-311 §8, §8b, §8c: Agree to a proposal
  test "check copy asks the service of the copy at records/store of the worktree, from its root or a folder under it, and says what it finds" do
    why = "Failed to clone database: storage error: key must be a string at line 1 column 1"

    calls = [
      # UI-150: The reply that says whether the copy holds a record change the records store lacks
      {%{"copy" => true, "holds" => true}, 1, "The copy at records/store holds a record change the records store lacks."},
      # UI-150 §1: The reply that says whether the copy holds a record change the records store lacks
      {%{"copy" => true, "holds" => false}, 0, "The copy at records/store holds no record change the records store lacks."},
      # UI-150 §2: The reply that says whether the copy holds a record change the records store lacks
      {%{"copy" => false}, 0, "There is no copy at records/store."},
      # UI-150 §3: The reply that says whether the copy holds a record change the records store lacks
      {%{"copy" => true, "cannot_be_read" => why}, 1, "The copy at records/store cannot be read: " <> why}
    ]

    for {answer, status, said} <- calls, under <- ["", "under"] do
      worktree = worktree!(["records/store/manifest.json"])
      folder = fn -> Path.join(worktree, under) end
      asked = "/checks/copy?" <> URI.encode_query(copy: Path.join(worktree, "records/store"))
      service = fake([{{:get, asked}, {200, answer}}])

      # IO-182 §0, §1: Exit statuses and streams of recs-db
      assert CLI.run(["check", "copy"], service, folder) == {status, said <> "\n"}, "check copy ends #{status} with '#{said}'"
      # IO-215: recs-db's answer under --json
      assert {^status, json} = CLI.run(["--json", "check", "copy"], service, folder)
      # IO-215: recs-db's answer under --json
      assert JSON.decode!(json) == answer and json =~ ~r/\A[^\n]*\n\z/, "under --json check copy gives the service's answer on one line"
    end
  end

  # UC-311 §8c: Agree to a proposal
  # UI-150 §3: The reply that says whether the copy holds a record change the records store lacks
  # IO-182 §1: Exit statuses and streams of recs-db
  test "check copy asks the service of a copy that has lost its manifest.json, and says why it cannot be read" do
    for left <- ["nodes/0-262144-left.parquet", "relationships/0-262144-left.parquet", "wal/00000001.log"], under <- ["", "under"] do
      worktree = worktree!(["records/store/" <> left])
      copy = Path.join(worktree, "records/store")
      why = copy <> " holds data files that no manifest.json names"
      service = fake([{{:get, "/checks/copy?" <> URI.encode_query(copy: copy)}, {200, %{"copy" => true, "cannot_be_read" => why}}}])

      assert CLI.run(["check", "copy"], service, fn -> Path.join(worktree, under) end) == {1, "The copy at records/store cannot be read: #{why}\n"},
             "check copy ends 1 where #{left} is there"
    end
  end

  # UC-311 §8a: Agree to a proposal
  # UI-150 §2: The reply that says whether the copy holds a record change the records store lacks
  # IO-215: recs-db's answer under --json
  # IO-182 §0: Exit statuses and streams of recs-db
  test "check copy says that there is no copy, asking no service, where records/store holds none or the folder is in no worktree" do
    outside = Path.dirname(worktree!())
    File.mkdir_p!(Path.join(outside, "records/store"))
    File.write!(Path.join(outside, "records/store/manifest.json"), "")

    lock_files = for name <- [".cypherlite.lock", ".cypherlite.writer", "wal/.cypherlite.lock", "wal/.cypherlite.writer"], do: "records/store/" <> name

    for folder <- [worktree!(), worktree!(["records/note"]), worktree!(["records/store"]), worktree!(["records/store/note"]), worktree!(lock_files), outside], flags <- [[], ["--json"]] do
      assert CLI.run(flags ++ ["check", "copy"], fake([]), fn -> folder end) == {0, "There is no copy at records/store.\n"},
             "check copy ends 0 in #{folder}"

      refute_received {:request, _, _, _}, "check copy asks no service in #{folder}"
    end
  end

  # UC-301 §4, §5, §5a1: Take the recs-db and the service of a newer release
  test "check compile says which standing data descriptions the service's Lean does not compile, with what it says of each" do
    says = ["4:12: Unknown identifier `Natural`", "5:2: Type mismatch\n  loan\nhas type\n  LoanId\n"]

    calls = [
      # UI-162: The reply that says which data descriptions Lean does not compile
      # UI-162 §3: The reply that says which data descriptions Lean does not compile
      {%{"standing" => 8, "lean" => "4.38.0", "not_compiled" => [%{"id" => "DD-57", "title" => "Loan id", "says" => says}, %{"id" => "DD-3", "title" => "Fine", "says" => ["2:1: no"]}]}, 1,
       "Lean 4.38.0 does not compile DD-57: Loan id:\n  4:12: Unknown identifier `Natural`\n  5:2: Type mismatch loan has type LoanId\nLean 4.38.0 does not compile DD-3: Fine:\n  2:1: no\n"},
      # UI-162 §1: The reply that says which data descriptions Lean does not compile
      {%{"standing" => 8, "lean" => "4.38.0", "not_compiled" => []}, 0, "Lean 4.38.0 compiles every standing data description.\n"},
      # UI-162 §2: The reply that says which data descriptions Lean does not compile
      {%{"standing" => 0, "lean" => nil, "not_compiled" => []}, 0, "No data description stands.\n"}
    ]

    for {answer, status, said} <- calls do
      service = fake([{{:get, "/checks/compile"}, {200, answer}}])
      # IO-182 §0, §1: Exit statuses and streams of recs-db
      assert CLI.run(["check", "compile"], service) == {status, said}
      assert {^status, json} = CLI.run(["check", "compile", "--json"], service)
      # IO-215: recs-db's answer under --json
      assert JSON.decode!(json) == answer and json =~ ~r/\A[^\n]*\n\z/, "under --json check compile gives the service's answer on one line"
    end
  end

  test "check compile called wrongly, or asked of a service that fails, says so" do
    for argv <- [["check", "compile", "DD-1"], ["check", "compile", "--all"]] do
      # UI-183 §3: The reply recs-db gives when it is called wrongly
      # IO-182 §2: Exit statuses and streams of recs-db
      assert {2, "check compile was given the wrong arguments.\n" <> _} = CLI.run(argv, fake([]))
    end

    fails = fake([{{:get, "/checks/compile"}, {503, ~s({"error":"Lean, which compiles data descriptions, is not at /opt/lean"})}}])
    # UI-184: The reply recs-db gives when the service cannot be reached or fails
    # IO-182 §3: Exit statuses and streams of recs-db
    assert CLI.run(["check", "compile"], fails) == {3, ~s(the service answered 503: {"error":"Lean, which compiles data descriptions, is not at /opt/lean"}\n)}
  end

  # IO-215: recs-db's answer under --json
  test "--json prints the service's answer as it came" do
    {0, out} = CLI.run(["show", "UL-20261015-jvrn", "--json"], fake([]) |> always(200, @term))
    assert JSON.decode!(out) == @term
  end

  test "read sends Cypher and prints the rows as JSON" do
    {0, out} = CLI.run(["read", "MATCH (r:Record) RETURN count(r) AS n"], fake([]) |> always(200, %{"rows" => [%{"n" => 3}]}))
    # UI-165: The reply recs-db gives to a read with Cypher
    assert JSON.decode!(out) == [%{"n" => 3}]
    # BR-322 §1: A read with Cypher finds only records that stand, unless asked for all
    assert_received {:request, :post, "/read", asked} when asked == %{"cypher" => "MATCH (r:Record) RETURN count(r) AS n"}, "asked for no version and not for all, it sends the query alone"
  end

  test "read asks the service for every record under --all, and for the records as they stood under --as-of" do
    for {options, more} <- [
          {["--all"], %{"all" => true}},
          {["--as-of", "2026-12-10"], %{"as_of" => "2026-12-10"}},
          {["--all", "--as-of", "2026-12-10 09:58z"], %{"all" => true, "as_of" => "2026-12-10 09:58Z"}}
        ],
        flags <- [[], ["--json"]] do
      # UI-165 §1: The reply recs-db gives to a read with Cypher
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(flags ++ ["read", "RETURN 1" | options], fake([], {200, %{"rows" => []}})) == {0, "[]\n"}, "read #{Enum.join(flags ++ options, " ")} that finds nothing says []"
      assert_received {:request, :post, "/read", asked}
      # BR-322 §2, §3: A read with Cypher finds only records that stand, unless asked for all
      # IO-213 §offset: A time given to recs-db
      assert asked == Map.put(more, "cypher", "RETURN 1"), "it sends #{inspect(more)} with the query"
    end
  end

  test "a service that does not answer is named with its address" do
    down = fn _, _, _ -> {:error, {"http://127.0.0.1:1", :econnrefused}} end
    # UI-184 §1: The reply recs-db gives when the service cannot be reached or fails
    # IO-182 §3: Exit statuses and streams of recs-db
    assert CLI.run(["show", "X"], down) == {3, "cannot reach the service at http://127.0.0.1:1: connection refused\n"},
           "show ends 3 with the one line 'cannot reach the service at http://127.0.0.1:1: connection refused'"
  end

  test "a service that cannot be reached is answered with the system's words for the cause, and with no value of the code's own" do
    for {reason, why} <- [
          {:nxdomain, "non-existing domain"},
          {:timeout, "connection timed out"},
          {:etimedout, "connection timed out"},
          {:closed, "connection reset by peer"},
          {:econnreset, "connection reset by peer"},
          {{:chunk_size, ~c"zz"}, "protocol error"},
          {:no_posix_error, "protocol error"}
        ],
        flags <- [[], ["--json"]] do
      # UI-184 §1: The reply recs-db gives when the service cannot be reached or fails
      # IO-182 §3: Exit statuses and streams of recs-db
      assert CLI.run(flags ++ ["proposals"], fn _, _, _ -> {:error, {"http://library.example", reason}} end) ==
               {3, "cannot reach the service at http://library.example: #{why}\n"},
             "#{Enum.join(flags ++ ["proposals"], " ")} on a service not reached for #{inspect(reason)} ends 3 with the one line 'cannot reach the service at http://library.example: #{why}'"
    end
  end

  test "a command that sends what it is given in JSON, given a byte that is not UTF-8, ends 2 with the sentence naming it, then the list, sending nothing" do
    byte = <<0xE9>>

    for [cmd | _] = argv <- [
          ["read", "RETURN '" <> byte <> "'"],
          ["accept", "TRF-7" <> byte],
          ["abandon", "TRF-7" <> byte],
          ["retire", "EX-4" <> byte, "--reason", "No loan is fined.", "--title", "Fine no loan"],
          ["retire", "EX-4", "--reason", "No loan is fined" <> byte, "--title", "Fine no loan"],
          ["retire", "EX-4", "--reason", "No loan is fined.", "--title", "Fine no loan" <> byte]
        ],
        flags <- [[], ["--json"]] do
      said = inspect(flags ++ argv)

      # UI-183 §3: The reply recs-db gives when it is called wrongly
      # IO-182 §2: Exit statuses and streams of recs-db
      assert CLI.run(flags ++ argv, fake([])) == {2, "#{cmd} was given the wrong arguments.\n" <> CLI.usage()},
             "#{said} ends 2 with '#{cmd} was given the wrong arguments.', then the list"
      # UI-183: The reply recs-db gives when it is called wrongly
      # IO-182 §2: Exit statuses and streams of recs-db
      refute_received {:request, _, _, _}, "#{said} sends no request to the service"
    end
  end

  test "accept given a later --service whose address is not UTF-8 sends the request, and gives the answer, it does without it" do
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "attention" => []}

    [without, with_later] =
      for service <- [[], ["--service", <<0xE9>>]] do
        said = inspect(["accept", "TRF-7" | service])
        {status, reply} = CLI.run(["accept", "TRF-7" | service], fake([{{:post, "/changes"}, {200, answer}}]))

        # IO-182 §0: Exit statuses and streams of recs-db
        assert status == 0, "#{said} ends 0"
        # UC-311 §5: Agree to a proposal
        assert_received {:request, :post, "/changes", body}, "#{said} sends the agreement to the service"
        # UC-311 §5: Agree to a proposal
        assert body == %{"op" => "agree", "proposal" => "TRF-7", "dry_run" => false}, "#{said} sends the agreement of TRF-7 and nothing else"
        reply
      end

    # UC-311 §5: Agree to a proposal
    assert with_later == without, "accept TRF-7 --service <<0xE9>> is answered the same as accept TRF-7"
  end

  test "an unknown command ends 2 with the sentence naming it, then the list" do
    # UI-183 §2: The reply recs-db gives when it is called wrongly
    # IO-182 §2: Exit statuses and streams of recs-db
    assert CLI.run(["frobnicate"], fake([])) == {2, "frobnicate is no command recs-db reads.\n" <> CLI.usage()},
           "frobnicate ends 2 with 'frobnicate is no command recs-db reads.', then the list"
  end

  test "the list of commands gives propose and no supersede" do
    # UI-183 §7: The reply recs-db gives when it is called wrongly
    # IO-224: A proposal file
    assert for(command <- ~w(propose supersede), CLI.usage() =~ ~r/^ *#{command} /m, do: command) == ["propose"],
           "a proposal is sent with propose, whether or not its records supersede others"
  end

  test "the list of commands ends with where the service is" do
    # UI-183: The reply recs-db gives when it is called wrongly
    # BR-258: Every system's service is at one usual place by default
    # BR-259 §1: A committed file names another place for a system's service
    # BR-266 §1: --service names the service's place for one call of recs-db
    assert List.last(String.split(CLI.usage(), "\n", trim: true)) ==
             "The service is at --service, else at the place docs/records-service.place holds, else at http://127.0.0.1:4790.",
           "the last line of the list names --service, the file and the usual place, in that order, and nothing else"
  end

  # UI-185 §5: The reply that shows a record
  test "show of an old identifier says the record was renumbered" do
    shown = Map.put(put_in(@term, ["record", "id"], "UL-30"), "renumbered_from", "UL-20261015-jvrn")
    {0, out} = CLI.run(["show", "UL-20261015-jvrn"], fake([]) |> always(200, shown))
    assert out =~ "UL-20261015-jvrn was renumbered UL-30: Term.\nUL-30: Term\n"
  end

  test "a read the service refuses prints the service's reason" do
    reason = ~s(syntax error: parse error: unexpected token "RETRUN")
    # IO-182 §1: Exit statuses and streams of recs-db
    assert CLI.run(["read", "RETRUN 1"], fake([]) |> always(400, %{"error" => reason})) == {1, reason <> "\n"},
           "read of a statement the service refuses ends 1 with the service's reason alone"

    # UI-165 §2: The reply recs-db gives to a read with Cypher
    # IO-182 §1: Exit statuses and streams of recs-db
    assert CLI.run(["--json", "read", "RETRUN 1"], fake([]) |> always(400, %{"error" => reason})) == {1, reason <> "\n"}, "and the same under --json"
  end

  test "show names each proposal that proposes the record, with no status, and no proposal that no longer would retire it" do
    shown =
      Map.put(@term, "proposals", [
        %{"id" => "TRF-14", "title" => "Renew a loan", "rel" => "PROPOSES", "status" => nil},
        %{"id" => "TRF-13", "title" => "Keep a loan", "rel" => "PROPOSES", "status" => "Accepted"},
        %{"id" => "TRF-15", "title" => "Drop a term", "rel" => "RETIRES", "status" => "Abandoned"}
      ])

    {0, out} = CLI.run(["show", "UL-20261015-jvrn"], fake([]) |> always(200, shown))
    # UI-185: The reply that shows a record
    # SG-34: A proposal named in a reply
    assert out =~ "Proposed by TRF-14: Renew a loan\n", "show names the open proposal TRF-14 that proposes the record as 'Proposed by TRF-14: Renew a loan'"
    # UI-185: The reply that shows a record
    # SG-34: A proposal named in a reply
    assert out =~ "Proposed by TRF-13: Keep a loan\n", "show names the accepted proposal TRF-13 that proposed the record as 'Proposed by TRF-13: Keep a loan'"
    # UI-185 §3: The reply that shows a record
    # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
    refute out =~ "TRF-15", "show names no abandoned proposal TRF-15 that would have retired the record"
  end

  defp always(_fake, status, answer) do
    me = self()

    fn method, path, body ->
      send(me, {:request, method, path, body})
      {:ok, status, body(answer)}
    end
  end

  # UI-93: The reply that lists the open proposals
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

  # UI-93 §1: The reply that lists the open proposals
  test "no open proposal is said so" do
    {0, out} = CLI.run(["proposals"], fake([{{:get, "/proposals"}, {200, []}}]))
    assert out == "No open proposals.\n"
  end

  # ADR-185 §Consequences: Send each record change as its smallest unique representation
  # SG-42: A record name in a reply recs-db gives
  test "proposal shows its status, its records and retirements by record name, with no text" do
    p = %{"id" => "TRF-14", "title" => "Define a quote", "status" => nil, "history" => [],
          "records" => [%{"id" => "UL-36", "title" => "Quote", "kind" => "UL", "status" => "Proposed"}],
          "retires" => [%{"id" => "ADR-4", "title" => "Serve over HTTP", "reason" => "Gone."}]}

    {0, out} = CLI.run(["proposal", "TRF-14"], fake([{{:get, "/proposals/TRF-14"}, {200, p}}]))
    assert out == "TRF-14: Define a quote\nOpen\nProposes:\n  UL-36: Quote\nRetires:\n  ADR-4: Serve over HTTP, because Gone.\n"
  end

  # IO-224: A proposal file
  test "proposal gives each retirement's reason without the line end that ends it" do
    p = %{"id" => "TRF-14", "title" => "Serve over MCP", "status" => nil, "history" => [], "records" => [],
          "retires" => [%{"id" => "ADR-4", "title" => "Serve over HTTP", "reason" => "Sent by email,\nand by no broker.\n"}, %{"id" => "ADR-5", "title" => "Serve over gRPC", "reason" => "Gone.\n"}]}

    {0, out} = CLI.run(["proposal", "TRF-14"], fake([{{:get, "/proposals/TRF-14"}, {200, p}}]))

    assert out == "TRF-14: Serve over MCP\nOpen\nRetires:\n  ADR-4: Serve over HTTP, because Sent by email,\nand by no broker.\n  ADR-5: Serve over gRPC, because Gone.\n",
           "no empty line follows a reason: #{inspect(out)}"
  end

  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
  # SG-42: A record name in a reply recs-db gives
  test "proposal shows an Accepted proposal's status at its last history entry, and a record's status that is not Proposed" do
    p = %{"id" => "TRF-14", "title" => "Define a quote", "status" => "Accepted",
          "history" => [%{"status" => "Accepted", "at" => "2026-12-05T10:00:00.000000001Z"}],
          "records" => [%{"id" => "UL-36", "title" => "Quote", "kind" => "UL", "status" => "Accepted"}, %{"id" => "UL-37", "title" => "Offer", "kind" => "UL", "status" => "Superseded"}],
          "retires" => []}

    {0, out} = CLI.run(["proposal", "TRF-14"], fake([{{:get, "/proposals/TRF-14"}, {200, p}}]))
    assert out == "TRF-14: Define a quote\nAccepted at 2026-12-05T10:00:00.000000001Z\nProposes:\n  UL-36: Quote\n  UL-37: Offer (Superseded)\n"
  end

  # SG-42: A record name in a reply recs-db gives
  test "proposal prints each edge it moves, by the records' names and the sections they move to" do
    p = %{"id" => "TRF-14", "title" => "Renew a loan", "status" => nil, "history" => [], "records" => [], "retires" => [],
          "moves" => [%{"record" => "EX-5", "title" => "Return a book", "rel" => "CITES", "from" => "2", "to" => "EX-3", "to_title" => "Renew a loan",
                        "edge_sections" => ["4"], "successor" => "EX-13", "successor_title" => "Renew a loan", "sections" => ["5"], "ordered" => true}]}

    {0, out} = CLI.run(["proposal", "TRF-14"], fake([{{:get, "/proposals/TRF-14"}, {200, p}}]))
    assert out == "TRF-14: Renew a loan\nOpen\nMoves:\n  EX-5: Return a book, at 2, cites EX-3 §4: Renew a loan, which moves to EX-13 §5: Renew a loan\n"

    {0, out} = CLI.run(["proposal", "TRF-14"], fake([{{:get, "/proposals/TRF-14"}, {200, put_in(p, ["moves", Access.at(0), "from"], nil)}}]))
    # UI-173 §3: The reply recs-db gives when asked for a proposal
    assert out == "TRF-14: Renew a loan\nOpen\nMoves:\n  EX-5: Return a book, cites EX-3 §4: Renew a loan, which moves to EX-13 §5: Renew a loan\n",
           "an edge the whole record holds is given with no section"
  end

  # UI-173 §4: The reply recs-db gives when asked for a proposal
  # BR-218 §1: recs-db writes a review file whole, at the path asked for
  # IO-220: A review file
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

  describe "a file recs-db refuses for its form, or cannot read" do
    defp out_of_form(fixture) do
      path = copy(fixture)
      File.write!(path, String.replace(File.read!(path), ":KIND: UL", ":KIND: F"))
      path
    end

    test "check form and propose end with status 1, the file's path and the refused line's number, then a sentence" do
      path = out_of_form("define-a-quote")

      for cmd <- [["check", "form"], ["propose"]] do
        {code, out} = CLI.run(cmd ++ [path], fake([@ex4]))
        # IO-182 §1: Exit statuses and streams of recs-db
        # UI-188: The reply recs-db gives when it refuses a file
        # BR-309: A file or object not wholly in its form is refused whole
        assert code == 1 and String.starts_with?(out, "#{path}:6: ") and String.trim(String.replace_prefix(out, "#{path}:6: ", "")) != "",
               "#{Enum.join(cmd, " ")} of a file out of its form ends 1, giving the file's path, the line's number and a sentence that is not empty"
      end

      refute_received {:request, :post, _, _}
    end

    test "revise ends with status 1, the file's path and the refused line's number, then a sentence" do
      path = out_of_form("revision-replace")

      {code, out} = CLI.run(["revise", path], fake([]))
      # IO-182 §1: Exit statuses and streams of recs-db
      # UI-188: The reply recs-db gives when it refuses a file
      # BR-309: A file or object not wholly in its form is refused whole
      assert code == 1 and String.starts_with?(out, "#{path}:5: ") and String.trim(String.replace_prefix(out, "#{path}:5: ", "")) != "",
             "revise of a file out of its form ends 1, giving the file's path, the line's number and a sentence that is not empty"

      refute_received {:request, :post, _, _}
    end

    test "check form, propose and revise of a file that does not exist end with status 2 and the one line saying it cannot be read and why" do
      path = RecsDb.TestTmp.path("no-such-file")

      for cmd <- [["check", "form"], ["propose"], ["revise"]] do
        # UI-183 §6: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        assert CLI.run(cmd ++ [path], fake([])) == {2, "cannot read #{path}: no such file or directory\n"},
               "#{Enum.join(cmd, " ")} of a file that does not exist ends 2 with the one line 'cannot read #{path}: no such file or directory'"
      end
    end
  end

  describe "a prefix that is no category's, given to projection" do
    test "ends with status 2 and the one line saying so, with and without --proposed and --json" do
      no_projection = fake([{{:get, "/projections/XX"}, {404, %{"error" => "no projection of kind XX"}}},
                            {{:get, "/projections/XX?proposed=true"}, {404, %{"error" => "no projection of kind XX"}}}])

      for flags <- [[], ["--proposed"], ["--json"], ["--json", "--proposed"]] do
        # UI-183 §5: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        assert CLI.run(flags ++ ["projection", "XX"], no_projection) == {2, "XX is a prefix that is no category's.\n"},
               "projection XX #{Enum.join(flags, " ")} ends 2 with the one line 'XX is a prefix that is no category's.'"
      end
    end

    test "is refused by recs-db without asking the service, though the service would answer 200" do
      served = fake([], {200, [%{"id" => "F-1", "title" => "Served"}]})

      for prefix <- ["F", "UW", "MSG", "uc"], flags <- [[], ["--proposed"], ["--json"], ["--json", "--proposed"]] do
        said = Enum.join(flags ++ ["projection", prefix], " ")

        # DD-54: Category
        # UI-183 §5: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        assert CLI.run(flags ++ ["projection", prefix], served) == {2, "#{prefix} is a prefix that is no category's.\n"},
               "#{said} ends 2 with the one line '#{prefix} is a prefix that is no category's.'"
        # UI-183: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        refute_received {:request, _, _, _}, "#{said} sends no request to the service"
      end
    end
  end

  describe "a category's prefix the service answers 404 for, given to projection" do
    test "ends with status 3, giving the status and what the service answered, with and without --proposed and --json" do
      no_projection = fake([], {404, ~s({"error": "no projection of kind UC"})})

      for flags <- [[], ["--proposed"], ["--json"], ["--json", "--proposed"]] do
        # UI-184: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert CLI.run(flags ++ ["projection", "UC"], no_projection) == {3, ~s(the service answered 404: {"error": "no projection of kind UC"}\n)},
               "projection UC #{Enum.join(flags, " ")} on a service answering 404 ends 3 with the one line giving the status and what the service answered, as it sent it"
      end
    end
  end

  describe "a service that fails" do
    test "show, propose and check citations end with status 3, saying how the service failed, with and without --json" do
      path = copy("define-a-quote")

      for status <- [500, 503, 600], flags <- [[], ["--json"]], cmd <- [["show", "EX-5"], ["propose", path], ["check", "citations"]] do
        # UI-184: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert CLI.run(flags ++ cmd, fake([@ex4], {status, ~s({"error": "boom"})})) == {3, ~s(the service answered #{status}: {"error": "boom"}\n)},
               "#{Enum.join(flags ++ cmd, " ")} on a service answering #{status} ends 3 with the one line giving the status and what the service answered, as it sent it"
      end

      # UI-184: The reply recs-db gives when the service cannot be reached or fails
      # IO-182 §3: Exit statuses and streams of recs-db
      assert_received {:request, :post, "/changes", _}, "propose sent its proposal to the service that failed"
    end
  end

  describe "a service that does not know what recs-db asks" do
    test "each command that asks it ends with status 3, giving the status and what the service answered, with and without --json" do
      worktree = worktree!(["records/store/manifest.json"])
      review = RecsDb.TestTmp.path("review")

      calls =
        [["check", "copy"], ["check", "citations"], ["check", "form", copy("lend-a-book")], ["since", "2026-12-03"], ["proposals"], ["search", "loan"], ["read", "RETURN 1"]] ++
          for(read <- ~w(show uses cites cited-by lineage context), do: [read, "EX-5"]) ++
          [["proposal", "TRF-7"], ["proposal", "TRF-7", "--file", review], ["propose", copy("define-a-quote")], ["revise", copy("revision-replace")], ["accept", "TRF-7"], ["abandon", "TRF-7"]]

      for args <- calls, flags <- [[], ["--json"]], answer <- [~s({"error":"nothing at /a/path"}), "nothing here"] do
        # UI-184: The reply recs-db gives when the service cannot be reached or fails
        # IO-182 §3: Exit statuses and streams of recs-db
        assert CLI.run(flags ++ args, fake([], {404, answer}), fn -> worktree end) == {3, "the service answered 404: #{answer}\n"},
               "#{Enum.join(flags ++ args, " ")} ends 3 with the one line giving the status and what the service answered, as it sent it"
      end

      refute File.exists?(review), "no review file is written"
    end
  end

  describe "uses, cites, cited-by and lineage of a record not held" do
    @no_ex99 %{"error" => "no record EX-99"}
    @edge_reads [{"uses", [], [["--all"], ["--as-of", @version]]}, {"cites", [], [["--as-of", @version]]},
                 {"cited-by", [], [["--all"], ["--as-of", @version]]},
                 {"lineage", %{"predecessors" => [], "successors" => []}, [["--as-of", @version]]}]

    defp not_held do
      fake(
        for {read, empty, _} <- @edge_reads, q <- ["", "?all=true", "?as_of=#{@asked_version}"], route <- [
              {{:get, "/records/EX-99" <> if(q == "?all=true", do: "", else: q)}, {404, @no_ex99}},
              {{:get, "/records/EX-99/#{read}#{q}"}, {200, empty}}
            ],
            do: route
      )
    end

    test "ends with status 1, saying no record EX-99, with --all and --as-of where the command reads them" do
      for {read, _, more} <- @edge_reads, flags <- [[] | more] do
        said = Enum.join([read, "EX-99" | flags], " ")

        # IO-182 §1: Exit statuses and streams of recs-db
        # UI-177 §4: The reply that lists a record's edges
        # UI-148 §6: The reply that lists the records with an edge to a record
        # UI-117 §3: The reply that lists the records a record supersedes and its successors
        assert CLI.run([read, "EX-99" | flags], not_held()) == {1, "no record EX-99\n"},
               "#{said} ends 1, saying no record EX-99"
      end
    end

    test "under --json, ends with status 1 and the value the service answered for the record, on one line" do
      for {read, _, more} <- @edge_reads, flags <- [[] | more] do
        said = Enum.join(["--json", read, "EX-99" | flags], " ")

        # IO-215: recs-db's answer under --json
        # IO-182 §1: Exit statuses and streams of recs-db
        assert CLI.run(["--json", read, "EX-99" | flags], not_held()) == {1, ~s({"error":"no record EX-99"}\n)},
               "#{said} ends 1, with the service's answer for EX-99 on one line"
      end
    end
  end

  describe "an answer of no from the service, under --json" do
    @refused %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "title" => "A proposal retires only a standing record", "rows" => [%{"retired" => "EX-4"}]}]}
    @malformed %{"malformed" => [%{"at" => "records[0].kind", "problem" => "is no kind"}]}
    @no_trf99 %{"error" => "no proposal TRF-99"}

    test "show, context, proposal, propose, revise and accept end with status 1 and the value the service answered with, on one line" do
      proposing = copy("define-a-quote")
      revising = copy("revision-replace")

      for {cmd, routes, answer} <- [
            {["show", "EX-99"], [{{:get, "/records/EX-99?led_to_by=true"}, {404, @no_ex99}}], @no_ex99},
            {["context", "EX-99"], [{{:get, "/records/EX-99/context"}, {404, @no_ex99}}], @no_ex99},
            {["proposal", "TRF-99"], [{{:get, "/proposals/TRF-99"}, {404, @no_trf99}}], @no_trf99},
            {["propose", proposing], [@ex4, {{:post, "/changes"}, {409, @refused}}], @refused},
            {["propose", proposing], [@ex4, {{:post, "/changes"}, {400, @malformed}}], @malformed},
            {["revise", revising], [{{:post, "/changes"}, {409, @refused}}], @refused},
            {["revise", revising], [{{:post, "/changes"}, {400, @malformed}}], @malformed},
            {["accept", "TRF-7"], [{{:post, "/changes"}, {409, @refused}}], @refused}
          ] do
        # IO-215: recs-db's answer under --json
        # IO-182 §1: Exit statuses and streams of recs-db
        assert CLI.run(["--json" | cmd], fake(routes)) == {1, JSON.encode!(answer) <> "\n"},
               "--json #{Enum.join(cmd, " ")} answered #{JSON.encode!(answer)} ends 1, with that value on one line"
      end
    end
  end

  describe "a file not written back, under --json" do
    test "revise ends with status 0, the value the service answered with on one line then the words given without --json, on standard output alone" do
      path = copy("revision-add")
      revised = %{@revised | "ids" => %{"?expiry" => "UL-37"}}
      words = "TRF-7: Define a quote was revised, and #{path} was left as it was\n"

      err =
        ExUnit.CaptureIO.capture_io(:stderr, fn ->
          # UI-92 §2: The reply recs-db gives when a proposal is revised
          # IO-215: recs-db's answer under --json
          # IO-182 §0: Exit statuses and streams of recs-db
          assert CLI.run(["--json", "revise", path], unwritable_after_post(path, revised)) == {0, JSON.encode!(revised) <> "\n" <> words},
                 "--json revise of a file not written back ends 0, with the value the service answered with on one line, then #{inspect(words)}"
        end)

      # IO-182 §0: Exit statuses and streams of recs-db
      assert err == "", "--json revise of a file not written back writes nothing to standard error"

      # BR-306 §5: recs-db writes the identifiers the service drew into the file
      assert File.read!(path) == File.read!("test/fixtures/revision-add"), "the revision file is as it was"
    end

    test "propose ends with status 0, whether or not the file's record supersedes another, the value the service answered with on one line then the words given without --json, on standard output alone" do
      for {cmd, fixture, answer, routes, named} <- [
            {"propose", "define-a-quote", @made, [@ex4], "TRF-7: Define a quote"},
            {"propose", "move-proposal", @renew, [@ex5], "TRF-8: Renew loans for a fixed period"}
          ] do
        path = copy(fixture)
        words = "#{named} was proposed, and #{path} was left as it was\n"

        err =
          ExUnit.CaptureIO.capture_io(:stderr, fn ->
            # UI-123 §1: The reply recs-db gives when a proposal is made
            # IO-215: recs-db's answer under --json
            # IO-182 §0: Exit statuses and streams of recs-db
            assert CLI.run(["--json", cmd, path], unwritable_after_post(path, answer, routes)) == {0, JSON.encode!(answer) <> "\n" <> words},
                   "--json #{cmd} of a file not written back ends 0, with the value the service answered with on one line, then #{inspect(words)}"
          end)

        # IO-182 §0: Exit statuses and streams of recs-db
        assert err == "", "--json #{cmd} of a file not written back writes nothing to standard error"

        # UI-123 §1: The reply recs-db gives when a proposal is made
        assert File.read!(path) == File.read!("test/fixtures/#{fixture}"), "the file sent with #{cmd} is as it was"
      end
    end
  end

  describe "a projection that finds no record" do
    test "names the category in words and ends with status 0, for each category" do
      for {prefix, words} <- [
            {"UC", "use case"},
            {"BR", "business rule"},
            {"DD", "data description"},
            {"IO", "input/output format"},
            {"UI", "user interface record"},
            {"PERF", "performance record"},
            {"SG", "style guide record"},
            {"UL", "ubiquitous language record"},
            {"ADR", "architectural decision"},
            {"BC", "bounded context"}
          ] do
        empty = fake([{{:get, "/projections/#{prefix}"}, {200, []}}, {{:get, "/projections/BC?terms=true"}, {200, []}}, {{:get, "/projections/#{prefix}?proposed=true"}, {200, []}}])

        # UI-180 §1: The reply that lists a projection's records
        # DD-54: Category
        # IO-182 §0: Exit statuses and streams of recs-db
        assert CLI.run(["projection", prefix], empty) == {0, "No #{words} stands.\n"},
               "projection #{prefix} finding no record ends 0, saying 'No #{words} stands.'"

        # UI-180 §2: The reply that lists a projection's records
        # DD-54: Category
        # IO-182 §0: Exit statuses and streams of recs-db
        assert CLI.run(["projection", prefix, "--proposed"], empty) == {0, "No #{words} is proposed.\n"},
               "projection #{prefix} --proposed finding no record ends 0, saying 'No #{words} is proposed.'"
      end
    end
  end

  describe "uses, cites, cited-by and lineage that find no record" do
    @loan @term |> put_in(["record", "id"], "EX-36") |> put_in(["record", "title"], "Loan") |> put_in(["record", "kind"], "UL")
    @no_lineage %{"predecessors" => [], "successors" => []}

    defp held_with_none do
      fake(
        for {read, empty} <- [{"uses", []}, {"cites", []}, {"cited-by", []}, {"lineage", @no_lineage}], q <- ["", "?all=true"], route <- [
              {{:get, "/records/EX-36"}, {200, @loan}},
              {{:get, "/records/EX-36/#{read}#{q}"}, {200, empty}}
            ],
            do: route
      )
    end

    test "cites ends with status 0 and says the record has no edges, by its name" do
      # UI-177 §3: The reply that lists a record's edges
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["cites", "EX-36"], held_with_none()) == {0, "EX-36: Loan has no edges.\n"},
             "cites EX-36 finding no edge ends 0, saying 'EX-36: Loan has no edges.'"
    end

    test "cited-by ends with status 0 and says no standing record has an edge to the record, by its name" do
      # UI-148 §3: The reply that lists the records with an edge to a record
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["cited-by", "EX-36"], held_with_none()) == {0, "No standing record has an edge to EX-36: Loan.\n"},
             "cited-by EX-36 finding no edge ends 0, saying 'No standing record has an edge to EX-36: Loan.'"
    end

    test "uses ends with status 0 and says no standing record uses the record, by its name" do
      # UI-148 §4: The reply that lists the records with an edge to a record
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["uses", "EX-36"], held_with_none()) == {0, "No standing record uses EX-36: Loan.\n"},
             "uses EX-36 finding no edge ends 0, saying 'No standing record uses EX-36: Loan.'"
    end

    test "cited-by and uses with --all end with status 0 and say 'No record' in place of 'No standing record'" do
      # UI-148 §3, §5: The reply that lists the records with an edge to a record
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["cited-by", "EX-36", "--all"], held_with_none()) == {0, "No record has an edge to EX-36: Loan.\n"},
             "cited-by EX-36 --all finding no edge ends 0, saying 'No record has an edge to EX-36: Loan.'"

      # UI-148 §4, §5: The reply that lists the records with an edge to a record
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["uses", "EX-36", "--all"], held_with_none()) == {0, "No record uses EX-36: Loan.\n"},
             "uses EX-36 --all finding no edge ends 0, saying 'No record uses EX-36: Loan.'"
    end

    test "lineage of a record that supersedes nothing and that nothing supersedes ends with status 0 and says so" do
      # UI-117 §2: The reply that lists the records a record supersedes and its successors
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["lineage", "EX-36"], held_with_none()) == {0, "Nothing supersedes it, and it supersedes nothing.\n"},
             "lineage EX-36 finding no record ends 0, saying 'Nothing supersedes it, and it supersedes nothing.'"
    end

    test "under --json, end with status 0 and the value the service answered with for the listing, on one line" do
      for {cmd, empty} <- [
            {["cites", "EX-36"], []},
            {["cited-by", "EX-36"], []},
            {["uses", "EX-36"], []},
            {["cited-by", "EX-36", "--all"], []},
            {["uses", "EX-36", "--all"], []},
            {["lineage", "EX-36"], @no_lineage}
          ] do
        # IO-215: recs-db's answer under --json
        # IO-182 §0: Exit statuses and streams of recs-db
        assert CLI.run(["--json" | cmd], held_with_none()) == {0, JSON.encode!(empty) <> "\n"},
               "--json #{Enum.join(cmd, " ")} finding no record ends 0, with #{JSON.encode!(empty)} on one line"
      end
    end

    test "lineage of a record that supersedes nothing lists no 'Supersedes:' line, then 'Superseded by:' and each successor, the nearer first" do
      answer = %{
        "predecessors" => [],
        "successors" => [
          %{"id" => "EX-46", "title" => "Loan", "status" => "Superseded", "depth" => 1},
          %{"id" => "EX-47", "title" => "Loan", "status" => "Accepted", "depth" => 2}
        ]
      }

      # UI-117 §1: The reply that lists the records a record supersedes and its successors
      assert CLI.run(["lineage", "EX-36"], fake([{{:get, "/records/EX-36"}, {200, @loan}}, {{:get, "/records/EX-36/lineage"}, {200, answer}}])) ==
               {0, "Superseded by:\n  EX-46: Loan (Superseded)\n  EX-47: Loan (Accepted)\n"},
             "lineage EX-36 lists 'Superseded by:', then EX-46 then EX-47, and no 'Supersedes:' line"
    end
  end

  describe "a search that finds no record" do
    defp found_none do
      fake(for q <- ["renewl+overdew", "renewl+overdew&all=true", "renewl"], do: {{:get, "/search?q=#{q}&nearest=true"}, {200, []}})
    end

    test "ends with status 0 and says no standing record holds any of the words, joined by 'or'" do
      # UI-157 §2: The reply that lists the records a search finds
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["search", "renewl", "overdew"], found_none()) == {0, "No standing record holds renewl or overdew.\n"},
             "search renewl overdew finding no record ends 0, saying 'No standing record holds renewl or overdew.'"
    end

    test "with --all ends with status 0 and says no record holds any of the words" do
      # UI-157 §3: The reply that lists the records a search finds
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["search", "renewl", "overdew", "--all"], found_none()) == {0, "No record holds renewl or overdew.\n"},
             "search renewl overdew --all finding no record ends 0, saying 'No record holds renewl or overdew.'"
    end

    test "for one word ends with status 0 and names the word alone" do
      # UI-157 §2: The reply that lists the records a search finds
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["search", "renewl"], found_none()) == {0, "No standing record holds renewl.\n"},
             "search renewl finding no record ends 0, saying 'No standing record holds renewl.'"
    end

    test "with one argument holding two words names each word, joined by 'or'" do
      # UI-157 §2: The reply that lists the records a search finds
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["search", "renewl overdew"], found_none()) == {0, "No standing record holds renewl or overdew.\n"},
             "search 'renewl overdew' finding no record ends 0, saying 'No standing record holds renewl or overdew.'"
    end

    test "names its words alone, no piece that holds no letter or digit" do
      for {all, who} <- [{[], "No standing record"}, {["--all"], "No record"}] do
        # UI-157 §2, §3: The reply that lists the records a search finds
        # BR-281 §4: A search finds by its words each record that holds any of them
        # IO-182 §0: Exit statuses and streams of recs-db
        assert CLI.run(["search", "renewl", "—", "overdew" | all], fake([], {200, []})) == {0, "#{who} holds renewl or overdew.\n"},
               "#{Enum.join(["search renewl — overdew" | all], " ")} finding no record ends 0, saying '#{who} holds renewl or overdew.'"
      end
    end

    test "for a word holding a byte that is not UTF-8 sends it and names it as given" do
      word = "x" <> <<0xE9>>

      # UI-157 §2: The reply that lists the records a search finds
      # BR-281: A search finds by its words each record that holds any of them
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["search", word], fake([{{:get, "/search?q=x%E9&nearest=true"}, {200, []}}])) == {0, "No standing record holds " <> word <> ".\n"},
             "search #{inspect(word)} asks the service for x%E9 and, finding no record, ends 0, saying no standing record holds the word as given"
    end

    test "under --json ends with status 0 and the value the service answered with, on one line" do
      # IO-215: recs-db's answer under --json
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["--json", "search", "renewl", "overdew"], found_none()) == {0, "[]\n"},
             "--json search renewl overdew finding no record ends 0, with [] on one line"
    end
  end

  describe "a search that finds records" do
    test "lists them in the order the service gave, each with the keys of the sections it found the words in, as the service gave them" do
      hits = [
        %{"id" => "EX-3", "title" => "Renew a loan", "kind" => "UC", "status" => "Accepted", "score" => 2.0, "sections" => ["1", "2", "3a"]},
        %{"id" => "EX-36", "title" => "Loan", "kind" => "UL", "status" => "Accepted", "score" => 1.0, "sections" => []}
      ]

      # UI-157: The reply that lists the records a search finds
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["search", "loan"], fake([{{:get, "/search?q=loan&nearest=true"}, {200, hits}}])) ==
               {0, "EX-3: Renew a loan (at 1, 2, 3a)\nEX-36: Loan\n"},
             "search loan lists 'EX-3: Renew a loan (at 1, 2, 3a)' then 'EX-36: Loan', in the service's order, and ends 0"
    end
  end

  describe "a search the service also answers by meaning" do
    @near_renew %{"id" => "EX-3", "title" => "Renew a loan", "kind" => "UC", "similarity" => 0.7}
    @near_twice %{"id" => "EX-12", "title" => "A loan renews twice", "kind" => "BR", "similarity" => 0.6}
    @found_loan %{"id" => "EX-36", "title" => "Loan", "kind" => "UL", "status" => "Accepted", "score" => 1.0, "sections" => []}

    defp searched(args, answer), do: CLI.run(["search" | args], fake([], {200, Map.merge(%{"found" => [], "nearest" => [], "without_vector" => 0, "standing" => 272}, answer)}))

    test "lists those found by their words, then, under a line of their own, those nearest in meaning, in the service's order" do
      found = [%{"id" => "EX-5", "title" => "Return a book", "sections" => ["1", "3a"]}, @found_loan]

      # UI-157: The reply that lists the records a search finds
      # IO-182 §0: Exit statuses and streams of recs-db
      assert searched(["loan"], %{"found" => found, "nearest" => [@near_renew, @near_twice]}) ==
               {0, "EX-5: Return a book (at 1, 3a)\nEX-36: Loan\n\nNearest in meaning, though they may not bear on the search:\nEX-3: Renew a loan\nEX-12: A loan renews twice\n"}
    end

    test "lists those nearest in meaning after saying that no record holds a word" do
      for {all, who} <- [{[], "No standing record"}, {["--all"], "No record"}] do
        # UI-157 §2, §3, §4: The reply that lists the records a search finds
        assert searched(["renewl", "overdew" | all], %{"nearest" => [@near_renew, @near_twice]}) ==
                 {0, "#{who} holds renewl or overdew.\n\nNearest in meaning, though they may not bear on the search:\nEX-3: Renew a loan\nEX-12: A loan renews twice\n"}
      end
    end

    test "leaves out the line above those nearest in meaning, and the empty line, where none is given" do
      # UI-157 §5: The reply that lists the records a search finds
      assert searched(["loan"], %{"found" => [@found_loan]}) == {0, "EX-36: Loan\n"}
      # UI-157 §5: The reply that lists the records a search finds
      assert CLI.run(["search", "loan", "--as-of", "2026-12-26T14:19:29Z"], fake([], {200, %{"found" => [@found_loan], "nearest" => []}})) == {0, "EX-36: Loan\n"},
             "nor does it say how many cannot be compared where the service compared none"
    end

    test "ends with how many standing records cannot be compared by meaning yet" do
      # UI-157 §5, §6: The reply that lists the records a search finds
      assert searched(["loan"], %{"found" => [@found_loan], "without_vector" => 272}) ==
               {0, "EX-36: Loan\n\n272 of 272 standing records cannot be compared by meaning yet: search again later.\n"}

      # UI-157 §2, §4, §6: The reply that lists the records a search finds
      assert searched(["prolong"], %{"nearest" => [@near_twice], "without_vector" => 3}) ==
               {0, "No standing record holds prolong.\n\nNearest in meaning, though they may not bear on the search:\nEX-12: A loan renews twice\n\n" <>
                 "3 of 272 standing records cannot be compared by meaning yet: search again later.\n"}
    end

    test "under --json gives the value the service answered with, on one line" do
      answer = %{"found" => [], "nearest" => [@near_renew], "without_vector" => 0, "standing" => 1}
      {0, line} = CLI.run(["--json", "search", "prolong"], fake([], {200, answer}))
      # IO-215: recs-db's answer under --json
      assert String.ends_with?(line, "}\n") and JSON.decode!(line) == answer
    end
  end

  describe "a search whose arguments hold no word" do
    test "ends with status 2, saying search needs a word, then the list, without asking the service" do
      for words <- [[""], ["  "], ["", " "], ["  ", ""], ["—", "!!"], ["— !!", "--all"]], flags <- [[], ["--json"]] do
        said = Enum.join(flags ++ ["search" | Enum.map(words, &inspect/1)], " ")

        # UI-183 §4: The reply recs-db gives when it is called wrongly
        # BR-281: A search finds by its words each record that holds any of them
        # IO-182 §2: Exit statuses and streams of recs-db
        assert CLI.run(flags ++ ["search" | words], fake([], {200, []})) == {2, "search needs a word.\n" <> CLI.usage()},
               "#{said} ends 2 with 'search needs a word.', then the list"
        # UI-183: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        refute_received {:request, _, _, _}, "#{said} sends no request to the service"
      end
    end

    test "a byte that is not UTF-8 alone, ends with status 2, saying search needs a word, then the list, without asking the service" do
      # UI-183 §4: The reply recs-db gives when it is called wrongly
      # BR-281: A search finds by its words each record that holds any of them
      # IO-182 §2: Exit statuses and streams of recs-db
      assert CLI.run(["search", <<0xE9>>], fake([], {200, []})) == {2, "search needs a word.\n" <> CLI.usage()},
             "search <<0xE9>> ends 2 with 'search needs a word.', then the list"
      # UI-183: The reply recs-db gives when it is called wrongly
      # IO-182 §2: Exit statuses and streams of recs-db
      refute_received {:request, _, _, _}, "search <<0xE9>> sends no request to the service"
    end

    test "given options alone, ends with status 2, saying search was given the wrong arguments, then the list, without asking the service" do
      for flags <- [[], ["--json"]] do
        said = Enum.join(flags ++ ["search", "--all"], " ")

        # UI-183 §3: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        assert CLI.run(flags ++ ["search", "--all"], fake([], {200, []})) == {2, "search was given the wrong arguments.\n" <> CLI.usage()},
               "#{said} ends 2 with 'search was given the wrong arguments.', then the list"
        # UI-183: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        refute_received {:request, _, _, _}, "#{said} sends no request to the service"
      end
    end
  end

  describe "a search for a word of any script" do
    test "is sent to the service" do
      for {word, path} <- [{"é", "/search?q=%C3%A9&nearest=true"}, {"٣", "/search?q=%D9%A3&nearest=true"}] do
        # BR-281: A search finds by its words each record that holds any of them
        # IO-215: recs-db's answer under --json
        # IO-182 §0: Exit statuses and streams of recs-db
        assert CLI.run(["--json", "search", word], fake([], {200, []})) == {0, "[]\n"}, "--json search #{word} ends 0 with the service's answer"
        # BR-281: A search finds by its words each record that holds any of them
        assert_received {:request, :get, ^path, nil}, "search #{word} asks the service for #{path}"
      end
    end
  end

  describe "show and cites of a record the service holds" do
    @renews_twice @term
                  |> put_in(["record"], %{
                    "id" => "EX-12",
                    "kind" => "BR",
                    "title" => "A loan renews twice",
                    "recorded_at" => "2026-12-03T09:58:00.000000001Z",
                    "text" =>
                      "Rule: A [[EX-36][loan]] renews twice; how long it lasts is as [[EX-11]] gives.\n\n1. The one where a [[EX-19][borrower]] renews a loan a second time\nGiven Ola renewed the loan of Dune once\nWhen Ola renews it again\nThen the library moves its due date\n"
                  })
                  |> Map.put("history", [
                    %{"status" => "Proposed", "at" => "2026-12-03T09:58:00.000000001Z", "reason" => nil},
                    %{"status" => "Accepted", "at" => "2026-12-03T09:58:01.204117350Z", "reason" => nil}
                  ])
                  |> Map.put("supersedes", [%{"id" => "EX-1", "title" => "A loan lasts 14 days and renews twice"}])
                  |> Map.put("sections", [
                    %{"kind" => "Example", "key" => "1", "stakeholder" => nil,
                      "text" => "The one where a [[EX-19][borrower]] renews a loan a second time\nGiven Ola renewed the loan of Dune once\nWhen Ola renews it again\nThen the library moves its due date"}
                  ])
                  |> Map.put("cites", [
                    %{"from" => "1", "rel" => "USES", "to" => "EX-19", "title" => "Borrower", "sections" => [], "status" => "Accepted"},
                    %{"from" => nil, "rel" => "CITES", "to" => "EX-11", "title" => "A loan lasts 14 days", "sections" => [], "status" => "Accepted"},
                    %{"from" => nil, "rel" => "USES", "to" => "EX-36", "title" => "Loan", "sections" => [], "status" => "Accepted"}
                  ])

    @renew_a_loan @term
                  |> put_in(["record"], %{
                    "id" => "EX-13",
                    "kind" => "UC",
                    "title" => "Renew a loan",
                    "actor" => "Borrower",
                    "level" => "User goal",
                    "scope" => "The library",
                    "recorded_at" => "2026-12-03T09:58:00.000000001Z",
                    "text" =>
                      "** Primary actor\nBorrower\n\n** Scope\nThe library\n\n** Level\nUser goal\n\n** Stakeholders and interests\n- i1. Borrower – wants to keep a book they are still reading.\n\n** Main success scenario\n1. The borrower [[EX-52][finds the loan]].\n2. The library moves the [[EX-20][due date]] of the [[EX-36][loan]], as [[EX-12 §1]] gives.\n\n** Extensions\n2a. The [[EX-36][loan]] is reserved:\n    2a1. The library refuses the renewal; the use case fails.\n"
                  })
                  |> Map.put("history", [
                    %{"status" => "Proposed", "at" => "2026-12-03T09:58:00.000000001Z", "reason" => nil},
                    %{"status" => "Accepted", "at" => "2026-12-03T09:58:01.204117350Z", "reason" => nil}
                  ])
                  |> Map.put("supersedes", [%{"id" => "EX-3", "title" => "Renew a loan"}])
                  |> Map.put("proposals", [%{"id" => "EXP-9", "title" => "Renew loans for a fixed period", "rel" => "PROPOSES", "status" => "Accepted"}])
                  |> Map.put("sections", [
                    %{"kind" => "Interest", "key" => "i1", "stakeholder" => "Borrower", "text" => "wants to keep a book they are still reading."},
                    %{"kind" => "Step", "key" => "1", "stakeholder" => nil, "text" => "The borrower [[EX-52][finds the loan]]."},
                    %{"kind" => "Step", "key" => "2", "stakeholder" => nil, "text" => "The library moves the [[EX-20][due date]] of the [[EX-36][loan]], as [[EX-12 §1]] gives."},
                    %{"kind" => "Extension", "key" => "2a", "stakeholder" => nil, "text" => "The [[EX-36][loan]] is reserved"},
                    %{"kind" => "Step", "key" => "2a1", "stakeholder" => nil, "text" => "The library refuses the renewal; the use case fails."}
                  ])
                  |> Map.put("cites", [
                    %{"from" => "1", "rel" => "CALLS", "to" => "EX-52", "title" => "Find a loan", "sections" => [], "status" => "Accepted"},
                    %{"from" => "2", "rel" => "CITES", "to" => "EX-12", "title" => "A loan renews twice", "sections" => ["1"], "status" => "Accepted"},
                    %{"from" => "2", "rel" => "USES", "to" => "EX-20", "title" => "Due date", "sections" => [], "status" => "Superseded"},
                    %{"from" => "2", "rel" => "USES", "to" => "EX-36", "title" => "Loan", "sections" => [], "status" => "Accepted"},
                    %{"from" => "2a", "rel" => "USES", "to" => "EX-36", "title" => "Loan", "sections" => [], "status" => "Accepted"},
                    %{"from" => nil, "rel" => "USES", "to" => "EX-36", "title" => "Loan", "sections" => [], "status" => "Accepted"}
                  ])

    @backups_retired @term
                     |> put_in(["record"], %{
                       "id" => "EX-9",
                       "kind" => "ADR",
                       "title" => "Back up the loans every night",
                       "recorded_at" => "2026-12-01T09:00:00.000000001Z",
                       "text" => "** Context\nThe loans are kept in one store.\n** Decision\nWe will back up the loans every night.\n** Consequences\nA lost store loses at most a day of loans.\n"
                     })
                     |> Map.put("status", "Retired")
                     |> Map.put("history", [
                       %{"status" => "Proposed", "at" => "2026-12-01T09:00:00.000000001Z", "reason" => nil},
                       %{"status" => "Accepted", "at" => "2026-12-01T09:00:01.000000001Z", "reason" => nil},
                       %{"status" => "Retired", "at" => "2026-12-03T09:58:01.204117350Z", "reason" => "Nightly backups are no longer promised."}
                     ])
                     |> Map.put("proposals", [%{"id" => "EXP-8", "title" => "Stop promising nightly backups", "rel" => "RETIRES", "status" => "Accepted"}])
                     |> Map.put("sections", [
                       %{"kind" => "Section", "key" => "Context", "stakeholder" => nil, "text" => "The loans are kept in one store."},
                       %{"kind" => "Section", "key" => "Decision", "stakeholder" => nil, "text" => "We will back up the loans every night."},
                       %{"kind" => "Section", "key" => "Consequences", "stakeholder" => nil, "text" => "A lost store loses at most a day of loans."}
                     ])

    @lending_superseded @term
                        |> put_in(["record"], %{
                          "id" => "F-1",
                          "kind" => "F",
                          "title" => "Lend a book",
                          "recorded_at" => "2026-11-28T05:31:12.896550442Z",
                          "text" => "1. The library shall lend each book.\n2. The library shall renew a loan once.\n10. The library shall fine a late book.\n"
                        })
                        |> Map.put("status", "Superseded")
                        |> Map.put("history", [
                          %{"status" => "Proposed", "at" => "2026-11-28T05:31:12.896550442Z", "reason" => nil},
                          %{"status" => "Accepted", "at" => "2026-11-28T05:31:13.000000001Z", "reason" => nil},
                          %{"status" => "Superseded", "at" => "2026-12-03T09:58:01.204117350Z", "reason" => nil}
                        ])
                        |> Map.put("sections", [
                          %{"kind" => "Requirement", "key" => "1", "stakeholder" => nil, "text" => "The library shall lend each book."},
                          %{"kind" => "Requirement", "key" => "2", "stakeholder" => nil, "text" => "The library shall renew a loan once."},
                          %{"kind" => "Requirement", "key" => "10", "stakeholder" => nil, "text" => "The library shall fine a late book."}
                        ])

    @pub_sub_to_retire @term
                       |> put_in(["record"], %{
                         "id" => "EX-4",
                         "kind" => "ADR",
                         "title" => "Use pub/sub for overdue notices",
                         "recorded_at" => "2026-11-28T05:31:12.896550442Z",
                         "text" => "** Context\nOverdue notices go to several services.\n** Decision\nWe will send overdue notices over pub/sub.\n** Consequences\nEach service that sends a notice subscribes to one topic.\n"
                       })
                       |> Map.put("proposals", [%{"id" => "EXP-11", "title" => "Stop sending overdue notices over pub/sub", "rel" => "RETIRES", "status" => nil}])
                       |> Map.put("sections", [
                         %{"kind" => "Section", "key" => "Context", "stakeholder" => nil, "text" => "Overdue notices go to several services."},
                         %{"kind" => "Section", "key" => "Decision", "stakeholder" => nil, "text" => "We will send overdue notices over pub/sub."},
                         %{"kind" => "Section", "key" => "Consequences", "stakeholder" => nil, "text" => "Each service that sends a notice subscribes to one topic."}
                       ])

    test "show gives the record name, its status, what it supersedes, its text, each edge written as cited shown with the citation of the record it names as its description, then each section and each edge" do
      # UI-185: The reply that shows a record
      # IO-225: An edge in a record's text
      # SG-42: A record name in a reply recs-db gives
      assert CLI.run(["show", "EX-12"], fake([{{:get, "/records/EX-12?led_to_by=true"}, {200, @renews_twice}}])) ==
               {0,
                """
                EX-12: A loan renews twice
                Accepted since 2026-12-03T09:58:01.204117350Z
                Supersedes EX-1: A loan lasts 14 days and renews twice

                Rule: A [[EX-36][loan]] renews twice; how long it lasts is as [[EX-11][EX-11: A loan lasts 14 days]] gives.

                1. The one where a [[EX-19][borrower]] renews a loan a second time
                Given Ola renewed the loan of Dune once
                When Ola renews it again
                Then the library moves its due date

                Example 1: The one where a [[EX-19][borrower]] renews a loan a second time
                Given Ola renewed the loan of Dune once
                When Ola renews it again
                Then the library moves its due date

                1 uses EX-19: Borrower
                cites EX-11: A loan lasts 14 days
                uses EX-36: Loan
                """},
             "show EX-12 gives its name, 'Accepted since', 'Supersedes EX-1', its text with [[EX-11]], an edge written as cited, shown with the citation of the record it names as its description, and [[EX-36][loan]] as it is, 'Example 1: ...', then each edge, one blank line between each part"
    end

    defp led_to_by(record, leading, status \\ "Accepted") do
      shown = Map.merge(@renews_twice, %{"record" => Map.merge(@renews_twice["record"], record), "status" => status, "led_to_by" => leading})
      {0, out} = CLI.run(["show", "EX-12"], fake([], {200, shown}))
      out |> String.split("\n\n") |> List.last()
    end

    test "show ends with the use cases nearest to the record, and how many others lead to it" do
      renew = %{"id" => "EX-3", "title" => "Renew a loan", "edges" => 1}
      return = %{"id" => "EX-5", "title" => "Return a book", "edges" => 1}
      further = for n <- 1..4, do: %{"id" => "EX-7#{n}", "title" => "Another", "edges" => 1 + n}

      for {leading, said} <- [
            {[renew], "Led to by EX-3: Renew a loan\n"},
            {[renew, return], "Led to by EX-3: Renew a loan, EX-5: Return a book\n"},
            {[renew, return | further], "Led to by EX-3: Renew a loan, EX-5: Return a book and 4 more\n"},
            {[], "No use case leads to it.\n"}
          ] do
        # UI-185 §6, §7: The reply that shows a record
        # SG-42: A record name in a reply recs-db gives
        assert led_to_by(%{}, leading) == said, "of #{length(leading)} use cases show ends #{inspect(said)}, after an empty line"
      end
    end

    test "show leaves that line out of a UL term, a bounded context, a record that did not stand, and a use case of a user's goal no other leads to" do
      renew = %{"id" => "EX-3", "title" => "Renew a loan", "edges" => 1}

      for {record, leading, status} <- [
            {%{"kind" => "UL"}, [renew], "Accepted"},
            {%{"kind" => "BC"}, [renew], "Accepted"},
            {%{}, [], "Superseded"},
            {%{}, [], "Proposed"},
            {%{"kind" => "UC", "level" => "User goal"}, [], "Accepted"},
            {%{"kind" => "UC", "level" => "Summary"}, [], "Accepted"}
          ] do
        # UI-185 §8: The reply that shows a record
        refute led_to_by(record, leading, status) =~ ~r/Led to by|No use case leads/, "show of #{inspect(record)}, #{status}, has no such line"
      end

      # UI-185 §7, §8: The reply that shows a record
      assert {led_to_by(%{"kind" => "UC", "level" => "Subfunction"}, []), led_to_by(%{"kind" => "UC", "level" => "User goal"}, [renew])} ==
               {"No use case leads to it.\n", "Led to by EX-3: Renew a loan\n"},
             "a subfunction no use case leads to, and a user's goal one leads to, have it"
    end

    test "show gives each field as '[name of the field]: [value]', the proposal that proposes the record by identifier and title, and an interest with its stakeholder" do
      # UI-185: The reply that shows a record
      # IO-225: An edge in a record's text
      # SG-34: A proposal named in a reply
      assert CLI.run(["show", "EX-13"], fake([{{:get, "/records/EX-13?led_to_by=true"}, {200, @renew_a_loan}}])) ==
               {0,
                """
                EX-13: Renew a loan
                Accepted since 2026-12-03T09:58:01.204117350Z
                actor: Borrower
                level: User goal
                scope: The library
                Supersedes EX-3: Renew a loan
                Proposed by EXP-9: Renew loans for a fixed period

                ** Primary actor
                Borrower

                ** Scope
                The library

                ** Level
                User goal

                ** Stakeholders and interests
                - i1. Borrower – wants to keep a book they are still reading.

                ** Main success scenario
                1. The borrower [[EX-52][finds the loan]].
                2. The library moves the [[EX-20][due date]] of the [[EX-36][loan]], as [[EX-12 §1][EX-12 §1: A loan renews twice]] gives.

                ** Extensions
                2a. The [[EX-36][loan]] is reserved:
                    2a1. The library refuses the renewal; the use case fails.

                Interest i1 (Borrower): wants to keep a book they are still reading.
                Step 1: The borrower [[EX-52][finds the loan]].
                Step 2: The library moves the [[EX-20][due date]] of the [[EX-36][loan]], as [[EX-12 §1][EX-12 §1: A loan renews twice]] gives.
                Extension 2a: The [[EX-36][loan]] is reserved
                Step 2a1: The library refuses the renewal; the use case fails.

                1 calls EX-52: Find a loan
                2 cites EX-12 §1: A loan renews twice
                2 uses EX-20: Due date (Superseded)
                2 uses EX-36: Loan
                2a uses EX-36: Loan
                uses EX-36: Loan
                """},
             "show EX-13 gives each field, 'Proposed by EXP-9: Renew loans for a fixed period' with no status, 'Interest i1 (Borrower): ...', each step, 'Extension 2a: The [[EX-36][loan]] is reserved', then each edge"
    end

    test "show of a retired record gives the reason without the line end that ends it" do
      retired = put_in(@backups_retired, ["history", Access.at(2), "reason"], "Nightly backups are no longer promised,\nand none is made.\n")
      {0, out} = CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9?led_to_by=true"}, {200, retired}}]))

      # UI-185 §2: The reply that shows a record
      assert out =~ "Retired since 2026-12-03T09:58:01.204117350Z: Nightly backups are no longer promised,\nand none is made.\n\n** Context\n",
             "one empty line, the one before the text, follows the reason: #{inspect(out)}"
    end

    test "show of a retired record says the reason it was retired on its status line" do
      # UI-185 §2: The reply that shows a record
      assert CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9?led_to_by=true"}, {200, @backups_retired}}])) ==
               {0,
                """
                EX-9: Back up the loans every night
                Retired since 2026-12-03T09:58:01.204117350Z: Nightly backups are no longer promised.

                ** Context
                The loans are kept in one store.
                ** Decision
                We will back up the loans every night.
                ** Consequences
                A lost store loses at most a day of loans.

                Section Context: The loans are kept in one store.
                Section Decision: We will back up the loans every night.
                Section Consequences: A lost store loses at most a day of loans.
                """},
             "show EX-9 says 'Retired since 2026-12-03T09:58:01.204117350Z: Nightly backups are no longer promised.', then its text and its three sections"

      # UI-185 §3: The reply that shows a record
      # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
      refute elem(CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9?led_to_by=true"}, {200, @backups_retired}}])), 1) =~ "Would be retired by",
             "show EX-9 gives no 'Would be retired by' line for the accepted EXP-8 that retired it"
    end

    test "show of a superseded F record gives a line 'Requirement [key]: [text of the section]' for each of its Requirement sections, in the record's order" do
      # UI-185: The reply that shows a record
      assert CLI.run(["show", "F-1"], fake([{{:get, "/records/F-1?led_to_by=true"}, {200, @lending_superseded}}])) ==
               {0,
                """
                F-1: Lend a book
                Superseded since 2026-12-03T09:58:01.204117350Z

                1. The library shall lend each book.
                2. The library shall renew a loan once.
                10. The library shall fine a late book.

                Requirement 1: The library shall lend each book.
                Requirement 2: The library shall renew a loan once.
                Requirement 10: The library shall fine a late book.
                """},
             "show F-1 gives its status, its text, then a line for each of its three Requirement sections, in the record's order"
    end

    test "show of a record an open proposal would retire names the proposal, then (Open)" do
      # UI-185 §3: The reply that shows a record
      # SG-34: A proposal named in a reply
      assert CLI.run(["show", "EX-4"], fake([{{:get, "/records/EX-4?led_to_by=true"}, {200, @pub_sub_to_retire}}])) ==
               {0,
                """
                EX-4: Use pub/sub for overdue notices
                Accepted since 2026-11-28T05:31:13.000000001Z
                Would be retired by EXP-11: Stop sending overdue notices over pub/sub (Open)

                ** Context
                Overdue notices go to several services.
                ** Decision
                We will send overdue notices over pub/sub.
                ** Consequences
                Each service that sends a notice subscribes to one topic.

                Section Context: Overdue notices go to several services.
                Section Decision: We will send overdue notices over pub/sub.
                Section Consequences: Each service that sends a notice subscribes to one topic.
                """},
             "show EX-4 says 'Would be retired by EXP-11: Stop sending overdue notices over pub/sub (Open)', then its text and its three sections"
    end

    test "show gives a record's text without the line feeds and carriage returns that end it, a space before them kept" do
      for {ending, kept} <- [{"\r\n", ""}, {"\n\n\r\n", ""}, {" \n", " "}] do
        ended = update_in(@backups_retired, ["record", "text"], &(String.trim_trailing(&1, "\n") <> ending))

        # UI-185: The reply that shows a record
        # IO-182 §0: Exit statuses and streams of recs-db
        assert CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9?led_to_by=true"}, {200, ended}}])) ==
                 {0,
                  """
                  EX-9: Back up the loans every night
                  Retired since 2026-12-03T09:58:01.204117350Z: Nightly backups are no longer promised.

                  ** Context
                  The loans are kept in one store.
                  ** Decision
                  We will back up the loans every night.
                  ** Consequences
                  A lost store loses at most a day of loans.#{kept}

                  Section Context: The loans are kept in one store.
                  Section Decision: We will back up the loans every night.
                  Section Consequences: A lost store loses at most a day of loans.
                  """},
               "show EX-9 of a text ending #{inspect(ending)} gives its text ending 'loans.#{kept}', then a blank line and its three sections, and ends 0"
      end
    end

    @renews_twice_reply """
    EX-12: A loan renews twice
    Accepted since 2026-12-03T09:58:01.204117350Z
    Supersedes EX-1: A loan lasts 14 days and renews twice

    Rule: A [[EX-36][loan]] renews twice; how long it lasts is as [[EX-11][EX-11: A loan lasts 14 days]] gives.

    1. The one where a [[EX-19][borrower]] renews a loan a second time
    Given Ola renewed the loan of Dune once
    When Ola renews it again
    Then the library moves its due date

    Example 1: The one where a [[EX-19][borrower]] renews a loan a second time
    Given Ola renewed the loan of Dune once
    When Ola renews it again
    Then the library moves its due date

    1 uses EX-19: Borrower
    cites EX-11: A loan lasts 14 days
    uses EX-36: Loan
    """

    @renews_twice_renumbered put_in(@renews_twice, ["record", "former_id"], "EX-20261201-k3v9")

    test "show gives no line for the identifier a record held before it was renumbered" do
      # UI-185: The reply that shows a record
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["show", "EX-12"], fake([{{:get, "/records/EX-12?led_to_by=true"}, {200, @renews_twice_renumbered}}])) == {0, @renews_twice_reply},
             "show EX-12, its record holding former_id EX-20261201-k3v9, gives no 'former_id:' line, its other lines as before, and ends 0"
    end

    test "show of the identifier a record held before it was renumbered opens with the line that says so, then the same reply" do
      shown = Map.put(@renews_twice_renumbered, "renumbered_from", "EX-20261201-k3v9")

      # UI-185 §5: The reply that shows a record
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["show", "EX-20261201-k3v9"], fake([{{:get, "/records/EX-20261201-k3v9?led_to_by=true"}, {200, shown}}])) ==
               {0, "EX-20261201-k3v9 was renumbered EX-12: A loan renews twice.\n" <> @renews_twice_reply},
             "show EX-20261201-k3v9 opens 'EX-20261201-k3v9 was renumbered EX-12: A loan renews twice.', then gives the reply of show EX-12 with no 'former_id:' line, and ends 0"
    end

    test "cites lists each edge by the section that holds it, its name in lower case, what it names and the sections it means, and the status of what does not stand" do
      # UI-177: The reply that lists a record's edges
      # SG-42: A record name in a reply recs-db gives
      assert CLI.run(["cites", "EX-13"], fake([{{:get, "/records/EX-13"}, {200, @renew_a_loan}}, {{:get, "/records/EX-13/cites"}, {200, @renew_a_loan["cites"]}}])) ==
               {0, "1 calls EX-52: Find a loan\n2 cites EX-12 §1: A loan renews twice\n2 uses EX-20: Due date (Superseded)\n2 uses EX-36: Loan\n2a uses EX-36: Loan\nuses EX-36: Loan\n"},
             "cites EX-13 lists '1 calls EX-52: Find a loan', '2 cites EX-12 §1: A loan renews twice', '2 uses EX-20: Due date (Superseded)', '2 uses EX-36: Loan', '2a uses EX-36: Loan' and 'uses EX-36: Loan'"
    end

    defp due_date_at(status), do: Enum.map(@renew_a_loan["cites"], &if(&1["to"] == "EX-20", do: %{&1 | "status" => status}, else: &1))

    test "cites marks with its status what an edge names that does not stand, and leaves what stands unmarked" do
      for {status, mark} <- [{"Superseded", " (Superseded)"}, {"Retired", " (Retired)"}, {"Proposed", " (Proposed)"}, {"Abandoned", " (Abandoned)"}, {"Accepted", ""}] do
        # UI-177: The reply that lists a record's edges
        assert CLI.run(["cites", "EX-13"], fake([{{:get, "/records/EX-13"}, {200, @renew_a_loan}}, {{:get, "/records/EX-13/cites"}, {200, due_date_at(status)}}])) ==
                 {0, "1 calls EX-52: Find a loan\n2 cites EX-12 §1: A loan renews twice\n2 uses EX-20: Due date#{mark}\n2 uses EX-36: Loan\n2a uses EX-36: Loan\nuses EX-36: Loan\n"},
               "cites EX-13, its edge to EX-20 naming a record that is #{status}, lists '2 uses EX-20: Due date#{mark}', and each other line unmarked"
      end
    end
  end

  describe "cited-by and uses of a record the service holds" do
    test "cited-by and uses with --all mark with its status each record with an edge that does not stand, and leave one that stands unmarked" do
      rows =
        for {id, title, section, sections, status} <- [
              {"EX-1", "A loan lasts 14 days and renews twice", "1", [], "Superseded"},
              {"EX-3", "Renew a loan", "2", ["1"], "Accepted"},
              {"EX-9", "Back up the loans every night", nil, [], "Retired"},
              {"EX-13", "Renew a loan", "2", ["1"], "Proposed"},
              {"EX-46", "Loan", nil, [], "Abandoned"},
              {"EX-53", "The loan screen", nil, [], "Accepted"}
            ],
            do: %{"from" => id, "title" => title, "section" => section, "sections" => sections, "rel" => "USES", "status" => status}

      for read <- ["cited-by", "uses"] do
        # UI-148: The reply that lists the records with an edge to a record
        assert CLI.run([read, "EX-36", "--all"], fake([{{:get, "/records/EX-36"}, {200, @loan}}, {{:get, "/records/EX-36/#{read}?all=true"}, {200, rows}}])) ==
                 {0, "EX-1: A loan lasts 14 days and renews twice, at 1 (Superseded)\nEX-3: Renew a loan, at 2, cites §1\nEX-9: Back up the loans every night (Retired)\n" <>
                       "EX-13: Renew a loan, at 2, cites §1 (Proposed)\nEX-46: Loan (Abandoned)\nEX-53: The loan screen\n"},
               "#{read} EX-36 --all marks EX-1 (Superseded), EX-9 (Retired), EX-13 (Proposed) and EX-46 (Abandoned), each at the end of its line, and neither EX-3 nor EX-53"
      end
    end
  end

  describe "a call of no command's form" do
    test "given an option recs-db does not read, ends 2 with the sentence naming the option, then the list, sending no request" do
      calls = [
        {["--frob", "proposals"], "--frob"},
        {["show", "EX-5", "--frob"], "--frob"},
        {["--frob=3", "show", "EX-5"], "--frob"},
        {["-x"], "-x"},
        {["proposals", "--no-service"], "--no-service"},
        {["search", "loan", "--no-limit", "3"], "--no-limit"}
      ]

      for {args, option} <- calls, flags <- [[], ["--json"]] do
        said = Enum.join(flags ++ args, " ")

        # UI-183 §1: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        assert CLI.run(flags ++ args, fake([], {200, []})) == {2, "#{option} is no option recs-db reads.\n" <> CLI.usage()},
               "#{said} ends 2 with '#{option} is no option recs-db reads.', then the list"
        # UI-183: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        refute_received {:request, _, _, _}, "#{said} sends no request to the service"
      end
    end

    test "naming a command recs-db does not read, or lacking an argument, or given one the command does not take, or run with no command, ends 2 with the sentence saying so, then the list, sending no request" do
      calls = [
        {["frob"], "frob is no command recs-db reads.\n"},
        {["reject", "UL-20261015-jvrn"], "reject is no command recs-db reads.\n"},
        {["supersede", copy("move-proposal")], "supersede is no command recs-db reads.\n"},
        {["supersede", copy("move-proposal"), "--dry-run"], "supersede is no command recs-db reads.\n"},
        {["show"], "show was given the wrong arguments.\n"},
        {["show", "EX-4", "EX-5"], "show was given the wrong arguments.\n"},
        {["proposals", "TRF-14"], "proposals was given the wrong arguments.\n"},
        {["check"], "check is no command recs-db reads.\n"},
        {["check", "frob"], "check frob is no command recs-db reads.\n"},
        {["check", "frob", "EX-4"], "check frob is no command recs-db reads.\n"},
        {["check form"], "check form is no command recs-db reads.\n"},
        {["check", "form"], "check form was given the wrong arguments.\n"},
        {["check", "copy", "records/store"], "check copy was given the wrong arguments.\n"},
        {["check", "copy", "--as-of", "2026-12-03"], "check copy was given the wrong arguments.\n"},
        {["retire", "ADR-4"], "retire was given the wrong arguments.\n"},
        {["retire", "ADR-4", "--reason", "No longer holds."], "retire was given the wrong arguments.\n"},
        {["retire", "ADR-4", "--title", "Stop serving over HTTP"], "retire was given the wrong arguments.\n"},
        {["since"], "since was given the wrong arguments.\n"},
        {["search"], "search was given the wrong arguments.\n"},
        {["search", "loan", "--limit", "x"], "search was given the wrong arguments.\n"},
        {["show", "EX-5", "--as-of"], "show was given the wrong arguments.\n"},
        {["proposals", "--service"], "proposals was given the wrong arguments.\n"},
        {["proposals", "--", "--service", "http://127.0.0.1:1"], "proposals was given the wrong arguments.\n"},
        {["--", "--frob"], "--frob is no command recs-db reads.\n"},
        {[], ""}
      ]

      for {args, sentence} <- calls, flags <- [[], ["--json"]] do
        said = Enum.join(["recs-db" | flags ++ Enum.map(args, &inspect/1)], " ")

        # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
        # UI-183 §2, §3, §7: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        assert CLI.run(flags ++ args, fake([], {200, []})) == {2, sentence <> CLI.usage()},
               "#{said} ends 2 with #{inspect(sentence)}, then the list"
        # UI-183: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        refute_received {:request, _, _, _}, "#{said} sends no request to the service"
      end
    end
  end

  describe "a proposal the service makes" do
    @retired %{"version" => "V", "proposal" => "TRF-15", "title" => "Stop serving over HTTP", "ids" => %{}}
    @retire ["retire", "ADR-4", "--reason", "No longer holds.", "--title", "Stop serving over HTTP"]

    test "propose ends 0 with the one line naming the proposal and its version, and writes the identifiers into the file" do
      path = copy("define-a-quote")

      # UC-314 §2: Send a proposal
      # UI-123: The reply recs-db gives when a proposal is made
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {200, @made}}])) == {0, "TRF-7: Define a quote proposed at V\n"},
             "propose ends 0 with the one line 'TRF-7: Define a quote proposed at V'"

      # BR-306 §1: recs-db writes the identifiers the service drew into the file
      assert File.read!(path) ==
               "#+TITLE: Define a quote\n#+SOURCE_RECORD: ?quote\n#+PROPOSAL: TRF-7\n\n* ?quote Quote\n:PROPERTIES:\n:KIND: UL\n:BELONGS_TO: EX-2\n:IDENTIFIER: UL-36\n:END:\nThe price offered for a set of line items, valid until its expiry date.\n\n* Retire EX-4 Use pub/sub for job notifications\nJob notifications are sent by email,\nand no broker carries them.\n",
             "recs-db writes #+PROPOSAL: TRF-7 under the source record's line and :IDENTIFIER: UL-36 into the edges of ?quote, and changes nothing else in the file"
    end

    test "propose of a file whose record supersedes another ends 0 with the one line naming the proposal and its version, and writes the identifiers into the file" do
      path = copy("move-proposal")

      # UC-314 §2: Send a proposal
      # UI-123: The reply recs-db gives when a proposal is made
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["propose", path], fake([@ex5, {{:post, "/changes"}, {200, @renew}}])) == {0, "TRF-8: Renew loans for a fixed period proposed at V\n"},
             "propose ends 0 with the one line 'TRF-8: Renew loans for a fixed period proposed at V'"

      # BR-306 §1: recs-db writes the identifiers the service drew into the file
      assert File.read!(path) ==
               "#+TITLE: Renew loans for a fixed period\n#+SOURCE_RECORD: ?renew\n#+PROPOSAL: TRF-8\n\n* ?renew Renew a loan\n:PROPERTIES:\n:KIND: UC\n:SUPERSEDES: EX-3\n:IDENTIFIER: UC-40\n:END:\n** Primary actor\nBorrower\n** Scope\nThe library\n** Level\nUser goal\n** Stakeholders and interests\n- i1. Borrower – wants to keep a book no one has reserved.\n** Main success scenario\n5. The library refuses a reserved book.\n\n* Move EX-5 Return a book\n:PROPERTIES:\n:CITES: EX-3 §4 from 2 to ?renew §5\n:END:\n",
             "recs-db writes #+PROPOSAL: TRF-8 under the source record's line and :IDENTIFIER: UC-40 into the edges of ?renew, and changes nothing else in the file"
    end

    test "retire ends 0 with the one line naming the proposal and its version" do
      # UC-314 §2: Send a proposal
      # UI-123: The reply recs-db gives when a proposal is made
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(@retire, fake([{{:post, "/changes"}, {200, @retired}}])) == {0, "TRF-15: Stop serving over HTTP proposed at V\n"},
             "retire ends 0 with the one line 'TRF-15: Stop serving over HTTP proposed at V'"
    end

    test "under --json, propose, of a file whose record supersedes another too, and retire each end 0 with the value the service answered with, on one line" do
      calls = [
        {["propose", copy("define-a-quote")], [@ex4], @made,
         ~s({"ids":{"?quote":"UL-36"},"proposal":"TRF-7","title":"Define a quote","version":"V"}\n)},
        {["propose", copy("move-proposal")], [@ex5], @renew,
         ~s({"ids":{"?renew":"UC-40"},"proposal":"TRF-8","title":"Renew loans for a fixed period","version":"V"}\n)},
        {@retire, [], @retired, ~s({"ids":{},"proposal":"TRF-15","title":"Stop serving over HTTP","version":"V"}\n)}
      ]

      for {args, routes, answer, line} <- calls do
        # UI-123: The reply recs-db gives when a proposal is made
        # IO-215: recs-db's answer under --json
        # IO-182 §0: Exit statuses and streams of recs-db
        assert CLI.run(["--json" | args], fake(routes ++ [{{:post, "/changes"}, {200, answer}}])) == {0, line},
               "--json #{hd(args)} ends 0 with #{String.trim(line)} alone"
      end
    end
  end

  describe "a dry run nothing refuses" do
    @dry %{"version" => "V", "dry_run" => true}

    defp dry_runs do
      [
        {"propose --dry-run", "define-a-quote", &["propose", &1, "--dry-run"], [@ex4]},
        {"propose --dry-run of a file whose record supersedes another", "move-proposal", &["propose", &1, "--dry-run"], [@ex5]},
        {"revise --dry-run", "revision-replace", &["revise", &1, "--dry-run"], [@ex4]},
        {"check form", "define-a-quote", &["check", "form", &1], [@ex4]}
      ]
    end

    test "propose and revise with --dry-run, and check form, each end 0 with the one line that the change would be applied, and leave the file as it was" do
      for {said, fixture, args, routes} <- dry_runs() do
        path = copy(fixture)

        # UC-314 §var 2: Send a proposal
        # UI-124: The reply recs-db gives to a dry run nothing refuses
        # IO-182 §0: Exit statuses and streams of recs-db
        assert CLI.run(args.(path), fake(routes ++ [{{:post, "/changes"}, {200, @dry}}])) == {0, "The change would be applied; nothing was written.\n"},
               "#{said} ends 0 with the one line 'The change would be applied; nothing was written.'"

        # UC-314 §var 2: Send a proposal
        # BR-306 §2: recs-db writes the identifiers the service drew into the file
        assert File.read!(path) == File.read!(Path.join("test/fixtures", fixture)), "#{said} leaves the file as it was"
      end
    end

    test "under --json, propose and revise with --dry-run, and check form, each end 0 with the value the service answered with, on one line" do
      for {said, fixture, args, routes} <- dry_runs() do
        # UI-124: The reply recs-db gives to a dry run nothing refuses
        # IO-215: recs-db's answer under --json
        # IO-182 §0: Exit statuses and streams of recs-db
        assert CLI.run(["--json" | args.(copy(fixture))], fake(routes ++ [{{:post, "/changes"}, {200, @dry}}])) == {0, ~s({"dry_run":true,"version":"V"}\n)},
               "--json #{said} ends 0 with {\"dry_run\":true,\"version\":\"V\"} alone"
      end
    end
  end

  describe "an option that takes no value" do
    test "turned off, as --no-json or --json=false, or given again and off the last time, is as one not given" do
      calls = [
        {"json", ["proposals"], "No open proposals.\n", "/proposals"},
        {"all", ["search", "loan"], "No standing record holds loan.\n", "/search?q=loan&nearest=true"},
        {"proposed", ["projection", "UC"], "No use case stands.\n", "/projections/UC"},
        {"proposed", ["projection", "UC", "--as-of", "2026-12-11"], "No use case stands.\n", "/projections/UC?as_of=2026-12-11"}
      ]

      for {name, args, reply, asked} <- calls,
          off <- [["--no-#{name}"], ["--#{name}=false"], ["--#{name}", "--no-#{name}"], ["--#{name}", "--#{name}=false"]],
          argv <- [args ++ off, off ++ args] do
        said = Enum.join(argv, " ")

        # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
        # IO-182 §0: Exit statuses and streams of recs-db
        assert CLI.run(argv, fake([], {200, []})) == {0, reply}, "#{said} ends 0 with #{inspect(reply)}"
        # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
        assert_received {:request, :get, ^asked, nil}, "#{said} asks the service for #{asked}"
      end
    end

    test "--dry-run turned off, sends the proposal, and writes the identifiers into the file" do
      for off <- [["--no-dry-run"], ["--dry-run=false"], ["--dry-run", "--no-dry-run"]] do
        path = copy("define-a-quote")
        said = Enum.join(["propose" | off], " ")

        # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
        # UI-123: The reply recs-db gives when a proposal is made
        assert CLI.run(["propose", path | off], fake([@ex4, {{:post, "/changes"}, {200, @made}}])) == {0, "TRF-7: Define a quote proposed at V\n"},
               "#{said} ends 0 with the one line 'TRF-7: Define a quote proposed at V'"

        assert_received {:request, :post, "/changes", body}
        # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
        assert body["dry_run"] == false, "#{said} sends the proposal, and no dry run"
        # BR-306 §1: recs-db writes the identifiers the service drew into the file
        assert File.read!(path) =~ "#+PROPOSAL: TRF-7\n", "#{said} writes the proposal's identifier into the file"
      end
    end

    test "that the command does not take, turned off, or with a value neither true nor false, ends 2 with the sentence that the command was given the wrong arguments, then the list, sending nothing" do
      path = copy("define-a-quote")

      calls = [
        {["accept", "TRF-7", "--no-dry-run"], "accept"},
        {["accept", "TRF-7", "--dry-run=false"], "accept"},
        {["show", "EX-5", "--no-all"], "show"},
        {["check", "form", path, "--no-dry-run"], "check form"},
        {["--json=x", "proposals"], "proposals"},
        {["--no-json=false", "proposals"], "proposals"},
        {["propose", path, "--dry-run=x"], "propose"},
        {["propose", path, "--no-dry-run=true"], "propose"}
      ]

      for {args, command} <- calls, flags <- [[], ["--json"]] do
        said = Enum.join(flags ++ args, " ")

        # UI-183 §3: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        assert CLI.run(flags ++ args, fake([@ex4, {{:post, "/changes"}, {200, @dry}}], {200, []})) == {2, "#{command} was given the wrong arguments.\n" <> CLI.usage()},
               "#{said} ends 2 with '#{command} was given the wrong arguments.', then the list"
        # UI-183: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        refute_received {:request, _, _, _}, "#{said} sends no request to the service"
      end

      # BR-306: recs-db writes the identifiers the service drew into the file
      # UI-183: The reply recs-db gives when it is called wrongly
      assert File.read!(path) == File.read!("test/fixtures/define-a-quote"), "each leaves the file as it was"
    end

    test "written alone, once or more than once, or with =true, or on the last time it is given, before the argument or after it, is read" do
      path = copy("define-a-quote")

      calls = [
        {"--json", ["proposals"], "[]\n", {:get, "/proposals"}},
        {"--all", ["search", "loan"], "No record holds loan.\n", {:get, "/search?q=loan&all=true&nearest=true"}},
        {"--proposed", ["projection", "UC"], "No use case is proposed.\n", {:get, "/projections/UC?proposed=true"}},
        {"--dry-run", ["propose", path], "The change would be applied; nothing was written.\n", {:post, "/changes"}}
      ]

      for {option, args, reply, {method, asked}} <- calls, options <- [[option], [option, option], [option <> "=true"], [String.replace_prefix(option, "--", "--no-"), option]], argv <- [args ++ options, options ++ args] do
        said = Enum.join(argv, " ")

        # UI-180 §2: The reply that lists a projection's records
        # UI-157 §3: The reply that lists the records a search finds
        # UI-124: The reply recs-db gives to a dry run nothing refuses
        # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
        # IO-215: recs-db's answer under --json
        # IO-182 §0: Exit statuses and streams of recs-db
        assert CLI.run(argv, fake([@ex4, {{:post, "/changes"}, {200, @dry}}], {200, []})) == {0, reply}, "#{said} ends 0 with #{inspect(reply)}"
        # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
        assert_received {:request, ^method, ^asked, body}, "#{said} asks the service for #{asked}"
        # UC-314 §var 2: Send a proposal
        assert body["dry_run"] == if(option == "--dry-run", do: true), "#{said} sends dry_run true where it is given --dry-run"
      end
    end
  end

  test "an option that takes a value, given twice, is read with the last, and what follows a bare -- is an argument" do
    for {args, asked} <- [
          {["search", "loan", "--limit", "1", "--limit", "5"], "/search?q=loan&limit=5&nearest=true"},
          {["search", "loan", "--as-of", "2026-12-03", "--as-of=2026-12-11"], "/search?q=loan&as_of=2026-12-11&nearest=true"},
          {["search", "--", "loan", "--limit", "--frob"], "/search?q=loan+--limit+--frob&nearest=true"}
        ] do
      said = Enum.join(args, " ")

      # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
      # IO-182 §0: Exit statuses and streams of recs-db
      assert_match {0, _} = CLI.run(args, fake([], {200, []})), "#{said} ends 0"
      # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
      assert_received {:request, :get, ^asked, nil}, "#{said} asks the service for #{asked}"
    end
  end

  test "the service's place is the last --service gives before a bare --, and none where it gives none" do
    for {argv, place} <- [
          {["proposals"], nil},
          {["--service", "a", "proposals"], "a"},
          {["proposals", "--service=a"], "a"},
          {["--service", "a", "proposals", "--service=b"], "b"},
          {["--service=a", "--service", "b", "proposals"], "b"},
          {["proposals", "--service="], ""},
          {["--service", "a", "search", "--", "--service", "b"], "a"},
          {["search", "--", "--service", "b"], nil}
        ] do
      # ADR-228 §Consequences: Read what recs-db is called with by OptionParser's rules
      # BR-266 §1: --service names the service's place for one call of recs-db
      assert CLI.service(argv) == place, "#{Enum.join(argv, " ")} names #{inspect(place)}"
    end
  end

  describe "a call wrong in more than one way" do
    test "is answered in one sentence: an option recs-db does not read, then a command it does not read, then the command's arguments and options, then a search's words or a projection's prefix" do
      calls = [
        {["frob", "--all", "--frob"], "--frob is no option recs-db reads.\n"},
        {["show", "--limit", "x", "--frob"], "--frob is no option recs-db reads.\n"},
        {["frob", "--all"], "frob is no command recs-db reads.\n"},
        {["frob", "--limit", "x"], "frob is no command recs-db reads.\n"},
        {["check", "--all"], "check is no command recs-db reads.\n"},
        {["check", "frob", "--limit", "x"], "check frob is no command recs-db reads.\n"},
        {["search", "—", "--proposed"], "search was given the wrong arguments.\n"},
        {["projection", "XX", "--all"], "projection was given the wrong arguments.\n"},
        {["projection", "XX", "--proposed", "--as-of", @version], "projection was given the wrong arguments.\n"},
        {["--all"], ""}
      ]

      for {args, sentence} <- calls do
        # UI-183 §1, §2, §3, §4, §5, §7: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        assert CLI.run(args, fake([], {200, []})) == {2, sentence <> CLI.usage()},
               "#{Enum.join(args, " ")} ends 2 with #{inspect(sentence)}, then the list"
        # UI-183: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        refute_received {:request, _, _, _}, "#{Enum.join(args, " ")} sends no request to the service"
      end
    end
  end

  describe "the options of a command" do
    defp called(["check", check | _]), do: "check " <> check
    defp called([command | _]), do: command

    defp calls do
      proposing = copy("define-a-quote")
      superseding = copy("move-proposal")
      revising = copy("revision-replace")

      [
        {["show", "EX-5"], ["--as-of"]},
        {["search", "loan"], ["--all", "--limit", "--as-of"]},
        {["uses", "EX-5"], ["--all", "--as-of"]},
        {["cites", "EX-5"], ["--as-of"]},
        {["cited-by", "EX-5"], ["--all", "--as-of"]},
        {["lineage", "EX-5"], ["--as-of"]},
        {["projection", "UC"], ["--proposed", "--as-of"]},
        {["context", "EX-5"], ["--as-of"]},
        {["since", @version], ["--as-of"]},
        {["proposals"], []},
        {["proposal", "TRF-7"], ["--file"]},
        {["projection", "UL", "EX-2"], ["--proposed", "--as-of"]},
        {["read", "RETURN 1"], ["--all", "--as-of"]},
        {["propose", proposing], ["--dry-run"]},
        {["propose", superseding], ["--dry-run"]},
        {["revise", revising], ["--dry-run"]},
        {["accept", "TRF-7"], []},
        {["abandon", "TRF-7"], []},
        {["retire", "ADR-4", "--reason", "No longer holds.", "--title", "Stop serving over HTTP"], ["--reason", "--title"]},
        {["check", "form", proposing], []},
        {["check", "citations"], ["--as-of"]}
      ]
    end

    defp listed(list, command) do
      argument_or_option = ~S"(?: \[?(?:--[a-z-]+(?: [A-Z][A-Z-]*)?|[A-Z][A-Z-]*(?:\.\.\.)?)\]?(?![^ ]))"
      entry = "(?:check )?[a-z][a-z-]*#{argument_or_option}*"

      for line <- String.split(list, "\n"),
          [entries] <- [Regex.run(~r/^#{entry}(?: \| #{entry})*(?![^ ])/, String.trim(line))],
          alternatives = String.split(entries, " | "),
          alternative <- alternatives,
          [_, arguments_and_options] <- [Regex.run(~r/^#{command}(#{argument_or_option}*)$/, alternative)],
          [_, options] = Regex.run(~r/((?: \[?--[a-z-]+(?: [A-Z][A-Z-]*)?\]?)*)$/, List.last(alternatives)),
          reduce: nil do
        held -> Enum.uniq((held || []) ++ each_argument_and_option(arguments_and_options) ++ each_argument_and_option(options))
      end
    end

    defp each_argument_and_option(arguments_and_options), do: ~r/\[[^\]]*\]|--[a-z-]+ [A-Z-]+|[^ ]+/ |> Regex.scan(arguments_and_options) |> List.flatten()

    test "are each listed with the command" do
      # UI-183 §7: The reply recs-db gives when it is called wrongly
      # IO-182 §2: Exit statuses and streams of recs-db
      assert_match {2, list} = CLI.run([], fake([])), "recs-db with no arguments ends 2"

      for {command, arguments_and_options} <- [
            {"show", ["ID", "[--as-of STAMP]"]},
            {"search", ["WORDS...", "[--all]", "[--limit N]", "[--as-of STAMP]"]},
            {"uses", ["ID", "[--all]", "[--as-of STAMP]"]},
            {"cites", ["ID", "[--as-of STAMP]"]},
            {"cited-by", ["ID", "[--all]", "[--as-of STAMP]"]},
            {"lineage", ["ID", "[--as-of STAMP]"]},
            {"projection", ["KIND", "UL", "BC-N", "[--proposed]", "[--as-of STAMP]"]},
            {"context", ["USE-CASE", "[--as-of STAMP]"]},
            {"since", ["VERSION", "[--as-of VERSION]"]},
            {"proposals", []},
            {"proposal", ["TRF-N", "[--file PATH]"]},
            {"read", ["CYPHER", "[--all]", "[--as-of STAMP]"]},
            {"propose", ["FILE", "[--dry-run]"]},
            {"revise", ["FILE", "[--dry-run]"]},
            {"accept", ["TRF-N"]},
            {"abandon", ["TRF-N"]},
            {"retire", ["ID", "[--reason SENTENCE]", "[--title TITLE]"]},
            {"check form", ["FILE"]},
            {"check citations", ["[--as-of STAMP]"]}
          ] do
        held = listed(list, command)

        # UI-183: The reply recs-db gives when it is called wrongly
        assert held && Enum.sort(held) == Enum.sort(arguments_and_options),
               "the list names #{command} with #{inspect(arguments_and_options)} and no other argument or option, where it holds #{inspect(held)}"
      end
    end

    test "give a projection --as-of or --proposed, one to a line of the list" do
      # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
      # UI-180: The reply that lists a projection's records
      # UI-183: The reply recs-db gives when it is called wrongly
      assert for("projection " <> _ = line <- Enum.map(String.split(CLI.usage(), "\n"), &String.trim/1), do: line) ==
               ["projection KIND [--as-of STAMP]", "projection KIND [--proposed]", "projection UL BC-N [--as-of STAMP]", "projection UL BC-N [--proposed]"],
             "the list gives projection with --as-of on one line and with --proposed on another"
    end

    test "given --proposed and --as-of together, in either order, refuse the projection, ending 2 with the sentence that it was given the wrong arguments, then the list, sending no request" do
      for together <- [["--proposed", "--as-of", @version], ["--as-of", @version, "--proposed"]], flags <- [[], ["--json"]] do
        args = flags ++ ["projection", "UC" | together]
        said = Enum.join(args, " ")

        # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
        # UI-183 §3: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        assert CLI.run(args, fake([], {200, []})) == {2, "projection was given the wrong arguments.\n" <> CLI.usage()},
               "#{said} ends 2 with 'projection was given the wrong arguments.', then the list"
        # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
        # UI-183: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        refute_received {:request, _, _, _}, "#{said} sends no request to the service"
      end
    end

    test "given --all, refuse cites, ending 2 with the sentence that it was given the wrong arguments, then the list, sending no request" do
      for flags <- [[], ["--json"]] do
        args = flags ++ ["cites", "EX-36", "--all"]
        said = Enum.join(args, " ")

        # UI-177: The reply that lists a record's edges
        # UI-183 §3: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        assert CLI.run(args, held_with_none()) == {2, "cites was given the wrong arguments.\n" <> CLI.usage()},
               "#{said} ends 2 with 'cites was given the wrong arguments.', then the list"
        # UI-183: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        refute_received {:request, _, _, _}, "#{said} sends no request to the service"
      end
    end

    test "which the list does not give the command are refused, ending 2 with the sentence that it was given the wrong arguments, then the list, sending no request" do
      options = [["--as-of", @version], ["--all"], ["--proposed"], ["--dry-run"], ["--limit", "5"], ["--reason", "Gone."], ["--title", "Gone"], ["--file", RecsDb.TestTmp.path("review")]]

      for {args, taken} <- calls(), [name | _] = option <- options, name not in taken, flags <- [[], ["--json"]] do
        said = Enum.join(flags ++ args ++ option, " ")

        # UI-183 §3: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        assert CLI.run(flags ++ args ++ option, fake([@ex4], {200, Map.merge(@term, @dry)})) == {2, "#{called(args)} was given the wrong arguments.\n" <> CLI.usage()},
               "#{said} ends 2 with '#{called(args)} was given the wrong arguments.', then the list"
        # UI-183: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        refute_received {:request, _, _, _}, "#{said} sends no request to the service"
      end
    end

    test "given a limit under 1, refuse the search, ending 2 with the sentence that it was given the wrong arguments, then the list, sending no request" do
      for limit <- [["--limit", "0"], ["--limit", "-1"], ["--limit=-1"]], flags <- [[], ["--json"]] do
        said = Enum.join(flags ++ ["search", "loan" | limit], " ")

        # UI-157: The reply that lists the records a search finds
        # UI-183 §3: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        assert CLI.run(flags ++ ["search", "loan" | limit], fake([], {200, []})) == {2, "search was given the wrong arguments.\n" <> CLI.usage()},
               "#{said} ends 2 with 'search was given the wrong arguments.', then the list"
        # UI-183: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        refute_received {:request, _, _, _}, "#{said} sends no request to the service"
      end
    end

    test "given a limit of 1, send it to the service" do
      # UI-157: The reply that lists the records a search finds
      # IO-182 §0: Exit statuses and streams of recs-db
      assert CLI.run(["--json", "search", "loan", "--limit", "1"], fake([], {200, []})) == {0, "[]\n"}, "--json search loan --limit 1 ends 0 with the service's answer"
      # UI-157: The reply that lists the records a search finds
      assert_received {:request, :get, "/search?q=loan&limit=1&nearest=true", nil}, "search loan --limit 1 asks the service for one record"
    end

    test "given an empty argument for an identifier, end 2 with the sentence that the command was given the wrong arguments, then the list, sending no request" do
      calls =
        for(cmd <- ~w(show uses cites cited-by lineage context proposal accept abandon), do: [cmd, ""]) ++
          [["proposal", "", "--file", RecsDb.TestTmp.path("review")], ["retire", "", "--reason", "No longer holds.", "--title", "Stop serving over HTTP"]]

      for args <- calls, flags <- [[], ["--json"]] do
        said = Enum.map_join(flags ++ args, " ", &inspect/1)

        # UI-183 §3: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        assert CLI.run(flags ++ args, fake([])) == {2, "#{called(args)} was given the wrong arguments.\n" <> CLI.usage()},
               "#{said} ends 2 with '#{called(args)} was given the wrong arguments.', then the list"
        # UI-183: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        refute_received {:request, _, _, _}, "#{said} sends no request to the service"
      end
    end

    defp nothing_found(["check", "citations" | _]), do: %{"edges" => [], "not_led_to" => []}
    defp nothing_found(_args), do: []

    defp taking_as_of, do: for({args, taken} <- calls(), "--as-of" in taken, do: args)

    defp paths_asked do
      receive do
        {:request, :get, path, nil} -> [path | paths_asked()]
      after
        0 -> []
      end
    end

    test "given a version that is no time, end 2 with the sentence that the command was given the wrong arguments, then the list, sending no request" do
      no_times = [
        "", "garbage", " 2026-12-03T09:58:01Z", "2026-12-03T24:00:00Z", "2026-12-03T09:60:00Z", "2026-12-03T09:58:61Z",
        "2026-13-03T09:58:01Z", "2026-02-29T09:58:01Z", "2026-02-29", "20260229", "2026-12-03T09:58:01.Z", "2026-12-03T09:58:01,2Z",
        "2026-1", "2026-25", "20261", "202613", "2026-400", "2026-W60", "2026-12-03T10:00+25:00",
        "2026-12", "2026", "2026-12-3", "20261203", "2026-W49", "2026-W49-4", "2026-337", "2026-12-03T09", "2026-12-03T9:58", "2026-12-03T09:58+01",
        "2026-12-03T09:58+0100", "2026-12-03+01:00", "2026-12-03Z", "20261203T0958", "2026-12-03T09:58:01.2041173509Z", "2026-12-03T09:58:60Z", "2026-12-03  09:58", "2026-12-03\n",
        "2026-366", "2026366", "2026-000", "2026-366T10:00Z", "2025-W53", "2025-W53-1", "2025W531", "2026-W00-1", "2026-W0"
      ]

      for no_time <- no_times,
          args <- [["since", no_time], ["since", no_time, "--as-of", @version] | Enum.map(taking_as_of(), &(&1 ++ ["--as-of", no_time]))],
          flags <- [[], ["--json"]] do
        said = Enum.map_join(flags ++ args, " ", &inspect/1)

        # IO-213 §day, §clock, §offset: A time given to recs-db
        # UI-183 §3: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        assert CLI.run(flags ++ args, fake([], {500, ""})) == {2, "#{called(args)} was given the wrong arguments.\n" <> CLI.usage()},
               "#{said} ends 2 with '#{called(args)} was given the wrong arguments.', then the list"
        # UI-183: The reply recs-db gives when it is called wrongly
        # IO-182 §2: Exit statuses and streams of recs-db
        refute_received {:request, _, _, _}, "#{said} sends no request to the service"
      end
    end

    test "given a version that is a time, in each form a time given has, send it to the service, T and Z in capitals" do
      times = [
        {@version, @asked_version},
        {"2026-12-03T09:58:01.2Z", "2026-12-03T09%3A58%3A01.2Z"},
        {"2026-12-03T09:58:01Z", "2026-12-03T09%3A58%3A01Z"},
        {"2026-12-03T09:58:01+01:00", "2026-12-03T09%3A58%3A01%2B01%3A00"},
        {"2026-12-03T09:58:01.204117350-05:30", "2026-12-03T09%3A58%3A01.204117350-05%3A30"},
        {"2026-12-03T09:58:01-00:00", "2026-12-03T09%3A58%3A01-00%3A00"},
        {"2024-02-29T00:00:00Z", "2024-02-29T00%3A00%3A00Z"},
        {"2026-12-03", "2026-12-03"},
        {"2024-02-29", "2024-02-29"},
        {"2026-12-03T09:58:01", "2026-12-03T09%3A58%3A01"},
        {"2026-12-03T09:58:01.2", "2026-12-03T09%3A58%3A01.2"},
        {"2026-12-03T09:58Z", "2026-12-03T09%3A58Z"},
        {"2026-12-03T09:58", "2026-12-03T09%3A58"},
        {"2026-12-03 09:58:01Z", "2026-12-03+09%3A58%3A01Z"},
        {"2026-12-03 09:58", "2026-12-03+09%3A58"},
        {"2026-12-03T09:58+01:00", "2026-12-03T09%3A58%2B01%3A00"},
        {"2026-12-03t09:58z", "2026-12-03T09%3A58Z"}
      ]

      for {time, asked} <- times,
          {args, query} <- [{["since", time], "since=#{asked}"} | for([command | _] = args when command != "read" <- taking_as_of(), do: {args ++ ["--as-of", time], "as_of=#{asked}"})] do
        said = Enum.join(["--json" | args], " ")

        # IO-213: A time given to recs-db
        # IO-182 §0: Exit statuses and streams of recs-db
        assert CLI.run(["--json" | args], fake([], {200, nothing_found(args)})) == {0, JSON.encode!(nothing_found(args)) <> "\n"}, "#{said} ends 0 with the service's answer"
        # UI-183: The reply recs-db gives when it is called wrongly
        assert_match [_ | _] = asked_for = paths_asked(), "#{said} asks the service"
        # UI-183: The reply recs-db gives when it is called wrongly
        assert Enum.all?(asked_for, &(query in String.split(&1, ["?", "&"]))), "#{said} sends #{query}, the time given, where it asked for #{inspect(asked_for)}"
      end
    end

    test "which the list gives a command that reads are sent to the service" do
      calls = [
        {["show", "EX-5", "--as-of", @version], "/records/EX-5?as_of=#{@asked_version}&led_to_by=true"},
        {["search", "loan", "--all"], "/search?q=loan&all=true&nearest=true"},
        {["search", "loan", "--limit", "5"], "/search?q=loan&limit=5&nearest=true"},
        {["search", "loan", "--as-of", @version], "/search?q=loan&as_of=#{@asked_version}&nearest=true"},
        {["uses", "EX-5", "--all"], "/records/EX-5/uses?all=true"},
        {["uses", "EX-5", "--as-of", @version], "/records/EX-5/uses?as_of=#{@asked_version}"},
        {["cites", "EX-5", "--as-of", @version], "/records/EX-5/cites?as_of=#{@asked_version}"},
        {["cited-by", "EX-5", "--all"], "/records/EX-5/cited-by?all=true"},
        {["cited-by", "EX-5", "--as-of", @version], "/records/EX-5/cited-by?as_of=#{@asked_version}"},
        {["lineage", "EX-5", "--as-of", @version], "/records/EX-5/lineage?as_of=#{@asked_version}"},
        {["projection", "UC", "--proposed"], "/projections/UC?proposed=true"},
        {["projection", "UC", "--as-of", @version], "/projections/UC?as_of=#{@asked_version}"},
        {["context", "EX-5", "--as-of", @version], "/records/EX-5/context?as_of=#{@asked_version}"},
        {["since", @version, "--as-of", "2026-12-11T22:30:10.735039770Z"], "/since?since=#{@asked_version}&as_of=2026-12-11T22%3A30%3A10.735039770Z"},
        {["check", "citations", "--as-of", @version], "/checks/citations?as_of=#{@asked_version}"}
      ]

      for {args, path} <- calls do
        said = Enum.join(["--json" | args], " ")

        # UI-183: The reply recs-db gives when it is called wrongly
        # IO-182 §0: Exit statuses and streams of recs-db
        assert CLI.run(["--json" | args], fake([], {200, nothing_found(args)})) == {0, JSON.encode!(nothing_found(args)) <> "\n"}, "#{said} ends 0 with the service's answer"
        # UI-183: The reply recs-db gives when it is called wrongly
        assert_received {:request, :get, ^path, nil}, "#{said} asks the service for #{path}"
      end
    end
  end

  describe "a dry run the service refuses" do
    @chain_refused %{"refused" => [%{"rule" => "no_chain_of_edges_leads_back_to_the_record_it_starts_from", "title" => "No chain of up to eleven edges leads back to its start",
                                     "rows" => [%{"record" => "EX-2", "chain" => ["?quote", "EX-2"]}]}]}

    defp refused_dry_runs do
      [
        {"propose --dry-run", "define-a-quote", &["propose", &1, "--dry-run"], &["propose", &1], [@ex4]},
        {"propose --dry-run of a file whose record supersedes another", "move-proposal", &["propose", &1, "--dry-run"], &["propose", &1], [@ex5]},
        {"revise --dry-run", "revision-replace", &["revise", &1, "--dry-run"], &["revise", &1], [@ex4]},
        {"check form", "define-a-quote", &["check", "form", &1], &["propose", &1], [@ex4]}
      ]
    end

    test "propose and revise with --dry-run, and check form, answered 409 or 400, end 1 with the reply given to the same refusal sent without --dry-run, and leave the file as it was" do
      for {said, fixture, dry, sent, routes} <- refused_dry_runs() do
        refused = fake(routes ++ [{{:post, "/changes"}, {409, @refused}}])
        path = copy(fixture)

        # UC-314 §2a1, §var 2: Send a proposal
        # BR-210: A proposal retires only a standing record
        # IO-182 §1: Exit statuses and streams of recs-db
        assert_match {1, reply} = CLI.run(sent.(path), refused), "#{said} sent without --dry-run and answered 409 ends 1"

        # UC-314 §2a1, §var 2: Send a proposal
        # BR-210: A proposal retires only a standing record
        # IO-182 §1: Exit statuses and streams of recs-db
        assert CLI.run(dry.(path), refused) == {1, reply},
               "#{said} answered 409 ends 1 with the reply given to the same refusal sent without --dry-run"

        # BR-306: recs-db writes the identifiers the service drew into the file
        assert File.read!(path) == File.read!(Path.join("test/fixtures", fixture)), "#{said} answered 409 leaves the file as it was"

        chain_refused = fake(routes ++ [{{:post, "/changes"}, {409, @chain_refused}}])
        path = copy(fixture)

        # UC-314 §2b1, §var 2: Send a proposal
        # BR-226: No chain of up to eleven edges leads back to its start
        # IO-182 §1: Exit statuses and streams of recs-db
        assert_match {1, reply} = CLI.run(sent.(path), chain_refused), "#{said} sent without --dry-run and refused by a write rule ends 1"

        # UC-314 §2b1, §var 2: Send a proposal
        # BR-226: No chain of up to eleven edges leads back to its start
        # IO-182 §1: Exit statuses and streams of recs-db
        assert CLI.run(dry.(path), chain_refused) == {1, reply},
               "#{said} refused by a write rule ends 1 with the reply given to the same refusal sent without --dry-run"

        # BR-306 §3: recs-db writes the identifiers the service drew into the file
        assert File.read!(path) == File.read!(Path.join("test/fixtures", fixture)), "#{said} refused by a write rule leaves the file as it was"

        malformed = fake(routes ++ [{{:post, "/changes"}, {400, @malformed}}])
        path = copy(fixture)

        # UC-314 §2d: Send a proposal
        # BR-309: A file or object not wholly in its form is refused whole
        # IO-182 §1: Exit statuses and streams of recs-db
        assert_match {1, reply} = CLI.run(sent.(path), malformed), "#{said} sent without --dry-run and answered 400 ends 1"

        # UC-314 §2d, §var 2: Send a proposal
        # BR-309: A file or object not wholly in its form is refused whole
        # IO-182 §1: Exit statuses and streams of recs-db
        assert CLI.run(dry.(path), malformed) == {1, reply},
               "#{said} answered 400 ends 1 with the reply given to the same refusal sent without --dry-run"

        # BR-306: recs-db writes the identifiers the service drew into the file
        assert File.read!(path) == File.read!(Path.join("test/fixtures", fixture)), "#{said} answered 400 leaves the file as it was"
      end
    end

    test "under --json, propose and revise with --dry-run, and check form, answered 409 or 400, end 1 with the value the service answered with, on one line, and leave the file as it was" do
      for {said, fixture, dry, _sent, routes} <- refused_dry_runs() do
        path = copy(fixture)

        # UC-314 §2a1, §var 2: Send a proposal
        # BR-210: A proposal retires only a standing record
        # IO-215: recs-db's answer under --json
        # IO-182 §1: Exit statuses and streams of recs-db
        assert CLI.run(["--json" | dry.(path)], fake(routes ++ [{{:post, "/changes"}, {409, @refused}}])) == {1, JSON.encode!(@refused) <> "\n"},
               "--json #{said} answered 409 ends 1 with #{JSON.encode!(@refused)} alone"

        # BR-306: recs-db writes the identifiers the service drew into the file
        assert File.read!(path) == File.read!(Path.join("test/fixtures", fixture)), "--json #{said} answered 409 leaves the file as it was"

        path = copy(fixture)

        # UC-314 §2b1, §var 2: Send a proposal
        # BR-226: No chain of up to eleven edges leads back to its start
        # IO-215: recs-db's answer under --json
        # IO-182 §1: Exit statuses and streams of recs-db
        assert CLI.run(["--json" | dry.(path)], fake(routes ++ [{{:post, "/changes"}, {409, @chain_refused}}])) == {1, JSON.encode!(@chain_refused) <> "\n"},
               "--json #{said} refused by a write rule ends 1 with #{JSON.encode!(@chain_refused)} alone"

        # BR-306 §3: recs-db writes the identifiers the service drew into the file
        assert File.read!(path) == File.read!(Path.join("test/fixtures", fixture)), "--json #{said} refused by a write rule leaves the file as it was"

        path = copy(fixture)

        # BR-309: A file or object not wholly in its form is refused whole
        # IO-215: recs-db's answer under --json
        # IO-182 §1: Exit statuses and streams of recs-db
        assert CLI.run(["--json" | dry.(path)], fake(routes ++ [{{:post, "/changes"}, {400, @malformed}}])) == {1, JSON.encode!(@malformed) <> "\n"},
               "--json #{said} answered 400 ends 1 with #{JSON.encode!(@malformed)} alone"

        # BR-306: recs-db writes the identifiers the service drew into the file
        assert File.read!(path) == File.read!(Path.join("test/fixtures", fixture)), "--json #{said} answered 400 leaves the file as it was"
      end
    end
  end
end
