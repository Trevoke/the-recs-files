defmodule RecsDb.CLITest do
  use ExUnit.Case, async: true

  alias RecsDb.CLI

  defp fake(routes, otherwise \\ nil) do
    me = self()

    fn method, path, body ->
      send(me, {:request, method, path, body})

      case {Enum.find(routes, fn {{m, p}, _} -> m == method and p == path end), otherwise} do
        {{_, {status, answer}}, _} -> {:ok, status, answer}
        {nil, {status, answer}} -> {:ok, status, answer}
        {nil, nil} -> {:ok, 404, %{"error" => "nothing at #{path}"}}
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
    {0, out} = CLI.run(["uses", "UL-20261015-jvrn"], fake([{{:get, "/records/UL-20261015-jvrn"}, {200, @term}}, {{:get, "/records/UL-20261015-jvrn/uses"}, {200, rows}}]))
    assert out == "BR-20261128-aaaa: A term is defined once\n"

    cited = [%{"from" => "UC-20261128-aaaa", "title" => "Rename a term", "section" => "2", "sections" => ["1"], "rel" => "CITES", "status" => "Accepted"}]
    {0, out} = CLI.run(["cited-by", "BR-20261128-aaaa"], fake([{{:get, "/records/BR-20261128-aaaa"}, {200, @term}}, {{:get, "/records/BR-20261128-aaaa/cited-by"}, {200, cited}}]))
    assert out == "UC-20261128-aaaa: Rename a term, at 2, cites §1\n"
  end

  test "lineage lists predecessors and successors by record name" do
    answer = %{
      "predecessors" => [%{"id" => "F-20261014-bhn8", "title" => "A superseded record names its successor", "status" => "Superseded", "depth" => 1}],
      "successors" => []
    }

    {0, out} = CLI.run(["lineage", "F-20261027-jtb9"], fake([{{:get, "/records/F-20261027-jtb9"}, {200, @term}}, {{:get, "/records/F-20261027-jtb9/lineage"}, {200, answer}}]))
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
    {0, _} = CLI.run(["projection", "UC", "--proposed", "--as-of", "2026-11-28T05:31:12Z"], fake([]) |> always(200, []))
    # UI-112: The reply that lists a projection's records
    assert_received {:request, :get, "/projections/UC?as_of=2026-11-28T05%3A31%3A12Z&proposed=true", nil},
                    "projection UC --proposed --as-of asks the service for the proposed use cases as of that stamp"
  end

  test "an empty projection says so" do
    {0, out} = CLI.run(["projection", "PERF"], fake([]) |> always(200, []))
    # UI-112 §1: The reply that lists a projection's records
    assert out == "No performance record stands.\n", "an empty projection of PERF says no performance record stands"
    {0, out} = CLI.run(["projection", "UC", "--proposed"], fake([]) |> always(200, []))
    # UI-112 §2: The reply that lists a projection's records
    assert out == "No use case is proposed.\n", "an empty projection of UC under --proposed says no use case is proposed"
  end

  test "projection with --json gives the raw answer" do
    answer = [%{"id" => "UL-20261015-jvrn", "title" => "Term"}]
    {0, out} = CLI.run(["--json", "projection", "UL"], fake([]) |> always(200, answer))
    assert JSON.decode!(out) == answer
  end

  test "a prefix that is no category's ends 2 with a reply that is not empty" do
    {status, out} = CLI.run(["projection", "XYZ"], fake([]) |> always(404, %{"error" => "no projection of kind XYZ"}))
    # IO-178 §2: Exit statuses and streams of recs-db
    assert status == 2 and out != "", "projection XYZ ends 2 with a reply that is not empty"
  end

  test "revise sends the revision file as one revise operation and prints its name, version and what it abandoned" do
    path = copy("revision-replace")
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{}, "abandoned" => []}
    {0, out} = CLI.run(["revise", path], fake([{{:post, "/changes"}, {200, answer}}]))
    assert out == "TRF-7: Define a quote revised at V\n"

    assert_received {:request, :post, "/changes",
                     %{"op" => "revise", "proposal" => "TRF-7", "records" => [%{"id" => "EX-36"}], "remove" => ["EX-4"], "dry_run" => false}}
  end

  test "revise --dry-run sends the revision as a dry run and writes nothing into the file" do
    path = copy("revision-replace")
    {0, out} = CLI.run(["revise", path, "--dry-run"], fake([{{:post, "/changes"}, {200, %{"version" => "V", "dry_run" => true}}}]))
    assert out =~ "nothing was written"
    assert_received {:request, :post, "/changes", %{"op" => "revise", "dry_run" => true}}
    assert File.read!(path) == File.read!("test/fixtures/revision-replace")
  end

  test "revise writes the identifier drawn for each record it adds into its edges, and no proposal keyword" do
    path = RecsDb.TestTmp.path("revision-added")
    File.write!(path, "#+REVISES: TRF-7\n\n* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:END:\nThe last day.\n")
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{"?expiry" => "UL-37"}, "abandoned" => []}
    {0, _} = CLI.run(["revise", path], fake([{{:post, "/changes"}, {200, answer}}]))
    assert File.read!(path) == "#+REVISES: TRF-7\n\n* ?expiry Expiry date\n:PROPERTIES:\n:KIND: UL\n:IDENTIFIER: UL-37\n:END:\nThe last day.\n"
  end

  @ex4 {{:get, "/records/EX-4"}, {200, %{"record" => %{"id" => "EX-4", "title" => "Use pub/sub for job notifications"}}}}

  defp copy(fixture) do
    path = RecsDb.TestTmp.path(fixture)
    File.cp!(Path.join("test/fixtures", fixture), path)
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
    # IO-178 §1: Exit statuses and streams of recs-db
    assert {1, "#{path}:6: a record of KIND F is no longer drafted\n"} == CLI.run(["propose", path], fake([]))
    refute_received {:request, :post, _, _}
  end

  test "a retired record whose title the records database does not hold is refused before sending" do
    path = copy("define-a-quote")
    held = {{:get, "/records/EX-4"}, {200, %{"record" => %{"id" => "EX-4", "title" => "Serve over HTTP"}}}}
    # IO-178 §1: Exit statuses and streams of recs-db
    assert {1, "#{path}:11: the records database holds EX-4 as Serve over HTTP\n"} == CLI.run(["propose", path], fake([held]))
    refute_received {:request, :post, _, _}
  end

  test "a retired record the records database does not hold is refused at its line before sending" do
    path = copy("define-a-quote")
    # IO-178 §1: Exit statuses and streams of recs-db
    assert {1, "#{path}:11: the records database holds no EX-4\n"} == CLI.run(["propose", path], fake([{{:get, "/records/EX-4"}, {404, %{"error" => "no EX-4"}}}]))
    refute_received {:request, :post, _, _}
  end

  test "a service that errors on the title lookup fails the propose before sending" do
    path = copy("define-a-quote")
    {code, out} = CLI.run(["propose", path], fake([{{:get, "/records/EX-4"}, {500, %{"error" => "boom"}}}]))
    # IO-178 §3: Exit statuses and streams of recs-db
    assert code == 3, "propose on a service answering 500 to the title lookup ends 3"
    # IO-178 §3: Exit statuses and streams of recs-db
    assert out =~ "500", "propose on a service answering 500 to the title lookup gives the status the service answered"
    # IO-178 §3: Exit statuses and streams of recs-db
    assert out =~ ~s({"error":"boom"}), "propose on a service answering 500 to the title lookup gives what the service answered"
    refute_received {:request, :post, _, _}
  end

  test "propose writes the proposal keyword under the title and each record's identifier into its edges" do
    path = copy("define-a-quote")
    answer = %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{"?quote" => "UL-36"}}
    {0, _} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {200, answer}}]))

    assert File.read!(path) ==
             "#+TITLE: Define a quote\n#+SOURCE_RECORD: ?quote\n#+PROPOSAL: TRF-7\n\n* ?quote Quote\n:PROPERTIES:\n:KIND: UL\n:BELONGS_TO: EX-2\n:IDENTIFIER: UL-36\n:END:\nThe price offered for a set of line items, valid until its expiry date.\n\n* Retire EX-4 Use pub/sub for job notifications\nJob notifications are sent by email,\nand no broker carries them.\n"
  end

  test "a refused proposal changes nothing in the file" do
    path = copy("define-a-quote")
    refused = %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "rows" => [%{"retired" => "EX-4"}]}]}
    {1, _} = CLI.run(["propose", path], fake([@ex4, {{:post, "/changes"}, {409, refused}}]))
    assert File.read!(path) == File.read!("test/fixtures/define-a-quote")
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

  test "a dry run leaves the proposal file as it was" do
    path = copy("define-a-quote")
    {0, _} = CLI.run(["check", "form", path], fake([@ex4, {{:post, "/changes"}, {200, %{"version" => "V", "dry_run" => true}}}]))
    assert File.read!(path) == File.read!("test/fixtures/define-a-quote")
  end

  defp unwritable_after_post(path, answer) do
    fn method, p, body ->
      if method == :post do
        File.rm!(path)
        File.mkdir!(path)
        {:ok, 200, answer}
      else
        fake([@ex4]).(method, p, body)
      end
    end
  end

  @made %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{"?quote" => "UL-36"}}
  @revised %{"version" => "V", "proposal" => "TRF-7", "title" => "Define a quote", "ids" => %{}, "abandoned" => []}

  test "a write-back that fails says the proposal was made and the file was left as it was" do
    path = copy("define-a-quote")
    {1, out} = CLI.run(["propose", path], unwritable_after_post(path, @made))
    assert out == "TRF-7: Define a quote proposed at V\nTRF-7: Define a quote was proposed, and #{path} was left as it was\n"
  end

  test "with --json a file not written back gives the value the service answered with on its line, then says the file was left as it was, both on standard output" do
    path = copy("define-a-quote")

    err =
      ExUnit.CaptureIO.capture_io(:stderr, fn ->
        assert {1, out} = CLI.run(["--json", "propose", path], unwritable_after_post(path, @made))
        # IO-179: recs-db's answer under --json
        # IO-178 §1: Exit statuses and streams of recs-db
        assert out == JSON.encode!(@made) <> "\n" <> "TRF-7: Define a quote was proposed, and #{path} was left as it was\n",
               "standard output is the value the service answered with on one line, then the words saying the file was left as it was"
      end)

    # IO-178 §1: Exit statuses and streams of recs-db
    assert err == "", "nothing is written to standard error"
  end

  test "supersede refuses a record that names nothing it supersedes, before sending" do
    path = copy("define-a-quote")
    # IO-178 §1: Exit statuses and streams of recs-db
    assert {1, "#{path}:4: ?quote names nothing it supersedes\n"} == CLI.run(["supersede", path], fake([@ex4]))
    refute_received {:request, :post, _, _}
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

  test "an unknown command ends 2 with a reply that holds the usage" do
    {status, out} = CLI.run(["frobnicate"], fake([]))
    # IO-178 §2: Exit statuses and streams of recs-db
    assert status == 2 and out =~ "usage", "frobnicate ends 2 with a reply that holds 'usage'"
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

  test "show names each proposal that proposes the record, with no status, and no proposal that no longer would retire it" do
    shown =
      Map.put(@term, "proposals", [
        %{"id" => "TRF-14", "title" => "Renew a loan", "rel" => "PROPOSES", "status" => nil},
        %{"id" => "TRF-13", "title" => "Keep a loan", "rel" => "PROPOSES", "status" => "Accepted"},
        %{"id" => "TRF-15", "title" => "Drop a term", "rel" => "RETIRES", "status" => "Abandoned"}
      ])

    {0, out} = CLI.run(["show", "UL-20261015-jvrn"], fake([]) |> always(200, shown))
    # UI-114: The reply that shows a record
    # SG-34: A proposal named in a reply
    assert out =~ "Proposed by TRF-14: Renew a loan\n", "show names the open proposal TRF-14 that proposes the record as 'Proposed by TRF-14: Renew a loan'"
    # UI-114: The reply that shows a record
    # SG-34: A proposal named in a reply
    assert out =~ "Proposed by TRF-13: Keep a loan\n", "show names the accepted proposal TRF-13 that proposed the record as 'Proposed by TRF-13: Keep a loan'"
    # UI-114 §3: The reply that shows a record
    # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
    refute out =~ "TRF-15", "show names no abandoned proposal TRF-15 that would have retired the record"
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

  describe "a file recs-db refuses for its form, or cannot read" do
    defp out_of_form(fixture) do
      path = copy(fixture)
      File.write!(path, String.replace(File.read!(path), ":KIND: UL", ":KIND: F"))
      path
    end

    test "check form, propose and supersede end with status 1, the file's path and the refused line's number, then a sentence" do
      path = out_of_form("define-a-quote")

      for cmd <- [["check", "form"], ["propose"], ["supersede"]] do
        {code, out} = CLI.run(cmd ++ [path], fake([@ex4]))
        # IO-178 §1: Exit statuses and streams of recs-db
        # UI-113: The reply recs-db gives when it refuses a file
        assert code == 1 and String.starts_with?(out, "#{path}:6: ") and String.trim(String.replace_prefix(out, "#{path}:6: ", "")) != "",
               "#{Enum.join(cmd, " ")} of a file out of its form ends 1, giving the file's path, the line's number and a sentence that is not empty"
      end

      refute_received {:request, :post, _, _}
    end

    test "revise ends with status 1, the file's path and the refused line's number, then a sentence" do
      path = out_of_form("revision-replace")

      {code, out} = CLI.run(["revise", path], fake([]))
      # IO-178 §1: Exit statuses and streams of recs-db
      # UI-113: The reply recs-db gives when it refuses a file
      assert code == 1 and String.starts_with?(out, "#{path}:5: ") and String.trim(String.replace_prefix(out, "#{path}:5: ", "")) != "",
             "revise of a file out of its form ends 1, giving the file's path, the line's number and a sentence that is not empty"

      refute_received {:request, :post, _, _}
    end

    test "check form, propose, supersede and revise of a file that does not exist end with status 2" do
      path = RecsDb.TestTmp.path("no-such-file")

      for cmd <- [["check", "form"], ["propose"], ["supersede"], ["revise"]] do
        # IO-178 §2: Exit statuses and streams of recs-db
        assert {2, _} = CLI.run(cmd ++ [path], fake([])),
               "#{Enum.join(cmd, " ")} of a file that does not exist ends 2"
      end
    end
  end

  describe "a prefix that is no category's, given to projection" do
    test "ends with status 2 and a reply that is not empty, with and without --proposed and --json" do
      no_projection = fake([{{:get, "/projections/XX"}, {404, %{"error" => "no projection of kind XX"}}},
                            {{:get, "/projections/XX?proposed=true"}, {404, %{"error" => "no projection of kind XX"}}}])

      for flags <- [[], ["--proposed"], ["--json"], ["--json", "--proposed"]] do
        {status, out} = CLI.run(flags ++ ["projection", "XX"], no_projection)
        # IO-178 §2: Exit statuses and streams of recs-db
        assert status == 2 and out != "", "projection XX #{Enum.join(flags, " ")} ends 2 with a reply that is not empty"
      end
    end

    test "is refused by recs-db without asking the service, though the service would answer 200" do
      served = fake([], {200, [%{"id" => "F-1", "title" => "Served"}]})

      for prefix <- ["F", "UW", "MSG", "uc"], flags <- [[], ["--proposed"], ["--json"], ["--json", "--proposed"]] do
        said = Enum.join(flags ++ ["projection", prefix], " ")

        {status, out} = CLI.run(flags ++ ["projection", prefix], served)
        # DD-54: Category
        # IO-178 §2: Exit statuses and streams of recs-db
        assert status == 2 and out != "", "#{said} ends 2 with a reply that is not empty"
        # IO-178 §2: Exit statuses and streams of recs-db
        refute_received {:request, _, _, _}, "#{said} sends no request to the service"
      end
    end
  end

  describe "a category's prefix the service answers 404 for, given to projection" do
    test "ends with status 3, giving the status and what the service answered, with and without --proposed and --json" do
      no_projection = fake([], {404, %{"error" => "no projection of kind UC"}})

      for flags <- [[], ["--proposed"], ["--json"], ["--json", "--proposed"]] do
        {code, out} = CLI.run(flags ++ ["projection", "UC"], no_projection)
        said = "projection UC #{Enum.join(flags, " ")} on a service answering 404"

        # IO-178 §3: Exit statuses and streams of recs-db
        assert code == 3, "#{said} ends 3"
        # IO-178 §3: Exit statuses and streams of recs-db
        assert out =~ "404", "#{said} gives the status the service answered"
        # IO-178 §3: Exit statuses and streams of recs-db
        assert out =~ ~s({"error":"no projection of kind UC"}), "#{said} gives what the service answered"
      end
    end
  end

  describe "a service that fails" do
    test "show, propose and check citations end with status 3, saying how the service failed, with and without --json" do
      path = copy("define-a-quote")

      for status <- [500, 503], flags <- [[], ["--json"]], cmd <- [["show", "EX-5"], ["propose", path], ["check", "citations"]] do
        {code, out} = CLI.run(flags ++ cmd, fake([@ex4], {status, %{"error" => "boom"}}))
        said = "#{Enum.join(flags ++ cmd, " ")} on a service answering #{status}"

        # IO-178 §3: Exit statuses and streams of recs-db
        assert code == 3, "#{said} ends 3"
        # IO-178 §3: Exit statuses and streams of recs-db
        assert out =~ "#{status}", "#{said} gives the status the service answered"
        # IO-178 §3: Exit statuses and streams of recs-db
        assert out =~ ~s({"error":"boom"}), "#{said} gives what the service answered"
      end

      # IO-178 §3: Exit statuses and streams of recs-db
      assert_received {:request, :post, "/changes", _}, "propose sent its proposal to the service that failed"
    end
  end

  describe "uses, cites, cited-by and lineage of a record not held" do
    @no_ex99 %{"error" => "no record EX-99"}
    @edge_reads [{"uses", [], [["--all"], ["--as-of", "V"]]}, {"cites", [], [["--all"], ["--as-of", "V"]]},
                 {"cited-by", [], [["--all"], ["--as-of", "V"]]},
                 {"lineage", %{"predecessors" => [], "successors" => []}, [["--as-of", "V"]]}]

    defp not_held do
      fake(
        for {read, empty, _} <- @edge_reads, q <- ["", "?all=true", "?as_of=V"], route <- [
              {{:get, "/records/EX-99" <> if(q == "?all=true", do: "", else: q)}, {404, @no_ex99}},
              {{:get, "/records/EX-99/#{read}#{q}"}, {200, empty}}
            ],
            do: route
      )
    end

    test "ends with status 1, saying no record EX-99, with --all and --as-of where the command reads them" do
      for {read, _, more} <- @edge_reads, flags <- [[] | more] do
        said = Enum.join([read, "EX-99" | flags], " ")

        # IO-178 §1: Exit statuses and streams of recs-db
        # UI-115 §4: The reply that lists a record's edges
        # UI-116 §6: The reply that lists the records with an edge to a record
        # UI-117 §3: The reply that lists the records a record supersedes and its successors
        assert CLI.run([read, "EX-99" | flags], not_held()) == {1, "no record EX-99\n"},
               "#{said} ends 1, saying no record EX-99"
      end
    end

    test "under --json, ends with status 1 and the value the service answered for the record, on one line" do
      for {read, _, more} <- @edge_reads, flags <- [[] | more] do
        said = Enum.join(["--json", read, "EX-99" | flags], " ")

        # IO-179: recs-db's answer under --json
        # IO-178 §1: Exit statuses and streams of recs-db
        assert CLI.run(["--json", read, "EX-99" | flags], not_held()) == {1, ~s({"error":"no record EX-99"}\n)},
               "#{said} ends 1, with the service's answer for EX-99 on one line"
      end
    end
  end

  describe "an answer of no from the service, under --json" do
    @refused %{"refused" => [%{"rule" => "a_proposal_retires_only_a_standing_record", "rows" => [%{"retired" => "EX-4"}]}]}
    @malformed %{"malformed" => [%{"at" => "records[0].kind", "problem" => "is no kind"}]}
    @no_trf99 %{"error" => "no proposal TRF-99"}

    test "show, context, proposal, propose, revise and accept end with status 1 and the value the service answered with, on one line" do
      proposing = copy("define-a-quote")
      revising = copy("revision-replace")

      for {cmd, routes, answer} <- [
            {["show", "EX-99"], [{{:get, "/records/EX-99"}, {404, @no_ex99}}], @no_ex99},
            {["context", "EX-99"], [{{:get, "/records/EX-99/context"}, {404, @no_ex99}}], @no_ex99},
            {["proposal", "TRF-99"], [{{:get, "/proposals/TRF-99"}, {404, @no_trf99}}], @no_trf99},
            {["propose", proposing], [@ex4, {{:post, "/changes"}, {409, @refused}}], @refused},
            {["propose", proposing], [@ex4, {{:post, "/changes"}, {400, @malformed}}], @malformed},
            {["revise", revising], [{{:post, "/changes"}, {409, @refused}}], @refused},
            {["revise", revising], [{{:post, "/changes"}, {400, @malformed}}], @malformed},
            {["accept", "TRF-7"], [{{:post, "/changes"}, {409, @refused}}], @refused}
          ] do
        # IO-179: recs-db's answer under --json
        # IO-178 §1: Exit statuses and streams of recs-db
        assert CLI.run(["--json" | cmd], fake(routes)) == {1, JSON.encode!(answer) <> "\n"},
               "--json #{Enum.join(cmd, " ")} answered #{JSON.encode!(answer)} ends 1, with that value on one line"
      end
    end
  end

  describe "a file not written back, under --json" do
    test "revise ends with status 1, the value the service answered with on one line then the words given without --json, on standard output alone" do
      path = copy("revision-replace")
      words = "TRF-7: Define a quote was revised, and #{path} was left as it was\n"

      err =
        ExUnit.CaptureIO.capture_io(:stderr, fn ->
          # IO-179: recs-db's answer under --json
          # IO-178 §1: Exit statuses and streams of recs-db
          # UI-92 §2: The reply recs-db gives when a proposal is revised
          assert CLI.run(["--json", "revise", path], unwritable_after_post(path, @revised)) == {1, JSON.encode!(@revised) <> "\n" <> words},
                 "--json revise of a file not written back ends 1, with the value the service answered with on one line, then #{inspect(words)}"
        end)

      # IO-178 §1: Exit statuses and streams of recs-db
      assert err == "", "--json revise of a file not written back writes nothing to standard error"
    end

    test "propose ends with status 1, the value the service answered with on one line then a line that is not empty, on standard output alone" do
      path = copy("define-a-quote")

      err =
        ExUnit.CaptureIO.capture_io(:stderr, fn ->
          {code, out} = CLI.run(["--json", "propose", path], unwritable_after_post(path, @made))
          [first | rest] = String.split(out, "\n", parts: 2)
          # IO-178 §1: Exit statuses and streams of recs-db
          assert code == 1, "--json propose of a file not written back ends 1"
          # IO-179: recs-db's answer under --json
          assert first == JSON.encode!(@made), "--json propose of a file not written back gives the value the service answered with on its first line"
          # IO-178 §1: Exit statuses and streams of recs-db
          assert String.trim(Enum.join(rest)) != "", "--json propose of a file not written back gives a second line that is not empty"
        end)

      # IO-178 §1: Exit statuses and streams of recs-db
      assert err == "", "--json propose of a file not written back writes nothing to standard error"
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
        empty = fake([{{:get, "/projections/#{prefix}"}, {200, []}}, {{:get, "/projections/#{prefix}?proposed=true"}, {200, []}}])

        # UI-112 §1: The reply that lists a projection's records
        # DD-54: Category
        # IO-178 §0: Exit statuses and streams of recs-db
        assert CLI.run(["projection", prefix], empty) == {0, "No #{words} stands.\n"},
               "projection #{prefix} finding no record ends 0, saying 'No #{words} stands.'"

        # UI-112 §2: The reply that lists a projection's records
        # DD-54: Category
        # IO-178 §0: Exit statuses and streams of recs-db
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
      # UI-115 §3: The reply that lists a record's edges
      # IO-178 §0: Exit statuses and streams of recs-db
      assert CLI.run(["cites", "EX-36"], held_with_none()) == {0, "EX-36: Loan has no edges.\n"},
             "cites EX-36 finding no edge ends 0, saying 'EX-36: Loan has no edges.'"
    end

    test "cited-by ends with status 0 and says no standing record has an edge to the record, by its name" do
      # UI-116 §3: The reply that lists the records with an edge to a record
      # IO-178 §0: Exit statuses and streams of recs-db
      assert CLI.run(["cited-by", "EX-36"], held_with_none()) == {0, "No standing record has an edge to EX-36: Loan.\n"},
             "cited-by EX-36 finding no edge ends 0, saying 'No standing record has an edge to EX-36: Loan.'"
    end

    test "uses ends with status 0 and says no standing record uses the record, by its name" do
      # UI-116 §4: The reply that lists the records with an edge to a record
      # IO-178 §0: Exit statuses and streams of recs-db
      assert CLI.run(["uses", "EX-36"], held_with_none()) == {0, "No standing record uses EX-36: Loan.\n"},
             "uses EX-36 finding no edge ends 0, saying 'No standing record uses EX-36: Loan.'"
    end

    test "cited-by and uses with --all end with status 0 and say 'No record' in place of 'No standing record'" do
      # UI-116 §3, §5: The reply that lists the records with an edge to a record
      # IO-178 §0: Exit statuses and streams of recs-db
      assert CLI.run(["cited-by", "EX-36", "--all"], held_with_none()) == {0, "No record has an edge to EX-36: Loan.\n"},
             "cited-by EX-36 --all finding no edge ends 0, saying 'No record has an edge to EX-36: Loan.'"

      # UI-116 §4, §5: The reply that lists the records with an edge to a record
      # IO-178 §0: Exit statuses and streams of recs-db
      assert CLI.run(["uses", "EX-36", "--all"], held_with_none()) == {0, "No record uses EX-36: Loan.\n"},
             "uses EX-36 --all finding no edge ends 0, saying 'No record uses EX-36: Loan.'"
    end

    test "lineage of a record that supersedes nothing and that nothing supersedes ends with status 0 and says so" do
      # UI-117 §2: The reply that lists the records a record supersedes and its successors
      # IO-178 §0: Exit statuses and streams of recs-db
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
        # IO-179: recs-db's answer under --json
        # IO-178 §0: Exit statuses and streams of recs-db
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
      fake(for q <- ["renewl+overdew", "renewl+overdew&all=true", "renewl"], do: {{:get, "/search?q=#{q}"}, {200, []}})
    end

    test "ends with status 0 and says no standing record holds any of the words, joined by 'or'" do
      # UI-118 §2: The reply that lists the records a search finds
      # IO-178 §0: Exit statuses and streams of recs-db
      assert CLI.run(["search", "renewl", "overdew"], found_none()) == {0, "No standing record holds renewl or overdew.\n"},
             "search renewl overdew finding no record ends 0, saying 'No standing record holds renewl or overdew.'"
    end

    test "with --all ends with status 0 and says no record holds any of the words" do
      # UI-118 §3: The reply that lists the records a search finds
      # IO-178 §0: Exit statuses and streams of recs-db
      assert CLI.run(["search", "renewl", "overdew", "--all"], found_none()) == {0, "No record holds renewl or overdew.\n"},
             "search renewl overdew --all finding no record ends 0, saying 'No record holds renewl or overdew.'"
    end

    test "for one word ends with status 0 and names the word alone" do
      # UI-118 §2: The reply that lists the records a search finds
      # IO-178 §0: Exit statuses and streams of recs-db
      assert CLI.run(["search", "renewl"], found_none()) == {0, "No standing record holds renewl.\n"},
             "search renewl finding no record ends 0, saying 'No standing record holds renewl.'"
    end

    test "with one argument holding two words names each word, joined by 'or'" do
      # UI-118 §2: The reply that lists the records a search finds
      # IO-178 §0: Exit statuses and streams of recs-db
      assert CLI.run(["search", "renewl overdew"], found_none()) == {0, "No standing record holds renewl or overdew.\n"},
             "search 'renewl overdew' finding no record ends 0, saying 'No standing record holds renewl or overdew.'"
    end

    test "under --json ends with status 0 and the value the service answered with, on one line" do
      # IO-179: recs-db's answer under --json
      # IO-178 §0: Exit statuses and streams of recs-db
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

      # UI-118: The reply that lists the records a search finds
      # UI-118 §1: The reply that lists the records a search finds
      # IO-178 §0: Exit statuses and streams of recs-db
      assert CLI.run(["search", "loan"], fake([{{:get, "/search?q=loan"}, {200, hits}}])) ==
               {0, "EX-3: Renew a loan (at 1, 2, 3a)\nEX-36: Loan\n"},
             "search loan lists 'EX-3: Renew a loan (at 1, 2, 3a)' then 'EX-36: Loan', in the service's order, and ends 0"
    end
  end

  describe "a search whose arguments hold no word" do
    test "ends with status 2, as search with no words does, without asking the service" do
      for words <- [[""], ["  "], ["", " "]], flags <- [[], ["--json"]] do
        said = Enum.join(flags ++ ["search" | Enum.map(words, &inspect/1)], " ")

        # IO-178 §2: Exit statuses and streams of recs-db
        # BR-246: A search finds each record holding any one of its words, whole
        assert CLI.run(flags ++ ["search" | words], fake([], {200, []})) == CLI.run(flags ++ ["search"], fake([])),
               "#{said} ends as search with no words does"
        # IO-178 §2: Exit statuses and streams of recs-db
        # BR-246: A search finds each record holding any one of its words, whole
        assert {2, _} = CLI.run(flags ++ ["search" | words], fake([], {200, []})), "#{said} ends 2"
        # IO-178 §2: Exit statuses and streams of recs-db
        # BR-246: A search finds each record holding any one of its words, whole
        refute_received {:request, _, _, _}, "#{said} sends no request to the service"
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
      # UI-114: The reply that shows a record
      # IO-164: An edge in a record's text
      # SG-31: A record name in a reply recs-db gives
      assert CLI.run(["show", "EX-12"], fake([{{:get, "/records/EX-12"}, {200, @renews_twice}}])) ==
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

    test "show gives each field as '[name of the field]: [value]', the proposal that proposes the record by identifier and title, and an interest with its stakeholder" do
      # UI-114: The reply that shows a record
      # UI-114 §1: The reply that shows a record
      # IO-164: An edge in a record's text
      # SG-34: A proposal named in a reply
      assert CLI.run(["show", "EX-13"], fake([{{:get, "/records/EX-13"}, {200, @renew_a_loan}}])) ==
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

    test "show of a retired record says the reason it was retired on its status line" do
      # UI-114: The reply that shows a record
      # UI-114 §2: The reply that shows a record
      assert CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9"}, {200, @backups_retired}}])) ==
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

      # UI-114 §3: The reply that shows a record
      # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
      refute elem(CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9"}, {200, @backups_retired}}])), 1) =~ "Would be retired by",
             "show EX-9 gives no 'Would be retired by' line for the accepted EXP-8 that retired it"
    end

    test "show of a record an open proposal would retire names the proposal, then (Open)" do
      # UI-114: The reply that shows a record
      # UI-114 §3: The reply that shows a record
      # SG-34: A proposal named in a reply
      assert CLI.run(["show", "EX-4"], fake([{{:get, "/records/EX-4"}, {200, @pub_sub_to_retire}}])) ==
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

    test "cites lists each edge by the section that holds it, its name in lower case, what it names and the sections it means, and the status of what no longer stands" do
      # UI-115: The reply that lists a record's edges
      # UI-115 §1, §2: The reply that lists a record's edges
      # SG-31: A record name in a reply recs-db gives
      assert CLI.run(["cites", "EX-13"], fake([{{:get, "/records/EX-13"}, {200, @renew_a_loan}}, {{:get, "/records/EX-13/cites"}, {200, @renew_a_loan["cites"]}}])) ==
               {0, "1 calls EX-52: Find a loan\n2 cites EX-12 §1: A loan renews twice\n2 uses EX-20: Due date (Superseded)\n2 uses EX-36: Loan\n2a uses EX-36: Loan\nuses EX-36: Loan\n"},
             "cites EX-13 lists '1 calls EX-52: Find a loan', '2 cites EX-12 §1: A loan renews twice', '2 uses EX-20: Due date (Superseded)', '2 uses EX-36: Loan', '2a uses EX-36: Loan' and 'uses EX-36: Loan'"
    end
  end

  describe "a call made wrongly ends 2 with a reply that is not empty" do
    test "an unknown command, a known command given the wrong arguments and a search with no word each end 2 with a reply that is not empty, sending no request" do
      calls = [
        ["frob"],
        ["reject", "UL-20261015-jvrn"],
        ["show"],
        ["show", "EX-4", "EX-5"],
        ["proposals", "TRF-14"],
        ["check", "frob"],
        ["search"],
        ["search", ""],
        ["search", "  ", ""]
      ]

      for args <- calls, flags <- [[], ["--json"]] do
        said = Enum.join(flags ++ Enum.map(args, &inspect/1), " ")

        {status, out} = CLI.run(flags ++ args, fake([], {200, []}))
        # IO-178 §2: Exit statuses and streams of recs-db
        assert status == 2 and out != "", "#{said} ends 2 with a reply that is not empty"
        # IO-178 §2: Exit statuses and streams of recs-db
        refute_received {:request, _, _, _}, "#{said} sends no request to the service"
      end
    end
  end
end
