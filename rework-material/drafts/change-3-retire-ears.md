# Change 3: retire ADR-20261015-p3cx: Feature records are written in EARS (done)

Reason:

> Feature records are no longer drafted, and each standing one dissolves into the records of other kinds that carry it, so no record is written in EARS.

Retired (record keeper, 2026-11-28) in the records database at stamp 2026-11-28T21:08:24.606156560Z, with the reason above, by `recs-db retire` (no dry run exists for a retirement). The 14 feature records in `docs/` still stand in EARS until each dissolves, use case by use case.

Checked on a throwaway store (loaded from `docs/`, then `ul-abandoned.json`, change 1 and change 2 proposed and accepted, then `ADR-20261015-p3cx` retired with this reason): `check form` of `use-cases/create/create-a-record.json` (now `use-cases/change-the-standing-records/change-the-standing-records.json`) passed (exit 0); the Create draft does not cite `p3cx`. The standing store was not used for the dry run.
