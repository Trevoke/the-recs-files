The reification is brought up to the records standing at 2026-12-26T00:20:38.305825597Z, with the records TRF-235 brought. They are the records accepted since docs/trf/2026-12-25T20:52:58.298054911Z/, whose one epic is carried out, reviewed and merged. The epics are counted anew from 1, and the inferences go on from 249, as docs/trf/ of the branch trf-2026-12-25-kickstart has 239 to 248.

Five of them are new: `BR-264: A record change names only what the records store holds`, `BR-265: An identifier takes the place of a handle only inside an edge`, `UI-149: The reply that lists each edge to a record that no longer stands`, `IO-191: A revision as sent to the service` and `IO-192: An agreement or an abandonment as sent to the service`. Twelve supersede one that stood, each carrying what it carried at the same section:
- UC-194 is superseded by `UC-246: Agree to a proposal`
- UC-198 is superseded by `UC-247: Abandon a proposal`
- UC-222 is superseded by `UC-244: Find what a proposal changes`
- UC-223 is superseded by `UC-245: Validate that a record still stands`
- UC-236 is superseded by `UC-243: Send a proposal`
- BR-260 is superseded by `BR-266: --service names the service's place for one call of recs-db`
- UI-131 is superseded by `UI-147: The reply that lists a record's edges`
- UI-132 is superseded by `UI-148: The reply that lists the records with an edge to a record`
- UI-144 is superseded by `UI-146: The reply recs-db gives when the service cannot be reached or fails`
- IO-159 is superseded by `IO-190: The service's answer to a record change`
- DD-56 is superseded by `DD-65: Retirement`
- DD-62 is superseded by `DD-64: Proposal`

The places that cite a withdrawn record, 325 lines, with the lines at e60d30f:
- README.md: UC-194 at 115; UC-236 at 115
- docs/knowledge-base/recs-db-search-finds-a-record-holding-any-one-of-its-words-whole-whatever-its-case-each-read-as-a-word-and-gives-its-section-keys-in-the-records-order.org: UC-222 at 82
- recs_db/lib/recs_db/cli.ex: IO-159 at 688; UC-194 at 269; UC-198 at 270; UC-236 at 239, 354; UI-131 at 200, 459; UI-132 at 460, 471; UI-144 at 115, 501, 505, 508, 512
- recs_db/lib/recs_db/http.ex: UI-144 at 2, 7, 14, 18
- recs_db/lib/recs_db/main.ex: BR-260 at 59, 74; UC-236 at 68; UI-144 at 2, 12, 52
- recs_db/lib/recs_db/place.ex: UI-144 at 12, 17, 34
- recs_db/test/recs_db/cli_test.exs: BR-260 at 1602; UC-194 at 1343, 1351, 1367, 1385, 1548, 1550, 1555; UC-198 at 1393; UC-236 at 402, 408, 423, 429, 445, 449, 456, 467, 472, 480, 514, 519, 528, 540, 545, 552, 564, 568, 575, 587, 592, 599, 615, 619, 626, 680, 684, 691, 731, 741, 748, 765, 786, 834, 839, 863, 898, 904, 927, 960, 987, 1022, 1026, 1042, 1177, 1191, 1318, 1328, 2615, 2633, 2648, 2661, 2703, 2709, 2806, 3147, 3152, 3164, 3169, 3199, 3211; UI-131 at 1850, 1991, 2530, 2541, 2950; UI-132 at 1851, 1998, 2005, 2012, 2017, 2563; UI-144 at 1070, 1459, 1476, 1486, 1496, 1506, 1565, 1573, 1583, 1804, 1817, 1823
- recs_db/test/recs_db/main_test.exs: BR-260 at 371, 375, 411, 437, 439, 441, 443, 446, 448, 452, 456, 478; UC-236 at 196, 211, 224, 232, 282, 288, 474, 492, 523, 527, 550, 555, 611; UI-144 at 281, 308, 320, 331, 407, 486, 518, 537, 572, 592, 659, 672, 690
- recs_db/test/recs_db/place_test.exs: UI-144 at 120, 130, 145, 150, 166
- service/lib/recs_service/change.ex: DD-62 at 121, 138, 293
- service/lib/recs_service/migration.ex: DD-62 at 87
- service/lib/recs_service/proposals.ex: UC-194 at 108; UC-198 at 164
- service/lib/recs_service/proposals/moves.ex: DD-62 at 97
- service/lib/recs_service/reads.ex: UC-194 at 576; UI-131 at 133, 137, 487; UI-132 at 345
- service/lib/recs_service/rules.ex: IO-159 at 25
- service/lib/recs_service/web.ex: IO-159 at 41; UI-131 at 30; UI-132 at 31
- service/priv/rules/retirement_gives_reason.cypher: DD-56 at 3
- service/test/recs_service/change_test.exs: DD-56 at 91; DD-62 at 35, 99, 141, 165, 172, 207; IO-159 at 46, 54, 66, 82, 92, 100, 152, 159, 166, 173, 189, 208, 218, 227, 235, 243, 273, 284, 339
- service/test/recs_service/edge_moves_agree_test.exs: UC-194 at 49, 90, 197; UC-198 at 191; UC-236 at 47
- service/test/recs_service/edge_moves_propose_test.exs: DD-62 at 13, 108, 120; IO-159 at 17, 34, 42, 53, 61, 72, 109; UC-236 at 68
- service/test/recs_service/edge_moves_reads_test.exs: UI-131 at 112, 122, 130, 133, 156, 199, 327, 331, 335; UI-132 at 178, 183, 220, 293, 297, 301, 304, 348, 352, 359, 365, 370
- service/test/recs_service/edge_moves_revise_test.exs: DD-62 at 62, 85; IO-159 at 69
- service/test/recs_service/proposals_test.exs: IO-159 at 11, 182, 201; UC-194 at 113, 238, 251, 260, 272, 284, 290, 297, 318; UC-198 at 150; UC-236 at 68
- service/test/recs_service/revise_test.exs: IO-159 at 144; UC-194 at 131; UC-236 at 139
- service/test/recs_service/web_test.exs: DD-62 at 520, 525; IO-159 at 454, 503, 508, 541, 548, 567, 571, 593, 618, 643; UC-194 at 475; UC-236 at 561, 566, 573, 575, 577, 580, 585, 591, 597, 599, 602, 607, 616, 622, 624, 627, 632, 641, 647, 649, 652; UI-131 at 129; UI-132 at 132, 135; UI-144 at 425, 443
- service/test/recs_service/writer_test.exs: IO-159 at 67, 167
- service/test/rules/a_proposal_retires_only_a_standing_record_test.exs: IO-159 at 14
- service/test/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs: UC-194 at 151, 157, 175, 181, 197
- service/test/rules/belongs_to_runs_from_term_to_bounded_context_test.exs: UI-132 at 20
- service/test/rules/cited_section_exists_test.exs: IO-159 at 49
- service/test/rules/no_two_terms_of_one_bounded_context_are_spelled_alike_test.exs: UC-198 at 312
- service/test/rules/referenced_record_exists_test.exs: IO-159 at 54, 61, 70
- service/test/rules/retirement_gives_reason_test.exs: DD-56 at 5
- service/test/rules/revise_only_proposed_test.exs: IO-159 at 47, 71
- service/test/rules/status_move_test.exs: UC-198 at 16
- service/test/rules/supersedes_standing_test.exs: UC-194 at 53, 76
None says a superseded term. The one of docs/knowledge-base/ is the output of a run, and stays, from inference 255.

1. What TRF-235 brought is reified in the code, and two faults of the code are fixed.
   - For TRF-235: `BR-266 §3: --service names the service's place for one call of recs-db` and `UI-146 §6: The reply recs-db gives when the service cannot be reached or fails`; `UI-149: The reply that lists each edge to a record that no longer stands`; `BR-264 §2, §3, §4: A record change names only what the records store holds`; `BR-265 §1, §2: An identifier takes the place of a handle only inside an edge`; `UI-146 §5: The reply recs-db gives when the service cannot be reached or fails`; `IO-191: A revision as sent to the service`; `IO-192: An agreement or an abandonment as sent to the service`; and each successor above, by its citations. What else the successors add the code does already, or is for the skill text.
   - For the faults: `IO-182 §0, §1: Exit statuses and streams of recs-db`; `UI-143: The reply the service gives when a start fails`, `IO-185 §1: Exit status and stream of a start that fails`, `UI-145: The reply a running service gives when it cannot come back` and `IO-189 §1: Exit status and stream of a running service that cannot come back`.
   Files: recs_db/, service/, README.md and docs/knowledge-base/.
   The live service runs the old code until it is restarted once this epic is merged, at the record keeper's direction, by no task and no subagent.
2. The record keeper of a system that keeps no records starts them with recs-kickstart, for `UC-241: Start a system's records from its reification` and `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them`: what remains of epic 2 of docs/trf/2026-12-25T20:52:58.298054911Z/epics.md, whose user story 1 is carried out and reviewed. Its user stories are in epic-2.md, numbered from 2.
3. An agent that changes the standing records with recs-writing-records says what went wrong between it, recs-db and the service, sends no proposal twice after the service failed, and sends each proposal with one command; and the reification map and the skill flow name the records that stand, for `UC-243 §1c, §1c1, §1c1a: Send a proposal`, `UC-244 §1a, §1b: Find what a proposal changes`, `UC-245 §1b, §1c: Validate that a record still stands`, `UC-246 §5d, §5e, §var 6: Agree to a proposal`, `UC-247 §2b, §2c, §2d: Abandon a proposal` and `BR-264: A record change names only what the records store holds`. Files: skills/recs-writing-records/SKILL.md, skills/skill-flow.dot, docs/reification-skills-map.csv. Epic 3 is broken into its user story in epic-3.md.

Epic 1 is broken into its user stories in epic-1.md.
