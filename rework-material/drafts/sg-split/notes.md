# Notes: Split SG-1 and SG-3 into five style guide records, with the terms Question card, Candidate mark and Quote

## What is proposed

From rework.org, "Open items from the skills analysis", the rulings from "A
style guide record is one component" (2026-12-08) through "\"Candidate mark\"
and \"Quote\" belong to Record management" (2026-12-09). Texts from
`rework-material/form-research/sg-split-texts.md`; titles from
`rework-material/form-research/titles.md` §4.

One proposal, `proposal.org`, source record `?sg-question-card`: three new
terms, five style guide records (two of them successors), four UI successors,
and 19 moves (47 edges). Nothing is retired.

Every record named below was opened with `./recs-db show` before it was cited
or changed. Each citation in a text is written in the short form, `[[SG-2]]`,
as `IO-81: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets`
gives; recs-db shows it with its title.

## The terms (Record management)

Each is one sentence, genus and difference, in the form of `UL-63: Section`,
`UL-80: Citation` and `UL-85: Superseded`; each belongs to `BC-2: Record management`,
as ruled 2026-12-09 ("Question card" belongs to Record management; "Candidate
mark" and "Quote" belong to Record management). Agreed as words: "Question
card", "Candidate mark" and "Quote" are agreed as terms (2026-12-09).

- `?question-card: Question card`: "The example the agent brings the record
  keeper with a question, which plays out one named case of a rule in Given,
  When and Then." Uses `UL-74: Agent`, `UL-6: Record keeper`.
- `?candidate-mark: Candidate mark`: "The mark "(candidate)", written after a
  rule, a title or a word the record keeper has not yet agreed to." Uses
  `UL-64: Title`, `UL-6: Record keeper`.
- `?quote: Quote`: "A record's own words, or a retirement's reason, given
  exactly as written." Uses `UL-1: Record`, `UL-75: Retirement` (Proposal context).
  It covers the retirement's reason by the ruling "Quoting a record's own
  words and quoting a retirement's reason are one decision" (2026-12-09).

## The style guide records

Each is titled by its headword and opens with a sentence that states its
decision, by the ruling "a record's title is short ... a name for a style
guide ... whose text's first sentence states the decision" (2026-12-09).
Each uses the term records of its words, the new three by handle.

1. `?sg-question-card: Question card`, succeeds
   `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then`.
   The text of sg-split-texts.md record 1 (A, B, C), with two changes: the
   opening becomes "Present the example the record keeper decides from as one
   question card, which plays out one named case of the rule, in this order:";
   the Rule line's mark is "marked by the candidate mark, as `?sg-candidate-mark` gives".
   Cites `?sg-candidate-mark`; uses `UL-6`, `UL-1`, `?question-card`, `?candidate-mark`.
2. `?sg-candidate-mark: Candidate mark`, new. D's text; "by "(candidate)""
   becomes "by the candidate mark, "(candidate)"".
3. `?sg-reference: Reference to a record`, succeeds
   `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`.
   E+F's text, with:
   - "In a reply to the record keeper:" becomes the decision sentence: "In a
     reply to the record keeper, cite a record and each of its sections the
     first time the reply refers to them, and never refer to them again by the
     identifier alone:"; the list items follow verbatim (term brackets moved to
     the first sentence).
   - "where a record spoken of is not yet in the records database, refer to
     its sections by what they say, without numbers" becomes "refer to a
     section of a record a proposal proposes as `?sg-proposed-section` gives",
     by the ruling of 2026-12-09 (option (a), as `UI-41` writes it).
   - "a quote of that section, as `?sg-quote` gives" now uses `?quote`.
   Cites `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`, `?sg-quote`, `?sg-proposed-section`.
4. `?sg-quote: Quote`, new. G's text widened to "give a quote, a record's own
   words or a retirement's reason, exactly as the record or the retirement
   holds them" (ruling 2026-12-09, one decision). Adds a retirement example
   (Recommended, from `UI-43`'s example) and a Not recommended retirement line.
5. `?sg-proposed-section: A proposed record's section`, new, by the ruling of
   2026-12-09: "In a reply to the record keeper, refer to a section of a
   record a proposal proposes by the record's handle, the section and the
   record's title, written as `SG-2` gives a citation, with the handle in
   place of the identifier." Example `?renew §3: Renew a loan`, from `UI-41`.

## The UI successors

Titles and text verbatim but for what is listed. By
`ADR-110 §Consequences: Move each edge that says what a record rests on to the successor of the record it names, in place`
and `BR-80: An updated edge goes to the successor and sections that carry what its record rests on`,
a move only goes to the successor of the record the edge names, and only
where that successor carries what the record rests on; every one of these
four changes text beyond its edge, or rests on a part of `SG-3` that leaves
its successor, so each takes a successor.

- `?ui-41` (`UI-41: The reply that tells the record keeper why a write rule refused a change`):
  "and a section of it by that handle, the section and the title, as
  `?renew §3: Renew a loan` is written" becomes "and a section of it as
  `?sg-proposed-section` gives". Edge to `?sg-proposed-section` added.
- `?ui-42` (`UI-42: The reply that tells the record keeper a proposal lacks a successor or the move of an edge`):
  "quotes the sentence as `SG-3` gives" becomes "quotes the sentence as
  `?sg-quote` gives". Its edge rests on quoting, which moves out of `SG-3`'s
  successor to `?sg-quote`, not a successor of `SG-3`: no move can carry it.
  Uses `?quote`.
- `?ui-43` (`UI-43: The reply that shows a proposal`):
  - "its reason quoted exactly in a code block" becomes "its reason, quoted
    as `?sg-quote` gives" (ruling 2026-12-09, retirement's reason).
  - invalidated sentences "each quoted as `?sg-quote` gives" (was `SG-3`).
  - "marks a title or a word not yet agreed by '(candidate)' after it"
    becomes "... by the candidate mark, as `?sg-candidate-mark` gives".
  - Edge to `SG-3` replaced by `?sg-quote` and `?sg-candidate-mark`; uses `?quote`, `?candidate-mark`.
- `?ui-44` (`UI-44: The reply that brings the record keeper a question`):
  - use case step item and the I/O, UI and data description item each "as
    `?sg-reference` gives" (the second is new, in place of its restatement).
  - "marked '(candidate)'" becomes "marked by the candidate mark, as
    `?sg-candidate-mark` gives".
  - "gives the example that illustrates the rule in the situation, as `SG-1`
    gives" becomes "gives the question card that illustrates ..., as
    `?sg-question-card` gives"; "the example's Then" becomes "the card's Then".
  - Edges to `SG-1`, `SG-3` replaced by `?sg-question-card`, `?sg-reference`,
    `?sg-candidate-mark`; uses `?question-card`, `?candidate-mark`.

## The moves

`BR-79: A proposal moves each edge of a standing record to a record it supersedes`.
`cited-by SG-1` gives `UI-44`; `cited-by SG-3` gives `UI-42`, `UI-43`,
`UI-44`: all four are superseded here, so their edges need no move. The
moves are for the edges to the four UI records, each to the whole successor,
which still carries the reply each cites:

- to `?ui-41`: `BR-68` (2), `BR-69` (4), `BR-70` (2, 3, 7), `BR-71` (4),
  `BR-73` (2, 4), `BR-74` (4), `BR-75` (2, 3, 5), `BR-76` (2), `BR-78` (2),
  `BR-79` (2, 3), `BR-82` (2, 4, 6, 7), `BR-84` (2, 3, 4), `BR-86` (2-6),
  `BR-87` (2, 3, 4), `UC-101: Send a proposal` (2b1), `UC-109: Agree to a proposal` (5b1).
- to `?ui-42`: `UC-94: Validate a proposal against the standing records` (2a1, 2b1).
- to `?ui-43`: `UC-92: Review a proposal` (3), `UC-109: Agree to a proposal` (2).
- to `?ui-44`: `UC-104: Answer a question the agent raises` (1a1, 1b1, 1c1, 2a1, 3a1, 3b1, 4a1, 6, 7, 8).

Checked by script: the 47 edges of the file's moves equal the 51 edges
`./recs-db --json cited-by` gives for `SG-1`, `SG-3`, `UI-41` to `UI-44`,
less the four held by the superseded UI records. `check form` does not check this.

## check form

`./recs-db check form /home/stag/src/workbench/recs-files-relatedb/rework-material/drafts/sg-split/proposal.org`, run from `recs_db/`:
```
The change would be applied; nothing was written.
```

## Choices no ruling settles

1. Source record: `?sg-question-card`.
2. The first sentence of `?sg-question-card` and `?sg-reference`: written by
   me, to state the decision under a headword title (the other three already
   opened with it).
3. `?sg-proposed-section` cites `SG-2` for the form ("written as `SG-2` gives
   a citation, with the handle in place of the identifier") rather than
   restating backticks and one line; it covers only a reply to the record
   keeper, and only sections, as the ruling words it. `?ui-41` keeps naming the
   proposed record itself "by its handle and its title".
4. `SG-3`'s sentence covered any record "not yet in the records database"; the
   replacement covers a record a proposal proposes. A record spoken of before
   any proposal file holds it is now covered by nothing.
5. The new terms swept into the UI successors: `?ui-42` and `?ui-43` use
   `?quote` where they say "quotes"/"quoted"; `?ui-43`, `?ui-44` use
   `?candidate-mark`; `?ui-44` uses `?question-card` ("the card's Then" in
   place of "the example's Then"). `?ui-44`'s "the vision ..., quoted" is left
   unbracketed: the vision is neither a record nor a retirement.
6. `?quote` (Record management) uses `UL-75: Retirement`, a term of
   `BC-1: Proposal context`. No ruling says a term may use a term of another
   context; check form passes.
7. The definitions' wording, the new example lines in `?sg-quote` and
   `?sg-proposed-section`, and the retirement example set in a fenced code block
   (`UI-43`'s own example indents it; both are code blocks).
8. "agent" in `?sg-question-card` stays without double brackets, as in `SG-1`
   and sg-split-texts.md.
9. Not changed, each a possible follow-up: `UC-104 §7` says "gives an example
   that illustrates the rule" (could name the question card); the examples of
   `BR-75`, `BR-86` and `BR-87` use an example term named "Quote", now also a
   real term of Record management.

## Word counts

`split` on whitespace of each record's text in proposal.org, double-bracket
markup included, title excluded. "Rule text" is the text before "Recommended:"
or the first example. The style guide records:

| Record | Title words | Rule text | Whole text |
|---|---|---|---|
| `?sg-question-card` | 2 | 222 | 637 |
| `?sg-candidate-mark` | 2 | 31 | 116 |
| `?sg-reference` | 4 | 182 | 317 |
| `?sg-quote` | 1 | 41 | 155 |
| `?sg-proposed-section` | 4 | 41 | 103 |

The terms: `?question-card` 25, `?candidate-mark` 20, `?quote` 12.
The UI successors (whole text): `?ui-41` 275, `?ui-42` 370, `?ui-43` 986, `?ui-44` 667.
