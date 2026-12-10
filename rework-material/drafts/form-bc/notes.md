# Notes: the form record for the bounded context category

One proposal, `proposal.org`, source record `?io-bc`: one new I/O record,
`?io-bc The title and text of a bounded context` (title a candidate), a
successor of `UC-140: Draft a record in its category's form`, and 3 move
headings (4 edges). Nothing retired, no term new. `./recs-db check form`
passes: "The change would be applied; nothing was written." (exit 0).

Rulings it rests on (rework.org): "Ruled (record keeper, 2026-12-10, agreeing
with the foreman's recommendations)" (1) to (4) under the form records plan;
ruling (7), (8), (9) and its words; titles ruling, option (b) ("the word for
a term and a bounded context", "a name for ... I/O ... whose text's first
sentence states the decision"); "Each category's title form is its own
decision, recorded with that category's form"; ruling (23); rework.org line
72, 2026-12-03 ("A bounded context is described by its purpose, the part of
the work it serves and for whom, in words no term defines, so it uses no
term"); "On the bounded-contexts draft" and Done: TRF-143. Plan:
`rework-material/analysis/form-records-plan.md` §0 and §2.

Opened with `./recs-db show`: IO-94, IO-95, IO-99, IO-90 (the four form
records), IO-85 (decision sentence then "Format:"), IO-86, IO-91, BC-1, BC-5,
BC-6, UC-133, and after TRF-151 IO-100, IO-101, BR-106, UC-140, ADR-115, DD-44, BR-66, BR-75, UL-49; `projection BC`,
`projection UL`, `cited-by UC-133` and `UC-140`, `proposals` (none open). Read:
`rework-material/form-research/bc.md` §4 to §6, the bounded-contexts draft.

## Rebase on TRF-151 (2026-12-10)

TRF-151 is accepted: `IO-100: The text of an I/O record`, `IO-101: A record in a file`
(succeeds `IO-91`), `BR-106` (succeeds `BR-93`), `BR-107` (succeeds
`BR-96`), `UC-140` (succeeds `UC-133`). Changes made:

- `?io-bc` CITES `IO-101` in place of `IO-91`; its first example's reading
  says "as [[IO-101]] gives it".
- `?io-bc` measured against `IO-100`: decision sentence on the first line,
  then "Format:", the notation and its standard and what the form is for,
  the grammar indented four spaces, prose, "The writer:" list, examples
  last, "Example, refused:". One change: `IO-100`'s writer asks the refused
  example's paragraph to say where the text is out of the form, so "the
  text is not in the form" becomes "the text is out of the form at its
  second line".
- `?uc-133` now supersedes `UC-140`, regenerated from it: §1 keeps
  `[[IO-100]]` and adds `[[?io-bc]]`; §var 2' keeps "an I/O record" and
  adds "a bounded context". Its edges are `UC-140`'s plus `?io-bc from 1`
  (script: no standing edge missing, one draft edge extra, that one).
- Moves recomputed against `cited-by UC-140`.

## The form record

- An I/O record (plan 0.1). Opens with the sentence stating the decision,
  then "Format:" and the notation (2026-12-10 ruling (4)); "Format: ABNF
  (RFC 5234), for …" is the plan's wording for 1.3 q1, which the I/O form
  draft sets.
- Holds the title form as well as the text, since each category's title
  form is recorded with its form (rework.org, "Each category's title form is
  its own decision"); hence the title names both.
- No "Each section:" list: a bounded context has no fields and no sections
  (`BR-66`, `IO-91`), so the record says that, as `IO-94` says "A business
  rule has no fields."
- What the grammar cannot say is in "The writer:" (plan 0.3): whom it
  serves, no citation and no word a term defines, no other bounded context
  (ruling (23)).
- Edges: CITES `IO-86` (VCHAR) and `IO-91` (the examples are records in a
  file); USES `UL-15`, `UL-63`, `UL-99`, `UL-102`, `UL-106`. All within
  `BR-66` for an I/O record (I/O and terms). No business rule, use case, UI or
  style guide record (plan 0.4).
- No attachment (2026-12-10 (1)); no why (2026-12-10 (2)).
- Examples: a made-up context, Lending, by handle `?lending`; one refused
  example (ruling (8)): two sentences on two lines, the second naming another
  context.

## The UC-140 successor

Changed lines only (2026-12-10 (3)):

- §1: "whose form [[IO-99]], [[IO-94]], [[IO-95]], [[IO-90]] or [[IO-100]] gives."
  becomes "whose form [[IO-99]], [[IO-94]], [[IO-95]], [[IO-90]], [[IO-100]] or
  [[?io-bc]] gives." CITES gains `?io-bc from 1`.
- §var 2': "…, a ubiquitous language record or an architectural decision, …"
  becomes "…, a ubiquitous language record, a bounded context or an
  architectural decision, …".

Everything else is `UC-140` as it stands.

## Moves

Every edge of a standing record to `UC-140` moves to `?uc-133`. Script check
against `./recs-db --json cited-by UC-140`: needed 4, held 4, missing 0,
extra 0.

- `UC-119: Create a proposal`: CALLS from 4
- `UC-134: Revise a proposal`: CALLS from 2
- `UC-137: Supersede an accepted record`: CALLS from 3 and from 3a1

## Questions for the record keeper

1. **A fixed "Gives …" opening** (plan §2.3 q1). Recommendation taken: not
   fixed; the grammar is one sentence and the writer says it names whom the
   context serves. The examples open "Gives", as all three standing contexts
   do. Should the purpose open on a fixed verb?
2. **The title of the form record**: "The title and text of a bounded
   context" (candidate), a name, beside the plan's candidate "The text of an
   I/O record" for the I/O form. Agreed, or another name?
3. **One line.** The grammar holds the purpose on one line (`purpose LF`), as
   the three standing contexts are written; the rulings say one sentence,
   not one line. Keep one line?
4. **"for now".** Ruling (23) says a bounded context lists no relationships
   "for now"; the writer line "names no other bounded context" holds it with
   no "for now", since a record changes only by a successor. Right reading?
5. **Whether a context's name may be used uncited in other records** (plan
   §2.3 q2). Left out of the form, as the plan recommends.
6. **Who refuses the refused example.** `BR-93: A file or object not wholly in its form is refused whole`
   and its successor `BR-106` list the I/O records whose form recs-db holds
   a file to; `BR-106` does not cite the new form, so no record says recs-db
   refuses a bounded context's text out of it. `IO-100`'s writer asks for a
   refused example "wherever a business rule refuses a text out of the
   form", which no rule does here; the draft keeps one, by ruling (8) and
   the brief. Plan 0.11 owes a successor only for forms with sections.
   Should `BR-106` cite this form too?

## Other faults (listed, not fixed)

- The four standing form records (`IO-90`, `IO-94`, `IO-95`, `IO-99`) do not
  yet take `IO-100`'s opening (decision sentence, "Format:") and carry no
  refused example; at their next change (logged).
- `UC-140 §1` gives "the template and the examples", which do not exist as
  files for any category until the attachments proposal (2026-12-10 (1)).
- `IO-101`'s text entry ("a record of any other category has no fields and
  no sections") still holds for a bounded context, which has none; no
  successor needed.
