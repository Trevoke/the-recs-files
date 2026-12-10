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
| `?br-cited-words` | new BR | "A term is cited only by words its definition reads in place of" (61 characters, BR-117). In IO-122's form: "Rule: … since …", five examples, Ola with no pronoun, `EX-` identifiers in backticks as BR-113 writes them (a `[[EX-…]]` bracket outside a block would be read as an edge). Cites IO-117 (the words in the double brackets) and IO-137 (the definition and the second sense, the reason). Uses UL-15 Term, UL-99 Record, UL-105 Edge, UL-129 Citation (by its verb sense, cite). |
| `?uc-153` | UC-153 → successor | Text and edges regenerated from `./recs-db --json show UC-153`; one line changes, Business rules "- 2: … [[BR-141]]" gains "; [[?br-cited-words]]", and the edge `?br-cited-words from 2` is added. Diffed against the stored text: that line alone differs. |

The rule's text:

    Rule: The words in the double brackets that cite a term, as IO-117 gives
    them, are the term or an inflected form of it only where the term's
    definition reads in their place, and a verb that carries the term's
    meaning only where the term's record gives that verb a second sense,
    which reads in its place; a verb that does not carry a term's meaning is
    a plain word, with no edge and no double brackets; since the reader reads
    the term's definition, or the verb's second sense, in place of the words
    that cite it, as IO-137 gives each, and words the definition does not
    read in place of leave the sentence saying what no record says.

Examples: (1) a plural, loans, citing Loan, holds; (2) reserves citing the
second sense of Reserved, holds; (3) overdues, a noun, citing the adjective
Overdue, breaks; (4) loans, a verb, citing Loan, which gives no verb a second
sense, breaks; (5) books, a verb that does not carry Book's meaning, is a
plain word with no edge.

The rule reads its own words in place: "the double brackets that cite a
term" reads with UL-129's second sense, "mention by its identifier".

Path to the vision: UC-153 (`Draft a record in its category's form`) step 2,
"The agent drafts the record in its category's form from them", where every
record is drafted (var 2'), beside BR-89, BR-117 and BR-141. UC-153 is called
from UC-119 at 4, UC-137 at 3 and 3a1, UC-155 at 2.

BR-111: a business rule points to I/O records and terms; a use case to
business rules. BR-67: the rule's edges lead to IO-117, IO-137 and UL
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

1. Example 4: a verb that carries the meaning of a term whose record gives
   it no second sense. The rule says the citation breaks; it does not say
   what follows. The 2026-12-10 term form ruling leaves "a term of its own or
   a labelled second sense" to the record keeper case by case, and the verb
   question ruled (a) for cite, propose, stand, retire, reify, accept,
   supersede (and withdraw). Is (a) the rule for every such verb, so the
   example's Then can say the term's record takes a successor giving the verb
   a second sense, or does it stay case by case, as drafted?
2. A term that is itself a verb. IO-117's examples cite `EX-13: Lend` (and
   its successor `EX-21: Lend`) with the word lent: a verb term, cited by an
   inflected form. The rule's first clause lets that stand where the
   definition reads in place, but IO-137's writer line gives a definition's
   shape for a noun and an adjective only, not for a verb. Does a verb term
   stand (and IO-137 takes a line for a verb phrase), or does every verb come
   as a second sense, and IO-117's example take a successor?

## Other faults (listed, not fixed)

- UL-95 and UL-98 (Abandoned) give no verb a second sense, though records
  cite each with "abandons": they break this rule once it stands (already
  open in `rework.org`, with the verb senses of TRF-172).
- No sweep of the standing records for citations that break the rule was
  made; the records cited by inflected forms (e.g. UL-130 Proposed with
  "proposes", UL-133 Standing record with "stand") hold verb senses since
  TRF-172, but others were not checked.
