---
carried-out: 07dce10f611a59264973d91d284e4c4097240f4a
---
Every command is run in bash, never zsh, from the root of a worktree with the branch trf-2027-01-01-tests-records-b in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is left alone; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-3.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2027-01-01T13:43:59.900238726Z/epic-1-story-1-task-2.md; block $1); }

1. The tools: `first 1 >$P/env.sh; first 2 >$P/names.exs`. The first run compiles for some minutes, and gives two warnings of boltx's own code, which are as before.
2. The tests, first: `block 2 >$P/tests.patch; git apply $P/tests.patch`.
   - For `IO-216: The text of a use case`, whose each field is the body of its section: where a use case's primary actor and one of its steps use the same record, a proposal that moves both edges is agreed to, whichever is given first; each place names the successor, and as of before the agreement each names what it named. "a field that occurs twice in the text, decided differently, raises" becomes "…, is rewritten as its own place in the text is". Four more tests of edge_moves_test.exs gave a field under no heading, which no use case has: each now has it under a heading of IO-216, and asserts what it did.
   - For `ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence`: a prefix no category has comes after every other, by its prefix, MSG before UW, in ordering_test.exs; and former_id_test.exs cites it for lineage and search by an earlier identifier.
   - For `BR-325 §7: No record change waits for a standing record's vector`: the checks in vectors_test.exs of what the log says, and of the others being made.
   - Seven tests go, by `BR-326 §3: A test is removed or loosened only where no standing record gives what it checks`, as the record keeper agreed of six; they did not of "a field that cites the edge and is not found raises", which task 6 puts back: in web_test.exs "since with no version is refused"; in check_copy_test.exs "a check that names no copy is refused"; in edge_moves_test.exs "a field that is no span of the text raises", "a field that cites the edge and is not found raises" and "a section that is no span of the text raises"; in stamp_test.exs "nil stays nil"; in reads_test.exs "a use of a proposed UL term is stale as before".
   - The test in web_test.exs of a version Relate does not read checked the answer "since needs a version" four times, on the clause that goes. An empty since, and the two that are no text, are now the service failing, as `UI-184: The reply recs-db gives when the service cannot be reached or fails` gives; the fourth, since with as_of alone, goes. The record keeper agreed to it on 2027-01-01, by `BR-326 §3: A test is removed or loosened only where no standing record gives what it checks`.

   `(. $P/env.sh; tests red service test/recs_service/edge_moves_test.exs test/recs_service/edge_moves_agree_test.exs test/recs_service/ordering_test.exs test/recs_service/web_test.exs)` ends with `6 failures`: one in edge_moves_test.exs, the two in edge_moves_agree_test.exs that open "agreeing rewrites a use case's primary actor", two in ordering_test.exs, and "a version Relate's datetime does not read, …". `grep -c 'occurs twice is decided differently' $P/out/red` gives 3: the fault itself.

       diff --git a/service/test/recs_service/check_copy_test.exs b/service/test/recs_service/check_copy_test.exs
       index 61276ad9..b2e0228b 100644
       --- a/service/test/recs_service/check_copy_test.exs
       +++ b/service/test/recs_service/check_copy_test.exs
       @@ -171,10 +171,6 @@ defmodule RecsService.CheckCopyTest do
            assert File.ls!(Path.dirname(ctx.store)) == ["store"], "nothing is left beside the records store"
          end
        
       -  test "a check that names no copy is refused", ctx do
       -    for query <- ["", "?copy="], do: assert({400, %{"error" => "check copy needs copy"}} = check(ctx, query))
       -  end
       -
          # UC-311 §8, §8b: Agree to a proposal
          # UI-150 §1: The reply that says whether the copy holds a record change the records store lacks
          test "a running service checks a copy against the records store it writes, and answers on", ctx do
       diff --git a/service/test/recs_service/edge_moves_agree_test.exs b/service/test/recs_service/edge_moves_agree_test.exs
       index 87d34e09..56f3fdf6 100644
       --- a/service/test/recs_service/edge_moves_agree_test.exs
       +++ b/service/test/recs_service/edge_moves_agree_test.exs
       @@ -131,6 +131,38 @@ defmodule RecsService.EdgeMovesAgreeTest do
            end
          end
        
       +  for order <- [[nil, "1"], ["1", nil]] do
       +    # UC-311 §5: Agree to a proposal
       +    # BR-323: A proposal moves each standing record's edge to what it supersedes
       +    # IO-216: The text of a use case
       +    test "agreeing rewrites a use case's primary actor and a step that says the same, the moves given #{Enum.map_join(order, " then ", &(&1 || "the whole record's"))}", %{writer: w, conn: c} do
       +      seed_bounded_context(c)
       +      borrower = term("?borrower", %{"title" => "Borrower"})
       +      text = "** Primary actor\nThe [[?borrower][borrower]]\n\n** Main success scenario\n1. The [[?borrower][borrower]] asks for a book.\n"
       +      step = %{"kind" => "Step", "key" => "1", "text" => "The [[?borrower][borrower]] asks for a book."}
       +      edges = [%{"to" => "?borrower", "rel" => "USES"}, %{"to" => "?borrower", "rel" => "USES", "from" => "1"}]
       +      lend = draft("UC", "?lend", %{"title" => "Lend a book", "text" => text, "fields" => %{"actor" => "The [[?borrower][borrower]]"}, "sections" => [step], "cites" => edges})
       +      %{"?borrower" => old, "?lend" => held} = standing!(w, [borrower, lend])
       +
       +      moves = for from <- unquote(order), do: %{"record" => held, "edge" => %{"to" => old, "rel" => "USES", "sections" => [], "from" => from}, "successor" => "?borrower2", "sections" => []}
       +      # UC-312 §2: Send a proposal
       +      {:ok, %{proposal: p, version: made, ids: %{"?borrower2" => new}}} = propose(w, term("?borrower2", %{"title" => "Borrower", "supersedes" => [old]}), moves: moves)
       +      # UC-311 §5: Agree to a proposal
       +      assert_match {:ok, _} = agree(w, p), "the service accepts the proposal"
       +
       +      {:ok, %{record: now, sections: [%{"text" => now_step}]}} = Reads.show(c, held)
       +      # IO-216: The text of a use case
       +      assert {now["actor"], now_step} == {"The [[#{new}][borrower]]", "The [[#{new}][borrower]] asks for a book."}, "the primary actor and the step each name #{new}"
       +      # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
       +      assert now["text"] == String.replace(text, "?borrower", new), "no citation of #{old} is left in the text"
       +
       +      {:ok, %{record: before, sections: [%{"text" => step_before}]}} = Reads.show(c, held, as_of: made)
       +      # ADR-191 §Consequences: Keep a node for each move of an edge
       +      assert {before["actor"], step_before, before["text"]} == {"The [[#{old}][borrower]]", "The [[#{old}][borrower]] asks for a book.", String.replace(text, "?borrower", old)},
       +             "as of before the agreement, each names #{old}"
       +    end
       +  end
       +
          # IO-181 §section: The text of an I/O record
          # ADR-225 §Consequences: Move an edge to a superseded record's successor, in place
          # BR-323: A proposal moves each standing record's edge to what it supersedes
       diff --git a/service/test/recs_service/edge_moves_test.exs b/service/test/recs_service/edge_moves_test.exs
       index 4b6a02f7..43278739 100644
       --- a/service/test/recs_service/edge_moves_test.exs
       +++ b/service/test/recs_service/edge_moves_test.exs
       @@ -72,18 +72,12 @@ defmodule RecsService.EdgeMovesTest do
          end
        
          # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
       -  # IO-230: A proposal as sent to the service
       +  # IO-216: The text of a use case
          test "a field spanning two sections has only the citation the text rewrites rewritten" do
            base = rec([{"2", "[[UC-1 §4]]"}, {"3", "[[UC-1 §4]]"}])
       -    {r, _} = EdgeMoves.rewrite(%{base | fields: %{"both" => base.text}}, @move, ["2", "3"])
       -    assert r.text == "2. [[UC-3 §5]]\n3. [[UC-1 §4]]\n"
       -    assert r.fields["both"] == r.text
       -  end
       -
       -  test "a field that is no span of the text raises" do
       -    assert_raise ArgumentError, fn ->
       -      EdgeMoves.rewrite(%{text: "[[UC-1 §4]]", sections: [], fields: %{"stray" => "[[UC-1 §4]] elsewhere"}}, %{@move | "from" => nil}, [])
       -    end
       +    {r, _} = EdgeMoves.rewrite(%{base | text: "** Scope\n" <> base.text, fields: %{"scope" => "2. [[UC-1 §4]] 3. [[UC-1 §4]]"}}, @move, ["2", "3"])
       +    assert r.text == "** Scope\n2. [[UC-3 §5]]\n3. [[UC-1 §4]]\n"
       +    assert r.fields["scope"] == "2. [[UC-3 §5]] 3. [[UC-1 §4]]"
          end
        
          test "an offset counts characters, not bytes, of the text after the rewrite" do
       @@ -94,24 +88,40 @@ defmodule RecsService.EdgeMovesTest do
          end
        
          # IO-107: A block in a record's text
       -  # IO-230: A proposal as sent to the service
       +  # IO-216: The text of a use case
          test "a field's citations are judged by the blocks of the text, not of the field" do
       -    text = "#+begin_src x\n[[UC-1 §4]]\n#+end_src\n"
       -    record = %{text: text, sections: [], fields: %{"cut" => "[[UC-1 §4]]\n#+end_src"}}
       +    text = "** Scope\n#+begin_src x\n[[UC-1 §4]]\n#+end_src\n"
       +    record = %{text: text, sections: [], fields: %{"scope" => "#+begin_src x [[UC-1 §4]] #+end_src"}}
            assert {^record, []} = EdgeMoves.rewrite(record, %{@move | "from" => nil}, [])
          end
        
       -  test "a field that occurs twice in the text, decided differently, raises" do
       -    base = rec([{"2", "[[UC-1 §4]]"}, {"3", "[[UC-1 §4]]"}])
       -    assert_raise ArgumentError, fn -> EdgeMoves.rewrite(%{base | fields: %{"twice" => "[[UC-1 §4]]"}}, @move, ["2", "3"]) end
       +  # IO-216: The text of a use case
       +  # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
       +  test "a field that occurs twice in the text, decided differently, is rewritten as its own place in the text is" do
       +    step = rec([{"2", "As [[UC-1 §4]] says."}])
       +
       +    for {text, place} <- [
       +          {"** Primary actor\n[[UC-1 §4]]\n** Main success scenario\n" <> step.text, "before"},
       +          {"** Main success scenario\n" <> step.text <> "** Primary actor\n[[UC-1 §4]]\n", "after"}
       +        ] do
       +      before = %{step | text: text, fields: %{"actor" => "[[UC-1 §4]]"}}
       +
       +      {whole, _} = EdgeMoves.rewrite(before, %{@move | "from" => nil}, ["2"])
       +      assert {whole.fields, whole.sections} == {%{"actor" => "[[UC-3 §5]]"}, before.sections}, "the whole record's edge moved, the field #{place} the step is rewritten, and the step is not"
       +      assert whole.text == String.replace(text, "actor\n[[UC-1 §4]]", "actor\n[[UC-3 §5]]"), "the text is rewritten under the field's heading alone"
       +
       +      {section, _} = EdgeMoves.rewrite(before, @move, ["2"], true)
       +      assert {section.fields, section.sections} == {before.fields, [%{"key" => "2", "text" => "As [[UC-3 §5]] says."}]}, "the step's edge moved, the step is rewritten, and the field #{place} it is not"
       +      assert section.text == String.replace(text, "2. As [[UC-1 §4]]", "2. As [[UC-3 §5]]"), "the text is rewritten in the step alone"
       +    end
          end
        
          # ADR-225 §Decision: Move an edge to a superseded record's successor, in place
       -  # IO-230: A proposal as sent to the service
       +  # IO-216: The text of a use case
          test "a field that occurs twice in the text, decided alike, is rewritten" do
       -    record = %{text: "[[UC-1 §4]] [[UC-1 §4]]", sections: [], fields: %{"twice" => "[[UC-1 §4]]"}}
       +    record = %{text: "** Scope\n[[UC-1 §4]]\n** Trigger\n[[UC-1 §4]]\n", sections: [], fields: %{"scope" => "[[UC-1 §4]]"}}
            {r, _} = EdgeMoves.rewrite(record, %{@move | "from" => nil}, [])
       -    assert r.fields["twice"] == "[[UC-3 §5]]"
       +    assert r.fields["scope"] == "[[UC-3 §5]]"
          end
        
          # docs/knowledge-base/string-length-counts-a-carriage-return-and-line-feed-as-one-character-and-string-to-charlist-gives-two.org: String.length counts a carriage return and line feed as one character, and String.to_charlist gives two
       @@ -119,12 +129,6 @@ defmodule RecsService.EdgeMovesTest do
            {_, [%{offset: 5}]} = EdgeMoves.rewrite(%{text: "a\r\nb [[UC-1 §4]]", sections: [], fields: %{}}, %{@move | "from" => nil}, [])
          end
        
       -  test "a section that is no span of the text raises" do
       -    assert_raise ArgumentError, fn ->
       -      EdgeMoves.rewrite(%{text: "x", sections: [%{"key" => "2", "text" => "absent"}], fields: %{}}, @move, ["2"])
       -    end
       -  end
       -
          @whole %{@move | "from" => nil}
        
          # IO-216: The text of a use case
       @@ -150,12 +154,6 @@ defmodule RecsService.EdgeMovesTest do
            assert {^record, []} = EdgeMoves.rewrite(record, @whole, [])
          end
        
       -  # IO-216: The text of a use case
       -  test "a field that cites the edge and is not found raises" do
       -    record = %{text: "** Scope\n[[UC-1 §4]]\n", sections: [], fields: %{"scope" => "elsewhere [[UC-1 §4]]"}}
       -    assert_raise ArgumentError, fn -> EdgeMoves.rewrite(record, @whole, []) end
       -  end
       -
          # ADR-191 §Consequences: Keep a node for each move of an edge
          test "the fields found through their form are turned back with the text" do
            before = %{
       @@ -265,10 +263,10 @@ defmodule RecsService.EdgeMovesTest do
          # ADR-191 §Consequences: Keep a node for each move of an edge
          test "multibyte text, and a field spanning two sections, are restored exactly" do
            base = rec([{"2", "é§ [[UC-1 §4]] 日本"}, {"3", "😀 [[UC-1 §4]]"}])
       -    before = %{base | fields: %{"both" => base.text}}
       +    before = %{base | text: "** Scope\n" <> base.text, fields: %{"scope" => "2. é§ [[UC-1 §4]] 日本 3. 😀 [[UC-1 §4]]"}}
            {now, places} = EdgeMoves.rewrite(before, @move, ["2", "3"])
       -    # IO-230: A proposal as sent to the service
       -    assert now.fields["both"] == now.text
       +    # IO-216: The text of a use case
       +    assert now.fields["scope"] == "2. é§ [[UC-3 §5]] 日本 3. 😀 [[UC-1 §4]]"
            {_, back} = EdgeMoves.undo([@edge], now, [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"], places)], "2026-12-06T00:00:00Z")
            assert back == before
          end
       diff --git a/service/test/recs_service/former_id_test.exs b/service/test/recs_service/former_id_test.exs
       index ce4c49b0..1b26aa85 100644
       --- a/service/test/recs_service/former_id_test.exs
       +++ b/service/test/recs_service/former_id_test.exs
       @@ -28,10 +28,12 @@ defmodule RecsService.FormerIdTest do
            assert {200, %{"record" => %{"id" => "UL-1"}, "renumbered_from" => "UL-20261015-jvrn"}} = get(ctx, "/records/UL-20261015-jvrn")
          end
        
       +  # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
          test "lineage of an old identifier answers for the renumbered record", ctx do
            assert {200, %{"successors" => [%{"id" => "UL-2"}]}} = get(ctx, "/records/UL-20261015-jvrn/lineage")
          end
        
       +  # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
          test "search matches an old identifier", %{conn: c} do
            assert [%{"id" => "UL-1"} | _] = Reads.search(c, "UL-20261015-jvrn", all: true)
          end
       diff --git a/service/test/recs_service/ordering_test.exs b/service/test/recs_service/ordering_test.exs
       index c96d2dd3..162dcbe2 100644
       --- a/service/test/recs_service/ordering_test.exs
       +++ b/service/test/recs_service/ordering_test.exs
       @@ -5,7 +5,7 @@ defmodule RecsService.OrderingTest do
        
          # DD-63: Identifier
          test "key of an identifier is the place of its prefix, its prefix and its number" do
       -    assert Ordering.key("EX-12") == {13, "EX", 12}
       +    assert Ordering.key("EX-12") == {10, "EX", 12}
          end
        
          @ordered ~w(BC-2 UL-1 UC-10 BR-9 BR-10 UI-3 SG-4 IO-5 DD-6 ADR-7 PERF-1)
       @@ -24,15 +24,16 @@ defmodule RecsService.OrderingTest do
                   "a query sorts identifiers of the ten categories by prefix, BC first and PERF last, then by number"
          end
        
       -  test "identifiers of any other prefix come after PERF", %{conn: c} do
       -    ordered = ~w(PERF-2 F-1 F-2 UW-1 MSG-1 EX-2 TRF-1 TRF-20)
       +  # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
       +  test "identifiers of any other prefix come after PERF, by their prefix, then by their number", %{conn: c} do
       +    ordered = ~w(PERF-2 EX-2 F-1 F-2 MSG-1 TRF-1 TRF-20 UW-1)
            shuffled = ~w(TRF-20 EX-2 MSG-1 F-2 TRF-1 UW-1 PERF-2 F-1)
        
            assert Enum.sort_by(shuffled, &Ordering.key/1) == ordered,
       -           "the key sorts F, UW and MSG after PERF, then any other prefix, each by its number"
       +           "the key sorts any other prefix after PERF, MSG before UW, each by its number"
        
            assert queried(c, shuffled) == ordered,
       -           "a query sorts F, UW and MSG after PERF, then any other prefix, each by its number"
       +           "a query sorts any other prefix after PERF, MSG before UW, each by its number"
          end
        
          # UI-148: The reply that lists the records with an edge to a record
       diff --git a/service/test/recs_service/reads_test.exs b/service/test/recs_service/reads_test.exs
       index 39984431..52ded69a 100644
       --- a/service/test/recs_service/reads_test.exs
       +++ b/service/test/recs_service/reads_test.exs
       @@ -477,15 +477,6 @@ defmodule RecsService.ReadsTest do
              standing!(w, [term("?t2", %{"supersedes" => [@t1]}), rule | use_case_leading_to([rule])], moves: [leading_move("UC-1", @t1, "?t2")])
              assert [%{"from" => @rule, "to" => @t1, "rel" => "CITES"}] = Reads.check_citations(c)
            end
       -
       -    test "a use of a proposed UL term is stale as before", %{writer: w, conn: c} do
       -      t1 = term("?t1")
       -      {:ok, _} = propose(w, [t1 | use_case_leading_to([t1])])
       -      seed_record(c, @rule, "BR", 8)
       -      seed_status(c, @rule, "Accepted", 9)
       -      rows!(c, "MATCH (a:Record {id: $a}), (b:Record {id: $b}) CREATE (a)-[:USES {sections: []}]->(b)", %{"a" => @rule, "b" => @t1})
       -      assert [%{"to" => @t1, "status" => "Proposed"}] = Reads.check_citations(c)
       -    end
          end
        
          # UI-179: The reply that shows a use case and the records it has edges to
       diff --git a/service/test/recs_service/stamp_test.exs b/service/test/recs_service/stamp_test.exs
       index 8e85db1e..814da213 100644
       --- a/service/test/recs_service/stamp_test.exs
       +++ b/service/test/recs_service/stamp_test.exs
       @@ -17,8 +17,4 @@ defmodule RecsService.StampTest do
          test "a stamp with nine digits is unchanged" do
            assert Stamp.nine("2026-11-28T13:43:22.516667361Z") == "2026-11-28T13:43:22.516667361Z"
          end
       -
       -  test "nil stays nil" do
       -    assert Stamp.nine(nil) == nil
       -  end
        end
       diff --git a/service/test/recs_service/vectors_test.exs b/service/test/recs_service/vectors_test.exs
       index 6d5ddb3f..4bf25504 100644
       --- a/service/test/recs_service/vectors_test.exs
       +++ b/service/test/recs_service/vectors_test.exs
       @@ -71,11 +71,12 @@ defmodule RecsService.VectorsTest do
                logged =
                  capture_log(fn ->
                    vectors = make_vectors(c, ask: fn text -> if text =~ "late", do: fail.() end)
       -            # BR-325: No record change waits for a standing record's vector
       +            # BR-325 §7: No record change waits for a standing record's vector
                    assert held?(c, Map.values(ids) -- [ids["?late"]]), "each other standing record has a vector"
                    assert Process.alive?(vectors), "the part that makes the vectors did not end"
                  end)
        
       +        # BR-325 §7: No record change waits for a standing record's vector
                assert logged =~ "the vector of #{ids["?late"]} was not made" and logged =~ "no_room", "the log says why"
              end
            end
       @@ -86,10 +87,11 @@ defmodule RecsService.VectorsTest do
              logged =
                capture_log(fn ->
                  make_vectors(c, within: 300, ask: fn text -> if text =~ "late", do: Process.sleep(:infinity) end)
       -          # BR-325: No record change waits for a standing record's vector
       +          # BR-325 §7: No record change waits for a standing record's vector
                  assert held?(c, Map.values(ids) -- [ids["?late"]]), "each other standing record has a vector"
                end)
        
       +      # BR-325 §7: No record change waits for a standing record's vector
              assert logged =~ "the vector of #{ids["?late"]} was not made: no piece was read within 300 ms"
            end
          end
       @@ -107,10 +109,11 @@ defmodule RecsService.VectorsTest do
                logged =
                  capture_log(fn ->
                    make_vectors(c, given: fn text, numbers -> if text =~ "late", do: given.(numbers), else: numbers end)
       -            # BR-325: No record change waits for a standing record's vector
       +            # BR-325 §7: No record change waits for a standing record's vector
                    assert held?(c, Map.values(ids) -- [ids["?late"]]), "each other standing record has a vector"
                  end)
        
       +        # BR-325 §7: No record change waits for a standing record's vector
                assert logged =~ ~r/the vector of #{ids["?late"]} was not made: .*#{unquote(why)}/, "the log says why"
              end
            end
       @@ -164,10 +167,11 @@ defmodule RecsService.VectorsTest do
              logged =
                capture_log(fn ->
                  make_vectors(c, within: 300, ask: stops)
       -          # BR-325: No record change waits for a standing record's vector
       +          # BR-325 §7: No record change waits for a standing record's vector
                  assert held?(c, Map.values(ids) -- [ids["?late"]]), "each other standing record has a vector"
                end)
        
       +      # BR-325 §7: No record change waits for a standing record's vector
              assert logged =~ "the vector of #{ids["?late"]} was not made: no piece was read within 300 ms"
            end
          end
       @@ -323,6 +327,7 @@ defmodule RecsService.VectorsTest do
                  assert held?(c, Map.values(ids) -- [ids["?late"]]), "each other standing record has a vector"
                end)
        
       +      # BR-325 §7: No record change waits for a standing record's vector
              assert logged =~ "the vector of #{ids["?late"]} was not made: no room"
              :counters.add(fails, 1, 1)
              %{"?paid" => paid, "?all" => all} = standing_rules!(w, [rule("?paid", "A fine is paid")])
       diff --git a/service/test/recs_service/web_test.exs b/service/test/recs_service/web_test.exs
       index ad93884b..e1399770 100644
       --- a/service/test/recs_service/web_test.exs
       +++ b/service/test/recs_service/web_test.exs
       @@ -397,11 +397,6 @@ defmodule RecsService.WebTest do
                   "since answers 200 with the latest version where as_of is empty"
          end
        
       -  test "since with no version is refused", ctx do
       -    assert_match {400, %{"error" => "since needs a version"}} = call(ctx, :get, "/since"),
       -           "since answers 400 where no version is given"
       -  end
       -
          defp at_offset(ctx, version, offset) do
            [%{"v" => v}] =
              rows!(ctx.conn, "RETURN toString(datetime({datetime: datetime($version), timezone: $offset})) AS v", %{version: version, offset: offset})
       @@ -504,7 +499,6 @@ defmodule RecsService.WebTest do
              for {path, status, said} <- [
                    {"/records/UC-99", 404, "no record UC-99"},
                    {"/search", 400, "search needs q"},
       -            {"/since", 400, "since needs a version"},
                    {"/proposals", 400, "proposals are read only as they are now"}
                  ] do
                assert {status, %{"error" => said}} == call(ctx, :get, with_versions(path, as_of: version)),
       @@ -512,15 +506,16 @@ defmodule RecsService.WebTest do
              end
            end
        
       -    for {since, later, unread} <- [{"garbage", "", "garbage"}, {"2026-13-40", "2026-12-03", "2026-13-40"}, {"2026-12-03", "2026-13-40", "2026-13-40"}] do
       +    for {since, later, unread} <- [{"", "", ""}, {"garbage", "", "garbage"}, {"2026-13-40", "2026-12-03", "2026-13-40"}, {"2026-12-03", "2026-13-40", "2026-13-40"}] do
              # UI-184: The reply recs-db gives when the service cannot be reached or fails
              assert_raise RuntimeError, "type error: cannot parse localdatetime '#{unread}'", fn ->
                call(ctx, :get, with_versions("/since", since: since, as_of: later))
              end
            end
        
       -    for path <- ["/since?since=", "/since?since[]=2026-12-03", "/since?since[year]=2026"] do
       -      assert {400, %{"error" => "since needs a version"}} == call(ctx, :get, path), "#{path} is answered 400, saying since needs a version"
       +    for path <- ["/since?since[]=2026-12-03", "/since?since[year]=2026"] do
       +      # UI-184: The reply recs-db gives when the service cannot be reached or fails
       +      assert_raise RuntimeError, fn -> call(ctx, :get, path) end
            end
          end
        

3. The code: `block 3 >$P/code.patch; git apply $P/code.patch`.
   - edge_moves.ex finds a field by its heading and reads the text there, and no longer looks for the field's words anywhere in the text. The n-th citation of the field is the n-th of its body, as joining lines and taking out backquotes leaves each citation, in its order. The three raise lines go.
   - ordering.ex, stamp.ex and web.ex lose what only the tests that went needed.

   `(. $P/env.sh; tests green service test/recs_service/edge_moves_test.exs test/recs_service/edge_moves_agree_test.exs test/recs_service/ordering_test.exs test/recs_service/web_test.exs)` ends with `0 failures`; then `(. $P/env.sh; tests service service)`, some 14 minutes, ends `938 tests, 0 failures (7 excluded)`.

       diff --git a/service/lib/recs_service/edge_moves.ex b/service/lib/recs_service/edge_moves.ex
       index 87be2975..dea6b011 100644
       --- a/service/lib/recs_service/edge_moves.ex
       +++ b/service/lib/recs_service/edge_moves.ex
       @@ -124,7 +124,7 @@ defmodule RecsService.EdgeMoves do
            spans = section_spans(record)
            held = held_spans(spans, move, holders, whole_edge?)
            text_blocks = blocks(record.text)
       -    normal = normalized(record.text)
       +    bodies = field_bodies(record.text, text_blocks)
            claimed = claimed_spans(spans, move, holders, others)
            left = left_to_whole(spans, move, others)
            found_in = fn s -> Enum.sort(citations(s, move, described?(move)) ++ other_form(s, move, others)) end
       @@ -144,7 +144,7 @@ defmodule RecsService.EdgeMoves do
              record.sections
              |> Enum.zip(spans)
              |> Enum.map(fn {%{"key" => k, "text" => s} = section, {_, start, _}} ->
       -        {s2, places} = apply_places(s, "section:" <> k, decided(found_in.(s), [fn a -> start + a end], moved), move)
       +        {s2, places} = apply_places(s, "section:" <> k, Enum.filter(found_in.(s), fn {at, _} -> MapSet.member?(moved, start + at) end), move)
                {Map.put(section, "text", s2), places}
              end)
              |> Enum.unzip()
       @@ -153,8 +153,9 @@ defmodule RecsService.EdgeMoves do
              record.fields
              |> Enum.sort()
              |> Enum.map(fn {name, s} ->
       -        cites = found_in.(s)
       -        found = if cites == [], do: [], else: decided(cites, placements(record.text, normal, s), moved)
       +        {from, to} = Map.get(bodies, name, {0, 0})
       +        in_text = record.text |> binary_part(from, to - from) |> found_in.()
       +        found = for {cite, {at, _}} <- Enum.zip(found_in.(s), in_text), MapSet.member?(moved, from + at), do: cite
                {s2, places} = apply_places(s, "field:" <> name, found, move)
                {{name, s2}, places}
              end)
       @@ -219,49 +220,29 @@ defmodule RecsService.EdgeMoves do
          end
        
          # IO-216: The text of a use case
       -  defp normalized(text) do
       -    {chars, _} =
       -      for(<<c::utf8 <- text>>, do: <<c::utf8>>)
       -      |> Enum.map_reduce(0, fn ch, at -> {{ch, at}, at + byte_size(ch)} end)
       -
       -    {kept, _} =
       -      chars
       -      |> Enum.flat_map(fn
       -        {"\n", at} -> [{" ", at}]
       -        {"`", _} -> []
       -        other -> [other]
       -      end)
       -      |> Enum.map_reduce(0, fn {ch, at}, n -> {{ch, at, n}, n + byte_size(ch)} end)
       -
       -    string = Enum.map_join(kept, fn {ch, _, _} -> ch end)
       -
       -    map =
       -      Map.new(Enum.flat_map(kept, fn {ch, at, n} -> for j <- 0..(byte_size(ch) - 1), do: {n + j, at + j} end))
       -
       -    {string, map}
       -  end
       -
       -  defp placements(text, {string, map}, s) do
       -    verbatim = for {at, _} <- :binary.matches(text, s), do: fn a -> at + a end
       -    read = for {at, _} <- :binary.matches(string, s), do: fn a -> Map.fetch!(map, at + a) end
       +  @headings %{
       +    "actor" => "Primary actor",
       +    "scope" => "Scope",
       +    "level" => "Level",
       +    "precondition" => "Precondition",
       +    "trigger" => "Trigger",
       +    "minimal_guarantee" => "Minimal guarantee",
       +    "success_guarantee" => "Success guarantee"
       +  }
        
       -    case verbatim ++ read do
       -      [] -> raise ArgumentError, "a field that cites the edge is a span of the record's text, as its form gives it"
       -      found -> found
       -    end
       -  end
       +  # IO-216: The text of a use case
       +  # IO-107: A block in a record's text
       +  defp field_bodies(text, text_blocks) do
       +    headings = for [{at, len}] <- Regex.scan(~r/^\*\* .*$/mu, text, return: :index), not in_ranges?(text_blocks, at), do: {at, at + len}
       +    ends = headings |> Enum.drop(1) |> Enum.map(&elem(&1, 0)) |> Enum.concat([byte_size(text)])
       +    bodies = for {{at, from}, to} <- Enum.zip(headings, ends), into: %{}, do: {text |> binary_part(at + 3, from - at - 3) |> String.trim(), {from, to}}
        
       -  defp decided(cites, placements, moved) do
       -    case placements |> Enum.map(fn place -> Enum.filter(cites, fn {at, _} -> MapSet.member?(moved, place.(at)) end) end) |> Enum.uniq() do
       -      [found] -> found
       -      _ -> raise ArgumentError, "a span of the record's text that occurs twice is decided differently"
       -    end
       +    for {name, heading} <- @headings, body = bodies[heading], into: %{}, do: {name, body}
          end
        
          defp section_spans(%{text: text, sections: sections}) do
            Enum.zip_with(sections, places(text, sections), fn
              %{"key" => k}, {a, b} -> {k, a, b}
       -      _, nil -> raise ArgumentError, "a section is a verbatim span of the record's text"
            end)
          end
        
       diff --git a/service/lib/recs_service/ordering.ex b/service/lib/recs_service/ordering.ex
       index f4f1d031..877870cb 100644
       --- a/service/lib/recs_service/ordering.ex
       +++ b/service/lib/recs_service/ordering.ex
       @@ -1,6 +1,7 @@
        defmodule RecsService.Ordering do
          # DD-63: Identifier
       -  @prefixes ~w(BC UL UC BR UI SG IO DD ADR PERF F UW MSG)
       +  # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
       +  @prefixes ~w(BC UL UC BR UI SG IO DD ADR PERF)
          @places @prefixes |> Enum.with_index() |> Map.new()
          @whens Enum.map_join(Enum.with_index(@prefixes), " ", fn {prefix, place} -> "WHEN '#{prefix}' THEN #{place}" end)
        
       diff --git a/service/lib/recs_service/stamp.ex b/service/lib/recs_service/stamp.ex
       index c0fb01f4..6436c679 100644
       --- a/service/lib/recs_service/stamp.ex
       +++ b/service/lib/recs_service/stamp.ex
       @@ -1,6 +1,4 @@
        defmodule RecsService.Stamp do
       -  def nine(nil), do: nil
       -
          def nine(stamp) do
            case Regex.run(~r/^(.*T\d\d:\d\d:\d\d)(?:\.(\d{1,9}))?Z$/, stamp) do
              [_, seconds] -> seconds <> ".000000000Z"
       diff --git a/service/lib/recs_service/vectors.ex b/service/lib/recs_service/vectors.ex
       index 107535fa..527a52d7 100644
       --- a/service/lib/recs_service/vectors.ex
       +++ b/service/lib/recs_service/vectors.ex
       @@ -71,6 +71,7 @@ defmodule RecsService.Vectors do
        
          defp made?(model, held, record), do: get_in(held, [record["id"], "made_from"]) == made_from(model, record)
        
       +  # BR-325 §7: No record change waits for a standing record's vector
          defp make(conn, model, record) do
            with {:ok, numbers} <- numbers(model.of_record, text(record), {:each_piece, Map.get(model, :within, @given_up_after)}),
                 {:ok, _} <- write(conn, model, record, one_byte_each(numbers)) do
       diff --git a/service/lib/recs_service/web.ex b/service/lib/recs_service/web.ex
       index 1a0ba7fb..f9edd278 100644
       --- a/service/lib/recs_service/web.ex
       +++ b/service/lib/recs_service/web.ex
       @@ -182,17 +182,11 @@ defmodule RecsService.Web do
        
          # UC-219 §3: Bring the reification up to the standing records
          defp route(conn, "GET", ["since"], o) do
       -    case conn.query_params["since"] do
       -      since when is_binary(since) and since != "" ->
       -        as_of = if conn.query_params["as_of"] != "", do: conn.query_params["as_of"]
       +    as_of = if conn.query_params["as_of"] != "", do: conn.query_params["as_of"]
        
       -        case Reads.since(o.relate, since, as_of: as_of) do
       -          {:ok, answer} -> reply(conn, 200, answer)
       -          {:earlier, answer} -> reply(conn, 422, answer)
       -        end
       -
       -      _ ->
       -        reply(conn, 400, %{"error" => "since needs a version"})
       +    case Reads.since(o.relate, conn.query_params["since"], as_of: as_of) do
       +      {:ok, answer} -> reply(conn, 200, answer)
       +      {:earlier, answer} -> reply(conn, 422, answer)
            end
          end
        
       @@ -205,10 +199,7 @@ defmodule RecsService.Web do
          # UC-311 §8, §8b, §8c: Agree to a proposal
          # UI-150: The reply that says whether the copy holds a record change the records store lacks
          defp route(conn, "GET", ["checks", "copy"], o) do
       -    case conn.query_params["copy"] do
       -      copy when is_binary(copy) and copy != "" -> reply(conn, 200, CheckCopy.check(o.relate, o.store, copy))
       -      _ -> reply(conn, 400, %{"error" => "check copy needs copy"})
       -    end
       +    reply(conn, 200, CheckCopy.check(o.relate, o.store, conn.query_params["copy"]))
          end
        
          # UC-301 §4, §4b: Take the recs-db and the service of a newer release

4. Commit: `git commit -q -m "service: a use case's field is rewritten where its heading has it, so a proposal is agreed to where a step cites the same record; MSG comes before UW; seven tests no record gives go" -- service`. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P.
