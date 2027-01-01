---
reviewed: false
---
# Reading list

User story 1 of epic 1.

Each opened with `recs-db show ID`:
- ADR-223, retired, for the reason its retirement gives; no citation of it is left
- `IO-231: A handle or an identifier in a file`, `DD-63: Identifier` and `UI-185 §5: The reply that shows a record`
- `BR-309: A file or object not wholly in its form is refused whole` and `UI-125: The reply recs-db gives when it refuses a file`
- `IO-224: A proposal file`, `IO-203: A revision file`, `IO-229: A record in a file` and `IO-225: An edge in a record's text`
- `UI-158: The reply the service gives when a start fails`
- `BR-238: A test is removed or loosened only where a record it cites was withdrawn`

In the code, cites/1 of recs_db/lib/recs_db/record_in_file.ex and item/2 of recs_db/lib/recs_db/proposal_file.ex; resolve/2 of service/lib/recs_service/reads.ex, which finds a record by the identifier it had and stays; and service/lib/recs_service/ordering.ex.

# Tasks

Each carried out by a Sonnet agent of its own, since its plan gives the exact patches and scripts, and reviewed, read only, against the records by an Opus agent of its own.

1. The migration's code is gone, a file names a record by a handle or its one identifier, and the service answers each read as it did. Its plan is epic-1-story-1-task-1.md, on the branch trf-2027-01-01-migration-over.
2. Each citation in service/ and recs_db/ of UI-181, IO-201 and ADR-223 names the record that stands. Its plan is epic-1-story-1-task-2.md, on the same branch. It rests on task 1.
3. The skills' map cites what stands. Its plan is epic-1-story-1-task-3.md, on the branch trf-2027-01-01-migration-over-skill. It rests on neither: tasks 1 and 2 touch service/ and recs_db/ alone, and task 3 touches neither. It can be carried out at the same time, and its branch is then merged into trf-2027-01-01-migration-over.

The user story's reification checks are in epic-1-story-1-checks.md, left as they were written.

# After the merge

docs/reification-code.version and docs/reification-skills.version take the version 2027-01-01T01:12:44.056968729Z once the reification checks have run on the merged reification and the report is given, as `UC-219 §6: Bring the reification up to the standing records` has it and recs-finishing-a-development-branch does it: no task here writes them. The live service runs the code without the migration only once it is started again on the merged code, and recs-db points at the line only once it is built again. No skill's text changes, so none is installed.
