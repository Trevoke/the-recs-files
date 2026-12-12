# Notes: the version kept where no record differs; examples that name no plan

One proposal, `proposal.org`, source record `?uc-205`: successors of
`UC-205: Bring the reification up to the standing records`,
`UI-104: The reply that names each place citing a withdrawn record` and
`SG-39: A withdrawn record's citation`, and 2 moved edges of 2 records.
Nothing is new, nothing is retired, no term is new. Each successor's title is
its record's; its edges are its record's as they stand, but UI-104's cites
edge to SG-39, which goes to `?sg-39`, and ?ui-104's two new edges: cites
`IO-170` and uses `UL-113` (Reification map), from its §3.

The direction: rework.org, "On the recs-finding-the-change plan",
2026-12-12, (2) and (3); "On the version-up draft", 2026-12-12, (1) and
(2): 3b1 reads "continue at 6", and ?ui-104 names a place found only
through a reification map's row by its file and lines.

## ?uc-205, the line changed

- 3b1: "...at the version it is brought up to; the use case succeeds." →
  "...at the version it is brought up to; continue at 6."

Step 6 keeps the version brought up to (the latest, or the one named at 1a,
as 1a1 gives "at 3 and 6"). Every other line is the store's, word for word.

The success guarantee at each success: the use case now succeeds only after
6. By the main path, 5 reifies the change (`UC-207`, checked by its 8 and 11)
and 6 keeps the version. By 3b1, no record stands at the earliest version
kept and not at the target, or the other way: the reification already does
what the records at the target say, as checked when the earliest version was
kept (the minimal guarantee keeps a version only once the reification follows
it), cites no record withdrawn by then, as none was withdrawn between the two,
and 6 keeps the target in every modality's version file. A later version kept
by another modality lies between the two (3c refuses a named version earlier
than any kept; the latest is no earlier than any kept), so nothing differs
for it either. 3a1 and 3c1 go back to 3; 5a1 fails.

## ?ui-104 and ?sg-39, the lines changed

The places are ones `ADR-194 §Decision` lets `UC-207 §1` find: code, a test,
a skill. No plan file.

?ui-104:
- `` `docs/plans/fines.md` cites `EX-36: Loan` ... `` → `` `src/fines.py` cites ... ``
- `` `docs/plans/receipts.md` cites `EX-16: ...` `` → `` `tests/test_receipts.py` cites ... ``
- `` `docs/plans/lending.md` says "loan" ... `` → `` `AGENTS.md` says "loan" ... ``
  (not the renew-a-loan skill: `IO-170`'s example row finds its line 3 for
  EX-36, which §3 would name by its lines)
- `[[SG-39]]` → `[[?sg-39]]`
- new §3, after §2 (§1 and §2 keep their keys): "3. Where the place is lines
  of a skill or AGENTS.md, which carry no citation, found only through a row
  of a [[UL-113][reification map]], say '`[file]` lines [first]–[last] cite
  [citation of the withdrawn record].', or, where the row's first and last
  are one line, '`[file]` line [first] cites [citation of the withdrawn
  record].', with the file, the lines, and the record and section the row
  gives, as [[IO-170]] gives the row." (the one-line form: rework.org, "On
  the version-up draft, second pass")
- new example, before the one where no place is found, from `IO-170`'s row
  `EX-3,4,skills/renew-a-loan/SKILL.md,12,15`:
  "Example, where the place is lines found only through a row of a
  reification map:" then `` `skills/renew-a-loan/SKILL.md` lines 12–15 cite
  `EX-3 §4: Renew a loan`, which no longer stands: it was superseded by
  `EX-15: Renew a loan for a fixed period`, and no section of it carries what
  §4 carried. `` and "- §4: the borrower renews a loan by telephone"

`?sg-39` takes no line for a place found through a map's row: its examples
show how a withdrawn record's citation is written, and §3's line writes it the
same way; how the place is named is ?ui-104's.

?sg-39 (Recommended and Not recommended alike):
- `` `docs/plans/lending.md` `` → `` `src/lending.py` `` (3 lines)
- `` `docs/plans/fines.md` `` → `` `src/fines.py` `` (1 line)
- `` `docs/plans/receipts.md` `` → `` `tests/test_receipts.py` `` (2 lines)

Every record named is a made-up one of the knowledge base (EX-3, EX-15,
EX-16, EX-36, EX-46, EX-47), as `ADR-200 §Decision` gives. No other standing
record names `docs/plans` (`recs-db search docs/plans`: SG-39, UI-104 only).

## The moves

2 edges (`needed 2 held 2 missing 0 extra 0`), both CITES: UC-207 §2 to
`?ui-104`; SG-38 to `?sg-39`. UC-205 has no edge into it.

## Reached from a use case

`?uc-205` is of level User goal and leads to itself; it calls `UC-207`, whose
§2 cites `?ui-104`, which cites `?sg-39` and `IO-170`; `SG-38` cites `?sg-39`
too.

## The file

No `#+PROPOSAL` line and no `:IDENTIFIER:` lines: the proposal is not yet
sent.
