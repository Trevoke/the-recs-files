# Retire sweep

Ruling: rework.org, "Open items from the skills analysis, 2026-12-08", the Sweep bullet.

Found: `./recs-db cited-by UL-54` gives ADR-88 (Context, Decision, Consequences) and
ADR-111 (Consequences); `./recs-db search sweep` / `sweeps` / `swept` / `sweeping` find
only those two besides UL-54. No open proposals. `cited-by ADR-88` and
`cited-by ADR-111` are empty, so the proposal carries no `* Move`.

Changes:
- Retire `UL-54: Sweep` (Record management), reason from the ruling.
- `ADR-88: A plan keeps the citations it was written with`: "A sweep repoints..." ->
  "Bringing the reification in line with a change repoints..."; Decision "when a sweep
  runs" -> "when the reification is brought in line with a change"; "Every sweep skips
  plans" -> "Bringing the reification in line with a change skips plans". Edges carried,
  UL-54 dropped, UL-81 added from each section. No "new plan" rule added.
- ADR-111 (the migration): "so that a sweep outside the records reads them" -> "so that
  the citations outside the records can be brought in line from them"; "left to sweeps"
  -> "brought in line later". Every edge carried (including the whole-record USES
  UL-78), UL-54 dropped; no new edge.

Wording choice: `UL-81: Reification` names the work, not an act, so the successors say
"bringing the reification in line with a change" rather than "a reification brings the
project in line". ADR-111 says "outside the records" in plain words, since what it
covers (plans, docs) is wider than the reification.

`./recs-db check form`: "The change would be applied; nothing was written."
