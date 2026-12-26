The reification is brought up to the records standing at 2026-12-26T20:01:16.897916045Z, with the records TRF-250 and TRF-251 brought: `BR-269: A system has one service, whoever works on it`, which is new; `BR-270: A start reads the copy only where the records store is missing`, which supersedes BR-249; `BR-271: The records store's folder is the service's own, and is replaced whole`, which supersedes BR-257; `BR-272: A first start with no copy makes an empty records store`, which supersedes BR-253; `UC-261: Start the records service`, which supersedes UC-251; `UC-262: Agree to a proposal`, which supersedes UC-259; and `UC-263: Start a system's records from its reification`, which supersedes UC-260. UI-133, the reply that each of the records store and the copy holds a record change the other lacks, is retired.

What the successors change:
- BR-249, to BR-270: the start compares nothing. Where the records store is there, whatever it or the copy holds, the service starts on it. So §5 of BR-249 is §1 of BR-270; §2 and §3 are its §2, the outcome of §3 turned round; and §1, §4, §6, §7 and §8 have no section of their own.
- UC-251, to UC-261: §1 to §2f1 and §4 to §4a1 as they were. The sections of a comparison are gone; §3a and §3a1 are now of a copy taken for a records store that is missing; §3b and §3b1 are §3d and §3d1 of UC-251; and §3c and §3c1 are its §3e and §3e1, only where the records store is missing.
- BR-253, to BR-272, and BR-257, to BR-271: the same sections, of a folder that holds no records store.
- UC-259, to UC-262: the same sections; §8b1 and §8c1 no longer point to what a start does.
- UC-260, to UC-263: for epic 2 to compare.

The places that cite a withdrawn record, plans under docs/trf left out:
- service/, recs_db/, README.md, packaging/ and docs/knowledge-base/: service/lib/recs_service/copy.ex, start.ex, service.ex, config.ex and web.ex and service/test/recs_service/start_copy_test.exs, copy_test.exs and check_copy_test.exs, which task 1 of epic 1 brings over; 5 lines of relate_process_test.exs, which task 2 does; and 70 more, which its user story 2 does: UC-251 in 30, UC-259 in 37 and BR-249 in 3.
- the skills modality: in docs/reification-skills-map.csv 61 rows cite UC-260, 6 UC-251, 4 BR-249, 2 BR-257, 2 UI-133 and 1 BR-253; and in skills/skill-flow.dot 11 lines hold UC-260. No skill's text names one.

The epics, in order:

1. The service starts on its own records store, whatever the copy holds, and reads the copy only where the records store is missing, for `UC-261: Start the records service`, `BR-270: A start reads the copy only where the records store is missing`, `BR-271: The records store's folder is the service's own, and is replaced whole` and `BR-272: A first start with no copy makes an empty records store`; and the places above in service/, recs_db/, README.md, packaging/ and docs/knowledge-base/ are brought up to date.
   Files: service/, recs_db/, README.md, packaging/binary-start.sh and docs/knowledge-base/.
2. The skills say what a start does with the copy, and the agent commits a new copy after each proposal the record keeper agrees to: recs-kickstart, with the text of agents-seed.md on what follows a pull; recs-writing-records, with the step after an acceptance; docs/reification-skills-map.csv and skills/skill-flow.dot.

What remains of the folders before this one:
- Epic 2 of docs/trf/2026-12-26T18:17:53.296185084Z/epics.md, the copy after each acceptance, is held, and is planned again in epic 2 here; its two plans are not to be carried out as they stand.
- User stories 4 and 6 of docs/trf/2026-12-26T18:17:53.296185084Z/epic-3.md, of recs-kickstart, are held, and are planned again after epic 2 here, as they change the same files.
- Epic 4 there, the download by a person with no agent, waits for a release, as it stands.

Not decided, and in no epic: what keeps a teammate from starting a second service on another machine, and a copy asked for from another machine than the service's. `recs-db check copy` stays, for `UC-262 §8: Agree to a proposal` and `UI-150: The reply that says whether the copy holds a record change the records store lacks`; as the record keeper may yet drop it, epic 1 puts what it alone needs in files of its own.

The reification checks of epic 1 are in epic-1-checks.md.

Epic 1 is broken into its user stories in epic-1.md.
