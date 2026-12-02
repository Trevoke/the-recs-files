# The proposal node, numbered identifiers, bounded contexts and the migration (draft)

Draft, 2026-12-02, from `rework-material/drafts/service/proposal-node-design.md` at 60aa431 and the record keeper's decisions in `rework.org` ("Actors", the paragraph after "Retiring goes through a proposal", with the corrections of commits 5cc6d9d and f573dec; "Change, supersession, citation", the line on a use of a superseded term). Nothing here is a record change: nothing is proposed, nothing under `docs/` is edited. It was proposed and accepted into a throwaway store only, without its bounded context records, which the service does not yet take (see "Dry run"). The records were read through `recs-db` against the running service.

These are the records the service change will be built from. They are drawn in the dated form, before the renumbering; the migration they decide renumbers them with everything else. This change is agreed and accepted first; the draft `Supersede an accepted record` and `Retire an accepted record` (`rework-material/drafts/use-cases/supersede-and-retire/`) is redrafted after it, on its successors (record keeper, 2026-12-02).

## Reading guide

The 45 records of this change, in reading order. Each is in full under "The records, in full", with its edges.

The architectural decisions this change makes:
1. `ADR-20261202-00dr: Number each kind of record, and proposals, from a sequence of its own that the service draws` (successor of `ADR-20261026-77gd: Identify a record by the date it was drafted and four random characters`)
2. `ADR-20261202-09ta: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`
3. `ADR-20261202-0v53: Send each record change as its smallest unique representation`
4. `ADR-20261202-tce7: Each term and each bounded context is a record of its own` (successor of `ADR-20261015-dytn: Each term is a record of its own`)
5. `ADR-20261202-2ay3: Migrate the records once: renumber each record in place, and write a node for each past proposal at its own versions`

The architectural decisions re-issued, in the version's words or for an invalidated sentence:
6. `ADR-20261202-0hh9: Write each record change to the records database under a version of its own` (successor of `ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own`)
7. `ADR-20261202-3v8t: Take each record change's version from Relate's clock, through one clock node` (successor of `ADR-20261128-szsy: Take each record change's stamp from Relate's clock, through one clock node`)
8. `ADR-20261202-3yct: Pass each version between the service and its clients as a string, to the nanosecond` (successor of `ADR-20261128-4smt: Pass each stamp between the service and its clients as a string, to the nanosecond`)
9. `ADR-20261202-3j3g: Ship the recs files as skills` (successor of `ADR-20261128-6w7y: Instruct the record keeper's LLM agent through skills`)

The bounded contexts, a record kind of their own (BC):
10. `BC-20261202-rngh: Record management` (successor of `UL-20261015-kw4q: Record management`)
11. `BC-20261202-s3d6: Record reification` (successor of `UL-20261015-1phg: Record realization`)
12. `BC-20261202-rjt8: Proposal context`

The ubiquitous language, new:
13. `UL-20261202-6rs9: Accepted` (in the proposal context)
14. `UL-20261202-71v4: Abandoned` (in the proposal context)
15. `UL-20261202-vjda: Version` (in Record management)

The ubiquitous language re-issued, `Record change` for "version" and the two for their uses of it:
16. `UL-20261202-x1rd: Record change` (successor of `UL-20261128-s1m6`, in Record management)
17. `UL-20261202-za86: Proposal` (successor of `UL-20261128-2rd1`, text word for word; in the proposal context, pending Q16)
18. `UL-20261202-zd85: Agent` (successor of `UL-20261128-xstz`, text word for word; in Record management)

The business rules, new:
19. `BR-20261202-74at: A proposal retires only a standing record`
20. `BR-20261202-f4mf: A proposal is accepted or abandoned once`
21. `BR-20261202-fkdw: A record a revision removes from its proposal is abandoned`
22. `BR-20261202-g84g: A proposed record belongs to one proposal`
23. `BR-20261202-w20k: A proposal has a title`
24. `BR-20261202-g8p7: A proposal's records rest only on standing records and on one another`

The business rules re-issued:
25. `BR-20261202-73pr: A successor replaces only a standing record` (successor of `BR-20261128-bz1d`, one example added)
26. `BR-20261202-ar64: No citation joins a missing record or section` (successor of `BR-20261128-2j6n`, text word for word)
27. `BR-20261202-dewm: Only a proposed or an accepted record changes status` (successor of `BR-20261128-xzqx`, text word for word)
28. `BR-20261202-ew84: One status change per record per record change` (successor of `BR-20261128-wppm`, text word for word)
29. `BR-20261202-zjpd: Withdrawn records, abandoned records and plans hold no invalidated sentence` (successor of `BR-20261128-h8h7`, text word for word)
30. `BR-20261202-04tp: Defined words are not offered as candidates` (successor of `BR-20261128-45v1`, text word for word)
31. `BR-20261202-fmxy: New terms wait for the record keeper's agreement` (successor of `BR-20261128-a7j8`, text word for word)

The use cases, each the successor of the one of the same title:
32. `UC-20261202-gpn4: Change the standing records` (text word for word)
33. `UC-20261202-gwsw: Create a proposal` (text word for word but its Business rules field)
34. `UC-20261202-h0xd: Review a proposal`
35. `UC-20261202-htdx: Revise a proposal`
36. `UC-20261202-kcn4: Agree to a proposal`
37. `UC-20261202-n0rm: Abandon a proposal`
38. `UC-20261202-n46e: Validate a proposal against the standing records`
39. `UC-20261202-n4ej: Draft a record in its category's form` (text word for word but its Used by line)
40. `UC-20261202-n5w2: Find the sentences a proposal invalidates` (text word for word but its Used by line)

The UI records, each the successor of the one of the same title, but the fourth:
41. `UI-20261202-nw1z: The reply that shows a proposal`
42. `UI-20261202-nw6q: The reply that tells the record keeper a record no longer stands`
43. `UI-20261202-q1rx: The reply that tells the record keeper an invalidated sentence has no successor` (text word for word)
44. `UI-20261202-q8av: The reply that tells the record keeper the proposal is already accepted or abandoned` (successor of `UI-20261128-7qsn: The reply that tells the record keeper a record of the proposal is already accepted or abandoned`)
45. `UI-20261202-rce8: The reply that tells the record keeper why a write rule refused a change` (text word for word)
Count by kind: 9 ADR, 3 BC, 6 UL, 13 BR, 9 UC, 5 UI. 32 are successors, 13 are new. Of the 32, 13 change only their citations or uses, which point at records this change supersedes. The successor of `Record change` brought 5 records in by the cascade (see "How it was drafted", item 2).

Then, in this order: open; what the corrections of 2026-12-02 changed; what the later decisions of 2026-12-02 changed; the change; how it was drafted; the words it moves; the records, in full; invalidated sentences; checked and still true; found, not this change's; dry run; Q15, answered; Q16, framed; candidate words.

### Open

Blocking agreement, framed at the end ("Q16, framed"):
- Q16. Which bounded context holds each term written after `docs/` was last kept, so that no grouping of it exists to restore: `Proposal`, `Record change` and `Agent` in this change, and the standing `UL-20261128-x9mt: Abandoned`, `UL-20261128-yyb8: Invalidated sentence` and `UL-20261128-h0vf: Recs files`. Drafted under (b), my recommendation: each term in the bounded context of the term it superseded, `Proposal` in the proposal context; `Proposal`'s edge is marked "pending Q16".

Settled since the last draft (record keeper, 2026-12-02; `rework.org` commits 862f7da and 757c9e1):
- Q15 is answered (a): the migration writes each standing term's edge to its bounded context in place, from the grouping `docs/` held. `ADR-20261202-2ay3` names it as a departure ("Q15, answered").
- A word may mean one thing in each bounded context. "Version" is a record change's version in Record management, which `UL-20261202-vjda: Version` defines, and a software release in Record reification. `ADR-20261128-dwfj: Hold the write rules in the records service` ("at whatever version that teammate installed", "the rule its version holds") and `ADR-20261128-2r7w: Write the records service in Elixir` ("a library at version 0.0.6") use it in the Record reification sense, and stand. No record of this change uses that sense, so no Record reification `Version` is drafted.
- `Record change` says "written under one version": its successor, `UL-20261202-x1rd`, is in this change, with the cascade it brings.
- The migration's departures from `ADR-20261128-zvqv: Every change to an accepted record supersedes it`, `ADR-20261128-agq7: Keep the history of the records as the time each record was written and a node for each status change` and the clock decision stand as departures named in `ADR-20261202-2ay3`, with no successors ("Invalidated sentences", items 16-18).

Also open (one line each; the record keeper picks which to frame next):
- `BC-20261202-s3d6: Record reification` uses "reification" before the sweep from realization to reification (`rework.org`, "Improvements") supersedes `UL-20261015-rj8e: Realization` and the terms built on it.
- The service takes neither the BC kind nor the edge from a term to its bounded context (service card; "Dry run").
- The form of the proposal file and of the review file is an I/O format spoke (record keeper, 2026-12-02), drafted with the service card; it is not drafted here.
- The conversation about `UI-20261128-5qtt: The reply that shows a proposal` is still to have (`rework.org`, "to start with").
- No UI record presents `Agree to a proposal §5c2, §6, §7` or `Revise a proposal §4c` (the successors' keys). The use case changes first and the UI follows.
- A word for a proposal's identifier and title together, as `UL-20261028-wm45: Record name` is for a record; `UI-20261202-q8av` says "identifier and title of the proposal" until there is one.

To confirm at the reading (agreeing to the records as drafted confirms them):
- "A proposal cites only standing records or its own" and "an agreement stops on an obsolete citation, uses of terms included" are one rule, `BR-20261202-g8p7`, with an example at proposing, revising and agreeing.
- "An agreement returns what needs attention" is two steps, `Agree to a proposal §6, §7`, with `§6a` where nothing needs it, not a business rule.
- "First agreed wins" for retirements is a rule of its own, `BR-20261202-74at`, the twin of `A successor replaces only a standing record`, which gains an example for a retirement agreed before a successor.
- "Open" (a proposal with no status yet) is used as a plain word, in `rework.org`'s sense ("Two open proposals"), and is not a UL record; "stays proposed" at `Review a proposal §4c` and `Agree to a proposal §3c` becomes "stays open".
- The bounded context records take the form of a UL record: a title and a one-sentence definition, genus first.
- The edge from a term to its bounded context comes from no sentence of the term's text: it is written with the record, as its supersessions are.
- The fictitious identifiers in the examples of business rules and UI records (`BR-20261202-zz9q`, `BR-20261203-k7qd`, `ADR-20261203-m3vt`, `UI-20261203-r7tw`) keep the dated form: the migration maps only real records.

Held (not blocking agreement):
- The service: every record here describes the service after the change (the proposal node, sequences, handles, the BC kind and its edge, the smallest unique representation, the write rules of the design). No write rule realizes them yet.
- `UL-20261128-2rd1: Proposal`, `UL-20261128-s1m6: Record change`, `UL-20261128-yyb8: Invalidated sentence`, `UL-20261015-qzvs: Proposed`, `UL-20261015-5wrg: Successor` and the verbs revise, defer and agree: which move into the proposal context is settled word by word (`rework.org`); none moves here.
- `rework.org`'s paragraph holds lines the later answers overtook (listed in the design, "Elsewhere"), for the record keeper to tidy if they choose.

## What the corrections of 2026-12-02 changed

From the record keeper's reading of the first draft (commit 792bc43), recorded in `rework.org` at commits 5cc6d9d and f573dec:

1. **Bounded contexts are a record kind of their own, prefix BC, and a term is linked to its bounded context by an edge.** `ADR-20261202-tce7` supersedes `ADR-20261015-dytn` for it. `UL-20261015-kw4q: Record management` and `UL-20261015-1phg: Record realization` are superseded by `BC-20261202-rngh: Record management` and `BC-20261202-s3d6: Record reification` (renamed with realization to reification). `Proposal context` is `BC-20261202-rjt8`, not a UL record. The `context` field is gone; `Accepted`, `Abandoned` and `Version` each carry a BELONGS_TO edge (candidate name) to their bounded context. Linking the other standing terms is Q15.
2. **Q14 is answered (a): the record context is Record management.** Its frame is gone; no record context record is written.
3. **Supersede and Retire stay out**, redrafted after this change is accepted. The overlap item is gone.
4. **The fewest-tokens ADR is the constraint, not the file.** `ADR-20261202-0v53: Send each record change as its smallest unique representation` (title a candidate) decides that recs-db sends "the smallest unique representation" of a change, the record keeper's wording. The proposal file and the review file are features built under it, and leave the ADR; `ADR-20261202-00dr` no longer says the handles are in "a proposal's file".
5. **"Version", never "stamp".** `UL-20261202-vjda: Version` (definition a candidate) is new. "Stamp" is "version" in every record of this change; the successors of `qd7w`, `szsy` and `4smt` take titles in the version's words (candidates). Standing records outside the change that say "stamp" are under "Invalidated sentences".
6. **`ADR-20261202-3j3g: Ship the recs files as skills`** is about skills only. Its Context states, as a fact, that the record keeper works through an LLM agent of their own; its Decision is "We will ship what the recs files do as skills."
7. **A step says what an actor does, not how.** `Create a proposal §6` reads as it did, "The agent proposes the record, with a successor for each record that holds an invalidated sentence."; the proposal's title is held by `BR-20261202-w20k: A proposal has a title`, cited at its §6b1. The other successors were checked for the same fault: `Agree to a proposal §5c1` named what the refusal names; it is now "The recs files refuse the acceptance.", with §5c2, "The agent tells the record keeper each citation that refused it and what the records now say of the record it names.", and §5c3 for the revision; what is named is in `BR-20261202-g8p7 §4, §5, §6`. No other step said how.

## What the later decisions of 2026-12-02 changed

Recorded in `rework.org` at commits 862f7da and 757c9e1:

1. **Q15 (a).** `ADR-20261202-2ay3 §Decision` now ends "and links each standing term in place to the bounded context that projection grouped it under"; its Context says the records database kept no grouping, and its Consequences name the departure: the migration changes accepted records without superseding them "when it renumbers them and when it links each term to its bounded context". It cites `ADR-20261202-tce7 §Decision, §Consequences`.
2. **"Version" in each bounded context.** `Version` stays in Record management; the dwfj and 2r7w item is closed (Open, "Settled").
3. **`Record change` joins the change.** `UL-20261202-x1rd: Record change` reads "Proposing, revising, accepting, abandoning, superseding or retiring a record, written under one version." The cascade it brings: `UL-20261128-2rd1: Proposal`, `UL-20261128-xstz: Agent` and `BR-20261128-h8h7: Withdrawn records, abandoned records and plans hold no invalidated sentence` use it; `BR-20261128-45v1: Defined words are not offered as candidates` and `BR-20261128-a7j8: New terms wait for the record keeper's agreement` use `Agent`. Five records, each re-issued word for word with its uses repointed; every other record that uses or cites one of them is already in the change, and is repointed. The three new term successors carry an edge to their bounded context, as `ADR-20261202-tce7` decides for every term; where each goes is Q16.
4. **The departures are settled** (items 16-18 of "Invalidated sentences").
5. **The I/O format spoke** for the proposal file and the review file is in Open, drafted with the service card.

## The change

| Record | Kind | Supersedes |
|---|---|---|
| `ADR-20261202-00dr: Number each kind of record, and proposals, from a sequence of its own that the service draws` | ADR | `ADR-20261026-77gd` |
| `ADR-20261202-09ta: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` | ADR | |
| `ADR-20261202-0hh9: Write each record change to the records database under a version of its own` | ADR | `ADR-20261128-qd7w` |
| `ADR-20261202-0v53: Send each record change as its smallest unique representation` | ADR | |
| `ADR-20261202-2ay3: Migrate the records once: renumber each record in place, and write a node for each past proposal at its own versions` | ADR | |
| `ADR-20261202-3j3g: Ship the recs files as skills` | ADR | `ADR-20261128-6w7y` |
| `ADR-20261202-3v8t: Take each record change's version from Relate's clock, through one clock node` | ADR | `ADR-20261128-szsy` |
| `ADR-20261202-3yct: Pass each version between the service and its clients as a string, to the nanosecond` | ADR | `ADR-20261128-4smt` |
| `ADR-20261202-tce7: Each term and each bounded context is a record of its own` | ADR | `ADR-20261015-dytn` |
| `BC-20261202-rngh: Record management` | BC | `UL-20261015-kw4q` |
| `BC-20261202-s3d6: Record reification` | BC | `UL-20261015-1phg` |
| `BC-20261202-rjt8: Proposal context` | BC | |
| `UL-20261202-6rs9: Accepted` | UL | |
| `UL-20261202-71v4: Abandoned` | UL | |
| `UL-20261202-vjda: Version` | UL | |
| `UL-20261202-x1rd: Record change` | UL | `UL-20261128-s1m6` |
| `UL-20261202-za86: Proposal` | UL | `UL-20261128-2rd1` |
| `UL-20261202-zd85: Agent` | UL | `UL-20261128-xstz` |
| `BR-20261202-73pr: A successor replaces only a standing record` | BR | `BR-20261128-bz1d` |
| `BR-20261202-74at: A proposal retires only a standing record` | BR | |
| `BR-20261202-ar64: No citation joins a missing record or section` | BR | `BR-20261128-2j6n` |
| `BR-20261202-dewm: Only a proposed or an accepted record changes status` | BR | `BR-20261128-xzqx` |
| `BR-20261202-ew84: One status change per record per record change` | BR | `BR-20261128-wppm` |
| `BR-20261202-zjpd: Withdrawn records, abandoned records and plans hold no invalidated sentence` | BR | `BR-20261128-h8h7` |
| `BR-20261202-04tp: Defined words are not offered as candidates` | BR | `BR-20261128-45v1` |
| `BR-20261202-fmxy: New terms wait for the record keeper's agreement` | BR | `BR-20261128-a7j8` |
| `BR-20261202-f4mf: A proposal is accepted or abandoned once` | BR | |
| `BR-20261202-fkdw: A record a revision removes from its proposal is abandoned` | BR | |
| `BR-20261202-g84g: A proposed record belongs to one proposal` | BR | |
| `BR-20261202-w20k: A proposal has a title` | BR | |
| `BR-20261202-g8p7: A proposal's records rest only on standing records and on one another` | BR | |
| `UC-20261202-gpn4: Change the standing records` | UC | `UC-20261128-r2ff` |
| `UC-20261202-gwsw: Create a proposal` | UC | `UC-20261128-gbqx` |
| `UC-20261202-h0xd: Review a proposal` | UC | `UC-20261128-d79g` |
| `UC-20261202-htdx: Revise a proposal` | UC | `UC-20261128-pswg` |
| `UC-20261202-kcn4: Agree to a proposal` | UC | `UC-20261128-4wsa` |
| `UC-20261202-n0rm: Abandon a proposal` | UC | `UC-20261128-va65` |
| `UC-20261202-n46e: Validate a proposal against the standing records` | UC | `UC-20261128-e9d1` |
| `UC-20261202-n4ej: Draft a record in its category's form` | UC | `UC-20261128-ezb8` |
| `UC-20261202-n5w2: Find the sentences a proposal invalidates` | UC | `UC-20261128-6gta` |
| `UI-20261202-nw1z: The reply that shows a proposal` | UI | `UI-20261128-5qtt` |
| `UI-20261202-nw6q: The reply that tells the record keeper a record no longer stands` | UI | `UI-20261128-63jj` |
| `UI-20261202-q1rx: The reply that tells the record keeper an invalidated sentence has no successor` | UI | `UI-20261128-6q7r` |
| `UI-20261202-q8av: The reply that tells the record keeper the proposal is already accepted or abandoned` | UI | `UI-20261128-7qsn` |
| `UI-20261202-rce8: The reply that tells the record keeper why a write rule refused a change` | UI | `UI-20261128-ekje` |

Identifiers were drawn with the command `recs-writing-records` gives and checked against the records database, `docs/`, `rework-material/`, `rework.org`, `evals/` and `skills/`: none is used. Two drawn for the first draft are no longer used (`UL-20261202-43mc`, `UL-20261202-6ajb`); they were never written to the records.

Rests on the accepted records: changes 1 and 2, the retirement of EARS, `UL-20261128-x9mt: Abandoned`, `UL-20261128-yyb8: Invalidated sentence` and the 28 of `Change the standing records`. In particular `ADR-20261128-zvqv: Every change to an accepted record supersedes it`: a citation the sweep repoints, held in an accepted record, is replaced by a successor of that record. With `rework.org`'s line of 2026-12-02 (a use of a superseded term is stale, as a citation of a superseded record is), that is why 13 records are here only for their citations or uses.

## How it was drafted

1. **From the design's checklist and the corrections, settled against the decisions.** The design's five candidate ADRs are five records here, the migration one of its own: the design's reason for writing it ("what stops the in-place edit from reading as a precedent") is a decision with its own Context and cost. The bounded contexts take the decision that supersedes `dytn`.
2. **The cascade.** A successor's citing records need successors (above). Starting from the records the decisions invalidate (`77gd`, `qd7w`, `6w7y`, `dytn`, `kw4q`, `1phg`, the five user goals' preconditions, `Abandon a proposal`, `Validate a proposal against the standing records`, `Create a proposal`, `UI-20261128-5qtt`, `UI-20261128-7qsn`), `cited-by` was followed until it found nothing outside the change:
   - `qd7w` ← `ADR-20261128-szsy` ← `ADR-20261128-4smt` (nothing cites `4smt`).
   - the use cases ← `Change the standing records`, `Draft a record in its category's form`, `Find the sentences a proposal invalidates` (Used by, CALLS) and all five UI records.
   - `UI-20261128-ekje` and `UI-20261128-63jj` ← `BR-20261128-bz1d`, `2j6n`, `xzqx`, `wppm` ← the use cases (already in).
   - `dytn`, `kw4q` and `1phg`: nothing cites or uses them.
   - `UL-20261128-s1m6: Record change` ← `UL-20261128-2rd1: Proposal`, `UL-20261128-xstz: Agent`, `BR-20261128-h8h7` (uses); `Agent` ← `BR-20261128-45v1`, `BR-20261128-a7j8` (uses); `Proposal` and `Agent` are used by 46 and 49 records, every one of them already in the change. The cascade added 5 records; afterwards `uses` of `s1m6`, `2rd1` and `xstz` reads nothing standing outside the change (dry run).
   - `BR-20261128-5hxk` and `qmrt` cite and use nothing superseded here, and stay.
3. **Word for word except what changes.** Each successor was built from the record as the store holds it (identical to `change-the-standing-records.json` for the 28; read with `recs-db --json show` for `qd7w`, `szsy`, `4smt`, `dytn`, `kw4q`, `1phg`), by named substitutions only, then "stamp" made "version" across the change. The builder refuses to write the file if a substitution misses, or if any record of the change still names, in its text, fields or edges, a record the change supersedes. "What differs" under each record says what changed.
4. **Step keys kept.** No successor renumbers a step or an extension, so every citation of a section repoints to the same key. New parts take new keys (`Agree to a proposal §6, §7, §5c, §5c1-§5c3, §6a`; `Revise a proposal §4c`).
5. **Where each decision lands.**

   | Decision (design "Decided", `rework.org`) | Record |
   |---|---|
   | 1, 2 the node; agreement whole, under one version | `ADR-20261202-09ta`; `Agree to a proposal` success guarantee |
   | 3 a retirement takes effect only at agreement | `ADR-20261202-09ta §Consequences` |
   | 4 only a standing record is superseded or retired | `A successor replaces only a standing record`; `BR-20261202-74at` |
   | 5 one status change per record per change | `BR-20261202-ew84` (re-issued) |
   | 8 a sequence per kind, TRF for proposals | `ADR-20261202-00dr` |
   | 9 a proposal has a title | `BR-20261202-w20k`, cited at `Create a proposal §6b1` |
   | 10 a proposal is talked about by name | `ADR-20261202-0hh9 §Consequences` |
   | 11 the proposal context; bounded contexts as BC records, linked by an edge | `ADR-20261202-tce7`; `BC-20261202-rjt8`, `rngh`, `s3d6`; `UL-20261202-6rs9`, `71v4` |
   | 12 a proposal's own Accepted and Abandoned | `BR-20261202-f4mf`; `Abandon a proposal`; `UI-20261202-q8av` |
   | 13 proposals are independent | `BR-20261202-g84g`; `BR-20261202-g8p7` |
   | 14 first agreed wins | `BR-20261202-74at §2`; `A successor replaces only a standing record §5` |
   | 15 a removed record is Abandoned | `BR-20261202-fkdw`; `Revise a proposal §4c` |
   | 16, 17 revisions keep no wording; proposals read only as they are now | `ADR-20261202-09ta §Consequences` |
   | 18 fewest tokens: the smallest unique representation | `ADR-20261202-0v53` |
   | 19 the review file (a feature under 18) | `UI-20261202-nw1z` |
   | 20 the migration | `ADR-20261202-2ay3` |
   | Q13: an agreement stops on an obsolete citation, uses included, naming what the records now say | `BR-20261202-g8p7 §4, §5, §6`; `Agree to a proposal §5c` |
   | Q13: an agreement returns what needs attention | `Agree to a proposal §6, §7, §6a` |
   | A use of a superseded term is stale | the cascade, item 2 |
   | The word is "version" | `UL-20261202-vjda`; `UL-20261202-x1rd`; every record of the change |
   | Q15 (a): the migration links the standing terms | `ADR-20261202-2ay3 §Decision, §Consequences` |
   | The skills ADR is about skills | `ADR-20261202-3j3g` |

6. **Matched to the accepted records.** ADRs: Context gives the forces and the options as facts, Decision is one "We will…", Consequences say what follows and which costs are accepted (knowledge base, `published-adrs-*`, `adr-guidance-*`); the ADRs cite by edge and describe in prose, as `ADR-20261128-6w7y` does. Business rules: a `Rule:` line, then "The one where…" examples in Given/When/Then, the actors Ola and Mara, titles in quotes; a refusal example cites the UI record that holds what the person sees, where one exists. UL and BC: genus then difference, one sentence. Use cases: the fields, keys, endings and step subjects of the 28.

## The words this change moves

Each word whose meaning this change alters, and the verdict on every hit (the hits are in "Invalidated sentences" and "Checked and still true"):

- **Identifier** (`UL-20261026-3m08`): its form changes from date and characters to a number. The definition ("its category's prefix, then what is unique to it in that category") still holds. Rule: a sentence is false where it says an identifier carries a date, random characters, or is drawn by a command the agent runs; it stands where it says only that an identifier is unique, or has a prefix. Hits: `77gd` (superseded here), `6w7y §Consequences` (item 3), `zvqv §Consequences` "takes a new identifier" (stands), `dwfj §Context` "an identifier has its category's form and is unique" (stands).
- **Bounded context**: from a UL record to a record of its own kind. Rule: a sentence is false where it says a bounded context is a ubiquitous language record, or that a term's bounded context is read from the projection; it stands where it says only that a term is defined within one. Hits: `dytn §Decision` (item 4), `kw4q`, `1phg` (item 5), `UL-20261015-jvrn: Term` ("defines within one bounded context", stands).
- **Accepted, Abandoned**: in Record management they keep their meaning; the proposal context gains its own. Rule: a sentence that says Accepted or Abandoned of a proposal is now about the proposal context's word; one that says it of a record stands. Hits: `Abandon a proposal` (item 9), `UI-20261128-7qsn` (item 14), `xzqx`, `wppm`, `h8h7`, `s1m6`, `x9mt` (stand: about records).
- **Proposed**: said of a proposal at `Review a proposal §4c` and `Agree to a proposal §3c` ("the proposal stays proposed"), and in five preconditions ("Every record of the proposal is proposed", which a proposal that retires an accepted record breaks). Items 6, 7, 8.
- **Retire**: retiring now waits for an agreement. Rule: a sentence is false where it says a retirement is written at once, or names only what a proposal supersedes where a retirement is in the same position. Hits: items 6, 7, 10, 11; `xzqx §3` "When Ola retires it / Then its status moves to Retired" (stands: retiring is the user goal, which ends Retired).
- **Stamp → version**: a rename with the meaning kept. Every hit is replaced: in the records of this change, and in `qd7w`, `szsy`, `4smt`, `63jj` and `7qsn` (superseded here); `s1m6` is replaced (item 19); `agq7 §Context` "stamps no node with the commit" is the verb "to mark", and stands.
- **Record change**: unchanged in meaning; a proposal is made, revised, agreed to or abandoned in record changes.

## The records, in full

Each record as `proposal-node.json` holds it, with its edges. A successor's note says what differs from the record it supersedes; everything else is word for word.

### `ADR-20261202-00dr: Number each kind of record, and proposals, from a sequence of its own that the service draws` (ADR)

Supersedes: ADR-20261026-77gd

```
** Context
The identifier of the record this one replaces, a category's prefix, the
date a record was drafted and four random characters, answered records
drafted apart: two branches drafting at once took the same next number,
which only someone who sees every record of a category can know. Records are
now written only through the service, the one writer, which applies each
record change in turn. A proposal is now a node of its own, and needs an
identifier. Record keepers talk about records and proposals, and type their
identifiers, as people talk about a pull request by its number; a dated
identifier runs to sixteen characters or more.

An identifier could stay dated and random, a proposal taking the same form;
one sequence could number every record and proposal together; or each
category, and the proposals, could have a sequence of its own, from which
the service draws the next number.
** Decision
We will identify each record by its category's prefix and the next number of
that category's own sequence, and each proposal by the prefix TRF and the
next number of the proposals' sequence, the service drawing each number when
it writes the record or the proposal, and never drawing it again.
** Consequences
An identifier is short to say and to type: UC-1, BR-12, TRF-13. Only the
service knows the next number, so a draft cannot know its records' numbers:
it names each new record by a handle of its own, which the service replaces,
in the records' text and edges, with the number it draws. A successor of
another category takes its own category's next number. A projection in
identifier order lists its records in the order they were proposed.

A refused change draws no number, and an abandoned record keeps its number,
so a sequence has a gap for each abandoned record. The identifier no longer
says when a record was drafted; its version does. A copy of the store carries
its sequences on, so two copies written apart draw the same numbers, as they
already carry one clock on, which we accept. The identifier keeps Nygard's
sequential numbering, and his rule that an identity is never reused.
```

Edges: (Context) uses UL-20261026-3m08; (Context) uses UL-20261015-3avc; (Context) uses UL-20261015-0twc; (Context) uses UL-20261202-za86; (Context) uses UL-20261202-x1rd; (Context) uses UL-20261015-5dhq; (Context) cites ADR-20261128-dpfk §Decision; (Context) cites ADR-20261202-09ta §Decision; (Decision) uses UL-20261026-3m08; (Decision) uses UL-20261015-3avc; (Decision) uses UL-20261015-0twc; (Decision) uses UL-20261202-za86; (Consequences) uses UL-20261026-3m08; (Consequences) uses UL-20261202-za86; (Consequences) uses UL-20261015-0twc; (Consequences) uses UL-20261015-5wrg; (Consequences) uses UL-20261015-3avc; (Consequences) uses UL-20261015-xjgm; (Consequences) uses UL-20261202-x1rd; (Consequences) uses UL-20261128-x9mt; (Consequences) cites ADR-20261202-0v53 §Decision; (Consequences) cites ADR-20261202-3v8t §Consequences; (Consequences) uses UL-20261202-vjda

### `ADR-20261202-09ta: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` (ADR)

```
** Context
A proposal is one or more record changes submitted together for the record
keeper's agreement, and agreeing to it accepts it whole. The records
database held nothing that grouped the records of one proposal but the version
they were proposed at, and an acceptance or an abandonment named any set of
records, so it could take part of one proposal, or parts of two. A
retirement proposes no new record, and was written at once, so it could not
wait for the record keeper's agreement. The record keepers are a team, and
two of them can have proposals open at once.

A retirement could wait as a pending status change on the record it retires;
as a record of its own that, once accepted, retires the record it names; or
a proposal could be a node of its own, with an edge to each record it
proposes and an edge, carrying the reason, to each accepted record it would
retire.
** Decision
We will hold each proposal as a node, with an edge to each record it
proposes and an edge, carrying the reason, to each accepted record it would
retire, and agree to it or abandon it whole, under one version.
** Consequences
At an agreement's version the proposal is Accepted, every record it proposes
is accepted, every record those supersede is superseded, and every record it
retires is retired. Abandoning a proposal marks it Abandoned and every
record it proposes abandoned, and leaves each record it would retire
standing. A retirement takes effect only when its proposal is agreed to;
until then the record stands, and no read of the standing records changes. A
proposal's Accepted and Abandoned are its own, in the proposal context,
beside a record's.

Proposals are independent: each proposed record belongs to one proposal, and
a proposal's records cite and use only standing records and one another, so
abandoning or revising one proposal never touches a record another needs. A
change that needs another proposal's proposed record is a proposal that
holds that record itself. Two open proposals may act on one accepted record;
the first agreed to wins, and the other is refused at its agreement. A
revision replaces a proposed record whole and keeps no earlier wording, and
a record it removes from the proposal is abandoned.

An Accepted or Abandoned proposal keeps its edges and its reasons, so which
proposal accepted a record, and when, stays readable. Proposals are read
only as they are now: a read of proposals as of an earlier point is refused,
since a revision has replaced their wording and no decision rests on them.
Each proposal is one more node, and each of its moves one more write rule,
which we accept.
```

Edges: (Context) uses UL-20261202-za86; (Context) uses UL-20261202-x1rd; (Context) uses UL-20261015-5dhq; (Context) uses UL-20261015-0twc; (Context) uses UL-20261015-t5vd; (Context) uses UL-20261015-x3nr; (Context) cites ADR-20261128-agq7 §Decision; (Decision) uses UL-20261202-za86; (Decision) uses UL-20261015-0twc; (Decision) uses UL-20261015-x3nr; (Consequences) uses UL-20261202-za86; (Consequences) uses UL-20261202-6rs9; (Consequences) uses UL-20261202-71v4; (Consequences) uses UL-20261015-x3nr; (Consequences) uses UL-20261128-x9mt; (Consequences) uses UL-20261015-sc9n; (Consequences) uses UL-20261015-t5vd; (Consequences) uses UL-20261015-b7wy; (Consequences) uses UL-20261015-qzvs; (Consequences) uses BC-20261202-rjt8; (Consequences) uses UL-20261015-aycy; (Consequences) cites ADR-20261202-0hh9 §Decision; (Consequences) cites ADR-20261128-agq7 §Consequences; (Context) uses UL-20261202-vjda; (Decision) uses UL-20261202-vjda; (Consequences) uses UL-20261202-vjda

### `ADR-20261202-0hh9: Write each record change to the records database under a version of its own` (ADR)

Supersedes: ADR-20261128-qd7w

What differs: Title in the version's words (candidate). Context: its first sentence no longer says "The record this one replaces" (it now replaces `ADR-20261128-qd7w`, not the commit record), and "falsifies" is "invalidates". Decision and Consequences: "stamp" is "version" throughout; "A stamp is the version of the records, and the point of the records is a stamp." reads "The version of the latest change is the version of the records, and the point of the records a read names is a version."; "No change node and no second numbering is kept, so a change carries nothing of its own beyond its stamp: who sent it, and why, is recorded nowhere, which we accept." is replaced by the first paragraph's last sentence and the second paragraph. Edges: USES `UL-20261128-s1m6` and `UL-20261128-yyb8` in place of the superseded `UL-20261015-4pyj` and `UL-20261015-wsw6`, and Version; CITES the identifier ADR and the proposal-node ADR from Consequences.

```
** Context
Each record change was once written as one commit that held nothing else, so
every change to the truth had a single point in time, found in the history
by its commit. The records are now in the records database, which no git
history shows, and the service applies each record change, however many
records it writes, as one transaction. A record change writes one or more
records and the status changes it makes, often with successors to the
records that hold the sentences it invalidates. Each record carries the time
it was written, and each status change the time it was made. Relate pins one
instant for each statement, so two statements of one transaction read two
instants.

Each record and status change could carry the instant its own statement
read, so that one change carries several times and nothing groups them; a
change node could be written with each change, numbered and linked to all it
wrote; or every record and status change of one change could carry one time,
the same for all of them.
** Decision
We will write each record change under one version of its own, carried as the
time of every record it writes and of every status change it makes.
** Consequences
No two record changes share a version, and the versions order the changes, so
each change needs a version no earlier change has. A change is everything
recorded at its version, and is found by it; the records before it are those
recorded before its version, and after it, those recorded at it or before. The
version of the latest change is the version of the records, and the point of
the records a read names is a version. No change node is kept, so a change
carries nothing of its own beyond its version, and who sent it is recorded
nowhere, which we accept.

Records and proposals are numbered beside the versions, each from a sequence
of its own. People name a change by the proposal it made, revised, agreed to
or abandoned, as they name a pull request, and a proposal's title and its
reasons for retiring are what the records say of why.
```

Edges: (Context) uses UL-20261015-0twc; (Context) uses UL-20261202-x1rd; (Context) uses UL-20261015-5wrg; (Context) uses UL-20261128-yyb8; (Context) cites ADR-20261128-0x9q §Consequences; (Context) cites ADR-20261128-agq7 §Decision; (Context) cites ADR-20261128-dpfk §Decision; (Context) cites ADR-20261128-zvqv §Consequences; (Decision) uses UL-20261015-0twc; (Decision) uses UL-20261202-x1rd; (Consequences) uses UL-20261015-0twc; (Consequences) uses UL-20261202-x1rd; (Consequences) uses UL-20261202-za86; (Consequences) uses UL-20261015-t5vd; (Consequences) cites ADR-20261202-00dr §Decision; (Consequences) cites ADR-20261202-09ta §Decision; (Decision) uses UL-20261202-vjda; (Consequences) uses UL-20261202-vjda

### `ADR-20261202-0v53: Send each record change as its smallest unique representation` (ADR)

```
** Context
The record keeper works through an LLM agent, which holds only what fits its
context window, and every word it reads or writes takes the model's time. A
proposal's text runs long: the 28 records of one accepted proposal ran to
2,769 lines as sent to the service. A record change that carries a
proposal's whole text passes it through the agent's context window each time
it is sent, and a revision that resends the whole proposal passes it through
once more, though it changes one record. recs-db runs where the agent runs,
and sends the service every record change.

recs-db could send each record change with the whole text of the proposal it
acts on, the service working out what changed; or it could send the smallest
representation that tells that change apart from every other: for a
revision, the records replaced or added, each retirement added or reworded,
and each record or retirement removed, named; for a retirement, the record's
identifier and the reason; for an agreement or an abandonment, the
proposal's identifier.
** Decision
We will have recs-db send each record change to the service as the smallest
unique representation of that change.
** Consequences
No record change sends what the service already holds: a revision sends only
what it changes, the retirement of one record is its identifier and its
reason, and an agreement or an abandonment is the proposal's identifier.
What need pass through the agent is identifiers, titles, versions and
refusals, so a proposal's text need not pass through it once it is drafted.
Each feature of recs-db and the skills is built under this constraint, how a
proposal reaches recs-db and how the record keeper reads a proposal at
review among them.

The service tells each representation from every other, and refuses one it
cannot read as a whole change, so each kind of record change has a
representation of its own to keep, a cost we accept. The agent still reads
the records it needs to find what a proposal invalidates, which no
representation spares it. This decision rests on the record keeper working
through an LLM agent; without one, there would be no tokens to save.
```

Edges: (Context) uses UL-20261015-5dhq; (Context) uses UL-20261202-zd85; (Context) uses UL-20261202-za86; (Context) uses UL-20261015-0twc; (Context) uses UL-20261202-x1rd; (Context) uses UL-20261015-t5vd; (Context) uses UL-20261026-3m08; (Context) cites ADR-20261202-3j3g §Consequences; (Context) cites ADR-20261202-09ta §Decision; (Decision) uses UL-20261202-x1rd; (Consequences) uses UL-20261202-x1rd; (Consequences) uses UL-20261202-za86; (Consequences) uses UL-20261202-zd85; (Consequences) uses UL-20261026-3m08; (Consequences) uses UL-20261015-t5vd; (Consequences) uses UL-20261015-5dhq; (Consequences) uses UL-20261128-yyb8; (Consequences) uses UL-20261128-h0vf; (Consequences) uses UL-20261202-vjda

### `ADR-20261202-2ay3: Migrate the records once: renumber each record in place, and write a node for each past proposal at its own versions` (ADR)

```
** Context
Measured on 2026-12-01, the records database held 121 records, each
identified by the date it was drafted and four random characters, and no
proposal node. Each of 82 groups of records proposed at one version had been
accepted whole at one later version, and one record had been retired directly,
its reason on its status change. Old identifiers stood in the text of 36
records, in 54 parts of 24 records and in the fields of 3; edges join nodes,
and carry none. No term was linked to its bounded context: the projection
the records were kept in before grouped the terms under their bounded
contexts, and the records database kept no grouping. Every change to an
accepted record supersedes it, and every version comes through the clock node.

The dated identifiers could be kept beside the new ones, each record keeping
the identifier it was written with; every record could be superseded by a
successor carrying its new identifier, which doubles the store; or one
migration could renumber every record where it stands and write each past
proposal as a node at the versions it was made and agreed to at.
** Decision
We will run one migration that writes a proposal node for each past
proposal, and one for the direct retirement, at their original versions and
outside the clock node, renumbers every record in place, replacing each old
identifier in the records' text and fields with its new one, and links each
standing term in place to the bounded context that projection grouped it
under.
** Consequences
The migration departs from two decisions, once. It changes accepted records
without superseding them, when it renumbers them and when it links each term
to its bounded context; and it writes versions that do not come through the
clock node. After it, every change to an accepted record supersedes it and
every version comes through the clock node, as before, and the migration is no
precedent for either.

Proposals are numbered TRF-1 onwards in the order of their versions, and
records within each category in the order of their old identifiers, so each
projection keeps its order; superseded and retired records are numbered too.
No status change of a record is written, and the clock node stays where it
was. Read as of a point before the migration, a record shows its new
identifier and its repointed text; its old identifier stays findable, and
its text as it held the old identifiers is not kept, which we accept. The
pairs of old and new identifiers are written to a file, so that a sweep
outside the records reads them without the service. Citations of old
identifiers outside the records are left to sweeps, at the record keeper's
direction.
```

Edges: (Context) uses UL-20261015-0twc; (Context) uses UL-20261026-3m08; (Context) uses UL-20261202-za86; (Context) uses UL-20261015-t5vd; (Context) uses UL-20261015-x3nr; (Context) uses UL-20261015-5wrg; (Context) cites ADR-20261128-zvqv §Decision; (Context) cites ADR-20261202-3v8t §Decision; (Context) cites ADR-20261202-00dr §Decision; (Context) cites ADR-20261202-09ta §Decision; (Decision) uses UL-20261202-za86; (Decision) uses UL-20261015-0twc; (Decision) uses UL-20261026-3m08; (Decision) uses UL-20261015-t5vd; (Consequences) uses UL-20261015-0twc; (Consequences) uses UL-20261015-x3nr; (Consequences) uses UL-20261026-3m08; (Consequences) uses UL-20261202-za86; (Consequences) uses UL-20261015-3avc; (Consequences) uses UL-20261015-xjgm; (Consequences) uses UL-20261015-sc9n; (Consequences) uses UL-20261015-t5vd; (Consequences) uses UL-20261015-aycy; (Consequences) uses UL-20261015-hw61; (Consequences) uses UL-20261015-5dhq; (Consequences) cites ADR-20261128-zvqv §Decision; (Consequences) cites ADR-20261202-3v8t §Decision; (Consequences) cites ADR-20261128-agq7 §Consequences; (Context) uses UL-20261015-jvrn; (Decision) uses UL-20261015-jvrn; (Context) uses UL-20261015-xjgm; (Decision) cites ADR-20261202-tce7 §Decision, §Consequences; (Consequences) uses UL-20261015-jvrn; (Context) uses UL-20261202-vjda; (Decision) uses UL-20261202-vjda; (Consequences) uses UL-20261202-vjda

### `ADR-20261202-3j3g: Ship the recs files as skills` (ADR)

Supersedes: ADR-20261128-6w7y

What differs: Title "Ship the recs files as skills" (candidate, agreed). Context: its first paragraph word for word; the second states as a fact that the record keeper works through an LLM agent of their own, and the third names the options for shipping what the recs files do (guidance by hand, a program, skills). Decision: "We will ship what the recs files do as skills." Consequences word for word but "the decision that a command draw each identifier the second", which reads "the decision that the service draw each identifier's number the second". Edges: the Decision's USES of Agent and Record keeper dropped; CITES the identifier ADR in place of `77gd` and `Create a proposal`'s successor in place of `gbqx`.

```
** Context
The record keeper directs record changes in their own words and agrees to
each before it stands, and may reword a draft, ask a question back, or
decline. A record change needs judgement over prose: placing a record in its
category by the placement tests, drafting it in its category's form, and
finding every sentence it invalidates across the records. The write rules,
held in the service, check a record change's form, not that judgement.

The record keeper works through an LLM agent of their own, in the harness
and on the model they run it with, beside instructions of their own: it
reads and writes prose, follows instructions written as prose, runs
recs-db's commands, and holds only what fits its context window, and what it
does with one instruction varies from run to run.

What the recs files do could ship as written guidance the record keeper
reads and applies by hand, every placement, draft and search for invalidated
sentences then theirs; as a program that sends a language model prompts
fixed in its code, one step after another, which asks the record keeper what
its steps ask, in their order, has no step for a reply its steps did not
foresee, and changes only with a change to the program; or as skills,
instructions in prose that the agent loads when the work needs them.
** Decision
We will ship what the recs files do as skills.
** Consequences
The record keeper directs and agrees in conversation, in their own words,
and the agent places, drafts and finds the invalidated sentences that the
record keeper reads before agreeing. The use cases name the record keeper as
their primary actor, the agent for the work the skills instruct, and the
recs files for what the write rules enforce and the reads they answer. We
choose none of the harness, the model or the record keeper's own
instructions, and what the agent does changes with each of them and with the
skills' text, and is shown only by running it. The skills recommend, and
only the write rules bind: the agent sends record changes, and asks for the
records, through recs-db's commands, and the write rules refuse what it
sends that breaks them, whatever it read. The skills recommend against a
record change the record keeper has not asked for, and cannot prevent one; a
record change the agent sends is the record keeper's. A misplaced record, or
an invalidated sentence the agent missed, breaks no write rule, and only the
record keeper, reading the change, can catch it, a risk we accept.

A project's records can outgrow the agent's context window, so the skills
have it read them in bounded reads, the ubiquitous language in two tiers
among them. Each category's template ships in a skill's =assets/= and its
examples in that skill's =references/=, loaded when needed. A word it coins
or drifts to is one no one agreed to, and characters it is asked to draw at
random repeat; the decision that it speak in the ubiquitous language answers
the first, and the decision that the service draw each identifier's number
the second. Each record change made through the skills takes a harness that
runs an LLM agent, and the model's time, which we accept.
```

Edges: (Context) uses UL-20261015-5dhq; (Context) uses UL-20261202-x1rd; (Context) uses UL-20261015-0twc; (Context) uses UL-20261015-3avc; (Context) uses UL-20261015-es61; (Context) uses UL-20261128-yyb8; (Context) uses UL-20261202-zd85; (Context) cites UC-20261202-gwsw §2, §4, §5; (Context) cites ADR-20261128-dwfj §Decision; (Consequences) uses UL-20261015-5dhq; (Consequences) uses UL-20261202-zd85; (Consequences) uses UL-20261202-x1rd; (Consequences) uses UL-20261128-yyb8; (Consequences) uses UL-20261015-0twc; (Consequences) uses UL-20261026-3m08; (Consequences) cites ADR-20261128-dwfj §Consequences; (Consequences) cites ADR-20261128-jkhk §Consequences; (Consequences) cites ADR-20261015-q54w §Decision; (Consequences) cites ADR-20261202-00dr §Decision; (Consequences) uses UL-20261015-3avc; (Consequences) uses UL-20261128-h0vf; (Decision) uses UL-20261128-h0vf

### `ADR-20261202-3v8t: Take each record change's version from Relate's clock, through one clock node` (ADR)

Supersedes: ADR-20261128-szsy

What differs: Title in the version's words (candidate); "stamp" is "version" throughout, nothing else changed. Edges: CITES the successor of `ADR-20261128-qd7w` §Consequences; USES `UL-20261128-s1m6` in place of the superseded `UL-20261015-4pyj`, and Version.

```
** Context
Each record change needs a version no earlier change has, and the versions
order the changes. Relate numbers each committed write =relate:<n>=; the
number has gaps, only a committed write returns it, so a change cannot carry
its own, no procedure reads it, and a copied store carries on its source's
sequence, so one number names a different commit in each copy. Relate's
=datetime.statement()= reads the host's wall clock, one instant pinned when
the statement starts, to the nanosecond. A wall clock can step back, and two
transactions can commit in the other order from the one their statements
started in. Two transactions that write one node conflict, and one must be
retried.

A version could be the commit number, which a change cannot write into its own
records; the wall clock read alone, which can go back and need not follow
commit order; or the wall clock read through one node that holds the last
version, which every change reads and sets.
** Decision
We will take each record change's version from =datetime.statement()= in the
change's own transaction, through one clock node that holds the last version:
the change takes the clock's reading, or the last version plus one nanosecond
where the reading has not passed it, and sets the clock node to it.
** Consequences
Each version is a UTC time to the nanosecond, and two versions can differ in
their last digit alone. Versions strictly increase even when the wall clock
steps back; while it is behind, each version is one nanosecond past the last.
Every change writes the clock node, so two changes written at once conflict,
and version order follows commit order. A point of the records reads as a date
and a time of day. A copy of the store carries the clock node, and its
versions go on from the last. A version is as close to the time its change was
made as the host's clock is to the time, which we accept.
```

Edges: (Consequences) uses UL-20261015-0twc; (Context) cites ADR-20261128-bt47 §Consequences; (Context) cites ADR-20261202-0hh9 §Consequences; (Context) uses UL-20261015-0twc; (Context) uses UL-20261202-x1rd; (Decision) uses UL-20261202-x1rd; (Context) uses UL-20261202-vjda; (Decision) uses UL-20261202-vjda; (Consequences) uses UL-20261202-vjda

### `ADR-20261202-3yct: Pass each version between the service and its clients as a string, to the nanosecond` (ADR)

Supersedes: ADR-20261128-4smt

What differs: Title in the version's words (candidate); "stamp" is "version" throughout, nothing else changed. Edges: CITES the successor of `ADR-20261128-szsy` §Consequences; USES Version.

```
** Context
Each version is a time to the nanosecond, and two versions can differ in their
last digit alone. A version leaves the service in its answers, and comes back
in a client's request, as the point of the records a read names. The service
is written in Elixir, and any HTTP client, =curl= included, reaches it.
Elixir's =DateTime= and Python's =datetime= each keep six digits of a
second, and an HTTP request and its answer carry text. Relate's =toString()=
on a datetime drops the trailing zeros of its fraction.

A version could be cut to microseconds, which Elixir and Python both hold as a
time, and which makes versions that differ below a microsecond equal; or kept
to the nanosecond and passed as a string, which every client carries whole
and neither Elixir nor Python reads as a time.
** Decision
We will keep each version to the nanosecond, and pass it between the service
and its clients as a string.
** Consequences
A version goes out to a client and back to the service with every digit, and
versions that differ below a microsecond stay apart. A client that reads a
version as an Elixir =DateTime= or a Python =datetime= loses its last three
digits, so a client compares versions as strings of one spelling. Relate gives
one version more than one spelling, so the service gives every version it
returns one spelling, and compares versions as datetimes in Cypher, not as
strings.
```

Edges: (Context) cites ADR-20261128-2r7w §Decision; (Context) cites ADR-20261128-jkhk §Consequences; (Context) cites ADR-20261202-3v8t §Consequences; (Context) uses UL-20261015-0twc; (Context) uses UL-20261202-vjda; (Decision) uses UL-20261202-vjda; (Consequences) uses UL-20261202-vjda

### `ADR-20261202-tce7: Each term and each bounded context is a record of its own` (ADR)

Supersedes: ADR-20261015-dytn

What differs: Rewritten for bounded contexts as a kind of their own (record keeper, 2026-12-02). Also gone: "in a file of its own" and "The ubiquitous language takes as many files as it has terms." (stale since change 1), "A rename that keeps a term's meaning is a clarification of its title." (false since `ADR-20261128-zvqv`), and the citation of the superseded `ADR-20261015-nz3v`, repointed to `zvqv`.

```
** Context
The ubiquitous language was once kept as one file of terms without
identifiers. A redefinition changes what a term means, and every sentence
that uses the term reads differently after it. Every change to an accepted
record is a new record that supersedes it, and a term without an identifier
could not be superseded. A term is defined within one bounded context, and
one word can name a different concept in each. A term's bounded context was
held only by the projection heading the term was listed under, which the
records database does not keep.

A bounded context could be a ubiquitous language record, as a term is; a
property on each term, naming it; or a record of its own kind, to which each
term is linked by an edge.
** Decision
We will keep each term as a ubiquitous language record, and each bounded
context as a record of its own kind, prefix BC, and link each term to its
bounded context by an edge. The ubiquitous language projection lists the
terms grouped under their bounded contexts.
** Consequences
A redefinition supersedes the term's record like any other record, with no
exception, and so does a rename. A term is cited by its record name. A
bounded context has an identifier, a title and a definition of its own, and
is superseded like any other record. A term's bounded context is read by
following its edge, and a term that moves to another bounded context is
superseded by one linked to that one. The terms written before this decision
have no edge, and the projection cannot group them until they are linked.
```

Edges: (Context) uses UL-20261015-jvrn; (Context) uses UL-20261026-3m08; (Context) uses UL-20261015-0twc; (Context) uses UL-20261015-x3nr; (Context) uses UL-20261015-5wrg; (Context) uses UL-20261015-xjgm; (Context) cites ADR-20261128-zvqv §Decision; (Context) cites ADR-20261128-0x9q §Decision; (Decision) uses UL-20261015-jvrn; (Decision) uses UL-20261015-0twc; (Decision) uses UL-20261015-3avc; (Decision) uses UL-20261015-xjgm; (Consequences) uses UL-20261015-jvrn; (Consequences) uses UL-20261028-wm45; (Consequences) uses UL-20261026-3m08; (Consequences) uses UL-20261028-chtt; (Consequences) uses UL-20261015-0twc; (Consequences) uses UL-20261015-xjgm

### `BC-20261202-rngh: Record management` (BC)

Supersedes: UL-20261015-kw4q

What differs: A successor of another kind: the definition of `UL-20261015-kw4q` word for word, now a bounded context record.

```
The bounded context of record changes and of sweeping words through a project.
```

Edges: (record) uses UL-20261202-x1rd; (record) uses UL-20261015-hw61

### `BC-20261202-s3d6: Record reification` (BC)

Supersedes: UL-20261015-1phg

What differs: A successor of another kind, renamed (record keeper, 2026-12-02): the definition of `UL-20261015-1phg` with "realization" as "reification".

```
The bounded context of taking a project from brainstorming to a reification of its records, and of checking that reification against them.
```

Edges: (record) uses UL-20261015-0twc

### `BC-20261202-rjt8: Proposal context` (BC)

```
The bounded context of making, revising, agreeing to and abandoning proposals.
```

Edges: (record) uses UL-20261202-za86

### `UL-20261202-6rs9: Accepted` (UL)

What differs: New; BELONGS_TO the proposal context.

```
The status of a proposal the record keeper has agreed to, every record it proposes accepted with it.
```

Edges: (record) uses UL-20261202-za86; (record) uses UL-20261015-5dhq; (record) uses UL-20261015-x3nr; (record) belongs_to BC-20261202-rjt8

### `UL-20261202-71v4: Abandoned` (UL)

What differs: New; BELONGS_TO the proposal context.

```
The status of a proposal that was not agreed to, every record it proposes abandoned with it.
```

Edges: (record) uses UL-20261202-za86; (record) uses UL-20261128-x9mt; (record) belongs_to BC-20261202-rjt8

### `UL-20261202-vjda: Version` (UL)

```
The time a record change is written, shared by every record and status change in it.
```

Edges: (record) uses UL-20261202-x1rd; (record) uses UL-20261015-0twc; (record) belongs_to BC-20261202-rngh

### `UL-20261202-x1rd: Record change` (UL)

Supersedes: UL-20261128-s1m6

What differs: "written under one stamp" reads "written under one version". Edges: USES Version; BELONGS_TO Record management (its predecessor's context, by lineage).

```
Proposing, revising, accepting, abandoning, superseding or retiring a record, written under one version.
```

Edges: (record) uses UL-20261015-0twc; (record) uses UL-20261015-qzvs; (record) uses UL-20261015-sc9n; (record) uses UL-20261015-t5vd; (record) uses UL-20261015-x3nr; (record) uses UL-20261128-x9mt; (record) belongs_to BC-20261202-rngh; (record) uses UL-20261202-vjda

### `UL-20261202-za86: Proposal` (UL)

Supersedes: UL-20261128-2rd1

What differs: Text word for word; USES `Record change`'s successor. BELONGS_TO the proposal context, pending Q16.

```
One or more record changes submitted together for the record keeper's agreement.
```

Edges: (record) uses UL-20261202-x1rd; (record) uses UL-20261015-5dhq; (record) belongs_to BC-20261202-rjt8

### `UL-20261202-zd85: Agent` (UL)

Supersedes: UL-20261128-xstz

What differs: Text word for word; USES `Record change`'s successor. BELONGS_TO Record management (its predecessor's context, by lineage).

```
The LLM agent that the record keeper runs and the recs files instruct, which drafts record changes and sends them at the record keeper's direction.
```

Edges: (record) uses UL-20261015-5dhq; (record) uses UL-20261128-h0vf; (record) uses UL-20261202-x1rd; (record) belongs_to BC-20261202-rngh

### `BR-20261202-zjpd: Withdrawn records, abandoned records and plans hold no invalidated sentence` (BR)

Supersedes: BR-20261128-h8h7

What differs: Text word for word; USES `Record change`'s successor.

```
Rule: No sentence in a withdrawn or abandoned record, or in a plan, is invalidated by a record change.

1. The one where a standing record says rejected
Given the standing user workflow "Supersede a record" reads "Agent marks the successor rejected"
When Ola proposes the term "Abandoned" for a proposed record that is not accepted
Then the sentence of "Supersede a record" is invalidated by the record change

2. The one where a withdrawn record says rejected
Given the withdrawn architectural decision "A record change is one commit of its own" reads "before the one that accepts or rejects it"
When Ola proposes the term "Abandoned" for a proposed record that is not accepted
Then its sentence is not invalidated by the record change

3. The one where an abandoned record says rejected
Given an abandoned business rule reads "A declined proposal is rejected"
When Ola proposes the term "Abandoned" for a proposed record that is not accepted
Then its sentence is not invalidated by the record change

4. The one where a plan says rejected
Given a plan reads "mark the declined proposal rejected"
When Ola proposes the term "Abandoned" for a proposed record that is not accepted
Then the plan's sentence is not invalidated by the record change
```

Edges: (record) uses UL-20261128-yyb8; (record) uses UL-20261015-agvt; (record) uses UL-20261128-x9mt; (record) uses UL-20261202-x1rd; (record) uses UL-20261015-b7wy

### `BR-20261202-04tp: Defined words are not offered as candidates` (BR)

Supersedes: BR-20261128-45v1

What differs: Text word for word; USES `Agent`'s successor.

```
Rule: A candidate for a new term is a word the ubiquitous language does not yet define.

1. The one where the word is not yet defined
Given the ubiquitous language defines "Record" and not "record history"
  And Ola's record needs a word for the history of one record's status
When the agent offers candidate words
Then "record history" can be among them

2. The one where the word is already defined
Given the ubiquitous language defines "Projection"
  And Ola's record needs a word for the history of one record's status
When the agent offers candidate words
Then "projection" is not among them
```

Edges: (record) uses UL-20261015-jvrn; (record) uses UL-20261202-zd85

### `BR-20261202-fmxy: New terms wait for the record keeper's agreement` (BR)

Supersedes: BR-20261128-a7j8

What differs: Text word for word; USES `Agent`'s successor.

```
Rule: A new term enters a record only once the record keeper agrees to it.

1. The one where Ola agrees to a word
Given the agent offered "record history" and "status log" for the history of one record's status
  And Ola agreed to "record history"
When the agent drafts the record
Then "record history" enters the record

2. The one where Ola has not answered
Given the agent offered "record history" and "status log" for the history of one record's status
  And Ola has not answered
When the agent drafts the record
Then neither word enters the record
```

Edges: (record) uses UL-20261015-jvrn; (record) uses UL-20261015-5dhq; (record) uses UL-20261015-0twc; (record) uses UL-20261202-zd85

### `BR-20261202-73pr: A successor replaces only a standing record` (BR)

Supersedes: BR-20261128-bz1d

What differs: Example 5 is added; the UI records its examples cite are the successors.

```
Rule: Only a standing record is superseded.

1. The one where the record stands
Given the architectural decision "Serve the records service over HTTP" stands
  And Ola has proposed a successor to it
When Ola agrees to her proposal
Then "Serve the records service over HTTP" is superseded

2. The one where Mara's successor is accepted first
Given "Serve the records service over HTTP" is superseded by Mara's successor
When Ola proposes her own successor to it
Then the recs files refuse the proposal, naming Mara's successor

3. The one where Mara's successor is accepted before Ola agrees
Given Ola has proposed a successor to "Serve the records service over HTTP"
  And Mara's successor to it has since been accepted
When Ola agrees to her proposal
Then the recs files refuse to accept it, naming Mara's successor

4. The one where the record is only proposed
Given the architectural decision "Serve the records service over MCP" is proposed
When Ola proposes a successor to it
Then the recs files refuse the proposal

5. The one where Mara's retirement is agreed to before Ola agrees
Given Ola has proposed a successor to "Serve the records service over HTTP"
  And Mara's proposal to retire it has since been agreed to
When Ola agrees to her proposal
Then the recs files refuse to accept it, naming Mara's retirement and its reason
```

Edges: (record) uses UL-20261015-b7wy; (record) uses UL-20261015-sc9n; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-qzvs; (2) cites UI-20261202-nw6q; (3) cites UI-20261202-nw6q; (4) cites UI-20261202-rce8; (record) uses UL-20261202-za86; (5) cites UI-20261202-nw6q; (record) uses UL-20261015-t5vd

### `BR-20261202-74at: A proposal retires only a standing record` (BR)

```
Rule: Only a standing record is retired.

1. The one where the record stands
Given the architectural decision "Serve the records service over HTTP" stands
  And Ola has proposed to retire it
When Ola agrees to her proposal
Then "Serve the records service over HTTP" is retired

2. The one where Mara's retirement is agreed to first
Given Ola and Mara have each proposed to retire "Serve the records service over HTTP"
  And Mara's proposal has since been agreed to
When Ola agrees to her proposal
Then the recs files refuse to accept it, naming Mara's retirement

3. The one where Mara's successor is accepted before Ola agrees
Given Ola has proposed to retire "Serve the records service over HTTP"
  And Mara's successor to it has since been accepted
When Ola agrees to her proposal
Then the recs files refuse to accept it, naming Mara's successor

4. The one where the record is only proposed
Given the architectural decision "Serve the records service over MCP" is proposed
When Ola proposes to retire it
Then the recs files refuse the proposal
```

Edges: (2) cites UI-20261202-nw6q; (3) cites UI-20261202-nw6q; (4) cites UI-20261202-rce8; (record) uses UL-20261015-b7wy; (record) uses UL-20261015-t5vd; (record) uses UL-20261202-za86; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-qzvs

### `BR-20261202-ar64: No citation joins a missing record or section` (BR)

Supersedes: BR-20261128-2j6n

What differs: Text word for word; example citations to the successor of `UI-20261128-ekje`.

```
Rule: A citation joins only sections and records that exist.

1. The one where the cited step exists
Given the user workflow "Rename a term" has steps 1 to 6
When Ola proposes a UI record that cites its step 5
Then the recs files propose it

2. The one where the cited step does not exist
Given the user workflow "Rename a term" has steps 1 to 6
When Ola proposes a UI record that cites its step 7
Then the recs files refuse the proposal, naming step 7

3. The one where the cited record was never written
Given no record BR-20261202-zz9q exists
When Ola proposes a use case that cites BR-20261202-zz9q
Then the recs files refuse the proposal, naming BR-20261202-zz9q

4. The one where the citing step does not exist
Given Ola's use case has steps 1 to 5
When Ola proposes it with a citation from its step 7
Then the recs files refuse the proposal, naming step 7
```

Edges: (record) uses UL-20261015-aycy; (record) uses UL-20261027-1z2h; (record) uses UL-20261015-0twc; (2) cites UI-20261202-rce8; (3) cites UI-20261202-rce8; (4) cites UI-20261202-rce8

### `BR-20261202-dewm: Only a proposed or an accepted record changes status` (BR)

Supersedes: BR-20261128-xzqx

What differs: Text word for word; example citations to the successor of `UI-20261128-ekje`.

```
Rule: A record's status moves from Proposed to Accepted or Abandoned, and from Accepted to Superseded or Retired.

1. The one where a proposed record is accepted
Given the architectural decision "Serve the records service over MCP" is Proposed
When Ola accepts it
Then its status moves to Accepted

2. The one where an abandoned record is accepted
Given "Serve the records service over MCP" is Abandoned
When Ola accepts it
Then the recs files refuse the move

3. The one where an accepted record is retired
Given the architectural decision "Serve the records service over HTTP" is Accepted
When Ola retires it
Then its status moves to Retired

4. The one where a proposed record is retired
Given "Serve the records service over MCP" is Proposed
When Ola retires it
Then the recs files refuse the move
```

Edges: (record) uses UL-20261015-qzvs; (record) uses UL-20261015-x3nr; (record) uses UL-20261128-x9mt; (record) uses UL-20261015-sc9n; (record) uses UL-20261015-t5vd; (2) cites UI-20261202-rce8; (4) cites UI-20261202-rce8

### `BR-20261202-ew84: One status change per record per record change` (BR)

Supersedes: BR-20261128-wppm

What differs: Text word for word; example citation to the successor of `UI-20261128-ekje`.

```
Rule: A record takes at most one status change in a record change.

1. The one where Ola accepts in a later record change
Given Ola proposed "Serve the records service over MCP" in one record change
When Ola accepts it in a later record change
Then it takes its status change to Accepted

2. The one where Ola proposes and accepts at once
Given no record "Serve the records service over MCP" exists
When Ola proposes it and accepts it in one record change
Then the recs files refuse the record change
```

Edges: (record) uses UL-20261202-x1rd; (record) uses UL-20261015-qzvs; (record) uses UL-20261015-x3nr; (2) cites UI-20261202-rce8

### `BR-20261202-f4mf: A proposal is accepted or abandoned once` (BR)

```
Rule: A proposal takes one status, Accepted or Abandoned, and keeps it.

1. The one where an open proposal is agreed to
Given Ola's proposal "Serve the records service over MCP" is open
When Ola agrees to it
Then the proposal is Accepted

2. The one where an accepted proposal is abandoned
Given Ola's proposal "Serve the records service over MCP" is Accepted
When Mara abandons it
Then the recs files refuse, naming the change that accepted it

3. The one where an abandoned proposal is agreed to
Given Ola's proposal "Serve the records service over MCP" is Abandoned
When Mara agrees to it
Then the recs files refuse, naming the change that abandoned it

4. The one where an accepted proposal is revised
Given Ola's proposal "Serve the records service over MCP" is Accepted
When Mara revises it
Then the recs files refuse the revision
```

Edges: (2) cites UI-20261202-q8av; (3) cites UI-20261202-q8av; (4) cites UI-20261202-rce8; (record) uses UL-20261202-za86; (record) uses UL-20261202-6rs9; (record) uses UL-20261202-71v4; (record) uses UL-20261202-x1rd

### `BR-20261202-fkdw: A record a revision removes from its proposal is abandoned` (BR)

```
Rule: A revision that removes a record from its proposal abandons that record.

1. The one where Ola removes a record
Given Ola's open proposal proposes the business rule "A quote expires after thirty days" and the term "Quote"
When Ola revises the proposal, removing "A quote expires after thirty days"
Then "A quote expires after thirty days" is Abandoned, and its identifier stays taken

2. The one where Ola rewords a record
Given Ola's open proposal proposes the term "Quote"
When Ola revises the proposal, rewording "Quote"
Then "Quote" stays proposed, in its new wording

3. The one where Ola removes a retirement
Given Ola's open proposal would retire "Serve the records service over HTTP"
When Ola revises the proposal, removing that retirement
Then "Serve the records service over HTTP" still stands
```

Edges: (record) uses UL-20261202-za86; (record) uses UL-20261128-x9mt; (record) uses UL-20261026-3m08; (record) uses UL-20261015-qzvs; (record) uses UL-20261015-b7wy; (record) uses UL-20261015-jvrn

### `BR-20261202-g84g: A proposed record belongs to one proposal` (BR)

```
Rule: Each proposed record is proposed by one proposal only.

1. The one where Ola proposes her own record
Given no record "Quote" exists
When Ola proposes the term "Quote" in her proposal
Then "Quote" is proposed by Ola's proposal

2. The one where Ola adds Mara's proposed record
Given Mara's open proposal proposes the term "Quote"
When Ola revises her own proposal to add "Quote"
Then the recs files refuse the revision, naming Mara's proposal
```

Edges: (2) cites UI-20261202-rce8; (record) uses UL-20261015-qzvs; (record) uses UL-20261202-za86; (record) uses UL-20261015-jvrn

### `BR-20261202-w20k: A proposal has a title` (BR)

```
Rule: Every proposal has a title.

1. The one where Ola proposes with a title
Given the architectural decision "Serve the records service over HTTP" stands
When Ola proposes to retire it, under the title "Stop serving the records over HTTP"
Then the recs files make the proposal, and it is named by its identifier and "Stop serving the records over HTTP"

2. The one where Ola proposes with no title
Given the architectural decision "Serve the records service over HTTP" stands
When Ola proposes to retire it, under no title
Then the recs files refuse the proposal
```

Edges: (2) cites UI-20261202-rce8; (record) uses UL-20261202-za86; (record) uses UL-20261015-b7wy; (record) uses UL-20261015-t5vd; (record) uses UL-20261026-3m08

### `BR-20261202-g8p7: A proposal's records rest only on standing records and on one another` (BR)

```
Rule: A record of a proposal cites and uses only standing records and records of its own proposal.

1. The one where the cited record stands
Given the business rule "Only standing records count in a decision" stands
When Mara proposes a use case whose step 3 cites it
Then the recs files propose it

2. The one where the cited record is in another proposal
Given Ola's open proposal proposes the business rule "A quote expires after thirty days"
When Mara proposes a use case whose step 3 cites it
Then the recs files refuse the proposal, naming Ola's proposal

3. The one where the cited record was superseded before Mara proposed
Given "Only standing records count in a decision" is superseded by "Only accepted records count in a decision"
When Mara proposes a use case whose step 3 cites "Only standing records count in a decision"
Then the recs files refuse the proposal, naming "Only accepted records count in a decision"

4. The one where Ola's successor is agreed to before Mara's use case
Given Mara's open proposal holds a use case whose step 3 cites "Only standing records count in a decision"
  And Ola's proposal of its successor "Only accepted records count in a decision" has since been agreed to
When Mara agrees to her proposal
Then the recs files refuse to accept it, naming the citation at step 3 and "Only accepted records count in a decision"

5. The one where a term Mara's use case uses is superseded first
Given Mara's open proposal holds a use case whose step 2 uses the term "Proposal"
  And Ola's successor to "Proposal" has since been accepted
When Mara agrees to her proposal
Then the recs files refuse to accept it, naming the use of "Proposal" at step 2 and Ola's successor

6. The one where the cited record is retired first
Given Mara's open proposal holds a use case whose step 3 cites "Only standing records count in a decision"
  And Ola's proposal to retire that rule, because "Every decision rests on the standing records by their definition", has since been agreed to
When Mara agrees to her proposal
Then the recs files refuse to accept it, naming the citation at step 3 and the reason the rule was retired
```

Edges: (2) cites UI-20261202-rce8; (3) cites UI-20261202-rce8; (record) uses UL-20261202-za86; (record) uses UL-20261015-b7wy; (record) uses UL-20261015-aycy; (record) uses UL-20261015-sc9n; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-t5vd; (record) uses UL-20261015-jvrn

### `UC-20261202-gpn4: Change the standing records` (UC)

Supersedes: UC-20261128-r2ff

What differs: Text word for word; CALLS edges from 1, 2 and 2b1 to the successors of `Create a proposal`, `Review a proposal` and `Agree to a proposal`.

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
Summary

** Minimal guarantee
Whatever the outcome, the standing records are exactly those the record keepers agreed to.

** Success guarantee
The standing records hold what the record keepers agreed to.

** Stakeholders and interests
- i1. Record keeper – wants the records to hold what they agreed to, and nothing that contradicts it.
- i2. Record keeper – wants no other record keeper's change lost or overwritten, and nothing to stand that was agreed against records that no longer stand.

** Main success scenario
1. The record keeper _creates a proposal_.
2. The record keeper _reviews the proposal_.

** Extensions
2a. The proposal is abandoned: the use case fails.
2b. The proposal is deferred:
    2b1. The record keeper _agrees to the proposal_ in a sitting of its own.
    2b1a. The proposal is abandoned: the use case fails.
    2b1b. The proposal is deferred again: back to 2b1.

** Technology and data variations
var 1. The proposal adds a record, _supersedes an accepted record_ or _retires an accepted record_.
```

Edges: (1) calls UC-20261202-gwsw; (1) uses UL-20261015-5dhq; (1) uses UL-20261202-za86; (2) calls UC-20261202-h0xd; (2) uses UL-20261202-za86; (var 1) calls UW-20261014-wewg; (var 1) calls UW-20261014-zb7e; (var 1) uses UL-20261202-za86; (var 1) uses UL-20261015-0twc; (var 1) uses UL-20261015-x3nr; (2a) uses UL-20261202-za86; (2a) uses UL-20261128-x9mt; (2b) uses UL-20261202-za86; (2b1) calls UC-20261202-kcn4; (2b1) uses UL-20261202-za86; (2b1a) uses UL-20261202-za86; (2b1a) uses UL-20261128-x9mt; (2b1b) uses UL-20261202-za86; (record) uses UL-20261128-h0vf

### `UC-20261202-gwsw: Create a proposal` (UC)

Supersedes: UC-20261128-gbqx

What differs: Text word for word but its Business rules field at 6b1, which adds `A proposed record belongs to one proposal`, `A proposal's records rest only on standing records and on one another` and `A proposal has a title`, with their edges. Every other identifier is a successor's.

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
User goal

** Minimal guarantee
The standing records are as they were.

** Success guarantee
The proposal is made: the record proposed, with a successor proposed for each record that holds a sentence it invalidates.

** Stakeholders and interests
- i1. Record keeper – wants what they mean drafted as a record in its category's form, with every sentence it invalidates found.
- i2. Record keeper – wants no other record keeper's change lost or overwritten.

** Main success scenario
1. The record keeper tells the agent what is to be recorded.
2. The agent places it in a category by the placement tests.
3. The agent validates that no standing record already decides it.
4. The agent _drafts the record in its category's form_.
5. The agent _finds the sentences the proposal invalidates_.
6. The agent proposes the record, with a successor for each record that holds an invalidated sentence.

** Extensions
2a. The placement tests do not settle the category:
    2a1. The agent shows the record keeper what each test found.
    2a2. The record keeper picks the category; continue at 3.
3a. A standing record already decides it: the agent shows the record keeper that record; the use case fails.
6a. A record the proposal supersedes no longer stands:
    6a1. The recs files refuse the proposal.
    6a2. The agent names the record and the change that took it out of standing; back to 3.
6b. A write rule refuses the proposal:
    6b1. The agent tells the record keeper each rule that refused it and what it found; back to 4.

** Business rules
- 3: `BR-20261128-5hxk: Only standing records count in a decision`
- 6a1: `BR-20261202-73pr: A successor replaces only a standing record`
- 6b1: `BR-20261202-ar64: No citation joins a missing record or section`; `BR-20261202-dewm: Only a proposed or an accepted record changes status`; `BR-20261202-ew84: One status change per record per record change`; `BR-20261202-g84g: A proposed record belongs to one proposal`; `BR-20261202-g8p7: A proposal's records rest only on standing records and on one another`; `BR-20261202-w20k: A proposal has a title`
```

Edges: (3) cites BR-20261128-5hxk; (6a1) cites BR-20261202-73pr; (6b1) cites BR-20261202-ar64; (6b1) cites BR-20261202-dewm; (6b1) cites BR-20261202-ew84; (6b1) uses UL-20261202-zd85; (1) uses UL-20261015-5dhq; (1) uses UL-20261202-zd85; (2) uses UL-20261015-3avc; (2) uses UL-20261015-es61; (2) uses UL-20261202-zd85; (3) uses UL-20261015-b7wy; (3) uses UL-20261202-zd85; (4) calls UC-20261202-n4ej; (4) uses UL-20261015-0twc; (4) uses UL-20261015-3avc; (4) uses UL-20261202-zd85; (5) uses UL-20261128-yyb8; (5) uses UL-20261202-zd85; (6) uses UL-20261015-qzvs; (6) uses UL-20261015-5wrg; (6) uses UL-20261128-yyb8; (6) uses UL-20261202-zd85; (2a) uses UL-20261015-es61; (2a2) uses UL-20261015-3avc; (3a) uses UL-20261015-b7wy; (3a) uses UL-20261202-zd85; (6a) uses UL-20261015-b7wy; (6a) uses UL-20261202-za86; (2a1) uses UL-20261202-zd85; (6a2) uses UL-20261202-zd85; (record) uses UL-20261128-h0vf; (5) calls UC-20261202-n5w2; (5) uses UL-20261202-za86; (6b1) cites BR-20261202-g84g; (6b1) cites BR-20261202-g8p7; (6b1) cites BR-20261202-w20k

### `UC-20261202-h0xd: Review a proposal` (UC)

Supersedes: UC-20261128-d79g

What differs: Precondition "The proposal is open." (was "Every record of the proposal is proposed."); 4c ends "the proposal stays open." (was "stays proposed"), its USES edge to `UL-20261015-qzvs: Proposed` dropped. Calls and citations repointed to the successors.

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
User goal

** Precondition
The proposal is open.

** Minimal guarantee
Whatever the outcome, the standing records are exactly those the record keepers agreed to.

** Success guarantee
The record keeper has seen the whole proposal, with each sentence it invalidates and its replacement, against the records as they now stand.

** Stakeholders and interests
- i1. Record keeper – wants to weigh the proposal against the records as they now stand before anyone agrees to it.
- i2. Record keeper – wants to read the proposal at the level of detail they choose.

** Main success scenario
1. The record keeper asks the agent for a proposal.
2. The agent _validates the proposal against the standing records_.
3. The agent shows the record keeper the proposal, with each sentence it invalidates and its replacement.
4. The record keeper _agrees to the proposal_.

** Extensions
2a. The proposal does not hold against the standing records: the agent shows the record keeper what it found; continue at 3.
3a. The record keeper asks for a record's second-order effects:
    3a1. The recs files give the agent each record that cites or uses it, and each record that cites or uses those.
    3a2. The agent shows the record keeper what changes because of it, and what changes because of that; continue at 4.
4a. The record keeper _revises the proposal_; back to 2.
4b. The record keeper _abandons the proposal_; the use case succeeds.
4c. The record keeper defers: the use case succeeds; the proposal stays open.
4d. The proposal does not stand: the use case succeeds.
```

Edges: (1) uses UL-20261015-5dhq; (1) uses UL-20261202-za86; (1) uses UL-20261202-zd85; (2) calls UC-20261202-n46e; (2) uses UL-20261015-b7wy; (3) uses UL-20261128-yyb8; (3) uses UL-20261202-za86; (3) uses UL-20261202-zd85; (4) calls UC-20261202-kcn4; (4) uses UL-20261202-za86; (2a) uses UL-20261015-b7wy; (2a) uses UL-20261202-za86; (3a) uses UL-20261015-0twc; (3a2) uses UL-20261202-zd85; (4a) calls UC-20261202-htdx; (4a) uses UL-20261202-za86; (4b) calls UC-20261202-n0rm; (4b) uses UL-20261202-za86; (4c) uses UL-20261202-za86; (record) uses UL-20261128-h0vf; (2) uses UL-20261202-zd85; (3a1) uses UL-20261015-0twc; (3a1) uses UL-20261015-aycy; (3a1) uses UL-20261202-zd85; (4d) uses UL-20261202-za86; (4d) uses UL-20261015-b7wy; (2a) uses UL-20261202-zd85

### `UC-20261202-htdx: Revise a proposal` (UC)

Supersedes: UC-20261128-pswg

What differs: Precondition "The proposal is open."; 4a "supersedes or retires"; extension 4c is new; the Business rules field adds the retirement rule at 4a1, two rules at 4b1, and 4c. Calls repointed.

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
User goal

** Precondition
The proposal is open.

** Minimal guarantee
The standing records are as they were.

** Success guarantee
The proposal holds the revised records, with a successor proposed for each record that holds a sentence they invalidate.

** Stakeholders and interests
- i1. Record keeper – wants the proposal to say what they now mean before anyone agrees to it.

** Main success scenario
1. The record keeper tells the agent what to change in the proposal.
2. The agent _drafts a record in its category's form_ for each record the record keeper changes.
3. The agent _finds the sentences the proposal now invalidates_.
4. The agent revises the proposal, with a successor for each record that holds an invalidated sentence.

** Extensions
4a. A record the proposal supersedes or retires no longer stands:
    4a1. The recs files refuse the revision.
    4a2. The agent _validates the proposal against the standing records_; back to 1.
4b. A write rule refuses the revision:
    4b1. The agent tells the record keeper each rule that refused it and what it found; back to 2.
4c. The revision removes a record from the proposal: the recs files mark that record Abandoned; the use case succeeds.

** Business rules
- 4a1: `BR-20261202-73pr: A successor replaces only a standing record`; `BR-20261202-74at: A proposal retires only a standing record`
- 4b1: `BR-20261202-ar64: No citation joins a missing record or section`; `BR-20261202-g84g: A proposed record belongs to one proposal`; `BR-20261202-g8p7: A proposal's records rest only on standing records and on one another`
- 4c: `BR-20261202-fkdw: A record a revision removes from its proposal is abandoned`
```

Edges: (4a1) cites BR-20261202-73pr; (4b1) cites BR-20261202-ar64; (4b1) uses UL-20261202-zd85; (1) uses UL-20261015-5dhq; (1) uses UL-20261202-za86; (1) uses UL-20261202-zd85; (2) calls UC-20261202-n4ej; (2) uses UL-20261015-0twc; (2) uses UL-20261015-3avc; (2) uses UL-20261202-zd85; (3) uses UL-20261128-yyb8; (3) uses UL-20261202-zd85; (4) uses UL-20261202-za86; (4) uses UL-20261015-5wrg; (4) uses UL-20261128-yyb8; (4) uses UL-20261202-zd85; (4a2) calls UC-20261202-n46e; (4a) uses UL-20261015-b7wy; (record) uses UL-20261128-h0vf; (3) calls UC-20261202-n5w2; (3) uses UL-20261202-za86; (4a2) uses UL-20261202-zd85; (4a1) cites BR-20261202-74at; (4b1) cites BR-20261202-g84g; (4b1) cites BR-20261202-g8p7; (4c) cites BR-20261202-fkdw; (4c) uses UL-20261202-za86; (4c) uses UL-20261015-0twc; (4c) uses UL-20261128-x9mt; (4a) uses UL-20261015-t5vd

### `UC-20261202-kcn4: Agree to a proposal` (UC)

Supersedes: UC-20261128-4wsa

What differs: Precondition "The proposal is open."; the success guarantee is new; steps 6 and 7 are new; 3c ends "stays open"; 5a "supersedes or retires"; 5c (5c1-5c3) and 6a are new; the Business rules field adds 5a1's retirement rule, 5b1's proposal-moves rule and 5c1. Calls and citations repointed, 5 to the successor of `ADR-20261128-qd7w` §Decision.

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
User goal

** Precondition
The proposal is open.

** Minimal guarantee
Whatever the outcome, the standing records are exactly those the record keepers agreed to.

** Success guarantee
The proposal is Accepted: every record it proposes stands, every record it supersedes is superseded and every record it retires is retired, in one record change.

** Stakeholders and interests
- i1. Record keeper – wants the proposal to stand whole, as they agreed to it, or not at all.
- i2. Record keeper – wants nothing to stand that was agreed against records that no longer stand.

** Main success scenario
1. The record keeper asks the agent for a proposal to agree to.
2. The agent shows the record keeper the proposal, with each sentence it invalidates and its replacement.
3. The record keeper agrees.
4. The agent _validates the proposal against the standing records_.
5. The recs files accept the proposal whole.
6. The recs files give the agent each standing record and each open proposal that cites, uses, supersedes or retires a record the proposal superseded or retired.
7. The agent shows the record keeper what now needs attention.

** Extensions
1a. A review has just shown the proposal: continue at 3.
3a. The record keeper _revises the proposal_; back to 2.
3b. The record keeper _abandons the proposal_; the use case fails.
3c. The record keeper defers: the use case fails; the proposal stays open.
4a. The proposal does not hold against the standing records:
    4a1. The record keeper _revises the proposal_; back to 2.
    4a2. The record keeper agrees to accept the proposal; continue at 5.
5a. A record the proposal supersedes or retires no longer stands:
    5a1. The recs files refuse the acceptance; back to 4.
5b. A write rule refuses the acceptance:
    5b1. The agent tells the record keeper each rule that refused it and what it found.
    5b2. The record keeper _revises the proposal_; back to 2.
5c. A record of the proposal cites or uses a record that no longer stands:
    5c1. The recs files refuse the acceptance.
    5c2. The agent tells the record keeper each citation that refused it and what the records now say of the record it names.
    5c3. The record keeper _revises the proposal_; back to 2.
6a. Nothing cites, uses, supersedes or retires a record the proposal superseded or retired: the use case succeeds.

** Business rules
- 5a1: `BR-20261202-73pr: A successor replaces only a standing record`; `BR-20261202-74at: A proposal retires only a standing record`
- 5b1: `BR-20261202-dewm: Only a proposed or an accepted record changes status`; `BR-20261202-ew84: One status change per record per record change`; `BR-20261202-f4mf: A proposal is accepted or abandoned once`
- 5c1: `BR-20261202-g8p7: A proposal's records rest only on standing records and on one another`
```

Edges: (5a1) cites BR-20261202-73pr; (5b1) cites BR-20261202-dewm; (5b1) cites BR-20261202-ew84; (5b1) uses UL-20261202-zd85; (1) uses UL-20261015-5dhq; (1) uses UL-20261202-za86; (1) uses UL-20261202-zd85; (2) uses UL-20261128-yyb8; (2) uses UL-20261202-za86; (2) uses UL-20261202-zd85; (4) calls UC-20261202-n46e; (4) uses UL-20261015-b7wy; (5) uses UL-20261015-x3nr; (5) uses UL-20261202-za86; (5) cites ADR-20261202-0hh9 §Decision; (1a) uses UL-20261202-za86; (1a) cites UC-20261202-h0xd §4; (3a) calls UC-20261202-htdx; (3a) uses UL-20261202-za86; (3b) calls UC-20261202-n0rm; (3b) uses UL-20261202-za86; (3c) uses UL-20261202-za86; (4a1) calls UC-20261202-htdx; (4a) uses UL-20261015-b7wy; (4a) uses UL-20261202-za86; (5a) uses UL-20261015-b7wy; (5b2) calls UC-20261202-htdx; (record) uses UL-20261128-h0vf; (4) uses UL-20261202-zd85; (4a1) uses UL-20261202-za86; (4a2) uses UL-20261202-za86; (4a2) uses UL-20261015-x3nr; (6) uses UL-20261015-b7wy; (6) uses UL-20261202-za86; (6) uses UL-20261202-zd85; (6) uses UL-20261015-aycy; (6) uses UL-20261015-sc9n; (6) uses UL-20261015-t5vd; (7) uses UL-20261202-zd85; (7) uses UL-20261015-5dhq; (5a) uses UL-20261015-t5vd; (5a1) cites BR-20261202-74at; (5b1) cites BR-20261202-f4mf; (5c) uses UL-20261015-0twc; (5c) uses UL-20261202-za86; (5c) uses UL-20261015-b7wy; (5c1) cites BR-20261202-g8p7; (5c2) uses UL-20261202-zd85; (5c2) uses UL-20261015-5dhq; (5c2) uses UL-20261015-aycy; (5c2) uses UL-20261015-0twc; (5c3) calls UC-20261202-htdx; (5c3) uses UL-20261202-za86; (6a) uses UL-20261015-sc9n; (6a) uses UL-20261015-t5vd; (6a) uses UL-20261202-za86; (record) uses UL-20261202-6rs9; (record) uses UL-20261015-sc9n; (record) uses UL-20261015-t5vd

### `UC-20261202-n0rm: Abandon a proposal` (UC)

Supersedes: UC-20261128-va65

What differs: Precondition "The proposal is open."; success guarantee and step 2 now mark the proposal Abandoned, and say a record it would retire still stands; the Business rules field adds the proposal-moves rule at 2a.

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
User goal

** Precondition
The proposal is open.

** Minimal guarantee
The standing records are as they were.

** Success guarantee
The proposal and every record it proposes are Abandoned; every record it would retire still stands.

** Stakeholders and interests
- i1. Record keeper – wants a proposal they will not agree to closed, so that it never stands.

** Main success scenario
1. The record keeper tells the agent which proposal to abandon.
2. The recs files mark the proposal and every record it proposes Abandoned.

** Extensions
2a. A write rule refuses it: the agent tells the record keeper each rule that refused it and what it found; the use case fails.

** Business rules
- 2a: `BR-20261202-dewm: Only a proposed or an accepted record changes status`; `BR-20261202-ew84: One status change per record per record change`; `BR-20261202-f4mf: A proposal is accepted or abandoned once`
```

Edges: (2a) cites BR-20261202-dewm; (2a) cites BR-20261202-ew84; (2a) uses UL-20261202-zd85; (1) uses UL-20261015-5dhq; (1) uses UL-20261202-za86; (1) uses UL-20261202-zd85; (2) uses UL-20261202-za86; (2) uses UL-20261128-x9mt; (record) uses UL-20261128-h0vf; (2) uses UL-20261202-71v4; (2a) cites BR-20261202-f4mf; (record) uses UL-20261202-71v4; (record) uses UL-20261128-x9mt; (record) uses UL-20261015-b7wy; (record) uses UL-20261015-t5vd

### `UC-20261202-n46e: Validate a proposal against the standing records` (UC)

Supersedes: UC-20261128-e9d1

What differs: Precondition "The proposal is open."; 1 and 1a "supersedes or retires"; the Business rules field adds the retirement rule at 1a1. Used by repointed.

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
Subfunction

** Used by
`UC-20261202-h0xd §2: Review a proposal`; `UC-20261202-htdx §4a2: Revise a proposal`; `UC-20261202-kcn4 §4: Agree to a proposal`

** Precondition
The proposal is open.

** Main success scenario
1. The agent validates that each record the proposal supersedes or retires still stands.
2. The agent _finds the sentences the proposal invalidates_, validating that the proposal holds a successor for each record that holds one.

** Extensions
1a. A record the proposal supersedes or retires no longer stands:
    1a1. The agent names the record and the change that took it out of standing.
    1a2. The agent validates that no standing record already decides what the proposal records; the use case fails.
2a. A sentence the proposal invalidates has no successor in it:
    2a1. The agent names the invalidated sentence and the record that holds it; the use case fails.

** Business rules
- 1a1: `BR-20261202-73pr: A successor replaces only a standing record`; `BR-20261202-74at: A proposal retires only a standing record`
- 1a2: `BR-20261128-5hxk: Only standing records count in a decision`
```

Edges: (1a1) cites BR-20261202-73pr; (1a1) uses UL-20261202-zd85; (1a2) cites BR-20261128-5hxk; (1) uses UL-20261202-za86; (1) uses UL-20261015-b7wy; (2) calls UC-20261202-n5w2; (2) uses UL-20261015-5wrg; (2) uses UL-20261128-yyb8; (2) uses UL-20261202-za86; (2) uses UL-20261202-zd85; (1a) uses UL-20261015-b7wy; (1a2) uses UL-20261015-b7wy; (1a2) uses UL-20261202-zd85; (2a) uses UL-20261128-yyb8; (2a1) uses UL-20261128-yyb8; (2a1) uses UL-20261015-0twc; (2a1) uses UL-20261202-zd85; (record) cites UC-20261202-h0xd §2; (record) cites UC-20261202-htdx §4a2; (record) cites UC-20261202-kcn4 §4; (record) uses UL-20261128-h0vf; (1) uses UL-20261202-zd85; (1) uses UL-20261015-t5vd; (1a) uses UL-20261015-t5vd; (1a1) cites BR-20261202-74at

### `UC-20261202-n4ej: Draft a record in its category's form` (UC)

Supersedes: UC-20261128-ezb8

What differs: Text word for word except the identifiers in its Used by line, which name the successors.

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
Subfunction

** Used by
`UC-20261202-gwsw §4: Create a proposal`; `UC-20261202-htdx §2: Revise a proposal`

** Main success scenario
1. The recs files give the agent the template and the examples for the record's category.
2. The agent drafts the record in its category's form from them.

** Extensions
2a. The record needs a term the ubiquitous language does not define:
    2a1. The agent offers candidate words, built from terms the ubiquitous language already defines.
    2a2. The record keeper agrees to one.
    2a3. The agent drafts its ubiquitous language record into the proposal; continue at 2.
2b. The record is a data description whose Lean does not compile:
    2b1. The agent shows the record keeper each record that does not compile; back to 2.

** Technology and data variations
var 2. The record keeper drafts the record by hand, from the same template and examples.
var 2'. The record is a use case, a business rule, a data description with its Lean, a UI record, a style guide record, a ubiquitous language record or an architectural decision, each drafted in its own form.
var 2b. The recs files compile the Lean, or the record keeper compiles it on their side, the agent helping.

** Business rules
- 2a1: `BR-20261202-04tp: Defined words are not offered as candidates`; `BR-20261128-qmrt: A concept goes by one term`
- 2a2: `BR-20261202-fmxy: New terms wait for the record keeper's agreement`
```

Edges: (1) uses UL-20261015-3avc; (1) uses UL-20261202-zd85; (2) uses UL-20261015-0twc; (2) uses UL-20261015-3avc; (2) uses UL-20261202-zd85; (2a) uses UL-20261015-jvrn; (2a1) cites BR-20261202-04tp; (2a1) cites BR-20261128-qmrt; (2a1) uses UL-20261202-zd85; (2a2) cites BR-20261202-fmxy; (2a3) uses UL-20261202-za86; (2a3) uses UL-20261202-zd85; (2b1) uses UL-20261202-zd85; (var 2) uses UL-20261015-5dhq; (var 2) uses UL-20261015-0twc; (var 2b) uses UL-20261015-5dhq; (var 2b) uses UL-20261202-zd85; (record) cites UC-20261202-gwsw §4; (record) cites UC-20261202-htdx §2; (record) uses UL-20261128-h0vf

### `UC-20261202-n5w2: Find the sentences a proposal invalidates` (UC)

Supersedes: UC-20261128-6gta

What differs: Text word for word except the identifiers in its Used by line, which name the successors.

```
** Primary actor
Record keeper

** Scope
The recs files

** Level
Subfunction

** Used by
`UC-20261202-gwsw §5: Create a proposal`; `UC-20261202-htdx §3: Revise a proposal`; `UC-20261202-n46e §2: Validate a proposal against the standing records`

** Main success scenario
1. The recs files give the agent each record that cites or uses a record the proposal supersedes or retires, and each record that cites or uses those.
2. The recs files give the agent a list of standing records found to be related to the proposal.
3. The agent vets that list, keeping each record that bears on the proposal.
4. The agent finds each sentence in the records given and kept that the proposal invalidates.
5. The agent drafts the wording that replaces each invalidated sentence.

** Extensions
4a. The proposal invalidates no sentence: the use case succeeds.

** Business rules
- 4: `BR-20261202-zjpd: Withdrawn records, abandoned records and plans hold no invalidated sentence`
```

Edges: (1) uses UL-20261015-0twc; (1) uses UL-20261015-aycy; (1) uses UL-20261202-za86; (1) uses UL-20261015-sc9n; (1) uses UL-20261015-t5vd; (1) uses UL-20261202-zd85; (2) uses UL-20261202-za86; (2) uses UL-20261202-zd85; (3) uses UL-20261015-0twc; (3) uses UL-20261202-za86; (3) uses UL-20261202-zd85; (4) uses UL-20261015-0twc; (4) cites BR-20261202-zjpd; (4) uses UL-20261128-yyb8; (4) uses UL-20261202-za86; (4) uses UL-20261202-zd85; (5) uses UL-20261128-yyb8; (5) uses UL-20261202-zd85; (4a) uses UL-20261202-za86; (4a) uses UL-20261128-yyb8; (record) cites UC-20261202-gwsw §5; (record) cites UC-20261202-htdx §3; (record) cites UC-20261202-n46e §2; (record) uses UL-20261128-h0vf; (2) uses UL-20261015-b7wy

### `UI-20261202-nw1z: The reply that shows a proposal` (UI)

Supersedes: UI-20261128-5qtt

What differs: "gives each proposed record by its record name, then its text exactly as the records database holds it, in a code block;" becomes two items: the record name, then the path of the file recs-db wrote, with a new Say line (candidate). The example shows the path in place of the code block. Citations repointed.

```
Presents `UC-20261202-h0xd §3: Review a proposal` and `UC-20261202-kcn4 §2: Agree to a proposal`:
- `Review a proposal §3`: the proposal is shown for review
- `Agree to a proposal §2`: the proposal is shown for the record keeper's agreement

When the proposal is shown, the reply:
- opens by saying what the change proposes. Say 'This change proposes [number of records].'
- gives each proposed record by its record name;
- then gives the path of the file recs-db wrote with the proposal and each record's text. Say 'The proposal, with each record's text, is in [path].'
- then, under 'Invalidated sentences', gives each invalidated sentence: the citation of its record, the sentence quoted exactly in a code block, the wording that replaces it in a code block, and the record name of the successor that holds it;
- where the change invalidates no sentence, says so in place of that part. Say 'This change does not invalidate standing records'
- marks a title or a word not yet agreed by '(candidate)' after it;
- ends by asking for the record keeper's answer. Say 'Agree, revise, defer or abandon?'

When the proposal is shown again after a revision added a successor for an invalidated sentence that was not shown before, the reply opens instead by naming that sentence and the successor added for it, and marks that successor '(added)' after its record name; the rest is as when it is shown. Say 'This change also invalidates a sentence of [citation of its record], which was not shown before. [record name of the successor] is added to hold its replacement.'

Each citation in it is written as `F-20261028-1mkt: The agent cites a record` has it.

Example, at `Agree to a proposal §2`, for a proposal of one record that invalidates no sentence:

    This change proposes one record.

    `BR-20261203-k7qd: A retired record names why it no longer holds` (candidate)

    The proposal, with each record's text, is in proposals/trf-14.json.

    This change does not invalidate standing records

    Agree, revise, defer or abandon?
```

Edges: (record) cites UC-20261202-h0xd §3; (record) cites UC-20261202-kcn4 §2; (record) cites F-20261028-1mkt; (record) uses UL-20261028-wm45; (record) uses UL-20261128-yyb8; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-aycy; (record) uses UL-20261015-qzvs; (record) uses UL-20261202-za86

### `UI-20261202-nw6q: The reply that tells the record keeper a record no longer stands` (UI)

Supersedes: UI-20261128-63jj

What differs: The Presents line for `Validate a proposal against the standing records §1a1` reads "supersedes or retires"; "stamp" is "version" ("by its version", "[version]"). Citations repointed; USES Version.

```
Presents `UC-20261202-gwsw §6a2: Create a proposal` and `UC-20261202-n46e §1a1: Validate a proposal against the standing records`:
- `Create a proposal §6a2`: a record the proposal supersedes no longer stands when the record is proposed
- `Validate a proposal against the standing records §1a1`: a record the proposal supersedes or retires no longer stands once it is proposed

The reply names the record that no longer stands, by its record name, and the change that took it out of standing, by its version, with the record name of each record that change wrote in its place, or the word retired. It makes plain that the cause is that other change, and what became of the record keeper's own. Say '[record name] was superseded by [record name of each successor] in the change of [version].' or, for a retired record, '[record name] was retired in the change of [version].' At `Create a proposal §6a2`, then say 'The records are as they were.' At `Validate a proposal against the standing records §1a1`, then say 'Your change is left as it was proposed.'

Both end with the step the work goes back to, by its citation; at `Validate a proposal against the standing records §1a1` that step is the first of `Revise a proposal`. Say 'Back to [citation of the step].'

Each citation in it is written as `F-20261028-1mkt: The agent cites a record` has it.

Example, at `Create a proposal §6a2`:

    `ADR-20261128-jkhk: Serve the records service over HTTP` was superseded by `ADR-20261203-m3vt: Serve the records service over HTTP and MCP` in the change of 2026-12-03T09:58:01.204117350Z. The records are as they were.

    Back to `UC-20261202-gwsw §3: Create a proposal`.
```

Edges: (record) cites UC-20261202-gwsw §3, §6a2; (record) cites UC-20261202-n46e §1a1; (record) cites UC-20261202-htdx §1; (record) cites BR-20261202-73pr; (record) cites F-20261028-1mkt; (record) uses UL-20261028-wm45; (record) uses UL-20261015-aycy; (record) uses UL-20261015-b7wy; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-t5vd; (record) uses UL-20261202-za86; (record) uses UL-20261202-vjda

### `UI-20261202-q1rx: The reply that tells the record keeper an invalidated sentence has no successor` (UI)

Supersedes: UI-20261128-6q7r

What differs: Text word for word except the repointed citations.

```
Presents `UC-20261202-n46e §2a1: Validate a proposal against the standing records`:
- `Validate a proposal against the standing records §2a1`: a sentence the proposal invalidates has no successor in it

The reply names the record that holds the invalidated sentence, by the citation of its record, and quotes the sentence exactly in a code block. It ends with the step the work goes on at, which is the first of `Revise a proposal`. Say 'This proposal invalidates a sentence of [citation of its record], and holds no successor for it:', then the sentence, then 'Revise the proposal to add its replacement.'

Each citation in it is written as `F-20261028-1mkt: The agent cites a record` has it.

Example, at `Validate a proposal against the standing records §2a1`:

    This proposal invalidates a sentence of `ADR-20261015-q54w §Context: The agent speaks in the ubiquitous language`, and holds no successor for it:
    ```
    The record keeper and the system meet through the agent.
    ```
    Revise the proposal to add its replacement.
```

Edges: (record) cites UC-20261202-n46e §2a1; (record) cites UC-20261202-htdx §1; (record) cites F-20261028-1mkt; (record) uses UL-20261028-wm45; (record) uses UL-20261015-aycy; (record) uses UL-20261128-yyb8; (record) uses UL-20261202-za86

### `UI-20261202-q8av: The reply that tells the record keeper the proposal is already accepted or abandoned` (UI)

Supersedes: UI-20261128-7qsn

What differs: Title, Presents line, body and example name the proposal, not a record of it (candidate wording); "stamp" is "version". Edges: CITES the proposal-moves rule in place of `BR-20261128-xzqx`; USES the proposal context's Accepted and Abandoned in place of the record's, Version, and no longer `UL-20261028-wm45: Record name`.

```
Presents `UC-20261202-n0rm §2a: Abandon a proposal`:
- `Abandon a proposal §2a`: a write rule refuses the abandonment because the proposal is already accepted or abandoned

The reply names the proposal by its identifier and its title, says which of the two it is, and names the change that made it so, by its version, then says what became of the records. Say '[identifier and title of the proposal] was [accepted | abandoned] in the change of [version].' and 'The records are as they were.'

Each citation in it is written as `F-20261028-1mkt: The agent cites a record` has it.

Example, at `Abandon a proposal §2a`:

    `TRF-14: Define a quote` was accepted in the change of 2026-12-03T09:58:01.204117350Z.
    The records are as they were.
```

Edges: (record) cites UC-20261202-n0rm §2a; (record) cites F-20261028-1mkt; (record) uses UL-20261202-za86; (record) cites BR-20261202-f4mf; (record) uses UL-20261202-6rs9; (record) uses UL-20261202-71v4; (record) uses UL-20261202-vjda

### `UI-20261202-rce8: The reply that tells the record keeper why a write rule refused a change` (UI)

Supersedes: UI-20261128-ekje

What differs: Text word for word except the repointed citations.

```
Presents `UC-20261202-gwsw §6b1: Create a proposal`, `UC-20261202-htdx §4b1: Revise a proposal` and `UC-20261202-kcn4 §5b1: Agree to a proposal`:
- `Create a proposal §6b1`: a write rule refuses the proposal
- `Revise a proposal §4b1`: a write rule refuses the revision
- `Agree to a proposal §5b1`: a write rule refuses the acceptance

The reply gives, for each rule that refused, the rule by the record name of the business rule it holds, then each thing it found, one to a line, each record by its record name and each section by its citation. Say '[record name of the business rule] refuses this change:' and, for each finding, '- [what the rule found]'.

It then says what became of the change, and ends with the step the work goes back to, by its citation; at `Agree to a proposal §5b1` that step is the first of `Revise a proposal`. At `Create a proposal §6b1`, say 'The records are as they were. Back to [citation of the step].' At `Revise a proposal §4b1` and `Agree to a proposal §5b1`, say 'The change is left as it was proposed. Back to [citation of the step].'

Each citation in it is written as `F-20261028-1mkt: The agent cites a record` has it.

Example, at `Create a proposal §6b1`, for one rule and one finding:

    `BR-20261202-ar64: No citation joins a missing record or section` refuses this change:
    - `UI-20261203-r7tw: The reply that lists a term's uses` cites `UW-20261014-svb1 §7: Rename a term`, which has no step 7.

    The records are as they were. Back to `UC-20261202-gwsw §4: Create a proposal`.
```

Edges: (record) cites UC-20261202-gwsw §4, §6b1; (record) cites UC-20261202-htdx §1, §2, §4b1; (record) cites UC-20261202-kcn4 §5b1; (record) cites F-20261028-1mkt; (record) uses UL-20261028-wm45; (record) uses UL-20261015-aycy

## Invalidated sentences

Standing records only, quoted exactly as the records database holds them (read 2026-12-02); withdrawn records, plans and knowledge-base entries are left as written (`BR-20261128-h8h7: Withdrawn records, abandoned records and plans hold no invalidated sentence`). Each item names the record of this change that invalidates it and the successor that holds the replacement. None is written before the record keeper agrees.

Count: 19 items. Items 1-15 and 19 are replaced by successors in this change; items 16-18 are the migration's departures, which stand as written (settled, record keeper, 2026-12-02). Thirteen more records are superseded for their citations or uses alone (listed after the items).

1. `ADR-20261026-77gd §Decision: Identify a record by the date it was drafted and four random characters`, invalidated by `ADR-20261202-00dr: Number each kind of record, and proposals, from a sequence of its own that the service draws`:
   ```
   We will give each record the identifier =<PREFIX>-<YYYYMMDD>-<xxxx>=: its
   category's prefix, the UTC date it was drafted, and four characters of
   lowercase Crockford base32, =0123456789abcdefghjkmnpqrstvwxyz=, drawn by a
   command the agent runs. A record's file is named by its lowercased
   identifier, a hyphen and its slug.
   ```
   Replacement: the record is superseded as a whole.
2. `ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own`, invalidated by the identifier ADR, `ADR-20261202-09ta: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` and `UL-20261202-vjda: Version`. §Consequences:
   ```
   No change node and no second numbering is kept, so a change carries
   nothing of its own beyond its stamp: who sent it, and why, is recorded
   nowhere, which we accept.
   ```
   Replacement, in `ADR-20261202-0hh9 §Consequences: Write each record change to the records database under a version of its own`:
   ```
   No change node is kept, so a change carries nothing of its own beyond its
   version, and who sent it is recorded nowhere, which we accept.

   Records and proposals are numbered beside the versions, each from a sequence
   of its own. People name a change by the proposal it made, revised, agreed to
   or abandoned, as they name a pull request, and a proposal's title and its
   reasons for retiring are what the records say of why.
   ```
   Its title, Decision and Consequences say "version" for "stamp"; "A stamp is the version of the records, and the point of the records is a stamp." reads "The version of the latest change is the version of the records, and the point of the records a read names is a version."; its Context's "The record this one replaces wrote each record change as one commit" reads "Each record change was once written as one commit", and "the sentences it falsifies" reads "the sentences it invalidates".
3. `ADR-20261128-6w7y: Instruct the record keeper's LLM agent through skills`, invalidated by the identifier ADR at §Consequences, and by the record keeper's correction (the ADR is about skills only) at its title, §Context and §Decision:
   ```
   the decision that a command draw each identifier the second.
   ```
   ```
   We will ship what the recs files do as skills that instruct the LLM agent
   the record keeper runs, with recs-db as that agent's way to the records.
   ```
   Replacement, in `ADR-20261202-3j3g: Ship the recs files as skills`: "the decision that the service draw each identifier's number the second."; Decision "We will ship what the recs files do as skills."; the Context's options are the ways to ship what the recs files do, and the agent the record keeper works through is stated as a fact.
4. `ADR-20261015-dytn §Decision: Each term is a record of its own`, invalidated by the record keeper's decision of 2026-12-02 (bounded contexts as BC records):
   ```
   We will keep each term, and each bounded context, as a ubiquitous language
   record with a UL identifier, in a file of its own and titled with the term. The
   projection lists the terms grouped under their bounded contexts.
   ```
   Replacement, in `ADR-20261202-tce7 §Decision: Each term and each bounded context is a record of its own`:
   ```
   We will keep each term as a ubiquitous language record, and each bounded
   context as a record of its own kind, prefix BC, and link each term to its
   bounded context by an edge. The ubiquitous language projection lists the
   terms grouped under their bounded contexts.
   ```
   Its stale sentences go with it ("in a file of its own", "The ubiquitous language takes as many files as it has terms.", "A rename that keeps a term's meaning is a clarification of its title.", and its citations of the superseded `ADR-20261015-nz3v`).
5. `UL-20261015-kw4q: Record management` and `UL-20261015-1phg: Record realization`, bounded contexts held as UL records, invalidated by item 4's successor; the second also by the rename of realization to reification:
   ```
   The bounded context of record changes and of sweeping words through a
   project.
   ```
   ```
   The bounded context of taking a project from brainstorming to a realization
   of its records, and of checking that realization against them.
   ```
   Replacement: `BC-20261202-rngh: Record management`, word for word, and `BC-20261202-s3d6: Record reification`, "realization" read "reification".
6. The precondition of `UC-20261128-d79g: Review a proposal`, `UC-20261128-pswg: Revise a proposal`, `UC-20261128-4wsa: Agree to a proposal`, `UC-20261128-va65: Abandon a proposal` and `UC-20261128-e9d1: Validate a proposal against the standing records`, invalidated by the proposal-node ADR (a proposal that retires an accepted record holds a record that is not proposed):
   ```
   Every record of the proposal is proposed.
   ```
   Replacement, in each successor (`UC-20261202-h0xd`, `UC-20261202-htdx`, `UC-20261202-kcn4`, `UC-20261202-n0rm`, `UC-20261202-n46e`): `The proposal is open.`
7. `UC-20261128-4wsa: Agree to a proposal`, invalidated by the proposal-node ADR, `BR-20261202-74at: A proposal retires only a standing record`, `BR-20261202-g8p7: A proposal's records rest only on standing records and on one another` and the record keeper's answer to Q13:
   - Success guarantee: `Every record of the proposal stands, and every record it supersedes is superseded, in one record change.` Replacement: `The proposal is Accepted: every record it proposes stands, every record it supersedes is superseded and every record it retires is retired, in one record change.`
   - §3c: `3c. The record keeper defers: the use case fails; the proposal stays proposed.` Replacement: `3c. The record keeper defers: the use case fails; the proposal stays open.`
   - §5a: `5a. A record the proposal supersedes no longer stands:` Replacement: `5a. A record the proposal supersedes or retires no longer stands:`
   - Added: steps 6 and 7, extensions 5c (5c1-5c3) and 6a, and the Business rules lines for 5a1, 5b1 and 5c1. See `UC-20261202-kcn4` in full.
8. `UC-20261128-d79g §4c: Review a proposal`: `4c. The record keeper defers: the use case succeeds; the proposal stays proposed.` Replacement: `4c. The record keeper defers: the use case succeeds; the proposal stays open.` (agreed wording, one word changed).
9. `UC-20261128-va65: Abandon a proposal`, invalidated by the proposal-node ADR and `UL-20261202-71v4: Abandoned`:
   - Success guarantee: `Every record of the proposal is Abandoned.` Replacement: `The proposal and every record it proposes are Abandoned; every record it would retire still stands.`
   - §2: `2. The recs files mark every record of the proposal Abandoned.` Replacement: `2. The recs files mark the proposal and every record it proposes Abandoned.`
   - Business rules, 2a: adds `BR-20261202-f4mf: A proposal is accepted or abandoned once`.
10. `UC-20261128-pswg: Revise a proposal`, invalidated by `BR-20261202-fkdw: A record a revision removes from its proposal is abandoned`, `BR-20261202-74at` and `BR-20261202-g84g: A proposed record belongs to one proposal`:
    - §4a: `4a. A record the proposal supersedes no longer stands:` Replacement: `4a. A record the proposal supersedes or retires no longer stands:`
    - No extension says what becomes of a record a revision removes. Added: `4c. The revision removes a record from the proposal: the recs files mark that record Abandoned; the use case succeeds.`
    - Business rules: 4a1 adds `A proposal retires only a standing record`; 4b1 adds `A proposed record belongs to one proposal` and `A proposal's records rest only on standing records and on one another`; 4c is new.
11. `UC-20261128-e9d1 §1, §1a: Validate a proposal against the standing records`:
    ```
    1. The agent validates that each record the proposal supersedes still stands.
    1a. A record the proposal supersedes no longer stands:
    ```
    Replacement: `1. The agent validates that each record the proposal supersedes or retires still stands.` and `1a. A record the proposal supersedes or retires no longer stands:`; Business rules 1a1 adds `A proposal retires only a standing record`.
12. `UC-20261128-gbqx: Create a proposal`, Business rules at 6b1, invalidated by `A proposed record belongs to one proposal`, `A proposal's records rest only on standing records and on one another` and `BR-20261202-w20k: A proposal has a title`, each refused at §6b. Replacement: the three are added to the 6b1 line; the steps are word for word.
13. `UI-20261128-5qtt: The reply that shows a proposal`, invalidated by the review file (`rework.org`, 2026-12-01, a feature built under `ADR-20261202-0v53: Send each record change as its smallest unique representation`):
    ```
    - gives each proposed record by its record name, then its text exactly as the records database holds it, in a code block;
    ```
    Replacement (candidate; "to start with", the conversation about this record still to have):
    ```
    - gives each proposed record by its record name;
    - then gives the path of the file recs-db wrote with the proposal and each record's text. Say 'The proposal, with each record's text, is in [path].'
    ```
14. `UI-20261128-7qsn: The reply that tells the record keeper a record of the proposal is already accepted or abandoned`, invalidated by `BR-20261202-f4mf: A proposal is accepted or abandoned once`:
    ```
    - `Abandon a proposal §2a`: a write rule refuses the abandonment because a record of the proposal is already accepted or abandoned

    The reply names the record by its record name, says which of the two it is, and names the change that made it so, by its stamp, then says what became of the records. Say '[record name] was [accepted | abandoned] in the change of [stamp].' and 'The records are as they were.'
    ```
    Replacement (candidate), in `UI-20261202-q8av: The reply that tells the record keeper the proposal is already accepted or abandoned`:
    ```
    - `Abandon a proposal §2a`: a write rule refuses the abandonment because the proposal is already accepted or abandoned

    The reply names the proposal by its identifier and its title, says which of the two it is, and names the change that made it so, by its version, then says what became of the records. Say '[identifier and title of the proposal] was [accepted | abandoned] in the change of [version].' and 'The records are as they were.'
    ```
15. "Stamp" in `ADR-20261128-szsy`, `ADR-20261128-4smt` and `UI-20261128-63jj: The reply that tells the record keeper a record no longer stands`, invalidated by `UL-20261202-vjda: Version` (the word is "version"). Replacement: "version" for every "stamp", "versions" for every "stamps", in `ADR-20261202-3v8t: Take each record change's version from Relate's clock, through one clock node`, `ADR-20261202-3yct: Pass each version between the service and its clients as a string, to the nanosecond` and `UI-20261202-nw6q`, titles included.
16. `ADR-20261128-zvqv: Every change to an accepted record supersedes it`, which the migration departs from once (`ADR-20261202-2ay3: Migrate the records once: renumber each record in place, and write a node for each past proposal at its own versions`):
    ```
    We will make every change to an accepted record, its title and its wording
    included, as a new record that supersedes it, and never edit an accepted
    record.
    ```
    ```
    An accepted record never changes once written, and its status is the only
    thing about it that changes. Every accepted record the project has had stays
    readable, beside what replaced it, and a citation of one reads as it did when
    it was written.
    ```
    Verdict: stands as written; the migration ADR names the departure and says it is no precedent (settled, record keeper, 2026-12-02).
17. `ADR-20261128-agq7 §Context, §Consequences: Keep the history of the records as the time each record was written and a node for each status change`, departed from by the same migration:
    ```
    An accepted record never changes once written, and its status is the
    only thing about it that changes.
    ```
    ```
    an accepted record and its statuses are read back
    exactly as they stood.
    ```
    Verdict: stands as written, as item 16 (settled).
18. `ADR-20261202-3v8t §Decision: Take each record change's version from Relate's clock, through one clock node` (the decision of `szsy`, carried over), departed from by the migration's past versions:
    ```
    We will take each record change's version from =datetime.statement()= in the
    change's own transaction, through one clock node that holds the last version:
    ```
    Verdict: stands as written, as item 16 (settled).
19. `UL-20261128-s1m6: Record change`, invalidated by `UL-20261202-vjda: Version`:
    ```
    Proposing, revising, accepting, abandoning, superseding or retiring a record, written under one stamp.
    ```
    Replacement, in `UL-20261202-x1rd: Record change`: `Proposing, revising, accepting, abandoning, superseding or retiring a record, written under one version.` Its cascade adds five records (below).

Superseded for their citations alone, text word for word (each cites or uses a record this change supersedes; `ADR-20261128-zvqv §Consequences`, and `rework.org`'s line of 2026-12-02 for uses of terms): `UC-20261128-r2ff: Change the standing records` (CALLS from 1, 2, 2b1); `UC-20261128-ezb8: Draft a record in its category's form` and `UC-20261128-6gta: Find the sentences a proposal invalidates` (Used by); `UI-20261128-6q7r: The reply that tells the record keeper an invalidated sentence has no successor`, `UI-20261128-ekje: The reply that tells the record keeper why a write rule refused a change`; `BR-20261128-2j6n: No citation joins a missing record or section`, `BR-20261128-xzqx: Only a proposed or an accepted record changes status`, `BR-20261128-wppm: One status change per record per record change`; for their uses of `Record change` or `Agent`, `UL-20261128-2rd1: Proposal`, `UL-20261128-xstz: Agent`, `BR-20261128-h8h7: Withdrawn records, abandoned records and plans hold no invalidated sentence`, `BR-20261128-45v1: Defined words are not offered as candidates` and `BR-20261128-a7j8: New terms wait for the record keeper's agreement`. `BR-20261128-bz1d: A successor replaces only a standing record` is superseded for its citations and gains example 5.

## Checked and still true

Each hit of the stems `identif`, `random`, `retir`, `abandon`, `stamp`, `version`, `draw`, `number` and `bounded context` in the standing records outside this change (the sweep run against the store on 2026-12-02), with its verdict where it was not already obvious:

- `UL-20261026-3m08: Identifier` ("its category's prefix, then what is unique to it in that category"): true of `UC-1` and `BC-1`. Its last sentence is stale for another reason (below).
- `UL-20261015-jvrn: Term` ("defines within one bounded context"): true.
- `UL-20261128-x9mt: Abandoned` ("its identifier stays taken"): true; a sequence never draws a number twice.
- `UL-20261015-xjgm: Projection` ("in identifier order"): true; identifier order is now the order records were proposed.
- `UL-20261015-0twc: Record`, `UL-20261015-3avc: Category`, `UL-20261015-aycy: Citation`, `UL-20261028-wm45: Record name`, `UL-20261028-tk52: Reference`: say only that a record has an identifier and a prefix.
- `UL-20261128-2rd1: Proposal`: unchanged in meaning; whether it moves into the proposal context is settled word by word (held).
- `BR-20261128-xzqx §3` (carried word for word into `BR-20261202-dewm`): "When Ola retires it / Then its status moves to Retired": retiring is the user goal, which ends Retired at the agreement.
- `BR-20261128-wppm §2` (carried into `BR-20261202-ew84`): "proposes it and accepts it in one record change" is still refused.
- `BR-20261128-qmrt: A concept goes by one term`: the two Accepted and the two Abandoned are two concepts each, one term in each bounded context.
- `ADR-20261128-dwfj §Context` ("an identifier has its category's form and is unique"), `ADR-20261128-zvqv §Consequences` ("takes a new identifier"), `ADR-20261128-0x9q §Context` (the org files of the past, as history), `ADR-20261015-engp`: true.
- `ADR-20261128-agq7 §Context` ("stamps no node with the commit that wrote it"): the verb, of Relate; no record change's version is meant.
- `ADR-20261128-dwfj`, `ADR-20261128-2r7w` ("version" of software): the Record reification sense (record keeper, 2026-12-02), and true.
- `F-20261015-wxwj`, `F-20261027-v2mt`, `UW-20261014-zb7e` ("When a retirement is agreed…"): consistent with a retirement that takes effect at agreement; they are the supersede-and-retire draft's to replace.

## Found, not this change's

- `UL-20261026-3m08: Identifier` and `UL-20261028-chtt: Title` still speak of a record's file, heading and projection line, stale since records live in the store (change 1).
- The store holds no bounded context of any standing term: `mix recs.load_org` loaded the UL records without the projection headings `docs/` grouped them under (`Record management` and `Record realization`). The migration restores it (Q15 (a)); Q16 is the terms it never held.
- `check citations` reports 21 lines after this change, all outside it: the `nz3v` citation of `ADR-20261026-y9zt`, the citations of `UW-20261014-8c8f`, and USES edges to `UL-20261015-4pyj` and `UL-20261015-3h0t` from `0x9q`, `2r7w`, `agq7`, `bt47`, `dpfk`, `dwfj`, `jkhk` and `zvqv`. With the term-lineage rule withdrawn, each needs a successor.
- `skills/recs-writing-records/SKILL.md` and the installed seed still tell the agent to draw an identifier by a command, and AGENTS.md shows dated identifiers and puts the bounded contexts in the vision. Left behind, as the reification is, for the skill change after the service change.

## Dry run

Run 2026-12-02 on a fresh throwaway store in the session's scratchpad; the standing store (served on port 4790) was not written, and afterwards still held no record dated 20261202. Loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` ("no refusals"). The service ran against it with `RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_STORE=<scratch>/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 mix run --no-halt`, and each command ran from `recs_db/` with `RECS_SERVICE=http://127.0.0.1:4797 ./recs-db`. Replayed in order, each exit 0: `ul-abandoned.json` proposed and accepted; `change-1-records-in-relate.json` proposed and its seven records accepted; `change-2-history-in-the-graph.json` proposed and its five accepted; `ADR-20261015-p3cx` retired with change 3's reason; `ul-invalidated-sentence.json` proposed and accepted; `change-the-standing-records.json` proposed and its 28 accepted. The replayed store's projections and `check citations` matched the standing store's line for line.

The service still refuses the bounded context records and their edges, so the change was checked whole, then proposed and accepted without them: the 42 other records, with every edge to a BC record and every BELONGS_TO edge taken out (a copy in the scratchpad; `proposal-node.json` keeps them).

```
== check citations, before: exit 1 (28 lines)
identical to the standing store's
== check form proposal-node.json (all 45)
The change is malformed:
  ops[9].record.kind: one of UC, BR, DD, IO, UI, PERF, SG, UL, ADR, F, UW, MSG
  ops[10].record.kind: one of UC, BR, DD, IO, UI, PERF, SG, UL, ADR, F, UW, MSG
  ops[11].record.kind: one of UC, BR, DD, IO, UI, PERF, SG, UL, ADR, F, UW, MSG
  ops[12].record.cites[3].rel: one of CITES, USES, CALLS, IMPORTS
  ops[13].record.cites[2].rel: one of CITES, USES, CALLS, IMPORTS
  ops[14].record.cites[2].rel: one of CITES, USES, CALLS, IMPORTS
  ops[15].record.cites[6].rel: one of CITES, USES, CALLS, IMPORTS
  ops[16].record.cites[2].rel: one of CITES, USES, CALLS, IMPORTS
  ops[17].record.cites[3].rel: one of CITES, USES, CALLS, IMPORTS
exit 1
== check form, the 42 without BC records and BELONGS_TO edges
The change would be applied; nothing was written.
exit 0
== propose, then accept the 42
Applied at 2026-12-02T20:16:58.746725868Z
exit 0
Applied at 2026-12-02T20:16:59.076892238Z
exit 0
== check citations, after: exit 1 (21 lines)
-- gone:
ADR-20261015-dytn: Each term is a record of its own, at Context, cites ADR-20261015-nz3v: A changed decision is a new record that supersedes the old (Superseded; superseded by ADR-20261128-zvqv)
ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own, at Consequences, cites UL-20261015-4pyj: Record change (Superseded; superseded by UL-20261128-s1m6)
ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own, at Context, cites UL-20261015-4pyj: Record change (Superseded; superseded by UL-20261128-s1m6)
ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own, at Context, cites UL-20261015-wsw6: Falsified sentence (Superseded; superseded by UL-20261128-yyb8)
ADR-20261128-qd7w: Write each record change to the records database under one stamp of its own, at Decision, cites UL-20261015-4pyj: Record change (Superseded; superseded by UL-20261128-s1m6)
ADR-20261128-szsy: Take each record change's stamp from Relate's clock, through one clock node, at Context, cites UL-20261015-4pyj: Record change (Superseded; superseded by UL-20261128-s1m6)
ADR-20261128-szsy: Take each record change's stamp from Relate's clock, through one clock node, at Decision, cites UL-20261015-4pyj: Record change (Superseded; superseded by UL-20261128-s1m6)
-- added:
== lineage UL-20261128-s1m6
Supersedes:
  UL-20261015-4pyj: Record change (Superseded)
Superseded by:
  UL-20261202-x1rd: Record change (Accepted)
== lineage UL-20261128-2rd1
Superseded by:
  UL-20261202-za86: Proposal (Accepted)
== lineage UL-20261128-xstz
Supersedes:
  UL-20261015-3h0t: Agent (Superseded)
Superseded by:
  UL-20261202-zd85: Agent (Accepted)
== uses UL-20261128-s1m6
== uses UL-20261128-2rd1
== uses UL-20261128-xstz
```

The versions are the throwaway store's. What it shows:
- **Service card.** The service takes no BC record (`change.ex` `@kinds` lists no BC) and no edge but CITES, USES, CALLS and IMPORTS (`@rels`): ops 9-11 are the three bounded contexts, ops 12-17 the BELONGS_TO edges of `Accepted`, `Abandoned`, `Version`, `Record change`, `Proposal` and `Agent`. `identifier_form` reads the prefix from the record's kind, so BC passes it once the kind is listed.
- No record of the 42 cites or uses a record that does not stand once it is accepted: `check citations` adds no line, and nothing standing uses `Record change`, `Proposal` or `Agent` as they were. The seven lines it drops are the stale citation of `dytn` and the stale uses of `qd7w` and `szsy`. Under `BR-20261202-g8p7` as it will be enforced, this change would itself be accepted.
- The service run was today's: proposal nodes, sequences, handles and the new write rules do not exist yet, so the dry run shows the records are well formed and well joined, not that the service enforces them.

The service was stopped by its pid; no `relate serve` or `mix run` on the throwaway store was left.

## Q15, answered

The record keeper chose (a) (2026-12-02): the migration writes each standing term's edge to its bounded context in place, from the grouping `docs/` held, a departure `ADR-20261202-2ay3` names. Linking them by successors would have reached 54 of the 95 standing records.

## Q16, framed

We are in `UC-20261202-n4ej §2a: Draft a record in its category's form`, where the agent drafts a term into a proposal.
- §2a: the record needs a term the ubiquitous language does not define

`ADR-20261202-tce7 §Decision: Each term and each bounded context is a record of its own`
- §Decision: each term is linked to its bounded context by an edge

`ADR-20261202-2ay3 §Decision: Migrate the records once: renumber each record in place, and write a node for each past proposal at its own versions`
- §Decision: the migration links each standing term to the bounded context the old projection grouped it under

`rework.org` "Actors" (2026-12-01): which other words move into the proposal context (Proposal, Record change, Invalidated sentence, revise, defer, agree…) is settled word by word.

The situation: six terms were written after `docs/` was last kept, so the grouping the migration restores holds none of them. Four supersede terms `docs/` grouped under Record management: `Record change` (after `UL-20261015-4pyj`), `Agent` (after `UL-20261015-3h0t`), `UL-20261128-x9mt: Abandoned` (after `UL-20261015-fdb5: Rejected`) and `UL-20261128-yyb8: Invalidated sentence` (after `UL-20261015-wsw6: Falsified sentence`). `Proposal` and `UL-20261128-h0vf: Recs files` supersede nothing. `Record change`, `Agent` and `Proposal` are re-issued in this change, so each needs its edge now.

```
The one where Mara reads the proposal context after the migration
Rule: Each term is linked to its bounded context by an edge.
Given "Accepted" and "Abandoned" of a proposal are linked to "Proposal context"
  And "Proposal", "Record change", "Agent", "Abandoned" of a record, "Invalidated sentence" and "Recs files" were written after docs/ was last kept
  And the options are:
      (a) each is linked to the bounded context of the term it superseded; "Proposal" and "Recs files", which supersede none, to "Record management"
      (b) as (a), but "Proposal" is linked to "Proposal context"
      (c) none is linked until the record keeper places it, word by word; this change carries no edge for its three
When Mara asks the ubiquitous language projection for "Proposal context"
Then (a) she reads "Accepted" and "Abandoned"; "Proposal" is under "Record management", with the other five
   | (b) she reads "Accepted", "Abandoned" and "Proposal"; the other five are under "Record management"
   | (c) she reads "Accepted" and "Abandoned"; the six are under no bounded context, and the projection cannot list them, until each is placed
```

Question: at the Then, (a), (b) or (c)?

Recommendation: (b). A term's bounded context is part of what it means, and a successor carries its predecessor's meaning unless it says otherwise, so the four with a predecessor go where it was. `Proposal` is the thing the proposal context exists for: its own `Accepted` and `Abandoned` are statuses of a proposal, and a proposal context without `Proposal` defines its statuses but not what has them. `Recs files` names the whole of what keeps the records, and sits with the record changes it serves. (c) leaves six terms the projection cannot list. The draft is written under (b): `UL-20261202-za86: Proposal` carries its edge to the proposal context, marked "pending Q16"; `Record change` and `Agent` carry theirs to Record management. Under (a) or (b), `ADR-20261202-2ay3 §Decision` gains "and each term written since by the bounded context of the term it superseded, or Record management where it superseded none" (with (b)'s exception for `Proposal` already written here); it is not drafted until the answer.

## Candidate words awaiting agreement

None is written into a standing record before the record keeper agrees to it. Every title of this change is a candidate, except "Ship the recs files as skills" (agreed) and the titles carried over word for word by the successors that keep them.

- `Version`'s definition, "The time a record change is written, shared by every record and status change in it." (the record keeper's sentence, made a definition).
- The definitions of `BC-20261202-rjt8: Proposal context` ("The bounded context of making, revising, agreeing to and abandoning proposals.") and `BC-20261202-s3d6: Record reification`, and the definitions of the proposal context's `Accepted` and `Abandoned`.
- BELONGS_TO, the name of the edge from a term to its bounded context; `Proposal`'s edge to the proposal context (pending Q16).
- The titles in the version's words: `Write each record change to the records database under a version of its own`, `Take each record change's version from Relate's clock, through one clock node`, `Pass each version between the service and its clients as a string, to the nanosecond`; and `Migrate the records once: renumber each record in place, and write a node for each past proposal at its own versions`.
- `Send each record change as its smallest unique representation` (the constraint's wording is the record keeper's).
- `Each term and each bounded context is a record of its own`.
- "open", of a proposal with no status yet (from `rework.org`'s "open proposals"; not a UL record).
- "handle", for the name a draft gives a new record before the service draws its number (`ADR-20261202-00dr §Consequences`).
- "identifier and title of the proposal", until a word for a proposal's identifier and title together is agreed (`UI-20261202-q8av`).
- "what now needs attention" (`Agree to a proposal §7`; the record keeper's phrase in `rework.org`).
- The new Say line of `UI-20261202-nw1z`, "The proposal, with each record's text, is in [path].", and the new title, Presents line and Say line of `UI-20261202-q8av`.
- The titles of the new business rules, `A proposal has a title` among them.
