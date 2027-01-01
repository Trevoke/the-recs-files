---
reviewed: false
---
# Reading list

User story 1 of epic 1.

Each opened with `recs-db show ID`:
- `BR-323: A proposal moves each standing record's edge to what it supersedes`, `BR-324: recs-db refuses a file that shows it would break an invariant` and `UC-312: Send a proposal`
- `DD-67: Edge`, `DD-68 §v4: Proposed record` and `BR-316 §8: A file or object is read in any case or order only where this rule says`
- `ADR-191: Keep a node for each move of an edge` and `ADR-225: Move an edge to a superseded record's successor, in place`
- `BR-322: A read with Cypher finds only records that stand, unless asked for all`
- `UI-125: The reply recs-db gives when it refuses a file`, `UI-170 §8: The reply recs-db gives when the service refuses a record change` and `BR-291: The agent stops only for what it can't settle itself`

In the code, shift_edge/2 of service/lib/recs_service/proposals/moves.ex; undo/4 of service/lib/recs_service/edge_moves.ex, and its two callers, turned/5 and stood_then/4, in service/lib/recs_service/reads.ex; handle_fault/1 of recs_db/lib/recs_db/record_in_file.ex, and read/1 and read_revision/1 of recs_db/lib/recs_db/proposal_file.ex.

# Tasks

Each carried out by a Sonnet agent of its own, since its plan gives the exact patches and scripts, and reviewed, read only, against the records by an Opus agent of its own.

1. The service holds once the edges a proposal's moves make the same, and reads both back; recs-db refuses an edge given twice at its line. Its plan is epic-1-story-1-task-1.md, on the branch trf-2026-12-31-edge-held-once.
2. Each citation in service/ and recs_db/ of BR-321, BR-300 and UC-310 names the record that stands. Its plan is epic-1-story-1-task-2.md, on the same branch. It rests on task 1.
3. recs-writing-records has the agent put right once what the service finds out of its form, and the skills' map and README.md cite what stands. Its plan is epic-1-story-1-task-3.md, on the branch trf-2026-12-31-edge-held-once-skill. It rests on neither: tasks 1 and 2 touch service/ and recs_db/ alone, and task 3 touches neither. It can be carried out at the same time, and its branch is then merged into trf-2026-12-31-edge-held-once.

The user story's reification checks are in epic-1-story-1-checks.md, left as they were written.

# After the merge

docs/reification-code.version and docs/reification-skills.version take the version 2026-12-31T23:41:24.809922315Z once the reification checks have run on the merged reification and the report is given, as `UC-219 §6: Bring the reification up to the standing records` has it and recs-finishing-a-development-branch does it: no task here writes them. The live service holds the edges once only once it is started again on the merged code, recs-db points at the line only once it is built again, and an agent follows the new text only once recs-writing-records is installed.
