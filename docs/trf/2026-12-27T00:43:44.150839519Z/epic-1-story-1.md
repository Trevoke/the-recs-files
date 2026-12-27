---
reviewed: bee5578b984de7fc129212ee950df03bc353d880
---
# Reading list

User story 1 of epic 1: kickstart takes the system's service to be there. The skill is SKILL.md and references/ of skills/recs-kickstart/, its rows of the reification map and its place in skills/skill-flow.dot. Not in this user story: agents-seed.md, whose text on the service, on a start that fails and on the copy is of a system already started, and stands; the version files of `UC-267 §8: Start a system's records from its reification` and the two lines of `IO-196: The recs files' text in a system's AGENTS.md`, which are of kickstart's held user story 4; recs-db and the service.

Each opened with `recs-db show ID`:
- `UC-267 §i4, §1a, §4, §4a, §4a1, §4a2, §4a2a, §4a3, §4b, §4b1, §4b2, §4b2a, §4b2a1, §8, §11, §11a, §11b, §11b1: Start a system's records from its reification`
- `UC-265 §1, §1b, §1b1: Start the records service` and `UI-152: The reply the service gives when a start fails`
- `UI-151: The reply recs-db gives when the service cannot be reached or fails`
- `BR-250: The records store is kept outside the repository by default`, `BR-251: A committed file names the records store's folder, once` and `IO-186: The file that names the records store's folder`
- `BR-258: Every system's service is at one usual place by default`, `BR-259: A committed file names another place for a system's service` and `IO-187: The file that names the service's place`
- `IO-170: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`

And the record keeper's rulings of 2026-12-26 in rework.org: "we actually want a kickstart that assumes a service exists, and asks whether to start one locally if one does not - not something complex"; the records store goes in the default folder, with no question; the first copy is made only where the service runs on the record keeper's machine.

# Tasks

Carried out by a Sonnet agent, since its plan gives the exact text and scripts, and reviewed, read only, against the records by an Opus agent; the text cites no record.

1. Kickstart finds whether the service answers before the vision is drafted, and what it does where it does not, and where it holds records already; the start of the service and the file that names the folder of the records store are in one reference file, and the other goes; the questions on the folder, on others who work from other machines and on another place go; the copy is made only where the service runs on the record keeper's machine. The rows of the map and the skill flow name UC-267 in place of UC-266 and UI-142. For the records of the reading list. It is one task, as the text and the rows of its lines move together.

The checks. No eval case is added or changed, and none is run, from inference 78 of docs/trf/2026-12-23T19:06:21.417218014Z/inferences.md. The user story's reification checks are in epic-1-story-1-checks.md.
