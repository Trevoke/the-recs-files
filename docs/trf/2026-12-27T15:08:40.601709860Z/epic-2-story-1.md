---
reviewed: cbbafde7ae018d005de3d0feeb07fb2612a386f7
---
# Reading list

User story 1 of epic 2. Not in this user story: the skills' text and this system's AGENTS.md, which are epic 3; the live service; and any release.

Each opened with `recs-db show ID`:
- `ADR-216: Embed the records' text with F2LLM-v2-1.7B`, `ADR-217: Keep the standing records' vectors in the records store` and `ADR-218: Read each text in pieces of up to 256 tokens to make its vector`
- `BR-280: A search gives up to ten standing records nearest in meaning`, `BR-283: The service starts only where the memory its model takes is free` and `BR-284: No record change waits for a standing record's vector`
- `UC-282: Start the records service`, `UI-158: The reply the service gives when a start fails`, `UI-153: The reply the service gives when it fetches what its binary does not carry` and `IO-185: Exit status and stream of a start that fails`
- `ADR-213: Fetch what the service's binary does not carry at its first start`, `ADR-214: Carry Relate inside the service's binary` and `IO-198: The files of a release of the recs files`
- `UI-157: The reply that lists the records a search finds` and `UI-151: The reply recs-db gives when the service cannot be reached or fails`

In the knowledge base, the entries whose titles name F2LLM-v2-1.7B, EXLA, a text's memory, the service's model, and a pool of two connections.

In the code, vectors.ex, service.ex, fetch.ex and config.ex of service/lib/recs_service/; and packaging/.

# Tasks

Each carried out by a Sonnet agent, since its plan gives the exact scripts, and reviewed, read only, against the records by an Opus agent. Each rests on the one before.

1. What cites the withdrawn records cites their successors. Its plan is epic-2-story-1-task-1.md.
2. What epic 1's reviews left: a vector that is none, or that no one waits for any more, holds up nothing; a read that fails says why; and many searchers at once wait their turn. Its plan is epic-2-story-1-task-2.md.
3. The service can read a text with a model, in pieces, and make its one vector. Its plan is epic-2-story-1-task-3.md.
4. The service has F2LLM-v2-1.7B: its start sees that the memory is free, fetches the model, loads it and searches with it. Its plan is epic-2-story-1-task-4.md.
5. The binary carries what runs the model, README and the release's text say what it takes, and tests run the binary, one of them with the model itself. Its plan is epic-2-story-1-task-5.md.

Tasks 3 and 4 leave the binary unable to be built until task 5 is carried out: no release is made in between, and the epic is merged whole.

The user story's reification checks are in epic-2-story-1-checks.md, left as they were written. The model itself is run by them, by the last steps of task 5, and by nothing else: one service with it at a time, held to 8 threads.
