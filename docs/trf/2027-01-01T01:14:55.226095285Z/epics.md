The reification is brought up to the records standing at 2027-01-01T01:14:55.226095285Z. It follows them at 2026-12-31T23:41:24.809922315Z now, in both reification modalities, skills and code. Two proposals were accepted since:

- TRF-289, at 2027-01-01T01:12:44.056968729Z: ADR-223 retired, `UI-185: The reply that shows a record` and `IO-231: A handle or an identifier in a file` in place of UI-181 and IO-201. It is planned in docs/trf/2027-01-01T01:12:44.056968729Z/, and is merged first; the places that cite those three are its own.
- TRF-290, at 2027-01-01T01:14:55.226095285Z: `UI-186: The reply the service gives as it starts` supersedes UI-182, `UI-187: The reply the service gives when nothing names its records store's folder` supersedes UI-135, and `UC-313: Start the records service` supersedes UC-308. It is planned here.

What TRF-290 changes:
- UI-186: that the model is loaded (§3), and last where the service answers, are new. Its §1 and §2 are those of UI-182.
- UI-187: the line ends with what starts the records of a system that keeps none.
- UC-313: its §3 says that the model is loaded, its §4 where the service answers. Every section keeps its key.

Agreed with it, and resting on records that stand:
- `UI-185 §3: The reply that shows a record` and `ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole`: a record shown as of a version names its proposals, as they are now.
- `IO-197 §error: The service's answer to a record change` and `UI-184: The reply recs-db gives when the service cannot be reached or fails`: a Lean that compiles nothing is the service failing.
- `UC-309 §7, §10: Start a system's records from its reification`, `UC-307 §2a1, §2a2: Draft a record in its category's form`, `BR-291: The agent stops only for what it can't settle itself` and `BR-226: No chain of up to eleven edges leads back to its start`: the findings of the kickstart trial, in skill text.

The epics, in order:

1. Whoever starts a system's records reads what the start waits on and where it answers, and is asked only what they must be: UI-186, UI-187, UC-313, and the records agreed with them.

It has one user story, whose reification checks, in epic-1-story-1-checks.md, are the epic's.
