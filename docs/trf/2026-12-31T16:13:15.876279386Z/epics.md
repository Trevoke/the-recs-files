The reification is brought up to the records standing at 2026-12-31T16:13:15.876279386Z. It follows them at 2026-12-28T00:04:06.585141094Z now, in both reification modalities, skills and code. TRF-286 is all there is since:

- `ADR-228: Read what recs-db is called with by OptionParser's rules` is new.
- `UI-183: The reply recs-db gives when it is called wrongly` supersedes UI-169. What UI-169 §1 said is now §2, and what its §2 said is §1. The other sections kept their places.
- `UI-184: The reply recs-db gives when the service cannot be reached or fails` supersedes UI-151. Each section kept its place.

What they change in recs-db:
- `--no-json` and `--json=false` turn an option off, where each was refused; so for each option that takes no value. `--no-dry-run` on propose sends the proposal.
- `--service` given twice names the last place, where it named the first.
- `--service` after a bare `--` is an argument, where it named the place.
- A check is named by its two words: `check form was given the wrong arguments.` `check` alone, and `check shw`, are commands recs-db does not read.
- The order of what is said first is as it was, and so is what UI-184 §1 now says of a closed connection, of no answer in time and of a redirect: tests hold both.

The epics, in order:

1. recs-db reads what it is called with by OptionParser's rules, and each citation names a record that stands: ADR-228, UI-183 and UI-184.

It has one user story, whose reification checks, in epic-1-story-1-checks.md, are the epic's.
