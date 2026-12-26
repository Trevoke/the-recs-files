The reification is brought up to the records standing at 2026-12-26T15:10:15.795898980Z, with the one record TRF-240 brought: `ADR-212: Have GitHub build and make each release when its tag is pushed`, which supersedes ADR-210 and says two things more: a release whose tag has a "-" is made with GitHub's =prerelease= setting on, and a release once made stays as it was made when its tag is pushed again. The branch holds what was carried out of the change before, docs/trf/2026-12-26T14:19:29.410978807Z/: task 1 of user story 1 of its epic 1. What remains is the rest of that epic, here as epic 1, as the epics are counted anew from 1; the inferences go on from 379.

No place in the code cites the withdrawn ADR-210: only the plan of task 2 of that user story does, which was not carried out. It falls away, and task 1 of user story 1 here takes its place.

1. The binaries of recs-db and the service are published as files of a release and downloaded, as epic 1 of docs/trf/2026-12-26T14:19:29.410978807Z/epics.md has it, for `ADR-212 §Decision, §Consequences: Have GitHub build and make each release when its tag is pushed`, `ADR-211 §Decision, §Consequences: Publish each harness's package only once its release is made`, `IO-195: The files of a release of the recs files`, `ADR-207 §Decision, §Consequences: Ship the binaries as files of a release on GitHub` and `UC-248: Download the binaries of recs-db and the service`, its steps for a person with no agent.
   Files: .github/workflows/package.yml, README.md, CONTRIBUTING.md and docs/knowledge-base/.
   To push a tag is the record keeper's, and no task.

Its reification checks are epic-1-checks.md of docs/trf/2026-12-26T14:19:29.410978807Z/, with what ADR-212 adds in epic-1-checks.md here.

2. The record keeper of a system that keeps no records starts them with recs-kickstart, for `UC-250: Start a system's records from its reification`, `UC-251: Start the records service`, `UC-248: Download the binaries of recs-db and the service` and `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them`: what remains of epic 2 of docs/trf/2026-12-26T00:20:38.305825597Z/epics.md, whose user story 2 is carried out and reviewed, with what the changes since left for the skills modality. It is carried out through the recs-skills-* flow, from inference 388.
   Files: skills/recs-kickstart/, skills/skill-flow.dot and docs/reification-skills-map.csv; README.md and docs/reification-skills.version at the end.

Epic 1 is broken into its user stories in epic-1.md, and epic 2 in epic-2.md.
