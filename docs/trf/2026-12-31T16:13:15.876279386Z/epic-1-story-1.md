---
reviewed: false
---
# Reading list

User story 1 of epic 1.

Each opened with `recs-db show ID`:
- `ADR-228: Read what recs-db is called with by OptionParser's rules`, `UI-183: The reply recs-db gives when it is called wrongly` and `UI-184: The reply recs-db gives when the service cannot be reached or fails`
- `BR-266: --service names the service's place for one call of recs-db`, `IO-182: Exit statuses and streams of recs-db` and `IO-213: A time given to recs-db`
- `BR-238: A test is removed or loosened only where a record it cites was withdrawn`

In the knowledge base, "OptionParser turns an option off in two spellings no list of options gives, and keeps the last of one given twice".

In the code, main.ex and the first 200 lines of cli.ex, of recs_db/lib/recs_db/.

# Tasks

Each carried out by a Sonnet agent of its own, since its plan gives the exact patches and scripts, and reviewed, read only, against the records by an Opus agent of its own.

1. recs-db reads its options, and names what is wrong, as the records say. Its plan is epic-1-story-1-task-1.md.
2. Each citation of UI-169 and UI-151 names the record that stands, and the superseded entry of the knowledge base goes. Its plan is epic-1-story-1-task-2.md. It rests on task 1, which adds citations that stand already.

The user story's reification checks are in epic-1-story-1-checks.md, left as they were written.

# After the merge

docs/reification-code.version and docs/reification-skills.version take the version 2026-12-31T16:13:15.876279386Z once the reification checks have run on the merged reification and the report is given, as `UC-219 §6: Bring the reification up to the standing records` has it and recs-finishing-a-development-branch does it: no task here writes them. First see that `recs-db since 2026-12-31T16:13:15.876279386Z` finds that no record stands at one version and not the other.
