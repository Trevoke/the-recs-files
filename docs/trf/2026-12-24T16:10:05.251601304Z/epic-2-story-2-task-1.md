---
carried-out: ace83d6f1e36beaeb607dd5f275a2ef5fd8cc4e1
---
Every command is run in bash from the root of the worktree, on the branch trf-2026-12-25-comments-epic-2, but where a step says otherwise, and all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, so every run of tests is in a network of its own, with a scratch HOME; the tools are named by their folders, as asdf finds none with another HOME. Signal nothing but by the exact process id of what you started. The commands are

       plan=docs/trf/2026-12-24T16:10:05.251601304Z/epic-2-story-2-task-1.md
       mkdir -p $P/home $P/tmp
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       unset HISTFILE RECS_STORE RECS_PLACE
       export RECS_RELATE_BIN=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
       own_network() { unshare -rn sh -c 'ip link set lo up; exec setsid -w unshare -U --map-user='$(id -u)' --map-group='$(id -g)' "$@"' sh "$@"; }

1. Give the 63 tests of epic-2-story-2.md's task 1, in 14 files of service/test/rules/, the citation of the record each rests on, for `ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else`; from inferences 150 to 152, 157, 160, 161, 163, 164 and 167 to 173. 78 comments are added, and no other line changes. No test is new and none changes, as no behaviour does, so `BR-238: A test is removed or loosened only where a record it cites was withdrawn` holds.
   - 62 tests are cited on the line above the test, and "refuses revising an abandoned or retired record" of revise_only_proposed_test.exs above each of its two checks, which rest on different sections. 3 more checks, of another matter than the test's other check, have a citation of their own: `UI-132: The reply that lists the records with an edge to a record` once in belongs_to_runs_from_term_to_bounded_context_test.exs, and `UC-194 §i1: Agree to a proposal` twice in supersedes_standing_test.exs.
   - A test cites an example of a business rule where it plays that example out, and the business rule whole elsewhere.
   - 2 tests rest on a record in part, and are listed for the rest in the task's report. "refuses a retirement whose reason is blank" of retirement_gives_reason_test.exs: `DD-56 §v1: Retirement` says that the reason is not empty, and no record says that a reason of spaces alone is empty. "refuses revising a record that does not exist" of revise_only_proposed_test.exs: `IO-159: The service's answer to a proposal` gives the form of the refusal, and no record says that the service refuses a revision of a record that does not exist. No test is left with no citation.

   `git apply` takes the difference once the 7 spaces before each line are gone:

       sed -n '/^       diff --git/,/^2\. /p' $plan | sed -n 's/^       //p' | git apply

   The difference:

       diff --git a/service/test/rules/a_proposal_retires_only_a_standing_record_test.exs b/service/test/rules/a_proposal_retires_only_a_standing_record_test.exs
       index 2aca640..0595eb5 100644
       --- a/service/test/rules/a_proposal_retires_only_a_standing_record_test.exs
       +++ b/service/test/rules/a_proposal_retires_only_a_standing_record_test.exs
       @@ -4,11 +4,14 @@ defmodule RecsService.Rules.AProposalRetiresOnlyAStandingRecordTest do
          @rule "a_proposal_retires_only_a_standing_record"
          defp retiring(id, reason \\ "No longer holds."), do: [retires: [%{"id" => id, "reason" => reason}], title: "Retire it"]
        
       +  # BR-210 §4: A proposal retires only a standing record
          test "retiring a proposed record is refused at proposing", %{writer: w} do
            {:ok, _} = propose(w, [draft("ADR", "?mcp") | use_case_leading_to([draft("ADR", "?mcp")])])
            assert {:refused, [%{rule: @rule, rows: [%{"retired" => "ADR-1", "status" => "Proposed"}]}]} = propose(w, [], retiring("ADR-1"))
          end
        
       +  # BR-210 §2: A proposal retires only a standing record
       +  # IO-159: The service's answer to a proposal
          test "Mara's retirement agreed first: Ola's agreement is refused, naming it", %{writer: w} do
            _ = standing!(w, [draft("ADR", "?http") | use_case_leading_to([draft("ADR", "?http")])])
            {:ok, %{proposal: ola}} = propose(w, [], retiring("ADR-1", "Ola's reason."))
       @@ -19,6 +22,7 @@ defmodule RecsService.Rules.AProposalRetiresOnlyAStandingRecordTest do
                     agree(w, ola)
          end
        
       +  # BR-210 §3: A proposal retires only a standing record
          test "Mara's successor accepted first: Ola's retirement is refused, naming the successor", %{writer: w} do
            _ = standing!(w, [draft("ADR", "?http") | use_case_leading_to([draft("ADR", "?http")])])
            {:ok, %{proposal: ola}} = propose(w, [], retiring("ADR-1"))
       @@ -28,6 +32,7 @@ defmodule RecsService.Rules.AProposalRetiresOnlyAStandingRecordTest do
            assert {:refused, [%{rule: @rule, rows: [%{"status" => "Superseded", "version" => ^v, "successors" => ["ADR-2"]}]}]} = agree(w, ola)
          end
        
       +  # BR-210: A proposal retires only a standing record
          test "a successor itself superseded since still counts as the successor", %{writer: w} do
            _ = standing!(w, [draft("ADR", "?http") | use_case_leading_to([draft("ADR", "?http")])])
            _ = standing!(w, draft("ADR", "?mara", %{"supersedes" => ["ADR-1"]}), moves: [leading_move("UC-1", "ADR-1", "?mara")])
       diff --git a/service/test/rules/a_proposals_records_rest_only_on_standing_records_and_on_one_another_test.exs b/service/test/rules/a_proposals_records_rest_only_on_standing_records_and_on_one_another_test.exs
       index 54d8f90..a5ec1ae 100644
       --- a/service/test/rules/a_proposals_records_rest_only_on_standing_records_and_on_one_another_test.exs
       +++ b/service/test/rules/a_proposals_records_rest_only_on_standing_records_and_on_one_another_test.exs
       @@ -13,12 +13,14 @@ defmodule RecsService.Rules.AProposalsRecordsRestOnlyOnStandingRecordsAndOnOneAn
                                 "cites" => [%{"to" => id, "from" => key, "rel" => rel}]})
          end
        
       +  # BR-220 §1: A proposal's records rest only on standing ones and one another
          test "the one where the cited record stands", %{writer: w} do
            standing = draft("BR", "?standing")
            _ = standing!(w, [standing | use_case_leading_to([standing])])
            assert {:ok, _} = propose(w, uc_citing("BR-1"))
          end
        
       +  # BR-220 §2: A proposal's records rest only on standing ones and one another
          test "the one where the cited record is in another proposal", %{writer: w} do
            quote = draft("BR", "?quote")
            {:ok, _} = propose(w, [quote | use_case_leading_to([quote])], title: "Ola's")
       @@ -26,12 +28,14 @@ defmodule RecsService.Rules.AProposalsRecordsRestOnlyOnStandingRecordsAndOnOneAn
                     rule_rows_of(propose(w, uc_citing("BR-1")))
          end
        
       +  # BR-220 §7: A proposal's records rest only on standing ones and one another
          test "the one where the called use case is in another proposal", %{writer: w} do
            {:ok, _} = propose(w, draft("UC", "?pay"), title: "Ola's")
            assert [%{"record" => "?uc", "section" => "3", "rel" => "CALLS", "cited" => "UC-1", "status" => "Proposed", "proposal" => "TRF-1"}] =
                     rule_rows_of(propose(w, uc_citing("UC-1", "CALLS")))
          end
        
       +  # BR-220 §3: A proposal's records rest only on standing ones and one another
          test "the one where the cited record was superseded before Mara proposed", %{writer: w} do
            standing = draft("BR", "?standing")
            _ = standing!(w, [standing | use_case_leading_to([standing])])
       @@ -39,6 +43,7 @@ defmodule RecsService.Rules.AProposalsRecordsRestOnlyOnStandingRecordsAndOnOneAn
            assert [%{"cited" => "BR-1", "status" => "Superseded", "successors" => ["BR-2"]}] = rule_rows_of(propose(w, uc_citing("BR-1")))
          end
        
       +  # BR-220 §4: A proposal's records rest only on standing ones and one another
          test "the one where Ola's successor is agreed to before Mara's use case", %{writer: w} do
            standing = draft("BR", "?standing")
            _ = standing!(w, [standing | use_case_leading_to([standing])])
       @@ -47,6 +52,7 @@ defmodule RecsService.Rules.AProposalsRecordsRestOnlyOnStandingRecordsAndOnOneAn
            assert [%{"record" => "UC-2", "section" => "3", "cited" => "BR-1", "successors" => ["BR-2"]}] = rule_rows_of(agree(w, mara))
          end
        
       +  # BR-220 §5: A proposal's records rest only on standing ones and one another
          test "the one where a term Mara's use case uses is superseded first", %{writer: w} do
            proposal = term("?proposal")
            _ = standing!(w, [proposal | use_case_leading_to([proposal])])
       @@ -55,6 +61,7 @@ defmodule RecsService.Rules.AProposalsRecordsRestOnlyOnStandingRecordsAndOnOneAn
            assert [%{"section" => "2", "rel" => "USES", "cited" => "UL-1", "successors" => ["UL-2"]}] = rule_rows_of(agree(w, mara))
          end
        
       +  # BR-220 §6: A proposal's records rest only on standing ones and one another
          test "the one where the cited record is retired first", %{writer: w} do
            standing = draft("BR", "?standing")
            _ = standing!(w, [standing | use_case_leading_to([standing])])
       @@ -64,6 +71,7 @@ defmodule RecsService.Rules.AProposalsRecordsRestOnlyOnStandingRecordsAndOnOneAn
                     rule_rows_of(agree(w, mara))
          end
        
       +  # BR-220: A proposal's records rest only on standing ones and one another
          test "the one where the successor is itself superseded since", %{writer: w} do
            first = draft("BR", "?first")
            _ = standing!(w, [first | use_case_leading_to([first])])
       @@ -72,6 +80,7 @@ defmodule RecsService.Rules.AProposalsRecordsRestOnlyOnStandingRecordsAndOnOneAn
            assert [%{"cited" => "BR-1", "status" => "Superseded", "successors" => ["BR-2"]}] = rule_rows_of(propose(w, uc_citing("BR-1")))
          end
        
       +  # BR-220: A proposal's records rest only on standing ones and one another
          test "the one where a record cites another record of its own proposal", %{writer: w} do
            assert {:ok, _} = propose(w, [draft("BR", "?rule"), draft("UC", "?uc", %{"sections" => [%{"kind" => "Step", "key" => "3", "text" => "x"}], "cites" => [%{"to" => "?rule", "from" => "3", "rel" => "CITES"}]})])
          end
       diff --git a/service/test/rules/a_proposed_record_belongs_to_one_proposal_test.exs b/service/test/rules/a_proposed_record_belongs_to_one_proposal_test.exs
       index 345f8e8..364b018 100644
       --- a/service/test/rules/a_proposed_record_belongs_to_one_proposal_test.exs
       +++ b/service/test/rules/a_proposed_record_belongs_to_one_proposal_test.exs
       @@ -5,11 +5,13 @@ defmodule RecsService.Rules.AProposedRecordBelongsToOneProposalTest do
        
          @rule "a_proposed_record_belongs_to_one_proposal"
        
       +  # BR-205 §1: A proposed record belongs to one proposal
          test "Ola's own record is proposed by her proposal", %{writer: w, conn: c} do
            {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?quote") | use_case_leading_to([term("?quote")])])
            assert [%{"p" => "TRF-1"}] = rows!(c, "MATCH (p:Proposal)-[:PROPOSES]->(:Record {id: 'UL-1'}) RETURN p.id AS p")
          end
        
       +  # BR-205 §2: A proposed record belongs to one proposal
          test "revising Mara's proposed record from Ola's proposal is refused, naming Mara's proposal", %{writer: w} do
            {:ok, _} = propose(w, [term("?quote") | use_case_leading_to([term("?quote")])], title: "Mara's")
            {:ok, _} = propose(w, [draft("BR", "?rule") | use_case_leading_to([draft("BR", "?rule")])], title: "Ola's")
       @@ -20,12 +22,16 @@ defmodule RecsService.Rules.AProposedRecordBelongsToOneProposalTest do
            assert %{rows: [%{"record" => "UL-1", "proposal" => "TRF-1", "title" => "Mara's"}]} = Enum.find(refusals, &(&1.rule == @rule))
          end
        
       +  # BR-205: A proposed record belongs to one proposal
       +  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
          test "removing a record of another proposal is refused", %{writer: w} do
            {:ok, _} = propose(w, [term("?quote") | use_case_leading_to([term("?quote")])])
            {:ok, _} = propose(w, [draft("BR", "?rule") | use_case_leading_to([draft("BR", "?rule")])])
            assert @rule in broken_rules(revise(w, "TRF-2", %{"remove" => ["UL-1"]}))
          end
        
       +  # BR-205: A proposed record belongs to one proposal
       +  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
          test "removing a record no proposal proposes, and this one does not retire, is refused", %{writer: w} do
            {:ok, _} = propose(w, [term("?quote") | use_case_leading_to([term("?quote")])])
            {:ok, _} = propose(w, [draft("BR", "?rule") | use_case_leading_to([draft("BR", "?rule")])])
       diff --git a/service/test/rules/a_term_belongs_to_one_bounded_context_test.exs b/service/test/rules/a_term_belongs_to_one_bounded_context_test.exs
       index e11f8c5..b044b3f 100644
       --- a/service/test/rules/a_term_belongs_to_one_bounded_context_test.exs
       +++ b/service/test/rules/a_term_belongs_to_one_bounded_context_test.exs
       @@ -6,6 +6,7 @@ defmodule RecsService.Rules.ATermBelongsToOneBoundedContextTest do
          defp belongs(tos),
            do: %{"cites" => Enum.map(List.wrap(tos), &%{"to" => &1, "rel" => "BELONGS_TO"})}
        
       +  # BR-203: A term belongs to one bounded context
          test "refuses a term that belongs to two bounded contexts in one change", %{writer: w} do
            assert [@rule] ==
                     broken_rules(
       @@ -18,6 +19,7 @@ defmodule RecsService.Rules.ATermBelongsToOneBoundedContextTest do
                     )
          end
        
       +  # BR-203: A term belongs to one bounded context
          test "refuses a stored term revised to belong to two bounded contexts", %{writer: w} do
            {:ok, %{proposal: "TRF-1"}} =
              propose(w, [draft("BC", "?bc1"), draft("BC", "?bc2"), draft("UL", "?ul", belongs("?bc1")) | use_case_leading_to([draft("UL", "?ul"), draft("BC", "?bc2")])])
       @@ -32,6 +34,7 @@ defmodule RecsService.Rules.ATermBelongsToOneBoundedContextTest do
                     broken_rules(revise(w, "TRF-1", %{"records" => [revised]}))
          end
        
       +  # BR-203: A term belongs to one bounded context
          test "takes two terms with the same title in two bounded contexts", %{writer: w} do
            assert {:ok, _} =
                     propose(w, [
       @@ -43,11 +46,13 @@ defmodule RecsService.Rules.ATermBelongsToOneBoundedContextTest do
                     ])
          end
        
       +  # BR-203 §2: A term belongs to one bounded context
          test "refuses a term proposed with no bounded context", %{writer: w} do
            assert {:refused, [%{rule: @rule, rows: [%{"record" => "?quote"}]}]} =
                     propose(w, [draft("UL", "?quote") | use_case_leading_to([draft("UL", "?quote")])])
          end
        
       +  # BR-203 §5: A term belongs to one bounded context
          test "refuses a term revised to belong to no bounded context", %{writer: w} do
            {:ok, _} = propose(w, [draft("BC", "?bc"), draft("UL", "?quote", belongs("?bc")) | use_case_leading_to([draft("UL", "?quote"), draft("BC", "?bc")])])
        
       diff --git a/service/test/rules/belongs_to_runs_from_term_to_bounded_context_test.exs b/service/test/rules/belongs_to_runs_from_term_to_bounded_context_test.exs
       index 6800d9c..ceb4ffa 100644
       --- a/service/test/rules/belongs_to_runs_from_term_to_bounded_context_test.exs
       +++ b/service/test/rules/belongs_to_runs_from_term_to_bounded_context_test.exs
       @@ -5,28 +5,35 @@ defmodule RecsService.Rules.BelongsToRunsFromTermToBoundedContextTest do
        
          defp belongs(to), do: %{"cites" => [%{"to" => to, "rel" => "BELONGS_TO"}]}
        
       +  # BR-227: A record has edges only to its category and those it points to
       +  # ADR-162 §Decision: Each term and each bounded context is a record of its own
          test "takes a bounded context record and a term that belongs to it", %{writer: w} do
            assert {:ok, _} = propose(w, [draft("BC", "?bc"), draft("UL", "?ul", belongs("?bc")) | use_case_leading_to([draft("UL", "?ul")])])
          end
        
       +  # ADR-162 §Consequences: Each term and each bounded context is a record of its own
          test "shows a term's bounded context by its edge", %{writer: w, conn: c} do
            %{"?bc" => "BC-1", "?ul" => "UL-1"} =
              standing!(w, [draft("BC", "?bc"), draft("UL", "?ul", belongs("?bc")) | use_case_leading_to([draft("UL", "?ul")])])
        
            assert {:ok, %{cites: [%{"to" => "BC-1", "rel" => "BELONGS_TO"}]}} = Reads.show(c, "UL-1")
       +    # UI-132: The reply that lists the records with an edge to a record
            assert [%{"from" => "UL-1", "rel" => "BELONGS_TO"}] = Reads.cited_by(c, "BC-1")
          end
        
       +  # DD-61: Edge
          test "refuses a belongs-to edge from a record that is not a term", %{writer: w} do
            assert ["belongs_to_runs_from_term_to_bounded_context"] ==
                     broken_rules(propose(w, [draft("BC", "?bc"), draft("BC", "?other", belongs("?bc")) | use_case_leading_to([draft("BC", "?bc"), draft("BC", "?other")])]))
          end
        
       +  # DD-61: Edge
          test "refuses a belongs-to edge to a record that is not a bounded context", %{writer: w} do
            assert ["belongs_to_runs_from_term_to_bounded_context"] ==
                     broken_rules(propose(w, [draft("BC", "?bc"), draft("UL", "?other", belongs("?bc")), draft("UL", "?ul", belongs("?other")) | use_case_leading_to([draft("UL", "?other"), draft("UL", "?ul")])]))
          end
        
       +  # ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
          test "revising a term replaces its belongs-to edge", %{writer: w, conn: c} do
            {:ok, %{proposal: "TRF-1"}} =
              propose(w, [draft("BC", "?bc1"), draft("BC", "?bc2"), draft("UL", "?ul", belongs("?bc1")) | use_case_leading_to([draft("UL", "?ul"), draft("BC", "?bc1"), draft("BC", "?bc2")])])
       diff --git a/service/test/rules/cited_section_exists_test.exs b/service/test/rules/cited_section_exists_test.exs
       index eaab4fc..0e64365 100644
       --- a/service/test/rules/cited_section_exists_test.exs
       +++ b/service/test/rules/cited_section_exists_test.exs
       @@ -16,11 +16,13 @@ defmodule RecsService.Rules.CitedSectionExistsTest do
            :ok
          end
        
       +  # BR-223 §1: No citation joins a missing record or section
          test "takes a citation of a section the cited record has", %{writer: w} do
            assert {:ok, _} =
                     propose(w, draft("UC", "?uc", %{"cites" => [%{"to" => "BR-1", "sections" => ["1"]}]}))
          end
        
       +  # BR-223 §2: No citation joins a missing record or section
          test "refuses a citation of a section the cited record lacks", %{writer: w} do
            assert {:refused,
                    [
       @@ -35,6 +37,7 @@ defmodule RecsService.Rules.CitedSectionExistsTest do
                     )
          end
        
       +  # BR-223 §4: No citation joins a missing record or section
          test "refuses a citation from a section the citing record lacks", %{writer: w} do
            assert ["citing_section_exists"] ==
                     broken_rules(
       @@ -42,6 +45,8 @@ defmodule RecsService.Rules.CitedSectionExistsTest do
                     )
          end
        
       +  # BR-223: No citation joins a missing record or section
       +  # IO-159: The service's answer to a proposal
          test "a revision refused for a record it adds names that record by its handle", %{writer: w} do
            {:ok, %{proposal: trf}} = propose(w, draft("UC", "?uc", %{"cites" => [%{"to" => "BR-1", "sections" => ["1"]}]}))
        
       diff --git a/service/test/rules/identifier_form_test.exs b/service/test/rules/identifier_form_test.exs
       index c495f64..1155a84 100644
       --- a/service/test/rules/identifier_form_test.exs
       +++ b/service/test/rules/identifier_form_test.exs
       @@ -3,6 +3,8 @@ defmodule RecsService.Rules.IdentifierFormTest do
        
          defp kind(id), do: id |> String.split("-") |> hd()
        
       +  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
       +  # DD-63 §v1: Identifier
          test "refuses an identifier out of form", %{conn: c} do
            ids = ~w(BR-0 UL-2026101-jvrn UL-20261015-JVRN UL-20261015-jvri UL-20261015-jvrnn)
        
       @@ -12,6 +14,7 @@ defmodule RecsService.Rules.IdentifierFormTest do
            end
          end
        
       +  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
          test "refuses a prefix that is not the record's kind", %{conn: c} do
            seed_record(c, "BR-20261128-aaaa", "UC", 1)
        
       @@ -19,17 +22,20 @@ defmodule RecsService.Rules.IdentifierFormTest do
                     rule_rows(c, "identifier_form", %{"stamp" => stamp(1)})
          end
        
       +  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
          test "takes an identifier of its kind's prefix and a number", %{conn: c} do
            seed_record(c, "UL-12", "UL", 1)
            assert [] == rule_rows(c, "identifier_form", %{"stamp" => stamp(1)})
          end
        
       +  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
          test "refuses a dated identifier", %{conn: c} do
            seed_record(c, "UL-20261015-jvrn", "UL", 1)
        
            assert [%{"record" => "UL-20261015-jvrn"}] = rule_rows(c, "identifier_form", %{"stamp" => stamp(1)})
          end
        
       +  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
          test "refuses a proposal whose identifier is not TRF and a number", %{conn: c} do
            rows!(c, "CREATE (:Proposal {id: 'TRF-01', recorded_at: datetime($at)})", %{"at" => stamp(1)})
        
       diff --git a/service/test/rules/identifier_unique_test.exs b/service/test/rules/identifier_unique_test.exs
       index 36716ac..a7e8f18 100644
       --- a/service/test/rules/identifier_unique_test.exs
       +++ b/service/test/rules/identifier_unique_test.exs
       @@ -1,6 +1,7 @@
        defmodule RecsService.Rules.IdentifierUniqueTest do
          use RecsService.RelateCase, async: false
        
       +  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
          test "refuses a record whose identifier is already used", %{conn: c} do
            seed_record(c, "UL-1", "UL", 1)
            seed_record(c, "UL-1", "UL", 2)
       @@ -8,6 +9,7 @@ defmodule RecsService.Rules.IdentifierUniqueTest do
            assert [%{"record" => "UL-1"}] = rule_rows(c, "identifier_unique", %{"ids" => ["UL-1"]})
          end
        
       +  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
          test "refuses two records with one identifier in one change", %{conn: c} do
            seed_record(c, "UL-1", "UL", 1)
            seed_record(c, "UL-1", "UL", 1)
       @@ -15,6 +17,7 @@ defmodule RecsService.Rules.IdentifierUniqueTest do
            assert [%{"record" => "UL-1", "n" => 2}] = rule_rows(c, "identifier_unique", %{"ids" => ["UL-1"]})
          end
        
       +  # ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
          test "refuses a proposal and a record with one identifier", %{conn: c} do
            seed_record(c, "UL-1", "UL", 1)
            rows!(c, "CREATE (:Proposal {id: 'UL-1', recorded_at: datetime($at)})", %{"at" => stamp(1)})
       diff --git a/service/test/rules/one_status_change_per_change_test.exs b/service/test/rules/one_status_change_per_change_test.exs
       index b98187e..85835a6 100644
       --- a/service/test/rules/one_status_change_per_change_test.exs
       +++ b/service/test/rules/one_status_change_per_change_test.exs
       @@ -1,6 +1,7 @@
        defmodule RecsService.Rules.OneStatusChangePerChangeTest do
          use RecsService.RelateCase, async: false
        
       +  # BR-196 §2: One status change per record per record change
          test "refuses a record given two status changes in one change", %{conn: c} do
            seed_record(c, "UL-1", "UL", 1)
            seed_status(c, "UL-1", "Proposed", 1)
       diff --git a/service/test/rules/referenced_record_exists_test.exs b/service/test/rules/referenced_record_exists_test.exs
       index 73d8ef3..a65e764 100644
       --- a/service/test/rules/referenced_record_exists_test.exs
       +++ b/service/test/rules/referenced_record_exists_test.exs
       @@ -1,6 +1,7 @@
        defmodule RecsService.Rules.ReferencedRecordExistsTest do
          use RecsService.RelateCase, async: false
        
       +  # BR-223 §3: No citation joins a missing record or section
          test "refuses a citation of a record not in the store", %{writer: w} do
            assert {:refused,
                    [
       @@ -12,17 +13,20 @@ defmodule RecsService.Rules.ReferencedRecordExistsTest do
                     propose(w, draft("UC", "?uc", %{"cites" => [%{"to" => "BR-404"}]}))
          end
        
       +  # BR-209: A successor replaces only a standing record
          test "refuses superseding a record not in the store", %{writer: w} do
            br = draft("BR", "?br", %{"supersedes" => ["F-404"]})
        
            assert "referenced_record_exists" in broken_rules(propose(w, [br | use_case_leading_to([br])]))
          end
        
       +  # BR-210: A proposal retires only a standing record
          test "refuses retiring a record not in the store", %{writer: w} do
            assert ["referenced_record_exists"] ==
                     broken_rules(propose(w, [], retires: [%{"id" => "UL-404", "reason" => "Gone."}]))
          end
        
       +  # BR-220: A proposal's records rest only on standing ones and one another
          test "takes a citation of a record proposed in the same change", %{writer: w} do
            assert {:ok, _} =
                     propose(w, [
       diff --git a/service/test/rules/retirement_gives_reason_test.exs b/service/test/rules/retirement_gives_reason_test.exs
       index bab250f..b932373 100644
       --- a/service/test/rules/retirement_gives_reason_test.exs
       +++ b/service/test/rules/retirement_gives_reason_test.exs
       @@ -1,6 +1,8 @@
        defmodule RecsService.Rules.RetirementGivesReasonTest do
          use RecsService.RelateCase, async: false
        
       +  # BR-229: A file or object not wholly in its form is refused whole
       +  # DD-56 §v1: Retirement
          test "refuses a retirement whose reason is blank", %{writer: w} do
            http = draft("ADR", "?http")
            _ = standing!(w, [http | use_case_leading_to([http])])
       diff --git a/service/test/rules/revise_only_proposed_test.exs b/service/test/rules/revise_only_proposed_test.exs
       index 54e24f2..c00b518 100644
       --- a/service/test/rules/revise_only_proposed_test.exs
       +++ b/service/test/rules/revise_only_proposed_test.exs
       @@ -10,11 +10,14 @@ defmodule RecsService.Rules.ReviseOnlyProposedTest do
            )
          end
        
       +  # BR-214 §2: A record a revision removes from its proposal is abandoned
          test "a proposed record may be revised", %{writer: w} do
            {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])])
            assert {:ok, _} = revise(w, "TRF-1", %{"records" => [revised("UL-1", %{"title" => "New title"})]})
          end
        
       +  # BR-202 §4: A proposal is accepted or abandoned once
       +  # ADR-176 §Decision: Every change to what an accepted record says supersedes it
          test "refuses revising an accepted record", %{writer: w} do
            %{"?term" => "UL-1"} = standing!(w, [term("?term") | use_case_leading_to([term("?term")])])
        
       @@ -29,14 +32,19 @@ defmodule RecsService.Rules.ReviseOnlyProposedTest do
          test "refuses revising an abandoned or retired record", %{writer: w} do
            {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?abandoned") | use_case_leading_to([term("?abandoned")])])
            {:ok, _} = abandon(w, "TRF-1")
       +    # BR-202: A proposal is accepted or abandoned once
       +    # BR-213 §3: An abandoned record keeps its text and its identifier
            assert ["a_proposal_is_accepted_or_abandoned_once", "revise_only_proposed"] == broken_rules(revise(w, "TRF-1", %{"records" => [revised("UL-1")]}))
        
            %{"?retired" => "UL-2"} = standing!(w, [term("?retired") | use_case_leading_to([term("?retired"), "BC-99"])])
            :ok = retire!(w, "UL-2", "Gone.")
        
       +    # BR-202 §4: A proposal is accepted or abandoned once
       +    # ADR-176 §Consequences: Every change to what an accepted record says supersedes it
            assert ["a_proposal_is_accepted_or_abandoned_once", "revise_only_proposed"] == broken_rules(revise(w, "TRF-2", %{"records" => [revised("UL-2")]}))
          end
        
       +  # IO-159: The service's answer to a proposal
          test "refuses revising a record that does not exist", %{writer: w} do
            {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])])
        
       diff --git a/service/test/rules/status_move_test.exs b/service/test/rules/status_move_test.exs
       index 3c45d52..0eed8e5 100644
       --- a/service/test/rules/status_move_test.exs
       +++ b/service/test/rules/status_move_test.exs
       @@ -5,6 +5,7 @@ defmodule RecsService.Rules.StatusMoveTest do
        
          alias RecsService.Writer
        
       +  # BR-152: Only a proposed or an accepted record changes status
          test "a proposed record may be accepted or abandoned", %{writer: w} do
            {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?accepted") | use_case_leading_to([term("?accepted")])])
            {:ok, %{proposal: "TRF-2"}} = propose(w, [term("?abandoned") | use_case_leading_to([term("?abandoned")])])
       @@ -12,6 +13,7 @@ defmodule RecsService.Rules.StatusMoveTest do
            assert {:ok, _} = abandon(w, "TRF-2")
          end
        
       +  # UC-198 §2: Abandon a proposal
          test "abandon moves a proposed record to Abandoned", %{writer: w, conn: conn} do
            {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])])
            {:ok, _} = abandon(w, "TRF-1")
       @@ -19,16 +21,19 @@ defmodule RecsService.Rules.StatusMoveTest do
            assert "Abandoned" in Enum.map(rows, & &1["status"])
          end
        
       +  # ADR-185 §Consequences: Send each record change as its smallest unique representation
          test "there is no reject operation", %{writer: w} do
            {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])])
            assert {:malformed, _} = Writer.apply_change(w, %{"op" => "reject", "proposal" => "TRF-1"})
          end
        
       +  # ADR-185 §Consequences: Send each record change as its smallest unique representation
          test "there is no withdraw operation", %{writer: w} do
            {:ok, %{proposal: "TRF-1"}} = propose(w, [term("?term") | use_case_leading_to([term("?term")])])
            assert {:malformed, _} = Writer.apply_change(w, %{"op" => "withdraw", "proposal" => "TRF-1"})
          end
        
       +  # BR-152 §3: Only a proposed or an accepted record changes status
          test "an accepted record may be retired", %{writer: w, conn: conn} do
            %{"?term" => "UL-1"} = standing!(w, [term("?term") | use_case_leading_to([term("?term"), "BC-99"])])
            assert :ok = retire!(w, "UL-1", "Reason.")
       @@ -37,6 +42,7 @@ defmodule RecsService.Rules.StatusMoveTest do
            assert "Retired" in Enum.map(rows, & &1["status"])
          end
        
       +  # BR-152: Only a proposed or an accepted record changes status
          test "refuses accepting a record twice", %{conn: c} do
            seed_chain(c, "UL-1", ["Proposed", "Accepted", "Accepted"])
        
       @@ -44,6 +50,7 @@ defmodule RecsService.Rules.StatusMoveTest do
                     rule_rows(c, "status_move", %{"stamp" => stamp(3)})
          end
        
       +  # BR-152 §4: Only a proposed or an accepted record changes status
          test "refuses retiring a proposed record", %{conn: c} do
            seed_chain(c, "UL-1", ["Proposed", "Retired"])
        
       @@ -51,6 +58,7 @@ defmodule RecsService.Rules.StatusMoveTest do
                     rule_rows(c, "status_move", %{"stamp" => stamp(2)})
          end
        
       +  # BR-152: Only a proposed or an accepted record changes status
          test "refuses any move out of an abandoned record", %{conn: c} do
            for {op, n} <- Enum.with_index(~w(Accepted Retired Abandoned), 1) do
              id = "UL-#{n}"
       diff --git a/service/test/rules/supersedes_standing_test.exs b/service/test/rules/supersedes_standing_test.exs
       index eb89cae..f87d3d3 100644
       --- a/service/test/rules/supersedes_standing_test.exs
       +++ b/service/test/rules/supersedes_standing_test.exs
       @@ -1,6 +1,7 @@
        defmodule RecsService.Rules.SupersedesStandingTest do
          use RecsService.RelateCase, async: false
        
       +  # BR-209 §4: A successor replaces only a standing record
          test "refuses superseding a record that is not Accepted", %{writer: w} do
            old = draft("ADR", "?old")
            {:ok, %{ids: %{"?old" => "ADR-1"}}} = propose(w, [old | use_case_leading_to([old])])
       @@ -16,6 +17,8 @@ defmodule RecsService.Rules.SupersedesStandingTest do
                     propose(w, [new | use_case_leading_to([new])])
          end
        
       +  # BR-227: A record has edges only to its category and those it points to
       +  # ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
          test "a dissolved architectural decision may be superseded by records of other categories", %{writer: w} do
            old = draft("ADR", "?old")
            %{"?old" => "ADR-1"} = standing!(w, [old | use_case_leading_to([old])])
       @@ -27,6 +30,7 @@ defmodule RecsService.Rules.SupersedesStandingTest do
                     ], moves: [leading_move("UC-1", "ADR-1", "?br")])
          end
        
       +  # BR-209 §3: A successor replaces only a standing record
          test "refuses accepting a successor whose predecessor another successor has superseded", %{
            writer: w,
            conn: conn
       @@ -46,9 +50,11 @@ defmodule RecsService.Rules.SupersedesStandingTest do
                      }
                    ]} = agree(w, "TRF-2")
        
       +    # UC-194 §i1: Agree to a proposal
            assert before == rows!(conn, "MATCH (n) RETURN count(n) AS n")
          end
        
       +  # BR-209 §5: A successor replaces only a standing record
          test "refuses accepting a successor whose predecessor has been retired", %{
            writer: w,
            conn: conn
       @@ -67,9 +73,11 @@ defmodule RecsService.Rules.SupersedesStandingTest do
                      }
                    ]} = agree(w, "TRF-2")
        
       +    # UC-194 §i1: Agree to a proposal
            assert before == rows!(conn, "MATCH (n) RETURN count(n) AS n")
          end
        
       +  # BR-209 §5: A successor replaces only a standing record
          test "Mara's retirement agreed first: Ola's successor is refused at agreement, naming the retirement and its reason", %{writer: w} do
            _ = standing!(w, [draft("ADR", "?http") | use_case_leading_to([draft("ADR", "?http")])])
            {:ok, %{proposal: ola}} = propose(w, draft("ADR", "?ola", %{"supersedes" => ["ADR-1"]}), moves: [leading_move("UC-1", "ADR-1", "?ola")])
       @@ -80,6 +88,7 @@ defmodule RecsService.Rules.SupersedesStandingTest do
                     Enum.find(refusals, &(&1.rule == "supersedes_standing"))
          end
        
       +  # BR-209: A successor replaces only a standing record
          test "a successor itself superseded since still counts as the successor", %{writer: w} do
            _ = standing!(w, [draft("ADR", "?http") | use_case_leading_to([draft("ADR", "?http")])])
            _ = standing!(w, draft("ADR", "?mara", %{"supersedes" => ["ADR-1"]}), moves: [leading_move("UC-1", "ADR-1", "?mara")])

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

   It gives "the same but for its comments" of each of 14 files, with these comments before and after: a_proposal_retires_only_a_standing_record_test.exs 2 and 7, a_proposals_records_rest_only_on_standing_records_and_on_one_another_test.exs 2 and 11, a_proposed_record_belongs_to_one_proposal_test.exs 1 and 7, a_term_belongs_to_one_bounded_context_test.exs 1 and 6, belongs_to_runs_from_term_to_bounded_context_test.exs 1 and 8, cited_section_exists_test.exs 1 and 6, identifier_form_test.exs 1 and 7, identifier_unique_test.exs 1 and 4, one_status_change_per_change_test.exs 1 and 2, referenced_record_exists_test.exs 5 and 9, retirement_gives_reason_test.exs 1 and 3, revise_only_proposed_test.exs 2 and 10, status_move_test.exs 1 and 9, supersedes_standing_test.exs 2 and 11. `git diff --shortstat` gives 14 files changed, 78 insertions(+), and `git diff --check` gives nothing.
3. Show that each new citation is the record's own name and holds sections the record has, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. It only reads, from the service at 127.0.0.1:4790, so it is not run in a network of its own:

       cited() (
         root=$PWD
         cd /home/stag/src/workbench/recs-files-relatedb/recs_db || exit
         git -C "$root" diff -U0 HEAD | sed -nE 's/^\+ *# //p' | sort | uniq -c | while read -r n c; do
           said=right
           id=${c%%[ :]*}
           shown=$(./recs-db show "$id")
           sed -n 1p <<<"$shown" | grep -qxF "$id: ${c#*: }" || said=WRONG
           sed -n 2p <<<"$shown" | grep -q '^Accepted since ' || said=WRONG
           for k in $(sed -E 's/^[^ :]+([^:]*):.*/\1/; s/[§,]//g' <<<"$c"); do grep -qE "^((- )?$k\.|(Section|Violation) $k:) " <<<"$shown" || said=WRONG; done
           echo "$n $said: $c"
         done
       )
       cited

   It gives these 52 lines, whose numbers add up to 78:

       1 right: ADR-162 §Consequences: Each term and each bounded context is a record of its own
       1 right: ADR-162 §Decision: Each term and each bounded context is a record of its own
       1 right: ADR-176 §Consequences: Every change to what an accepted record says supersedes it
       1 right: ADR-176 §Decision: Every change to what an accepted record says supersedes it
       2 right: ADR-185 §Consequences: Send each record change as its smallest unique representation
       1 right: ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence
       8 right: ADR-186 §Decision: Number each category of record, and proposals, in its own sequence
       3 right: ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole
       1 right: BR-152 §3: Only a proposed or an accepted record changes status
       1 right: BR-152 §4: Only a proposed or an accepted record changes status
       3 right: BR-152: Only a proposed or an accepted record changes status
       1 right: BR-196 §2: One status change per record per record change
       2 right: BR-202 §4: A proposal is accepted or abandoned once
       1 right: BR-202: A proposal is accepted or abandoned once
       1 right: BR-203 §2: A term belongs to one bounded context
       1 right: BR-203 §5: A term belongs to one bounded context
       3 right: BR-203: A term belongs to one bounded context
       1 right: BR-205 §1: A proposed record belongs to one proposal
       1 right: BR-205 §2: A proposed record belongs to one proposal
       2 right: BR-205: A proposed record belongs to one proposal
       1 right: BR-209 §3: A successor replaces only a standing record
       1 right: BR-209 §4: A successor replaces only a standing record
       2 right: BR-209 §5: A successor replaces only a standing record
       2 right: BR-209: A successor replaces only a standing record
       1 right: BR-210 §2: A proposal retires only a standing record
       1 right: BR-210 §3: A proposal retires only a standing record
       1 right: BR-210 §4: A proposal retires only a standing record
       2 right: BR-210: A proposal retires only a standing record
       1 right: BR-213 §3: An abandoned record keeps its text and its identifier
       1 right: BR-214 §2: A record a revision removes from its proposal is abandoned
       1 right: BR-220 §1: A proposal's records rest only on standing ones and one another
       1 right: BR-220 §2: A proposal's records rest only on standing ones and one another
       1 right: BR-220 §3: A proposal's records rest only on standing ones and one another
       1 right: BR-220 §4: A proposal's records rest only on standing ones and one another
       1 right: BR-220 §5: A proposal's records rest only on standing ones and one another
       1 right: BR-220 §6: A proposal's records rest only on standing ones and one another
       1 right: BR-220 §7: A proposal's records rest only on standing ones and one another
       3 right: BR-220: A proposal's records rest only on standing ones and one another
       1 right: BR-223 §1: No citation joins a missing record or section
       1 right: BR-223 §2: No citation joins a missing record or section
       1 right: BR-223 §3: No citation joins a missing record or section
       1 right: BR-223 §4: No citation joins a missing record or section
       1 right: BR-223: No citation joins a missing record or section
       2 right: BR-227: A record has edges only to its category and those it points to
       1 right: BR-229: A file or object not wholly in its form is refused whole
       1 right: DD-56 §v1: Retirement
       2 right: DD-61: Edge
       1 right: DD-63 §v1: Identifier
       3 right: IO-159: The service's answer to a proposal
       2 right: UC-194 §i1: Agree to a proposal
       1 right: UC-198 §2: Abandon a proposal
       1 right: UI-132: The reply that lists the records with an edge to a record

   Then show that each of the 85 tests of the 14 files has a citation above it or in it. It gives "85 tests" and no line that opens with NONE; at HEAD 63 have none:

       git diff --name-only HEAD | xargs awk '
         FNR == 1 { above = 0; name = "" }
         /^  test "/ { name = FILENAME ": " $0; cited = above; tests++ }
         /^ *# / { above = 1; if (name != "") cited = 1; next }
         /^  end$/ && name != "" { if (!cited) print "NONE: " name; name = "" }
         { above = 0 }
         END { print tests " tests" }'

4. Run the suite of the service after the last change, for `BR-241: Work is reported done only on checks run after its last change`. First see that `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there. Then, from service/, `own_network mix test`, about 10 minutes: 839 tests, 0 failures. recs_db is not touched, so its suite is not run. No process and no recs-test-* folder of a test is left in $P/tmp. Then delete P, by its name, in a command of its own.
5. `git status --short` names the 14 files of step 1 alone. Commit them from a shell with your own HOME, each staged by its name, `git show --shortstat` giving 14 files changed, 78 insertions(+), with this message above the attribution lines your session gives you:

       service: each test of a write rule cites the record it rests on

       63 tests in 14 files of test/rules/ cited no record. Each now cites the
       business rule, by the example it plays out, or the decision, the form or
       the use case that carries what it asserts. No line but a comment changes.

       ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else
