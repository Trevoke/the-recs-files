The reification is brought up to the records standing at 2026-12-26T16:04:07.290241907Z, with the two records TRF-241 brought: `BR-268: The agent downloads the binaries of the release its skills are of`, which is new, and `UC-252: Download the binaries of recs-db and the service`, which supersedes UC-248 and says the same, citing that rule at its step 1; the steps of UC-250 and UC-251 that call it call the successor. What remains is the rest of the two epics of docs/trf/2026-12-26T15:10:15.795898980Z/epics.md, here with the numbers they have there; the inferences go on from 399.

The withdrawn UC-248 is cited by plans and checks alone: README.md, CONTRIBUTING.md, packaging/, .github/, skills/ and docs/reification-skills-map.csv name it nowhere. The files of the folders before this one stay as they are. Of the plans not carried out, that of README.md is here with UC-252 in its place, and that of the download, docs/trf/2026-12-26T15:10:15.795898980Z/epic-2-story-3-task-3.md, falls away for epic-2-story-3-task-4.md here. Where a checks file of an earlier folder says UC-248, UC-252 says the same at the same steps.

1. A person with no agent downloads the binaries of recs-db and the service, as epic 1 of docs/trf/2026-12-26T15:10:15.795898980Z/epics.md has it, whose user story 1 is carried out and reviewed, for `UC-252 §var 3, §1a, §3a: Download the binaries of recs-db and the service`, `IO-195: The files of a release of the recs files` and `ADR-207 §Decision, §Consequences: Ship the binaries as files of a release on GitHub`.
   Files: README.md.
   To push a tag is the record keeper's, and no task.
2. The record keeper of a system that keeps no records starts them with recs-kickstart, as epic 2 of docs/trf/2026-12-26T15:10:15.795898980Z/epics.md has it, for `UC-250: Start a system's records from its reification`, `UC-251: Start the records service`, `UC-252: Download the binaries of recs-db and the service`, `BR-268: The agent downloads the binaries of the release its skills are of` and `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them`.
   Files: skills/recs-kickstart/, skills/skill-flow.dot and docs/reification-skills-map.csv; .github/workflows/package.yml and CONTRIBUTING.md; README.md and docs/reification-skills.version at the end.

The reification checks of epic 1 are those docs/trf/2026-12-26T15:10:15.795898980Z/epics.md names; those of epic 2 are named in epic-2.md.

Epic 1 is broken into its user stories in epic-1.md, and epic 2 in epic-2.md.
