# Notes: an abandoned record keeps its text and its identifier

One proposal, `proposal.org`, source record `?br-abandoned-record`: one new
business rule, three successors (UC-127, UC-134, BR-136) and the moves of 7
edges of 2 standing records (UC-135, UC-146). Nothing is retired. No term is
new.

Direction: the record keeper, 2026-12-10 (`rework.org`, "An abandoned
record"): (a), an abandoned record keeps its text as written, and its
identifier is never drawn again, so a citation or plan naming it keeps meaning
one thing; a business rule, cited where a record is abandoned (UC-146 §3c,
UC-135 §4c, BR-136).

## The rule

`?br-abandoned-record: An abandoned record keeps its text and its identifier`,
in IO-122's form (`The text of a business rule`, IO-114's standing successor).

- Its reason is the ruling's: a citation or a plan that names the record keeps
  meaning one thing. ADR-176 (`Every change to what an accepted record says
  supersedes it`) gives that reason for an accepted record (§Context: records,
  code and plans cite it; §Decision: never edit it in place), and is cited
  "for an accepted record", as it says nothing of an abandoned one.
- The identifier half is already a service decision: ADR-186 (`Number each
  category of record, and proposals, in its own sequence`) §Decision draws each
  number "never drawing it again", and §Consequences says "an abandoned record
  keeps its number". The rule cites it there, as BR-89 gives, rather than
  holding the decision itself.
- The text half is held by no standing record: ADR-176 covers accepted records
  only, and BR-73 (`Only a proposed or an accepted record changes status`)
  keeps an abandoned record's status, not its text. The rule says it.
- Four examples, Loan in Lending, `EX-80`, `EX-81` (unused in standing
  records), `EX-50: Renew a loan` (as BR-103 and BR-125 have it) and TRF-7 (as
  BR-142 has it); 1 and 2 hold the rule, one for each path to Abandoned
  (abandoning the proposal, a revision removing the record); 3 and 4 break it,
  one for each half.
- BR-67: the rule cites ADR-186, ADR-176 and terms; nothing it cites leads
  back to it. BR-111: a business rule may cite architectural decisions and
  terms, and its own category (`?br-136` → `?br-abandoned-record`).

## Where it is cited

The ruling names UC-146 §3c and UC-135 §4c. Opened: in both, those extensions
are the record keeper deferring, and the proposal stays open; nothing is
abandoned there. Abandonment in them is at UC-146 §3b and UC-135 §4b, which
call UC-127 (`Abandon a proposal`). A record is marked Abandoned in two steps
only:

- UC-127 §2: the system marks the proposal Abandoned, and every record it
  proposes Abandoned.
- UC-134 (`Revise a proposal`) §4c: the revision removes a record; the system
  marks that record Abandoned (citing BR-136).

So the citation goes into UC-127 §2 and UC-134 §4c, in their Business rules
entries (as UC-153 lists them), and UC-146 and UC-135 change only by the moves
of their calls, as BR-103 (`Behaviour two or more use cases share is a
subfunction each calls`) gives. This reading is the open question below.

BR-136 (`A record a revision removes from its proposal is abandoned`):
example 1 already says "its identifier stays taken"; its successor keeps that
sentence and cites the new rule there (from example 1), so the two rules do
not drift. BR-111 allows the edge (a record of its own category).

Others found and left: UC-88 §2a, §2b1a (the proposal is abandoned, an
outcome, no marking); ADR-167 §Consequences (abandoning marks records
abandoned): an architectural decision has edges only to terms (BR-111), so it
cannot cite the rule; ADR-186 is cited by the rule.

## Moves

`form-io/check-moves.py`: superseded UC-127, UC-134, BR-136; needed 7, held 7,
missing 0, extra 0.

- UC-135: calls UC-134 from 4a; calls UC-127 from 4b.
- UC-146: calls UC-134 from 3a, 4a2, 5b2, 5c3; calls UC-127 from 3b.

BR-136's two incoming edges are UC-134's, which `?uc-134` holds by handle.

`./recs-db check form`: "The change would be applied; nothing was written."

## Open question

The ruling places the citation at UC-146 §3c and UC-135 §4c, both deferrals;
this draft places it at UC-127 §2 and UC-134 §4c, where the system marks a
record Abandoned, with UC-146 and UC-135 unchanged but for the moves. Is that
the ruling's meaning, or do the deferrals also cite it (a deferred proposal's
records are not abandoned)?

## Other faults, listed, not fixed

- UC-127 has a cites edge to BR-76 held from no section, beside the one from
  2a; carried as it stands.
- UC-134 has a cites edge to BR-136 held from no section, beside the one from
  4c; carried as it stands, to `?br-136`.
- "Abandons" is bracketed to UL-98 (a record's Abandoned) in BR-136's rule and
  to UL-95 (a proposal's Abandoned) in BR-127 and this rule's example 1;
  neither term has a verb sense, as UL-129 and UL-131 have.
