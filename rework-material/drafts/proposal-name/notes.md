# Notes: a proposal named in a reply

One proposal, `proposal.org`, source record `?proposal-named`:
- one new style guide record, `?proposal-named` A proposal named in a reply;
- three successors: `?ui-75` of UI-75 The reply that lists the open
  proposals, and `?ui-73` of UI-73 The reply recs-db gives when a proposal is
  revised, each saying "identifier and title" of the proposal where its
  predecessor says "record name"; `?ui-63` of UI-63 The reply that says a
  proposal is already accepted or abandoned, saying "identifier and title"
  where UI-63 says "its name", with TRF-6 in its example in place of EX-6;
  each cites `?proposal-named`;
- 7 moved edges of 5 records: BR-127 (UI-63 at 2, 3), UC-127 Abandon a
  proposal (UI-63 at 2a), BR-142 (UI-73 at 5), UC-124 Find an open proposal
  (UI-75 at 1, 1a1), UC-134 Revise a proposal (UI-73 at 4).

Nothing is retired. No term is new.

The direction: rework.org, "A proposal named in a reply" (record keeper,
2026-12-10): a proposal named in a reply is named by its identifier (UL-127,
Proposal context) and title, in plain words, with no term for the pair; the
name takes the record keeper to the proposal (as `recs-db proposal TRF-n`
opens it), as SG-24 gives for a record; UI-75 says "its identifier and title"
where it says "record name".

Opened with `./recs-db show` before use: SG-15, SG-17, SG-20, SG-22, SG-23,
SG-24, IO-104, IO-117, UI-73, UI-75, UC-124, UC-134, BR-111, UL-73, UL-76,
UL-79, UL-102, UL-126, UL-127, UL-128, UL-129, BC-7; `lineage` of IO-104
(nothing supersedes it); `cited-by` of UI-75, UI-73, UI-63, SG-24, SG-20. The
standing UI, IO, SG, BR, UC, ADR and DD records were read through the
service's read routes and searched for proposals and record names.

`./recs-db check form rework-material/drafts/proposal-name/proposal.org`:
"The change would be applied; nothing was written."
`python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/proposal-name/proposal.org`:
"needed 7 held 7 missing 0 extra 0".

## Ruled

rework.org, "On the proposal-name draft" (record keeper, 2026-12-10): agreed,
a record of its own citing SG-24, SG-15 and SG-20, not cited by SG-24.
Q1: backticks in the agent's reply, plain text in recs-db's, as drafted. Q2:
logged, not here. Q3: "never by its title alone" holds of the first naming;
after it a reply may refer to the proposal by its title or a description, as
SG-22 allows for a record: now in the rule, which cites SG-22, with a
recommended sample of a later reference and the samples not recommended
marked "on first naming". Q4: UI-63 takes a successor, `?ui-63`. Q5 to Q7: no
change.

## Where it goes, and why a record of its own

Recommended: a new style guide record, cited from the successors of UI-75 and
UI-73.

- SG-24 governs where a citation of a record takes the record keeper, in the
  agent's reply. A proposal is no record, and naming one is no citation
  (UL-129: a mention of a record by its identifier). And the rule holds in
  recs-db's own replies too (UI-75, UI-73), which SG-24 does not reach; SG-20
  holds recs-db's record names. A successor of SG-24 would widen it to a
  second thing and a second kind of reply.
- One decision likely to change per style guide record (rework.org, logged as
  a candidate rule): the ruling is a decision of its own, and may change on
  its own (say, to the identifier alone). SG-24 already sends each variant to
  a record of its own (SG-17, SG-22, SG-23); this one is not a variant of a
  record's citation, so it cites SG-24 for "takes the record keeper to it"
  rather than SG-24 citing it.
- A successor of SG-24 would also move UI-70's edge, and SG-24 is not reached
  from UI-75 or UI-73.

The path to the vision: UC-124 Find an open proposal cites UI-75 at 1 and 1a1
(moved to `?ui-75`), and `?ui-75` cites `?proposal-named`; also UC-134 Revise a
proposal cites UI-73 at 4 (moved to `?ui-73`), which cites it.

Edges, per BR-111: `?proposal-named` cites SG-15, SG-20, SG-22, SG-24 (SG to SG) and
uses UL-73 Proposal, UL-79 Source record, UL-99 Record, UL-110 Agent, UL-119
Record keeper, UL-127 Identifier (Proposal context), UL-128 Record name,
UL-129 Citation (SG to UL). The successors keep their predecessors' edges,
add UL-127 (UI-73 had none) and cite `?proposal-named` (UI to SG). UL-128
stays in both: a source record and an abandoned record are still named by
record name.

## The samples

In the form IO-104 gives. TRF-7 Define a loan, for EX-36 Loan (Lending), is
the pair SG-20 and UI-75 already show. Two recommended samples: one in the
agent's reply, one in recs-db's. Four not recommended: identifier alone, title
alone, the source record's record name for the proposal, and backticks in a
reply recs-db gives.

## Records found that name a proposal

Changed, as they say "record name" of a proposal:
- UI-75 The reply that lists the open proposals: "the proposal's record name",
  "[record name of the proposal]".
- UI-73 The reply recs-db gives when a proposal is revised: "the proposal's
  record name", "[record name of the proposal]" twice. Not named in the
  ruling; the same misuse, so changed in the same pass.

Name a proposal but do not say "record name" of it; left as they are, listed
for whether they should cite the new record (questions 4 to 6):
- (changed after the ruling: `?ui-63`) UI-63 The reply that says a proposal is already accepted or abandoned: the
  agent's reply "names the proposal by its name"; its example names the
  proposal `EX-6: Define a due date`, an EX identifier for a proposal, in
  backticks.
- SG-20 A record name in a reply recs-db gives: its first recommended sample,
  `TRF-7: Define a loan, for EX-36: Loan (proposes 1, retires 0)`, holds a
  proposal's name under a rule about record names.
- IO-136 A review file: "name: the proposal's name, its identifier and its
  title" (a file, not a reply).
- BR-123: "TRF-7's name and status" (the review file).

Name proposals with no name rule at stake: IO-125 (`recs-db proposals` as a
command), IO-133, IO-134, IO-135, BR-129, BR-139, BR-142 (a proposal's
identifier and title in files and the service's answer), UI-61, UI-64, UI-65,
UI-71 ("this proposal", no name given).

## Questions no record or ruling settles

1. (ruled: as drafted) How the name is written. The ruling says identifier and title; I wrote,
   for the agent's reply, the shape SG-15 gives a citation, in backticks, with
   the proposal's identifier in place of a record's (as SG-17 puts a handle in
   place of an identifier, and as UI-63's example does), and for recs-db's
   reply plain text, as SG-20 gives (as UI-75's example does). Does "in plain
   words" mean no backticks in the agent's reply as well?
2. (ruled: logged in rework.org, not here) Title. A proposal's title has no term: UL-102 Title is "what a record is
   about" (Record management). The draft writes "title" as a plain word, with
   no edge. IO-133, IO-134, IO-135, IO-136 and BR-129 edge a proposal's title
   to UL-102, the misuse UL-127 was split off Identifier to end. A Proposal
   context sense of Title, as UL-127 is for Identifier, or the plain word?
3. (ruled: first naming only; later by title or description, as SG-22 gives; in the rule) A later reference. SG-22 lets a reply refer again to a record it has cited
   by its title or a description. The draft says never by the title alone,
   and does not say whether that holds after the first naming in a reply.
4. (ruled: yes; `?ui-63`, nothing else changed) UI-63 names a proposal "by its name" in the agent's reply, with an EX
   identifier in its example. Should it say identifier and title and cite the
   new record, at a change of its own, with a TRF identifier in its example?
5. (ruled: no change) SG-20's recommended sample shows a proposal's name under a rule for record
   names. Leave it (the sample is a whole reply line), or take TRF-7 out of it
   at its next change, now that the new record shows that line?
6. (ruled: no) IO-136 and BR-123 say "the proposal's name" for a review file; not a
   reply. Should they cite the new record?
7. (ruled: no) Should SG-24 cite the new record, as it cites SG-17, SG-22 and SG-23? The
   draft has the new record cite SG-24 instead, since a proposal is no
   record; a successor of SG-24 would move UI-70's edge.

## Other faults found, listed, not fixed

- (fixed by `?ui-63`, as ruled) UI-63's example used EX-6 for a proposal,
  where proposals take TRF (ADR-186, IO-134).
- UC-124 step 1 says the agent lists the open proposals "as UI-75 gives",
  where UI-75 is recs-db's reply; UC-134 step 4 says the agent gives the record
  keeper recs-db's reply, which reads better.
