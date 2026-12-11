# Reaching a record from a use case: draft notes

Drafted on the record keeper's ruling of 2026-12-11 (rework.org, "Reaching a
record from a use case", read with "How unreached records got in").

## What the draft proposes

- `?br-reach`, a new business rule, "A use case leads to each record a proposal
  adds or would cut off", in IO-122's form, its examples in the lending
  library under ADR-189: one that holds (EX-18's successor cites EX-6, which
  uses EX-14), one refused (EX-6 proposed alone), one refused (EX-3's
  successor drops the only edge to EX-64). The term clause is in the rule.
- Successor of UC-178 (Send a proposal): 2b1's Business rules entry adds
  `?br-reach` after BR-182.
- Successor of UC-181 (Agree to a proposal): 5b1's Business rules entry adds
  `?br-reach`.
- Successor of UC-180 (Create a proposal): a new step 5 after the record is
  drafted (4), an extension 5a calling UC-169 and an extension 5b, and the
  later steps renumbered (5→6, 6→7, 6a→7a, 6b→7b; 7a goes back to 3, 7b to 4,
  as before); its Business rules cite BR-151 at 3 and `?br-reach` at 5.
- Moves: UC-164 (three calls), UC-171, UC-176, UC-177.

## Checks

- check-moves.py: needed 6, held 6, missing 0, extra 0.
- `./recs-db check form`: "The change would be applied; nothing was written."
- Reachability, walking every edge from each use case of level User goal or
  Summary over the standing records with this proposal applied (edges to a
  superseded record left out): 193 records, 189 reached; unreached ADR-135,
  ADR-177, ADR-193, UL-114, the same four as before the proposal. `?br-reach`
  is one edge from the successors of UC-180 and UC-181 (both user goals);
  UC-178's successor, a subfunction, is one edge from UC-180's. The longest
  chain is five edges.

## Interpretations made

- "A chain of edges from a standing use case": the successor that cites the
  new record is not standing until the proposal is accepted, so the rule reads
  the records as they would stand were the proposal accepted. Without that,
  no proposal of a new record could pass.
- "A use case of level User goal or Summary leads to itself" (ruled on the
  draft): a subfunction is reached only through a use case that calls it.
- The edge from a successor to the record it supersedes is left out, as in
  BR-179 and BR-182; otherwise every record an old use case cited would stay
  reached through it, and the third example would hold.
- "reach"/"reached" are plain words (no term holds them; `search reach`
  finds none); the rule says "leads to" and does not use "reached". "governs"
  is plain too. No new term is written in.

## Questions for the record keeper

1. Chain length. The rule bounds no chain. ADR-181 found that Relate gave no
   answer within 20 seconds for chains of every length, and checks the loop
   rule in ten fixed stages. Today the longest chain from a use case is four
   edges. Recommendation: the service checks with the same staged expansion,
   up to eleven edges, held in an architectural decision (ADR-181's successor,
   or a new one), and the rule cites it as BR-182 cites ADR-181 §Decision.
2. Where the new step sits. The ruling puts it after placement, so the agent
   drafts the use case's successor before it validates that no standing record
   already decides the matter (now 4) and before it drafts the record (now 5);
   at 4a the record keeper may supersede instead and the drafted successor is
   wasted. Recommendation: keep it right after placement, as ruled, since the
   use case that governs the record frames how it is drafted; or move it after
   the record is drafted if the record keeper prefers.
3. A successor of a record. Its edges move, so the use case that governs the
   record it supersedes already leads to it; step 3 as written still has the
   agent draft that use case's successor. Recommendation: an extension
   "3b. The use case that governs the record already leads to the record it
   supersedes: continue at 4."
4. A new subfunction no one calls passes the rule, as a use case leads to
   itself. Recommendation: a subfunction is reached only through a use case
   that calls it; the rule would then say "a user goal leads to itself".
5. Extension 3a goes back to 3 once the record keeper names the use case. Where
   the record keeper names none, 7b then refuses the proposal. Recommendation:
   leave it; a new use case to govern the record is its own Create a proposal.
6. Title. Alternatives: "Each record a proposal adds or would cut off is
   reached from a use case" (68 characters); "A proposal leaves no record it
   touches beyond every use case". Recommendation: the drafted one (64).

## Faults seen, not fixed

- BR-182's examples name records by quoted titles ("The loan export",
  "Retry from one queue") rather than the knowledge base's made-up records,
  against ADR-189.
- UC-181 5b1 cites fewer write rules than UC-178 2b1 (no BR-111, BR-182,
  BR-116, BR-115, BR-128 at acceptance); whether acceptance re-checks them is
  not said.
- UL-114 (Attachment) is unreached; owed by the form attachments proposal or a
  retirement, as ruled.

## On the reaching draft (record keeper, 2026-12-11)

Applied: no chain limit (Q1, no change); the placing step moved after the
record is drafted (Q2), now step 5 with 5a; extension 5b added (Q3); the rule
says only a use case of level User goal or Summary leads to itself (Q4); no
example contradicted it, so none changed. Q5 and Q6: no change. The questions
above are kept as asked.
