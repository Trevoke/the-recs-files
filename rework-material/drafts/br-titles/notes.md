# Notes: shorter business rule titles

One proposal, `proposal.org`, source record `?br-90`: 16 successors of
standing business rules whose titles are over 65 characters, each titled by
a shorter sentence stating the same rule, and 14 moved edges of 7 records.
Nothing is retired. No term is new. BR-94 and BR-102 keep their titles, as
ruled, and so left the proposal: with nothing else to change, a successor of
either would be its record again.

Ruled (rework.org, "On the business rule titles draft", record keeper,
2026-12-10): BR-90 is titled "A record's title is short and tells its
reader why and when to open it" (the reader of its category is half the
rule); BR-94 and BR-102 keep their old titles; BR-104 is titled "The agent
acts on nothing a question leaves open until it is answered"; the other
fourteen as drafted, those a little over 65 characters kept. Questions 1 to
5 below are ruled.

Direction: the record keeper, 2026-12-10: shorten the business rule titles
over 65 characters, as TRF-161 did for the architectural decisions; rework.org,
"On the ADR titles draft": each title keeps the rule and the dropped detail
stays in the text (`BR-90: A record's title is short and tells a reader of its category why and when to open it`,
example 4); where a clause is half the rule, the title keeps both halves; 65
characters is the working mark, and BR-90 sets no number. A business rule's
title is a sentence stating its rule (`IO-114: The text of a business rule`).

Opened with `./recs-db show` before use: BR-90, BR-102, IO-106, IO-114,
IO-119, UC-125, UC-139, UI-64, UI-65, BR-69, BR-73, and each of the 18
standing business rules over the mark (the whole text, from `--json show`).
`./recs-db cited-by` each of the 18, UI-64 and UI-65.

## The titles

| Record | Old title (chars) | New title (chars) |
|--------|-------------------|-------------------|
| BR-66  | A record has edges only to its own category and the categories its category points to (85) | A record has edges only to its category and those it points to (62) |
| BR-70  | A proposal's records rest only on standing records and on one another (69) | A proposal's records rest only on standing ones and one another (63) |
| BR-80  | An updated edge goes to the successor and sections that carry what its record rests on (86) | An updated edge names the successor sections its record rests on (64) |
| BR-83  | Words their bounded context already has are not offered as candidates (69) | A candidate word is spelled like no term of its bounded context (63) |
| BR-86  | A proposed record's text cites in double brackets each term it uses and each use case it calls (94) | A proposed record's text cites each term used and use case called (65) |
| BR-87  | A proposed record's text cites in double brackets only records it has an edge to (80) | A proposed record's text cites only records it has an edge to (61) |
| BR-90  | A record's title is short and tells a reader of its category why and when to open it (84) | A record's title is short and tells its reader why and when to open it (70) |
| BR-91  | Withdrawn records, abandoned records and plans hold no invalidated sentence (75) | Withdrawn or abandoned records and plans hold no invalidated sentence (69) |
| BR-92  | A proposal moves each edge of a standing record to a record it supersedes (73) | A proposal moves each standing record's edge to what it supersedes (66) |
| BR-97  | recs-db refuses a file whose proposal would break an invariant the file shows (77) | recs-db refuses a file that shows it would break an invariant (61) |
| BR-99  | recs-db writes into a file the identifiers the service drew for it (66) | recs-db writes the identifiers the service drew into the file (61) |
| BR-100 | recs-db points a refusal of the service at the heading of the record it names (77) | recs-db points the service's refusal at the named record's heading (66) |
| BR-101 | recs-db writes a review file whole, at the path it is asked to write it to (74) | recs-db writes a review file whole, at the path asked for (57) |
| BR-104 | The agent acts on nothing a question leaves to the record keeper before they answer (83) | The agent acts on nothing a question leaves open until it is answered (69) |
| BR-105 | A use case fails with a subfunction it calls, unless it says otherwise (70) | A use case fails with a called subfunction unless it says otherwise (67) |
| BR-109 | recs-db reads no line of a block as a heading, an edge or a section (67) | recs-db reads no line of a block as a heading, edge or section (62) |

What each title leaves to the rule, where it stays word for word:
- BR-66: the list of which category points to which, and a supersede edge.
- BR-80: the retired, split and other-category cases, where the successor drafted has the edge instead.
- BR-83: "whatever its case", and that the candidate is for a new term. "Not offered" (the agent's act) became the rule's own wording, "is a word that no term ... is spelled as".
- BR-86, BR-87: "in double brackets, outside a block" (how a record's text cites, IO-117), and when it is checked (made or revised).
- BR-90: "of its category" (examples 1 and 5), and the reason.
- BR-92: which edges move (cites, uses, calls, imports, a term's bounded context), and the edges never moved.
- BR-97: the four invariants of DD-43, and the line pointed at.
- BR-100: "a handle of it, or the identifier of a record it retires".
- BR-101: "it is asked to write it to".
- BR-104: "goes on with work the question leaves nothing of" (not in the old title either).
- BR-105: what an extension of the calling step says, and that no use case repeats a subfunction's extensions.
- BR-109: the exception for a form that reads inside a block.

## Changed beyond the title

Each successor's text and edges are its record's (`--json show`); checked by
script: every text but those of BR-70, BR-86, BR-87, BR-92 and BR-101 is its
record's line for line. No record of the proposal has an edge to another, so
no edge is written to a handle.

- BR-92, examples 1 to 8: "When Ola agrees to her proposal" reads "When
  Ola agrees to Ola's proposal" (eight lines). Why: the logged fault (rework.org,
  found 2026-12-10: "BR-92's examples say 'her proposal' of Ola; Ola takes no
  pronoun"). "Ola's proposal", not "the proposal", as examples 3 and 7 also
  hold a record of Mara's, and examples 6 and 7 already say "Then Ola's
  proposal is accepted".
- BR-70, examples 4, 5 and 6: "When Mara agrees to her proposal" reads
  "When Mara agrees to Mara's proposal". Why: ruled (question 2), Mara
  takes no pronoun either. No other pronoun of Ola or Mara is in the drafted
  successors (checked by search).
- BR-101, example 1's label: "The one where Ola asks for the review file of
  her proposal" reads "... of Ola's proposal". Why: the same fault (Ola takes
  no pronoun), in a record superseded anyway; not logged.
- BR-86 (examples 1, 2, 5, 6) and BR-87 (examples 1 to 5): the example term
  "Quote" reads "Loan", "Expiry date" reads "Due date", "The quote screen"
  reads "The loan screen", and the word quote reads loan. Why: the logged
  fault (rework.org, open from TRF-131: "the examples of BR-75, BR-86 and
  BR-87 use an example term 'Quote', now also a term of Record management",
  `UL-91: Quote` (Record management)). "Loan" and "Loan period" are the
  example terms these two rules already use (BR-86 examples 4, 6, 8; BR-87
  example 4); "Due date" is the one word not already in them. No term of the
  project is spelled Loan or Due date. The edges are unchanged. Ruled
  (question 3): Loan and Due date stand.

## The other logged faults

- BR-92 examples 2 and 5 cite UI-64 (UI-52's successor) where the logged item
  says UI-65 (UI-46's successor) holds the reply: ruled (question 1), UI-64
  stays, and the item is closed.
- BR-69 example 4 and BR-73 example 2: out of scope, as neither is
  superseded (BR-69's title is 40 characters, BR-73's 52). Read: BR-69
  example 4 (Mara revises an accepted proposal) and BR-73 example 2 (Ola
  accepts an abandoned record) send to `UI-64: The reply that says why a
  write rule refused a record change`, where `UI-63: The reply that says a
  proposal is already accepted or abandoned` holds the reply for BR-69's
  case; BR-73's case is a record, not a proposal, so whether UI-63 holds it
  is less clear. Still open.
- BR-75's "Quote": out of scope (title 37 characters). Still open.
- BR-69's examples cite the record's status term where they mean the
  proposal's (rework.org, found 2026-12-09): out of scope. Still open.
- BR-92 never-moved edges (open from TRF-135): a question, not a fault in the
  text; untouched.
- BR-102's fifth example (follow-on from TRF-146): an addition to the rule,
  not a fault; not added.

## Other faults found, not fixed

- BR-94 (examples 1 to 4, 7), BR-97 (examples 1 to 3) and BR-99 (examples 1
  to 5) draft a term as ?quote, in proposals/quote.org, or name a proposal
  "Define a quote"; so do BR-110, IO-114 and IO-119, which are not in this
  proposal. Left as they stand, as ruled; logged in rework.org for each
  record's next change.

## Moves

14 edges of 7 standing records move to a successor: BR-89, BR-98, UC-125,
UC-129, UC-131, UC-132, UC-144 (BR-110's edge to BR-94 and UC-129's two to
BR-102 stay, as neither is superseded). BR-90 has no edge to it. No citer's
text names an old title in an edge's description (checked on the raw text:
each is bare, `[[BR-92]]`). `check-moves.py`: needed 14, held 14, missing 0,
extra 0.

## Check

`./recs-db check form rework-material/drafts/br-titles/proposal.org`:
"The change would be applied; nothing was written." (exit 0).

## Questions, ruled

Ruled (rework.org, "On the business rule titles draft", record keeper,
2026-12-10): 1 (a), UI-64 stays and the item is closed; 2, yes, Mara takes
no pronoun, BR-70's examples say "Mara's proposal"; 3, Loan and Due date
stand, the ?quote handles logged for each record's next change; 4, kept, as
BR-90 sets no number; 5, the alternative, now ?br-90's title. BR-94 and
BR-102 keep their old titles; BR-104 takes "The agent acts on nothing a
question leaves open until it is answered".

1. BR-92 examples 2, 3 and 5 (a missing move, refused at agreement) cite
   `UI-64: The reply that says why a write rule refused a record change`. The
   logged item says `UI-65: The reply that says a proposal lacks a successor or a move`
   holds that reply. Read against BR-102, they apply in two places: UC-125
   §5b1 (a write rule refuses the acceptance) cites BR-92 and UI-64; UC-139
   §2b1 (the agent, validating a proposal, finds a move not in it) cites
   UI-65. BR-92's examples say "the system refuses to accept it", which is
   UC-125 §5b1. Options: (a) UI-64 stays, and the logged item closes; (b)
   examples 2, 3 and 5 cite UI-65 §2 (example 3 is the same case, though the
   item names only 2 and 5), and UC-125 §5b1 is left naming UI-64 for the
   other rules. The draft holds (a).
2. BR-70 examples 4, 5 and 6 say "Mara agrees to her proposal". Does "Ola
   takes no pronoun" hold for Mara too? Not changed.
3. "Quote" in BR-86 and BR-87: is "Loan" and "Due date" the record keeper's
   word, or another? And do the ?quote handles and "Define a quote" in BR-94,
   BR-97 and BR-99 (and BR-110, IO-114, IO-119) fall under the same item,
   for a change of their own? The draft changes only the two the item names.
4. Titles over 65 characters, as BR-90 sets no number: BR-91 (69), whose
   three subjects are each the rule; BR-105 (67); BR-92, BR-100, BR-102 (66)
   (BR-102 has since left the proposal).
   Keep them, or other wordings?
5. BR-90's title drops "a reader of its category"; the draft takes it as
   detail (examples 1 and 5 hold it). If the record keeper reads it as half
   the rule: "A record's title is short and tells its reader why and when to
   open it" (70).

No rule found that holds more than one rule so that it cannot take a short
title: BR-66 and BR-80 stay whole (rework.org, ruling (29)); BR-102 and BR-105
each also say how their rule is applied, and their old titles, like the new,
state only the rule.
