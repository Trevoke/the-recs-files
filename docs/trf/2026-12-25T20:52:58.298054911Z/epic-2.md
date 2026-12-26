---
reviewed: false
---
The user stories of epic 2 of epics.md, in order. Three things wait on the record keeper, and no user story before the one that names them rests on them:
- P1: how an adopter gets relate, the service and recs-db, and runs them;
- P2: whether starting a system's records commits a first copy of its records store;
- P3: marks around the text the recs files give in a system's AGENTS.md.

1. An agent in any system that adopts the recs files reads its records, and brings the record keeper a question, as the standing records have it, for `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them`, `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map`, `UC-159 §1: Read the system's reification modalities`, `UC-189: Answer a question the agent raises`, `UI-102: The reply that brings the record keeper a question`, `BR-248: A search finds each record holding any one of its words, whole` and `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. Its tasks are in epic-2-story-1.md.
2. The record keeper starts a system's records up to its first use case: reading, the reification modalities, the folder of the records store, the vision, the names, and the records use case by use case, for `UC-241 §1, §2, §3, §4, §5, §6, §7, §8, §2a, §4a, §6a: Start a system's records from its reification`.
3. An adopter starts the service for their own system, and its AGENTS.md gives the command that starts it, for `UC-241 §8, §9, §7a, §8a, §10b: Start a system's records from its reification`. After P1.
4. The record keeper agrees to each line of the system's AGENTS.md, and to its version files, for `UC-241 §9, §10, §11, §10a: Start a system's records from its reification` and `IO-171: A version file`. Its marks, after P3.
5. A checkout brings the system's records, for `ADR-203 §Decision: Copy the records store with relate clone while the service runs`. After P2.
6. The whole is walked through in a system of its own, and docs/reification-skills.version and README.md are brought up to it, for `UC-241: Start a system's records from its reification` and `ADR-201 §Decision: Keep the version the reification last followed in a file of its own per reification modality`.
