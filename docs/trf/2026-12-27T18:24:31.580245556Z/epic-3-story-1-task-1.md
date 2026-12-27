---
carried-out: f9eb8ee2ef88fb5fb6d8cc2111649dec1e1ed449
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-small-items, on the branch trf-2026-12-27-small-items, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the patch or the script step N holds; run it as the step says, so that nothing is copied by hand. service/deps is in place, and RECS_RELATE_BIN, exported, names the relate of the main checkout, by its absolute path. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is pushed, merged or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T18:24:31.580245556Z/epic-3-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. Write the tests, for `UI-160 §6, §7, §8: The reply that shows a record`, `UI-161 §1, §2, §3, §4: The reply that says what a check of the citations finds`, `BR-274: A use case leads to each record a proposal adds or would cut off`, `IO-179: recs-db's answer under --json` and `IO-182 §0, §1: Exit statuses and streams of recs-db`, and see them fail: `block 1 >$P/tests.patch; git apply $P/tests.patch; (cd recs_db && mix test)` gives failures in cli_test.exs alone, of show and of check citations, and `(cd service && mix test test/recs_service/led_to_by_test.exs test/recs_service/web_test.exs)` 5 failures.

       diff --git a/recs_db/test/recs_db/cli_test.exs b/recs_db/test/recs_db/cli_test.exs
       index 0398f3f9..bc329dbd 100644
       --- a/recs_db/test/recs_db/cli_test.exs
       +++ b/recs_db/test/recs_db/cli_test.exs
       @@ -36,7 +36,7 @@ defmodule RecsDb.CLITest do
          @asked_version "2026-12-03T09%3A58%3A01.204117350Z"
        
          test "show names the record by its record name, with its status and text" do
       -    {0, out} = CLI.run(["show", "UL-20261015-jvrn"], fake([{{:get, "/records/UL-20261015-jvrn"}, {200, @term}}]))
       +    {0, out} = CLI.run(["show", "UL-20261015-jvrn"], fake([{{:get, "/records/UL-20261015-jvrn?led_to_by=true"}, {200, @term}}]))
            assert out =~ "UL-20261015-jvrn: Term\n"
            assert out =~ "Accepted since 2026-11-28T05:31:13.000000001Z"
            assert out =~ "A word, or a few words."
       @@ -44,7 +44,7 @@ defmodule RecsDb.CLITest do
        
          test "show passes a stamp to read as of" do
            {0, _} = CLI.run(["show", "UL-20261015-jvrn", "--as-of", "2026-11-28T05:31:12.896550442Z"], fake([]) |> always(200, @term))
       -    assert_received {:request, :get, "/records/UL-20261015-jvrn?as_of=2026-11-28T05%3A31%3A12.896550442Z", nil}
       +    assert_received {:request, :get, "/records/UL-20261015-jvrn?as_of=2026-11-28T05%3A31%3A12.896550442Z&led_to_by=true", nil}
          end
        
          test "show cites each cited record by record name with its sections, from the section that cites it" do
       @@ -63,13 +63,13 @@ defmodule RecsDb.CLITest do
        
          test "show writes each edge in the text with the citation of the record it names" do
            s = shown("A reserved book is refused, as [[EX-12 §2]] says.\n", [%{"to" => "EX-12", "title" => "Renew a loan", "sections" => ["2"], "rel" => "CITES"}])
       -    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5"}, {200, s}}]))
       +    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5?led_to_by=true"}, {200, s}}]))
            assert out =~ "A reserved book is refused, as [[EX-12 §2][EX-12 §2: Renew a loan]] says."
          end
        
          test "an edge with no sections is shown with the record name alone" do
            s = shown("See [[EX-7]].\n", [%{"to" => "EX-7", "title" => "Loan", "sections" => [], "rel" => "CITES"}])
       -    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5"}, {200, s}}]))
       +    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5?led_to_by=true"}, {200, s}}]))
            assert out =~ "See [[EX-7][EX-7: Loan]]."
          end
        
       @@ -79,20 +79,20 @@ defmodule RecsDb.CLITest do
            s = shown("The library [[EX-13][lent]] the book, as [[EX-12 §2]] says.\n",
                      [%{"to" => "EX-13", "title" => "Lend", "sections" => [], "rel" => "USES"},
                       %{"to" => "EX-12", "title" => "Renew a loan", "sections" => ["2"], "rel" => "CITES"}])
       -    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5"}, {200, s}}]))
       +    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5?led_to_by=true"}, {200, s}}]))
            assert out =~ "The library [[EX-13][lent]] the book, as [[EX-12 §2][EX-12 §2: Renew a loan]] says."
          end
        
          test "text inside a block is shown as it is" do
            text = "#+begin_src lean\n[[EX-12 §2]]\n#+end_src\n[[EX-12 §2, §3]]\n"
            s = shown(text, [%{"to" => "EX-12", "title" => "Renew a loan", "sections" => ["2", "3"], "rel" => "CITES"}])
       -    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5"}, {200, s}}]))
       +    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5?led_to_by=true"}, {200, s}}]))
            assert out =~ "#+begin_src lean\n[[EX-12 §2]]\n#+end_src\n[[EX-12 §2, §3][EX-12 §2, §3: Renew a loan]]"
          end
        
          test "show --as-of fills in from the edges the service gave as of that version" do
            s = shown("As [[EX-15 §3]] says.\n", [%{"to" => "EX-15", "title" => "Renew a loan again", "sections" => ["3"], "rel" => "CITES"}])
       -    {0, out} = CLI.run(["show", "EX-5", "--as-of", @version], fake([{{:get, "/records/EX-5?as_of=#{@asked_version}"}, {200, s}}]))
       +    {0, out} = CLI.run(["show", "EX-5", "--as-of", @version], fake([{{:get, "/records/EX-5?as_of=#{@asked_version}&led_to_by=true"}, {200, s}}]))
            assert out =~ "As [[EX-15 §3][EX-15 §3: Renew a loan again]] says."
          end
        
       @@ -100,19 +100,19 @@ defmodule RecsDb.CLITest do
        
          test "a citation of a record that is not among the edges is shown as it is" do
            s = shown("See [[EX-9 §1]] and [[EX-7]].\n", [edge("EX-7", "Loan")])
       -    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5"}, {200, s}}]))
       +    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5?led_to_by=true"}, {200, s}}]))
            assert out =~ "See [[EX-9 §1]] and [[EX-7][EX-7: Loan]]."
          end
        
          test "an unclosed block runs to the end of the text, and the text before it is filled" do
            s = shown("Before [[EX-7]].\n#+begin_src lean\n[[EX-7]]\n", [edge("EX-7", "Loan")])
       -    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5"}, {200, s}}]))
       +    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5?led_to_by=true"}, {200, s}}]))
            assert out =~ "Before [[EX-7][EX-7: Loan]].\n#+begin_src lean\n[[EX-7]]\n"
          end
        
          test "show fills the text of a section" do
            s = Map.put(shown("x\n", [edge("EX-7", "Loan")]), "sections", [%{"kind" => "Step", "key" => "1", "text" => "Follow [[EX-7]]", "stakeholder" => nil}])
       -    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5"}, {200, s}}]))
       +    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5?led_to_by=true"}, {200, s}}]))
            assert out =~ "Step 1: Follow [[EX-7][EX-7: Loan]]"
          end
        
       @@ -123,7 +123,7 @@ defmodule RecsDb.CLITest do
                %{"kind" => "Section", "key" => "due", "text" => "the day the book is due back. It has no default.", "stakeholder" => nil}
              ])
        
       -    {0, out} = CLI.run(["show", "IO-5"], fake([{{:get, "/records/IO-5"}, {200, s}}]))
       +    {0, out} = CLI.run(["show", "IO-5"], fake([{{:get, "/records/IO-5?led_to_by=true"}, {200, s}}]))
            # UI-160: The reply that shows a record
            assert out =~
                     ~r/Each loan slip is one line\.\n\n+Section barcode: the book's barcode\. It has no default\.\nSection due: the day the book is due back\. It has no default\.\n\z/,
       @@ -132,7 +132,7 @@ defmodule RecsDb.CLITest do
        
          test "a section holds no space, so a citation with one is shown as it is" do
            s = shown("See [[EX-7 §2 3]].\n", [edge("EX-7", "Loan")])
       -    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5"}, {200, s}}]))
       +    {0, out} = CLI.run(["show", "EX-5"], fake([{{:get, "/records/EX-5?led_to_by=true"}, {200, s}}]))
            assert out =~ "See [[EX-7 §2 3]]."
          end
        
       @@ -999,7 +999,7 @@ defmodule RecsDb.CLITest do
              |> put_in(["record", "title"], "Loan slip")
              |> Map.put("sections", for(p <- slip["sections"], do: Map.put(p, "stakeholder", nil)))
        
       -    {0, out} = CLI.run(["show", "IO-5"], fake([{{:get, "/records/IO-5"}, {200, s}}]))
       +    {0, out} = CLI.run(["show", "IO-5"], fake([{{:get, "/records/IO-5?led_to_by=true"}, {200, s}}]))
            # UI-160: The reply that shows a record
            assert out =~ "Section barcode: the book's barcode. It has no default.\nSection due: the day the book is due back. It has no default.\n",
                   "show writes Section barcode and Section due, each with its text"
       @@ -1498,37 +1498,37 @@ defmodule RecsDb.CLITest do
            assert out =~ "record: UL-bad"
          end
        
       -  # UI-161: The reply that says what a check of the citations finds
       -  test "check citations lists each standing record citing one no longer standing, with its successors" do
       -    rows = [
       -      %{"from" => "UC-20261128-aaaa", "title" => "Rename a term", "section" => "3", "rel" => "CITES", "sections" => ["2"],
       -        "to" => "F-20261014-bhn8", "to_title" => "A superseded record names its successor", "status" => "Superseded",
       -        "successors" => ["F-20261027-jtb9"]}
       -    ]
       -
       -    {1, out} = CLI.run(["check", "citations"], fake([]) |> always(200, rows))
       -    assert out =~ "UC-20261128-aaaa: Rename a term, at 3, cites F-20261014-bhn8 §2: A superseded record names its successor (Superseded; superseded by F-20261027-jtb9)"
       -  end
       -
       -  test "check citations leaves out the section where the whole record holds the edge, and what supersedes where nothing does" do
       -    rows = [
       -      %{"from" => "EX-53", "title" => "The loan screen", "section" => nil, "rel" => "CITES", "sections" => [], "to" => "EX-3", "to_title" => "Renew a loan",
       -        "status" => "Superseded", "successors" => ["EX-15"]},
       -      %{"from" => "EX-5", "title" => "Return a book", "section" => "4", "rel" => "CITES", "sections" => [], "to" => "EX-16",
       -        "to_title" => "Print a receipt for every loan", "status" => "Retired", "successors" => []}
       -    ]
       +  @screen_cites %{"from" => "EX-53", "title" => "The loan screen", "section" => nil, "rel" => "CITES", "sections" => [], "to" => "EX-3", "to_title" => "Renew a loan",
       +                  "status" => "Superseded", "successors" => ["EX-15"]}
       +  @return_cites %{"from" => "EX-5", "title" => "Return a book", "section" => "2", "rel" => "CITES", "sections" => ["4"], "to" => "EX-3", "to_title" => "Renew a loan",
       +                  "status" => "Superseded", "successors" => ["EX-15"]}
       +  @receipt_cited %{"from" => "EX-5", "title" => "Return a book", "section" => "4", "rel" => "CITES", "sections" => [], "to" => "EX-16",
       +                   "to_title" => "Print a receipt for every loan", "status" => "Retired", "successors" => []}
       +  @hold %{"id" => "EX-24", "title" => "Hold"}
       +  @receipt %{"id" => "EX-16", "title" => "Print a receipt for every loan"}
       +  @no_edge "Every standing record cites only standing records.\n"
       +
       +  test "check citations gives a line for each edge to a record that no longer stands, then, after an empty line, one for each record no use case leads to" do
       +    for {edges, not_led_to, status, said} <- [
       +          {[@return_cites, @receipt_cited, @screen_cites], [@receipt, @hold], 1,
       +           "EX-5: Return a book, at 2, cites EX-3 §4: Renew a loan (Superseded; superseded by EX-15)\n" <>
       +             "EX-5: Return a book, at 4, cites EX-16: Print a receipt for every loan (Retired)\n" <>
       +             "EX-53: The loan screen, cites EX-3: Renew a loan (Superseded; superseded by EX-15)\n" <>
       +             "\nNo use case leads to EX-16: Print a receipt for every loan.\nNo use case leads to EX-24: Hold.\n"},
       +          {[@screen_cites], [], 1, "EX-53: The loan screen, cites EX-3: Renew a loan (Superseded; superseded by EX-15)\n\nA use case leads to every standing record.\n"},
       +          {[], [@hold], 1, @no_edge <> "\nNo use case leads to EX-24: Hold.\n"},
       +          {[], [], 0, @no_edge <> "\nA use case leads to every standing record.\n"}
       +        ] do
       +      found = %{"edges" => edges, "not_led_to" => not_led_to}
        
       -    # UI-161 §1, §2: The reply that says what a check of the citations finds
       -    assert CLI.run(["check", "citations"], fake([]) |> always(200, rows)) ==
       -             {1, "EX-53: The loan screen, cites EX-3: Renew a loan (Superseded; superseded by EX-15)\n" <>
       -                   "EX-5: Return a book, at 4, cites EX-16: Print a receipt for every loan (Retired)\n"},
       -           "check citations ends 1 with one line for each edge"
       -  end
       +      # UI-161 §1, §2, §3, §4: The reply that says what a check of the citations finds
       +      # IO-182 §0, §1: Exit statuses and streams of recs-db
       +      assert CLI.run(["check", "citations"], fake([], {200, found})) == {status, said}, "of #{length(edges)} edges and #{length(not_led_to)} records it ends #{status}, each in its line"
        
       -  test "check citations of standing records that cite only standing records says so" do
       -    # UI-161 §3: The reply that says what a check of the citations finds
       -    assert CLI.run(["check", "citations"], fake([]) |> always(200, [])) == {0, "Every standing record cites only standing records.\n"},
       -           "check citations ends 0 with the one line that says so"
       +      # IO-179: recs-db's answer under --json
       +      # IO-182 §0, §1: Exit statuses and streams of recs-db
       +      assert CLI.run(["check", "citations", "--json"], fake([], {200, found})) == {status, JSON.encode!(found) <> "\n"}, "under --json it ends #{status} with the service's answer"
       +    end
          end
        
          defp worktree!(files \\ []) do
       @@ -2006,7 +2006,7 @@ defmodule RecsDb.CLITest do
              revising = copy("revision-replace")
        
              for {cmd, routes, answer} <- [
       -            {["show", "EX-99"], [{{:get, "/records/EX-99"}, {404, @no_ex99}}], @no_ex99},
       +            {["show", "EX-99"], [{{:get, "/records/EX-99?led_to_by=true"}, {404, @no_ex99}}], @no_ex99},
                    {["context", "EX-99"], [{{:get, "/records/EX-99/context"}, {404, @no_ex99}}], @no_ex99},
                    {["proposal", "TRF-99"], [{{:get, "/proposals/TRF-99"}, {404, @no_trf99}}], @no_trf99},
                    {["propose", proposing], [@ex4, {{:post, "/changes"}, {409, @refused}}], @refused},
       @@ -2489,7 +2489,7 @@ defmodule RecsDb.CLITest do
              # UI-160: The reply that shows a record
              # IO-206: An edge in a record's text
              # SG-31: A record name in a reply recs-db gives
       -      assert CLI.run(["show", "EX-12"], fake([{{:get, "/records/EX-12"}, {200, @renews_twice}}])) ==
       +      assert CLI.run(["show", "EX-12"], fake([{{:get, "/records/EX-12?led_to_by=true"}, {200, @renews_twice}}])) ==
                       {0,
                        """
                        EX-12: A loan renews twice
       @@ -2515,11 +2515,55 @@ defmodule RecsDb.CLITest do
                     "show EX-12 gives its name, 'Accepted since', 'Supersedes EX-1', its text with [[EX-11]], an edge written as cited, shown with the citation of the record it names as its description, and [[EX-36][loan]] as it is, 'Example 1: ...', then each edge, one blank line between each part"
            end
        
       +    defp led_to_by(record, leading, status \\ "Accepted") do
       +      shown = Map.merge(@renews_twice, %{"record" => Map.merge(@renews_twice["record"], record), "status" => status, "led_to_by" => leading})
       +      {0, out} = CLI.run(["show", "EX-12"], fake([], {200, shown}))
       +      out |> String.split("\n\n") |> List.last()
       +    end
       +
       +    test "show ends with the use cases nearest to the record, and how many others lead to it" do
       +      renew = %{"id" => "EX-3", "title" => "Renew a loan", "edges" => 1}
       +      return = %{"id" => "EX-5", "title" => "Return a book", "edges" => 1}
       +      further = for n <- 1..4, do: %{"id" => "EX-7#{n}", "title" => "Another", "edges" => 1 + n}
       +
       +      for {leading, said} <- [
       +            {[renew], "Led to by EX-3: Renew a loan\n"},
       +            {[renew, return], "Led to by EX-3: Renew a loan, EX-5: Return a book\n"},
       +            {[renew, return | further], "Led to by EX-3: Renew a loan, EX-5: Return a book and 4 more\n"},
       +            {[], "No use case leads to it.\n"}
       +          ] do
       +        # UI-160 §6, §7: The reply that shows a record
       +        # SG-31: A record name in a reply recs-db gives
       +        assert led_to_by(%{}, leading) == said, "of #{length(leading)} use cases show ends #{inspect(said)}, after an empty line"
       +      end
       +    end
       +
       +    test "show leaves that line out of a term, a bounded context, a record that did not stand, and a use case of a user's goal no other leads to" do
       +      renew = %{"id" => "EX-3", "title" => "Renew a loan", "edges" => 1}
       +
       +      for {record, leading, status} <- [
       +            {%{"kind" => "UL"}, [renew], "Accepted"},
       +            {%{"kind" => "BC"}, [renew], "Accepted"},
       +            {%{}, [], "Superseded"},
       +            {%{}, [], "Proposed"},
       +            {%{"kind" => "UC", "level" => "User goal"}, [], "Accepted"},
       +            {%{"kind" => "UC", "level" => "Summary"}, [], "Accepted"}
       +          ] do
       +        # UI-160 §8: The reply that shows a record
       +        refute led_to_by(record, leading, status) =~ ~r/Led to by|No use case leads/, "show of #{inspect(record)}, #{status}, has no such line"
       +      end
       +
       +      # UI-160 §7, §8: The reply that shows a record
       +      assert {led_to_by(%{"kind" => "UC", "level" => "Subfunction"}, []), led_to_by(%{"kind" => "UC", "level" => "User goal"}, [renew])} ==
       +               {"No use case leads to it.\n", "Led to by EX-3: Renew a loan\n"},
       +             "a subfunction no use case leads to, and a user's goal one leads to, have it"
       +    end
       +
            test "show gives each field as '[name of the field]: [value]', the proposal that proposes the record by identifier and title, and an interest with its stakeholder" do
              # UI-160: The reply that shows a record
              # IO-206: An edge in a record's text
              # SG-34: A proposal named in a reply
       -      assert CLI.run(["show", "EX-13"], fake([{{:get, "/records/EX-13"}, {200, @renew_a_loan}}])) ==
       +      assert CLI.run(["show", "EX-13"], fake([{{:get, "/records/EX-13?led_to_by=true"}, {200, @renew_a_loan}}])) ==
                       {0,
                        """
                        EX-13: Renew a loan
       @@ -2568,7 +2612,7 @@ defmodule RecsDb.CLITest do
        
            test "show of a retired record gives the reason without the line end that ends it" do
              retired = put_in(@backups_retired, ["history", Access.at(2), "reason"], "Nightly backups are no longer promised,\nand none is made.\n")
       -      {0, out} = CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9"}, {200, retired}}]))
       +      {0, out} = CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9?led_to_by=true"}, {200, retired}}]))
        
              # UI-160 §2: The reply that shows a record
              assert out =~ "Retired since 2026-12-03T09:58:01.204117350Z: Nightly backups are no longer promised,\nand none is made.\n\n** Context\n",
       @@ -2577,7 +2621,7 @@ defmodule RecsDb.CLITest do
        
            test "show of a retired record says the reason it was retired on its status line" do
              # UI-160 §2: The reply that shows a record
       -      assert CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9"}, {200, @backups_retired}}])) ==
       +      assert CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9?led_to_by=true"}, {200, @backups_retired}}])) ==
                       {0,
                        """
                        EX-9: Back up the loans every night
       @@ -2598,13 +2642,13 @@ defmodule RecsDb.CLITest do
        
              # UI-160 §3: The reply that shows a record
              # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
       -      refute elem(CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9"}, {200, @backups_retired}}])), 1) =~ "Would be retired by",
       +      refute elem(CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9?led_to_by=true"}, {200, @backups_retired}}])), 1) =~ "Would be retired by",
                     "show EX-9 gives no 'Would be retired by' line for the accepted EXP-8 that retired it"
            end
        
            test "show of a superseded F record gives a line 'Requirement [key]: [text of the section]' for each of its Requirement sections, in the record's order" do
              # UI-160: The reply that shows a record
       -      assert CLI.run(["show", "F-1"], fake([{{:get, "/records/F-1"}, {200, @lending_superseded}}])) ==
       +      assert CLI.run(["show", "F-1"], fake([{{:get, "/records/F-1?led_to_by=true"}, {200, @lending_superseded}}])) ==
                       {0,
                        """
                        F-1: Lend a book
       @@ -2624,7 +2668,7 @@ defmodule RecsDb.CLITest do
            test "show of a record an open proposal would retire names the proposal, then (Open)" do
              # UI-160 §3: The reply that shows a record
              # SG-34: A proposal named in a reply
       -      assert CLI.run(["show", "EX-4"], fake([{{:get, "/records/EX-4"}, {200, @pub_sub_to_retire}}])) ==
       +      assert CLI.run(["show", "EX-4"], fake([{{:get, "/records/EX-4?led_to_by=true"}, {200, @pub_sub_to_retire}}])) ==
                       {0,
                        """
                        EX-4: Use pub/sub for overdue notices
       @@ -2651,7 +2695,7 @@ defmodule RecsDb.CLITest do
        
                # UI-160: The reply that shows a record
                # IO-182 §0: Exit statuses and streams of recs-db
       -        assert CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9"}, {200, ended}}])) ==
       +        assert CLI.run(["show", "EX-9"], fake([{{:get, "/records/EX-9?led_to_by=true"}, {200, ended}}])) ==
                         {0,
                          """
                          EX-9: Back up the loans every night
       @@ -2700,7 +2744,7 @@ defmodule RecsDb.CLITest do
              # UI-160: The reply that shows a record
              # ADR-193 §Decision: Migrate the records once, in place
              # IO-182 §0: Exit statuses and streams of recs-db
       -      assert CLI.run(["show", "EX-12"], fake([{{:get, "/records/EX-12"}, {200, @renews_twice_renumbered}}])) == {0, @renews_twice_reply},
       +      assert CLI.run(["show", "EX-12"], fake([{{:get, "/records/EX-12?led_to_by=true"}, {200, @renews_twice_renumbered}}])) == {0, @renews_twice_reply},
                     "show EX-12, its record holding former_id EX-20261201-k3v9, gives no 'former_id:' line, its other lines as before, and ends 0"
            end
        
       @@ -2710,7 +2754,7 @@ defmodule RecsDb.CLITest do
              # UI-160 §5: The reply that shows a record
              # ADR-193 §Decision: Migrate the records once, in place
              # IO-182 §0: Exit statuses and streams of recs-db
       -      assert CLI.run(["show", "EX-20261201-k3v9"], fake([{{:get, "/records/EX-20261201-k3v9"}, {200, shown}}])) ==
       +      assert CLI.run(["show", "EX-20261201-k3v9"], fake([{{:get, "/records/EX-20261201-k3v9?led_to_by=true"}, {200, shown}}])) ==
                       {0, "EX-20261201-k3v9 was renumbered EX-12: A loan renews twice.\n" <> @renews_twice_reply},
                     "show EX-20261201-k3v9 opens 'EX-20261201-k3v9 was renumbered EX-12: A loan renews twice.', then gives the reply of show EX-12 with no 'former_id:' line, and ends 0"
            end
       @@ -3206,6 +3250,9 @@ defmodule RecsDb.CLITest do
              end
            end
        
       +    defp nothing_found(["check", "citations" | _]), do: %{"edges" => [], "not_led_to" => []}
       +    defp nothing_found(_args), do: []
       +
            defp taking_as_of, do: for({args, taken} <- calls(), "--as-of" in taken, do: args)
        
            defp paths_asked do
       @@ -3285,7 +3332,7 @@ defmodule RecsDb.CLITest do
        
                # UI-126: The reply recs-db gives when it is called wrongly
                # IO-182 §0: Exit statuses and streams of recs-db
       -        assert CLI.run(["--json" | args], fake([], {200, []})) == {0, "[]\n"}, "#{said} ends 0 with the service's answer"
       +        assert CLI.run(["--json" | args], fake([], {200, nothing_found(args)})) == {0, JSON.encode!(nothing_found(args)) <> "\n"}, "#{said} ends 0 with the service's answer"
                # UI-126: The reply recs-db gives when it is called wrongly
                assert [_ | _] = asked_for = paths_asked(), "#{said} asks the service"
                # UI-126: The reply recs-db gives when it is called wrongly
       @@ -3295,7 +3342,7 @@ defmodule RecsDb.CLITest do
        
            test "which the list gives a command that reads are sent to the service" do
              calls = [
       -        {["show", "EX-5", "--as-of", @version], "/records/EX-5?as_of=#{@asked_version}"},
       +        {["show", "EX-5", "--as-of", @version], "/records/EX-5?as_of=#{@asked_version}&led_to_by=true"},
                {["search", "loan", "--all"], "/search?q=loan&all=true&nearest=true"},
                {["search", "loan", "--limit", "5"], "/search?q=loan&limit=5&nearest=true"},
                {["search", "loan", "--as-of", @version], "/search?q=loan&as_of=#{@asked_version}&nearest=true"},
       @@ -3317,7 +3364,7 @@ defmodule RecsDb.CLITest do
        
                # UI-126: The reply recs-db gives when it is called wrongly
                # IO-182 §0: Exit statuses and streams of recs-db
       -        assert CLI.run(["--json" | args], fake([], {200, []})) == {0, "[]\n"}, "#{said} ends 0 with the service's answer"
       +        assert CLI.run(["--json" | args], fake([], {200, nothing_found(args)})) == {0, JSON.encode!(nothing_found(args)) <> "\n"}, "#{said} ends 0 with the service's answer"
                # UI-126: The reply recs-db gives when it is called wrongly
                assert_received {:request, :get, ^path, nil}, "#{said} asks the service for #{path}"
              end
       diff --git a/service/test/recs_service/led_to_by_test.exs b/service/test/recs_service/led_to_by_test.exs
       new file mode 100644
       index 00000000..404e27d0
       --- /dev/null
       +++ b/service/test/recs_service/led_to_by_test.exs
       @@ -0,0 +1,91 @@
       +defmodule RecsService.LedToByTest do
       +  use RecsService.RelateCase, async: false
       +
       +  alias RecsService.Reads
       +
       +  setup %{conn: c}, do: seed_bounded_context(c)
       +
       +  defp lending!(w) do
       +    standing!(
       +      w,
       +      [
       +        draft("UC", "?lend", %{"title" => "Lend a book", "text" => "1. The librarian [[?check][checks the card]].\n",
       +                               "sections" => [%{"kind" => "Step", "key" => "1", "text" => "The librarian [[?check][checks the card]]."}],
       +                               "cites" => [%{"to" => "?check", "rel" => "CALLS", "from" => "1"}]}),
       +        draft("UC", "?check", %{"title" => "Check a card", "text" => "A card is as [[?rule]] gives.", "fields" => %{"level" => "Subfunction"}, "cites" => [%{"to" => "?rule"}]}),
       +        draft("BR", "?rule", %{"title" => "A card lasts a year", "text" => "Rule: A [[?card][card]] lasts a year, as [[?dates]] gives.",
       +                               "cites" => [%{"to" => "?dates"}, %{"to" => "?card", "rel" => "USES"}]}),
       +        draft("ADR", "?dates", %{"title" => "Count a year in days"}),
       +        term("?card", %{"title" => "Card"})
       +      ],
       +      source: "?lend"
       +    )
       +  end
       +
       +  defp leading(c, id, opts \\ []), do: for(u <- Reads.led_to_by(c, id, opts), do: {u["title"], u["edges"]})
       +
       +  test "each use case from which a chain of edges leads to a record is given with the edges of the shortest, the nearest first", %{writer: w, conn: c} do
       +    ids = lending!(w)
       +
       +    for {handle, use_cases} <- [
       +          {"?rule", [{"Check a card", 1}, {"Lend a book", 2}]},
       +          {"?dates", [{"Check a card", 2}, {"Lend a book", 3}]},
       +          {"?card", [{"Check a card", 2}, {"Lend a book", 3}]},
       +          {"?check", [{"Lend a book", 1}]},
       +          {"?lend", []}
       +        ] do
       +      # UI-160 §6: The reply that shows a record
       +      # BR-274 §1: A use case leads to each record a proposal adds or would cut off
       +      assert leading(c, ids[handle]) == use_cases, "of #{handle}"
       +    end
       +  end
       +
       +  test "of two chains the shorter counts, and use cases as near come in the order of their identifiers", %{writer: w, conn: c} do
       +    ids = lending!(w)
       +    standing!(w, [draft("UC", "?fine", %{"title" => "Fine a late book", "text" => "As [[#{ids["?dates"]}]] and [[#{ids["?rule"]}]] give.",
       +                                         "cites" => [%{"to" => ids["?dates"]}, %{"to" => ids["?rule"]}]})])
       +
       +    # UI-160: The reply that shows a record
       +    # DD-63: Identifier
       +    assert {leading(c, ids["?dates"]), leading(c, ids["?rule"])} ==
       +             {[{"Fine a late book", 1}, {"Check a card", 2}, {"Lend a book", 3}], [{"Check a card", 1}, {"Fine a late book", 1}, {"Lend a book", 2}]},
       +           "Fine a late book leads to the decision by its own edge, and is as near to the rule as Check a card"
       +  end
       +
       +  test "a record is led to by the use cases that led to it at the version asked for, and by none where it did not stand", %{writer: w, conn: c} do
       +    ids = lending!(w)
       +    [%{"at" => before}] = Enum.filter(elem(Reads.show(c, ids["?rule"]), 1).history, &(&1["status"] == "Accepted"))
       +
       +    new = draft("BR", "?new", %{"title" => "A card lasts two years", "text" => "Rule: A card lasts two years.", "supersedes" => [ids["?rule"]]})
       +    move = %{"record" => ids["?check"], "edge" => %{"to" => ids["?rule"], "rel" => "CITES"}, "successor" => "?new", "sections" => []}
       +    keep = draft("UC", "?keep", %{"title" => "Keep a card", "text" => "A [[#{ids["?card"]}][card]], as [[#{ids["?dates"]}]] gives.",
       +                                  "cites" => [%{"to" => ids["?card"], "rel" => "USES"}, %{"to" => ids["?dates"]}]})
       +    %{"?new" => new_id} = standing!(w, [new, keep], moves: [move], source: "?new")
       +
       +    # UI-160 §8: The reply that shows a record
       +    # ADR-191 §Consequences: Keep a node for each move of an edge
       +    assert {leading(c, ids["?rule"]), leading(c, new_id), leading(c, ids["?rule"], as_of: before), leading(c, new_id, as_of: before)} ==
       +             {[], [{"Check a card", 1}, {"Lend a book", 2}], [{"Check a card", 1}, {"Lend a book", 2}], []},
       +           "the edge that moved leads to the successor now, and to the rule it superseded before"
       +
       +    # UI-160: The reply that shows a record
       +    assert leading(c, ids["?dates"]) == [{"Keep a card", 1}], "the superseded rule's edges lead nowhere"
       +  end
       +
       +  test "a standing record no use case leads to is named, and a use case only where it is of no user's goal and none calls it", %{writer: w, conn: c} do
       +    ids = lending!(w)
       +    before = Reads.not_led_to(c)
       +
       +    for {id, kind, n} <- [{"ADR-90", "ADR", 90}, {"UC-90", "UC", 91}, {"UL-90", "UL", 92}] do
       +      seed_record(c, id, kind, n)
       +      seed_status(c, id, "Accepted", n)
       +    end
       +
       +    # UI-161 §4: The reply that says what a check of the citations finds
       +    # BR-274 §2: A use case leads to each record a proposal adds or would cut off
       +    assert Enum.map(Reads.not_led_to(c), & &1["id"]) -- Enum.map(before, & &1["id"]) == ["UL-90", "UC-90", "ADR-90"], "in the order of their identifiers"
       +
       +    # UI-161: The reply that says what a check of the citations finds
       +    assert Enum.map(before, & &1["id"]) -- Map.values(ids) == Enum.map(before, & &1["id"]), "every record of the lending is led to"
       +  end
       +end
       diff --git a/service/test/recs_service/web_test.exs b/service/test/recs_service/web_test.exs
       index 837c834e..58240b9c 100644
       --- a/service/test/recs_service/web_test.exs
       +++ b/service/test/recs_service/web_test.exs
       @@ -94,7 +94,7 @@ defmodule RecsService.WebTest do
                     call(ctx, :get, "/records/BR-1/context")
        
            assert {200, [%{"id" => "UL-1"}]} = call(ctx, :get, "/search?q=term")
       -    assert {200, []} = call(ctx, :get, "/checks/citations")
       +    assert {200, %{"edges" => [], "not_led_to" => []}} = call(ctx, :get, "/checks/citations")
          end
        
          test "an identifier no record or proposal holds, asked for percent-encoded, is said as the identifier asked for", ctx do

2. The service walks the chains outside Relate, over one query for every standing record with the records its edges name; recs-db asks for the use cases with show alone, as `?led_to_by=true`, and check citations answers an object of edges and not_led_to. Each for the records of step 1, with the measurement in the knowledge base: `block 2 >$P/code.patch; git apply $P/code.patch; (cd recs_db && mix test)` and `(cd service && mix test)` give no failure.

       diff --git a/docs/knowledge-base/relate-gives-every-standing-record-of-279-with-the-records-its-edges-name-in-18-ms-and-asked-backwards-from-one-record-takes-from-3-to-170.org b/docs/knowledge-base/relate-gives-every-standing-record-of-279-with-the-records-its-edges-name-in-18-ms-and-asked-backwards-from-one-record-takes-from-3-to-170.org
       new file mode 100644
       index 00000000..c3ae84de
       --- /dev/null
       +++ b/docs/knowledge-base/relate-gives-every-standing-record-of-279-with-the-records-its-edges-name-in-18-ms-and-asked-backwards-from-one-record-takes-from-3-to-170.org
       @@ -0,0 +1,65 @@
       +#+TITLE: Relate gives every standing record of 279, with the records its edges name, in 18 ms, and asked backwards from one record takes from 3 to 170
       +
       +*What it establishes.* Which use cases lead to a record is found on this
       +system's own records store either by one query that gives each standing record
       +and the records its edges name, walked outside Relate, or by asking Relate for
       +the records with an edge to one, then for those with an edge to these, until
       +there are no more. The first takes the same for every record. The second takes
       +as long as many records lead there: less than the first for most, and ten
       +times as long for a term that nearly every record uses.
       +
       +*On the sources.* A run on 2026-12-27 on Linux, of Boltx 0.0.6 against
       +=relate serve= 1.2.0, on a clone of =records/store= as of TRF-269, with 1,464
       +records, 279 of them standing; the machine was in other use, its load near 25 on 16
       +threads. Each time is the middle one of seven, after a first run. =R= names
       +=.relate/bin/relate=, =store= the clone, and the script, =edges.exs=, was run from
       +=service/=.
       +
       +#+begin_src sh
       +$R serve --database store --bolt 18377 --auth none &
       +mix run --no-start edges.exs 18377
       +#+end_src
       +
       +#+begin_src elixir
       +Logger.configure(level: :none)
       +{:ok, _} = Application.ensure_all_started(:boltx)
       +[port] = System.argv()
       +{:ok, c} = Boltx.start_link(uri: "bolt://127.0.0.1:#{port}", auth: [username: "neo4j", password: "none"], pool_size: 1)
       +ask = fn cypher, params -> Boltx.query!(c, cypher, params).results end
       +edges = "[:CITES|USES|CALLS|IMPORTS|BELONGS_TO]"
       +
       +time = fn name, f ->
       +  f.()
       +  [_, _, _, middle | _] = Enum.sort(for _ <- 1..7, do: elem(:timer.tc(f), 0))
       +  IO.puts("#{name}: #{Float.round(middle / 1000, 1)} ms, #{f.()} records")
       +end
       +
       +whole = """
       +MATCH (r:Record)-[:STATUS_CHANGE]->(s:StatusChange) WITH r, s ORDER BY s.at DESC
       +WITH r, head(collect(s.status)) AS status WHERE status = 'Accepted'
       +OPTIONAL MATCH (r)-[:HAS_SECTION*0..1]->()-#{edges}->(t:Record)
       +RETURN r.id AS id, collect(DISTINCT t.id) AS to
       +"""
       +
       +back = """
       +UNWIND $from AS id MATCH (:Record {id: id})<-#{edges}-()<-[:HAS_SECTION*0..1]-(r:Record)
       +CALL (r) { MATCH (r)-[:STATUS_CHANGE]->(s:StatusChange) RETURN s.status AS status ORDER BY s.at DESC LIMIT 1 }
       +WITH r, status WHERE status = 'Accepted' RETURN DISTINCT r.id AS id
       +"""
       +
       +walk = fn walk, from, seen ->
       +  next = for(%{"id" => id} <- ask.(back, %{from: from}), id not in seen, do: id)
       +  if next == [], do: length(seen), else: walk.(walk, next, seen ++ next)
       +end
       +
       +time.("every standing record and the records its edges name", fn -> length(ask.(whole, %{})) end)
       +for id <- ~w(BR-274 IO-206 ADR-176 UL-141), do: time.("the standing records that lead to #{id}, asked one edge further at a time", fn -> walk.(walk, [id], [id]) end)
       +#+end_src
       +
       +#+begin_example
       +every standing record and the records its edges name: 18.2 ms, 279 records
       +the standing records that lead to BR-274, asked one edge further at a time: 2.6 ms, 12 records
       +the standing records that lead to IO-206, asked one edge further at a time: 6.5 ms, 55 records
       +the standing records that lead to ADR-176, asked one edge further at a time: 16.2 ms, 123 records
       +the standing records that lead to UL-141, asked one edge further at a time: 171.2 ms, 267 records
       +#+end_example
       diff --git a/recs_db/lib/recs_db/cli.ex b/recs_db/lib/recs_db/cli.ex
       index ed96f207..c364a8fa 100644
       --- a/recs_db/lib/recs_db/cli.ex
       +++ b/recs_db/lib/recs_db/cli.ex
       @@ -181,7 +181,8 @@ defmodule RecsDb.CLI do
          defp options([cmd | _]), do: Map.get(@options, cmd, [])
          defp options([]), do: []
        
       -  defp command(["show", id], f, http), do: get(http, "/records/#{seg(id)}", f, read_q(f), &show/1)
       +  # UI-160 §6: The reply that shows a record
       +  defp command(["show", id], f, http), do: get(http, "/records/#{seg(id)}", f, read_q(f) ++ [{"led_to_by", true}], &show/1)
        
          defp command(["search" | given], f, http) when given != [] do
            if words(given) == [] do
       @@ -330,13 +331,21 @@ defmodule RecsDb.CLI do
          defp command(["proposal", trf], f, http) when not is_map_key(f, :file),
            do: get(http, "/proposals/#{seg(trf)}", f, [], &proposal/1)
        
       -  # UI-161 §3: The reply that says what a check of the citations finds
       +  # UI-161 §3, §4: The reply that says what a check of the citations finds
       +  # IO-182 §0, §1: Exit statuses and streams of recs-db
          defp command(["check", "citations"], f, http) do
            case http.(:get, path("/checks/citations", read_q(f)), nil) do
       -      {:ok, 200, rows} when is_map_key(f, :json) -> {if(rows == [], do: 0, else: 1), JSON.encode!(rows) <> "\n"}
       -      {:ok, 200, []} -> {0, "Every standing record cites only standing records.\n"}
       -      {:ok, 200, rows} -> {1, lines(rows, &stale/1)}
       -      other -> failed(other, f)
       +      {:ok, 200, %{"edges" => edges, "not_led_to" => not_led_to} = found} ->
       +        said =
       +          [
       +            if(edges == [], do: "Every standing record cites only standing records.\n", else: lines(edges, &stale/1)),
       +            if(not_led_to == [], do: "A use case leads to every standing record.\n", else: lines(not_led_to, &"No use case leads to #{name(&1["id"], &1["title"])}."))
       +          ]
       +
       +        {if(edges == [] and not_led_to == [], do: 0, else: 1), if(is_map_key(f, :json), do: JSON.encode!(found) <> "\n", else: Enum.join(said, "\n"))}
       +
       +      other ->
       +        failed(other, f)
            end
          end
        
       @@ -679,13 +688,31 @@ defmodule RecsDb.CLI do
              # UI-160: The reply that shows a record
              text.(unended(r["text"])),
              if(s["sections"] != [], do: ["", for(p <- s["sections"], do: section(p, text))], else: []),
       -      if(s["cites"] != [], do: ["", for(c <- s["cites"], do: cited(c))], else: [])
       +      if(s["cites"] != [], do: ["", for(c <- s["cites"], do: cited(c))], else: []),
       +      led_to_by(s)
            ]
            |> List.flatten()
            |> Enum.join("\n")
            |> Kernel.<>("\n")
          end
        
       +  # UI-160 §8: The reply that shows a record
       +  defp led_to_by(%{"status" => status}) when status != "Accepted", do: []
       +  defp led_to_by(%{"record" => %{"kind" => kind}}) when kind in ~w(UL BC), do: []
       +  defp led_to_by(%{"led_to_by" => [], "record" => %{"kind" => "UC", "level" => level}}) when level in ["User goal", "Summary"], do: []
       +  # UI-160 §7: The reply that shows a record
       +  defp led_to_by(%{"led_to_by" => []}), do: ["", "No use case leads to it."]
       +
       +  # UI-160 §6: The reply that shows a record
       +  # SG-31: A record name in a reply recs-db gives
       +  defp led_to_by(%{"led_to_by" => [%{"edges" => fewest} | _] = leading}) do
       +    {nearest, others} = Enum.split_while(leading, &(&1["edges"] == fewest))
       +    more = if others == [], do: "", else: " and #{length(others)} more"
       +    ["", "Led to by " <> Enum.map_join(nearest, ", ", &name(&1["id"], &1["title"])) <> more]
       +  end
       +
       +  defp led_to_by(_shown), do: []
       +
          # UI-160 §3: The reply that shows a record
          defp proposed_by(%{"rel" => "RETIRES", "status" => nil} = q), do: ["Would be retired by " <> name(q["id"], q["title"]) <> " (Open)"]
          # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
       diff --git a/service/lib/recs_service/reads.ex b/service/lib/recs_service/reads.ex
       index c3aa576e..ddf14c38 100644
       --- a/service/lib/recs_service/reads.ex
       +++ b/service/lib/recs_service/reads.ex
       @@ -505,6 +505,64 @@ defmodule RecsService.Reads do
            %{predecessors: predecessors, successors: successors}
          end
        
       +  # UI-160 §6: The reply that shows a record
       +  # BR-274: A use case leads to each record a proposal adds or would cut off
       +  def led_to_by(conn, id, opts \\ []) do
       +    standing = standing_edges(conn, opts)
       +    held_by = for {from, r} <- standing, to <- r["to"], reduce: %{}, do: (held -> Map.update(held, to, [from], &[from | &1]))
       +
       +    if(standing[id], do: chains([id], held_by, %{id => 0}, 1), else: %{})
       +    |> Enum.filter(fn {from, edges} -> edges > 0 and standing[from]["kind"] == "UC" end)
       +    |> Enum.sort_by(fn {from, edges} -> {edges, Ordering.key(from)} end)
       +    |> Enum.map(fn {from, edges} -> %{"id" => from, "title" => standing[from]["title"], "edges" => edges} end)
       +  end
       +
       +  # UI-161 §4: The reply that says what a check of the citations finds
       +  # BR-274: A use case leads to each record a proposal adds or would cut off
       +  def not_led_to(conn, opts \\ []) do
       +    standing = standing_edges(conn, opts)
       +    use_cases = for {id, %{"kind" => "UC"}} <- standing, do: id
       +    reached = chains(use_cases, Map.new(standing, fn {id, r} -> {id, r["to"]} end), Map.new(use_cases, &{&1, 0}), 1)
       +    led = for {from, _} <- reached, to <- standing[from]["to"], into: MapSet.new(), do: to
       +
       +    for {id, r} <- standing, not (r["kind"] == "UC" and r["level"] in ["User goal", "Summary"]), id not in led do
       +      %{"id" => id, "title" => r["title"]}
       +    end
       +    |> Enum.sort_by(&Ordering.key(&1["id"]))
       +  end
       +
       +  defp chains([], _next, found, _edges), do: found
       +
       +  defp chains(from, next, found, edges) do
       +    reached = for(f <- from, to <- Map.get(next, f, []), not is_map_key(found, to), do: to) |> Enum.uniq()
       +    chains(reached, next, Map.merge(found, Map.new(reached, &{&1, edges})), edges + 1)
       +  end
       +
       +  # docs/knowledge-base/relate-gives-every-standing-record-of-279-with-the-records-its-edges-name-in-18-ms-and-asked-backwards-from-one-record-takes-from-3-to-170.org: Relate gives every standing record of 279, with the records its edges name, in 18 ms, and asked backwards from one record takes from 3 to 170
       +  defp standing_edges(conn, opts) do
       +    standing =
       +      rows(
       +        conn,
       +        """
       +        MATCH (r:Record)-[:STATUS_CHANGE]->(s:StatusChange) WHERE s.at <= datetime($p)
       +        WITH r, s ORDER BY s.at DESC
       +        WITH r, head(collect(s.status)) AS status WHERE status = 'Accepted'
       +        OPTIONAL MATCH (r)-[:HAS_SECTION*0..1]->()-[e]->(t:Record) WHERE type(e) IN $rels
       +        RETURN r.id AS id, r.title AS title, r.kind AS kind, r.level AS level, [x IN collect(DISTINCT t.id) WHERE x IS NOT NULL] AS to
       +        """,
       +        %{p: p(opts), rels: @citing}
       +      )
       +      |> Map.new(&{&1["id"], &1})
       +
       +    turned =
       +      for {id, moves} <- moves_after(conn, opts, :all), is_map_key(standing, id), into: standing do
       +        {edges, _} = turned(conn, id, opts, moves, state(conn, id))
       +        {id, Map.put(standing[id], "to", edges |> Enum.map(& &1["to"]) |> Enum.uniq())}
       +      end
       +
       +    Map.new(turned, fn {id, r} -> {id, Map.update!(r, "to", fn to -> Enum.filter(to, &is_map_key(standing, &1)) end)} end)
       +  end
       +
          # DD-63: Identifier
          # UI-161: The reply that says what a check of the citations finds
          def check_citations(conn, opts \\ []) do
       diff --git a/service/lib/recs_service/web.ex b/service/lib/recs_service/web.ex
       index 26d0455d..82aa83c3 100644
       --- a/service/lib/recs_service/web.ex
       +++ b/service/lib/recs_service/web.ex
       @@ -63,8 +63,11 @@ defmodule RecsService.Web do
            {id, former} = Reads.resolve(o.relate, id)
        
            case Reads.show(o.relate, id, read_opts(conn)) do
       -      {:ok, shown} when is_nil(former) -> reply(conn, 200, shown)
       -      {:ok, shown} -> reply(conn, 200, Map.put(shown, :renumbered_from, former))
       +      {:ok, shown} ->
       +        # UI-160 §6: The reply that shows a record
       +        shown = if conn.query_params["led_to_by"] in ~w(1 true), do: Map.put(shown, :led_to_by, Reads.led_to_by(o.relate, id, read_opts(conn))), else: shown
       +        reply(conn, 200, if(former, do: Map.put(shown, :renumbered_from, former), else: shown))
       +
              :not_found -> reply(conn, 404, %{"error" => "no record #{id}"})
            end
          end
       @@ -158,8 +161,11 @@ defmodule RecsService.Web do
            end
          end
        
       -  defp route(conn, "GET", ["checks", "citations"], o),
       -    do: reply(conn, 200, Reads.check_citations(o.relate, read_opts(conn)))
       +  # UI-161: The reply that says what a check of the citations finds
       +  defp route(conn, "GET", ["checks", "citations"], o) do
       +    opts = read_opts(conn)
       +    reply(conn, 200, %{edges: Reads.check_citations(o.relate, opts), not_led_to: Reads.not_led_to(o.relate, opts)})
       +  end
        
          # UC-281 §8, §8b, §8c: Agree to a proposal
          # UI-150: The reply that says whether the copy holds a record change the records store lacks

3. See it on the system's own records, on a clone: `block 3 >$P/own.exs; bash -c 'mkdir $P/copy && git archive HEAD records/store | tar -x -C $P/copy && cd $P/copy/records/store && echo "CYPHERLITE-LOCK-v1 root" >.cypherlite.lock && echo "CYPHERLITE-LOCK-v1 wal" >wal/.cypherlite.lock && $RECS_RELATE_BIN clone $P/copy/records/store $P/store' && (cd service && mix run --no-start $P/own.exs $P/store)` says UL-114 and ADR-177, and no other unless a record accepted since is one, then a time under 100 ms for each record.

       [store] = System.argv()
       {:ok, _} = Application.ensure_all_started(:boltx)
       alias RecsService.{Reads, RelateProcess}

       RelateProcess.while_held(store, fn c ->
         for r <- Reads.not_led_to(c), do: IO.puts("No use case leads to #{r["id"]}: #{r["title"]}.")

         for id <- ~w(BR-274 IO-206 UL-141 ADR-176) do
           Reads.led_to_by(c, id)
           {time, use_cases} = :timer.tc(fn -> Reads.led_to_by(c, id) end)
           IO.puts("#{id}: #{length(use_cases)} use cases, #{div(time, 1000)} ms")
         end
       end)

4. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 4 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add service recs_db docs/knowledge-base
       git commit -q -m "recs-db: show says which use cases lead to a record, and check citations which record none leads to (UI-160, UI-161)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out: false$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: what leads to a record, epic 3, user story 1, task 1 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
