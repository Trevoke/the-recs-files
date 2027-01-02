---
reviewed: false
---
# Reading list

User story 1 of epic 1.

Each opened with `recs-db show ID`:
- `UC-310: Send a proposal`, `UC-311: Agree to a proposal`, `DD-68: Proposed record` and `DD-67: Edge`
- `BR-309 §8: A file or object not wholly in its form is refused whole`, `BR-316 §8: A file or object is read in any case or order only where this rule says`, `BR-310: recs-db does not send a file twice` and `BR-291: The agent stops only for what it can't settle itself`
- `IO-197 §malformed: The service's answer to a record change`, `UI-170 §8: The reply recs-db gives when the service refuses a record change` and `UI-125: The reply recs-db gives when it refuses a file`
- `IO-204: The text of an architectural decision` and `IO-181: The text of an I/O record`

In the code, proposed_record/3 and move_pairing_errors/4 of service/lib/recs_service/change.ex, places/2 to entry_key/1 of service/lib/recs_service/edge_moves.ex, and form("ADR", …) of recs_db/lib/recs_db/record_text.ex.

# Tasks

Each carried out by a Sonnet agent of its own, since its plan gives the exact patches and scripts, and reviewed, read only, against the records by an Opus agent of its own.

1. The service refuses an edge held twice and finds an entry on its own line; recs-db refuses an architectural decision with nothing under a heading. Its plan is epic-1-story-1-task-1.md.
2. Each citation in service/ and recs_db/ of UC-304 and UC-302 names the record that stands. Its plan is epic-1-story-1-task-2.md. It rests on task 1.
3. recs-writing-records has the agent put a refused file right once, and the skills' map, the skill flow and README.md cite what stands. Its plan is epic-1-story-1-task-3.md. It rests on neither: tasks 1 and 2 touch service/ and recs_db/ alone, and task 3 touches neither. It can be carried out at the same time, in a worktree of its own on a branch off this one, which is then merged into this one.

No citation of DD-66 is in the reification.

The user story's reification checks are in epic-1-story-1-checks.md, left as they were written.

# After the merge

docs/reification-code.version and docs/reification-skills.version take the version 2026-12-31T17:23:21.884917385Z once the reification checks have run on the merged reification and the report is given, as `UC-219 §6: Bring the reification up to the standing records` has it and recs-finishing-a-development-branch does it: no task here writes them. The live service refuses an edge held twice only once it is started again on the merged code, and an agent follows the new text only once recs-writing-records is installed.
