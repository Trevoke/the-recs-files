# Notes: Behaviour two or more use cases share is a subfunction each calls

One proposal, `proposal.org`, source record `?br-subfunction`: one new
business rule, two successors (`?io-96`, `?uc-108`), and 8 moved edges of 7
records. Nothing is retired. No term is new.

The direction, rework.org, "Next (record keeper, 2026-12-10)": "Then a
proposal for recognizing when behaviour should be a subfunction." It follows
the ruling that finding the open proposal the record keeper means is a
subfunction of its own, as Cockburn's "Find a Whatever" (TRF-145), and the
rulings on what a subfunction carries: (26) "A subfunction follows Cockburn:
no stakeholders and no trigger; those belong to the use cases that call it,
as a subfunction is generic", and "On draft B": "carries no guarantees, as
Cockburn's subfunctions carry only actor, scope, level, scenario and
extensions".

Opened with `./recs-db show` before use: IO-96, UC-108, UC-124, UC-125,
UC-118, UC-129, BR-66, BR-89, BR-90, BR-92, BR-80, BR-102, ADR-134, ADR-126,
BR-93, BR-94, BR-96, IO-91, and every standing use case for the survey
(UC-88, UC-94, UC-96, UC-101, UC-119, UC-120, UC-122, UC-123, UC-126, UC-127,
UC-128). `./recs-db cited-by` IO-96 and UC-108. No proposal is open.

Sources: `docs/knowledge-base/cockburn-gives-shared-behaviour-a-use-case-of-its-own-and-leaves-a-shared-screen-to-design.org`
("shared behaviour" below), `docs/knowledge-base/cockburn-use-cases.org`
("reference"), `docs/knowledge-base/published-use-cases-name-the-scope-in-a-word-write-a-step-as-one-clause-and-keep-rules-out-of-the-steps.org`
("published use cases").

## The rule

`?br-subfunction Behaviour two or more use cases share is a subfunction each calls`
(candidate title; a business rule titled by its rule, as
`BR-90: A record's title is short and tells a reader of its category why and when to open it`
gives).

> Rule: Behaviour that two or more use cases share, whether steps or an
> extension with the steps that handle it, is a use case of its own whose
> level is Subfunction, which each of them calls from the step or extension
> that held it, since a change to that behaviour is then made in one record,
> as ADR-126 §Decision gives. Behaviour they share as one step, with no
> extension of its own, stays a step of each. What they share only in what a
> reply or a screen shows is a UI record that each of their steps cites, and
> no subfunction.

Its reason cites `ADR-126 §Decision: Make each change to the system in one record, and find what it affects through the graph`:
- §Decision: state each truth in one record, make a change to it in that record, and find what the change affects by following edges

A business rule may cite an architectural decision and an I/O record, as
`BR-66: A record has edges only to its own category and the categories its category points to`
gives.

### From the sources, clause by clause

- *Shared behaviour is a subfunction each calls.* Cockburn: subfunctions are
  "needed on occasion for readability, or because many other goals use them"
  [d3 p.59] (shared behaviour); "every step potentially 'includes' another use
  case" and an extension can name one too [d99 p.80, p.151]. Find a Whatever
  writes the shared searching once [d99 p.91–92]. The live case is TRF-145:
  `UC-124: Find an open proposal`, called from an extension at step 1 of
  `UC-125: Agree to a proposal`, `UC-126: Review a proposal`,
  `UC-127: Abandon a proposal` and `UC-128: Revise a proposal`.
- *A shared reply or screen is a UI record, not a subfunction.* Cockburn: the
  Search Screen Framework is a "mechanism", "a single line item buried in one
  use cases - or maybe, the same line repeated across multiple use cases",
  tracked as a unit of work, not a requirement [d99 p.101]; a use case named
  for a screen ("Display Form") delivers no value [PEUC p.14] (shared
  behaviour). In this project what a reply shows is a UI record, cited from
  each step, as `UC-125 §2` and `UC-126 §3` already cite UI-47.
- *A single shared step, decided: it stays a step of each.* The sources give
  the boundary twice. The "same line repeated across multiple use cases" is a
  mechanism, not a use case [d99 p.101]; and the clam: "Some subfunctions
  (black) should never be written. Use a clam ... to mark a use case that
  needs to be merged with its calling use case" [d3 p.60] (reference). The
  knowledge base's inference is that a shared thing has a use case of its own
  where it is "a subfunction with steps and failures of its own as Find a
  Whatever has" (shared behaviour). So one shared line with no extension
  stays in each caller (example 3); a shared step *with* an extension has a
  failure of its own and is a subfunction (example 4). This is my reading;
  the record keeper may refute it (see Questions 4 and 5).

### What the rule leaves out

Cockburn's other reason, readability ("break out into a sub use case" at
about four levels of indentation or three pages [d99 p.76–77], reference), is
not in the rule: the direction was shared behaviour. The rule says when shared
behaviour is a subfunction; it does not say only shared behaviour is one.
Every standing subfunction is called by two or more use cases today (UC-94,
UC-101, UC-108, UC-118, UC-124, UC-129), so the rule refuses none of them.

### Examples

Made-up records `EX-50` to `EX-54`, library domain, as BR-80 and BR-102 do.

1. The one where two use cases share an extension — Given `EX-50: Renew a
   loan` holds "1a. The borrower does not name the loan:" handled by listing
   the loans and the borrower naming one, and Ola asks the agent for `EX-51:
   Return a book`, which starts the same way; When the agent drafts `EX-51`;
   Then it drafts `EX-52: Find a loan`, level Subfunction, with no interests,
   trigger or guarantees as `?io-96` gives, and `EX-51` and a successor of
   `EX-50` each call it from extension 1a. (The TRF-145 shape.)
2. The one where two use cases share only what a screen shows — Given step 2
   of `EX-50` shows the loan in a table, and `EX-51` step 3 shows it in the
   same table; When the agent drafts `EX-51`; Then no subfunction: the UI
   record `EX-53: The loan screen`, which both steps cite.
3. The one where two use cases share one step — Given step 4 of `EX-50`
   reads "The system emails the borrower a receipt.", with no extension, and
   `EX-51` does the same at step 3; When the agent drafts `EX-51`; Then no
   subfunction; the step stays in each.
4. The one where the shared step has an extension — Given step 2 of `EX-50`
   validates the loan is still open, with "2a. The loan is closed: the use
   case fails.", and `EX-51` validates the same at step 1; When the agent
   drafts `EX-51`; Then `EX-54: Validate that a loan is open`, level
   Subfunction, holding the step and its extension, called by both. Its Then
   leaves open what each caller does when `EX-54` fails (Question 1).

## Where the rule is cited: `?uc-108`, successor of UC-108

`UC-108 §2: Draft a record in its category's form`:
- §2: the agent drafts the record in its category's form from them

The rule is a choice the agent makes while drafting a use case, so step 2
cites it. The use case form, IO-96, cannot cite it: an I/O format points only
to data descriptions, architectural decisions and terms (`BR-66`).

Changed lines of `?uc-108`, nothing else:
- Business rules gains `- 2: [[?br-subfunction]]`, above `- 2c: [[BR-82]]`.
- Step 1 cites `?io-96` in place of IO-96, as IO-96 is superseded in the
  same proposal (an edge of a record superseded in the proposal is not moved,
  `BR-92: A proposal moves each edge of a standing record to a record it supersedes`
  example 4; its successor names the new record).

## The fields of a subfunction: `?io-96`, successor of IO-96

`IO-96: A use case's text gives its fields and sections by its section headings and the keys of its lines`
does not say a subfunction lacks any section: each field is "Absent, ...
none", whatever the level. Ruling (7) says an I/O record holds the form and
nothing else; which sections a use case of a level holds is form, so it goes
in IO-96's successor, not in the rule. The rule's example 1 cites it rather
than restate it (`BR-89: A record cites another record rather than restate it`).

The one line `?io-96` adds, after the field list; title, grammar, example and
edges unchanged:

> A use case whose level is "Subfunction" holds no "Stakeholders and
> interests", "Trigger", "Minimal guarantee" or "Success guarantee" section.

Only the four sections the rulings name. Precondition, "Technology and data
variations" and "Business rules" are left as they are: see Question 4.

### What `?io-96` invalidates (not drafted)

By `BR-102: A sentence is invalidated only by a record change that applies where it does`,
`?io-96` applies in a use case's text, where these apply too:
- `UC-118: Answer a question the agent raises`, level Subfunction, holds a
  Minimal guarantee and a Success guarantee. Logged question, not settled
  (Question 3).
- `UC-101: Send a proposal`, level Subfunction, holds a Minimal guarantee
  ("The standing records are as they were.") and a Success guarantee. Not
  logged before; the same question as UC-118's.

Both sections are invalidated by `?io-96`. Their successors are not in this
draft, as the brief left UC-118's guarantees to the record keeper. Until they
are, accepting this proposal leaves two standing use cases out of the form.

Reification: `BR-93: A file or object not wholly in its form is refused whole`
cites IO-96; once recs-db follows `?io-96`, a use case file at the
Subfunction level holding any of the four sections is refused. `check form`
does not check it today. The recs-writing-records template for a use case
may need the same.

## Moves of edges

`./recs-db cited-by IO-96`: BR-93, BR-94, BR-96, IO-91 (whole record), and
UC-108 at 1 (superseded in the proposal, so not moved). Each moves to
`?io-96`, which says all IO-96 said; no section is named, as none was.

`./recs-db cited-by UC-108`: calls from UC-96 at 3 and 3a1, UC-119 at 4,
UC-128 at 2. Each moves to `?uc-108`, whose step 2 is unchanged.

Script check against `./recs-db --json cited-by IO-96` and `UC-108`
(standing citers, less records superseded in the proposal) and the Move
sections of the file: needed 8, held 8, missing 0, extra 0.

`./recs-db check form proposal.org`: "The change would be applied; nothing
was written."

## Logged questions, not settled

1. *How a subfunction's failure carries to its caller.* Cockburn: "The
   outer, or calling, use case simply builds on the success or failure of
   the step naming the sub use case" [d3 p.39] (reference); in Margel's Use
   Cases 13–17 "the caller does not repeat the callee's failure exits as
   extensions of its own", and the subfunctions end in one word, "Success!"
   or "Fail!" (published use cases). The store does both: the callers of
   UC-124 and UC-118 say nothing of their failure (`UC-125 §1b1` "continue at
   2"), while the callers of UC-101 repeat its two failures as extensions of
   the calling step (`UC-96 §5a, §5b`, `UC-119 §6a, §6b`, `UC-120 §5a, §5b`,
   `UC-128 §4a, §4b`), each going back to a different step. Example 4 of the
   rule leaves this open.
2. *Whether `UC-122 §1b: Reify a change to the system` takes a like
   subfunction.* §1b: the record keeper names an accepted proposal that the
   reification does not yet follow; §1b1: the agent reads the records it
   proposed, superseded and retired. No other standing use case starts from
   naming an accepted proposal, so the rule as drafted does not call for a
   subfunction (it needs two or more use cases); Cockburn's other reason,
   readability, does not apply to a two-line extension. Nor does any use case
   cover the record keeper not naming the accepted proposal, which is where
   UC-124's like would come in.
3. *UC-118's guarantees.* rework.org: "UC-118 Answer a question the agent
   raises carries both guarantees, where Cockburn's subfunctions carry none;
   at its next change." `?io-96` invalidates them, and UC-101's (above). Open:
   whether their successors join this proposal, and whether what the
   guarantees say goes to the calling use cases, as ruling (26) sent UC-104's
   interests to its callers. UC-118's minimal guarantee ("The agent acts on
   nothing the question leaves to the record keeper before they answer") has
   no other home in the records that I found.

## Questions this draft raises

4. *Precondition, technology and data variations, and business rules in a
   subfunction.* "On draft B" says Cockburn's subfunctions "carry only actor,
   scope, level, scenario and extensions"; taken whole, that also takes out
   Precondition (`UC-94: Validate a proposal against the standing records`
   holds "The proposal is open."), "Technology and data variations" (UC-108)
   and "Business rules" (UC-94, UC-101, UC-108, UC-118, UC-129), through
   which this project's steps cite rules. Cockburn's own Use Case 17 holds a
   Technology and Data Variations List (published use cases), and the
   reference quotes him that a subfunction "follows all the rules for use
   cases" [d3 p.60]. `?io-96` takes out only the four sections the rulings
   name; should it take out more?
5. *A shared step whose callers cite different rules.* `UC-96 §2` cites
   BR-71 and `UC-120 §2` cites BR-74 for the same step and extension (survey,
   candidate 1). Find a Whatever keeps what differs between callers as data
   [d99 p.92]; is behaviour that differs only in the rule it rests on shared?
6. *Readability.* Is a subfunction also drafted where one use case's
   extension grows past about four levels, as Cockburn has it, or only where
   behaviour is shared? The rule says nothing either way.

## Survey: other shared behaviour the rule would catch (not drafted)

From `./recs-db projection UC`, each use case's scenario and extensions read
side by side.

1. *Validating that a record still stands* — caught (a step with an
   extension).
   `UC-96 §2, §2a, §2a1: Supersede an accepted record` and
   `UC-120 §2, §2a, §2a1: Retire an accepted record`, word for word:
   - §2: the agent validates that the record still stands
   - §2a: the record no longer stands
   - §2a1: the agent names the record and the change that took it out of standing, as UI-50 gives; the use case fails
   Near the same: `UC-94 §1, §1a, §1a1` (each record the proposal supersedes
   or retires; 1a1 goes on to 1a2) and `UC-101 §2a, §2a2` (the system
   refuses first, at 2a1). UC-96 §2 and UC-120 §2 cite different rules
   (Question 5).
2. *Asking whether to supersede a record that already decides it* — near the
   same extension.
   `UC-119 §3a, §3a1, §3a2: Create a proposal` and
   `UC-120 §3a, §3a1, §3a2: Retire an accepted record`:
   - §3a: a standing record already decides it / something replaces the record
   - §3a1: the agent asks the record keeper whether to supersede (calls UC-118)
   - §3a2: the record keeper supersedes the accepted record (calls UC-96); UC-119 succeeds, UC-120 fails
   UC-119 adds §3a2a. Its lines already call subfunctions; what is shared is
   the extension that strings them.
3. *Handling a refused send* — near the same extensions, but the callers'
   handling of `UC-101 §2a, §2b: Send a proposal` failures, each going back
   to its own step: `UC-96 §5a, §5b`, `UC-119 §6a, §6b`, `UC-120 §5a, §5b`,
   `UC-128 §4a, §4b`. Whether these are shared behaviour or a failure carried
   to the caller turns on Question 1.
4. *Showing the proposal* — not caught (one step; a shared reply).
   `UC-125 §2` and `UC-126 §3`: the agent shows the record keeper the
   proposal, as UI-47 gives (UC-126 also IO-93), with each sentence it
   invalidates and its replacement. Already a UI record, as the rule's third
   sentence wants.
5. *Telling the record keeper why a write rule refused* — not caught (one
   step; a shared reply). `UC-101 §2b1` and `UC-125 §5b1` (as UI-52 gives),
   near `UC-127 §2a` (as UI-51 gives).
6. *Validating that no standing record already decides it* — one step, near
   the same: `UC-119 §3` (with its extension 3a) and `UC-94 §1a2` (no
   extension). Caught only if the extension is shared, which it is not.
7. *Deferring* — `UC-125 §3c` (the use case fails) and `UC-126 §4c` (the use
   case succeeds): one-line extensions, the proposal stays open; no step of
   their own. Not caught.
8. *Settling the project's reification modalities* — weak.
   `UC-122 §2a, §2a1, §2a2: Reify a change to the system` (AGENTS.md names
   none: ask, write it) and `UC-123 §2a, §2a1, §2a2, §3: Start a project's records from its reification`
   (AGENTS.md names them: confirm; else choose). Same behaviour, different
   conditions and steps.

## Other faults found (listed, not fixed)

- UC-101 carries both guarantees at the Subfunction level, like UC-118; not
  in rework.org's logged items.
- UC-94 carries a Precondition at the Subfunction level ("The proposal is
  open."), which "On draft B"'s "only actor, scope, level, scenario and
  extensions" would exclude (Question 4).
