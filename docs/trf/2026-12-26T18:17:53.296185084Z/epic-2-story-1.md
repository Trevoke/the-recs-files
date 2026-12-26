---
reviewed: false
---
# Reading list

User story 1 of epic 2: the copy of the records store follows each proposal the record keeper agrees to. The text is step 5 of "Reviewing and agreeing to a proposal" in skills/recs-writing-records/SKILL.md, the part "The records store" of skills/recs-kickstart/agents-seed.md, and the same part of this system's AGENTS.md. Not in this user story: the first copy, which recs-kickstart makes; recs-db and the service; what an agent does where a merge leaves the copy with conflicts.

Each opened with `recs-db show ID`:
- `UC-259 §i4, §5, §6, §7, §8, §9, §6a, §6b, §6b1, §8a, §8b, §8b1, §8c, §8c1, §9a, §9a1: Agree to a proposal`
- `UI-150: The reply that says whether the copy holds a record change the records store lacks` and `UI-151: The reply recs-db gives when the service cannot be reached or fails`
- `ADR-203 §Decision, §Consequences: Copy the records store with relate clone while the service runs`
- `BR-249: Starting the records service loses no record change` and `UC-251 §3e1: Start the records service`
- `BR-254: RECS_STORE names another folder for the records store` and `BR-257: The records store's folder is the service's own, and is replaced whole`
- `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them`, `IO-170: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`

# Tasks

In order, each carried out by a Sonnet agent, since its plan gives the exact text and scripts, and reviewed, read only, against the records by an Opus agent; the text cites no record.

1. Once a proposal is accepted, the agent asks `recs-db check copy`, makes and commits another copy with the command the system's AGENTS.md gives, or leaves the copy and says why; and agents-seed.md names the command that asks, says when another copy is made, and has the service started again after a pull or a checkout only where the copy holds a record change the records store lacks. The map and the skill flow name UC-259 in place of UC-246. For the records of the reading list.
2. This system's AGENTS.md names `check copy`, and its command that makes a copy is the seed's, but for where relate is, for `UC-259 §8, §9: Agree to a proposal` and `ADR-171 §Decision: The recs files live apart from any system that uses them`. It is carried out only once the record keeper has agreed to the text, which its plan holds.

The checks. No eval case is added or changed, and none is run, from inference 78 of docs/trf/2026-12-23T19:06:21.417218014Z/inferences.md. The user story's reification checks are in epic-2-story-1-checks.md.
