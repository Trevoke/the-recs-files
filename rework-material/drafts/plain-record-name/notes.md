# Notes: SG-2 says where it applies, and a record name in a reply recs-db gives is written as a style guide record of its own gives

One proposal, `proposal.org`, source record `?sg-name`: one new style guide
record, four successors (`?sg-2`, `?ui-54`, `?ui-55`, `?ui-56`), and 11 moved
edges of 11 records. Nothing is retired. No term is new.

The rulings, rework.org, "Form questions, rulings 2026-12-09":
- UI (2): the plain-text record name is a style guide record.
- Style guide (13): "where it applies" is required, in the first sentence; (15)
  base rules and elements are one form.
- "Where SG-2 applies" (2026-12-09): "everywhere the agent cites a record to
  the record keeper, to put its message in context and make it provable. SG-2
  takes a successor that says so in its first sentence".
- The item after it: SG-2 is how a citation is displayed, a reusable
  component; "recs-db's output is outside its scope (recs-db cites there, not
  the agent)"; the record for recs-db's output is "a rule of its own that cites
  SG-2 for the citation's shape"; "each UI record that cites SG-2 is sorted: an
  agent's reply keeps SG-2, a recs-db reply cites the new record."

This redraft replaces the first draft (99210ee), in which the new record was a
variation of SG-2.

Opened with `./recs-db show` before use: SG-2, SG-4, SG-5, SG-6, SG-7, SG-8,
UI-46, UI-47, UI-48, UI-49, UI-50, UI-51, UI-52, UI-54, UI-55, UI-56, BR-66,
BR-80, BR-89, BR-90, BR-92, BR-99, UC-91, UC-92, UC-94, UC-96, UC-97, UC-101,
UC-118, UC-120, UC-121, ADR-134, IO-89, IO-91, IO-98, UL-66, UL-74, UL-101,
UL-106; `./recs-db cited-by` and `lineage` of SG-2, UI-54, UI-55, UI-56.
`./recs-db check form proposal.org`: "The change would be applied; nothing was
written."

## SG-2's successor

`?sg-2` succeeds `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`.
Only its first sentence changes; its title, its other sentences and its
examples stay word for word.
- Old: "Write a [[UL-106][citation]] as the [[UL-99][record's]] [[UL-66][record name]], as the record carries it, …"
- New: "Wherever the [[UL-74][agent]] [[UL-106][cites]] a [[UL-99][record]] to the [[UL-6][record keeper]], to put its message in context and make it provable, write the citation as the [[UL-99][record's]] [[UL-66][record name]], as the record carries it, …"
- Edges: USES UL-6 and UL-74 added.

## The new record

`?sg-name A record name in a reply recs-db gives` (candidate title). The title
named the thing written and where it is written, not a departure from SG-2,
so it stands.

```
In a reply recs-db gives, write each [[UL-66][record name]] in plain text, in the shape [[?sg-2]] gives a [[UL-106][citation]], with no backticks around it and no bounded context after a [[UL-15][term's]].
```
Recommended `TRF-7: Define a quote, for EX-36: Quote (proposes 1, retires 0)`
and `EX-2: Loan`; not recommended the record name in backticks, a term's with
its bounded context, and an identifier with no title.

- A rule of its own: its first sentence says where it applies, "In a reply
  recs-db gives" (ruling 13), outside `?sg-2`'s scope. It cites `?sg-2` only
  for the citation's shape ("in the shape [[?sg-2]] gives a citation"), and
  says the rest itself: plain text, no backticks, no bounded context.
- It cites `?sg-2`, not SG-2, which this proposal supersedes.
- `BR-66: A record has edges only to its own category and the categories its category points to`
  lets a style guide record cite one (its own category), and a UI record cite
  a style guide record.
- No bounded context: UI-56's example, "the projection of three standing
  terms", lists `EX-2: Loan` with none, and `recs-db projection UL` prints none.

## The successors of UI-54, UI-55, UI-56

As in the first draft. In each, one sentence changes:
- Old (UI-54, UI-55): "Each record name in it is written in plain text, as TRF-7: Define a quote is."
- Old (UI-56): "Each record name in it is written in plain text, as EX-2: Loan is."
- New (all three): "Each [[UL-66][record name]] in it is written as [[?sg-name]] gives."
- Edges: CITES `?sg-name` added. UI-56's two cited edges are written
  `[[DD-44]]` and `[[IO-85]]`, without the descriptions the store holds on
  them (`IO-98: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets`:
  the writer "writes no record name, title or description in an edge written
  as cited gives").

## The UI records that cite SG-2, sorted

Each is decided from its own text and from the use case steps that cite it
(`cited-by`), which name who gives the reply. None is a reply recs-db gives
on the evidence of its text; each keeps citing SG-2's successor, by a move
only. Three (and UI-49 with them) are listed as questions.

| Record | Whose reply | Words that decide it | Result |
|---|---|---|---|
| UI-46 The reply that tells the record keeper a proposal lacks a successor or the move of an edge | The agent's | `UC-94 §2a1, §2b1`: "The agent names the record it would succeed …", "The agent names the record that holds the edge …"; its own words: "Revise the proposal to add its replacement." | Move to `?sg-2` |
| UI-47 The reply that shows a proposal | The agent's | `UC-92 §3`, `UC-121 §2`: "The agent shows the record keeper the proposal"; its text ends "Agree, revise, defer or abandon?". It passes on a path recs-db wrote ("the path of the file recs-db wrote"), not recs-db's words | Move to `?sg-2` |
| UI-48 The reply that brings the record keeper a question | The agent's | "When the agent brings the record keeper a question, the reply: …"; `UC-118 §6, §8` | Move to `?sg-2` |
| UI-49 The end of a reply that refuses a change | Follows UI-50, UI-51, UI-52, its only citers | "A reply that refuses a change of the record keeper's ends by …" | Move to `?sg-2`; question 1 |
| UI-50 The reply that tells the record keeper a record no longer stands | Unclear | `UC-94 §1a1`, `UC-96 §2a1`, `UC-101 §2a2`, `UC-120 §2a1`: "The agent names the record and the change that took it out of standing"; the refusal is the system's | Move to `?sg-2`; question 1 |
| UI-51 The reply that tells the record keeper the proposal is already accepted or abandoned | Unclear | `UC-91 §2a`: "A write rule refuses it: the agent tells the record keeper each rule that refused it" | Move to `?sg-2`; question 1 |
| UI-52 The reply that tells the record keeper why a write rule refused a change | Unclear | `UC-101 §2b1`, `UC-121 §5b1`: "The agent tells the record keeper each rule that refused it and what it found"; yet recs-db renders the refusal itself (`recs_db/lib/recs_db/cli.ex`, `refused/4`, cited as UI-34, an ancestor of UI-52), in words of its own: "The service refused the change:" | Move to `?sg-2`; question 1 |

SG-6 and SG-8 cite SG-2 too; both open "In a reply to the record keeper" and
move to `?sg-2`.

## Moves

`BR-92: A proposal moves each edge of a standing record to a record it supersedes`,
each as `ADR-134 §Decision: Move an edge to a superseded record's successor, in place`
gives, to the one successor (`BR-80: An updated edge goes to the successor and sections that carry what its record rests on`).
- SG-2, cited to the whole record by SG-6, SG-8, UI-46, UI-47, UI-48, UI-49,
  UI-50, UI-51 and UI-52: each `CITES: SG-2 to ?sg-2`.
- UI-55, cited by `BR-99: recs-db writes into a file the identifiers the service drew for it`
  from example 5 and `UC-97: Revise a proposal` from step 4: each moves to `?ui-55`.
- UI-54 and UI-56: cited by no record.

A script compared the `* Move` blocks with `./recs-db --json cited-by` for
SG-2, UI-54, UI-55 and UI-56: 11 needed, 11 held, none missing, none extra.
No proposal is open.

## Open questions for the record keeper

1. UI-50, UI-51 and UI-52, and UI-49 with them: the use case steps say the
   agent tells the record keeper, but what it tells is the system's refusal,
   and for UI-52 recs-db already prints the refusal in words of its own. Is
   each the agent's reply (stays on `?sg-2`, as drafted), or recs-db's reply
   the agent passes on (cites `?sg-name`, and UI-49 with it)?
2. SG-2's title is its whole rule as a sentence, where `BR-90: A record's title is short and tells a reader of its category why and when to open it`
   (example 2, "Date") and the titles ruling give a style guide record a
   name. The ruling said to change nothing else, so `?sg-2` keeps it.
3. The new record's title: "A record name in a reply recs-db gives"
   (candidate), or "Record name in recs-db's replies" (candidate). "Plain-text
   record name" (candidate) would read as a new term built on Record name.
4. rework.org, the item after "Where SG-2 applies": does part of `?sg-name`
   belong with `IO-85: Exit statuses and streams of recs-db`, since scripts
   read recs-db's output too? Not acted on here.

## Bearing on the open-proposals draft

The open-proposals draft (ruling (6)) would have successors of
`UC-121: Agree to a proposal` and `UC-92: Review a proposal` cite UI-54, which
this proposal supersedes; whichever is accepted second is refused
(`BR-92`, or `BR-70: A proposal's records rest only on standing records and on one another`).
Not drafted.

## Other faults found, not fixed

- UI-56's stored text writes descriptions on its cited edges, against IO-98's
  writer line; the successor writes them without.
- IO-89's writer line ends ", as [[ADR-108 …]] gives,;", a stray comma.
- `recs_db/lib/recs_db/cli.ex` cites UI-34 and IO-79 for the refusal it
  prints; both are superseded (UI-52 and IO-89 stand), and the words differ
  from UI-52's ("The service refused the change:" against "[record name of
  the business rule] refuses this change:").
