# Notes: a citation takes the record keeper to the record and every section it carries

One proposal, `proposal.org`, with source record `?cited`. It holds:
- one new style guide record, `?cited`;
- six successors: `?ui-46`, `?ui-47`, `?ui-48`, `?ui-49`, `?ui-50`, `?ui-52`;
- 56 moved edges of 21 records.

Nothing is retired and no term is new. The title `A cited record and its sections` is a candidate.

The open item is in rework.org, "Open from TRF-136": UC-104's i4 "is held by no style guide record; SG-6 Reference to a record covers only the list item or quote under a cited section".

The ruling is rework.org, "Ruled (record keeper, 2026-12-09), option (a)". It says the detail of UC-104's i1–i4 "(layers, titles, going from a citation to the record) lives in UI-48 and the style guide records". It does not live in interests copied into the callers.

Also read:
- `rework-material/analysis/sg-2-context-missed.md`: G3, and remedy 3.
- rework.org, the TRF-144 entries: SG-9 says where it applies, and SG-10 is recs-db's own replies.
- `rework-material/drafts/use-cases/review.md`, "Reach to the vision". This is where i4 came from: a party that "recognizes each citation, the record and every section it carries, so it can take the record keeper to that record and section", folded into the record keeper's interest.

Opened with `./recs-db show` before use:
- SG-4 to SG-10
- UI-46 to UI-52
- UC-104, UC-119, UC-131
- BR-66, BR-67, BR-90, BR-92, BR-102
- ADR-134, IO-89, IO-98
- UL-63, UL-65, UL-66, UL-73, UL-76, UL-101, UL-102, UL-106

`./recs-db cited-by` was run on SG-6, SG-8, SG-9, SG-10 and UI-46 to UI-52.

`./recs-db check form proposal.org`: "The change would be applied; nothing was written."

## Where UC-104's i1–i4 are held now

`UC-104: Answer a question the agent raises` (superseded):
- i1: the record keeper "wants to answer from their own records, with the question's context given and bounded and a concrete case of it in front of them, so they need not work out which records, which sections of them, or which situation the agent means"
- i2: the record keeper "wants each layer of the question stated as the agent understands it, so they can refute any layer or answer it directly"
- i3: the record keeper "wants each record referred to by its title: by its identifier alone, one record is impossible to tell from another"
- i4: the record keeper "wants to be taken from each citation to the record and every section it carries"

| Interest | Held now by | How |
|---|---|---|
| i1 | `UI-48: The reply that brings the record keeper a question`, with `SG-4: Question card`; the interest "wants each question the work raises brought to them answerable from their own records" of the use cases that call `UC-131: Answer a question the agent raises` (for example `UC-119: Create a proposal`, i3) | UI-48 gives the layers, each record by its citation with what each section says, and the question card |
| i2 | `UI-48: The reply that brings the record keeper a question`; `UC-131 §6, §9c: Answer a question the agent raises` | UI-48: "how the agent understands it to apply, and where the agent is unsure"; §6 brings each layer as the agent understands it; §9c finds a refuted layer again |
| i3 | `SG-6: Reference to a record`, with `SG-9: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line` | SG-6: the first reference gives the citation, later ones use "its citation, its title or a description of it; never by the identifier alone". SG-9: a citation is the record name (`UL-66: Record name` (Record management): identifier and title), and a title is set in backticks. The reason ("one record is impossible to tell from another") is held as a reason by no record; the definition of Record name ("what bounds what is said to that record and gives its context") is the nearest |
| i4 | None today; `?cited` in this draft | SG-6's second item holds the section half only, the list item or quote under the line. No record says a citation takes the record keeper to the record itself |

So i3 is already held, and this draft leaves it alone.

## The new record, and why it is new and not a successor of SG-6

```
* ?cited A cited record and its sections
:KIND: SG   :CITES: SG-6; SG-8; SG-9
Wherever the agent cites a record to the record keeper, give each citation so that it takes the record keeper to the record and to every section it carries: name a record the record keeper opens by the identifier the citation gives, or a record a proposal proposes by its handle, as [[SG-8]] gives; name each section by the key the record carries it under, and no section the record does not carry; and give what each section says under the line that first cites it, as [[SG-6]] gives. Write each citation as [[SG-9]] gives.
```

Recommended:
- a section cited with what it says under the line (`EX-8 §2`, `EX-5 §Context`).

Not recommended:
- a section named by anything but its key (`§the second rule`);
- a part of a section (`§Context, first paragraph`);
- a section of a record that carries none (`EX-6 §2: Quote`, as a style guide record carries no sections);
- an identifier that is not the record's (`EX-9: Frobnicate the widgets`).

Why it is a new record:
- **Where it applies.** It applies where SG-9 does: wherever the agent cites a record to the record keeper. Its first sentence says so, as `BR-102: A sentence is invalidated only by a record change that applies where it does` and ruling (13) give.
  - SG-6 applies in "a reply to the record keeper", and only UI-48 cites it.
  - UI-46, UI-47, UI-49, UI-50 and UI-52 give citations too, and cite only SG-9.
- **The test the SG split used** (`rework-material/form-research/sg-split.md`): rules on one headword stay in one record only where they cannot change apart.
  - SG-6 says when a reply cites a record or a section, and how it refers to it again.
  - Where a citation takes the record keeper can change without changing either. A citation that links is the case below.
- **It does not repeat SG-6 or SG-9; it cites them.**
  - SG-6 for the section half, the list item or quote under the line.
  - SG-9 for the citation's shape.
  - `SG-8: A proposed record's section` for a handle.
  - SG → SG is allowed by `BR-66: A record has edges only to its own category and the categories its category points to`.
- **Its own content** is what i4 adds:
  - the citation names a record the record keeper can open by the identifier it gives;
  - it names each section by the key the record carries it under, and no section the record does not carry.

The title is a candidate: `A cited record and its sections` (candidate), a headword as `BR-90: A record's title is short and tells a reader of its category why and when to open it` (example 2) gives. Others: `From a citation to the record` (candidate), `Where a citation takes the record keeper` (candidate).

## Which UI records cite it, and which take a successor

None reaches `?cited` through SG-9:
- Edges run from each UI record to SG-9, and SG-9 has edges only to terms.
- SG-9 cannot cite `?cited` either. `?cited` cites SG-9, SG-6 and SG-8, and SG-6 and SG-8 cite SG-9. So an edge from SG-9 to `?cited` would close a chain, against `BR-67: No chain of edges leads back to the record it starts from`.

So each reply whose text gives a citation to the record keeper takes a successor. In each successor one sentence changes and the rest stays word for word:
- Old: "Each citation in it is written as [[SG-9]] gives." (UI-50: "Each [[UL-106][citation]] in it …")
- New: "Each citation in it is written as [[SG-9]] gives, and takes the [[UL-6][record keeper]] to the [[UL-99][record]] and every [[UL-63][section]] it carries, as [[?cited]] gives."
- Edges: CITES `?cited` added. USES UL-6, UL-63 and UL-99 are added where the record lacked them. `?ui-50` and `?ui-52` cite `?ui-49` in place of UI-49.

| Record | Gives a citation to the record keeper | Result |
|---|---|---|
| UI-46 The reply that tells the record keeper a proposal lacks a successor or the move of an edge | "by the citation of its record"; record names | `?ui-46` |
| UI-47 The reply that shows a proposal | "the citation of its record", "the citation of the record and sections it moves to" | `?ui-47` |
| UI-48 The reply that brings the record keeper a question | each use case step, term, rule and I/O, UI and data description record, by its citation | `?ui-48` |
| UI-49 The end of a reply that refuses a change | "Back to [citation of the step]" | `?ui-49` |
| UI-50 The reply that tells the record keeper a record no longer stands | record names, and the step through UI-49 at 5 | `?ui-50` |
| UI-51 The reply that tells the record keeper the proposal is already accepted or abandoned | No: it names a proposal and a version, and ends at UI-49's line 4, which gives no citation | Move only, UI-49 → `?ui-49` (question 5) |
| UI-52 The reply that tells the record keeper why a write rule refused a change | record names and section citations, and the step through UI-49 at 5 | `?ui-52` |

UI-57, UI-58 and UI-59 are recs-db's replies and cite `SG-10: A record name in a reply recs-db gives`. They are outside `?cited`'s first sentence and do not cite it.

## Where the reply is on a surface that can link

This is not decided here. In a terminal, a citation takes the record keeper to the record only by what it names: they open the record by its identifier (`recs-db show`) and find each section by its key. That is what `?cited` asks.

Where the reply is shown on a surface that can link, the citation could itself be a link to the record and section. `review.md` proposed, for that case, "an IO record that the citation SG record cites" for the citation's machine-readable form. `?cited` says nothing of links. Whether a link is given, and where, is the record keeper's to decide.

## Moves

`BR-92: A proposal moves each edge of a standing record to a record it supersedes`, each as `ADR-134 §Decision: Move an edge to a superseded record's successor, in place` gives:
- UI-46: `UC-139` at 2a1, 2b1.
- UI-47: `UC-125` at 2, `UC-135` at 3.
- UI-48: `UC-131` at 1a1, 1b1, 1c1, 2a1, 3a1, 3b1, 4a1, 6, 7, 8.
- UI-49: `UI-51` (whole record). The edges of UI-50 and UI-52 are written in `?ui-50` and `?ui-52`.
- UI-50: `BR-71` at 2, 3, 5; `BR-74` at 2, 3; `UC-132` at 2a2; `UC-136` at 1a1.
- UI-52: 14 business rules (BR-68, BR-69, BR-70, BR-71, BR-73, BR-74, BR-75, BR-76, BR-78, BR-82, BR-84, BR-86, BR-87, BR-92) at their examples; `UC-125` at 5b1; `UC-132` at 2b1.

A script compared the `* Move` blocks with `./recs-db --json cited-by` for the six superseded records, leaving out the records the proposal supersedes. The result was 56 needed, 56 held, 0 missing, 0 extra, in 21 `* Move` blocks. No proposal is open (`./recs-db proposals`). `./recs-db check citations`: "Every standing record cites only standing records."

## Open questions for the record keeper

1. **Cost.**
   - `?cited` applies wherever the agent cites a record to the record keeper, by its first sentence (`BR-102`), whatever cites it.
   - One citer, UI-48, would be enough to give it a path to the vision (`UC-131` → UI-48 → `?cited`). That is also where the ruling puts "going from a citation to the record".
   - This draft gives all six replies that give citations a successor, and so takes on 56 moves. A draft with `?ui-48` alone would take on 10.
   - Six, as drafted, or UI-48 alone?
2. **The title**: `A cited record and its sections` (candidate), or one of the others above.
3. **A record a proposal proposes.** `?cited` accepts a handle as SG-8 gives. A handle is not opened as an identifier is: the record keeper finds it in the proposal's file. Does a citation by handle take the record keeper to the record, as i4 wants? Or does i4 hold only for records with an identifier?
4. **A record that no longer stands.** Opening a superseded record shows it as superseded. Does i4 ask more, such as saying so in the citation, or citing the successor? No record or ruling settles it; `?cited` says nothing of it.
5. **A proposal's name.**
   - UI-51 names a proposal ("TRF-7: Define a quote" is written in SG-10's shape), and the record keeper opens it with `recs-db proposal`.
   - A proposal is not a record (`UL-73: Proposal` (Proposal context)), so `?cited` does not reach it, and UI-51 takes no successor.
   - Should a proposal's name take the record keeper to the proposal as well?
6. **Keyed lines of a UI record.**
   - UI-49 keys its lines 1 to 5, and "a reply that ends so cites this record, with the key of each line it gives".
   - The store holds no sections for UI-49: the edges of UI-50, UI-51 and UI-52 to it carry none, though their text says "at 1, 3 and 5".
   - Under `?cited`, a citation `UI-49 §5` would name a section the record does not carry. This ties to the rework.org item "The projection UI record has no keyed sections until UI records have sections (as UI-49)".

## Other faults found, not fixed

- UI-48's first example (carried into `?ui-48` word for word) writes the candidate rule as a citation, "`EX-8 §1: A loan is renewed at most a set number of times` (candidate)".
  - UI-48's own text says a rule no standing record holds is given "in its own words", as `SG-5: Candidate mark` gives.
  - Under `?cited`, that citation names a record the record keeper cannot open.
  - It could be fixed in `?ui-48` while it is superseded anyway. The fix is left to the record keeper.
- UI-46, UI-47, UI-49, UI-50 and UI-52 give a first citation of a record but cite only SG-9, not SG-6. SG-6 applies there by its first sentence, so this is not a contradiction, but those replies have no edge to SG-6.
- SG-9's title is its whole rule as a sentence. This is already in rework.org.
