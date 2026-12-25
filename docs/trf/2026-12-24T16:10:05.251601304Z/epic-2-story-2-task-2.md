---
carried-out: db48233f659856cac6c23a9bc399e6b8e9ce28de
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-25-comments-epic-2, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Signal nothing but by the exact process id of what you started. The commands are

       plan=docs/trf/2026-12-24T16:10:05.251601304Z/epic-2-story-2-task-2.md
       mkdir -p $P/home $P/tmp
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }

1. Give 61 of the 68 tests of epic-2-story-2.md's task 2, in 9 files of service/test/recs_service/, the citation of the record each rests on, for `ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else`; from inferences 150 to 152, 157, 158, 160, 161, 163, 164, 167, 169 and 174 to 182. 103 comments are added, and no other line changes. No test is new and none changes, as no behaviour does, so `BR-238: A test is removed or loosened only where a record it cites was withdrawn` holds.
   - A test is cited on the lines above it, and a check of another matter than the rest, or that rests on another record, on a line of its own above that check. "a folder a test is given is removed once the test ends though its relate serve did not start" of relate_process_test.exs is cited above one check alone.
   - A test cites an example of a business rule where it plays that example out, and the business rule whole elsewhere.
   - By file, tests cited and comments added: proposals_test.exs 24 and 45, revise_test.exs 7 and 13, writer_test.exs 13 and 22, handles_test.exs 4 and 8, sequence_test.exs 2 and 2, stamp_test.exs 3 and 3, relate_process_test.exs 5 and 6, relate_test.exs 1 and 1, store_check_test.exs 2 and 3.
   - 7 tests rest on no standing record, are given no comment, and are listed in the task's report with what each asserts, from inference 182:
     - proposals_test.exs, "agreeing to a proposal that does not exist names it": an agreement to TRF-9, which no proposal has, is refused, naming TRF-9.
     - writer_test.exs, "an interest is linked to a stakeholder shared across records": the interests of two use cases that name one stakeholder lead to one node of that stakeholder in the records store.
     - sequence_test.exs, "the last number drawn is kept on one node per prefix": the last number of a sequence is kept on one node, of its prefix.
     - stamp_test.exs, "nil stays nil": where there is no version, none is given.
     - relate_process_test.exs, "the child spec allows the shutdown its terminate can take": the process that runs relate serve is given 12 seconds to end.
     - relate_process_test.exs, "a relate serve killed while it is held leaves the holding to end as it was asked to": work done on a records store whose relate serve is killed meanwhile still gives its outcome.
     - relate_test.exs, "a statement #{why} is answered with what Relate says of it", run for two statements: a statement Relate refuses is answered with Relate's own words.
   - 7 tests rest on a record in part, and are listed in the task's report for the rest, from inferences 175 to 177 and 179:
     - proposals_test.exs, "agreeing accepts the proposal and every record it proposes, at one version": that the answer to an agreement gives the proposal's identifier and title.
     - proposals_test.exs, "abandoning marks the proposal and every record it proposes Abandoned, and a retired record still stands": that the answer to an abandonment gives the identifier and title of each record abandoned.
     - writer_test.exs, "a retirement carries its reason": that the record's own status change holds the reason.
     - handles_test.exs, "a handle is replaced inside an edge outside a block, and a bare handle stays as written": that a handle outside double brackets is left in the text.
     - handles_test.exs, "a record is bound: its identifier, text, fields, sections, citations and supersessions": the same, in a text and in a title.
     - relate_process_test.exs, "a folder a test is given is removed once the test ends though its relate serve did not start": what becomes of the tests' own folder.
     - store_check_test.exs, "a store with sections in the earlier shape is refused and left untouched": that sections in an earlier shape are what a start is refused for, and the command the refusal names.
   - 2 tests have a name that says other than they try, and are listed in the task's report, their names left, from inferences 169 and 181: "a malformed change is refused before it reaches the store" of writer_test.exs, which looks at the refusals and not at the records store, and "a migrated store starts" of store_check_test.exs, whose records store is new and empty, and which no migration has reached.

   `git apply` takes the difference once the 7 spaces before each line are gone:

       sed -n '/^       diff --git/,/^2\. /p' $plan | sed -n 's/^       //p' | git apply

   The difference:

       diff --git a/service/test/recs_service/handles_test.exs b/service/test/recs_service/handles_test.exs
       index 125da54..adc5bc2 100644
       --- a/service/test/recs_service/handles_test.exs
       +++ b/service/test/recs_service/handles_test.exs
       @@ -3,6 +3,9 @@ defmodule RecsService.HandlesTest do
        
          alias RecsService.Handles
        
       +  # IO-164: An edge in a record's text
       +  # IO-107: A block in a record's text
       +  # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
          test "a handle is replaced inside an edge outside a block, and a bare handle stays as written" do
            ids = %{"?quote" => "UL-36"}
            text = "A ?quote, see [[?quote §2, §3]] and [[?quote]].\n#+begin_src json\n{\"?quote\": \"[[?quote]]\"}\n#+end_src"
       @@ -23,10 +26,13 @@ defmodule RecsService.HandlesTest do
                     Handles.replace_edges(text, ids)
          end
        
       +  # IO-164: An edge in a record's text
       +  # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
          test "a described edge naming an identifier is left as written" do
            assert "[[UL-3][quote]]" == Handles.replace_edges("[[UL-3][quote]]", %{"?quote" => "UL-36"})
          end
        
       +  # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
          test "a record is bound: its identifier, text, fields, sections, citations and supersessions" do
            record = %{
              "handle" => "?r", "id" => nil, "kind" => "BR", "title" => "Uses ?t", "text" => "See [[?t]], not ?t.",
       @@ -46,6 +52,8 @@ defmodule RecsService.HandlesTest do
            assert bound["supersedes"] == ["UL-3", "BR-1"]
          end
        
       +  # IO-160: A revision file
       +  # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
          test "a record named by its identifier keeps it" do
            record = %{"handle" => nil, "id" => "UL-3", "title" => "t", "text" => "[[?n]]", "fields" => %{}, "sections" => [],
                       "cites" => [%{"from" => "UL-3", "to" => "?n", "section" => nil, "rel" => "CITES", "sections" => []}],
       diff --git a/service/test/recs_service/proposals_test.exs b/service/test/recs_service/proposals_test.exs
       index 62af012..aa3e215 100644
       --- a/service/test/recs_service/proposals_test.exs
       +++ b/service/test/recs_service/proposals_test.exs
       @@ -5,7 +5,10 @@ defmodule RecsService.ProposalsTest do
        
          alias RecsService.Reads
        
       +  # ADR-192 §Decision: Hold each proposal as a node, agreed to or abandoned whole
       +  # BR-211: A proposal has a title
          test "a proposal is a node with its title, made at the change's version, linked to what it proposes", %{writer: w, conn: c} do
       +    # IO-159: The service's answer to a proposal
            assert {:ok, %{version: v, proposal: "TRF-1", title: "Define a quote", ids: %{"?q" => "UL-1"}}} =
                     propose(w, [term("?q") | use_case_leading_to([term("?q")])], title: "Define a quote")
        
       @@ -16,10 +19,13 @@ defmodule RecsService.ProposalsTest do
                     RETURN p.title AS title, toString(p.recorded_at) AS at, collect(r.id) AS proposes
                     """)
        
       +    # ADR-204 §Consequences: Write each record change under a version of its own
            assert RecsService.Stamp.nine(at) == v
       +    # UL-130: Proposed
            assert {:ok, %{status: "Proposed"}} = Reads.show(c, "UL-1")
          end
        
       +  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
          test "each record takes the next number of its kind's sequence", %{writer: w} do
            assert {:ok, %{proposal: "TRF-1", ids: %{"?a" => "UL-1", "?b" => "BR-1", "?c" => "UL-2"}}} =
                     propose(w, [term("?a"), draft("BR", "?b"), term("?c") | use_case_leading_to([term("?a"), draft("BR", "?b"), term("?c")])])
       @@ -27,6 +33,8 @@ defmodule RecsService.ProposalsTest do
            assert {:ok, %{proposal: "TRF-2", ids: %{"?d" => "UL-3"}}} = propose(w, [term("?d") | use_case_leading_to([term("?d")])])
          end
        
       +  # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
       +  # IO-126: A record in a file
          test "handles are replaced in text, sections and edges", %{writer: w, conn: c} do
            {:ok, _} =
              propose(w, [
       @@ -70,6 +78,7 @@ defmodule RecsService.ProposalsTest do
                   "the step names #{lend} in place of ?lend, keeping the tab in the edge's section"
          end
        
       +  # ADR-192 §Decision, §Consequences: Hold each proposal as a node, agreed to or abandoned whole
          test "a retirement is an edge with its reason, and the record still stands", %{writer: w, conn: c} do
            standing_adr!(c)
        
       @@ -82,7 +91,9 @@ defmodule RecsService.ProposalsTest do
            assert {:ok, %{status: "Accepted"}} = Reads.show(c, "ADR-20261015-aaaa")
          end
        
       +  # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
          test "a refused proposal draws no number", %{writer: w} do
       +    # BR-223 §3: No citation joins a missing record or section
            assert {:refused, [%{rule: "referenced_record_exists"}]} =
                     propose(w, [term("?a", %{"cites" => [%{"to" => "BR-404"}]}) | use_case_leading_to([term("?a")])])
        
       @@ -97,6 +108,8 @@ defmodule RecsService.ProposalsTest do
            seed_status(c, "ADR-20261015-aaaa", "Accepted", 2)
          end
        
       +  # UC-194 §5: Agree to a proposal
       +  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
          test "agreeing accepts the proposal and every record it proposes, at one version", %{writer: w, conn: c} do
            {:ok, _} = propose(w, [term("?a"), draft("BR", "?b") | use_case_leading_to([term("?a"), draft("BR", "?b")])], title: "Define a quote")
            assert {:ok, %{version: v, proposal: "TRF-1", title: "Define a quote"}} = agree(w, "TRF-1")
       @@ -107,6 +120,7 @@ defmodule RecsService.ProposalsTest do
            end
          end
        
       +  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
          test "agreeing supersedes what the proposal's records supersede", %{writer: w, conn: c} do
            standing_adr!(c)
            {:ok, _} = propose(w, [draft("ADR", "?n", %{"supersedes" => ["ADR-20261015-aaaa"]}) | use_case_leading_to([draft("ADR", "?n")])])
       @@ -115,11 +129,13 @@ defmodule RecsService.ProposalsTest do
            assert RecsService.Stamp.nine(at) == v
          end
        
       +  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
          test "agreeing retires what the proposal retires, with the reason", %{writer: w, conn: c} do
            standing_adr!(c)
            {:ok, _} = propose(w, [], retires: [%{"id" => "ADR-20261015-aaaa", "reason" => "No longer holds."}], title: "Stop it")
            {:ok, _} = agree(w, "TRF-1")
            assert {:ok, %{status: "Retired", history: history}} = Reads.show(c, "ADR-20261015-aaaa")
       +    # UI-119 §2: The reply that shows a record
            assert %{"status" => "Retired", "reason" => "No longer holds."} = List.last(history)
          end
        
       @@ -127,6 +143,8 @@ defmodule RecsService.ProposalsTest do
            assert {:refused, [%{rule: "referenced_record_exists", rows: [%{"referenced" => "TRF-9"}]}]} = agree(w, "TRF-9")
          end
        
       +  # UC-198 §2: Abandon a proposal
       +  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
          test "abandoning marks the proposal and every record it proposes Abandoned, and a retired record still stands", %{writer: w, conn: c} do
            standing_adr!(c)
            {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])], retires: [%{"id" => "ADR-20261015-aaaa", "reason" => "Gone."}])
       @@ -136,42 +154,57 @@ defmodule RecsService.ProposalsTest do
            assert {:ok, %{status: "Accepted"}} = Reads.show(c, "ADR-20261015-aaaa")
          end
        
       +  # BR-213: An abandoned record keeps its text and its identifier
       +  # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
          test "an abandoned record keeps its number", %{writer: w} do
            {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])])
            {:ok, _} = abandon(w, "TRF-1")
            assert {:ok, %{ids: %{"?b" => "UL-2"}}} = propose(w, [term("?b") | use_case_leading_to([term("?b")])])
          end
        
       +  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
       +  # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
       +  # BR-214 §2: A record a revision removes from its proposal is abandoned
          test "a revision replaces a record by its identifier, wholesale, at its version", %{writer: w, conn: c} do
            {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])])
            {:ok, %{version: v}} = revise(w, "TRF-1", %{"records" => [%{"id" => "UL-1", "kind" => "UL", "title" => "Quote", "text" => "New.", "cites" => [%{"to" => "BC-99", "rel" => "BELONGS_TO"}]}]})
            assert {:ok, %{status: "Proposed", record: %{"title" => "Quote", "text" => "New.", "recorded_at" => ^v}}} = Reads.show(c, "UL-1")
          end
        
       +  # IO-160: A revision file
          test "a revision adds a record by handle, and a replaced record may cite it", %{writer: w, conn: c} do
            {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])])
        
       +    # IO-159: The service's answer to a proposal
            assert {:ok, %{ids: %{"?b" => "UL-2"}}} =
                     revise(w, "TRF-1", %{"records" => [
                       term("?b"),
                       %{"id" => "UL-1", "kind" => "UL", "title" => "Quote", "text" => "See [[?b]].", "cites" => [%{"to" => "?b"}, %{"to" => "BC-99", "rel" => "BELONGS_TO"}]}
                     ]})
        
       +    # ADR-192 §Decision: Hold each proposal as a node, agreed to or abandoned whole
            assert [%{"id" => "UC-1"}, %{"id" => "UL-1"}, %{"id" => "UL-2"}] =
                     rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[:PROPOSES]->(r) RETURN r.id AS id ORDER BY id")
        
       +    # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
            assert {:ok, %{record: %{"text" => "See [[UL-2]]."}}} = Reads.show(c, "UL-1")
          end
        
       +  # BR-214: A record a revision removes from its proposal is abandoned
          test "a record a revision removes is Abandoned, and the agreement leaves it so", %{writer: w, conn: c} do
            {:ok, _} = propose(w, [term("?a"), draft("BR", "?b") | use_case_leading_to([term("?a"), draft("BR", "?b")])])
            led = use_case_leading_to(["UL-1"]) |> hd() |> Map.delete("handle") |> Map.put("id", "UC-1")
       +    # IO-159: The service's answer to a proposal
            assert {:ok, %{abandoned: [%{"id" => "BR-1", "title" => "Title of ?b"}]}} = revise(w, "TRF-1", %{"records" => [led], "remove" => ["BR-1"]})
            {:ok, _} = agree(w, "TRF-1")
       +    # BR-152: Only a proposed or an accepted record changes status
            assert {:ok, %{status: "Abandoned"}} = Reads.show(c, "BR-1")
       +    # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
            assert {:ok, %{status: "Accepted"}} = Reads.show(c, "UL-1")
          end
        
       +  # IO-160: A revision file
       +  # ADR-192 §Decision: Hold each proposal as a node, agreed to or abandoned whole
          test "a revision adds or rewords a retirement, on one edge", %{writer: w, conn: c} do
            standing_adr!(c)
            {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])])
       @@ -180,21 +213,25 @@ defmodule RecsService.ProposalsTest do
            assert [%{"reason" => "Second."}] = rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[e:RETIRES]->() RETURN e.reason AS reason")
          end
        
       +  # IO-160: A revision file
          test "a retirement a revision removes leaves the record standing, with no edge", %{writer: w, conn: c} do
            standing_adr!(c)
            {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])], retires: [%{"id" => "ADR-20261015-aaaa", "reason" => "Gone."}])
            {:ok, _} = revise(w, "TRF-1", %{"remove" => ["ADR-20261015-aaaa"]})
            assert [] == rows!(c, "MATCH (:Proposal {id: 'TRF-1'})-[e:RETIRES]->() RETURN e")
            {:ok, _} = agree(w, "TRF-1")
       +    # BR-214 §3: A record a revision removes from its proposal is abandoned
            assert {:ok, %{status: "Accepted"}} = Reads.show(c, "ADR-20261015-aaaa")
          end
        
       +  # IO-160: A revision file
          test "a revision may give the proposal a new title", %{writer: w, conn: c} do
            {:ok, _} = propose(w, [term("?a") | use_case_leading_to([term("?a")])])
            {:ok, _} = revise(w, "TRF-1", %{"title" => "Define a price"})
            assert [%{"t" => "Define a price"}] = rows!(c, "MATCH (p:Proposal {id: 'TRF-1'}) RETURN p.title AS t")
          end
        
       +  # UC-194 §6: Agree to a proposal
          test "an agreement answers each standing record and open proposal that rests on what it superseded", %{writer: w} do
            _ = standing!(w, [draft("BR", "?old") | use_case_leading_to([draft("BR", "?old")])])
            {:ok, %{proposal: other}} = propose(w, draft("UC", "?other", %{"cites" => [%{"to" => "BR-1"}]}), title: "Other")
       @@ -207,6 +244,7 @@ defmodule RecsService.ProposalsTest do
            assert [%{"id" => "UC-3", "section" => "3", "rel" => "CITES"}] == Enum.map(records, &Map.take(&1, ["id", "section", "rel"]))
          end
        
       +  # UC-194 §6: Agree to a proposal
          test "an agreement answers each use case that calls what it superseded", %{writer: w} do
            _ = standing!(w, draft("UC", "?old"))
            {:ok, %{proposal: p}} = propose(w, [draft("UC", "?caller", %{"text" => "2. Ola [[UC-1][agrees]].\n", "sections" => [%{"kind" => "Step", "key" => "2", "text" => "Ola [[UC-1][agrees]]."}], "cites" => [%{"to" => "UC-1", "from" => "2", "rel" => "CALLS"}]}), draft("UC", "?new", %{"supersedes" => ["UC-1"]})])
       @@ -215,6 +253,7 @@ defmodule RecsService.ProposalsTest do
                     agree(w, p)
          end
        
       +  # UC-194 §6: Agree to a proposal
          test "an agreement answers each I/O format that imports what it superseded", %{writer: w} do
            _ = standing!(w, [draft("IO", "?old") | use_case_leading_to([draft("IO", "?old")])])
        
       @@ -226,6 +265,7 @@ defmodule RecsService.ProposalsTest do
                     agree(w, p)
          end
        
       +  # UC-194 §6: Agree to a proposal
          test "an agreement answers each term that belongs to a bounded context it superseded", %{writer: w} do
            _ = standing!(w, [draft("BC", "?old") | use_case_leading_to([draft("BC", "?old")])])
        
       @@ -237,17 +277,20 @@ defmodule RecsService.ProposalsTest do
                     agree(w, p)
          end
        
       +  # UC-194 §6a: Agree to a proposal
          test "an agreement that supersedes and retires nothing answers nothing to attend to", %{writer: w} do
            {:ok, %{proposal: p}} = propose(w, [term("?a") | use_case_leading_to([term("?a")])])
            assert {:ok, %{attention: []}} = agree(w, p)
          end
        
       +  # UC-194 §6: Agree to a proposal
          test "an agreement answers what rests on a record it retired", %{writer: w} do
            _ = standing!(w, [draft("BR", "?old"), draft("UC", "?uc", %{"cites" => [%{"to" => "?old"}]})])
            {:ok, %{proposal: p}} = propose(w, [], retires: [%{"id" => "BR-1", "reason" => "Gone."}], title: "Retire")
            assert {:ok, %{attention: [%{"id" => "BR-1", "status" => "Retired", "records" => [%{"id" => "UC-1"}]}]}} = agree(w, p)
          end
        
       +  # UC-194 §6: Agree to a proposal
          test "an agreement answers each open proposal that would retire what it retired", %{writer: w} do
            old = draft("BR", "?old")
            _ = standing!(w, [old | use_case_leading_to([old])])
       @@ -268,6 +311,8 @@ defmodule RecsService.ProposalsTest do
                     agree(w, first)
          end
        
       +  # UC-194 §6: Agree to a proposal
       +  # DD-63: Identifier
          test "an agreement answers its withdrawn records in identifier order", %{writer: w} do
            _ = standing!(w, [draft("BR", "?a") | use_case_leading_to([draft("BR", "?a")])])
            _ = standing!(w, [draft("BR", "?b") | use_case_leading_to([draft("BR", "?b")])])
       diff --git a/service/test/recs_service/relate_process_test.exs b/service/test/recs_service/relate_process_test.exs
       index 7109ffc..6872721 100644
       --- a/service/test/recs_service/relate_process_test.exs
       +++ b/service/test/recs_service/relate_process_test.exs
       @@ -1,6 +1,7 @@
        defmodule RecsService.RelateProcessTest do
          use RecsService.RelateCase, async: false
        
       +  # ADR-180 §Consequences: Store the graph of the records in a Relate database
          test "a second relate serve on the same store is refused", %{store: store} do
            Process.flag(:trap_exit, true)
        
       @@ -14,6 +15,7 @@ defmodule RecsService.RelateProcessTest do
            assert output =~ "storage locked"
          end
        
       +  # BR-256: However the service ends, nothing it started still holds its records store
          test "stopping the process stops relate serve", %{relate: relate} do
            os_pid = RecsService.RelateProcess.os_pid(relate)
            stop_supervised!(RecsService.Writer)
       @@ -22,6 +24,7 @@ defmodule RecsService.RelateProcessTest do
            assert {_, 1} = System.cmd("kill", ["-0", Integer.to_string(os_pid)], stderr_to_stdout: true)
          end
        
       +  # ADR-180 §Consequences: Store the graph of the records in a Relate database
          test "a second relate serve on a held store never counts as started", %{store: store} do
            Process.flag(:trap_exit, true)
        
       @@ -37,6 +40,7 @@ defmodule RecsService.RelateProcessTest do
            end
          end
        
       +  # BR-256: However the service ends, nothing it started still holds its records store
          test "a relate serve that never listens is stopped when the start fails", %{store: store} do
            Process.flag(:trap_exit, true)
            dir = Path.dirname(store)
       @@ -45,6 +49,7 @@ defmodule RecsService.RelateProcessTest do
            File.write!(script, "#!/bin/sh\necho $$ > #{pid_file}\nexec sleep 300\n")
            File.chmod!(script, 0o755)
        
       +    # UC-239 §4a: Start the records service
            assert {:error, {:relate_serve_did_not_start, ""}} =
                     RecsService.RelateProcess.start_link(
                       bin: script,
       @@ -69,6 +74,7 @@ defmodule RecsService.RelateProcessTest do
            dir = make_folder!(name)
            assert File.dir?(dir), "the folder is there while the test runs"
        
       +    # UC-239 §4a: Start the records service
            assert {:error, {%ArgumentError{}, _}} =
                     RecsService.RelateProcess.start_link(
                       bin: Path.join(dir, "no-relate"),
       diff --git a/service/test/recs_service/relate_test.exs b/service/test/recs_service/relate_test.exs
       index 20113fd..86a700a 100644
       --- a/service/test/recs_service/relate_test.exs
       +++ b/service/test/recs_service/relate_test.exs
       @@ -3,6 +3,7 @@ defmodule RecsService.RelateTest do
        
          alias RecsService.{Reads, Relate, RelateProcess}
        
       +  # ADR-175 §Decision, §Consequences: Manage concurrent access to the records through a service we ship
          test "a statement Relate refuses rolls back its transaction and the connection keeps working",
               %{conn: c} do
            assert {:error, {:relate, _}} =
       diff --git a/service/test/recs_service/revise_test.exs b/service/test/recs_service/revise_test.exs
       index 144637c..4ac5586 100644
       --- a/service/test/recs_service/revise_test.exs
       +++ b/service/test/recs_service/revise_test.exs
       @@ -10,6 +10,7 @@ defmodule RecsService.ReviseTest do
            Map.merge(%{"id" => id, "kind" => kind, "title" => "Title of #{id}", "text" => "Text of #{id}"}, extra)
          end
        
       +  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
          test "a revision replaces title, text, fields, sections, citations and supersedes wholesale", %{
            writer: w,
            conn: c
       @@ -38,6 +39,7 @@ defmodule RecsService.ReviseTest do
              })
        
            assert {:ok, %{version: s2}} = revise(w, "TRF-2", %{"records" => [second]})
       +    # ADR-204 §Consequences: Write each record change under a version of its own
            assert s2 > s1
        
            assert {:ok, shown} = Reads.show(c, "UC-2", [])
       @@ -45,13 +47,17 @@ defmodule RecsService.ReviseTest do
            assert shown.record["text"] == "New text"
            assert shown.record["summary"] == "new"
            refute Map.has_key?(shown.record, "goal")
       +    # ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
            assert shown.record["recorded_at"] == s2
            assert [%{"key" => "step9"}] = shown.sections
            assert shown.cites == []
       +    # BR-214 §2: A record a revision removes from its proposal is abandoned
            assert shown.status == "Proposed"
       +    # ADR-196 §Decision: Keep the history of the records as times and status-change nodes
            assert [%{"status" => "Proposed"}] = shown.history
          end
        
       +  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
          test "a revision can cite and supersede anew", %{writer: w, conn: c} do
            records = [draft("ADR", "?adr", %{"sections" => [section("s1", "One")]}), draft("ADR", "?old")]
            %{"?adr" => "ADR-1", "?old" => "ADR-2"} = standing!(w, records ++ use_case_leading_to(records))
       @@ -76,6 +82,7 @@ defmodule RecsService.ReviseTest do
                     rows!(c, "MATCH (:Record {id: 'ADR-3'})-[e]->(:Record) RETURN count(e) AS n")
          end
        
       +  # ADR-169 §Decision, §Consequences: Hold the write rules in the records service
          test "a revision is held to the rules a proposal is", %{writer: w} do
            old = draft("ADR", "?old")
            %{"?old" => "ADR-1"} = standing!(w, [old | use_case_leading_to([old])])
       @@ -94,6 +101,7 @@ defmodule RecsService.ReviseTest do
                     broken_rules(revise(w, "TRF-2", %{"records" => [replacement("ADR-2", %{"kind" => "BR"})]}))
          end
        
       +  # ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
          test "a refused revision leaves the proposal as it was", %{writer: w, conn: c} do
            adr = draft("ADR", "?adr")
            {:ok, _} = propose(w, [adr | use_case_leading_to([adr])])
       @@ -106,6 +114,8 @@ defmodule RecsService.ReviseTest do
            assert {:ok, %{record: %{"title" => "Title of " <> _}}} = Reads.show(c, "ADR-1", [])
          end
        
       +  # BR-214 §2: A record a revision removes from its proposal is abandoned
       +  # ADR-196 §Decision: Keep the history of the records as times and status-change nodes
          test "a revision adds no status change", %{writer: w, conn: c} do
            adr = draft("ADR", "?adr")
            {:ok, _} = propose(w, [adr | use_case_leading_to([adr])])
       @@ -115,6 +125,7 @@ defmodule RecsService.ReviseTest do
                     rows!(c, "MATCH (:Record {id: 'ADR-1'})-[:STATUS_CHANGE]->(s) RETURN count(s) AS n")
          end
        
       +  # UC-194 §3a, §5: Agree to a proposal
          test "a revised proposal can be accepted", %{writer: w} do
            adr = draft("ADR", "?adr")
            {:ok, _} = propose(w, [adr | use_case_leading_to([adr])])
       @@ -122,10 +133,12 @@ defmodule RecsService.ReviseTest do
            assert {:ok, _} = agree(w, "TRF-1")
          end
        
       +  # UC-236 §var 2: Send a proposal
          test "a dry-run revision writes nothing", %{writer: w, conn: c} do
            adr = draft("ADR", "?adr")
            {:ok, _} = propose(w, [adr | use_case_leading_to([adr])])
        
       +    # IO-159: The service's answer to a proposal
            assert {:ok, %{dry_run: true}} =
                     revise(w, "TRF-1", %{"records" => [replacement("ADR-1", %{"title" => "Dry"})]}, dry_run: true)
        
       diff --git a/service/test/recs_service/sequence_test.exs b/service/test/recs_service/sequence_test.exs
       index 72e42f1..6216ba2 100644
       --- a/service/test/recs_service/sequence_test.exs
       +++ b/service/test/recs_service/sequence_test.exs
       @@ -8,12 +8,14 @@ defmodule RecsService.SequenceTest do
            n
          end
        
       +  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
          test "each prefix draws 1, 2, 3 from a sequence of its own", %{conn: c} do
            assert [1, 2, 3] == for(_ <- 1..3, do: draw(c, "UL"))
            assert 1 == draw(c, "TRF")
            assert 4 == draw(c, "UL")
          end
        
       +  # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
          test "a number drawn in a rolled-back transaction is drawn again", %{conn: c} do
            assert 1 == draw(c, "BR")
        
       diff --git a/service/test/recs_service/stamp_test.exs b/service/test/recs_service/stamp_test.exs
       index b4d212e..8e85db1 100644
       --- a/service/test/recs_service/stamp_test.exs
       +++ b/service/test/recs_service/stamp_test.exs
       @@ -3,14 +3,17 @@ defmodule RecsService.StampTest do
        
          alias RecsService.Stamp
        
       +  # ADR-151 §Decision, §Consequences: Pass each version as a string, to the nanosecond
          test "a stamp Relate gives with its trailing zeros dropped carries nine digits" do
            assert Stamp.nine("2026-11-28T13:43:22.51666736Z") == "2026-11-28T13:43:22.516667360Z"
          end
        
       +  # ADR-151 §Decision, §Consequences: Pass each version as a string, to the nanosecond
          test "a stamp Relate gives with no fraction carries nine zeros" do
            assert Stamp.nine("2026-11-28T13:43:22Z") == "2026-11-28T13:43:22.000000000Z"
          end
        
       +  # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
          test "a stamp with nine digits is unchanged" do
            assert Stamp.nine("2026-11-28T13:43:22.516667361Z") == "2026-11-28T13:43:22.516667361Z"
          end
       diff --git a/service/test/recs_service/store_check_test.exs b/service/test/recs_service/store_check_test.exs
       index b09892c..fd2c200 100644
       --- a/service/test/recs_service/store_check_test.exs
       +++ b/service/test/recs_service/store_check_test.exs
       @@ -1,6 +1,7 @@
        defmodule RecsService.StoreCheckTest do
          use RecsService.RelateCase, async: false
        
       +  # UC-239 §4a, §4a1: Start the records service
          test "a store with sections in the earlier shape is refused and left untouched", %{conn: conn} do
            Process.flag(:trap_exit, true)
            rows!(conn, "CREATE (:Part {key: '1', text: 'a step'})")
       @@ -8,9 +9,11 @@ defmodule RecsService.StoreCheckTest do
            assert {:error, message} = RecsService.StoreCheck.start_link(conn: conn, name: nil)
            assert message =~ "earlier shape"
            assert message =~ "mix recs.migrate_sections --store"
       +    # BR-249: Starting the records service loses no record change
            assert [%{"n" => 1}] = rows!(conn, "MATCH (p:Part) RETURN count(p) AS n")
          end
        
       +  # UC-239 §4: Start the records service
          test "a migrated store starts", %{conn: conn} do
            assert {:ok, pid} = RecsService.StoreCheck.start_link(conn: conn, name: nil)
            assert Process.alive?(pid)
       diff --git a/service/test/recs_service/writer_test.exs b/service/test/recs_service/writer_test.exs
       index 8a51516..943a3cc 100644
       --- a/service/test/recs_service/writer_test.exs
       +++ b/service/test/recs_service/writer_test.exs
       @@ -37,6 +37,8 @@ defmodule RecsService.WriterTest do
            version
          end
        
       +  # ADR-196 §Decision: Keep the history of the records as times and status-change nodes
       +  # ADR-204 §Decision: Write each record change under a version of its own
          test "a proposed record is recorded with its stamp and a Proposed status change", %{
            writer: w,
            conn: c
       @@ -61,11 +63,14 @@ defmodule RecsService.WriterTest do
                     )
          end
        
       +  # ADR-151 §Decision: Pass each version as a string, to the nanosecond
       +  # IO-159: The service's answer to a proposal
          test "the stamp carries nanoseconds as a string", %{writer: w} do
            {:ok, %{version: stamp}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])])
            assert stamp =~ ~r/^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{9}Z$/
          end
        
       +  # ADR-204 §Decision: Write each record change under a version of its own
          test "every record and status change in one change shares one stamp", %{writer: w, conn: c} do
            {:ok, %{version: stamp}} = propose(w, [term("?a"), term("?b") | use_case_leading_to([term("?a"), term("?b")])])
        
       @@ -80,6 +85,7 @@ defmodule RecsService.WriterTest do
                     )
          end
        
       +  # ADR-205 §Consequences: Take each record change's version from Relate's clock
          test "stamps strictly increase from change to change", %{writer: w} do
            stamps =
              for n <- 1..5 do
       @@ -136,6 +142,7 @@ defmodule RecsService.WriterTest do
            assert last_version(c) == version, "the clock node holds the version"
          end
        
       +  # ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
          test "changes sent at once are applied one at a time, each with its own stamp", %{writer: w} do
            results =
              1..8
       @@ -144,16 +151,21 @@ defmodule RecsService.WriterTest do
        
            stamps = for {:ok, %{version: s}} <- results, do: s
            assert length(stamps) == 8
       +    # ADR-204 §Consequences: Write each record change under a version of its own
            assert length(Enum.uniq(stamps)) == 8
          end
        
       +  # ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
          test "a change that breaks a write rule leaves the store unchanged", %{writer: w, conn: c} do
            [%{"last" => before}] = rows!(c, "MATCH (k:Clock) RETURN toString(k.last) AS last")
       +    # BR-223 §3: No citation joins a missing record or section
            assert {:refused, _} = propose(w, [term("?a"), term("?b", %{"cites" => [%{"to" => "BR-404"}]}) | use_case_leading_to([term("?a"), term("?b")])])
            assert [%{"n" => 1}] = rows!(c, "MATCH (r:Record) RETURN count(r) AS n")
            assert [%{"last" => ^before}] = rows!(c, "MATCH (k:Clock) RETURN toString(k.last) AS last")
          end
        
       +  # IO-159: The service's answer to a proposal
       +  # BR-223 §3: No citation joins a missing record or section
          test "a refusal names each broken rule and what broke it", %{writer: w} do
            assert {:refused, [%{rule: "referenced_record_exists", rows: [%{"referenced" => "BR-404"}]}]} =
                     propose(w, [term("?a", %{"cites" => [%{"to" => "BR-404"}]}) | use_case_leading_to([term("?a")])])
       @@ -167,12 +179,16 @@ defmodule RecsService.WriterTest do
            assert last_version(c) == before, "a dry run leaves the clock node as it was"
          end
        
       +  # ADR-185 §Consequences: Send each record change as its smallest unique representation
          test "a malformed change is refused before it reaches the store", %{writer: w} do
            assert {:malformed, [_ | _]} = Writer.apply_change(w, %{"op" => "frobnicate"})
       +    # BR-229: A file or object not wholly in its form is refused whole
            assert {:malformed, [_ | _]} = propose(w, term("?term", %{"kind" => "Nope"}))
            assert {:malformed, [_ | _]} = Writer.apply_change(w, [])
          end
        
       +  # ADR-180 §Decision: Store the graph of the records in a Relate database
       +  # IO-167: A proposal as sent to the service
          test "a record's sections are written with it, under their kind", %{writer: w, conn: c} do
            {:ok, _} =
              propose(
       @@ -225,6 +241,8 @@ defmodule RecsService.WriterTest do
                     """)
          end
        
       +  # ADR-180 §Decision: Store the graph of the records in a Relate database
       +  # DD-61: Edge
          test "a citation names the sections it cites, from the section that cites them", %{
            writer: w,
            conn: c
       @@ -248,6 +266,7 @@ defmodule RecsService.WriterTest do
                     """)
          end
        
       +  # IO-167: A proposal as sent to the service
          test "a citation may be a use of a term, a call or an import", %{writer: w, conn: c} do
            %{"?ul" => "UL-1", "?uc" => "UC-1", "?dd" => "DD-1"} =
              standing!(w, [term("?ul"), draft("UC", "?uc"), draft("DD", "?dd") | use_case_leading_to([term("?ul"), draft("DD", "?dd")])])
       @@ -271,6 +290,7 @@ defmodule RecsService.WriterTest do
                       "MATCH (:Record {id: 'UC-3'})-[e]->(:Record) WITH type(e) AS t ORDER BY t RETURN collect(t) AS t"
                     )
        
       +    # BR-229: A file or object not wholly in its form is refused whole
            assert {:malformed, _} =
                     propose(
                       w,
       @@ -278,6 +298,7 @@ defmodule RecsService.WriterTest do
                     )
          end
        
       +  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
          test "agreeing to a successor supersedes what it supersedes, under the same stamp", %{
            writer: w,
            conn: c
       @@ -298,6 +319,7 @@ defmodule RecsService.WriterTest do
                     )
          end
        
       +  # ADR-192 §Decision, §Consequences: Hold each proposal as a node, agreed to or abandoned whole
          test "a retirement carries its reason", %{writer: w, conn: c} do
            term = term("?term")
            %{"?term" => "UL-1"} = standing!(w, [term | use_case_leading_to([term, "BC-99"])])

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

   It gives "the same but for its comments" of each of 9 files, with these comments before and after: handles_test.exs 4 and 12, proposals_test.exs 12 and 57, relate_process_test.exs 19 and 25, relate_test.exs 7 and 8, revise_test.exs 10 and 23, sequence_test.exs 0 and 2, stamp_test.exs 0 and 3, store_check_test.exs 0 and 3, writer_test.exs 11 and 33. `git diff --shortstat` gives 9 files changed, 103 insertions(+), and `git diff --check` gives nothing.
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

   It gives these 48 lines, whose numbers add up to 103:

       1 right: ADR-151 §Consequences: Pass each version as a string, to the nanosecond
       2 right: ADR-151 §Decision, §Consequences: Pass each version as a string, to the nanosecond
       1 right: ADR-151 §Decision: Pass each version as a string, to the nanosecond
       1 right: ADR-169 §Decision, §Consequences: Hold the write rules in the records service
       3 right: ADR-175 §Consequences: Manage concurrent access to the records through a service we ship
       1 right: ADR-175 §Decision, §Consequences: Manage concurrent access to the records through a service we ship
       2 right: ADR-180 §Consequences: Store the graph of the records in a Relate database
       2 right: ADR-180 §Decision: Store the graph of the records in a Relate database
       1 right: ADR-185 §Consequences: Send each record change as its smallest unique representation
       9 right: ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
       2 right: ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
       9 right: ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
       2 right: ADR-192 §Decision, §Consequences: Hold each proposal as a node, agreed to or abandoned whole
       3 right: ADR-192 §Decision: Hold each proposal as a node, agreed to or abandoned whole
       2 right: ADR-196 §Consequences: Keep the history of the records as times and status-change nodes
       3 right: ADR-196 §Decision: Keep the history of the records as times and status-change nodes
       3 right: ADR-204 §Consequences: Write each record change under a version of its own
       2 right: ADR-204 §Decision: Write each record change under a version of its own
       1 right: ADR-205 §Consequences: Take each record change's version from Relate's clock
       1 right: BR-152: Only a proposed or an accepted record changes status
       1 right: BR-211: A proposal has a title
       1 right: BR-213: An abandoned record keeps its text and its identifier
       3 right: BR-214 §2: A record a revision removes from its proposal is abandoned
       1 right: BR-214 §3: A record a revision removes from its proposal is abandoned
       1 right: BR-214: A record a revision removes from its proposal is abandoned
       3 right: BR-223 §3: No citation joins a missing record or section
       2 right: BR-229: A file or object not wholly in its form is refused whole
       1 right: BR-249: Starting the records service loses no record change
       2 right: BR-256: However the service ends, nothing it started still holds its records store
       1 right: DD-61: Edge
       1 right: DD-63: Identifier
       1 right: IO-107: A block in a record's text
       1 right: IO-126: A record in a file
       6 right: IO-159: The service's answer to a proposal
       5 right: IO-160: A revision file
       2 right: IO-164: An edge in a record's text
       2 right: IO-167: A proposal as sent to the service
       1 right: UC-194 §3a, §5: Agree to a proposal
       1 right: UC-194 §5: Agree to a proposal
       1 right: UC-194 §6a: Agree to a proposal
       7 right: UC-194 §6: Agree to a proposal
       1 right: UC-198 §2: Abandon a proposal
       1 right: UC-236 §var 2: Send a proposal
       1 right: UC-239 §4a, §4a1: Start the records service
       2 right: UC-239 §4a: Start the records service
       1 right: UC-239 §4: Start the records service
       1 right: UI-119 §2: The reply that shows a record
       1 right: UL-130: Proposed

   Then show that each test of the 9 files has a citation above it or in it, but for the 7 of step 1:

       git diff --name-only HEAD | xargs awk '
         FNR == 1 { above = 0; name = "" }
         /^ *test "/ { name = FILENAME ": " $0; cited = above; tests++; match($0, /^ */); close_ = substr($0, 1, RLENGTH) "end" }
         /^ *# / { above = 1; if (name != "") cited = 1; next }
         name != "" && $0 == close_ { if (!cited) print "NONE: " name; name = "" }
         { above = 0 }
         END { print tests " tests" }'

   It gives these lines alone; at HEAD 68 tests have none:

       NONE: service/test/recs_service/proposals_test.exs:   test "agreeing to a proposal that does not exist names it", %{writer: w} do
       NONE: service/test/recs_service/relate_process_test.exs:   test "the child spec allows the shutdown its terminate can take" do
       NONE: service/test/recs_service/relate_process_test.exs:   test "a relate serve killed while it is held leaves the holding to end as it was asked to" do
       NONE: service/test/recs_service/relate_test.exs:     test "a statement #{why} is answered with what Relate says of it", %{conn: c} do
       NONE: service/test/recs_service/sequence_test.exs:   test "the last number drawn is kept on one node per prefix", %{conn: c} do
       NONE: service/test/recs_service/stamp_test.exs:   test "nil stays nil" do
       NONE: service/test/recs_service/writer_test.exs:   test "an interest is linked to a stakeholder shared across records", %{writer: w, conn: c} do
       98 tests

4. Run the suite of the service after the last change, for `BR-241: Work is reported done only on checks run after its last change`. First see that `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. Then, from service/, `own_network mix test`, about 10 minutes: 839 tests, 0 failures. recs_db is not touched, so its suite is not run. No process and no recs-test-* folder of a test is left in $P/tmp. Then delete P, by its name, in a command of its own.
5. `git status --short` names the 9 files of step 1 alone. Commit them from a shell with your own HOME, each staged by its name, `git show --shortstat` giving 9 files changed, 103 insertions(+), with this message above the attribution lines your session gives you:

       service: each test of a proposal's making and writing cites its record

       68 tests in 9 files of test/recs_service/ cited no record. 61 now cite the
       use case, the business rule, the decision or the form that carries what they
       assert; 7 rest on no standing record and are left as they were. No line but
       a comment changes.

       ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else
