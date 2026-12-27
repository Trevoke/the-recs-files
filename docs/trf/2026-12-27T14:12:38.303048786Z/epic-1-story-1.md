---
reviewed: 326d9d859b6414433c82921b0ea4d94f1943584c
---
# Reading list

User story 1 of epic 1. Not in this user story: what the agent says, which is epic 2; and recs-db's plain reply to a malformed change, which no record gives.

Each opened with `recs-db show ID`:
- `IO-197: The service's answer to a record change`, `UI-156: The reply recs-db gives when the service refuses a record change` and `BR-278: recs-db points the service's refusal at the named record's heading`
- `UC-278: Send a proposal`, `UC-276: Agree to a proposal` and `UC-277: Abandon a proposal`
- `SG-28: Citation`, `SG-31: A record name in a reply recs-db gives` and `SG-34: A proposal named in a reply`
- `BR-209: A successor replaces only a standing record`, `BR-210: A proposal retires only a standing record`, `BR-213: An abandoned record keeps its text and its identifier`, `BR-223: No citation joins a missing record or section`, `BR-229: A file or object not wholly in its form is refused whole`, `BR-264: A record change names only what the records store holds`, `ADR-176: Every change to what an accepted record says supersedes it` and `ADR-186: Number each category of record, and proposals, in its own sequence`, whose titles needed care, as inferences 593 to 597 say

In the code, rules.ex, data_descriptions.ex and proposals.ex of service/lib/recs_service/, the files of service/priv/rules/, and cli.ex of recs_db/lib/recs_db/.

# Tasks

Each carried out by a Sonnet agent, since its plan gives the exact scripts, and reviewed, read only, against the records by an Opus agent.

1. What cites the withdrawn records cites their successors. Its plan is epic-1-story-1-task-1.md.
2. The service gives, beside each write rule's name, the title of what it holds, once for each business rule the change breaks. Its plan is epic-1-story-1-task-2.md. It rests on task 1.
3. recs-db gives each rule by that title, each record by its record name and each thing found on one line. Its plan is epic-1-story-1-task-3.md. It rests on task 2.

The user story's reification checks are in epic-1-story-1-checks.md, left as they were written.
