---
reviewed: b00ef25d805c115d16cd14f5bfc3f8b2a192726a
---
The tasks of user story 1 of epic-1.md. The line numbers are those of 046f668, before any task.

1. Two moves of one edge that name its sections in two orders are one edge moved twice, and the proposal is refused when it is made, for `BR-262 §8, §9: A file or object is read in any case or order only where this rule says` and `DD-62 §v7: Proposal`. From inferences 219 to 221 and 225.
   - service/lib/recs_service/change.ex line 299: the edge is told apart by its sections whatever their order.
   - service/test/recs_service/edge_moves_propose_test.exs: a new test for §9; the test at line 89 is §8's, and cites it.
   - service/test/recs_service/edge_moves_test.exs: the test at line 51 cites BR-262; the citation of BR-212 at line 381 moves to BR-262. recs_db/test/recs_db/record_text_test.exs line 117: BR-212 §6 moves to BR-262 §6.
2. The citations the reification checks of docs/trf/2026-12-24T16:10:05.251601304Z/ found carry the claim beside them, and each write rule that a record carries cites it, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. From inferences 226 to 228. Comments alone change.
   - service/test/rules/belongs_to_runs_from_term_to_bounded_context_test.exs lines 24 and 30, each above a test that asserts a refusal, are `DD-61: Edge` alone: each gets `BR-229: A file or object not wholly in its form is refused whole` above it, by which the service refuses a value that breaks an invariant of DD-61.
   - service/test/recs_service/edge_moves_propose_test.exs line 71, `IO-159: The service's answer to a proposal`, stands above the set-up of the test "a dry run holds no move": it goes down one line, above the check, that a dry run writes nothing.
   - In six files of service/priv/rules/, 8 lines cite `UC-236 §2b1: Send a proposal` or `UC-194 §5b1: Agree to a proposal`, steps in which the agent tells the record keeper what a rule found, and go. The business rule cited at line 1 of each file stays:

     | File | Lines that go | Business rule at line 1 |
     |---|---|---|
     | a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes.cypher | 2 | `BR-225: A proposal moves each standing record's edge to what it supersedes` |
     | a_proposed_records_text_cites_a_record_with_no_words_of_its_own.cypher | 2 | `BR-244: A proposed record's text cites a record with no words of its own` |
     | a_proposed_records_text_cites_in_double_brackets_each_term_it_uses_and_each_use_case_it_calls.cypher | 2 | `BR-198: A proposed record's text cites each term used and use case called` |
     | a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to.cypher | 2 | `BR-224: A proposed record's text cites only records it has an edge to` |
     | a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off.cypher | 2, 3 | `BR-245: A use case leads to each record a proposal adds or would cut off` |
     | no_two_terms_of_one_bounded_context_are_spelled_alike.cypher | 3, 4 | `BR-215: No two terms of one bounded context are spelled alike` |

   - The six files of service/priv/rules/ that hold no comment each get, from line 1, the citations of what they rest on:

     | File | Citations |
     |---|---|
     | belongs_to_runs_from_term_to_bounded_context.cypher | `BR-229: A file or object not wholly in its form is refused whole`; `DD-61: Edge` |
     | cited_section_exists.cypher | `BR-223 §2: No citation joins a missing record or section` |
     | one_status_change_per_change.cypher | `BR-196: One status change per record per record change` |
     | referenced_record_exists.cypher | `BR-209: A successor replaces only a standing record`; `BR-210: A proposal retires only a standing record`; `BR-223 §3: No citation joins a missing record or section` |
     | revise_only_proposed.cypher | `BR-213 §3: An abandoned record keeps its text and its identifier`; `ADR-176 §Decision: Every change to what an accepted record says supersedes it` |
     | status_move.cypher | `BR-152: Only a proposed or an accepted record changes status` |

   - recs_db/lib/recs_db/cli.ex: above the projection command that refuses a prefix, at line 213, `UI-126 §5: The reply recs-db gives when it is called wrongly` is added, whose words line 216 gives; above show, at line 602, `UI-119 §5: The reply that shows a record`, whose words line 610 gives.
   - recs_db/lib/recs_db/http.ex line 7, above the check of the service's address: UI-144 whole becomes `UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`, the service that cannot be reached.
