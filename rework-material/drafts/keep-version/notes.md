# Notes: a reification is brought up to a version, or it is not

One proposal, `proposal.org`, source record `?uc-202`: four successors
(`?uc-203`, `?uc-202`, `?uc-196`, `?uc-201`), two new I/O records
(`?io-map: A reification map`, `?io-version: A version file`) and one new
architectural decision (`?adr-version: Keep the version the reification last
followed in a file of its own per reification modality`). Nothing is retired,
no term is new.

The direction: rework.org, record keeper 2026-12-11: "On the skill flow" (1);
"On the plan for recs-writing-records and the version" (2), (4); "A
reification is up to a version, or it is not"; "On moving up to a version"
(A), (B), (C), (1) to (6); "On the keep-version draft" (1) to (4).

## Which records say the version is kept in AGENTS.md

`recs-db search AGENTS.md` and `search last followed`, each hit opened:
UC-202 §3a, §5; UC-196 §7 and its success guarantee. Not changed: ADR-171
(each system's facts, no version), UC-159 (the modalities), ADR-179, ADR-182,
ADR-138, ADR-175, SG-39, UI-104 (AGENTS.md for other things).

## ?uc-203 (UC-203): ends once the records are changed (ruling (C))

The step that reified, §4, is gone; the use case is steps 1 to 3.

- Title: `Reify a change to the system` → `Settle a change to the system` (ruled, "On the keep-version draft" (1))
- Minimal guarantee: `No record change stands before the record keeper agrees to it, and no change to the reification rests on a record that does not stand.` → `No record change stands before the record keeper agrees to it, and the reification is unchanged.` (UC-196's wording)
- Success guarantee: `Every decision the change needed stands in a record, and the reification does what those records say, checked against them, and cites no record the change superseded or retired.` → `Every decision the change needed stands in a record.`
- Interests: i1 (`wants the reification to do what the standing records say`) and i3 (`wants each citation in the reification to name a standing record`) removed; i2, i4, i5 → i1, i2, i3, their text unchanged.
- `4. The [[UL-110][agent]] [[UC-201][reifies the change]].` → (removed)
- `3a. Every decision the change needs already [[UL-133][stands]]: continue at 4.` → `3a. ... [[UL-133][stands]]: the use case succeeds.`
- Edges: the call of UC-201 from 4, the uses of 4, i1 and i3, and the record's uses of UL-129, UL-135, UL-136 (the success guarantee's) removed; i-keys renumbered. No standing edge points into UC-203.
- The draft's earlier step 5 and 5a are dropped.

## ?uc-202 (UC-202)

- Success guarantee: `The reification does what the standing records say, checked against them, and cites no withdrawn record; the version it last followed is the version of the records.` → `The reification does what the records standing at the version it is brought up to say, checked against them, and cites no record withdrawn by then; the version it last followed is that version.`
- `3. The [[UL-110][agent]] finds each [[UL-141][record]] [[UL-131][accepted]], and each [[UL-134][withdrawn]], after the [[UL-71][version]] of the records the [[UL-137][reification]] last followed.` → `3. The [[UL-110][agent]] finds the [[UL-141][records]] as they stand at the latest [[UL-71][version]] of the records against the earliest version kept in the [[UL-118][system's]] docs/reification-[modality].version of its [[UL-120][reification modalities]] as the one the [[UL-137][reification]] last followed: each record that stands at the latest and did not stand at the earliest, and each that stood at the earliest and stands no more.` (rulings (B), (2): the net difference)
- (none) → `4. The [[UL-110][agent]] reads, starting from that earliest [[UL-71][version]], the state the [[UL-137][reification]] is in, such as a plan carried out in part.` (ruling (B): the kept version orients)
- `4. ... [[UC-201][reifies the change]] those records make.` → `5. ... [[?uc-201][reifies the change]] those records make.`
- `5. The [[UL-110][agent]] keeps the [[UL-71][version]] of the [[UL-141][records]] in the [[UL-118][system's]] AGENTS.md as the one the [[UL-137][reification]] last followed.` → `6. The [[UL-110][agent]] keeps the latest [[UL-71][version]] of the [[UL-141][records]] in the [[UL-118][system's]] docs/reification-[modality].version of each of its [[UL-120][reification modalities]] as the one the [[UL-137][reification]] last followed, as [[?io-version]] gives.`
- (none) → `1a. The [[UL-144][record keeper]] names the [[UL-71][version]] of the [[UL-141][records]] to bring the [[UL-137][reification]] up to:` / `    1a1. The [[UL-110][agent]] takes that version in place of the latest at 3 and 6; continue at 2.` (ruling (A))
- `3a. No [[UL-71][version]] is kept in the [[UL-118][system's]] AGENTS.md as the one ...:` → `3a. No [[UL-71][version]] is kept in the [[UL-118][system's]] docs/reification-[modality].version of one of its [[UL-120][reification modalities]] as the one ...:`
- `3b. No [[UL-141][record]] was [[UL-131][accepted]] or [[UL-134][withdrawn]] after that [[UL-71][version]]:` → `3b. No [[UL-141][record]] stands at one of the two [[UL-71][versions]] and not at the other:`
- (none) → `5a. The [[UL-110][agent]] [[UL-137][reifies]] only some of those [[UL-141][records]]:` / `    5a1. The [[UL-110][agent]] leaves each [[UL-71][version]] kept as it is; the use case fails.` ("no partial reification")
- `3b1. The [[UL-110][agent]] tells the [[UL-144][record keeper]] that the [[UL-137][reification]] already follows the [[UL-133][standing records]]; the use case succeeds.` → `3b1. ... already follows the [[UL-141][records]] at the version it is brought up to; the use case succeeds.` (ruling (3); "at that version" would be ambiguous after 3b's "the two versions", so the sentence names which)
- (none) → `3c. The [[UL-71][version]] the [[UL-144][record keeper]] named at 1a is earlier than a version kept in the [[UL-118][system's]] docs/reification-[modality].version of one of its [[UL-120][reification modalities]]:` / `    3c1. The [[UL-110][agent]] tells the [[UL-144][record keeper]] that the version they named is earlier than the one kept, and [[UC-189][asks the record keeper]] for a later one; back to 3.` (ruling (2); at 3, where the kept versions are read; "a version kept", not "the earliest", so no modality is reified backwards)
- Minimal guarantee, interests, 3a1 unchanged.

## ?uc-196 (UC-196)

- Success guarantee: `...; and its AGENTS.md names where its service is, its reification modalities and the version the reification last followed.` → `...; its AGENTS.md names where its service is and its reification modalities; and its docs/reification-[modality].version of each reification modality keeps the version the reification last followed.`
- `7. The [[UL-110][agent]] drafts the [[UL-118][system's]] AGENTS.md, naming where its service is, its [[UL-120][reification modalities]], and the [[UL-71][version]] of the [[UL-141][records]] before the first [[UL-103][record change]] of 6 as the one the [[UL-137][reification]] last followed, as [[ADR-171 §Decision]] gives, and shows ...` → `7. The [[UL-110][agent]] drafts the [[UL-118][system's]] AGENTS.md, naming where its service is and its [[UL-120][reification modalities]], as [[ADR-171 §Decision]] gives, and its docs/reification-[modality].version of each reification modality, as [[?adr-version §Decision]] gives, keeping in it the [[UL-71][version]] of the [[UL-141][records]] before the first [[UL-103][record change]] of 6 as the one the [[UL-137][reification]] last followed, as [[?io-version]] gives, and shows ...`

## ?uc-201 (UC-201)

- §1: `..., or says a [[UL-15][term]] it superseded, as [[ADR-194 §Decision]] gives.` → `..., as [[ADR-194 §Decision]] gives, and the lines given by each row of a [[UL-113][reification map]] that names such a record.` (ruling (5))
- (none) → `8d. A step of the plan changes a skill or the [[UL-118][system's]] AGENTS.md:` / `    8d1. The [[UL-110][agent]] keeps the [[UL-129][citations]] of what the changed lines [[UL-137][reify]] in the [[UL-113][reification map]] of the [[UL-120][reification modality]] they are in, and not in the lines, as [[ADR-179 §Decision]] gives, each written as [[?io-map]] gives; back to 8.`

## The new I/O records

- `?io-map`: at docs/reification-[modality]-map.csv (ruling (1)); the CSV
  choices as drafted (ruling (3)). Placed at ?uc-201 §8d1.
- `?io-version`: one line, the version as the service gives it: RFC 3339 in
  UTC, nine digits of fraction, `Z` (`service/lib/recs_service/stamp.ex` pads
  the fraction to nine; ADR-151 §Decision, §Consequences; the history of
  `/records/UC-203` shows `2026-12-11T22:30:10.735039770Z`). Placed at ?uc-202
  §6 and ?uc-196 §7.

Both reached from UC-202 (User goal) and UC-196 (Summary).

## The new decision, ?adr-version

Ruling (4). Its reason is the record keeper's: AGENTS.md is read into every
session (`ADR-179 §Context`), and the version is needed only by the work that
brings the reification up to a version. Its context gives the reason for one
file per modality ("On the keep-version draft, second pass" (3)): the
modalities can stand at different versions, one brought up to the latest
while another lags. It is cited from ?io-version's first
sentence and from ?uc-196 §7 (which cites ADR-171 there); ?uc-202 §6 cites no
ADR and cites ?io-version, which cites it.

ADR-171 takes no successor; the new decision cites `ADR-171 §Decision`.
ADR-171 keeps "each system's facts" in AGENTS.md: its context names the
system's records, words and paths, what the skills must not carry from one
system to another. The version is the reification's state, not such a fact,
so ADR-171's text stays true, and the new decision names it beside its own
reason. Were the record keeper to read the version as one of those facts,
ADR-171 §Decision would take a successor: "... keep each system's facts in
that system's AGENTS.md, but for the version the reification last followed,
as ?adr-version §Decision gives".

## The moves

None. The only standing edges into a superseded record are the calls of
UC-201 from UC-202 §4 and UC-203 §4, both superseded here: ?uc-202 calls
?uc-201 from 5, ?uc-203 no longer calls it. `needed 0 held 0 missing 0 extra
0`. Nothing is cut off: UC-201 and UC-159 are reached from ?uc-202, UC-188
from many.

## If UC-203 were retired whole instead

Nothing only UC-203 reaches: UC-159 (called by UC-202), UC-188 (called by
UC-201, UC-196 and others) and UC-201 (by UC-202) each stay reached. What
would go is the use case of settling a change with the record keeper and
changing the records (brainstorming's), which no other use case holds.

## The file

No `#+PROPOSAL` line and no `:IDENTIFIER:` line: a draft.
