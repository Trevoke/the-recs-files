The reification is brought up to the records standing at 2026-12-27T20:00:17.571217205Z, but for the last of the proposals since, TRF-282. The versions before are planned in docs/trf/2026-12-27T18:31:03.559922832Z/ (merged) and docs/trf/2026-12-27T19:03:52.855422930Z/ (what recs-db lists, reads and says). This folder goes on from congruence at 0f552f5e.

The records since, in the three proposals it reifies, each by the record that stands since TRF-282:
- TRF-279: `BR-292: Each interest of a use case serves the vision`, which is new, `IO-216: The text of a use case`, which supersedes IO-205, and `UC-307: Draft a record in its category's form`, which supersedes UC-303, and UC-303 UC-287.
- TRF-280: `IO-228: The text of a business rule`, which supersedes IO-217, and IO-217 IO-209.
- TRF-281: `BR-293: Every attachment a record points to is kept`, `IO-218: An attachment in a record's text` and `ADR-219: Keep each attachment beside the records store, named by its hash`, which are new; and `ADR-220: Copy the records store with relate clone while the service runs`, `IO-220: A review file`, `IO-229: A record in a file`, `IO-230: A proposal as sent to the service`, `UI-181: The reply that shows a record` and `UC-304: Send a proposal`, which supersede, some of them by way of the one TRF-282 renamed, ADR-203, IO-183, IO-199, IO-208, UI-160 and UC-299.

TRF-278 has no plan here, nor TRF-282, which renames Term and moves the most citations: every place that cites a withdrawn record is brought to the one that stands once, in the plans of TRF-282, after this. The lines written here cite the records that stand.

The epics, in order:

1. Each use case is there for the vision, and an example of a business rule says one thing done, by whom: BR-292, IO-216, UC-307 and IO-228. It is small, and waits on nothing.
2. A record can have images: BR-293, IO-218, IO-220, IO-229, IO-230, UI-181, UC-304, ADR-219 and ADR-220. It rests on epic 1 only in that both add a line to recs-writing-records.

Each has one user story, whose reification checks, in epic-1-story-1-checks.md and epic-2-story-1-checks.md, are the epic's.

Where this meets the branches beside it:
- trf-2026-12-27-search-model is merged first. The patches were made on it at a19aaa4b, which holds congruence at 0f552f5e: it changes service.ex, web.ex, writer.ex and copy.ex beside the lines these change.
- trf-2026-12-27-reads, not carried out when this was written, changes recs-db's cli.ex, the service's web.ex and the seed at other lines. Either may come first; the second merges congruence before it begins, and applies its patches with --3way.
- What TRF-282 moves comes after both.
git cannot merge the map: the side that holds more is taken, and the script of a task here that adds rows is run on it.

AGENTS.md of this system gives the command that copies the records store. Until its line is agreed to by the record keeper and changed, a copy holds no attachment; no record points to one yet.
