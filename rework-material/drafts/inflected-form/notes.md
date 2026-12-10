# Notes: a term is cited only by words its definition reads in place of

One proposal, `proposal.org`, source record `?br-cited-words`: one new
business rule, one successor (UC-153) and the moves of 4 edges of 3 standing
records. Nothing is retired. No term is new.

Direction: the record keeper (`rework.org`):
- "On the term form draft" (2026-12-10): "a citation's words may be an
  inflected form of the term only where the term's definition reads in their
  place; where a verb is needed, a term of its own or a labelled second sense
  is the record keeper's choice, case by case"; the open item "The
  inflected-form rule … is ruled but held by no record".
- The verb question (2026-12-10): (a), a labelled second sense for the verb;
  done by TRF-172 (IO-137, UL-129..UL-137).
- 2026-12-06: a verb is a use of a term where it carries the term's meaning:
  it takes an edge and a bracket like any other use; where it does not, it
  takes neither.

## The records

| Handle | Record | What it is |
|--------|--------|------------|
| `?br-cited-words` | new BR | "A word cites a term only where its definition could replace it", in the plain wording the record keeper agreed (2026-12-10). In IO-122's form: "Rule: … since …", five examples, Ola with no pronoun, `EX-` identifiers in backticks as BR-113 writes them (a `[[EX-…]]` bracket outside a block would be read as an edge). Cites IO-137 (the definition and the verb sense, the reason). Uses UL-15 Term, UL-105 Edge, UL-129 Citation (by its verb sense, cite) in the rule, and UL-99 Record in examples 2 and 4, bracketed at its first use in example 2 since the rule no longer says it. The IO-117 edge of the first draft is dropped. |
| `?uc-153` | UC-153 → successor | Text and edges regenerated from `./recs-db --json show UC-153`; one line changes, Business rules "- 2: … [[BR-141]]" gains "; [[?br-cited-words]]", and the edge `?br-cited-words from 2` is added. Diffed against the stored text: that line alone differs. |

The rule's text:

    Rule: A word cites a term only where you could replace the word with
    the term's definition, or, for a verb, with the term's verb sense, and
    the sentence still reads; any other word is a plain word, with no edge,
    since the reader reads the definition in place of the word, as IO-137
    gives it.

Examples: (1) a plural, loans, citing Loan, holds; (2) reserves citing the
verb sense of Reserved, holds; (3) overdues, a noun, citing the adjective
Overdue, breaks; (4) loans, a verb, citing Loan, which has no verb sense,
breaks, and the term's record takes a verb sense; (5) books, a verb that does
not carry Book's meaning, is a plain word with no edge. In the examples,
"second sense" became "verb sense", and example 5 no longer says "no double
brackets", to match the rule's wording.

Path to the vision: UC-153 (`Draft a record in its category's form`) step 2,
"The agent drafts the record in its category's form from them", where every
record is drafted (var 2'), beside BR-89, BR-117 and BR-141. UC-153 is called
from UC-119 at 4, UC-137 at 3 and 3a1, UC-155 at 2.

BR-111: a business rule points to I/O records and terms; a use case to
business rules. BR-67: the rule's edges lead to IO-137 and UL
records, none of which can point to a use case or a business rule (BR-111),
so no chain leads back.

## Moves

UC-153's four calls edges move to `?uc-153`: UC-119 from 4, UC-137 from 3
and from 3a1, UC-155 from 2.

`rework-material/drafts/form-io/check-moves.py`:

    superseded: {'UC-153': '?uc-153'}
    needed 4 held 4 missing 0 extra 0

`./recs-db check form ../rework-material/drafts/inflected-form/proposal.org`:

    The change would be applied; nothing was written.

## Questions

Both ruled (record keeper, 2026-12-10, through the coordinator):

1. A verb carrying the meaning of a term with no verb sense: a verb sense is
   the fix for every such verb. Example 4's Then says "the term's record
   takes a verb sense".
2. A term that is itself a verb (IO-117's `EX-13: Lend`, cited by lent;
   IO-137 gives a definition's shape for a noun and an adjective only):
   logged for IO-117's next change, not settled here.

## Other faults (listed, not fixed)

- UL-95 and UL-98 (Abandoned) give no verb a second sense, though records
  cite each with "abandons": they break this rule once it stands (already
  open in `rework.org`, with the verb senses of TRF-172).
- No sweep of the standing records for citations that break the rule was
  made; the records cited by inflected forms (e.g. UL-130 Proposed with
  "proposes", UL-133 Standing record with "stand") hold verb senses since
  TRF-172, but others were not checked.
