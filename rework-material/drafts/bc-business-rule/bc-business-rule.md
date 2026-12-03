# The bounded-context business rule (accepted)

Accepted (record keeper, 2026-12-03) into the records database: proposed at version 2026-12-03T14:24:27.579711995Z, accepted at version 2026-12-03T14:24:27.770434836Z (`bc-business-rule.json`). Its words and choices were agreed with it. `check citations` stayed at 21 lines. What follows is the draft as it was agreed.

Draft, 2026-12-03 (UTC), for Task 2 of `rework-material/plans/proposal-node-service.md` (Gate B), from the record keeper's decisions in `rework.org` ("Actors", the paragraph after "Retiring goes through a proposal", its 2026-12-02 end: "A term is never linked to two bounded contexts: a word used in two bounded contexts is two terms, each its own record linked to its own bounded context", "A term that belongs to no bounded context is refused", and "The agent places each term, never the service") and the standing records, read through `recs-db` against the service on port 4790. Nothing here is a record change. It was proposed and accepted into a throwaway store only (see "Dry run"). The record is in `bc-business-rule.json` beside this file.

## Reading guide

The one record of this change:
1. `BR-20261203-rqpt: A term belongs to one bounded context` — new.

Count by kind: 1 BR, new. It is the rule `service/priv/rules/a_term_belongs_to_one_bounded_context.cypher` (43a620b) holds the half of, built without a record, and the plan's Task 41 the other half of.

Then: open; the change; the words it moves; the record, in full; invalidated sentences; checked and still true; dry run; candidate words.

## Open

Blocking agreement: nothing.

Also open (one line each; not framed):
- No record says what the recs files do with a BELONGS_TO edge that points at a record other than a bounded context (a term linked to a term, say); the rule as drafted does not reach it.
- No record says whether a bounded context record itself may belong to a bounded context; it is not a term, so this rule does not reach it.
- The standing terms carry no edge until the migration links them (`ADR-20261202-2ay3 §Decision`); the plan switches the refusal of a term with none on after the migration (Task 41), and this record holds from its acceptance.

To confirm at the reading (agreeing to the record as drafted confirms them):
- One rule, "Each term belongs to exactly one bounded context.", with an example each for none and for two, rather than two rules.
- Example 4 carries "a word used in two bounded contexts is two terms": Mara's Quote is a term of its own beside Ola's.
- Example 5 shows the rule binding a revision as it binds a proposal.
- The examples name the recs files as refusing, as the other business rules do; no example places a term or writes a bounded context, and none names Core domain.
- The refusing examples (2, 3, 5) cite `UI-20261202-rce8: The reply that tells the record keeper why a write rule refused a change`, as `BR-20261202-g84g: A proposed record belongs to one proposal` does for its refusal.

## The change

`ADR-20261202-tce7 §Decision: Each term and each bounded context is a record of its own` links each term to its bounded context by an edge. The record keeper decided on 2026-12-02 that a term is never linked to two bounded contexts, and that a term with none is refused; and that the agent places each term, writing its edge into the proposal file as the record keeper answered, while the service only refuses a term with no bounded context and never links one. This rule says what the recs files accept and refuse of what they are sent. Where a term goes is the record keeper's answer to the agent, which no business rule holds.

## The words this change moves

- **Term** (`UL-20261015-jvrn: Term`): "A word, or a few words, that the ubiquitous language defines within one bounded context." Unchanged; the rule enforces what it already says.
- **Bounded context**: unchanged; `ADR-20261202-tce7` decides it is a record of its own kind.
Stems swept in the standing records: `bounded context`, `term`, `belong`, `context`. Every hit is under "Checked and still true".

## The record, in full

As `bc-business-rule.json` holds it, with its edges.

### `BR-20261203-rqpt: A term belongs to one bounded context` (BR)

```
Rule: Each term belongs to exactly one bounded context.

1. The one where Ola proposes a term in one bounded context
Given the bounded context "Sales" stands
When Ola proposes the term "Quote" in "Sales"
Then the recs files make the proposal, and "Quote" belongs to "Sales"

2. The one where Ola proposes a term in no bounded context
Given the bounded context "Sales" stands
When Ola proposes the term "Quote" in no bounded context
Then the recs files refuse the proposal, naming "Quote"

3. The one where Ola proposes a term in two bounded contexts
Given the bounded contexts "Sales" and "Shipping" stand
When Ola proposes the term "Quote" in both "Sales" and "Shipping"
Then the recs files refuse the proposal, naming "Quote"

4. The one where Mara proposes the same word in another bounded context
Given the term "Quote" belongs to "Sales", and the bounded context "Shipping" stands
When Mara proposes a term "Quote" in "Shipping"
Then the recs files make the proposal, and the two terms "Quote" each belong to their own bounded context

5. The one where Ola revises a term out of its bounded context
Given Ola's open proposal proposes the term "Quote" in "Sales"
When Ola revises the proposal so that "Quote" is in no bounded context
Then the recs files refuse the revision, naming "Quote"
```

Edges: (2) cites UI-20261202-rce8; (3) cites UI-20261202-rce8; (5) cites UI-20261202-rce8; (record) uses UL-20261015-jvrn; (record) uses UL-20261202-za86

## Invalidated sentences

None. Every standing sentence about a term and its bounded context already holds under the rule (below).

## Checked and still true

- `UL-20261015-jvrn: Term` ("defines within one bounded context"): what the rule enforces.
- `BR-20261128-qmrt: A concept goes by one term`: a word in two bounded contexts names two concepts, and is two terms, one in each.
- `ADR-20261202-tce7: Each term and each bounded context is a record of its own`: §Context "A term is defined within one bounded context, and one word can name a different concept in each" is example 4; §Consequences "a term that moves to another bounded context is superseded by one linked to that one" holds, the successor belonging to one; "The terms written before this decision have no edge, and the projection cannot group them until they are linked" is the store before the migration, and stands.
- `ADR-20261202-2ay3 §Decision: Migrate the records once: renumber each record in place, and write a node for each past proposal at its own versions`: links each standing term to one bounded context.
- `BC-20261202-rngh: Record management`, `BC-20261202-s3d6: Record realization`, `BC-20261202-rjt8: Proposal context`: definitions of bounded contexts; untouched.
- `UW-20261015-nqdn` step 4 ("name the domain, its bounded contexts, ..."): a user workflow of the old shape; it names bounded contexts and links no term.
- The standing terms re-issued by the proposal-node change (`UL-20261202-6rs9`, `71v4`, `vjda`, `x1rd`, `za86`, `zd85`) each carry one BELONGS_TO edge.

## Dry run

Run in the same throwaway store and service as `rework-material/drafts/io-proposal-file/io-proposal-file.md`'s dry run (port 4797, loaded from `docs/`, the six earlier changes replayed, then `proposal-node.json` proposed and its 45 records accepted, then the I/O format spoke proposed and accepted); the standing store on port 4790 was not written, and afterwards held no `BR-20261203-rqpt`.

```
== check form bc-business-rule.json
The change would be applied; nothing was written.
exit 0
== propose bc-business-rule.json
Applied at 2026-12-03T01:04:26.728307731Z
exit 0
== accept it
Applied at 2026-12-03T01:04:26.904781218Z
exit 0
== check citations, after
exit 1 (21 lines)
identical to before
```

The versions are the throwaway store's. It shows the record is well formed and well joined; the service does not yet enforce the half of the rule that refuses a term with no bounded context (Task 41). The service was stopped by its pid.

## Candidate words awaiting agreement

- The title, `A term belongs to one bounded context`.
- The rule line, "Each term belongs to exactly one bounded context."
