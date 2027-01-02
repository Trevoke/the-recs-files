---
reviewed: false
---
# Reading list

User story 1 of epic 1.

Each opened with `recs-db show ID`:
- `UI-186: The reply the service gives as it starts`, `UI-187: The reply the service gives when nothing names its records store's folder` and `UC-313: Start the records service`
- `UI-158: The reply the service gives when a start fails`, `IO-187: The file that names the service's place` and `IO-212: Exit status and stream of a start that fails`
- `UI-185: The reply that shows a record` and `ADR-192: Hold each proposal as a node, agreed to or abandoned whole`
- `BR-275: A proposal's data descriptions compile, with those that rest on them`, `UI-162: The reply that says which data descriptions Lean does not compile`, `IO-197: The service's answer to a record change` and `UI-184: The reply recs-db gives when the service cannot be reached or fails`
- `UC-309: Start a system's records from its reification`, `UC-307: Draft a record in its category's form`, `BR-291: The agent stops only for what it can't settle itself` and `BR-226: No chain of up to eleven edges leads back to its start`

In the code, start/2 of service/lib/recs_service/application.ex; loaded/1 and bandit/4 of service.ex; compile/2 of lean.ex, and its two callers in data_descriptions.ex; show/3 of reads.ex; and await_service/5 of service/test/support/relate_case.ex.

# Tasks

Each carried out by a Sonnet agent of its own, since its plan gives the exact patches and scripts, and reviewed, read only, against the records by an Opus agent of its own.

1. The service says that it loads the model and last where it answers, names recs-kickstart where no records store is named, names a record's proposals as of any version, and tells of a Lean that compiles nothing. Its plan is epic-1-story-1-task-1.md, on the branch trf-2027-01-01-start-says.
2. Each citation in service/, packaging/ and docs/knowledge-base/ of UC-308, UI-182 and UI-135 names the record that stands, README.md says what a start says, and the binary's own test reads it. Its plan is epic-1-story-1-task-2.md, on the same branch. It rests on task 1.
3. The skills' text, and the map of it. Its plan is epic-1-story-1-task-3.md, on the branch trf-2027-01-01-start-says-skill. It rests on neither, and goes side by side with them.

Once TRF-289 is merged, each branch takes congruence in, and then the skill branch is merged into the other. Task 2's step 2 is run again after that, as task 2's step 6 says: a citation TRF-289 wrote or moved is then brought along.
