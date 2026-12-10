# Notes: a citation takes the record keeper to the record and every section it carries

One proposal, `proposal.org`, with source record `?cited`. It holds:
- one new style guide record, `?cited`;
- one successor, `?ui-48`;
- 10 moved edges of 1 record.

Nothing is retired and no term is new.

This redraft follows rework.org, "On the draft for i4" (record keeper, 2026-12-10, agreeing with the foreman's recommendations). The first draft (35915472) gave six replies a successor and moved 56 edges.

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
* ?cited Where a citation takes the record keeper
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

The title is `Where a citation takes the record keeper`, as the record keeper agreed on 2026-12-10. The text is unchanged from the first draft.

## Which UI records cite it

Only `?ui-48` cites `?cited`, as the ruling of 2026-12-10 gives:
- ruling (a) put "going from a citation to the record" in UI-48;
- `BR-102` has `?cited` apply where its first sentence says, whatever cites it.

No UI record reaches `?cited` through SG-9, and none can. Edges run from each UI record to SG-9, and SG-9 has edges only to terms. An edge from SG-9 to `?cited` would close a chain, since `?cited` cites SG-9, which `BR-67: No chain of edges leads back to the record it starts from` forbids.

UI-46, UI-47, UI-49, UI-50 and UI-52 also give citations to the record keeper, with no edge to `?cited`. The foreman has logged this in rework.org; they take no successor here.

UI-57, UI-58 and UI-59 are recs-db's replies and cite `SG-10: A record name in a reply recs-db gives`. They are outside `?cited`'s first sentence.

## `?ui-48`

`?ui-48` succeeds UI-48. Two lines change, and the rest stays word for word.

The sentence on citations:
- Old: "Each citation in it is written as [[SG-9]] gives."
- New: "Each citation in it is written as [[SG-9]] gives, and takes the [[UL-6][record keeper]] to the [[UL-99][record]] and every [[UL-63][section]] it carries, as [[?cited]] gives."
- Edges: CITES `?cited` is added. UL-6, UL-63 and UL-99 were already used.

The first example's rule line now gives the candidate rule in its own words, as UI-48's own text and `SG-5: Candidate mark` give, and not as a citation:
- Old: "The rule: `EX-8 §1: A loan is renewed at most a set number of times` (candidate). I take it to apply to every renewal of one loan; I am unsure whether the library sets the number or it is fixed."
- New: "The rule: a loan is renewed at most a set number of times (candidate). I take it to apply to every renewal of one loan; I am unsure whether the library sets the number or it is fixed."

## Where the reply is on a surface that can link

This is not decided here. In a terminal, a citation takes the record keeper to the record only by what it names: they open the record by its identifier (`recs-db show`) and find each section by its key. That is what `?cited` asks.

Where the reply is shown on a surface that can link, the citation could itself be a link to the record and section. `review.md` proposed, for that case, "an IO record that the citation SG record cites" for the citation's machine-readable form. `?cited` says nothing of links. Whether a link is given, and where, is the record keeper's to decide.

## Moves

`BR-92: A proposal moves each edge of a standing record to a record it supersedes`, each as `ADR-134 §Decision: Move an edge to a superseded record's successor, in place` gives. Only UI-48 is superseded, so the moves are UC-131's ten edges to it, at 1a1, 1b1, 1c1, 2a1, 3a1, 3b1, 4a1, 6, 7 and 8, each to `?ui-48`.

A script compared the `* Move` blocks with `./recs-db --json cited-by UI-48`: 10 needed, 10 held, 0 missing, 0 extra. No proposal is open.

## Settled, and logged

- **A record a proposal proposes:** a citation of it by handle, as SG-8 gives, stays as drafted (record keeper, 2026-12-10).
- The foreman has logged these in rework.org, under "On the draft for i4":
  - a cited record that no longer stands;
  - a proposal's name in a reply (UI-51);
  - UI-49's keyed lines, for which the store holds no sections;
  - UI-46, UI-47, UI-49, UI-50 and UI-52, which give citations with no edge to SG-6 or to `?cited`.

## Other faults found, not fixed

- SG-9's title is its whole rule as a sentence. This is already in rework.org.
