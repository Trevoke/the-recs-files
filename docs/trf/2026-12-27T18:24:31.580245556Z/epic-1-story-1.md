---
reviewed: 801480a26c7563ab349cd33b6571830f3b32aeb9
---
1. recs-db refuses, as called wrongly, a version that is a day of the year, or a week, its year does not have, in place of the service's 500: `UI-126 §3: The reply recs-db gives when it is called wrongly`, `IO-182 §2: Exit statuses and streams of recs-db`.
2. recs-db leaves the mode of a proposal or a revision file it writes the identifiers into: `BR-221: recs-db writes the identifiers the service drew into the file`. A link is replaced by a file, as now.
3. The service says that a revision names a record once, where it was told that a record it both replaces and removes is Abandoned: `IO-203: A revision file`, `IO-191: A revision as sent to the service`, `BR-229: A file or object not wholly in its form is refused whole`.
4. recs-db runs from the root of the repository, and from every folder of it.
5. recs-systematic-debugging has a failing reification check run again on a records store of its own: `BR-247: Reification checks run on a records store of their own`.
6. The read of the latest version cites no decision on where a version is taken from, and what Relate sends is called a row: `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`.
7. README.md, CONTRIBUTING.md and packaging/build.mjs say system: `UL-118: System`. It comes last, and again after a merge, as other branches change README.md.

Each task stands alone and may be carried out in any order. Tasks 3 and 6 are in service/, and touch neither the start nor the vectors; task 6 changes one line of reads.ex and a comment and a test's name in relate_test.exs, both of which trf-2026-12-27-search-model changes at other lines.

The user story's reification checks are in epic-1-story-1-checks.md, and are the epic's.
