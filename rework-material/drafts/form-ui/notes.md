# Notes: the form of a UI record

One proposal, `proposal.org`, source record `?io-ui`: one new I/O record
(`?io-ui The text of a UI record`), four successors (`?io-101`, `?br-106`,
`?br-107`, `?uc-143`, of `IO-101: A record in a file`,
`BR-106: A file or object not wholly in its form is refused whole`,
`BR-107: recs-db reads no line of a block as a heading, an edge or a section`
and `UC-143: Draft a record in its category's form`), and 18 moved edges of
16 records. Nothing is retired. No term is new.

Drafted against the store after TRF-154 (the style guide form, `IO-104`,
`UC-143`): no rebase is owed for the style guide draft.

Opened with `./recs-db show` before use: IO-100, IO-102, IO-103, IO-104 (the
models), IO-101, BR-106, BR-107, UC-142, UC-143, every standing UI record
(UI-46, UI-47, UI-49, UI-50, UI-51, UI-52, UI-57, UI-58, UI-59, UI-60),
IO-85, IO-86, IO-98, BR-66, BR-102, UL-63. `./recs-db projection UI`
(`--proposed`: none), `proposals` (none open), `cited-by` on IO-101, BR-106,
BR-107, UC-143, UI-46, UI-47, UI-49, UI-59, UI-60; `lineage` on UC-142,
IO-101, BR-106, BR-107.

Sources: `rework-material/analysis/form-records-plan.md` §0 and §5;
`rework-material/analysis/sg-2-context-missed.md` (G5, remedy 5); rework.org:
"Ruled (record keeper, 2026-12-10, …)" (1) to (4), "On the I/O form draft",
"On the bounded context form draft", "On the term form draft", "On the style
guide form draft", UI rulings (1) to (6), "Empty listings", the titles ruling
(option (b)), TRF-139 and "Open from TRF-139", (11), (12), "Found 2026-12-10:
UI-59 has no citer"; `rework-material/drafts/form-io/` and `form-sg/` for the
shape of the proposal.

## Where each line of the form comes from

| Line of `?io-ui` | Settled by |
|---|---|
| Decision sentence, then "Format:" and the notation | 2026-12-10 (4); `IO-100` |
| An I/O record, holding the form and nothing else; no why; no attachment | plan 0.1, 0.2; ruling (7); 2026-12-10 (1), (2) |
| Cites only I/O records and uses only terms | `BR-66` (an I/O format points to data descriptions, architectural decisions and terms; its own category) |
| Each condition a section with a key | ruling (4); `IO-101`'s §text names the form; plan 5.3 q1 (open: question 1) |
| The text before the conditions holds in every condition, unkeyed | plan 5.3 q1 (open: question 1) |
| Who gives the reply, and when, in the first sentence | remedy under the SG-2 finding; `BR-102` (a sentence applies where its record says, in its first sentence or title); plan 5.3 q2 (open: question 2) |
| Words after "Say", slots in square brackets | all ten standing UI records; plan 5.3 q3 (open: question 3) |
| One line citing each style guide record followed, nothing restated | rework.org 2026-12-08; `BR-89` |
| Cites another UI record's sections, restates none | ruling (3); TRF-139 open item (`UI-49`'s citers name its keys in words until UI sections are read) |
| A command's output cites the I/O record of its exit status and stream, in one line | ruling (1); TRF-140 (`UI-57`, `UI-58`, `UI-59` cite `IO-85`) |
| A listing says in a condition what it says where it finds nothing | "Empty listings" (2026-12-09, option (b)) |
| One example of the reply, one more for each condition with words of its own | ruling (5) |
| Examples name only EX records, and a proposed record by its handle | plan 0.6; `UI-52` uses `?renew` |
| One refused example | ruling (8); `IO-100`'s writer (a business rule, `?br-106`, refuses a UI text out of the form) |
| Title: a name for the reply or screen, by its situation | titles ruling, option (b); plan 5.3 q4 (open: question 4) |
| One form for an agent's reply, a command's output and a screen | plan 5.3 q5 (open: question 5); a screen's source goes in a block as `IO-86`'s writer already gives, so the form does not restate it |

Not in the form, as plan 0.4 gives: `IO-85`, `SG-9`, `SG-10`, `SG-11`,
`UI-49`. The form says a UI record cites the style guide records and the
I/O record it follows; which ones is each UI record's own edges. "A UI record
names no use case step it serves" is held by `BR-66`, so it is not restated.

## The successors

Each regenerated from `./recs-db --json show` and diffed against it; nothing
else changed.

`?io-101` (of `IO-101: A record in a file`):
- `IO-101 §text`: "an I/O record's as IO-100 gives; a record of any other
  category has no fields and no sections" becomes "an I/O record's as IO-100
  gives, a UI record's as ?io-ui gives; a record of any other category …";
  CITES gains `?io-ui`.
- Its last example, "Example, a UI record whose text holds HTML in a block",
  showed a UI record's text out of the new form (no example; the first
  sentence names no one who gives it), which `?br-106` would refuse while the
  example says the record is sent; both apply to a record in a file recs-db
  sends (`BR-102`). The text becomes "The screen the system shows a reviewer
  lists the proposal's records, one to a line." then "Example:" and the block,
  and the reading adds that "2. not a step" is "so it is no condition of the
  UI record". (See question 8.)

`?br-106` (of `BR-106`): the rule's list adds `[[?io-ui]]` after `[[IO-100]]`;
`[[IO-101]]` becomes `[[?io-101]]`; CITES likewise. Examples unchanged.

`?br-107` (of `BR-107`): the list of forms giving each heading, edge and
section adds `[[?io-ui]]`; `[[IO-101]]` becomes `[[?io-101]]`; CITES
likewise. Examples unchanged (example 2 already shows a UI record).

`?uc-143` (of `UC-143`): §1 adds `[[?io-ui]]` ("…, [[IO-103]], [[IO-104]] or
[[?io-ui]] gives."); CITES gains `?io-ui from 1`. var 2' already names "a UI
record".

`?io-ui` does not cite `?io-101`: with `?io-101` citing `?io-ui`, the
service refuses the cycle (`no_chain_of_edges_leads_back_to_the_record_it_starts_from`),
so its first example's reading says "A UI record in a file" without the edge.

## Moves

From `./recs-db --json cited-by` on IO-101, BR-106, BR-107 and UC-143,
every edge of a standing record not in the proposal:
- `IO-101`: BR-94, BR-95, BR-98, BR-99, IO-88, IO-89, IO-93, IO-97, IO-102,
  IO-103, IO-104 (11; BR-106 and BR-107 are in the proposal, written to
  `?io-101`)
- `BR-106`: BR-97, BR-98, BR-100 (3)
- `BR-107`: none
- `UC-143`: UC-119 §4, UC-134 §2, UC-137 §3, §3a1, all CALLS (4)

`python3 -I rework-material/drafts/form-io/check-moves.py rework-material/drafts/form-ui/proposal.org`:

```
needed 18 held 18 missing 0 extra 0
```

`./recs-db check form ../rework-material/drafts/form-ui/proposal.org`:

```
The change would be applied; nothing was written.
```

## Questions for the record keeper

The plan's five (§5.3), drafted as recommended:

1. **The key of a condition's section.** Drafted: each condition one
   numbered line, keyed from 1 in order, as `UI-49` keys its lines and a
   business rule numbers its examples; the text before the first condition
   holds in every condition, has no key, and is cited by the record whole.
2. **Whose reply, in the first sentence.** Drafted: the first sentence names
   who gives the reply and when ("The reply recs-db gives when …", "The
   agent's reply to the record keeper when …"). The remedy says "the agent's
   or recs-db's"; the form is drafted with "who gives the reply" in general,
   since a project that adopts the records has UI records whose replies
   neither gives. Agent's or recs-db's only, or who gives it in general?
3. **"Say '…'" as the fixed way to give the words**, slots in square
   brackets named by what fills them. Drafted: yes, for a UI record; ruling
   (14)'s freedom stays with style guide records.
4. **The title.** Drafted: keep the "The reply …" name form, a name for the
   reply or screen by its situation; shorten the five over 65 characters in
   their successors (listed below, not drafted).
5. **One form for an agent's reply, a command's output and a screen.**
   Drafted: one form; a screen's source goes in a block, as `IO-86`'s writer
   gives.

Raised in drafting:

6. **No reading paragraph after a UI record's example.** None of the ten
   standing UI records gives one; the example's label names the condition.
   Drafted without one. An I/O record's examples keep theirs (`IO-100`).
7. **A section that holds in every condition.** `UI-49 §5` ("End with the
   step the work goes back to") holds in every case, and its citers cite it
   by its key. The form puts what holds in every condition before the first
   condition, unkeyed. May a keyed line hold in every condition (so a
   record another cites by its key keeps it), or does `UI-49`'s successor
   move it into the opening and its citers cite the record whole?
8. **`IO-101`'s last example rewritten.** Its UI record was out of the new
   form; the successor gives it a first sentence naming who shows the
   screen, and its block becomes the example. Is that the change wanted, or
   should the example name a record of another category?
9. **Conditions inside an opening list.** `UI-47` and `UI-60` open with a
   list of the reply's parts, some items carrying their own condition
   ("Where the proposal moves no edge, it gives neither"). The form makes
   each condition in which the reply differs a numbered line; their
   successors would move those out of the list. Agreed?
10. **The command-output line cites no record in the form.** The form says
    "the I/O record that gives its exit status and stream", not `IO-85`, as
    the form serves any project's UI records; each recs-db reply cites
    `IO-85` itself, as `UI-57` to `UI-59` do.

## The UI titles over 65 characters

For successors at the UI catch-up, not drafted here:

| Characters | Record |
|---|---|
| 90 | `UI-46: The reply that tells the record keeper a proposal lacks a successor or the move of an edge` |
| 84 | `UI-51: The reply that tells the record keeper the proposal is already accepted or abandoned` |
| 78 | `UI-59: The reply that lists a projection's records, in the order of their identifiers` |
| 72 | `UI-52: The reply that tells the record keeper why a write rule refused a change` |
| 66 | `UI-57: The reply that lists the open proposals, each by its source record` |

`UI-50: The reply that tells the record keeper a record no longer stands` is
64.

## Other faults found (not fixed)

- Every standing UI record is out of `?io-ui` once it stands (plan 5.5):
  none keys its conditions as sections; `UI-46`, `UI-47`, `UI-49`, `UI-50`,
  `UI-51` and `UI-52` do not name in their first sentence who gives the
  reply (`UI-47` opens "When the proposal is shown, the reply:"); `UI-57` and `UI-59`
  give their empty-listing sentence in the opening, not as a condition;
  `UI-57`'s "No open proposals." and `UI-59`'s "No [category] is proposed."
  have no example (ruling (5)).
- `UI-50`, `UI-51` and `UI-52` cite `UI-49` "at 1, 3 and 5" in words; once
  `?io-ui` stands and recs-db reads UI sections, their successors cite
  `UI-49 §1, §3, §5` (TRF-139 open item).
- `UI-59: The reply that lists a projection's records, in the order of their identifiers`
  has no citer (`cited-by` prints nothing), so no use case reaches it
  (logged 2026-12-10).
- `IO-86: A block is read whole, from its begin line to its end line`'s
  examples show a review screen's text ("The review screen lists the
  proposal's records:" then a block) that is out of `?io-ui` if read as a
  whole UI record's text; it reads as an excerpt of a text with a block, so
  left as it is; at its next change.
- `./recs-db --json show IO-101` gives `sections: null`: the service reads no
  I/O record's sections yet (ruling (12), owed in the reification); UI
  sections are owed with them.
