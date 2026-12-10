# Notes: a withdrawn record's citation

One proposal, `proposal.org`, source record `?withdrawn-citation`:
- one new style guide record, `?withdrawn-citation` A withdrawn record's citation;
- one successor, `?sg-21` of SG-21 Where a citation takes the record keeper, which cites it;
- 1 moved edge of 1 record (UI-70 cites SG-21, moved to `?sg-21`).

Nothing is retired. No term is new.

The direction: rework.org, "A cited record that no longer stands" (record keeper,
2026-12-10): (a), the agent cites it as written, says it no longer stands, and
cites its successor's matching citation, so the citation stays provable against
what holds it and the record keeper sees the gap; a successor of SG-15 or SG-21
says so, with samples. The case: ADR-123 lets a plan keep its citations, so a
plan, and code not yet brought in line, may cite a withdrawn record.

Opened with `./recs-db show` before use: SG-15, SG-16, SG-17, SG-20, SG-21,
SG-22, IO-104, UI-62, UI-70, BR-111, ADR-123, UL-50, UL-128, UL-129, UL-133,
UL-134, UL-135, UL-136; `lineage` of IO-104 (nothing supersedes it), SG-15,
SG-21; `cited-by` of SG-15, SG-20, SG-21, SG-22, UI-62, UI-70.

`./recs-db check form proposal.org`: "The change would be applied; nothing was written."
`python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/withdrawn-citation/proposal.org`:
"needed 1 held 1 missing 0 extra 0".

## Where it goes, and why a record of its own

Recommended: a new style guide record, cited from SG-21's successor.

- SG-15 Citation governs how a citation is written (record name, sections in
  order, backticks, one line). What to say of a withdrawn record is not how a
  citation is written; a successor of SG-15 would also move 11 edges (SG-17,
  SG-20, SG-21, SG-22, UI-61 to UI-65, UI-70, UI-71).
- SG-21 governs where a citation takes the record keeper. The ruling's reason,
  that the record keeper sees the gap and is taken on to what holds, is SG-21's
  concern. But SG-21 already sends each variant case to a record of its own:
  a proposed record's section to SG-17, what a section says to SG-22. A
  withdrawn record is one more such case, and a decision the record keeper
  ruled on by itself, with options; it may change on its own (say, to cite only
  the successor). So it takes its own record, as SG-17 holds the proposed case,
  and SG-21's successor adds one clause sending the withdrawn case to it.
- SG-20 is recs-db's own replies, and SG-22 the first and later references in a
  reply; neither is where this sits.

The path to the vision: UC-147 Answer a question the agent raises cites UI-70,
UI-70 cites SG-21 (moved to `?sg-21`), `?sg-21` cites `?withdrawn-citation`.
This is how SG-22 is reached too (SG-21 cites it). Citing the new record from
UI-70's successor instead would move 17 edges (BR-134 x3, BR-135 x2, UC-132,
UC-136, UC-147 x10) and tie the rule to the question reply only, where it holds
wherever the agent cites a record, as SG-21's first sentence says.

The alternative the ruling names literally, the rule inside SG-21's successor
with its samples: also one move, one record fewer, but SG-21 would then hold
two decisions. The record keeper's to choose.

Edges: SG to UL and SG to SG only (BR-111: a style guide points to terms, and a
record may point to its own category). The new record uses UL-50 Successor,
UL-63 Section, UL-99 Record, UL-110 Agent, UL-119 Record keeper, UL-129
Citation, UL-133 Standing record, UL-134 Withdrawn, UL-135 Retired, UL-136
Superseded, and cites SG-15. `?sg-21` keeps SG-21's edges and adds UL-134
Withdrawn and `?withdrawn-citation`; its samples are SG-21's, unchanged.

## The samples

In the form IO-104 gives (IO-104 stands; nothing supersedes it). The examples
follow the standing records where they can: EX-12 Renew a loan superseded by
EX-15 Renew a loan for a fixed period is SG-17's pair; EX-16 Print a receipt for
every loan is retired in SG-16's sample; EX-40 Loan (Lending) is SG-15's and
UI-70's. EX-46 Loan (Lending), EX-40's successor, is new to the samples; no
standing record or draft used EX-46. The sections EX-12 §2 and EX-15 §3 show a
successor carrying a cited section under another key. The two-section sample
carries what each section says under the line, as SG-22 gives.

## Questions, ruled

Ruled in rework.org, "On the withdrawn-citation draft" (record keeper,
2026-12-10): a record of its own, cited by `?sg-21`, as drafted; Q1 and Q2 as
below, now in `?withdrawn-citation`'s rule with one recommended sample each
(`EX-12 §4` with no section of EX-15 carrying it; EX-40 superseded by EX-46,
since superseded by EX-47, new to the samples); Q3 logged, not in this
proposal. The rule says "follow its successors on, each in turn", not
"lineage", which no term holds.


1. (ruled: cite the successor with no section and say none of it does) A successor that carries nothing of a cited section (the section's rule
   dropped in the successor): the record says to give "the sections of it that
   carry what the cited sections carried", and says nothing where none does.
   Say the successor with no section and that none carries it, or cite the
   successor whole?
2. (ruled: follow the lineage and cite the records that stand now) A chain: the successor was itself withdrawn since (EX-12 superseded by
   EX-15, EX-15 superseded by EX-18). Cite the direct successor, as the ruling
   says ("its successor"), or each record of the lineage down to the standing
   ones, or the standing ones alone?
3. (logged in rework.org: UI-62 cites the new record at its next change; not in this proposal) UI-62 The reply that tells the record keeper a record no longer stands gives
   its own words ("[record name] was superseded by [record name of each
   successor] in the change of [version].") and cites SG-15 only. That reply
   cites a record its record change named, not one code or a plan holds, and no
   section; it reads as consistent with the new record. Does the new record
   apply there, and should UI-62 cite it at its next change?

## Other faults found, listed, not fixed

- The examples' identifiers still clash (rework.org, logged): EX-15 is "Renew a
  loan for a fixed period" in SG-17 and "Withdraw a book" in many drafts;
  "Renew a loan" is EX-12 in SG-17 and EX-3 in UI-70. This draft follows SG-17.
- ADR-123 §Consequences: "its reader follows the withdrawn record's status to
  its successor", where a retired record has none (rework.org, logged). The
  new record says, for a retired record, that nothing replaces it.
- UI-61 to UI-65 and UI-71 give citations to the record keeper and cite SG-15
  but not SG-21 (rework.org logs this for their predecessors UI-46 to UI-52);
  so neither SG-21 nor the new record is reached from them.
