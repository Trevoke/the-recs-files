# Notes: the standing style guide records in the form of IO-104

One proposal, `proposal.org`, source record `?sg-4`: four successors, of
SG-4, SG-5, SG-6 and SG-9, and 15 moved edges of 10 records. Nothing is
retired. No term is new.

Direction: the record keeper, 2026-12-10: bring the standing style guide
records into the form `IO-104: The text of a style guide record` gives,
through successors.

Opened with `./recs-db show` before use: IO-104, each standing style guide
record (SG-4 to SG-11), BR-66, BR-90, BR-102, UI-66, UI-70. `cited-by` on
each style guide record; `proposal TRF-144`; `proposals` (none open).

Sources: rework.org "On the style guide form draft", "Style guide records
out of the form, for later successors", "SG-9's title is its whole rule as a
sentence …", "Done: TRF-144"; `rework-material/drafts/form-sg/notes.md`
("Other faults found"); the models `rework-material/drafts/ui-successors/`
and `io-successors/`.

Each successor is made from the record's text as `./recs-db --json show`
gives it, changed only where IO-104 or a logged item asks; its edges are the
record's own, those to a record of this proposal written to its handle.

## Scope

`./recs-db projection SG` gives eight standing records. In form, unchanged:

- SG-7 `Quote`: "In a reply to the record keeper, give a quote …"; each
  sample not recommended ends in a clause.
- SG-8 `A proposed record's section`: as SG-7; its edge to SG-9 moves.
- SG-10 `A record name in a reply recs-db gives`: "In a reply recs-db gives,
  write …"; cites SG-9 in the rule; its edge to SG-9 moves.
- SG-11 `Where a citation takes the record keeper`: "Wherever the agent cites
  a record to the record keeper, give …"; its edges to SG-6 and SG-9 move.

## Where SG-4 and SG-5 apply

Their citers (`cited-by`): SG-4 by `UI-70: The reply that brings the record
keeper a question`; SG-5 by SG-4, `UI-66: The reply that shows a proposal`
and UI-70. UI-66 opens "The agent's reply to the record keeper when it shows
them a proposal", UI-70 "The agent's reply to the record keeper when it
brings them a question". Both are the agent's replies to the record keeper,
as SG-9's opening ("Wherever the agent cites a record to the record keeper")
has it. Confirmed. Drafted as "In a reply the agent gives the record keeper,"
(as SG-10's "In a reply recs-db gives,"); see question 1.

## Titles

| Record | Old title | New title |
|---|---|---|
| SG-4 | Question card | Question card |
| SG-5 | Candidate mark | Candidate mark |
| SG-6 | Reference to a record | Reference to a record |
| SG-9 | A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line (124) | Citation (8) |

## The successors

- `?sg-4` (SG-4): first sentence opens "In a reply the [[UL-74][agent]]
  gives the [[UL-6][record keeper]], present the example the record keeper
  decides from …" (was "Present the example the [[UL-6][record keeper]]
  decides from …"); the trailing reason line is removed, each reason now a
  clause after its sample:
  - "The one where Ola's fourth renewal is refused, with its outcome in its name"
  - "The one where loan 17 is renewed, in words not understood without the rest of the card"
  - third sample, last line: "Then the library refuses the renewal, with no Rule line and a fact the rule does not turn on"
  - fourth, last line: "Then the library refuses the renewal, with no concrete values or dates"
  - fifth, last line: "Then ?, with the outcome a bare question mark"
  - sixth, last line: "| (b) Kari's loan of Dune is due on 21 March, with the actor and the date changed as well as the option"
  Cites `?sg-5` in place of SG-5. Uses gains UL-74.
- `?sg-5` (SG-5): first sentence opens "In a reply the [[UL-74][agent]]
  gives the [[UL-6][record keeper]], mark a rule the agent gives …"; the
  trailing reason line is removed:
  - "Rule: A loan is renewed at most a set number of times, with no mark on a rule no record holds"
  - "(candidate) `EX-10: A withdrawn book names why it was withdrawn`, with the mark before the title"
  - "`EX-10: A withdrawn book names why it was withdrawn` (draft), with another word for the mark"
  Uses gains UL-6.
- `?sg-6` (SG-6): two clauses added:
  - two-line sample, last line: "- refuses a reserved widget and frobnicates a whirled widget, in one list item for two sections, with no § and no key"
  - "`EX-8 §2: Frobnicate the widgets` has no test yet; it refuses a reserved widget, with what the section says in the line and not under it"
  Cites `?sg-9` in place of SG-9, in its rule, where the rule uses it (ruled,
  question 3): the list's first item reads "give its [[UL-106][citation]],
  written as [[?sg-9]] gives;" (was "give its [[UL-106][citation]];"), and
  the paragraph "Each citation is written as [[SG-9]] gives." after the rule
  is dropped.
- `?sg-9` (SG-9): title "Citation"; one clause added:
  - "`EX-8 §3, §1: Frobnicate the widgets`, with the sections out of the record's order"

Where a sample ended in a full stop (SG-5's first, SG-6's last), the clause
takes its place, as IO-104's own samples have it ("Dune is due back on 4th
June 2027, with an ordinal"). No other word of a sample changed.

## Moves

From `./recs-db --json cited-by` on each superseded record, every edge of a
standing record not in the proposal; SG-4's edge to SG-5 and SG-6's to SG-9
are written to `?sg-5` and `?sg-9`.

- SG-4: UI-70 (1)
- SG-5: UI-66, UI-70 (2)
- SG-6: SG-11, UI-70 (2)
- SG-9: SG-8, SG-10, SG-11, UI-61, UI-62, UI-63, UI-64, UI-65, UI-66, UI-70 (10)

`python3 -I rework-material/drafts/form-io/check-moves.py rework-material/drafts/sg-successors/proposal.org`:

```
superseded: {'SG-4': '?sg-4', 'SG-5': '?sg-5', 'SG-6': '?sg-6', 'SG-9': '?sg-9'}
needed 15 held 15 missing 0 extra 0
```

`./recs-db check form ../rework-material/drafts/sg-successors/proposal.org`:

```
The change would be applied; nothing was written.
```

## Questions for the record keeper

Ruled (record keeper, 2026-12-10, rework.org "On the style guide successors
draft"): question 1 (a), "In a reply the agent gives the record keeper,";
question 2 (a), "Citation"; question 3, SG-6 cites SG-9 in its rule, where
the rule uses it, as IO-104 gives: done in `?sg-6` (see above).

1. (Ruled: (a), as drafted.) **Where SG-4 and SG-5 apply, in words.** Drafted "In a reply the agent
   gives the record keeper," as the citers' first sentences ("The agent's
   reply to the record keeper …") and SG-10's "In a reply recs-db gives"
   have it. SG-6, SG-7 and SG-8 say "In a reply to the record keeper", which
   does not set the agent's reply apart from one recs-db gives. Or (b) "In a
   reply to the record keeper," as SG-6, SG-7 and SG-8; or (c) for SG-4
   only, its one citer's place: "In the reply that brings the record keeper
   a question," (SG-4 names "the example the record keeper decides from",
   which only that reply gives)?
2. (Ruled: (a), "Citation".) **SG-9's title.** Drafted "Citation", the direction's example, and the
   title `BR-102: A sentence is invalidated only by a record change that
   applies where it does` gives such a record in its examples ("`EX-31:
   Citation` opens "Wherever the agent cites a record to the record keeper"").
   It is spelled as the term `UL-106: Citation` (Record management); the
   form leaves out whether a title is a term, and SG-6 and SG-11 also govern
   citations. Candidates from existing terms: (a) "Citation"; (b) "A
   citation in a reply the agent gives" (as SG-10's "A record name in a reply
   recs-db gives"); (c) "A citation to the record keeper".
3. (Ruled: moved into the rule.) **SG-6 cites SG-9 after its rule.** IO-104's writer cites a record the
   rule is built from "in the rule, where the rule uses it"; SG-6 says "Each
   citation is written as SG-9 gives." in a paragraph after its rule. Left as
   it is, since no logged item names it. Move it into the rule (for example
   the list's first item: "give its citation, written as SG-9 gives")?

## Other faults found (not fixed)

- SG-4's first two samples not recommended are a card's name alone, not the
  card whole as it stands where the rule applies, which IO-104's writer asks
  ("writes each sample whole"). Left as they are.
- SG-6, SG-7 and SG-8 say "In a reply to the record keeper" where SG-9 and
  SG-11 say the agent cites (question 1, ruled for SG-4 and SG-5 only).
