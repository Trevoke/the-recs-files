# Change 3: retire ADR-20261015-p3cx: Feature records are written in EARS (draft, not sent)

Reason:

> Feature records are no longer drafted, and each standing one dissolves into the records of other kinds that carry it, so no record is written in EARS.

No dry run exists for a retirement; the reason was checked by hand against `retirement_gives_reason.cypher` (non-empty after trim) and `status_move.cypher` (Accepted -> Retired is allowed). See the question in the report on whether to retire now.
