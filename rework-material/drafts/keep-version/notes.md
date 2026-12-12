# Notes: the version kept per reification modality, and the reification map

One proposal, `proposal.org`, source record `?uc-203`: four successors
(`?uc-203`, `?uc-202`, `?uc-196`, `?uc-201`) and one new I/O record,
`?io-map: A reification map`. Nothing is retired, no term is new.

The direction: rework.org, "On the skill flow" (1), and "On the plan for
recs-writing-records and the version" (2) and (4), record keeper 2026-12-11.

## Which records say the version is kept in AGENTS.md

`recs-db search AGENTS.md`, and `search last followed`, over the standing
records, each hit opened:

- `UC-202: Bring the reification up to the standing records`: §3a, §5. Its
  minimal guarantee does not name AGENTS.md and is unchanged.
- `UC-196: Start a system's records from its reification`: §7 and its success
  guarantee.
- `UC-203: Reify a change to the system`: this draft's own §5, §5a.
- Not changed: `ADR-171: The recs files live apart from any system that uses
  them` keeps "each system's facts" in AGENTS.md and names no version;
  `UC-159: Read the system's reification modalities` reads the modalities, not
  the version, from AGENTS.md; `ADR-179`, `ADR-182`, `ADR-138`, `ADR-175`,
  `SG-39`, `UI-104` name AGENTS.md for other things.

## The successors, each line changed

Every other line is the store's, word for word. `[modality]` is written as the
ruling writes it.

### ?uc-203 (UC-203)

- (none) → `5. The [[UL-110][agent]] keeps the [[UL-71][version]] of the [[UL-141][records]] in the [[UL-118][system's]] docs/reification-[modality].version of each of its [[UL-120][reification modalities]] as the one the [[UL-137][reification]] last followed.` (word for word ?uc-202 §5)
- (none) → `5a. No [[UL-71][version]] is kept in the [[UL-118][system's]] docs/reification-[modality].version of one of its [[UL-120][reification modalities]] as the one the [[UL-137][reification]] last followed, or the one kept is not the latest version of the [[UL-141][records]] before the change's [[UL-103][record changes]]:`
- (none) → `    5a1. The [[UL-110][agent]] keeps no [[UL-71][version]] in that file, and keeps it in each other one as 5 gives; the use case succeeds.`
- Minimal guarantee: `..., and no change to the reification rests on a record that does not stand.` → `..., no change to the reification rests on a record that does not stand, and the version the reification last followed is unchanged until the reification follows each record accepted or withdrawn after it.` (UC-202's clause, word for word)
- Step 4 calls `?uc-201` in place of UC-201.
- Success guarantee unchanged; 5a1 tells the record keeper nothing (held for
  the record keeper's ruling).

### ?uc-202 (UC-202)

- `3a. No [[UL-71][version]] is kept in the [[UL-118][system's]] AGENTS.md as the one the [[UL-137][reification]] last followed:` → `3a. No [[UL-71][version]] is kept in the [[UL-118][system's]] docs/reification-[modality].version of one of its [[UL-120][reification modalities]] as the one the [[UL-137][reification]] last followed:`
- `5. The [[UL-110][agent]] keeps the [[UL-71][version]] of the [[UL-141][records]] in the [[UL-118][system's]] AGENTS.md as the one the [[UL-137][reification]] last followed.` → `5. ... in the [[UL-118][system's]] docs/reification-[modality].version of each of its [[UL-120][reification modalities]] as the one the [[UL-137][reification]] last followed.`
- Step 4 calls `?uc-201`.

### ?uc-196 (UC-196)

- Success guarantee: `...; and its AGENTS.md names where its service is, its reification modalities and the version the reification last followed.` → `...; its AGENTS.md names where its service is and its reification modalities; and its docs/reification-[modality].version of each reification modality keeps the version the reification last followed.`
- `7. The [[UL-110][agent]] drafts the [[UL-118][system's]] AGENTS.md, naming where its service is, its [[UL-120][reification modalities]], and the [[UL-71][version]] of the [[UL-141][records]] before the first [[UL-103][record change]] of 6 as the one the [[UL-137][reification]] last followed, as [[ADR-171 §Decision]] gives, and shows the [[UL-144][record keeper]] each line it adds, changes or removes.` → `7. The [[UL-110][agent]] drafts the [[UL-118][system's]] AGENTS.md, naming where its service is and its [[UL-120][reification modalities]], as [[ADR-171 §Decision]] gives, and its docs/reification-[modality].version of each reification modality, keeping in it the [[UL-71][version]] of the [[UL-141][records]] before the first [[UL-103][record change]] of 6 as the one the [[UL-137][reification]] last followed, and shows the [[UL-144][record keeper]] each line it adds, changes or removes.`

### ?uc-201 (UC-201), placing the I/O record

The step that writes citations is §8, carrying out a task's plan; §8c places
a code citation. A new extension after §8c places the skills' and AGENTS.md's:

- (none) → `8d. A step of the plan changes a skill or the [[UL-118][system's]] AGENTS.md:`
- (none) → `    8d1. The [[UL-110][agent]] keeps the [[UL-129][citations]] of what the changed lines [[UL-137][reify]] in the [[UL-113][reification map]], and not in the lines, as [[ADR-179 §Decision]] gives, each written as [[?io-map]] gives; back to 8.`

`?io-map` is reached from UC-203 and UC-202 (each calls ?uc-201, which cites
it at 8d1).

## The new I/O record: where the map lives

Drafted at `docs/reification-map.csv`, beside the version files. Options:

- (a) `docs/reification-map.csv`, one map for the system (recommended: one
  place to read, beside `docs/reification-[modality].version`).
- (b) `docs/reification-[modality].map.csv`, one per reification modality, as
  the version is kept; only the agentic modality has one today.
- (c) `reification-map.csv` at the repository's root.

Other choices made in the draft, each open to the record keeper: a header
row; LF line ends (RFC 4180 says CRLF); an absent section for a record reified
as a whole (a term); `file` a path from the repository's root; line numbers
from 1, both ends included.

## Edges

Each successor holds its record's edges as they stand, UC-201 renamed
`?uc-201`, plus: ?uc-203 the uses of 5, 5a, 5a1 and UL-71, UL-134 on the
record; ?uc-202 UL-120 from 3a and 5; ?uc-201 UL-118 from 8d, UL-110, UL-129,
UL-137, UL-113 from 8d1, and cites of ADR-179 §Decision and ?io-map from 8d1.
?io-map cites ADR-179 §Decision and IO-157, and uses UL-113, UL-118, UL-126,
UL-129, UL-137, UL-141, UL-143.

## The moves

None: the only standing records with an edge to a superseded one are UC-202
§4 and UC-203 §4 (calls of UC-201), both superseded here and drafted calling
`?uc-201`. `needed 0 held 0 missing 0 extra 0`. Nothing is cut off.

## Why steps, and no subfunction

`BR-216: Behaviour two or more use cases share is a subfunction each calls`:
"Behaviour they share as one step, with no extension of its own, stays a step
of each." UC-202 and UC-203 share one step (§5), with no extension in UC-202;
5a is UC-203's alone. A subfunction would add a use case for one step.

## The file

No `#+PROPOSAL` line and no `:IDENTIFIER:` line: a draft.
