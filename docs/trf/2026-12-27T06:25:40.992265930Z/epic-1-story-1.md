---
reviewed: 78359b6b8eaf2109055da943688e9b6997507810
---
# Reading list

User story 1 of epic 1. Not in this user story: how Lean reaches the machine, which is epic 2; what becomes of a standing data description that a later version of Lean no longer compiles, which no record says; and what Lean may do as it compiles, security being set aside for now.

Each opened with `recs-db show ID`:
- `BR-275: A proposal's data descriptions compile, with those that rest on them` and `BR-225: A proposal moves each standing record's edge to what it supersedes`
- `UC-270: Send a proposal`, `UC-271: Agree to a proposal` and `UC-272: Draft a record in its category's form`
- `IO-165: The text of a data description` and `IO-107: A block in a record's text`
- `IO-190 §refused, §error: The service's answer to a record change` and `UI-106: The reply that says why a write rule refused a record change`
- `ADR-169: Hold the write rules in the records service` and `ADR-186 §Consequences: Number each category of record, and proposals, in its own sequence`
- `IO-170: A reification map`

In the knowledge base, the entry on lean. In the code, writer.ex, rules.ex, config.ex and web.ex of service/lib/recs_service/.

# Tasks

Each carried out by a Sonnet agent, since its plan gives the exact scripts, and reviewed, read only, against the records by an Opus agent.

1. What cites UC-243, UC-268 and UC-156 cites `UC-270: Send a proposal`, `UC-271: Agree to a proposal` and `UC-272: Draft a record in its category's form`. Its plan is epic-1-story-1-task-1.md.
2. The service compiles the data descriptions a change bears on, and refuses it where one does not compile. Its plan is epic-1-story-1-task-2.md. It rests on task 1, whose use cases it cites.

The user story's reification checks are in epic-1-story-1-checks.md, left as they were written.
