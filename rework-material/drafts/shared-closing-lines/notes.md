# Notes: The lines that end a refusal of the record keeper's change are held once

One proposal, `proposal.org`, source record `?ui-end`: one new UI record, three
successors and 46 moved edges of 20 records. Nothing is retired. No term is
new. The rulings are rework.org, "Form questions, rulings 2026-12-09", (3) and
"The wording", (4) and (5); "Placement between UI and SG" (a sub-screen is a
screen; reuse does not make it SG); the title ruling under "A record's title"
(a UI record takes a name, its text's first sentence states the decision).

Opened with `./recs-db show` before use: UI-39, UI-40, UI-45, UI-35, UI-46,
UI-47, UI-48, SG-2, SG-4, SG-5, SG-6, SG-7, SG-8, BR-66, BR-69, BR-73, BR-80,
BR-89, BR-90, BR-92, ADR-134, IO-81, IO-84, UL-72, UL-73; the titles of every
standing UI record (`./recs-db projection UI`); `./recs-db cited-by` UI-39,
UI-40, UI-45. `./recs-db check form proposal.org`: "The change would be
applied; nothing was written."

## The new record

`?ui-end The end of a reply that refuses a change` (candidate title).

- `BR-66: A record has edges only to its own category and the categories its category points to`
  lets a UI record cite a UI record (its own category); the three successors cite it.
- `BR-89: A record cites another record rather than restate it`: the three
  successors drop the lines and cite `?ui-end`.
- Its first sentence states the decision (`BR-90: A record's title is short and tells a reader of its category why and when to open it`;
  the title ruling).
- Ruling (4): each condition is a keyed line, 1 to 5. Ruling (5): one example
  for each condition with words of its own (1, 2, 5). 3 has the words of 2, and
  4 the words of 1, so neither has an example of its own.

### Each condition, against the three records as they stand

| Key | Condition, in `?ui-end` | Words | From | Cited by |
|---|---|---|---|---|
| 1 | the record keeper's change makes a proposal | The records are as they were. | UI-39 ("Where the record keeper's change makes a proposal"); UI-45 ("Where the change was a proposal being made") | `?ui-39`, `?ui-45` |
| 2 | the change was a revision or an acceptance | The change is left as it was proposed. | UI-45, word for word | `?ui-45` |
| 3 | the change's proposal is open | The change is left as it was proposed. | UI-39 ("Where the proposal is open"; "Your change" gives way, by the wording ruling) | `?ui-39` |
| 4 | the change accepts or abandons a proposal already accepted or abandoned | The records are as they were. | UI-40, whose situation this is (its title, and `BR-69` examples 2 and 3) | `?ui-40` |
| 5 | (every reply that gives it) | Back to [citation of the step]. | UI-39 ("Both end with the step …"), UI-45 | `?ui-39`, `?ui-45` |

No condition is new. 1 merges UI-39's and UI-45's wording of one condition. 3
departs from UI-39 by one word: "the proposal" becomes "the change's
proposal", as the line no longer follows UI-39's sentence that names the
proposal. UI-40 does not end with the step today, and its successor does not
cite 5.

## The successors: changed text, old and new

Only what citing `?ui-end` needs changes. The examples are kept as they are.

`?ui-39` succeeds `UI-39: The reply that tells the record keeper a record no longer stands`.
- Old, end of paragraph 1 and paragraph 2: "… Where the record keeper's
  change makes a [[UL-73][proposal]], then say 'The records are as they
  were.' Where the proposal is open, then say 'Your change is left as it was
  proposed.'" / "Both end with the step the work goes back to, by its
  [[UL-80][citation]]. Say 'Back to [citation of the step].'"
- New: "… It then ends as [[?ui-end]] gives at 1, 3 and 5."
- "Each citation in it" becomes "Each [[UL-80][citation]] in it", as the
  bracket on citation left with paragraph 2.
- Edges: CITES `?ui-end` added; USES UL-73 dropped (its one sentence left).

`?ui-40` succeeds `UI-40: The reply that tells the record keeper the proposal is already accepted or abandoned`.
- Old: "… then says what became of the [[UL-1][records]]. Say '[name of the
  proposal] was [accepted | abandoned] in the change of [version].' and 'The
  records are as they were.'"
- New: "… then says what became of the [[UL-1][records]], as [[?ui-end]]
  gives at 4. Say '[name of the proposal] was [accepted | abandoned] in the
  change of [version].'"
- Edges: CITES `?ui-end` added.

`?ui-45` succeeds `UI-45: The reply that tells the record keeper why a write rule refused a change`.
- Old, paragraph 2: "It then says what became of the change, and ends with
  the step the work goes back to, by its citation. Where the change was a
  [[UL-73][proposal]] being made, say 'The records are as they were. Back to
  [citation of the step].' Where it was a revision or an acceptance, say 'The
  change is left as it was proposed. Back to [citation of the step].'"
- New, paragraph 2: "It then says what became of the change, and ends with
  the step the work goes back to, as [[?ui-end]] gives at 1, 2 and 5."
- Edges: CITES `?ui-end` added; USES UL-73 dropped (its one sentence left).

## Moves

`BR-92: A proposal moves each edge of a standing record to a record it supersedes`,
each as `ADR-134 §Decision: Move an edge to a superseded record's successor, in place`
gives, to the one successor, as `BR-80: An updated edge goes to the successor and sections that carry what its record rests on`
gives. Every edge to the three is a CITES edge of an accepted record, to the
whole record: UI-39 9 edges, UI-40 3, UI-45 34; 46 edges of 20 records. A
script compared the `* Move` blocks with `./recs-db --json cited-by` for each:
46 needed, 46 held, none missing, none extra. No other proposal is open.

## The title

Chosen: "The end of a reply that refuses a change" (candidate). A name, as the
title ruling gives a UI record; it names what it holds (a section of a reply,
not a reply), beside the standing "The reply that …" titles.

Alternative: "The lines that close a reply to a refused change" (candidate).

Words: "reply", "refuses", "change", "end" and "line" are plain words the
standing UI records already use ("refused a change", "ends with the step",
"one to a line"); none is a term or spelled like one. "Change" is used as
UI-39, UI-40 and UI-45 use it, not as `UL-72: Record change` (Record management);
whether `?ui-end` should say and use Record change is a question below.

## Other records that hold the words (search "as they were", "left as it was proposed", "Back to")

The searches match by word; an exact-phrase grep over the text of the 149
standing records found the lines, as a reply's words, only in UI-39, UI-40
and UI-45. Near matches, none of which I take to restate the lines:
- UC-91, UC-96, UC-97, UC-101, UC-119, UC-120: Minimal guarantee "The standing
  records are as they were." (a use case's guarantee, not a reply's words);
- IO-78: an example's "its records stay as they were";
- UI-35: "[path of the file] was left as it was";
- UI-47: an example quotes a hypothetical record's "'The loan was not made.
  Back to [citation of the step].'"
Question: does any of them join? I add none.

## Open questions for the record keeper

1. Ruling (4) asks for each condition to be a section with a key, but
   `IO-84: A record in a file is a heading of its handle or identifier and its title, its category and edges, and its text`
   gives a UI record no sections ("a record of any other category has no
   fields and no sections"). `check form` refused `?ui-end §1` and the like
   (`cited_section_exists`). The draft keys the lines 1 to 5 in the text, and
   each successor cites the whole record, naming the keys in its sentence
   ("as [[?ui-end]] gives at 1, 3 and 5"). Should IO-84 first give a UI record
   keyed sections, so the edges name them, or does the draft stand?
2. Conditions 2 and 3 (UI-45 "a revision or an acceptance", UI-39 "the
   proposal is open"): one condition, or two? The draft keeps two.
3. Conditions 2 and 4 overlap and give different words. `BR-69` example 4
   (an accepted proposal revised) and `BR-73` example 2 (an abandoned record
   accepted) cite UI-45, whose condition 2 says "The change is left as it was
   proposed." for a proposal no longer open; condition 4 says "The records are
   as they were." for a proposal already accepted or abandoned. This stands
   in the records today; the draft keeps it.
4. UI-40 does not end with the step the work goes back to. Does it cite 5?
5. The lines sit differently in each example: UI-39 puts "Back to …" in a
   paragraph of its own, UI-45 on the line of "The records are as they
   were.", UI-40 puts "The records are as they were." on a line of its own.
   Does `?ui-end` say where the lines sit?
6. Does `?ui-end` say "record change" and use `UL-72: Record change`
   (Record management), in place of "change"?
7. `UI-46: The reply that tells the record keeper a proposal lacks a successor or the move of an edge`
   refuses a change too and ends "Revise the proposal to add …", with neither
   line nor the step. Does it join?

## Other faults found, not fixed

- `BR-92` example 2 and example 5 (a missing move) cite UI-45, while UI-46
  holds the reply for a proposal that "holds no move of the edge".
- UI-45's text in the store shows "as [[SG-8][SG-8: …]] gives" with a
  description on a cites edge, where IO-81 writes a cited edge with none (the
  draft writes `[[SG-8]]`).

## What (4) and (5) would further ask of the three successors

- `?ui-39`: two conditions with words of their own, a superseded record and a
  retired record, each a keyed section; the retired one has no example.
- `?ui-40`: accepted and abandoned are one slot ("[accepted | abandoned]"); if
  they are two conditions, the abandoned one has no example.
- `?ui-45`: its conditions (each rule and finding; a finding that names a
  record a proposal proposes) become keyed sections; each has an example.
  Its two examples both end on condition 1; condition 2 has no example in
  UI-45 (it has one in `?ui-end`).
