The reification is brought up to the records standing at 2026-12-27T00:43:44.150839519Z, which moved while epic 2 of docs/trf/2026-12-26T22:22:00.326262340Z/epics.md was being reviewed: both its user stories are carried out, on the branch trf-2026-12-26-one-service, and nothing of it is merged. This folder goes on from there, at 98d59e68. The records TRF-254 and TRF-255 brought since: `UC-267: Start a system's records from its reification`, which supersedes UC-266, and the retirement of UI-142, the question that asked where the records store is kept, which nothing replaces.

What `UC-267: Start a system's records from its reification` changes, beside UC-266:
- The system's service is taken to be there, and is found to answer before the vision is drafted (§4), where UC-266 had it started before the first use case (§8).
- Where it cannot be reached, the agent asks whether to start it on the record keeper's machine (§4a to §4a3); the folder of the records store is the default one, with no question about it. UC-266 §4, §4a, §4b and §4b1, which asked for a folder, are carried by none.
- Where it holds records already, the agent asks whether they are the system's, and where they are not the use case fails (§4b to §4b2a1). UC-266 had no such section.
- UC-266 §7a, §7b, §8a, §8b and §10b, with their steps, on another place for the service, on others who work from other machines, on a place that is taken and on a folder a start refuses, are carried by none.
- The first copy is made only where the service runs on the record keeper's machine (§11, §11a).
- UC-266 §1a holds where recs-db alone is missing. §6, §7, §9, §10, §11, §12, §10a and §12a are §5, §6, §8, §9, §10, §11, §9a and §11b.

The places that cite a withdrawn record, plans under docs/trf and what rework.org and rework-material/ keep of the rework left out: 68 rows of docs/reification-skills-map.csv cite UC-266 and 1 cites UI-142, and 11 lines of skills/skill-flow.dot cite UC-266, one of them UI-142 too. No skill's text, no code, no test, no heading of docs/knowledge-base/, README.md nor CONTRIBUTING.md names either.

One epic:

1. recs-kickstart takes the system's service to be there, and asks whether to start one on the record keeper's machine where none answers, for `UC-267: Start a system's records from its reification`: SKILL.md and references/ of skills/recs-kickstart/, docs/reification-skills-map.csv and skills/skill-flow.dot.

What remains of the folders before this one:
- Of docs/trf/2026-12-26T22:22:00.326262340Z/: the reification reviews epic-2.md, epic-2-story-1.md and epic-2-story-2.md ask for. What user story 1 of its epic 2 wrote in SKILL.md and references/ of recs-kickstart is written again by epic 1 here, and is reviewed here; what it wrote in agents-seed.md stays. Its checks files epic-2-checks.md and epic-2-story-1-checks.md stay as written: where they expect what UC-266 alone says, the checks files here take their place. epic-2-story-2-checks.md holds as it is.
- User stories 4 and 6 of docs/trf/2026-12-26T18:17:53.296185084Z/epic-3.md, of recs-kickstart, are held, and are planned again after epic 1 here. User story 4 has the version files of `UC-267 §8: Start a system's records from its reification` and the two lines of `IO-196: The recs files' text in a system's AGENTS.md`.
- Epic 4 there, the download by a person with no agent, waits for a release, as it stands.

The reification checks of epic 1 are in epic-1-checks.md.

Epic 1 is broken into its user stories in epic-1.md.

Epic 1 is carried out and merged, at 1dcbb545, and the version of the records is still the one above. What was held is planned again from b2b05ece, on the branch trf-2026-12-27-kickstart-story-4. No place cites a withdrawn record.

2. recs-kickstart sets the recs files' text apart in a system's AGENTS.md, and writes a version file for each reification modality, for `UC-267 §8, §9, §9a, §9a1, §10: Start a system's records from its reification`, `IO-196: The recs files' text in a system's AGENTS.md` and `IO-171: A version file`: SKILL.md and agents-seed.md of skills/recs-kickstart/, docs/reification-skills-map.csv, skills/skill-flow.dot and docs/knowledge-base/. It is user story 4 of docs/trf/2026-12-26T18:17:53.296185084Z/epic-3.md.

Epic 2 is broken into its user story in epic-2.md; its reification checks are those of that one user story, in epic-2-story-1-checks.md.

User story 6 of docs/trf/2026-12-26T18:17:53.296185084Z/epic-3.md stays held, until a release is published: it walks through the start of a system's records with the skills of that release, the download of the binaries included, and brings docs/reification-skills.version and README.md up to the records.
