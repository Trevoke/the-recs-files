---
reviewed: d9458c665859aa0a4d121d15c46858a638c84f6e
---
# Reading list

User story 1 of epic 2. Each opened with `recs-db show ID`:
- `BR-293: Every attachment a record points to is kept`, `IO-218: An attachment in a record's text`, `ADR-219: Keep each attachment beside the records store, named by its hash` and `ADR-220: Copy the records store with relate clone while the service runs`
- `IO-230: A proposal as sent to the service`, `IO-191: A revision as sent to the service` and `IO-197: The service's answer to a record change`
- `IO-229: A record in a file`, `IO-220: A review file` and `UI-181: The reply that shows a record`
- `BR-309: A file or object not wholly in its form is refused whole` and `UI-125: The reply recs-db gives when it refuses a file`

In the code, change.ex, writer.ex, handles.ex, copy.ex, service.ex and web.ex of service/lib/recs_service/, and record_text.ex, proposal_file.ex and cli.ex of recs_db/lib/recs_db/; in the skills, skills/recs-writing-records/SKILL.md and skills/recs-kickstart/agents-seed.md.

# Tasks

Each carried out by a Sonnet agent of its own, since its plan gives the exact patches and scripts, and reviewed, read only, against the records by an Opus agent of its own.

1. The service keeps each attachment sent beside its records store, writes in the text the name it is kept under, refuses a record that points to one it neither has nor is sent, gives each at its address, and takes those beside the copy when it takes the copy. Its plan is epic-2-story-1-task-1.md.
2. recs-db sends each attachment with its proposal or revision, refuses a file whose attachment is not there or is written as recs-db shows it, and shows each as its address. Its plan is epic-2-story-1-task-2.md. Its tests ask no service; it is of use only with task 1.
3. recs-writing-records says how an image is written in a record, and the seed of AGENTS.md has the command that copies the records store take its attachments. Its plan is epic-2-story-1-task-3.md. It rests on tasks 1 and 2. This system's own AGENTS.md is the record keeper's to agree.

The user story's reification checks are in epic-2-story-1-checks.md, left as they were written.
