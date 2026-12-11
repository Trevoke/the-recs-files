# The examples' identifiers: inventory, register, proposal size

The record keeper's ruling (2026-12-11, rework.org "The examples' identifiers"):
the examples share one set of identifiers across all records, kept in a
register in the knowledge base. This draft holds the inventory (below), the
register (`register.org`, in the form of a knowledge base entry; it moves to
`docs/knowledge-base/` only when the record keeper agrees), and the size of
the proposal. No `proposal.org`: the sweep is 31 records, over the ~25 the
card set as the limit.

Read from the records store on 2026-12-10: 191 standing records, by the
service's HTTP read routes (`/projections/KIND`, `/records/ID`,
`/records/ID/cited-by`); no open proposal.

## Second pass: the register redrawn on "On the example register"

The record keeper agreed (rework.org, "On the example register", 2026-12-11):
(1) every example is set in one made-up system, the lending library, and no
example takes one of the system's own record titles; (2) example proposals
take the prefix EXP-; (3) one style guide record says examples use the
knowledge base entry, IO-100, IO-104 and IO-105 citing it; (4) one sweep
proposal. `register.org` is redrawn on (1) and (2); its last table lists each
recast. The first pass's sections below stand for the inventory; where they
give TRF- numbers or a non-library entry, the register now gives EXP- and the
recast.

The redrawn register: 72 entries, 65 EX records (the bounded context and
one data description among them) and 7 EXP proposals, and EX-99, held by
none.
Recast as library records: the widgets (EX-8, to Renew a loan), job
notifications (EX-4, to Use pub/sub for overdue notices; EXP-11), the nightly
backups of the records (EX-9, to the loans), BR-102's records about citations,
edges, comments, review files and replies (to due-date and date style guide
records, a loan slip, the renewal receipt and the loan screen), IO-117's
"Validate a proposal against the standing records" (to Take a payment),
UI-64's "Send a proposal" (to Renew a loan), IO-132's Proposal, Identifier and
Retirement (to Loan, Loan id and a Renewal type), and 7 business rules whose
examples name this system's own records by title: "Serve the records service
over HTTP" and "over MCP" (BR-61, BR-73, BR-134, BR-135, BR-143, BR-146, to
Serve the catalogue over HTTP and over gRPC) and "Only standing records count
in a decision" (BR-140, to A loan lasts 14 days, superseded by A loan lasts
21 days).

### The proposal is over the limit: stopped after the register

The sweep would supersede 51 standing records and propose one new style
guide record, 52 records, over the ~45 at which the card stops:

- the 31 of the first pass: BR-102, BR-103, BR-113, BR-122, BR-124, BR-142,
  BR-145, BR-148, BR-150, IO-104, IO-105, IO-117, IO-132, IO-137, IO-140,
  IO-142, SG-15, SG-16, SG-17, SG-20, SG-24, SG-27, UI-61, UI-62, UI-64,
  UI-65, UI-70, UI-71, UI-74, UI-81, UI-82;
- 12 for EXP- and the job notifications: BR-123, BR-130, BR-139, BR-144,
  IO-125, IO-138, IO-139, IO-141, SG-26, UI-79, UI-80, and SG-22 for the
  widgets;
- IO-100, to cite the style guide record in place of its "prefix EX" line
  (IO-104 and IO-105 are among the 31);
- 7 for this system's own titles in their examples: BR-61, BR-73, BR-134,
  BR-135, BR-140, BR-143, BR-146;
- the new style guide record.

Without the 7 business rules that name this system's records by title only
(no identifier), the sweep is 45 records.

### Questions for the record keeper

1. The sweep is 52 records. One proposal, as ruling (4) says, over the
   limit; or the 45 now, and the 7 business rules that name this system's
   records by title in a second proposal? Recommendation: the 45 and then
   the 7, as the 7 change only words of their examples and none of their
   identifiers, so the two proposals touch no record in common.

2. The write rules in UI-64's examples, "A citation names a step that
   exists" and "A proposal's records rest only on standing records and on
   one another", are rules of the records, as UI-64 is the reply that says
   why a write rule refused a record change: a library rule would not refuse
   a record change, so a recast changes what the example shows. Options:
   (a) keep them, made-up records rules under EX identifiers, an exception
   to (1); (b) name the system's own write rules by their identifiers;
   (c) recast as library business rules. Recommendation: (a), since the
   example shows recs-db's reply, which only a rule of the records gives,
   and an invented title keeps ADR-171 §Consequences.

3. IO-140 §proposal says the service draws "TRF, "-" and a number, as
   ADR-186 §Decision gives, e.g. "TRF-7"", and IO-139's and IO-141's grammar
   take a proposal identifier as IO-130 gives it. Examples with EXP-7 show a
   proposal identifier the service never draws. Should IO-140 §proposal's
   "e.g." stay TRF-7 while its examples show EXP-7? Recommendation: the "e.g."
   stays, as it says what the service draws, and the style guide record says
   that an example's proposal is EXP and a number.

4. The candidate titles: EX-22, EX-31, EX-32/EX-43, EX-38, EX-41, EX-42,
   EX-57, EXP-12.

## Method

- Every `EX-n`, `TRF-n`, and any identifier of a real category used for a
  made-up record (`UL-36` in BR-142) in a standing record's text.
- Section: a business rule's or decision's section key, as the store gives it.
  The store reads no section of an I/O, UI or style guide record yet
  (rework.org), so for those the example's or sample's label stands in.
- What it names: the title the example gives; where it gives none, inferred
  from the example (marked "unnamed"). The category is inferred where the
  example does not say it (e.g. BR-102's records).
- The register keeps, for each made-up record, the identifier most standing
  records already use for it; ties go to the one whose keeping leaves a
  record unchanged (e.g. EX-44 stays with UI-83's rule, so UI-83 does not
  change, as BR-102 and UI-70 change anyway). A record that loses its
  identifier takes a number no standing record uses for anything, and a
  successor a number above its predecessor's.
- Not counted as made-up records: ADR-186 §Consequences "UC-1, BR-12, TRF-13"
  (the form of an identifier, illustrated), ADR-188 §Consequences "TRF-1" (a
  fact of this store), BR-84's "BR-20261202-zz9q" (a record that does not
  exist, in the old dated form).

## Summary

- 49 standing records name a made-up record: 290 occurrences (record, section,
  identifier), 59 identifiers.
- 24 identifiers name more than one record across the records (the clashes,
  below); 12 made-up records are named by more than one identifier (Renew a
  loan by six: EX-3, EX-12, EX-4, EX-50, EX-6, EX-60; Loan by six: EX-36,
  EX-2, EX-40, EX-14, EX-6, UL-36).
- The register holds 80 made-up records (73 EX, 7 TRF) and EX-99, held by
  none.
- Under it, 31 standing records change, 18 stay as they are.

## Clashes: an identifier that names more than one record

| Identifier | Records it names (where) |
|---|---|
| EX-2 | term Loan (BR-113, BR-148, SG-20, UI-74); bounded context Lending (IO-126, IO-138, IO-139, IO-141); decision Serve the catalogue over HTTP (UI-62) |
| EX-3 | use case Renew a loan (BR-113, IO-126, IO-138, IO-139, IO-141, IO-142, UI-65, UI-70, UI-83); term Due date (IO-104); decision Serve the catalogue over HTTP and gRPC (UI-62) |
| EX-4 | decision Use pub/sub for job notifications (10 records); rule A loan lasts 14 days and renews twice (BR-113); use case Renew a loan (UI-61, UI-62, UI-64); use case Send a proposal (UI-64) |
| EX-5 | use case Return a book (BR-113, IO-138, IO-139, IO-141, IO-142); term Borrower (IO-137); decision Speak the library's language (SG-16, SG-24, UI-65) |
| EX-6 | rule A late book is fined (BR-113); term Loan (SG-24); use case Renew a loan (UI-65) |
| EX-7 | term Book (BR-148, IO-126, IO-138); rule A citation names a step that exists (UI-64); use case Pay a fine (UI-65) |
| EX-8 | use case Frobnicate the widgets (SG-15, SG-22, SG-24); UI The loan screen (UI-64) |
| EX-9 | Renew a loan's successor (BR-113); decision Back up the records every night (IO-142); Frobnicate the widgets, a wrong identifier on purpose (SG-24); use case Lend a book (UI-64) |
| EX-11 | rule A loan lasts 14 days (BR-113); UI The reply that tells a librarian a book was withdrawn (UI-71) |
| EX-12 | rule A loan renews twice (BR-113, IO-126, IO-138); use case Renew a loan (BR-122, IO-117, IO-140, SG-17, SG-27, UI-64, UI-82); an unnamed decision with §Decision (IO-132); UI The reply that tells a librarian a book is no longer on the shelf (UI-71) |
| EX-13 | Loan's successor (BR-113 §3); Lending (BR-113 §5); Lend (IO-117); Renew a loan's successor (IO-141, IO-142); the record abandoned with TRF-10 (IO-142); UI The reply that tells a librarian why a loan was refused (UI-71); Renewal (UI-74) |
| EX-14 | term Overdue (BR-148); term Loan (IO-105, IO-137); UI The reply … why a loan was refused, its replacement (UI-71) |
| EX-15 | use case Renew a loan for a fixed period (IO-117, IO-140, SG-17, SG-27, UI-64, UI-82); use case Withdraw a book (UI-71) |
| EX-20 | term Citation (BR-102); style guide Due date (IO-104, IO-105); data description Identifier (IO-132) |
| EX-21 | term Reserved (BR-148); Lend's successor (IO-117) |
| EX-31 | style guide Citation (BR-102); an unnamed UI record with §2 (IO-105); term Proposal (IO-132) |
| EX-40 | use case Review a proposal (BR-102); term Loan (SG-15, SG-27, UI-70, UI-82); term Due date (UI-74) |
| EX-41 | UI The reply that shows a proposal (BR-102); term Hold (UI-70) |
| EX-42 | I/O A review file holds each record's text (BR-102); term Renewal (UI-70) |
| EX-43 | style guide An edge is written … with its record name (BR-102); term Reservation (UI-70) |
| EX-44 | style guide Date (BR-102); rule A loan is renewed only before it is due (UI-70); rule A loan is renewed until the day it is due ends (UI-83) |
| EX-46 | style guide Date in a loan file (BR-102); Loan's successor (SG-27, UI-82) |
| TRF-7 | Define a loan (12 records); an untitled proposal of the rule A loan is due back after thirty days (BR-145) |
| TRF-9 | Renew loans for a fixed period (BR-139, IO-139, IO-141, IO-142); Stop sending job notifications over pub/sub (UI-81) |

## Register choices the record keeper may want to see

- Two successors of Renew a loan are kept apart: EX-13, titled Renew a loan,
  which TRF-9 proposes (BR-113, IO-141, IO-142), and EX-15, Renew a loan for a
  fixed period (six records). Merging them into EX-15 would change IO-141 too
  (and the titles in BR-113 and IO-142). IO-117 calls EX-15 "Renew a loan" and
  takes the title "Renew a loan for a fixed period" with its other changes.
- Loan has two different successors in different examples: EX-46 (Loan, in
  BR-113 §3, SG-27, UI-82) and EX-49 (Lending, in BR-113 §5). The register
  gives the lineage the examples say, not one history.
- IO-142's abandoned TRF-10 abandons EX-13, which its open TRF-9 proposes in
  the example before: an abandoned record keeps its identifier (BR-145), so
  the register gives the abandoned one EX-74, and TRF-10 stays.
- IO-105's two due-date style guide records (EX-20 and EX-25) are one, EX-20.
- IO-132's unnamed decision (EX-12 §Decision) becomes EX-28 Speak the
  library's language §Decision; BR-126 §2's EX-12, unnamed and inside a block,
  stays.
- Unnamed records given titles marked (candidate): EX-22 "Exit statuses and
  streams of the loans command" (IO-105), EX-75 "The end of a reply at the
  desk" (IO-105), TRF-12 "Lend books for thirty days" (BR-145).

## The proposal: not drafted

The sweep is over the limit: 31 successors, and 102 edges held by 41 other
standing records would move (the `cited-by` edges of the 31 from records
outside them; UI-64 alone has 35, UI-70 10, IO-117 7, UI-62 7). The
records the proposal would hold, each with the identifiers it changes
(old -> register):

| Record | Changes |
|---|---|
| BR-102 | EX-20 -> EX-55 (Citation, term); EX-44 -> EX-39 (Date); EX-46 -> EX-48 (Date in a loan file) |
| BR-103 | EX-50 -> EX-3 (Renew a loan); EX-51 -> EX-5 (Return a book) |
| BR-113 | EX-4 -> EX-1; EX-2 -> EX-36 (Loan); EX-9 -> EX-13 (Renew a loan's successor); §3 EX-13 -> EX-46 (Loan's successor); §5 EX-13 -> EX-49 (Lending) |
| BR-122 | EX-12 -> EX-3 (Renew a loan) |
| BR-124 | EX-60 -> EX-3; EX-62 -> EX-5; EX-63 -> EX-6 (A late book is fined) |
| BR-142 | UL-36 -> EX-36 (Loan) |
| BR-145 | EX-50 -> EX-3; TRF-7 -> TRF-12 |
| BR-148 | EX-2 -> EX-36 (Loan) |
| BR-150 | EX-50 -> EX-3 |
| IO-104 | EX-3 -> EX-37 (Due date, term) |
| IO-105 | EX-14 -> EX-36 (Loan); EX-25 -> EX-20 (Due date, style guide); EX-31 -> EX-75 |
| IO-117 | EX-12 -> EX-3; EX-13 -> EX-76 (Lend); EX-21 -> EX-77 (Lend's successor); EX-15's title "Renew a loan" -> "Renew a loan for a fixed period" |
| IO-132 | EX-12 -> EX-28; EX-20 -> EX-57 (Identifier); EX-31 -> EX-56 (Proposal) |
| IO-137 | EX-5 -> EX-19 (Borrower); EX-14 -> EX-36 (Loan) |
| IO-140 | EX-12 -> EX-3 |
| IO-142 | EX-13 -> EX-74, in "Example, an abandoned proposal" only |
| SG-15 | EX-40 -> EX-36 (Loan) |
| SG-16 | EX-5 -> EX-28 (Speak the library's language) |
| SG-17 | EX-12 -> EX-3 |
| SG-20 | EX-2 -> EX-36 (Loan) |
| SG-24 | EX-5 -> EX-28; EX-6 -> EX-36 (Loan) |
| SG-27 | EX-12 -> EX-3; EX-40 -> EX-36 (Loan) |
| UI-61 | EX-4 -> EX-3 (Renew a loan) |
| UI-62 | EX-2 -> EX-29; EX-3 -> EX-34 (Serve the catalogue …); EX-4 -> EX-3 |
| UI-64 | EX-7 -> EX-58; EX-8 -> EX-53 (The loan screen); EX-9 -> EX-59 (Lend a book); EX-4 -> EX-3 (Renew a loan) and EX-4 -> EX-61 (Send a proposal); EX-12 -> EX-3 |
| UI-65 | EX-5 -> EX-28 (first example only); EX-6 -> EX-3; EX-7 -> EX-71 (Pay a fine) |
| UI-70 | EX-40 -> EX-36; EX-41 -> EX-24; EX-42 -> EX-23; EX-43 -> EX-27; EX-44 -> EX-64 |
| UI-71 | EX-11 -> EX-66; EX-12 -> EX-65; EX-13 -> EX-68; EX-14 -> EX-69; EX-15 -> EX-67 |
| UI-74 | EX-2 -> EX-36 (Loan); EX-13 -> EX-23 (Renewal); EX-40 -> EX-37 (Due date) |
| UI-81 | TRF-9 -> TRF-11 |
| UI-82 | EX-12 -> EX-3; EX-40 -> EX-36 (Loan) |

Unchanged (18): BR-123, BR-126, BR-130, BR-138, BR-139, BR-144, IO-125,
IO-126, IO-130, IO-138, IO-139, IO-141, SG-13, SG-22, SG-26, UI-79, UI-80,
UI-83.

## Questions for the record keeper

1. The sweep is 31 records with 102 moved edges, over the limit set for one
   draft. One proposal, or one per category (BR 9, IO 7, SG 7, UI 8)?
   Recommendation: one proposal, as rework.org asks for "a pass of its own";
   each successor changes only identifiers, so it reads quickly, and
   check-moves.py checks the moves whole.

2. Should a record say that examples use the register?

   The vision: "Every record keeper holds the whole truth of their system in
   records that never contradict one another."

   No use case holds this situation; it is in the form of every category's
   records.

   The words: `UL-129: Citation` (Record management), a mention of a record
   or of a heading of the knowledge base; `UL-122: Knowledge base` (Record
   management).

   The rule: IO-100, IO-104 and IO-105 each say, in their writer lists, that
   an example "names only made-up records … by the prefix EX"; IO-102,
   IO-115, IO-118, IO-122, IO-132 and IO-137 say nothing of it. A record may
   cite a knowledge base heading: `UL-129: Citation` includes one, and
   ADR-181 §Context names a heading in its text. `BR-89: A record cites
   another record rather than restate it` and `BR-149: A record holds one
   decision` bear on where the decision goes.

   The options: (a) one style guide record whose rule is that an example
   names a made-up record by the identifier and title the register's heading
   gives, citing that heading in words, with IO-100, IO-104 and IO-105 citing
   it in place of their own "prefix EX" line at their next change; (b) the
   same sentence added to the writer list of every category's form; (c) no
   record; AGENTS.md and the knowledge base entry only.

   Recommendation: (a). One decision in one record (BR-149), cited rather
   than restated in three forms (BR-89), and it holds where the six forms
   that say nothing now are silent. Its title and the register's word are
   still to agree: "register" and "example library" are the ruling's words,
   and no term holds them; the draft entry's heading avoids both.

3. The candidate titles of the three unnamed records (EX-22, EX-75, TRF-12)
   and the choices under "Register choices" above (two successors of Renew a
   loan kept apart; Loan's two successors).

Also open: the examples' TRF numbers (TRF-6 to TRF-12) are also the
identifiers of this store's own accepted proposals (TRF-7 is "Records are
written in org"); IO-100 lets a format's own identifier keep its prefix, so
no record is broken, but a reader of this system's records can mistake one
for the other.

## Other faults found (listed, not fixed)

- Only IO-100, IO-104 and IO-105 say examples name made-up records by the
  prefix EX; the forms IO-102, IO-115, IO-118, IO-122, IO-132 and IO-137 do not.
- BR-142 §1 names UL-36 as a made-up identifier; UL-36 is a real record of
  this store (superseded).
- One identifier, two records, within one record: SG-20 (EX-36 and EX-2 both
  Loan), UI-64 (EX-4 is Renew a loan and Send a proposal), UI-65 (EX-5 is
  Speak the library's language and Return a book), IO-142 (EX-13 proposed by
  open TRF-9 and abandoned with TRF-10), IO-105 (EX-20 and EX-25 for one due
  date rule), BR-113 (EX-13 is Loan in §3 and Lending in §5).
- BR-145's TRF-7 proposes a business rule, where 12 records' TRF-7, Define a
  loan, proposes the term Loan.
- Some examples take this system's own records' titles, where ADR-171
  §Consequences says every example is invented: "The reply that shows a
  proposal" (BR-102; UI-71's title), "Review a proposal" (BR-102; UC-163),
  "Send a proposal" (UI-64; UC-132), "Validate a proposal against the
  standing records" (IO-117; UC-139), the terms Citation, Proposal and
  Identifier (BR-102, IO-132; UL-129, UL-73, UL-127), and "A comment in code
  is a citation and nothing else" (BR-102; ADR-182 is "A comment in code or a
  test is a citation and nothing else").
- UI-70's examples quote this system's vision ("Every record keeper holds the
  whole truth …") for a library situation; UI-83 quotes a library vision.
- The examples span several made-up systems: the library, the widgets (EX-8),
  a catalogue service (EX-29, EX-34), job notifications and backups (EX-4,
  EX-9), and the records themselves (BR-102, IO-117, IO-132, UI-64).

## Inventory

Each identifier in each section of each standing record, what it names, and
its identifier in the register; "(changes)" where they differ.

| Record | Section | Identifier | Names (category: title) | Register |
|---|---|---|---|---|
| BR-102 | §1 | EX-31 | style guide record: Citation | EX-31 |
| BR-102 | §1 | EX-32 | style guide record: An edge is written in a record's text in double brackets | EX-32 |
| BR-102 | §1 | EX-33 | architectural decision: A comment in code is a citation and nothing else | EX-33 |
| BR-102 | §1 | EX-20 | term: Citation | EX-55 (changes) |
| BR-102 | §1 | EX-35 | style guide record: Citation, successor | EX-35 |
| BR-102 | §2 | EX-31 | style guide record: Citation | EX-31 |
| BR-102 | §2 | EX-38 | style guide record: Title in a reply | EX-38 |
| BR-102 | §3 | EX-40 | use case: Review a proposal | EX-40 |
| BR-102 | §3 | EX-41 | UI record: The reply that shows a proposal | EX-41 |
| BR-102 | §3 | EX-42 | I/O record: A review file holds each record's text | EX-42 |
| BR-102 | §3 | EX-31 | style guide record: Citation | EX-31 |
| BR-102 | §3 | EX-32 | style guide record: An edge is written in a record's text in double brackets | EX-32 |
| BR-102 | §3 | EX-43 | style guide record: An edge is written in a record's text with its record name | EX-43 |
| BR-102 | §4 | EX-44 | style guide record: Date | EX-39 (changes) |
| BR-102 | §4 | EX-45 | UI record: The renewal screen | EX-45 |
| BR-102 | §4 | EX-46 | style guide record: Date in a loan file | EX-48 (changes) |
| BR-103 | §1 | EX-50 | use case: Renew a loan | EX-3 (changes) |
| BR-103 | §1 | EX-51 | use case: Return a book | EX-5 (changes) |
| BR-103 | §1 | EX-52 | use case: Find a loan | EX-52 |
| BR-103 | §2 | EX-50 | use case: Renew a loan | EX-3 (changes) |
| BR-103 | §2 | EX-51 | use case: Return a book | EX-5 (changes) |
| BR-103 | §2 | EX-53 | UI record: The loan screen | EX-53 |
| BR-103 | §3 | EX-50 | use case: Renew a loan | EX-3 (changes) |
| BR-103 | §3 | EX-51 | use case: Return a book | EX-5 (changes) |
| BR-103 | §4 | EX-50 | use case: Renew a loan | EX-3 (changes) |
| BR-103 | §4 | EX-51 | use case: Return a book | EX-5 (changes) |
| BR-103 | §4 | EX-54 | use case: Validate that a loan is open | EX-54 |
| BR-113 | §1 | EX-5 | use case: Return a book | EX-5 |
| BR-113 | §1 | EX-3 | use case: Renew a loan | EX-3 |
| BR-113 | §1 | EX-9 | use case: Renew a loan, successor that keeps its title | EX-13 (changes) |
| BR-113 | §2 | EX-5 | use case: Return a book | EX-5 |
| BR-113 | §2 | EX-4 | business rule: A loan lasts 14 days and renews twice | EX-1 (changes) |
| BR-113 | §2 | EX-11 | business rule: A loan lasts 14 days | EX-11 |
| BR-113 | §2 | EX-12 | business rule: A loan renews twice | EX-12 |
| BR-113 | §3 | EX-5 | use case: Return a book | EX-5 |
| BR-113 | §3 | EX-2 | term: Loan | EX-36 (changes) |
| BR-113 | §3 | EX-13 | term: Loan, successor | EX-46 (changes) |
| BR-113 | §4 | EX-5 | use case: Return a book | EX-5 |
| BR-113 | §4 | EX-6 | business rule: A late book is fined | EX-6 |
| BR-113 | §5 | EX-5 | use case: Return a book | EX-5 |
| BR-113 | §5 | EX-2 | term: Loan | EX-36 (changes) |
| BR-113 | §5 | EX-13 | term: Lending | EX-49 (changes) |
| BR-122 | §1 | EX-12 | use case: Renew a loan | EX-3 (changes) |
| BR-122 | §2 | EX-4 | architectural decision: Use pub/sub for job notifications | EX-4 |
| BR-123 | §1 | TRF-7 | proposal: Define a loan | TRF-7 |
| BR-123 | §1 | EX-36 | term: Loan | EX-36 |
| BR-123 | §1 | EX-4 | architectural decision: Use pub/sub for job notifications | EX-4 |
| BR-124 | §1 | EX-60 | use case: Renew a loan | EX-3 (changes) |
| BR-124 | §2 | EX-60 | use case: Renew a loan | EX-3 (changes) |
| BR-124 | §2 | EX-62 | use case: Return a book | EX-5 (changes) |
| BR-124 | §2 | EX-63 | business rule: A late book is fined | EX-6 (changes) |
| BR-124 | §3 | EX-60 | use case: Renew a loan | EX-3 (changes) |
| BR-126 | §2 | EX-12 | any: a record named in a block (unnamed) | EX-12 |
| BR-130 | §4 | EX-4 | architectural decision: Use pub/sub for job notifications | EX-4 |
| BR-130 | §6 | EX-4 | architectural decision: Use pub/sub for job notifications | EX-4 |
| BR-138 | §2 | EX-36 | term: Loan | EX-36 |
| BR-139 | §1 | TRF-9 | proposal: Renew loans for a fixed period | TRF-9 |
| BR-139 | §2 | EX-37 | term: Due date | EX-37 |
| BR-139 | §2 | TRF-7 | proposal: Define a loan | TRF-7 |
| BR-139 | §3 | TRF-9 | proposal: Renew loans for a fixed period | TRF-9 |
| BR-142 | §1 | TRF-7 | proposal: Define a loan | TRF-7 |
| BR-142 | §1 | UL-36 | term: Loan | EX-36 (changes) |
| BR-142 | §4 | TRF-7 | proposal: Define a loan | TRF-7 |
| BR-142 | §4 | EX-37 | term: Due date | EX-37 |
| BR-142 | §5 | TRF-7 | proposal: Define a loan | TRF-7 |
| BR-144 | §4 | EX-4 | architectural decision: Use pub/sub for job notifications | EX-4 |
| BR-145 | §1 | TRF-7 | proposal: Lend books for thirty days (candidate) | TRF-12 (changes) |
| BR-145 | §1 | EX-80 | business rule: A loan is due back after thirty days | EX-80 |
| BR-145 | §1 | EX-50 | use case: Renew a loan | EX-3 (changes) |
| BR-145 | §2 | TRF-7 | proposal: Lend books for thirty days (candidate) | TRF-12 (changes) |
| BR-145 | §2 | EX-80 | business rule: A loan is due back after thirty days | EX-80 |
| BR-145 | §2 | EX-81 | business rule: A loan is due back after twenty-one days | EX-81 |
| BR-145 | §3 | EX-80 | business rule: A loan is due back after thirty days | EX-80 |
| BR-145 | §3 | EX-50 | use case: Renew a loan | EX-3 (changes) |
| BR-145 | §4 | EX-80 | business rule: A loan is due back after thirty days | EX-80 |
| BR-145 | §4 | EX-81 | business rule: A loan is due back after twenty-one days | EX-81 |
| BR-148 | §1 | EX-2 | term: Loan | EX-36 (changes) |
| BR-148 | §2 | EX-21 | term: Reserved | EX-21 |
| BR-148 | §3 | EX-14 | term: Overdue | EX-14 |
| BR-148 | §4 | EX-2 | term: Loan | EX-36 (changes) |
| BR-148 | §5 | EX-7 | term: Book | EX-7 |
| BR-150 | §1 | EX-70 | use case: Take a payment | EX-70 |
| BR-150 | §1 | EX-50 | use case: Renew a loan | EX-3 (changes) |
| BR-150 | §2 | EX-70 | use case: Take a payment | EX-70 |
| BR-150 | §2 | EX-71 | use case: Pay a fine | EX-71 |
| BR-150 | §3 | EX-70 | use case: Take a payment | EX-70 |
| BR-150 | §3 | EX-71 | use case: Pay a fine | EX-71 |
| BR-150 | §4 | EX-72 | use case: Reserve a book | EX-72 |
| BR-150 | §4 | EX-73 | use case: Join a reading group | EX-73 |
| IO-104 | Example | EX-3 | term: Due date | EX-37 (changes) |
| IO-104 | Not recommended | EX-3 | term: Due date | EX-37 (changes) |
| IO-104 | Example, a variation with samples of several lines | EX-20 | style guide record: Due date | EX-20 |
| IO-104 | Example, a variation with samples of several lines | EX-3 | term: Due date | EX-37 (changes) |
| IO-104 | Not recommended | EX-20 | style guide record: Due date | EX-20 |
| IO-104 | Example, refused | EX-3 | term: Due date | EX-37 (changes) |
| IO-105 | Example | EX-20 | style guide record: Due date | EX-20 |
| IO-105 | Example | EX-31 | UI record: The end of a reply at the desk (candidate) | EX-75 (changes) |
| IO-105 | Example | EX-14 | term: Loan | EX-36 (changes) |
| IO-105 | Example, where the loan was renewed three times already | EX-31 | UI record: The end of a reply at the desk (candidate) | EX-75 (changes) |
| IO-105 | Example, where the loan was renewed three times already | EX-20 | style guide record: Due date | EX-20 |
| IO-105 | Example, a command's output that lists what it finds | EX-22 | I/O record: Exit statuses and streams of the loans command (candidate) | EX-22 |
| IO-105 | Example, a command's output that lists what it finds | EX-25 | style guide record: Due date | EX-20 (changes) |
| IO-105 | Example, a command's output that lists what it finds | EX-14 | term: Loan | EX-36 (changes) |
| IO-105 | Example, where no loan is overdue | EX-22 | I/O record: Exit statuses and streams of the loans command (candidate) | EX-22 |
| IO-117 | Example, as the text holds it | EX-12 | use case: Renew a loan | EX-3 (changes) |
| IO-117 | Example, as it is shown | EX-12 | use case: Renew a loan | EX-3 (changes) |
| IO-117 | Example, as it is shown after the record it names is superseded | EX-15 | use case: Renew a loan for a fixed period | EX-15 |
| IO-117 | Example, as it is shown after the record it names is superseded | EX-12 | use case: Renew a loan | EX-3 (changes) |
| IO-117 | Example, a term used, as the text holds it and as it is shown | EX-13 | term: Lend | EX-76 (changes) |
| IO-117 | Example, a term used, as it is shown after the term is superseded | EX-21 | term: Lend, successor | EX-77 (changes) |
| IO-117 | Example, a term used, as it is shown after the term is superseded | EX-13 | term: Lend | EX-76 (changes) |
| IO-117 | Example, a step that calls a use case | EX-30 | use case: Validate a proposal against the standing records | EX-30 |
| IO-117 | Example, refused | EX-12 | use case: Renew a loan | EX-3 (changes) |
| IO-125 | Example, an answer | TRF-7 | proposal: Define a loan | TRF-7 |
| IO-125 | Example, an answer | EX-36 | term: Loan | EX-36 |
| IO-125 | Example, a record not held | EX-99 | none: a record the store does not hold, on purpose | EX-99 |
| IO-126 | Example, a new term | EX-2 | bounded context: Lending | EX-2 |
| IO-126 | Example, a successor whose step cites two sections | EX-3 | use case: Renew a loan | EX-3 |
| IO-126 | Example, a successor whose step cites two sections | EX-12 | business rule: A loan renews twice | EX-12 |
| IO-126 | Example, a successor whose step cites two sections | EX-7 | term: Book | EX-7 |
| IO-130 | Example | EX-36 | term: Loan | EX-36 |
| IO-132 | Example, with a CITES edge and an IMPORTS edge | EX-12 | architectural decision: Speak the library's language | EX-28 (changes) |
| IO-132 | Example, with a USES edge and an IMPORTS edge | EX-31 | term: Proposal | EX-56 (changes) |
| IO-132 | Example, the Lean file of the record above, once ?identifier is drawn as EX-20 | EX-20 | data description: Identifier | EX-57 (changes) |
| IO-137 | Example | EX-5 | term: Borrower | EX-19 (changes) |
| IO-137 | Example, an adjective | EX-14 | term: Loan | EX-36 (changes) |
| IO-137 | Example, a second sense | EX-5 | term: Borrower | EX-19 (changes) |
| IO-137 | Example, refused | EX-14 | term: Loan | EX-36 (changes) |
| IO-138 | Example, the proposal of [[IO-139]]'s example, as recs-db sends it | EX-2 | bounded context: Lending | EX-2 |
| IO-138 | Example, the proposal of [[IO-139]]'s example, as recs-db sends it | EX-4 | architectural decision: Use pub/sub for job notifications | EX-4 |
| IO-138 | Example, a successor whose step cites two examples | EX-12 | business rule: A loan renews twice | EX-12 |
| IO-138 | Example, a successor whose step cites two examples | EX-7 | term: Book | EX-7 |
| IO-138 | Example, a successor whose step cites two examples | EX-3 | use case: Renew a loan | EX-3 |
| IO-138 | Example, a successor whose step cites two examples | EX-5 | use case: Return a book | EX-5 |
| IO-138 | Example, refused | EX-2 | bounded context: Lending | EX-2 |
| IO-138 | Example, a source record that is none of the proposal's, refused | EX-5 | use case: Return a book | EX-5 |
| IO-138 | Example, a source record that is none of the proposal's, refused | EX-4 | architectural decision: Use pub/sub for job notifications | EX-4 |
| IO-139 | Example, once the service has answered | TRF-7 | proposal: Define a loan | TRF-7 |
| IO-139 | Example, once the service has answered | EX-2 | bounded context: Lending | EX-2 |
| IO-139 | Example, once the service has answered | EX-36 | term: Loan | EX-36 |
| IO-139 | Example, once the service has answered | EX-4 | architectural decision: Use pub/sub for job notifications | EX-4 |
| IO-139 | Example, a refusal | TRF-9 | proposal: Renew loans for a fixed period | TRF-9 |
| IO-139 | Example, a refusal | EX-3 | use case: Renew a loan | EX-3 |
| IO-139 | Example, a successor and an edge it moves | EX-3 | use case: Renew a loan | EX-3 |
| IO-139 | Example, a successor and an edge it moves | EX-5 | use case: Return a book | EX-5 |
| IO-139 | Example, a proposal that only retires | EX-4 | architectural decision: Use pub/sub for job notifications | EX-4 |
| IO-139 | Example, a source record that heads no record of the file, refused | EX-3 | use case: Renew a loan | EX-3 |
| IO-140 | Example, made | TRF-7 | proposal: Define a loan | TRF-7 |
| IO-140 | Example, made | EX-36 | term: Loan | EX-36 |
| IO-140 | Example, a refusal | TRF-7 | proposal: Define a loan | TRF-7 |
| IO-140 | Example, a refusal | EX-4 | architectural decision: Use pub/sub for job notifications | EX-4 |
| IO-140 | Example, a refusal naming a record of the proposal | EX-12 | use case: Renew a loan | EX-3 (changes) |
| IO-140 | Example, a refusal naming a record of the proposal | EX-15 | use case: Renew a loan for a fixed period | EX-15 |
| IO-141 | Example | TRF-7 | proposal: Define a loan | TRF-7 |
| IO-141 | Example | EX-36 | term: Loan | EX-36 |
| IO-141 | Example | EX-2 | bounded context: Lending | EX-2 |
| IO-141 | Example | EX-4 | architectural decision: Use pub/sub for job notifications | EX-4 |
| IO-141 | Example, a new title and a reworded reason | TRF-7 | proposal: Define a loan | TRF-7 |
| IO-141 | Example, a new title and a reworded reason | EX-4 | architectural decision: Use pub/sub for job notifications | EX-4 |
| IO-141 | Example, a move to other sections | TRF-9 | proposal: Renew loans for a fixed period | TRF-9 |
| IO-141 | Example, a move to other sections | EX-5 | use case: Return a book | EX-5 |
| IO-141 | Example, a move to other sections | EX-3 | use case: Renew a loan | EX-3 |
| IO-141 | Example, a move to other sections | EX-13 | use case: Renew a loan, successor that keeps its title | EX-13 |
| IO-141 | Example, a refusal | TRF-7 | proposal: Define a loan | TRF-7 |
| IO-141 | Example, a refusal | EX-2 | bounded context: Lending | EX-2 |
| IO-141 | Example, a refusal | EX-37 | term: Due date | EX-37 |
| IO-141 | Example, a removal with text under it, refused | TRF-7 | proposal: Define a loan | TRF-7 |
| IO-141 | Example, a removal with text under it, refused | EX-4 | architectural decision: Use pub/sub for job notifications | EX-4 |
| IO-142 | Example, an open proposal | TRF-7 | proposal: Define a loan | TRF-7 |
| IO-142 | Example, an open proposal | EX-36 | term: Loan | EX-36 |
| IO-142 | Example, an open proposal | EX-4 | architectural decision: Use pub/sub for job notifications | EX-4 |
| IO-142 | Example, an accepted proposal that only retires | TRF-8 | proposal: Stop promising nightly backups | TRF-8 |
| IO-142 | Example, an accepted proposal that only retires | EX-9 | architectural decision: Back up the records every night | EX-9 |
| IO-142 | Example, an open proposal that moves an edge | TRF-9 | proposal: Renew loans for a fixed period | TRF-9 |
| IO-142 | Example, an open proposal that moves an edge | EX-13 | use case: Renew a loan, successor that keeps its title | EX-13 |
| IO-142 | Example, an open proposal that moves an edge | EX-5 | use case: Return a book | EX-5 |
| IO-142 | Example, an open proposal that moves an edge | EX-3 | use case: Renew a loan | EX-3 |
| IO-142 | Example, an abandoned proposal | TRF-10 | proposal: Renew loans for a fixed period, abandoned | TRF-10 |
| IO-142 | Example, an abandoned proposal | EX-13 | use case: Renew a loan, abandoned with TRF-10 | EX-74 (changes) |
| SG-13 | Recommended | EX-10 | business rule: A withdrawn book names why it was withdrawn | EX-10 |
| SG-13 | Not recommended | EX-10 | business rule: A withdrawn book names why it was withdrawn | EX-10 |
| SG-15 | Recommended | EX-8 | use case: Frobnicate the widgets | EX-8 |
| SG-15 | Recommended | EX-40 | term: Loan | EX-36 (changes) |
| SG-15 | Not recommended | EX-8 | use case: Frobnicate the widgets | EX-8 |
| SG-15 | Not recommended | EX-40 | term: Loan | EX-36 (changes) |
| SG-16 | Recommended | EX-5 | architectural decision: Speak the library's language | EX-28 (changes) |
| SG-16 | Recommended | EX-16 | business rule: Print a receipt for every loan | EX-16 |
| SG-16 | Not recommended | EX-5 | architectural decision: Speak the library's language | EX-28 (changes) |
| SG-16 | Not recommended | EX-16 | business rule: Print a receipt for every loan | EX-16 |
| SG-17 | Recommended | EX-12 | use case: Renew a loan | EX-3 (changes) |
| SG-17 | Recommended | EX-15 | use case: Renew a loan for a fixed period | EX-15 |
| SG-17 | Not recommended | EX-12 | use case: Renew a loan | EX-3 (changes) |
| SG-20 | Recommended | TRF-7 | proposal: Define a loan | TRF-7 |
| SG-20 | Recommended | EX-36 | term: Loan | EX-36 |
| SG-20 | Recommended | EX-2 | term: Loan | EX-36 (changes) |
| SG-20 | Not recommended | EX-2 | term: Loan | EX-36 (changes) |
| SG-22 | Recommended | EX-8 | use case: Frobnicate the widgets | EX-8 |
| SG-22 | Not recommended | EX-8 | use case: Frobnicate the widgets | EX-8 |
| SG-24 | Recommended | EX-8 | use case: Frobnicate the widgets | EX-8 |
| SG-24 | Recommended | EX-5 | architectural decision: Speak the library's language | EX-28 (changes) |
| SG-24 | Not recommended | EX-8 | use case: Frobnicate the widgets | EX-8 |
| SG-24 | Not recommended | EX-5 | architectural decision: Speak the library's language | EX-28 (changes) |
| SG-24 | Not recommended | EX-6 | term: Loan | EX-36 (changes) |
| SG-24 | Not recommended | EX-9 | use case: Frobnicate the widgets, named by a wrong identifier on purpose | EX-9 |
| SG-26 | Recommended | TRF-7 | proposal: Define a loan | TRF-7 |
| SG-26 | Recommended | EX-36 | term: Loan | EX-36 |
| SG-26 | Not recommended | TRF-7 | proposal: Define a loan | TRF-7 |
| SG-26 | Not recommended | EX-36 | term: Loan | EX-36 |
| SG-27 | Recommended | EX-12 | use case: Renew a loan | EX-3 (changes) |
| SG-27 | Recommended | EX-15 | use case: Renew a loan for a fixed period | EX-15 |
| SG-27 | Recommended | EX-40 | term: Loan | EX-36 (changes) |
| SG-27 | Recommended | EX-46 | term: Loan, successor | EX-46 |
| SG-27 | Recommended | EX-47 | term: Loan, second successor | EX-47 |
| SG-27 | Recommended | EX-16 | business rule: Print a receipt for every loan | EX-16 |
| SG-27 | Not recommended | EX-46 | term: Loan, successor | EX-46 |
| SG-27 | Not recommended | EX-40 | term: Loan | EX-36 (changes) |
| SG-27 | Not recommended | EX-16 | business rule: Print a receipt for every loan | EX-16 |
| SG-27 | Not recommended | EX-12 | use case: Renew a loan | EX-3 (changes) |
| SG-27 | Not recommended | EX-15 | use case: Renew a loan for a fixed period | EX-15 |
| UI-61 | Example | EX-4 | use case: Renew a loan | EX-3 (changes) |
| UI-61 | Example, where the record change makes a proposal | EX-4 | use case: Renew a loan | EX-3 (changes) |
| UI-61 | Example, where the record change was a revision | EX-4 | use case: Renew a loan | EX-3 (changes) |
| UI-61 | Example, where the record change's proposal is open | EX-4 | use case: Renew a loan | EX-3 (changes) |
| UI-62 | Example | EX-2 | architectural decision: Serve the catalogue over HTTP | EX-29 (changes) |
| UI-62 | Example | EX-3 | architectural decision: Serve the catalogue over HTTP and gRPC | EX-34 (changes) |
| UI-62 | Example | EX-4 | use case: Renew a loan | EX-3 (changes) |
| UI-62 | Example, where the record was retired | EX-2 | architectural decision: Serve the catalogue over HTTP | EX-29 (changes) |
| UI-62 | Example, where the record was retired | EX-4 | use case: Renew a loan | EX-3 (changes) |
| UI-64 | Example | EX-7 | business rule: A citation names a step that exists | EX-58 (changes) |
| UI-64 | Example | EX-8 | UI record: The loan screen | EX-53 (changes) |
| UI-64 | Example | EX-9 | use case: Lend a book | EX-59 (changes) |
| UI-64 | Example | EX-4 | use case: Renew a loan | EX-3 (changes) |
| UI-64 | Example, where a finding names a record the refused record change proposes | EX-26 | business rule: A proposal's records rest only on standing records and on one another | EX-26 |
| UI-64 | Example, where a finding names a record the refused record change proposes | EX-12 | use case: Renew a loan | EX-3 (changes) |
| UI-64 | Example, where a finding names a record the refused record change proposes | EX-15 | use case: Renew a loan for a fixed period | EX-15 |
| UI-64 | Example, where a finding names a record the refused record change proposes | EX-4 | use case: Send a proposal | EX-61 (changes) |
| UI-65 | Example | EX-5 | architectural decision: Speak the library's language | EX-28 (changes) |
| UI-65 | Example, where the record needs a successor only for its edge | EX-7 | use case: Pay a fine | EX-71 (changes) |
| UI-65 | Example, where the record needs a successor only for its edge | EX-6 | use case: Renew a loan | EX-3 (changes) |
| UI-65 | Example, where the proposal holds no move for an edge | EX-3 | use case: Renew a loan | EX-3 |
| UI-65 | Example, where the proposal holds no move for an edge | EX-5 | architectural decision: Speak the library's language | EX-28 (changes) |
| UI-70 | Example | EX-3 | use case: Renew a loan | EX-3 |
| UI-70 | Example | EX-40 | term: Loan | EX-36 (changes) |
| UI-70 | Example | EX-42 | term: Renewal | EX-23 (changes) |
| UI-70 | Example | EX-44 | business rule: A loan is renewed only before it is due | EX-64 (changes) |
| UI-70 | Example, where no standing business rule holds the situation | EX-3 | use case: Renew a loan | EX-3 |
| UI-70 | Example, where no standing business rule holds the situation | EX-40 | term: Loan | EX-36 (changes) |
| UI-70 | Example, where no standing business rule holds the situation | EX-42 | term: Renewal | EX-23 (changes) |
| UI-70 | Example, where no use case holds the situation | EX-41 | term: Hold | EX-24 (changes) |
| UI-70 | Example, where no use case holds the situation | EX-43 | term: Reservation | EX-27 (changes) |
| UI-71 | Example | EX-10 | business rule: A withdrawn book names why it was withdrawn | EX-10 |
| UI-71 | Example | EX-11 | UI record: The reply that tells a librarian a book was withdrawn | EX-66 (changes) |
| UI-71 | Example | EX-12 | UI record: The reply that tells a librarian a book is no longer on the shelf | EX-65 (changes) |
| UI-71 | Example | EX-17 | use case: Shelve a returned book | EX-17 |
| UI-71 | Example | EX-18 | use case: Fine a late book | EX-18 |
| UI-71 | Example, where the record change also retires records | EX-10 | business rule: A withdrawn book names why it was withdrawn | EX-10 |
| UI-71 | Example, where the record change also retires records | EX-11 | UI record: The reply that tells a librarian a book was withdrawn | EX-66 (changes) |
| UI-71 | Example, where the record change also retires records | EX-15 | use case: Withdraw a book | EX-67 (changes) |
| UI-71 | Example, where the record change also retires records | EX-16 | business rule: Print a receipt for every loan | EX-16 |
| UI-71 | Example, where the record change also retires records | EX-12 | UI record: The reply that tells a librarian a book is no longer on the shelf | EX-65 (changes) |
| UI-71 | Example, where the record change also retires records | EX-17 | use case: Shelve a returned book | EX-17 |
| UI-71 | Example, where the record change also retires records | EX-18 | use case: Fine a late book | EX-18 |
| UI-71 | Example, where the record change only retires records | EX-16 | business rule: Print a receipt for every loan | EX-16 |
| UI-71 | Example, where the record change invalidates no sentence | EX-10 | business rule: A withdrawn book names why it was withdrawn | EX-10 |
| UI-71 | Example, where the proposal is shown again after a revision added a successor | EX-13 | UI record: The reply that tells a librarian why a loan was refused | EX-68 (changes) |
| UI-71 | Example, where the proposal is shown again after a revision added a successor | EX-14 | UI record: The reply that tells a librarian why a loan was refused, successor | EX-69 (changes) |
| UI-71 | Example, where the proposal is shown again after a revision added a successor | EX-10 | business rule: A withdrawn book names why it was withdrawn | EX-10 |
| UI-71 | Example, where the proposal is shown again after a revision added a successor | EX-11 | UI record: The reply that tells a librarian a book was withdrawn | EX-66 (changes) |
| UI-74 | Example | EX-2 | term: Loan | EX-36 (changes) |
| UI-74 | Example | EX-13 | term: Renewal | EX-23 (changes) |
| UI-74 | Example | EX-40 | term: Due date | EX-37 (changes) |
| UI-79 | Example | TRF-6 | proposal: Define a due date | TRF-6 |
| UI-80 | Example | TRF-7 | proposal: Define a loan | TRF-7 |
| UI-80 | Example, where the revision abandoned records | TRF-7 | proposal: Define a loan | TRF-7 |
| UI-80 | Example, where the revision abandoned records | EX-36 | term: Loan | EX-36 |
| UI-80 | Example, where recs-db cannot write into the revision file the identifier drawn for a record it adds | TRF-7 | proposal: Define a loan | TRF-7 |
| UI-81 | Example | TRF-7 | proposal: Define a loan | TRF-7 |
| UI-81 | Example | EX-36 | term: Loan | EX-36 |
| UI-81 | Example | TRF-9 | proposal: Stop sending job notifications over pub/sub | TRF-11 (changes) |
| UI-81 | Example | EX-4 | architectural decision: Use pub/sub for job notifications | EX-4 |
| UI-82 | Example | EX-12 | use case: Renew a loan | EX-3 (changes) |
| UI-82 | Example | EX-15 | use case: Renew a loan for a fixed period | EX-15 |
| UI-82 | Example | EX-40 | term: Loan | EX-36 (changes) |
| UI-82 | Example | EX-46 | term: Loan, successor | EX-46 |
| UI-82 | Example | EX-47 | term: Loan, second successor | EX-47 |
| UI-82 | Example | EX-16 | business rule: Print a receipt for every loan | EX-16 |
| UI-82 | Example, where the place says a term of a withdrawn record | EX-40 | term: Loan | EX-36 (changes) |
| UI-82 | Example, where the place says a term of a withdrawn record | EX-46 | term: Loan, successor | EX-46 |
| UI-83 | Example | EX-3 | use case: Renew a loan | EX-3 |
| UI-83 | Example | EX-44 | business rule: A loan is renewed until the day it is due ends | EX-44 |

## Third pass: the sweep

Direction: the record keeper, rework.org "On the redrawn register"
(2026-12-11): one sweep proposal; UI-64 names the recs files' real write
rules; IO-140 §proposal keeps "TRF-7"; the eight candidate titles stand.

`proposal.org`, source record `?made-up-record`: one new style guide record,
50 successors, 33 records whose edges move (105 edges). Nothing is retired. No
term is new. `./recs-db check form` passes ("The change would be applied;
nothing was written."); `check-moves.py`: needed 105, held 105, missing 0,
extra 0.

Each successor is the record's text as the service's `/records/ID` route
gives it, its edges as the record holds them, those to a record of the
proposal written by its handle (`?br-102` for BR-102), and changed only in
its examples: identifiers as `register.org` gives them, the recasts of its
last table, titles that change with them. Opened before use: each of the 51
records, IO-126, BR-84, BR-111, BR-116, BR-148, BR-149, UL-73, UL-99, UL-102,
UL-107, UL-121, UL-122, UL-126, UL-127, UL-129, ADR-171, ADR-181.

### What changed beyond a renumbering

- BR-102 §1 to §3: recast as the register's table gives: the due-date style
  guide records EX-20, EX-35 and EX-38, the term EX-37, EX-32 and EX-43 Date
  on a loan slip, EX-53 The loan screen, EX-3 Renew a loan, EX-41 The renewal
  receipt, EX-42 A loan slip. §2's name says "in a message" for "in a reply".
  To keep §3's point (the successor applies elsewhere), EX-43 "opens "On a loan
  slip, write each date as 2027-06-04"", and EX-35 "writes each due date with
  its weekday before it", where the titles once said it.
- IO-132: the type Retirement becomes Renewal, built from ?loan-id (EX-57 Loan
  id once drawn); EX-28 §Decision and EX-36 loan for the CITES and USES
  examples. Its USES edges to UL-73 and UL-75 go, as no sentence cites them
  any more.
- IO-117: the called use case is EX-70, "3. The system [[EX-70][takes the
  payment]]."; EX-15 is titled Renew a loan for a fixed period.
- SG-22, SG-24, SG-15: the widgets become EX-3 Renew a loan ("refuses a
  reserved book", "renews a loan for fourteen days more", "the renewal rule");
  SG-24's wrong identifier is EX-5.
- BR-61, BR-73, BR-134, BR-135, BR-143, BR-146: EX-29 Serve the catalogue over
  HTTP and EX-78 over gRPC, each by identifier and title, as the new style guide
  record asks; BR-61's "how recs-db reaches the service" is "how the desk
  reaches the catalogue"; BR-143's proposal title "Stop serving the catalogue
  over HTTP". BR-146 also names EX-80 and EX-36 by identifier and title.
- BR-140: EX-11 A loan lasts 14 days, EX-79 A loan lasts 21 days, EX-80, EX-71
  Pay a fine; the retirement's reason is "The library sets each loan's length
  by the book". §5's term "Proposal", one of this system's own titles and not in
  the register's table, becomes EX-36 Loan, superseded by EX-46 Loan.
- UI-64: `BR-84: No citation joins a missing record or section` and
  `BR-140: A proposal's records rest only on standing ones and one another`
  refuse; EX-53, EX-59, EX-3, EX-15 are the library's records.
- The job notifications, the backups, the proposals: EX-4 Use pub/sub for
  overdue notices (its reasons "Overdue notices are sent by email"), EXP-11
  Stop sending overdue notices over pub/sub, EX-9 Back up the loans every
  night, TRF-6 to TRF-10 as EXP-6 to EXP-10, BR-145's TRF-7 as EXP-12,
  UI-81's TRF-9 as EXP-11, IO-142's abandoned record as EX-74. IO-140 §proposal
  keeps "TRF-7".
- BR-142's UL-36 is EX-36.

### Left out: IO-100

BR-111 gives an I/O format edges only to data descriptions, architectural
decisions and terms, so IO-100, IO-104 and IO-105 cannot cite a style guide
record: `check form` refused the three edges
(`a_record_has_edges_only_to_its_own_category_and_the_categories_its_category_points_to`).
In the draft the three keep their line "names only made-up records … by the
prefix EX" as it stands; IO-104 and IO-105 change only their examples, and
IO-100, whose one change was that line, takes no successor. The new style
guide record is cited by no record. Question 1 below.

### Questions for the record keeper

1. Where does the decision "examples name only the knowledge base's made-up
   records, and proposals EXP-" live, so the three forms can cite it?
   BR-111 lets an I/O format point to data descriptions, architectural
   decisions and terms; only a UI record or another style guide record may
   cite a style guide record, and no use case may. Options: (a) an
   architectural decision in place of the style guide record, which IO-100,
   IO-104, IO-105 and Draft a record in its category's form may cite;
   (b) a successor of BR-111 letting an I/O format point to style guides
   (BR-102 §4's "Date in a loan file" is a style guide record a file's format
   would cite too); (c) the style guide record as drafted, and the three forms
   drop their line, citing nothing. Recommendation: (a): the rule holds for
   every record's examples, as ADR-171 §Consequences' "every example in them
   is invented" does, and an architectural decision is the one category the
   forms and the use case can both cite.

2. UI-64's second example names `BR-140: A proposal's records rest only on
   standing ones and one another`, which this proposal supersedes; on
   acceptance its successor takes a new identifier, and UI-64's example names
   a superseded rule. Options: (a) as drafted; (b) take BR-140 out of this
   proposal, to a later one, and name it; (c) name a rule this proposal does
   not touch, as `BR-116: A proposed record's text cites only records it has
   an edge to`, with a finding of its own. Recommendation: (b), as BR-140's
   change is only words of its examples, and UI-64's example then names a
   standing rule; BR-140's examples follow once this one is accepted.

3. UI-64's second example goes "Back to `EX-3 §2: Renew a loan`", as the
   register's table recasts Send a proposal; in that example EX-3 is the
   record EX-15 superseded, so the work goes back to a step of a superseded
   use case. Should it go back to a step of another library use case, as
   `EX-59 §2: Lend a book`? Recommendation: yes, EX-59, which the first
   example already names.

### Other faults found (listed, not fixed)

- BR-130 §5 drafts a data description as ?retirement, and IO-132's example
  prose says "A record whose block defines structure ProposedRecord is titled
  Proposed record"; its writer list says "Proposed record" and "A retirement is
  …". Each takes one of this system's own titles.
- BR-84, BR-111, BR-116 and BR-149 name made-up records by title alone, with
  no identifier ("the term "Loan"", "Serve the catalogue over HTTP"); under
  the new style guide record each names them by identifier and title.
- UI-70's examples still quote this system's vision for a library situation.

## Fourth pass: the rulings

Direction: the record keeper, rework.org "On the example sweep draft"
(2026-12-11): the made-up-record rule is an architectural decision; IO-100,
IO-104 and IO-105 cite it in place of their "prefix EX" line; UI-64 names
BR-116 in place of BR-140, and its second example goes back to EX-59 §2.

`proposal.org`, source record `?made-up-record`: one new architectural
decision, 51 successors, 32 standing records whose edges move (107 edges).
Nothing is retired. No term is new. `./recs-db check form` passes ("The
change would be applied; nothing was written."); `check-moves.py`: needed
107, held 107, missing 0, extra 0. Opened before use: IO-115, BR-111, BR-116,
BR-117, BR-149, IO-100, ADR-171, UC-156, UI-64.

- `?made-up-record` is an architectural decision in IO-115's form, titled
  "Name only the knowledge base's made-up records in an example". Its
  Decision keeps the style guide record's rule; its Consequences, the
  style guide record's "so that" clause. Its Context cites ADR-171
  §Consequences, an edge to its own category, which BR-111 allows; every other
  edge is to a term, each held from the section that uses it. The samples are
  dropped, not carried into Consequences: the Decision already states the
  shape (identifier and title, "EXP", "-" and a number), and a sentence
  showing it would be no result of the decision, which BR-149 asks of
  consequences.
- IO-100 takes a successor, `?io-100`, its text as the service gives it but
  for its writer's last line, "names only made-up records in an example, as
  [[?made-up-record]] gives, and an identifier the format itself holds by its
  own prefix.", and [[?io-117]] for IO-117. BR-111 gives an I/O format edges
  to architectural decisions. Its standing citers move: BR-126 and IO-126
  (unsectioned), UC-156 from 1; `?br-130` cites `?io-100` by its handle. Its
  own Move entry goes.
- `?io-104` and `?io-105` write "as [[?made-up-record]] gives" in place of "by
  the prefix EX", each citing it.
- `?ui-64`'s second example: `BR-116: A proposed record's text cites only
  records it has an edge to` refuses; "`?renew §3: Renew a loan` cites `EX-15:
  Renew a loan for a fixed period`, and `?renew: Renew a loan` has no edge to
  it."; back to `EX-59 §2: Lend a book`.
- UC-156 step 2 does not cite the decision: step 1 already reaches it
  through IO-100, IO-104 and IO-105, and step 2's citations are business
  rules, listed under "Business rules" as IO-118 gives; it is not plainly the
  place. Question 1 below.

### Questions for the record keeper

1. Only three forms cite the decision, so the forms of a use case, a business
   rule, a data description, a term and an architectural decision, whose
   records hold examples too, do not reach it from UC-156 step 1. Should
   their forms (IO-118, IO-122, IO-132, IO-137, IO-115) cite it at their next
   change, or UC-156 step 2 cite it once for every category?
