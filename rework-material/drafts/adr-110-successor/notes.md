# Notes: The decision to move an edge in place holds its one choice, and a business rule says which edges move

One proposal, `proposal.org`, source record `?adr-110`: two successors and
four moves (4 edges). Nothing is retired, no term is new. The ruling is
rework.org, "Form questions, rulings 2026-12-09", item (32). Every record
named here was opened with `./recs-db show` before it was used: ADR-110,
ADR-96, ADR-107, BR-79, BR-80, BR-70, BR-66, BR-89, BR-90, BR-91, IO-74,
IO-75, IO-81, IO-84, DD-42, UC-105, UC-109, ADR-133, UL-51, UL-52, UL-78.
Each successor's text is the stored text (`--json show`) with only the
changes below.

## The successors

1. `?adr-110` succeeds `ADR-110: Move each edge that says what a record rests on to the successor of the record it names, in place`.
   - Title, new (`BR-90`, and the knowledge base entry on ADR titles: an
     imperative that states the choice, two to seven words in the sources):
     "Move an edge to a superseded record's successor, in place".
   - Context: unchanged; it keeps the forces and the three options.
   - Decision, new, one choice, "We will ...":
     "We will move, in place, an edge that names a record a proposal
     supersedes to that record's successor, and rewrite the text of the
     record that holds the edge where it cites it, at the version that
     accepts the proposal."
   - Decision, dropped:
     - which edges move (cites, uses, calls, imports, a term's edge to its
       bounded context) and which never move (a supersede edge, a proposal's
       edges, the edges of a withdrawn record or of a record of an open
       proposal): now in `?br-79`'s rule, with the citation of `ADR-107 §Decision`
       it carried;
     - "to that successor and the sections of it that carry what the record
       rests on, as the proposal holds them": `BR-80`'s rule holds it;
     - "That version records where each edge it moves pointed before, and
       the text it rewrites, as it stood.": restates `ADR-96 §Decision`.
       No citation of ADR-96 is added: ADR-96's Context already cites
       ADR-110 §Decision (moved to `?adr-110 §Decision` below), and a
       citation back would join the two both ways for nothing the decision
       rests on; the move of an edge does not rest on how its history is kept.
   - Consequences, kept: paragraph 1 without its last sentence, and the last
     sentence of paragraph 2 ("A record whose edges only move takes no
     successor."), which is what the choice answers in the Context's 29
     records.
   - Consequences, dropped:
     - "A withdrawn record's edges are as they were at the version that
       withdrew it.": the never-moved edges of a withdrawn record, now
       `?br-79` (example 6).
     - Paragraph 2 but its last sentence (two or more successors, another
       category, no section carries it, a retired record): `BR-80`'s rule
       holds it, and `UC-105 §7, §8` cite it.
     - Paragraph 3 (a proposal holds each edge it moves, refused at
       validation without one): `BR-79`'s rule holds it.
     - Paragraph 4 (a record of an open proposal keeps its edges; agreeing
       is refused while one names a record that no longer stands): the
       first half is now `?br-79` (example 7); the refusal is `BR-70`
       example 4. This is a third rule beyond the two the ruling names
       (see open question 1).
   - Not replaced by citations: `BR-66` gives an architectural decision
     edges only to terms, so the Consequences cannot cite `BR-79` or
     `BR-80`. The ruling allows dropping them; they are dropped, and the
     graph joins the two the other way, `?br-79` citing `?adr-110 §Decision`.
   - Edges: drops CITES `ADR-107 §Decision` from Decision; drops USES from
     Decision of UL-15, UL-51, UL-52, UL-60, UL-63 and from Consequences of
     UL-6, UL-49, UL-51, UL-63, UL-73, UL-74, UL-85, UL-86, whose sentences
     are gone.

2. `?br-79` succeeds `BR-79: A proposal moves each edge of a standing record to a record it supersedes` (title kept).
   - Why BR-79 and not BR-80: BR-79 is the rule on which edges a proposal
     must hold a move of; BR-80 is the rule on where a moved edge goes (the
     successor and sections). Which edges move and which never move is the
     first question, so it goes to BR-79. BR-80 is unchanged.
   - Rule, old: "Leaving out the edges of each record the proposal
     supersedes, a proposal is accepted only while it holds a move of each
     edge of a standing record to a record it supersedes."
   - Rule, new: the same sentence, then ": each edge by which the record
     cites, uses, calls or imports it, and each edge from a term to it as
     the term's bounded context, each moved as [[?adr-110 §Decision]]
     gives. A supersede edge, a proposal's edges, as [[ADR-107 §Decision]]
     gives them, and the edges of a withdrawn record or of a record of an
     open proposal are never moved."
   - The citation of `?adr-110 §Decision` is added (`BR-89`: a record cites
     where it rests on another); strike it if the record keeper prefers the
     rule without it.
   - Examples 1 to 4 unchanged. New, in the same example-mapping form:
     5 (a term's edge to its bounded context, its move missing, refused),
     6 (a withdrawn use case's edge is not moved), 7 (an edge of a record of
     Mara's open proposal is not moved), 8 (the successor's supersede edge
     is not moved). No example for a proposal's edges (see open question 3).
   - Edges: adds CITES `?adr-110 §Decision`, `ADR-107 §Decision`, `UI-45`
     from 5; USES `UL-15`, `UL-51`.

## Moves

Checked by script against `./recs-db --json cited-by` for ADR-110 and BR-79:
4 edges needed, 4 held, none missing, none extra.

- ADR-96, CITES ADR-110 §Decision from Context, to `?adr-110 §Decision`
- DD-42, CITES ADR-110 §Decision, to `?adr-110 §Decision`
- IO-81, CITES ADR-110 §Decision, to `?adr-110 §Decision`
- UC-109, CITES BR-79 from 5b1, to `?br-79`

Each still rests on what `?adr-110 §Decision` says: an edge moves to the
successor in place and the text is rewritten where it cites the edge.

`./recs-db check form proposal.org`: "The change would be applied; nothing
was written."

## Open questions

1. Paragraph 4 of the Consequences held a rule that `BR-70` example 4 holds,
   not `BR-79` or `BR-80`; I dropped it as the ruling drops the other two.
   Does the ruling reach it?
2. `?br-79` says some edges are "never moved". Whether a proposal holding a
   move of such an edge is refused is not settled by any record (`DD-42`
   v2 already forbids a move of a supersede edge). The rule as drafted
   states which edges move and makes no refusal of the others.
3. No example shows a proposal's edges never moving; I found no situation
   where a proposal's edge names a record another proposal supersedes that
   reads as more than the rule restated.

## Found, not fixed

- `IO-81`'s text cites `[[ADR-110]]` with no section, in "The service:",
  while its edge names `ADR-110 §Decision`; the text and the edge disagree
  on the section, and the move carries that disagreement to the successor.
