The reification is brought up to the records standing at 2027-01-01T01:12:44.056968729Z. It follows them at 2026-12-31T23:41:24.809922315Z now, in both reification modalities, skills and code. TRF-289 is all there is since:

- ADR-223, "Migrate the records once, in place", is retired, by the reason its retirement gives: "No record is to be migrated again, and its code is removed."
- `IO-231: A handle or an identifier in a file` supersedes IO-201. An identifier is its prefix, "-" and its number alone; the earlier one, its prefix, a date and four characters, is no identifier of a file.
- `UI-185: The reply that shows a record` supersedes UI-181. §5 cites ADR-223 no longer; no section says anything else than it did.

TRF-290, accepted after it, is not in this version and has a change of its own.

What they change:
- The code that migrated the records goes, with its tests: two modules, two mix tasks, five test files and their support. Nothing the service runs calls it.
- recs-db refuses a file that names a record by an earlier identifier, at its line, wherever a file names a record. The service finds such a name out of its form wherever a change gives one; it refused such a change before, as naming no standing record.
- What a person asks for by an earlier identifier is answered as it was, for `UI-185 §5: The reply that shows a record`: 369 records, all withdrawn, hold the one they had. So are they shown, and so is their text.
- A records store that holds sections in the earlier shape is refused as before, and the reply no longer names a mix task that is gone.

The epics, in order:

1. The migration of the records is over: the retirement of ADR-223, IO-231 and UI-185.

It has one user story, whose reification checks, in epic-1-story-1-checks.md, are the epic's.
