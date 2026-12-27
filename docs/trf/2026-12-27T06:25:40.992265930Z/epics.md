The reification is brought up to the records standing at 2026-12-27T06:25:40.992265930Z, which moved while the epics of docs/trf/2026-12-27T06:10:37.369041517Z/epics.md were being planned and carried out. That folder keeps its work, on the branch trf-2026-12-27-retired-record; this one goes on beside it from congruence at 2440157f, and its first task waits for that branch to be merged. The records TRF-259 brought: `BR-275: A proposal's data descriptions compile, with those that rest on them`, which is new; `UC-270: Send a proposal`, which supersedes UC-243; `UC-271: Agree to a proposal`, which supersedes UC-268; and `UC-272: Draft a record in its category's form`, which supersedes UC-156.

What the successors change: each cites BR-275 in its business rules, UC-270 at 2b1, UC-271 at 5b1 and UC-272 at 2b. Every section of each has the same key and says the same as before.

The places that cite a withdrawn record, plans under docs/trf and what rework.org, rework-material/ and .claude/skills/ hold left out, at 2440157f:
- UC-243: 28 lines of service/, 78 of recs_db/, 1 of README.md and 16 rows of docs/reification-skills-map.csv.
- UC-268: 31 lines of service/, 14 of recs_db/, 1 of README.md, 32 rows of docs/reification-skills-map.csv and 1 line of skills/skill-flow.dot.
- UC-156: 26 rows of docs/reification-skills-map.csv and 1 line of skills/skill-flow.dot.

No skill's text names one of the three.

No skill's text needs a change: skills/recs-writing-records/references/data-description.md says that the block compiles and that the record keeper is shown one that does not, and SKILL.md, at its 8, gives each business rule that refused a proposal and what it found, whichever it is.

The epics, in order:

1. A proposal, a revision or an agreement that would leave a data description that does not compile is refused, each such data description named with what Lean says of it, for `BR-275: A proposal's data descriptions compile, with those that rest on them`, and what cites the three withdrawn use cases cites those that stand. The service compiles with the Lean at one place in its own directory, held in RecsService.Config alone; where there is none, a change that needs it is answered 503 with why, as `IO-190 §error: The service's answer to a record change` gives, and every other change goes through. Its one user story's reification checks, in epic-1-story-1-checks.md, are the epic's.

A later epic, not planned here, as the records for it are being drafted:

2. The service fetches Lean at its first start, at the version its release pins, into its own directory, and refuses to start where it cannot. It rests on epic 1, and puts Lean where that epic looks for it, or changes the one place that says where. Until it is carried out, a service has Lean only where whoever starts it puts it there or sets RECS_LEAN_BIN.

Left for the record keeper's word on security, and not built: Lean runs what a data description's `#eval` holds as it compiles, with what the service may do.
