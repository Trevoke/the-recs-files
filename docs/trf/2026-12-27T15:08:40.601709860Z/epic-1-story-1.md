---
reviewed: f33050f246fc9254d2169d894423d6de8ff01740
---
# Reading list

User story 1 of epic 1. Not in this user story: the model itself, its download and its memory, which are epic 2; and the skills' text, which is epic 3.

Each opened with `recs-db show ID`:
- `BR-280: A search gives up to ten standing records nearest in meaning`, `BR-281: A search finds by its words each record that holds any of them` and `BR-282: No record change waits for a standing record's vector`
- `UI-157: The reply that lists the records a search finds` and `IO-179: recs-db's answer under --json`
- `ADR-217: Keep the standing records' vectors in the records store` and `ADR-216: Embed the records' text with F2LLM-v2-1.7B`
- `UC-279: Find what a proposal changes`, `UC-280: Start the records service` and `UC-281: Agree to a proposal`

In the knowledge base, "A vector of 2,048 numbers takes about 6 KB of a Relate store as INTEGER8 and 22 KB as FLOAT32, and each committed copy holds them all again".

In the code, reads.ex, writer.ex, service.ex and web.ex of service/lib/recs_service/, and cli.ex of recs_db/lib/recs_db/.

# Tasks

Each carried out by a Sonnet agent, since its plan gives the exact scripts, and reviewed, read only, against the records by an Opus agent.

1. What cites the withdrawn records cites their successors. Its plan is epic-1-story-1-task-1.md.
2. The service, given a model, makes and keeps the vectors of the standing records, and answers a search with those nearest in meaning. Its plan is epic-1-story-1-task-2.md. It rests on task 1.
3. recs-db asks for those nearest in meaning and lists them. Its plan is epic-1-story-1-task-3.md. It rests on task 2.

The user story's reification checks are in epic-1-story-1-checks.md, left as they were written.
