---
reviewed: bee5578b984de7fc129212ee950df03bc353d880
---
# Reading list

User story 2 of epic 2: the copy of the records store follows each proposal the record keeper agrees to. The text is step 5 of "Reviewing and agreeing to a proposal" in skills/recs-writing-records/SKILL.md, the part "The records store" of skills/recs-kickstart/agents-seed.md, and the same part of this system's AGENTS.md. Not in this user story: the first copy, which recs-kickstart makes; recs-db and the service; what an agent does where a merge leaves the copy with conflicts.

Each opened with `recs-db show ID`:
- `UC-262 §i4, §5, §6, §7, §8, §9, §6a, §6b, §6b1, §8a, §8b, §8b1, §8c, §8c1, §9a, §9a1: Agree to a proposal`
- `UI-150: The reply that says whether the copy holds a record change the records store lacks` and `UI-151: The reply recs-db gives when the service cannot be reached or fails`
- `ADR-203 §Decision, §Consequences: Copy the records store with relate clone while the service runs`
- `BR-269: A system has one service, whoever works on it`, `BR-270: A start reads the copy only where the records store is missing` and `IO-187 §host: The file that names the service's place`
- `BR-254: RECS_STORE names another folder for the records store`
- `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them`, `IO-170: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`

And the record keeper's ruling of 2026-12-26 in rework.org: a copy is made only on the machine the service runs on; an agreement from another machine stands, and the agent says that no copy was made from there.

# Tasks

Task 3 before task 2, which waits; each carried out by a Sonnet agent, since its plan gives the exact text and scripts, and reviewed, read only, against the records by an Opus agent; the text cites no record.

1. Once a proposal is accepted, the agent makes and commits another copy with the command the system's AGENTS.md gives, or leaves the copy and says why, and from another machine than the service's makes none and says so; and agents-seed.md names `check copy` and says where the text on another copy is. The map and the skill flow name UC-262 in place of UC-246. For the records of the reading list.
2. This system's AGENTS.md says that the system has one service and that the copy is a backup, names `check copy`, and its command that makes a copy is the seed's, but for where relate is, for `UC-262 §8, §9: Agree to a proposal`, `BR-269: A system has one service, whoever works on it` and `ADR-171 §Decision: The recs files live apart from any system that uses them`. It is carried out only once the record keeper has agreed to the text, which its plan holds.
3. The agent checks the copy in the git worktree the system's AGENTS.md has it made in, so that the copy it checks is the one it replaces, and gives recs-db's reply in the words it said, for `UC-262 §8, §8b1, §9: Agree to a proposal` and `UI-151: The reply recs-db gives when the service cannot be reached or fails`.

The tasks rest on `recs-db check copy`: should the record keeper drop it, what step 5 says of it goes, with the line of agents-seed.md and the line of this system's AGENTS.md that name it, and the words "where `check copy` is run too, from `recs_db/` there" there, and nothing else.

The checks. No eval case is added or changed, and none is run, from inference 78 of docs/trf/2026-12-23T19:06:21.417218014Z/inferences.md. The user story's reification checks are in epic-2-story-2-checks.md.
