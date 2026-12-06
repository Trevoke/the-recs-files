# Proposal: keep the history of edge moves in a decision of its own (accepted)

Record keeper, 2026-12-05: "draft the split"; agreed as drafted, 2026-12-06.
Proposed at 2026-12-06T13:09:00.103358136Z, accepted at 2026-12-06T13:09:08.714136049Z.
It breaks the loop the migration's moves would close among ADR-20261204-15qf,
ADR-20261205-70qm and ADR-20261205-rpn5 (BR-20261203-6c5x).

- `proposal.org`: the draft as agreed.
- `history-split.json`: the same two records as sent: ADR-20261206-2kbq
  (supersedes ADR-20261205-70qm) and ADR-20261206-821z, new.

Moves of edges the proposal holds, to the history successor (the live service
does not move edges; the migration replays them):
- ADR-20261205-w0s5 Consequences, 70qm §Consequences → 2kbq §Consequences
- ADR-20261204-15qf Context, 70qm §Decision → 2kbq §Decision (after the edge-move proposal's move from w8q6)
- ADR-20261204-15qf Consequences, 70qm §Consequences → 2kbq §Consequences (same)
- ADR-20261203-t91j Context, 70qm §Decision → 2kbq §Decision (same)
