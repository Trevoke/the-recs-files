---
reviewed: 4c9c4a18b93f143ea50e209efc22f2b115923a80
---
# Reading list

User story 1 of epic 3. Not in this user story: any code, as the service fetches Lean already; the README, which says it already; and a machine that reaches the network only through a proxy, of which no record speaks.

Each opened with `recs-db show ID`:
- `ADR-213: Fetch what the service's binary does not carry at its first start`
- `UC-274: Start the records service` and `UC-269 §4a3: Start a system's records from its reification`
- `UI-153: The reply the service gives when it fetches what its binary does not carry` and `UI-154: The reply the service gives when a start fails`
- `UI-151: The reply recs-db gives when the service cannot be reached or fails`
- `IO-170: A reification map`

# Tasks

Carried out by a Sonnet agent, since its plan gives the exact scripts, and reviewed, read only, against the records by an Opus agent.

1. The two texts of recs-kickstart that have the service started say that the first start downloads Lean, what the service says meanwhile, and what is done where it cannot. Its plan is epic-3-story-1-task-1.md.

The user story's reification checks are in epic-3-story-1-checks.md, left as they were written.
