---
reviewed: bee5578b984de7fc129212ee950df03bc353d880
---
# Reading list

User story 1 of epic 2: a system has one service, whoever works on it, and the copy of its records store is a backup. The skill is the files of skills/recs-kickstart/, agents-seed.md among them, its rows of the reification map and its place in skills/skill-flow.dot. Not in this user story: when a copy is made after the first one; this system's own AGENTS.md; recs-db and the service.

Each opened with `recs-db show ID`:
- `UC-266 §i4, §4, §4a, §7, §8, §9, §12, §7a, §7a1, §7b, §7b1, §7b1a, §8a, §8a1, §8b, §10b, §12a1: Start a system's records from its reification`
- `UC-265 §1, §2c1, §3d, §3d1, §4a1, §1b, §1b1: Start the records service`
- `BR-269: A system has one service, whoever works on it`, `BR-270: A start reads the copy only where the records store is missing` and `BR-273: A start takes only a folder not there or empty`
- `UI-152 §8, §9, §12, §13: The reply the service gives when a start fails` and `UI-142: The question that asks the record keeper where the records store is kept`
- `BR-258: Every system's service is at one usual place by default`, `BR-259: A committed file names another place for a system's service` and `IO-187: The file that names the service's place`
- `IO-170: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`

# Tasks

Carried out by a Sonnet agent, since its plan gives the exact text and scripts, and reviewed, read only, against the records by an Opus agent; the text cites no record.

1. recs-kickstart asks, once the names are agreed to, whether others will work on the system from other machines, and for a place those machines reach; what it does where the service refuses a folder that holds other files, one the record keeper named and one docs/records-store.name names; the first copy is a backup; and agents-seed.md says that the system has one service, that none is started in its place, what the copy is, and that a pull, a merge or a checkout asks for no start. The rows of the map and the skill flow that name UC-260, UC-251, BR-249, BR-253, BR-257, UI-133 and UI-143 name the records that stand. For the records of the reading list. It is one task, as the text and the rows of its lines move together.

The checks. No eval case is added or changed, and none is run, from inference 78 of docs/trf/2026-12-23T19:06:21.417218014Z/inferences.md. The user story's reification checks are in epic-2-story-1-checks.md. Check 7 there asks that where the service is, the command that starts it and the reification modality stand outside the two lines `IO-196: The recs files' text in a system's AGENTS.md` names. agents-seed.md has no such lines yet, so the check finds them missing, and that is true: user story 4 of docs/trf/2026-12-26T18:17:53.296185084Z/epic-3.md, held until this epic is carried out, brings them.
