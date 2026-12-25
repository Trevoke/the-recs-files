---
carried-out: 715bcc99b3cda434e781e59573b28f942e8fc986
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-25-comments-epic-2, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Signal nothing but by the exact process id of what you started. The commands are

       plan=docs/trf/2026-12-24T16:10:05.251601304Z/epic-2-story-2-task-3.md
       mkdir -p $P/home $P/tmp
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }

1. Give 65 of the 69 tests of epic-2-story-2.md's task 3, in 5 files of service/test/recs_service/, the citation of the record each rests on, for `ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else`; from inferences 150 to 152, 157, 161, 163, 164, 167, 169, 173 and 183 to 191. 137 comments are added, and no other line changes. No test is new and none changes, as no behaviour does, so `BR-238: A test is removed or loosened only where a record it cites was withdrawn` holds.
   - A test is cited on the lines above it, and a check of another matter than the rest, or that rests on another record, on a line of its own above that check. "an offset counts characters, not bytes, of the text after the rewrite" of edge_moves_test.exs is cited above one check alone.
   - None of the 65 tests plays out an example of the business rule it cites, so each business rule is cited whole.
   - By file, tests cited and comments added: change_test.exs 21 and 54, edge_moves_propose_test.exs 10 and 20, edge_moves_revise_test.exs 8 and 15, edge_moves_test.exs 21 and 33, edge_moves_reads_test.exs 5 and 15.
   - 4 tests, all of edge_moves_test.exs, rest on no standing record, are given no comment, and are listed in the task's report with what each asserts, from inference 191:
     - "a field that is no span of the text raises": a move of an edge of a record one of whose fields cites the edge, and is not in the record's text, raises an error.
     - "a field that occurs twice in the text, decided differently, raises": the same, where a field's words are in the text twice, and the move rewrites the edge at one of the two alone.
     - "an offset counts codepoints, a carriage return and line feed being two": the place of a rewritten citation is counted in codepoints, a carriage return and a line feed as two.
     - "a section that is no span of the text raises": a move of an edge of a record one of whose sections is not in the record's text raises an error.
   - 17 tests rest on a record in part, and are listed in the task's report for the rest, from inferences 173, 184 to 186 and 188:
     - change_test.exs, "a proposal under no title is malformed": that a title of spaces alone is no title.
     - change_test.exs, "an agreement and an abandonment name the proposal": the members of the object an agreement or an abandonment is sent as, and that a refused one is answered with the place change.proposal.
     - change_test.exs, "a revision names records by identifier or handle, and what it removes": the members of the object a revision is sent as, and that an operation the service does not read is answered with the place change.op.
     - edge_moves_propose_test.exs, "a move names the held edge's sections in any order": that a move may name the sections an edge means in another order than the edge has them.
     - edge_moves_revise_test.exs, "removing the successor a held move goes to is malformed", "an abandoned record withdraws nothing, so removing the successor faults the held move at its successor only" and "a held move whose record the revision now withdraws is reported at its place in the proposal": that a fault a revision makes in a move the proposal already holds is answered with a place counted from the proposal, as proposal.moves[0].
     - edge_moves_test.exs, "the edge is rewritten where the section that holds it cites it, in the text and the section", "each place the section cites it is rewritten", "a field whose text holds the rewritten edge is rewritten with it" and "an offset counts characters, not bytes, of the text after the rewrite": how the place of a rewritten citation is given: once for the text and once more for the section or the field, by a key, and by an offset counted in characters of the text after the rewrite.
     - edge_moves_test.exs, "the edge is matched by its sections, in any order, and only by them": that a citation in the text that gives the edge's sections in another order is that edge's.
     - edge_moves_reads_test.exs, "edges of one section to one record come by the edge's name, now and as of a version before a move": that order, among a record's edges and among the records with an edge to one; and, among the latter, that one record's edges come in the order of its sections.
     - edge_moves_reads_test.exs, "cited-by as of a version before a move gives a section's edges to one record by the edge's name, then by the sections they mean": the same, and the order by the sections they mean.
     - edge_moves_reads_test.exs, "edges of one section, to one record and of one name come by the sections they mean, now and as of a version before a move": that order.
     - edge_moves_reads_test.exs, "check citations gives a section's edges to one record by the edge's name, now and as of a version before a move" and "check citations gives edges alike but for the sections they mean by those sections, now and as of a version before a move": what check citations gives of each edge, and the order of one record's edges in it, by section, by the edge's name and by the sections they mean.
   - 7 tests have a name that says other than they try, and are listed in the task's report, their names left, from inferences 169 and 190:
     - change_test.exs, "a proposal's moves are parsed in order, the edge's kind CITES where absent": it sends one move, so no order is tried.
     - change_test.exs, "a BELONGS_TO edge has no sections and no from": it sends sections alone; the from is tried by "a BELONGS_TO edge with a from and no sections is malformed".
     - change_test.exs, "a revision's moves name their successor by identifier or by a handle it adds": it tries the identifier alone.
     - change_test.exs, "an identifier is a prefix and a number or a dated number": it tries one that is neither, and no dated number.
     - edge_moves_revise_test.exs, "a move replaces every move the proposal holds of that record's edges": the proposal holds one such move.
     - edge_moves_test.exs, "a move at or before the version read is kept": it tries a move at that version, and none before it.
     - edge_moves_test.exs, "two moves at one version are undone in reverse order": the two are of two edges, and the test passes too where they are undone in the order they were made.

   `git apply` takes the difference once the 7 spaces before each line are gone:

       sed -n '/^       diff --git/,/^2\. /p' $plan | sed -n 's/^       //p' | git apply

   The difference:

       diff --git a/service/test/recs_service/change_test.exs b/service/test/recs_service/change_test.exs
       index 83fe897..f66afa4 100644
       --- a/service/test/recs_service/change_test.exs
       +++ b/service/test/recs_service/change_test.exs
       @@ -5,6 +5,7 @@ defmodule RecsService.ChangeTest do
        
          defp draft(handle), do: %{"handle" => handle, "kind" => "UL", "title" => "Quote", "text" => "A price offered."}
        
       +  # IO-167: A proposal as sent to the service
          test "a proposal is parsed with its title, records by handle and retirements" do
            assert {:ok, %{op: :propose, title: "Define a quote", records: [r], retires: [%{"id" => "ADR-4", "reason" => "Gone."}]}} =
                     Change.parse_op(%{"op" => "propose", "title" => "Define a quote", "source" => "?q", "records" => [draft("?q")],
       @@ -40,11 +41,17 @@ defmodule RecsService.ChangeTest do
                     Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?other", "records" => [draft("?q")]})
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # BR-211: A proposal has a title
       +  # IO-159: The service's answer to a proposal
          test "a proposal under no title is malformed" do
            assert {:malformed, [%{at: "change.title"}]} = Change.parse_op(%{"op" => "propose", "source" => "?q", "records" => [draft("?q")]})
            assert {:malformed, [%{at: "change.title"}]} = Change.parse_op(%{"op" => "propose", "title" => "  ", "source" => "?q", "records" => [draft("?q")]})
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # IO-167: A proposal as sent to the service
       +  # IO-159: The service's answer to a proposal
          test "a new record is named by a handle, not an identifier" do
            assert {:malformed, problems} =
                     Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?q", "records" => [Map.put(draft(nil), "id", "UL-3")]})
       @@ -53,6 +60,10 @@ defmodule RecsService.ChangeTest do
            assert {:malformed, _} = Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?q", "records" => [draft("UL-3")]})
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # IO-167: A proposal as sent to the service
       +  # DD-55 §v1: Handle
       +  # IO-159: The service's answer to a proposal
          test "a handle is a question mark and lowercase letters, digits and hyphens" do
            assert {:ok, _} = Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?quote-2", "records" => [draft("?quote-2")]})
        
       @@ -76,22 +87,30 @@ defmodule RecsService.ChangeTest do
            end
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # DD-56: Retirement
       +  # IO-159: The service's answer to a proposal
          test "a retirement gives a reason" do
            assert {:malformed, [%{at: "change.retires[0]"}]} =
                     Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "ADR-4", "retires" => [%{"id" => "ADR-4"}]})
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # DD-62 §v2: Proposal
       +  # IO-159: The service's answer to a proposal
          test "a proposal proposes or retires at least one record" do
            assert {:malformed, problems} = Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?q"})
            assert Enum.any?(problems, &(&1.at == "change"))
          end
        
       +  # ADR-185 §Consequences: Send each record change as its smallest unique representation
          test "an agreement and an abandonment name the proposal" do
            assert {:ok, %{op: :agree, proposal: "TRF-2"}} = Change.parse_op(%{"op" => "agree", "proposal" => "TRF-2"})
            assert {:ok, %{op: :abandon, proposal: "TRF-2"}} = Change.parse_op(%{"op" => "abandon", "proposal" => "TRF-2"})
            assert {:malformed, [%{at: "change.proposal"}]} = Change.parse_op(%{"op" => "agree"})
          end
        
       +  # IO-160: A revision file
          test "a revision names records by identifier or handle, and what it removes" do
            assert {:ok, %{op: :revise, proposal: "TRF-2", title: nil, records: [a, b], remove: ["UL-9"]}} =
                     Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2",
       @@ -99,6 +118,7 @@ defmodule RecsService.ChangeTest do
                                       "remove" => ["UL-9"]})
        
            assert {a["id"], b["handle"]} == {"UL-3", "?n"}
       +    # ADR-185 §Consequences: Send each record change as its smallest unique representation
            assert {:malformed, [%{at: "change.op"}]} = Change.parse_op(%{"op" => "accept", "id" => "UL-3"})
          end
        
       @@ -110,27 +130,41 @@ defmodule RecsService.ChangeTest do
          defp moving(moves, records \\ [succ("?n", ["UC-1"])]),
            do: Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?n", "records" => records, "moves" => moves})
        
       +  # IO-167: A proposal as sent to the service
          test "a proposal's moves are parsed in order, the edge's kind CITES where absent" do
            assert {:ok, %{moves: [%{"record" => "UC-2", "edge" => %{"to" => "UC-1", "rel" => "CITES", "sections" => ["4"], "from" => "2"},
                                     "successor" => "?n", "sections" => ["5"]}]}} = moving([mv()])
          end
        
       +  # IO-167: A proposal as sent to the service
          test "a proposal with no moves member moves no edge" do
            assert {:ok, %{moves: []}} = Change.parse_op(%{"op" => "propose", "title" => "t", "source" => "?q", "records" => [draft("?q")]})
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # DD-58 §v1: Edge move
       +  # IO-159: The service's answer to a proposal
          test "an edge that names a handle is malformed" do
            assert {:malformed, [%{at: "change.moves[0].edge.to"}]} = moving([mv(%{"edge" => %{"to" => "?n", "sections" => ["4"]}})])
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # DD-58 §v2: Edge move
       +  # IO-159: The service's answer to a proposal
          test "a supersession is no edge that moves" do
            assert {:malformed, [%{at: "change.moves[0].edge.rel"}]} = moving([mv(%{"edge" => %{"to" => "UC-1", "rel" => "SUPERSEDES"}})])
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # DD-62 §v7: Proposal
       +  # IO-159: The service's answer to a proposal
          test "an edge moved twice is malformed" do
            assert {:malformed, [%{at: "change.moves[1]"}]} = moving([mv(), mv(%{"sections" => ["6"]})])
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # DD-62 §v6: Proposal
       +  # IO-159: The service's answer to a proposal
          test "a move to a record of the proposal that does not supersede the record the edge names is malformed" do
            assert {:malformed, [%{at: "change.moves[0].successor"}]} = moving([mv()], [succ("?n", ["UC-7"])])
            assert {:malformed, [%{at: "change.moves[0].successor"}]} = moving([mv(%{"successor" => "?absent"})])
       @@ -144,16 +178,23 @@ defmodule RecsService.ChangeTest do
            assert %{at: "change.moves[0].edge.from", problem: "from is the key of a section of the record the edge goes from"} in problems
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # IO-167: A proposal as sent to the service
       +  # IO-159: The service's answer to a proposal
          test "a BELONGS_TO edge has no sections and no from" do
            assert {:malformed, [%{at: "change.moves[0].edge"}]} =
                     moving([mv(%{"edge" => %{"to" => "UC-1", "rel" => "BELONGS_TO", "sections" => ["1"]}})])
          end
        
       +  # IO-160: A revision file
          test "a revision's moves name their successor by identifier or by a handle it adds" do
            assert {:ok, %{op: :revise, moves: [%{"successor" => "UC-3"}]}} =
                     Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2", "moves" => [mv(%{"successor" => "UC-3"})]})
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # DD-62 §v7: Proposal
       +  # IO-159: The service's answer to a proposal
          test "a duplicate is reported at its place in the list, whatever came before it" do
            bad = mv(%{"edge" => %{"to" => "?n"}})
            assert {:malformed, errors} = moving([bad, mv(), mv(%{"sections" => ["6"]})])
       @@ -161,21 +202,34 @@ defmodule RecsService.ChangeTest do
            refute "change.moves[1]" in Enum.map(errors, & &1.at)
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # IO-167: A proposal as sent to the service
       +  # IO-159: The service's answer to a proposal
          test "a move to a malformed record of the proposal has only the record's errors" do
            broken = Map.delete(succ("?n", ["UC-1"]), "title")
            assert {:malformed, [%{at: "change.records[0].title"}]} = moving([mv()], [broken])
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # IO-160: A revision file
       +  # IO-157: A handle or an identifier in a file
       +  # IO-159: The service's answer to a proposal
          test "a revision's successor that is neither an identifier nor a handle is malformed" do
            assert {:malformed, [%{at: "change.moves[0].successor"}]} =
                     Change.parse_op(%{"op" => "revise", "proposal" => "TRF-2", "moves" => [mv(%{"successor" => "uc-3"})]})
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # IO-167: A proposal as sent to the service
       +  # IO-159: The service's answer to a proposal
          test "a BELONGS_TO edge with a from and no sections is malformed" do
            assert {:malformed, [%{at: "change.moves[0].edge"}]} =
                     moving([mv(%{"edge" => %{"to" => "UC-1", "rel" => "BELONGS_TO", "from" => "2"}})])
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # IO-167: A proposal as sent to the service
       +  # IO-159: The service's answer to a proposal
          test "an identifier is a prefix and a number or a dated number" do
            assert {:malformed, [%{at: "change.moves[0].record"}]} = moving([mv(%{"record" => "UC-abc"})])
          end
       diff --git a/service/test/recs_service/edge_moves_propose_test.exs b/service/test/recs_service/edge_moves_propose_test.exs
       index f3d6d44..7fe809c 100644
       --- a/service/test/recs_service/edge_moves_propose_test.exs
       +++ b/service/test/recs_service/edge_moves_propose_test.exs
       @@ -10,13 +10,18 @@ defmodule RecsService.EdgeMovesProposeTest do
                       m.successor AS successor, m.sections AS sections ORDER BY h.order
                """, %{p: p})
        
       +  # DD-62: Proposal
       +  # DD-58: Edge move
          test "the proposal holds each move, its successor by the identifier drawn", %{writer: w, conn: c} do
            _ = library!(w)
       +    # IO-159: The service's answer to a proposal
            assert {:ok, %{proposal: "TRF-2", ids: %{"?renew2" => "UC-3"}}} = propose(w, renew_successor(), moves: [return_move()])
       +    # DD-55: Handle
            assert [%{"record" => "UC-2", "rel" => "CITES", "from" => "2", "to" => "UC-1", "edge_sections" => ["4"],
                      "successor" => "UC-3", "sections" => ["5"]}] = held(c, "TRF-2")
          end
        
       +  # ADR-195 §Decision: Move an edge to a superseded record's successor, in place
          test "nothing moves while the proposal is open", %{writer: w, conn: c} do
            _ = library!(w)
            {:ok, _} = propose(w, renew_successor(), moves: [return_move()])
       @@ -24,12 +29,17 @@ defmodule RecsService.EdgeMovesProposeTest do
            assert {:ok, %{record: %{"text" => "2. A reserved book is refused, as [[UC-1 §4]] says.\n"}}} = Reads.show(c, "UC-2")
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # DD-58: Edge move
       +  # IO-159: The service's answer to a proposal
          test "a move of an edge the record does not hold is malformed", %{writer: w} do
            _ = library!(w)
            assert {:malformed, [%{at: "change.moves[0].edge"}]} =
                     propose(w, renew_successor(), moves: [return_move(%{"edge" => %{"to" => "UC-1", "sections" => ["3"], "from" => "2"}})])
          end
        
       +  # BR-225: A proposal moves each standing record's edge to what it supersedes
       +  # IO-159: The service's answer to a proposal
          test "a move of an edge of a record that does not stand is malformed", %{writer: w} do
            _ = library!(w)
            {:ok, _} = propose(w, draft("UC", "?lend", %{"sections" => [%{"kind" => "Step", "key" => "1", "text" => "x"}],
       @@ -38,24 +48,32 @@ defmodule RecsService.EdgeMovesProposeTest do
                     propose(w, renew_successor(), moves: [return_move(%{"record" => "UC-3", "edge" => %{"to" => "UC-1", "sections" => ["4"], "from" => "1"}})])
          end
        
       +  # BR-225: A proposal moves each standing record's edge to what it supersedes
       +  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
       +  # IO-159: The service's answer to a proposal
          test "a move of an edge of a record the same proposal supersedes is malformed", %{writer: w} do
            _ = library!(w)
            assert {:malformed, [%{at: "change.moves[0].record"}]} =
                     propose(w, [renew_successor(), draft("UC", "?return2", %{"supersedes" => ["UC-2"]})], moves: [return_move()])
          end
        
       +  # BR-223: No citation joins a missing record or section
       +  # IO-159: The service's answer to a proposal
          test "a move to a section its successor lacks is refused", %{writer: w} do
            _ = library!(w)
            assert {:refused, [%{rule: "cited_section_exists", rows: [%{"record" => "UC-2", "referenced" => "?renew2", "section" => "9"}]}]} =
                     propose(w, renew_successor(), moves: [return_move(%{"sections" => ["9"]})])
          end
        
       +  # UC-236 §var 2: Send a proposal
          test "a dry run holds no move", %{writer: w, conn: c} do
            _ = library!(w)
       +    # IO-159: The service's answer to a proposal
            {:ok, %{dry_run: true}} = propose(w, renew_successor(), moves: [return_move()], dry_run: true)
            assert [] = rows!(c, "MATCH (m:EdgeMove) RETURN m", %{})
          end
        
       +  # IO-167: A proposal as sent to the service
          test "a move of an edge the whole record holds has no from", %{writer: w, conn: c} do
            _ = standing!(w, [
              draft("UC", "?renew", %{"title" => "Renew a loan", "text" => "4. x\n", "sections" => [%{"kind" => "Step", "key" => "4", "text" => "x"}]}),
       @@ -67,6 +85,7 @@ defmodule RecsService.EdgeMovesProposeTest do
            assert [%{"record" => "UC-2", "from" => nil, "to" => "UC-1"}] = held(c, "TRF-2")
          end
        
       +  # IO-167: A proposal as sent to the service
          test "a move names the held edge's sections in any order", %{writer: w, conn: c} do
            _ = standing!(w, [
              draft("UC", "?renew", %{"title" => "Renew a loan", "text" => "3. x\n4. y\n",
       @@ -80,6 +99,7 @@ defmodule RecsService.EdgeMovesProposeTest do
            assert [%{"edge_sections" => ["4", "3"]}] = held(c, "TRF-2")
          end
        
       +  # DD-62: Proposal
          test "two moves in one proposal are held in order", %{writer: w, conn: c} do
            _ = standing!(w, [
              draft("UC", "?renew", %{"title" => "Renew a loan", "text" => "4. x\n", "sections" => [%{"kind" => "Step", "key" => "4", "text" => "x"}]}),
       diff --git a/service/test/recs_service/edge_moves_reads_test.exs b/service/test/recs_service/edge_moves_reads_test.exs
       index 87077d4..9bae105 100644
       --- a/service/test/recs_service/edge_moves_reads_test.exs
       +++ b/service/test/recs_service/edge_moves_reads_test.exs
       @@ -153,6 +153,8 @@ defmodule RecsService.EdgeOrderReadsTest do
                do: seed_edge(conn, "UC-2", section, rel, to)
          end
        
       +  # UI-131: The reply that lists a record's edges
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
          test "edges of one section to one record come by the edge's name, now and as of a version before a move", %{writer: w, conn: c} do
            {:ok, %{version: made, proposal: p}} = propose(w, renew_successor(), moves: [return_move()])
            {:ok, _} = agree(w, p)
       @@ -168,14 +170,18 @@ defmodule RecsService.EdgeOrderReadsTest do
            assert Reads.cites(c, "UC-2", as_of: made) == stood,
                   "cites as of a version before a move gives a section's edges to one record by the edge's name"
        
       +    # UI-119: The reply that shows a record
            assert {:ok, %{cites: ^stood}} = Reads.show(c, "UC-2", as_of: made),
                   "show as of a version before a move gives a section's edges to one record by the edge's name"
        
            for id <- ["BR-9", "BR-10"] do
       +      # UI-132: The reply that lists the records with an edge to a record
              assert Reads.cited_by(c, id) == cited.(id), "cited-by gives a section's edges to one record by the edge's name"
            end
          end
        
       +  # UI-132: The reply that lists the records with an edge to a record
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
          test "cited-by as of a version before a move gives a section's edges to one record by the edge's name, then by the sections they mean", %{writer: w, conn: c} do
            {:ok, %{version: made, proposal: p}} = propose(w, renew_successor(), moves: [return_move()])
            {:ok, _} = agree(w, p)
       @@ -190,6 +196,8 @@ defmodule RecsService.EdgeOrderReadsTest do
                   "cited-by as of a version before a move gives edges to one record by name, then by the sections they mean"
          end
        
       +  # UI-131: The reply that lists a record's edges
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
          test "edges of one section, to one record and of one name come by the sections they mean, now and as of a version before a move", %{writer: w, conn: c} do
            {:ok, %{version: made, proposal: p}} = propose(w, renew_successor(), moves: [return_move()])
            {:ok, _} = agree(w, p)
       @@ -205,9 +213,11 @@ defmodule RecsService.EdgeOrderReadsTest do
            assert Reads.cites(c, "UC-2", as_of: made) == stood,
                   "cites as of a version before a move gives edges alike but for the sections they mean by those sections"
        
       +    # UI-119: The reply that shows a record
            assert {:ok, %{cites: ^stood}} = Reads.show(c, "UC-2", as_of: made),
                   "show as of a version before a move gives edges alike but for the sections they mean by those sections"
        
       +    # UI-132: The reply that lists the records with an edge to a record
            assert Reads.cited_by(c, "BR-9") == cited, "cited-by gives edges alike but for the sections they mean by those sections"
          end
        
       @@ -215,6 +225,9 @@ defmodule RecsService.EdgeOrderReadsTest do
            do: %{"from" => "UC-2", "title" => "Return a book", "section" => section, "rel" => rel, "sections" => sections, "to" => to,
                  "to_title" => "t", "status" => "Retired", "successors" => []}
        
       +  # DD-63: Identifier
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
       +  # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
          test "check citations gives a section's edges to one record by the edge's name, now and as of a version before a move", %{writer: w, conn: c} do
            {:ok, %{version: made, proposal: p}} = propose(w, renew_successor(), moves: [return_move()])
            {:ok, _} = agree(w, p)
       @@ -228,6 +241,8 @@ defmodule RecsService.EdgeOrderReadsTest do
                   "check citations as of a version before a move gives a section's edges to one record by the edge's name"
          end
        
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
       +  # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
          test "check citations gives edges alike but for the sections they mean by those sections, now and as of a version before a move", %{writer: w, conn: c} do
            {:ok, %{version: made, proposal: p}} = propose(w, renew_successor(), moves: [return_move()])
            {:ok, _} = agree(w, p)
       diff --git a/service/test/recs_service/edge_moves_revise_test.exs b/service/test/recs_service/edge_moves_revise_test.exs
       index 8fd30ca..9ddec30 100644
       --- a/service/test/recs_service/edge_moves_revise_test.exs
       +++ b/service/test/recs_service/edge_moves_revise_test.exs
       @@ -14,6 +14,7 @@ defmodule RecsService.EdgeMovesReviseTest do
            :ok
          end
        
       +  # IO-160: A revision file
          test "a move replaces every move the proposal holds of that record's edges", %{writer: w, conn: c} do
            {:ok, _} = revise(w, "TRF-2", %{"records" => [renew_successor(%{"handle" => nil, "id" => "UC-3", "sections" => [
                         %{"kind" => "Step", "key" => "5", "text" => "a"}, %{"kind" => "Step", "key" => "6", "text" => "b"}]}) |> Map.delete("handle")],
       @@ -21,6 +22,7 @@ defmodule RecsService.EdgeMovesReviseTest do
            assert [%{"record" => "UC-2", "successor" => "UC-3", "sections" => ["6"]}] = held(c, "TRF-2")
          end
        
       +  # IO-160: A revision file
          test "a move of another record's edges is added", %{writer: w, conn: c} do
            _ = standing!(w, draft("UC", "?lend", %{"sections" => [%{"kind" => "Step", "key" => "1", "text" => "x"}],
                                                    "cites" => [%{"to" => "UC-1", "from" => "1"}]}))
       @@ -28,17 +30,24 @@ defmodule RecsService.EdgeMovesReviseTest do
            assert ["UC-2", "UC-4"] = held(c, "TRF-2") |> Enum.map(& &1["record"])
          end
        
       +  # IO-160: A revision file
          test "removing a record whose edges the proposal moves removes those moves, and abandons no record", %{writer: w, conn: c} do
            {:ok, _} = revise(w, "TRF-2", %{"remove" => ["UC-2"]})
            assert [] = held(c, "TRF-2")
       +    # BR-152: Only a proposed or an accepted record changes status
            assert {:ok, %{status: "Accepted"}} = RecsService.Reads.show(c, "UC-2")
            assert {:ok, %{status: "Proposed"}} = RecsService.Reads.show(c, "UC-3")
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # DD-62 §v6: Proposal
          test "removing the successor a held move goes to is malformed", %{writer: w} do
            assert {:malformed, [%{at: "proposal.moves[0].successor"}]} = revise(w, "TRF-2", %{"remove" => ["UC-3"]})
          end
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # DD-58: Edge move
       +  # IO-159: The service's answer to a proposal
          test "a fault in a move the revision sends is reported at its place in the revision", %{writer: w} do
            lend = fn h -> draft("UC", h, %{"sections" => [%{"kind" => "Step", "key" => "1", "text" => "x"}], "cites" => [%{"to" => "UC-1", "from" => "1"}]}) end
            _ = standing!(w, [lend.("?lend"), lend.("?lend2")])
       @@ -48,18 +57,24 @@ defmodule RecsService.EdgeMovesReviseTest do
                     revise(w, "TRF-2", %{"moves" => [%{"record" => "UC-5", "edge" => %{"to" => "UC-1", "from" => "9"}, "successor" => "UC-3"}]})
          end
        
       +  # IO-160: A revision file
          test "an abandoned record withdraws nothing, so removing the successor faults the held move at its successor only", %{writer: w} do
            {:ok, _} = revise(w, "TRF-2", %{"remove" => ["UC-2"]})
            {:ok, _} = revise(w, "TRF-2", %{"records" => [draft("UC", "?r", %{"supersedes" => ["UC-2"]})]})
            assert {:ok, _} = revise(w, "TRF-2", %{"remove" => ["UC-4"], "moves" => [return_move(%{"successor" => "UC-3"})]})
       +    # BR-229: A file or object not wholly in its form is refused whole
       +    # DD-62 §v6: Proposal
            assert {:malformed, [%{at: "proposal.moves[0].successor"}]} = revise(w, "TRF-2", %{"remove" => ["UC-3"]})
          end
        
       +  # BR-225: A proposal moves each standing record's edge to what it supersedes
       +  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
          test "a held move whose record the revision now withdraws is reported at its place in the proposal", %{writer: w} do
            assert {:malformed, [%{at: "proposal.moves[0].record"}]} =
                     revise(w, "TRF-2", %{"records" => [draft("UC", "?r", %{"supersedes" => ["UC-2"]})]})
          end
        
       +  # IO-160: A revision file
          test "a revision of the title alone keeps the moves", %{writer: w, conn: c} do
            {:ok, _} = revise(w, "TRF-2", %{"title" => "Renew loans for a fixed period"})
            assert [%{"record" => "UC-2"}] = held(c, "TRF-2")
       diff --git a/service/test/recs_service/edge_moves_test.exs b/service/test/recs_service/edge_moves_test.exs
       index b197094..c4acefa 100644
       --- a/service/test/recs_service/edge_moves_test.exs
       +++ b/service/test/recs_service/edge_moves_test.exs
       @@ -8,6 +8,8 @@ defmodule RecsService.EdgeMovesTest do
          defp rec(sections, fields \\ %{}), do: %{text: Enum.map_join(sections, "", fn {k, s} -> "#{k}. #{s}\n" end),
                                                sections: Enum.map(sections, fn {k, s} -> %{"key" => k, "text" => s} end), fields: fields}
        
       +  # ADR-195 §Decision: Move an edge to a superseded record's successor, in place
       +  # ADR-191 §Decision: Keep a node for each move of an edge
          test "the edge is rewritten where the section that holds it cites it, in the text and the section" do
            {r, [%{key: "", offset: 34, cited: "[[UC-1 §4]]"}, %{key: "section:2", offset: 31, cited: "[[UC-1 §4]]"}]} =
              EdgeMoves.rewrite(rec([{"2", "A reserved book is refused, as [[UC-1 §4]] says."}]), @move, ["2"])
       @@ -15,46 +17,61 @@ defmodule RecsService.EdgeMovesTest do
            assert [%{"text" => "A reserved book is refused, as [[UC-3 §5]] says."}] = r.sections
          end
        
       +  # ADR-195 §Decision: Move an edge to a superseded record's successor, in place
          test "each place the section cites it is rewritten" do
            {r, places} = EdgeMoves.rewrite(rec([{"2", "[[UC-1 §4]] and again [[UC-1 §4]]"}]), @move, ["2"])
            assert r.text == "2. [[UC-3 §5]] and again [[UC-3 §5]]\n"
       +    # ADR-191 §Decision: Keep a node for each move of an edge
            assert length(places) == 4
          end
        
       +  # ADR-195 §Decision: Move an edge to a superseded record's successor, in place
       +  # IO-167: A proposal as sent to the service
          test "another section's edge to the same record is left" do
            {r, _} = EdgeMoves.rewrite(rec([{"2", "[[UC-1 §4]]"}, {"3", "[[UC-1 §4]]"}]), @move, ["2", "3"])
            assert r.text == "2. [[UC-3 §5]]\n3. [[UC-1 §4]]\n"
          end
        
       +  # ADR-195 §Decision: Move an edge to a superseded record's successor, in place
       +  # IO-167: A proposal as sent to the service
          test "an edge the whole record holds is rewritten outside the sections that hold their own" do
            {r, _} = EdgeMoves.rewrite(rec([{"2", "[[UC-1 §4]]"}, {"3", "[[UC-1 §4]]"}]), %{@move | "from" => nil}, ["2"])
            assert r.text == "2. [[UC-1 §4]]\n3. [[UC-3 §5]]\n"
          end
        
       +  # IO-107: A block in a record's text
          test "an edge inside a block is no edge, and is left" do
            text = "#+begin_src lean\n[[UC-1 §4]]\n#+end_src\n"
            {r, []} = EdgeMoves.rewrite(%{text: text, sections: [], fields: %{}}, %{@move | "from" => nil}, [])
            assert r.text == text
          end
        
       +  # ADR-195 §Decision: Move an edge to a superseded record's successor, in place
       +  # IO-164: An edge in a record's text
          test "the edge is matched by its sections, in any order, and only by them" do
            move = %{@move | "edge_sections" => ["4", "5"], "from" => nil}
            {r, _} = EdgeMoves.rewrite(%{text: "[[UC-1 §5, §4]] [[UC-1 §4]]", sections: [], fields: %{}}, move, [])
            assert r.text == "[[UC-3 §5]] [[UC-1 §4]]"
          end
        
       +  # ADR-195 §Decision: Move an edge to a superseded record's successor, in place
       +  # IO-162: The text of a use case
          test "a field whose text holds the rewritten edge is rewritten with it" do
            text = "** Success guarantee\nAs [[UC-1 §4]] says.\n"
            {r, places} = EdgeMoves.rewrite(%{text: text, sections: [], fields: %{"success_guarantee" => "As [[UC-1 §4]] says."}}, %{@move | "from" => nil}, [])
            assert r.fields["success_guarantee"] == "As [[UC-3 §5]] says."
       +    # ADR-191 §Decision: Keep a node for each move of an edge
            assert Enum.any?(places, &(&1.key == "field:success_guarantee"))
          end
        
       +  # ADR-195 §Decision: Move an edge to a superseded record's successor, in place
          test "a text that does not cite the edge is unchanged, with no place" do
            r = rec([{"2", "Nothing cited."}])
            assert {^r, []} = EdgeMoves.rewrite(r, @move, ["2"])
          end
        
       +  # ADR-195 §Decision: Move an edge to a superseded record's successor, in place
       +  # IO-167: A proposal as sent to the service
          test "a field spanning two sections has only the citation the text rewrites rewritten" do
            base = rec([{"2", "[[UC-1 §4]]"}, {"3", "[[UC-1 §4]]"}])
            {r, _} = EdgeMoves.rewrite(%{base | fields: %{"both" => base.text}}, @move, ["2", "3"])
       @@ -71,9 +88,12 @@ defmodule RecsService.EdgeMovesTest do
          test "an offset counts characters, not bytes, of the text after the rewrite" do
            {r, [%{offset: 3, cited: "[[UC-1 §4]]"}]} =
              EdgeMoves.rewrite(%{text: "§§ [[UC-1 §4]]", sections: [], fields: %{}}, %{@move | "from" => nil}, [])
       +    # ADR-195 §Decision: Move an edge to a superseded record's successor, in place
            assert r.text == "§§ [[UC-3 §5]]"
          end
        
       +  # IO-107: A block in a record's text
       +  # IO-167: A proposal as sent to the service
          test "a field's citations are judged by the blocks of the text, not of the field" do
            text = "#+begin_src x\n[[UC-1 §4]]\n#+end_src\n"
            record = %{text: text, sections: [], fields: %{"cut" => "[[UC-1 §4]]\n#+end_src"}}
       @@ -85,6 +105,8 @@ defmodule RecsService.EdgeMovesTest do
            assert_raise ArgumentError, fn -> EdgeMoves.rewrite(%{base | fields: %{"twice" => "[[UC-1 §4]]"}}, @move, ["2", "3"]) end
          end
        
       +  # ADR-195 §Decision: Move an edge to a superseded record's successor, in place
       +  # IO-167: A proposal as sent to the service
          test "a field that occurs twice in the text, decided alike, is rewritten" do
            record = %{text: "[[UC-1 §4]] [[UC-1 §4]]", sections: [], fields: %{"twice" => "[[UC-1 §4]]"}}
            {r, _} = EdgeMoves.rewrite(record, %{@move | "from" => nil}, [])
       @@ -152,16 +174,19 @@ defmodule RecsService.EdgeMovesTest do
          @edge %{"to" => "UC-3", "rel" => "CITES", "sections" => ["5"], "from" => "2"}
          @plain %{text: "", sections: [], fields: %{}}
        
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
          test "read as of before the move, the edge names what it named" do
            {[e], _} = EdgeMoves.undo([@edge], @plain, [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"])], "2026-12-06T00:00:00Z")
            assert %{"to" => "UC-1", "sections" => ["4"]} = e
          end
        
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
          test "a move at or before the version read is kept" do
            {[e], _} = EdgeMoves.undo([@edge], @plain, [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"])], "2026-12-07T10:00:00Z")
            assert e == @edge
          end
        
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
          test "two moves of one edge are undone latest first" do
            moves = [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"]), hist("2026-12-08T10:00:00Z", 0, "UC-3", ["5"], "UC-5", ["2"])]
            edge = %{@edge | "to" => "UC-5", "sections" => ["2"]}
       @@ -169,6 +194,7 @@ defmodule RecsService.EdgeMovesTest do
            assert {[%{"to" => "UC-1"}], _} = EdgeMoves.undo([edge], @plain, moves, "2026-12-06T00:00:00Z")
          end
        
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
          test "the text is turned back where the move rewrote it" do
            before = rec([{"2", "A reserved book is refused, as [[UC-1 §4]] says."}])
            {now, places} = EdgeMoves.rewrite(before, @move, ["2"])
       @@ -176,6 +202,7 @@ defmodule RecsService.EdgeMovesTest do
            assert back == before
          end
        
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
          test "two moves at one version are undone in reverse order" do
            before = rec([{"2", "[[UC-1 §4]] [[UC-2 §1]]"}])
            m2 = %{@move | "to" => "UC-2", "edge_sections" => ["1"], "successor" => "UC-4", "sections" => []}
       @@ -185,26 +212,32 @@ defmodule RecsService.EdgeMovesTest do
            assert {_, ^before} = EdgeMoves.undo([], now, moves, "2026-12-06T00:00:00Z")
          end
        
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
          test "an edge no move touches is as it stands" do
            other = %{@edge | "to" => "UC-9"}
            assert {[^other], _} = EdgeMoves.undo([other], @plain, [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"])], "2026-12-06T00:00:00Z")
          end
        
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
       +  # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
          test "versions differing only in the width of their fraction are compared as instants" do
            moves = [hist("2026-12-07T10:00:00.5Z", 0, "UC-1", ["4"], "UC-3", ["5"]), hist("2026-12-07T10:00:00.500000001Z", 0, "UC-3", ["5"], "UC-5", ["2"])]
            edge = %{@edge | "to" => "UC-5", "sections" => ["2"]}
            assert {[%{"to" => "UC-3", "sections" => ["5"]}], _} = EdgeMoves.undo([edge], @plain, moves, "2026-12-07T10:00:00.5Z")
          end
        
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
          test "multibyte text, and a field spanning two sections, are restored exactly" do
            base = rec([{"2", "é§ [[UC-1 §4]] 日本"}, {"3", "😀 [[UC-1 §4]]"}])
            before = %{base | fields: %{"both" => base.text}}
            {now, places} = EdgeMoves.rewrite(before, @move, ["2", "3"])
       +    # IO-167: A proposal as sent to the service
            assert now.fields["both"] == now.text
            {_, back} = EdgeMoves.undo([@edge], now, [hist("2026-12-07T10:00:00Z", 0, "UC-1", ["4"], "UC-3", ["5"], places)], "2026-12-06T00:00:00Z")
            assert back == before
          end
        
       +  # ADR-191 §Consequences: Keep a node for each move of an edge
          test "a chain of two moves across two versions is undone with the text, one version at a time" do
            before = rec([{"2", "as [[UC-1 §4]] says"}])
            m2 = %{@move | "to" => "UC-3", "edge_sections" => ["5"], "successor" => "UC-5", "sections" => ["2"]}

2. Show that comments alone changed, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. Elixir's own reader says which lines of each file, at HEAD and as it is now, hold a comment and nothing else; with those lines put aside, the rest is compared as text. As comments are added, the lines after them move, so the lines' numbers are not compared:

       elixir -e '
         {files, 0} = System.cmd("git", ~w(diff --name-only HEAD))

         read = fn text ->
           {_, comments} = Code.string_to_quoted_with_comments!(text)
           said = Map.new(comments, &{&1.line, &1.text})
           numbered = text |> String.split("\n") |> Enum.with_index(1)
           {for({line, n} <- numbered, String.trim(line) != said[n], do: line), length(comments)}
         end

         for f <- String.split(files, "\n", trim: true) do
           {before, 0} = System.cmd("git", ["show", "HEAD:" <> f])
           {{rest, n}, {rest_now, n_now}} = {read.(before), read.(File.read!(f))}
           IO.puts("#{Path.basename(f)}: #{if rest == rest_now, do: "the same but for its comments", else: "MORE CHANGED"}, #{n} comments before, #{n_now} after")
         end'

   It gives "the same but for its comments" of each of 5 files, with these comments before and after: change_test.exs 32 and 86, edge_moves_propose_test.exs 0 and 20, edge_moves_reads_test.exs 33 and 48, edge_moves_revise_test.exs 0 and 15, edge_moves_test.exs 35 and 68. `git diff --shortstat` gives 5 files changed, 137 insertions(+), and `git diff --check` gives nothing.
3. Show that each new citation is the record's own name and holds sections the record has, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. It only reads, from the service at 127.0.0.1:4790, so it is not run in a network of its own. A key may hold a space, as var 2 does, and may be that of a step or an extension:

       cited() (
         root=$PWD
         cd /home/stag/src/workbench/recs-files-relatedb/recs_db || exit
         git -C "$root" diff -U0 HEAD | sed -nE 's/^\+ *# //p' | sort | uniq -c | while read -r n c; do
           said=right
           id=${c%%[ :]*}
           shown=$(./recs-db show "$id")
           sed -n 1p <<<"$shown" | grep -qxF "$id: ${c#*: }" || said=WRONG
           sed -n 2p <<<"$shown" | grep -q '^Accepted since ' || said=WRONG
           while read -r k; do
             [ -z "$k" ] || grep -qE "^((- )?$k\.|(Section|Violation|Step|Extension|Variation) $k:) " <<<"$shown" || said=WRONG
           done < <(sed -E 's/^[^ :]+([^:]*):.*/\1/; s/^ *§//; s/, §/\n/g' <<<"$c")
           echo "$n $said: $c"
         done
       )
       cited

   It gives these 34 lines, whose numbers add up to 137:

       1 right: ADR-151 §Consequences: Pass each version as a string, to the nanosecond
       2 right: ADR-185 §Consequences: Send each record change as its smallest unique representation
       14 right: ADR-191 §Consequences: Keep a node for each move of an edge
       3 right: ADR-191 §Decision: Keep a node for each move of an edge
       2 right: ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
       11 right: ADR-195 §Decision: Move an edge to a superseded record's successor, in place
       2 right: ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
       1 right: BR-152: Only a proposed or an accepted record changes status
       1 right: BR-211: A proposal has a title
       1 right: BR-223: No citation joins a missing record or section
       3 right: BR-225: A proposal moves each standing record's edge to what it supersedes
       19 right: BR-229: A file or object not wholly in its form is refused whole
       1 right: DD-55: Handle
       1 right: DD-55 §v1: Handle
       1 right: DD-56: Retirement
       3 right: DD-58: Edge move
       1 right: DD-58 §v1: Edge move
       1 right: DD-58 §v2: Edge move
       2 right: DD-62: Proposal
       1 right: DD-62 §v2: Proposal
       3 right: DD-62 §v6: Proposal
       2 right: DD-62 §v7: Proposal
       1 right: DD-63: Identifier
       2 right: IO-107: A block in a record's text
       1 right: IO-157: A handle or an identifier in a file
       22 right: IO-159: The service's answer to a proposal
       8 right: IO-160: A revision file
       1 right: IO-162: The text of a use case
       1 right: IO-164: An edge in a record's text
       17 right: IO-167: A proposal as sent to the service
       1 right: UC-236 §var 2: Send a proposal
       2 right: UI-119: The reply that shows a record
       2 right: UI-131: The reply that lists a record's edges
       3 right: UI-132: The reply that lists the records with an edge to a record

   Then show that each test of the 5 files has a citation above it or in it, but for the 4 of step 1:

       git diff --name-only HEAD | xargs awk '
         FNR == 1 { above = 0; name = "" }
         /^ *test "/ { name = FILENAME ": " $0; cited = above; tests++; match($0, /^ */); close_ = substr($0, 1, RLENGTH) "end" }
         /^ *# / { above = 1; if (name != "") cited = 1; next }
         name != "" && $0 == close_ { if (!cited) print "NONE: " name; name = "" }
         { above = 0 }
         END { print tests " tests" }'

   It gives these lines alone; at HEAD 69 tests have none:

       NONE: service/test/recs_service/edge_moves_test.exs:   test "a field that is no span of the text raises" do
       NONE: service/test/recs_service/edge_moves_test.exs:   test "a field that occurs twice in the text, decided differently, raises" do
       NONE: service/test/recs_service/edge_moves_test.exs:   test "an offset counts codepoints, a carriage return and line feed being two" do
       NONE: service/test/recs_service/edge_moves_test.exs:   test "a section that is no span of the text raises" do
       113 tests

4. Run the suite of the service after the last change, for `BR-241: Work is reported done only on checks run after its last change`. First see that `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. Then, from service/, `own_network mix test`, about 10 minutes: 839 tests, 0 failures. recs_db is not touched, so its suite is not run. No process and no recs-test-* folder of a test is left in $P/tmp. Then delete P, by its name, in a command of its own.
5. `git status --short` names the 5 files of step 1 alone. Commit them from a shell with your own HOME, each staged by its name, `git show --shortstat` giving 5 files changed, 137 insertions(+), with this message above the attribution lines your session gives you:

       service: each test of an edge's move and of a proposal as sent cites its record

       69 tests in 5 files of test/recs_service/ cited no record. 65 now cite the
       form, the data description, the decision, the business rule or the reply
       that carries what they assert; 4 rest on no standing record and are left as
       they were. No line but a comment changes.

       ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else
