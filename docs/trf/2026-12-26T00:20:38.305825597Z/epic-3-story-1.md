---
reviewed: 193caf650eece8a3a4c64267ca1a326d8fda9e8e
---
# Reading list

User story 1 of epic 3: the record keeper changes the standing records with an agent that follows recs-writing-records, and something goes wrong between the agent, recs-db and the service. The skill is the files of skills/recs-writing-records/; the reification map, docs/reification-skills-map.csv, and skills/skill-flow.dot name the records it reifies.

Each opened with `./recs-db show ID`:
- `UC-243 §1, §2, §1a, §1b, §1c, §1c1, §1c1a, §2a, §2b, §2c, §var 2: Send a proposal`
- `UC-244 §1, §2, §4, §1a, §1a1, §1b, §1b1: Find what a proposal changes`
- `UC-245 §1, §1a, §1b, §1b1, §1c, §1c1: Validate that a record still stands`
- `UC-246 §5, §6, §7, §5b, §5d, §5d1, §5e, §5e1, §var 6: Agree to a proposal`
- `UC-247 §1, §2, §2a, §2b, §2c, §2c1, §2d, §2d1: Abandon a proposal`
- `UC-199 §4, §4b: Revise a proposal`
- `BR-264 §1, §2, §3, §4: A record change names only what the records store holds`
- `UI-93: The reply that lists the open proposals`, `UI-126: The reply recs-db gives when it is called wrongly`, `UI-146: The reply recs-db gives when the service cannot be reached or fails`, `UI-149: The reply that lists each edge to a record that no longer stands`, `UI-91: The reply that says a proposal is already accepted or abandoned` and `UI-106: The reply that says why a write rule refused a record change`
- `IO-158: A proposal file`, `IO-167: A proposal as sent to the service`, `IO-183: A review file` and `IO-190 §attention: The service's answer to a record change`
- `IO-170: A reification map`, `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them` and `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map`

# Tasks

In order, each carried out, reviewed and committed alone, after the tasks of epic-2-story-2.md, as both change the reification map; the text cites no record.

1. The rows of the reification map, and the skill flow, that name a record TRF-235 superseded name its successor, for `IO-170 §record, §section: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`. No text changes.
2. skills/recs-writing-records/SKILL.md says what TRF-235 brought, and sends every proposal with one command, for `UC-243 §1, §1c, §1c1, §1c1a: Send a proposal`, `UC-244 §1a, §1b: Find what a proposal changes`, `UC-245 §1b, §1c: Validate that a record still stands`, `UC-246 §5d, §5e, §var 6: Agree to a proposal`, `UC-247 §2a, §2b, §2c, §2d: Abandon a proposal` and `BR-264: A record change names only what the records store holds`, with its rows.

The checks. No eval case is added or changed, and none is run, from inference 78 of docs/trf/2026-12-23T19:06:21.417218014Z/inferences.md. Each task's plan has text checks, each seen to fail first, and a read-only review against the records follows each task. The user story's reification checks are written by another agent from the reading list above.

After the tasks nothing is copied to .claude/skills/ before the record keeper agrees to the difference, and docs/reification-skills.version stays as it is.
