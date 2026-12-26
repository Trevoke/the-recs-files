---
reviewed: 7b2308af025aac338a7bfd220a3791f18914ca00
---
# Reading list

User story 7 of epic 3: the record keeper is not left with a folder the service does not start on, nor with a copy that failed and nothing said. The skill is the files of skills/recs-kickstart/, and its place in skills/skill-flow.dot. Not in this user story: a start that fails for another reason, which the text answers already; a copy made after a later proposal; the system's AGENTS.md.

Each opened with `recs-db show ID`:
- `UC-260 §8b, §10b1, §10b2, §10b3, §12a, §12a1, §4, §4a, §5, §8, §12: Start a system's records from its reification`
- `UC-251 §2c, §2c1, §4a, §4a1: Start the records service`
- `UI-143 §2: The reply the service gives when a start fails`, `UI-133: The reply the service gives when it refuses to start` and `UI-142: The question that asks the record keeper where the records store is kept`
- `BR-256 §4: However the service ends, nothing it started still holds its records store`
- `BR-254 §5: RECS_STORE names another folder for the records store` and `BR-247: Reification checks run on a records store of their own`
- `IO-170: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`

# Trying it before a release

The binaries are made with `sh packaging/build-binary.sh FOLDER ERLANG`, as step 5 of epic-3-story-7-task-1.md does, and run in a network and with a HOME of their own, never with the real one. A folder the service does not start on is one nobody may write in, such as one of mode 555, or a path whose last part is a file. A commit that fails is had with a hook, .git/hooks/pre-commit, that ends 1.

# Tasks

In order, each carried out by a Sonnet agent, since its plan gives the exact text and scripts, and reviewed, read only, against the records by an Opus agent; the text cites no record.

1. Where the service does not start because of the folder the record keeper named, the agent asks again where the records store is kept, and goes on to the start with the vision and the names kept; where the first copy or its commit fails, it says what failed, tries no second time and undoes nothing; and the reification map and the skill flow name the records that stand, for `UC-260 §8b, §12a, §12a1: Start a system's records from its reification`, `UI-151: The reply recs-db gives when the service cannot be reached or fails`, `IO-170 §record: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`.
2. What the review of task 1 and the reification checks found is mended: where the service has started on the folder before, as where the record keeper names another place for it once the records are written, the agent asks for no other folder, has the service started before stopped and started again, and where that fails too shows what it said and stops; and where the first copy fails, the agent says that the start of the records is not finished, for `UC-260 §8b, §10b1, §10b2, §10b3, §12a1: Start a system's records from its reification` and `BR-256 §4: However the service ends, nothing it started still holds its records store`.

The checks. No eval case is added or changed, and none is run, from inference 78 of docs/trf/2026-12-23T19:06:21.417218014Z/inferences.md. The user story's reification checks are written by another agent, from the reading list and "Trying it before a release" above, in epic-3-story-7-checks.md.
