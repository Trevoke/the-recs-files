The reification is brought up to the records standing at 2026-12-26T17:19:01.966726261Z, with the records TRF-244 and TRF-246 brought: `UI-150: The reply that says whether the copy holds a record change the records store lacks`, which is new, and `UC-257: Agree to a proposal`, which supersedes UC-255 and through it UC-246. Its steps 1 to 7 and their extensions carry what UC-246 had at the same sections, but that §6a goes on at 8; §i4, §8 and §9 with §8a, §8b and §8c are new. `UC-256: Start a system's records from its reification`, `UC-252: Download the binaries of recs-db and the service`, `BR-268: The agent downloads the binaries of the release its skills are of` and `IO-196: The recs files' text in a system's AGENTS.md` stand since the same time, and are planned in docs/trf/2026-12-26T16:04:07.290241907Z/ and docs/trf/2026-12-26T16:49:37.116346770Z/, apart from this; `UC-258: Start a system's records from its reification` has superseded UC-256 since. The epics are counted anew from 1, and the inferences go on from 425, as that last folder, on a branch of its own, ends at 424.

The places that cite the withdrawn UC-246, with the lines at 21746808; none cites UC-255:
- README.md: 147
- recs_db/lib/recs_db/cli.ex: 270
- recs_db/test/recs_db/cli_test.exs: 1344, 1353, 1369, 1387, 1543, 1545, 1550
- service/lib/recs_service/proposals.ex: 108
- service/lib/recs_service/reads.ex: 580
- service/test/recs_service/edge_moves_agree_test.exs: 49, 90, 197
- service/test/recs_service/proposals_test.exs: 113, 242, 255, 264, 276, 288, 294, 301, 322
- service/test/recs_service/revise_test.exs: 131
- service/test/recs_service/web_test.exs: 475
- service/test/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs: 151, 157, 175, 181, 197
- service/test/rules/supersedes_standing_test.exs: 53, 76
- docs/reification-skills-map.csv: 19, 20, 124, 140, 143, 144, 145, 146, 147, 150, 165, 174, 175, 176, 177, 179, 180, 182
- skills/skill-flow.dot: 26

1. recs-db says, with `check copy`, whether the copy at records/store holds a record change the records store lacks, for `UI-150: The reply that says whether the copy holds a record change the records store lacks` and `UC-257 §8, §8a, §8b, §8c: Agree to a proposal`; and the places above in README.md, recs_db/ and service/ are brought up to date.
   Files: service/, recs_db/ and README.md.
2. After each proposal the record keeper agrees to, the agent commits a new copy of the records store, and tells them, or leaves the copy there as it is and says why, for `UC-257 §i4, §8, §9, §8a, §8b1, §8c1: Agree to a proposal`, `ADR-203 §Decision: Copy the records store with relate clone while the service runs`, `BR-249 §3: Starting the records service loses no record change` and `UC-251 §3e1: Start the records service`; and the places above in the skills modality are brought up to date.
   Files: skills/recs-writing-records/SKILL.md, skills/recs-kickstart/agents-seed.md, skills/skill-flow.dot, docs/reification-skills-map.csv, docs/reification-skills.version and AGENTS.md.
   It is taken up only once epic 1 is merged, and user story 5 of epic 2 of docs/trf/2026-12-26T16:04:07.290241907Z/epics.md, whose agents-seed.md gives the command that makes the copy. The agent can follow the text only where the service that runs is of epic 1 or later, so the service is started anew before the text is installed; that is the record keeper's to do.

Epic 1 comes first, as the agent of epic 2 runs its command. The reification checks of epic 1 are in epic-1-checks.md, and those of epic 2 in epic-2-checks.md. Epic 1 is broken into its user stories in epic-1.md.
