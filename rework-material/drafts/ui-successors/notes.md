# Notes: the standing UI records in the form of IO-105

One proposal, `proposal.org`, source record `?ui-49`: ten successors, one
of each standing UI record (`./recs-db projection UI`: UI-46, UI-47, UI-49,
UI-50, UI-51, UI-52, UI-57, UI-58, UI-59, UI-60; `--proposed`: none), and
62 moved edges of 24 records. Nothing is retired. No term is new.

Direction: the record keeper, 2026-12-10: bring the standing UI records into
the form `IO-105: The text of a UI record` gives, through successors.

Opened with `./recs-db show` before use: IO-105, each of the ten UI records,
UL-72, UL-103, UL-6, UL-74, UL-100, BR-102, SG-7, SG-8, SG-9, SG-10, IO-85,
IO-81, IO-98, DD-44, UC-124, UC-125, UC-127, UC-131, UC-132, UC-134, UC-135,
UC-136, UC-139, BR-69, BR-73, BR-92. `cited-by` on each UI record; `lineage`
on IO-81 and UL-72.

Sources: rework.org "On the UI form draft", "Standing UI records out of
IO-105, for their successors", "Open from TRF-139" (four items), "Found
2026-12-09" (two items); `rework-material/drafts/form-ui/notes.md` (the
titles table, the faults list, questions 7 and 9);
`rework-material/drafts/shared-closing-lines/notes.md`.

Each successor was drafted from the record's text as `./recs-db --json show`
gives it (edges as the text holds them), and changed only where IO-105 or a
logged ruling asks.

## A citation of a UI record's section: refused

rework.org: "the service reads no I/O or UI record's sections yet". Checked
on scratch files before drafting:

- a successor of UI-51 citing `UI-49 §4` (the standing record):

  ```
  The service refused the change:
    cited_section_exists
      record: ?ui-51 §4: …, referenced: UI-49, section: 4
  ```

- the same, with UI-49's successor in the same proposal, citing `?ui-49 §4`:

  ```
  The service refused the change:
    cited_section_exists
      record: ?ui-51 §4: …, referenced: ?ui-49: The end of a reply that refuses a change, section: 4
  ```

`./recs-db --json show UI-49` gives `sections: []`. So `?ui-50`, `?ui-51`
and `?ui-52` keep the keys in words ("as [[?ui-49]] gives at 1 and 3"), and
cite `?ui-49` whole. The keys change with `?ui-49`, whose line 5 moves into
its opening: UI-50 "at 1, 3 and 5" becomes "at 1 and 3", UI-52 "at 1, 2 and
5" becomes "at 1 and 2", UI-51 stays "at 4". They become §1, §3 and so on
once the service reads UI sections (owed in the reification).

## The successors

Titles (old, new; characters):

| Record | Old title | New title |
|---|---|---|
| UI-46 | The reply that tells the record keeper a proposal lacks a successor or the move of an edge (90) | The reply that says a proposal lacks a successor or a move (58) |
| UI-49 | The end of a reply that refuses a change (40) | The end of a reply that refuses a record change (47) |
| UI-51 | The reply that tells the record keeper the proposal is already accepted or abandoned (84) | The reply that says a proposal is already accepted or abandoned (63) |
| UI-52 | The reply that tells the record keeper why a write rule refused a change (72) | The reply that says why a write rule refused a record change (60) |
| UI-57 | The reply that lists the open proposals, each by its source record (66) | The reply that lists the open proposals (39) |
| UI-59 | The reply that lists a projection's records, in the order of their identifiers (78) | The reply that lists a projection's records (43) |

The other four keep their titles.

What changed, record by record:

- `?ui-49` (UI-49): first sentence "The end of the agent's reply to the record
  keeper when a record change of theirs is refused …"; line 5 ("End with the
  step …") moves into the opening as "Say 'Back to [citation of the step].'",
  after "where it gives it", so a reply that gives no step (UI-51) still
  ends without one; "the key of each line it gives" becomes "each section";
  "change" becomes `UL-103: Record change` in the opening and in 1 to 4,
  not in the words after "Say"; examples: "Example:" (the step alone, was
  last), then one each for 1 to 4 (3 and 4 new). Uses gains UL-74, UL-103.
- `?ui-50` (UI-50): first sentence "The agent's reply to the record keeper
  when a record their record change supersedes or retires no longer stands
  …"; the retired sentence becomes condition 1, "in place of that"; "at 1, 3
  and 5" becomes "at 1 and 3", citing `?ui-49`; "change" becomes record
  change (UL-103); example relabelled "Example:"; one new example for 1.
  Uses gains UL-74, UL-103.
- `?ui-51` (UI-51): first sentence "The agent's reply to the record keeper
  when a record change of theirs accepts or abandons a proposal already
  accepted or abandoned …"; "the change that made it so" becomes "the record
  change"; cites `?ui-49` at 4. No condition. No "Back to …" line (new
  behaviour; open item kept). Uses gains UL-6, UL-74, UL-103.
- `?ui-52` (UI-52): first sentence "The agent's reply to the record keeper
  when a write rule refuses a record change of theirs …"; the handle sentence
  ("It names a record the refused change proposes under a handle …") becomes
  condition 1, as its second example had words of its own; "at 1, 2 and 5"
  becomes "at 1 and 2", citing `?ui-49`; "change" becomes record change
  (UL-103), not in the words after "Say"; examples relabelled "Example:" and
  "Example, where a finding names a record the refused record change
  proposes:". Uses gains UL-6, UL-74, UL-103.
- `?ui-46` (UI-46): first sentence "The agent's reply to the record keeper
  when a proposal it validates lacks a successor or the move of an edge
  names the record that holds the invalidated sentence the proposal holds no
  successor for …"; the two "Where …" paragraphs become conditions 1 and 2,
  each "in place of that". Examples unchanged. Uses gains UL-6, UL-74.
- `?ui-47` (UI-47): see below. Edges unchanged.
- `?ui-57` (UI-57): first sentence "The reply recs-db gives when asked for
  the open proposals lists them …"; "Where no proposal is open, it says so.
  Say 'No open proposals.'" becomes condition 1; example relabelled
  "Example:" (its label "two open proposals, one that proposes a term and one
  that only retires a decision" was no condition, so UL-15 Term leaves its
  uses); new example for 1.
- `?ui-58` (UI-58): first sentence "The reply recs-db gives to a revision
  the service has made …"; "where the revision abandoned records …" becomes
  condition 1, the file left as it was condition 2; new "Example:" (the
  revision line alone); the two examples relabelled by their conditions.
- `?ui-59` (UI-59): first sentence "The reply recs-db gives when asked for
  the projection of a category lists it …"; the two empty-listing sentences
  become conditions 1 ("No [category] stands.") and 2 ("No [category] is
  proposed."); "naming the category in words as DD-44 gives them" becomes
  the line "Each category in it is named in words as [[DD-44]] gives
  them."; example relabelled "Example:"; new example for 2 ("No use case is
  proposed.").
- `?ui-60` (UI-60): see below. Edges unchanged; no edge to SG-6 or SG-11 is
  added (it already holds both).

`?ui-47`, in full (the heaviest):

```
The [[UL-74][agent's]] reply to the [[UL-6][record keeper]] when it shows them a [[UL-73][proposal]]:
- opens by saying what the change [[UL-92][proposes]] and [[UL-97][retires]]. Say 'This change proposes [number of records].'
- gives each proposed record by its record name;
- then gives each retirement … (unchanged)
- then gives the path … (unchanged)
- then, under 'Invalidated sentences', … (unchanged, its "where the change invalidates no sentence" item moved out)
- then, under 'Moved edges', … (unchanged, "Where the proposal moves no edge, it gives neither" moved out)
- then gives each successor whose only change is its edge … (unchanged)
- then, under 'Set aside', … (unchanged, "Where the agent set none aside, it gives neither" moved out)
- marks a title … (unchanged)
- ends by asking for the record keeper's answer. Say 'Agree, revise, defer or abandon?'

1. Where the change also retires records, say 'This change proposes [number of records] and retires [number of records].' in place of its opening.
2. Where the change only retires records, say 'This change retires [number of records].' in place of its opening.
3. Where the change invalidates no sentence, say 'This change does not invalidate standing records.' in place of 'Invalidated sentences' and what it gives under it.
4. Where the proposal moves no edge, the reply gives neither 'Moved edges' nor the edges under it.
5. Where the agent set no record aside, the reply gives neither 'Set aside' nor the records under it.
6. Where the proposal is shown again after a revision added a successor … (the old closing paragraph, on one line, unchanged)
```

Examples: a new "Example:" (two proposed records, an invalidated sentence, a
moved edge, a record set aside: the old first example without its
retirement and without `EX-15`); then the four old examples, relabelled
"where the change also retires records" (§1), "where the change only retires
records" (§2), "where the change invalidates no sentence" (§3), "where the
proposal is shown again after a revision added a successor" (§6). §4 and §5
have no words of their own, so no example.

`?ui-60`, in full (the second heaviest): the opening "When the agent brings
the record keeper a question, the reply:" becomes "The agent's reply to the
record keeper when it brings them a question:"; the list keeps its items,
less three conditions and the closing paragraph, which become:

```
1. Where no use case holds the situation, say 'No use case holds this situation.' in place of 'We are in [citation of the step or extension].'
2. Where no standing business rule holds the situation, the reply gives the rule the agent takes the situation to need, in its own words, marked by the [[UL-90][candidate mark]], as [[SG-5]] gives.
3. Where the agent found no other situation, the reply lists none and gives no 'Also open:' line.
4. Where the agent answers a question of the record keeper's that is about no situation, the reply gives what was asked for, then lists each situation found as open, as the list's last item gives, and brings none of them.
```

Examples: a new "Example:" where a standing business rule holds
(`EX-44: A loan is renewed only before it is due`, Ola renews Dune on the day
it is due); the old renewal-limit example relabelled "where no standing
business rule holds the situation" (§2); the old word example relabelled
"where no use case holds the situation" (§1). §3 and §4 have no words of
their own.

## UI-52 and the description on a cites edge

The item "UI-52 writes a description on a cites edge ("[[SG-8][SG-8: …]]")"
does not hold of the stored text: `./recs-db --json show UI-52` gives
`… a section of it as [[SG-8]] gives.`, with no description. The description
is the one recs-db writes when it shows a text, as `IO-98: An edge is written
in a record's text …` gives ("wherever it shows a record's text … writes each
edge written as cited gives with the citation of the record it names as its
description"); UI-45's text, from which the item was taken, holds `[[SG-8]]`
too. `?ui-52` writes `[[SG-8]]`, as before. The item can close.

## Moves

From `./recs-db --json cited-by` on each superseded record, every edge of a
standing record not in the proposal; the edges of UI-50, UI-51 and UI-52 to
UI-49 are written to `?ui-49`.

- UI-46: UC-139 2a1, 2b1 (2)
- UI-47: UC-125 2, UC-135 3 (2)
- UI-49: none outside the proposal
- UI-50: BR-71 2, 3, 5; BR-74 2, 3; UC-132 2a2; UC-136 1a1 (7)
- UI-51: BR-69 2, 3; UC-127 2a (3)
- UI-52: BR-68, BR-69, BR-70, BR-71, BR-73, BR-74, BR-75, BR-76, BR-78,
  BR-82, BR-84, BR-86, BR-87, BR-92, UC-125 5b1, UC-132 2b1 (34)
- UI-57: UC-124 1, 1a1 (2)
- UI-58: BR-99 5, UC-134 4 (2)
- UI-59: none (no citer)
- UI-60: UC-131 1a1, 1b1, 1c1, 2a1, 3a1, 3b1, 4a1, 6, 7, 8 (10)

`python3 -I rework-material/drafts/form-io/check-moves.py rework-material/drafts/ui-successors/proposal.org`:

```
needed 62 held 62 missing 0 extra 0
```

`./recs-db check form ../rework-material/drafts/ui-successors/proposal.org`:

```
The change would be applied; nothing was written.
```

## Questions for the record keeper

Ruled (record keeper, 2026-12-10, rework.org "On the UI successors draft"):
questions 1 to 8 as drafted. One change: in `?ui-47` and `?ui-60`, "change"
becomes record change (`UL-103: Record change`) wherever it means a record
change, outside the words after "Say". Done in `?ui-47`: its opening's first
item ("what the [[UL-103][record change]] proposes and retires"), conditions
1, 2 and 3, and the labels of their three examples; uses gains UL-103.
"each successor whose only change is its edge" is a change to a record's
text, not a record change, and stays. `?ui-60` says "change" nowhere outside
the words after "Say"; unchanged.

1. (Ruled: as drafted.) **A condition in place of the opening's words.** IO-105 puts before the
   first condition "what the reply holds in every condition". In UI-46,
   UI-47 (§1, §2, §3), UI-50 and UI-60 (§1) the opening's words hold unless
   a condition says otherwise, and the condition gives its words "in place
   of that". Drafted so. Is a condition that replaces the opening's words in
   the form, or must the opening hold only what no condition replaces?
2. (Ruled: as drafted.) **An example's label.** IO-105's writer labels an example "Example:" or
   "Example, " and the condition it shows. Drafted strictly: the labels that
   named no condition ("two open proposals, …", "the projection of three
   standing terms", "for a choice between two renewal limits", …) became
   "Example:" or the condition's words; UI-57 loses its edge to UL-15 Term,
   which only its label used. Or may an example's label also say what it
   shows?
3. (Ruled: as drafted.) **UI-52 §1.** UI-52's second example shows a finding that names a
   proposed record, as SG-8 gives. Drafted as condition 1 with an example.
   It has no "Say" words of its own, only SG-8's form. A condition, or
   prose in the opening with its example dropped?
4. (Ruled: as drafted.) **UI-51: accepted and abandoned.** One slot ("[accepted | abandoned]"),
   not two conditions, as UI-51 has it. Two conditions would need an example
   for abandoned. Kept as one slot.
5. (Ruled: as drafted.) **UI-60's stopping layer.** UC-131 1a1 and 3a1 bring the question only
   down to the vision, or the terms; UI-60 holds no condition for it, and
   its word example stops at the terms with no condition saying so. Drafted
   as it was (the example labelled by §1, no use case). A condition of its
   own ("Where the question is about the vision, or a term, the reply stops
   at that layer and asks it")?
6. (Ruled: as drafted.) **UI-49's title.** "change" in its title becomes "record change" with its
   text (the logged UL-103 item). Or keep the title?
7. (Ruled: as drafted.) **The new examples** (UI-47's base, UI-49 §3 and §4, UI-50 §1, UI-57 §1,
   UI-58's base, UI-59 §2, UI-60's base) are made up for this draft: each to
   be read.
8. (Ruled: as drafted.) **UI-46's title** drops "the move of an edge" for "a move", to fit 65
   characters. Recognisable enough, or "The reply that says a proposal lacks
   a successor or an edge's move" (66)?

## Other faults found (not fixed)

- `BR-69: A proposal is accepted or abandoned once` example 4 (an accepted
  proposal is revised) and `BR-73: Only a proposed or an accepted record
  changes status` example 2 (an abandoned record is accepted) send the
  refusal to UI-52 (open from TRF-139); their edges move to `?ui-52` as they
  are.
- `BR-92: A proposal moves each edge of a standing record to a record it
  supersedes` examples 2 and 5 (a missing move) cite UI-52, where UI-46 is
  the reply for a proposal that lacks the move of an edge; their edges move
  to `?ui-52` as they are.
- UI-46 and UI-47 say "the edge by its kind" and "the edge's kind" for
  cites, uses, calls, imports or belongs to; no term holds it. Left.
- UI-47 and UI-60 say "change" where the term may be `UL-103: Record
  change`: ruled, fixed in `?ui-47` (see above).
- UI-59 has no citer (logged 2026-12-10); still so.
- UI-51 has no "Back to …" line (open from TRF-139); not added.
