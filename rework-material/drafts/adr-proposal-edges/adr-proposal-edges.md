# Proposal: a proposal's records have edges only to standing records and one another (accepted)

Accepted (record keeper, 2026-12-04) into the records database: proposed at version 2026-12-04T23:17:58.882226781Z, accepted at version 2026-12-04T23:17:59.202020323Z, the 29 records of `adr-proposal-edges.json`. `check citations` stayed at 8 lines. What follows is the draft as it was agreed.

Draft, 2026-12-04, of one decision (record keeper, 2026-12-04, `rework.org` line 60): "`ADR-20261203-y5p4 §Consequences` takes a successor saying a proposal's records "have edges only to" standing records and one another, in a proposal of its own after it (record keeper, 2026-12-04, over leaving it true but narrower)", read with the decision of 2026-12-03 in the same paragraph: "A record of a proposal has edges, every kind but supersede, only to standing records and records of its own proposal", and with `BR-20261203-5x6q: A proposal's records rest only on standing records and on one another`, whose rule reads "Leaving out each edge from a record to a record it supersedes, a record of a proposal has edges only to standing records and records of its own proposal."

Nothing here stands: the records are in `adr-proposal-edges.json`, proposed and accepted only on a throwaway store. `adr-proposal-edges-generator.py` wrote them from the standing store of 2026-12-04 (`recs-db --json show` of each record it supersedes), with the form reader `parts.py` from `../ul-four-terms/`. `recs-db check form` of the JSON against the standing store (port 4790) passes: "The change would be applied; nothing was written."

## Reading guide

- `adr-proposal-edges.json`: 29 records. The successor of `ADR-20261203-y5p4: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`, with one sentence of §Consequences changed; 28 records whose only change is their edges.
- This file: what is open, the successors and why, the invalidated sentences, the candidate words, the walk of the effect graph, the dry run.

## Open

No question blocks agreement: the decision settles the wording and where it goes, and `Find what a proposal changes §7` with `BR-20261204-8qcq: An updated edge goes to the successor and sections that carry what its record rests on` settle the 28 successors. Also open (one line each; not framed):

- The successor carries "one another" from the decision's own wording; the rule of `A proposal's records rest only on standing records and on one another` says "records of its own proposal". Both mean the same records; whether the ADR should read as the rule does is a wording choice for the reading (below).
- The cascade is 28 edge-only successors for one sentence, because §Decision of y5p4, which every citer cites, is cited by records that are themselves cited widely (the proposal file, the JSON form, the four proposal use cases). This is what `Find what a proposal changes §7` says; it is noted only because the size may surprise at the reading.

## The successor of the decision

| Superseded | Successor | Change |
|---|---|---|
| ADR-20261203-y5p4 Hold each proposal as a node that links the records it proposes and the accepted records it would retire | ADR-20261204-15qf (same title) | One sentence of §Consequences (below). §Consequences no longer uses `UL-20261015-aycy: Citation`, the one word for it in that section being "cite"; every other edge, §Context and §Decision are as they were. |

§Consequences, as the standing record holds it:

```
Proposals are independent: each proposed record belongs to one proposal, and
a proposal's records cite and use only standing records and one another, so
abandoning or revising one proposal never touches a record another needs. A
```

as the successor holds it:

```
Proposals are independent: each proposed record belongs to one proposal, and,
leaving out each edge from a record to a record it supersedes, a proposal's
records have edges only to standing records and one another, so abandoning or
revising one proposal never touches a record another needs. A
```

§Context and §Decision were read for "cite and use" in the narrower sense: neither says it (§Context speaks of "an edge to each record it proposes", §Decision likewise), so both are kept word for word. The title says nothing of a proposal's records' edges and is kept.

Why "leaving out each edge from a record to a record it supersedes": the decision of 2026-12-03 says "every kind but supersede", and the standing rule opens with these exact words; the ADR now says what the rule enforces.

## The edge-only successors

Each keeps the title, text, fields, parts and every other edge of the record it supersedes; the generator asserts its text is the old text exactly, that some edge of it changed, and that no record of the proposal has an edge to a record the proposal supersedes. Sections named by an edge are kept: every successor's text, and so its sections, is the old one's (`BR-20261204-8qcq`, example 1, with the step not moving). The five direct citers cite y5p4 §Decision, which the successor carries word for word, so each edge goes to `ADR-20261204-15qf §Decision`.

| Superseded | Successor | Edge updated (old record's edge → successor) |
|---|---|---|
| ADR-20261203-2nmq Migrate the records once: renumber each record and bring its citations into the categories each category points to in place, and write a node for each past proposal at its own versions | ADR-20261204-19gr | Context cites y5p4 §Decision, j74y §Decision |
| ADR-20261203-j74y Number each kind of record, and proposals, from a sequence of its own that the service draws | ADR-20261204-2p6t | Context cites y5p4 §Decision |
| ADR-20261203-vt72 Send each record change as its smallest unique representation | ADR-20261204-3ayh | Context cites y5p4 §Decision |
| DD-20261203-5ndw A retirement is the identifier of a record a proposal would retire, and the reason | DD-20261204-7vs1 | cites y5p4 §Decision; imports newa |
| DD-20261203-v66m A proposal is its title, the records it proposes and the records it would retire | DD-20261204-d1p2 | cites y5p4 §Decision; imports 5ndw, hfmb, 18ke, he72 |
| DD-20261203-hfmb A handle is a name of lowercase letters, digits and hyphens for a record a proposal proposes | DD-20261204-a5np | cites j74y §Consequences |
| DD-20261203-newa An identifier is a record's category and a number from that category's own sequence | DD-20261204-bg1a | v1 cites j74y §Decision |
| DD-20261203-18ke An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports | DD-20261204-6wqv | imports hfmb, newa |
| DD-20261203-he72 A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges | DD-20261204-9p6y | imports hfmb, 18ke |
| IO-20261203-cv30 A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason | IO-20261204-f7p1 | cites j74y §Decision, §Consequences; vt72 §Decision, §Consequences; ptjt |
| IO-20261203-ne4j The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle | IO-20261204-gcr3 | cites j74y §Decision; cv30; y7ak |
| IO-20261203-ptjt A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text | IO-20261204-gd6k | cites j74y §Consequences; vt72 §Decision |
| IO-20261203-n5p8 A revision file names its proposal and holds only the records and retirements it replaces, adds or removes | IO-20261204-fkka | cites vt72 §Context, §Consequences; cv30; ptjt |
| IO-20261203-y7ak A proposal is sent to the service as one JSON object of its title, its records and its retirements | IO-20261204-h318 | cites vt72 §Decision, §Consequences; 5ndw; v66m; hfmb; newa; cv30; ptjt; 18ke; he72 |
| IO-20261203-7f22 A review file holds the proposal's name and status, each record's text and each retirement's reason | IO-20261204-f3ky | cites ptjt |
| BR-20261203-m1r8 One status change per record per record change | BR-20261204-425a | cites v66m §v4 |
| BR-20261203-qbmq A proposal has a title | BR-20261204-69jk | cites v66m §v1; cv30; 7f22 |
| BR-20261203-gkr6 A term belongs to one bounded context | BR-20261204-3wbe | cites he72 §v4 |
| BR-20261203-phz1 A record a revision removes from its proposal is abandoned | BR-20261204-66qx | cites n5p8 |
| UI-20261204-e8m4 The reply that shows a proposal | UI-20261204-jcbd | cites 7f22 |
| UC-20261203-fhv3 Abandon a proposal | UC-20261204-h6dt | 2a cites m1r8 |
| UC-20261204-y8p5 Create a proposal | UC-20261204-j5a3 | 6 cites cv30, y7ak; 6b1 cites m1r8, qbmq; 3a2 calls zs2h |
| UC-20261204-zs2h Supersede an accepted record | UC-20261204-jaef | 5 cites cv30, y7ak; 5b1 cites m1r8, qbmq |
| UC-20261204-p009 Retire an accepted record | UC-20261204-j3qn | 1a1 cites 5ndw §v1; 5 cites cv30, y7ak; 5b1 cites m1r8, qbmq; 3a2 calls zs2h |
| UC-20261204-ky5x Revise a proposal | UC-20261204-j36c | 4 cites n5p8; 4c cites phz1 |
| UC-20261204-j6j5 Review a proposal | UC-20261204-h940 | 3 cites 7f22, e8m4; 4 calls jz3w; 4a calls ky5x; 4b calls fhv3 |
| UC-20261204-jz3w Agree to a proposal | UC-20261204-hq4t | 2 cites e8m4; 5b1 cites m1r8; 3a, 4a1, 5b2, 5c3 call ky5x; 3b calls fhv3 |
| UC-20261204-j8yx Change the standing records | UC-20261204-hdbh | 1 calls y8p5; 2 calls j6j5; 2b1 calls jz3w; var 1 calls zs2h, p009 |

(Short identifiers in the third column are the records' four last characters; each edge goes to that record's successor in this table, keeping its sections.)

### Why it is shaped this way

- **One sentence, as the decision says.** The decision names the words ("have edges only to") and the section; nothing else in y5p4 says "cite and use".
- **Every citer takes a successor.** `Find what a proposal changes §7`: "the agent drafts a successor for each record that has an edge to a record the proposal supersedes or retires, updating that edge at the least"; each successor drafted is itself superseding, so its citers follow, until the walk ends at `Change the standing records`, which nothing calls.
- **A proposal of its own, after `uc-find-repoints`.** The decision: "in a proposal of its own after it".

## Invalidated sentences

Rule, written before reading the hits: a sentence is invalidated where it bounds what a proposal's records may link to by citing and using alone (so a call, an import or a term's bounded context to another open proposal's record would read as allowed); a sentence about citing or using that bounds nothing of a proposal's records stands.

Searched the 134 standing records (`--json show` of every projection on 4790) for "cite and use", "cites and uses", "cite or use", "cited and used", "citing and using", "uses or cites", "cite," and for "one another", "only standing", "another proposal", "other proposal", "own proposal", "independent":

| Hit | Verdict |
|---|---|
| `ADR-20261203-y5p4` §Consequences: "a proposal's records cite and use only standing records and one another" | **Invalidated**; replaced as above (the successor). The only hit for "cite and use" and its variants. |
| `BR-20261203-5x6q`: rule and examples | Stands: already says "has edges only to", with the supersede edge left out; its examples cite, use and call. |
| `ADR-20261203-2nmq` §Context: "Seven groups of records cited one another" | Stands: about the migration's records, not a proposal's. |
| `ADR-20261203-r04a` §Context: "Records cite one another, a citation can name the sections" | Stands: describes the graph, bounds nothing. |
| `ADR-20261203-2nmq`: "they let cite, where it means the same" | Stands: the direction table, not a proposal's records. |
| `DD-20261203-18ke` title, `UL-20261203-40yg: Edge`, `IO-20261203-ptjt`, `UI-20261204-2fg0` ("cites, uses, calls, imports or belongs to") | Stand: they list every kind of edge. |
| `BR-20261203-31qg: A proposed record belongs to one proposal` ("When Ola revises her own proposal") | Stands: belonging, not edges. |
| `BR-20261128-5hxk: Only standing records count in a decision`, and its citations in `Validate a proposal…`, `Create a proposal` | Stand: about decisions, not edges. |
| The business-rule lines of `Agree to a proposal`, `Revise a proposal`, `Retire…`, `Create…`, `Supersede…` citing `A proposal's records rest only on standing records and on one another` | Stand: they cite the rule by its title, which is unchanged. |
| `F-20261114-18sq` ("cite each other record that bears on it"), `UW-20261028-838j` 4b1 ("lists each other as open") | Stand: about framing a question; and a feature or a user workflow cannot be proposed. |

Outside the records (not this proposal's, per 8c531a4, and listed for completeness): `grep` for `y5p4` and for "cite and use" in `skills/`, `evals/`, `service/lib`, `recs_db/`, `bin/`, `AGENTS.md`, `CONTRIBUTING.md` finds nothing.

No feature or user workflow has an edge to any record superseded here, so no citation is left stale by this proposal (the generator asserts it of the whole walk).

## Candidate words awaiting agreement

No new term: the words used are `Edge`, `Proposal`, `Record`, `Standing record`, `Superseded`, each standing. To confirm at the reading (agreeing to the records as drafted confirms them):
- "have edges only to standing records and one another": the decision's words; over "records of its own proposal", the rule's.
- "leaving out each edge from a record to a record it supersedes": the rule's opening words, carried in for "every kind but supersede"; over leaving supersede edges unmentioned.
- §Consequences no longer uses `Citation`.

## The walk of the effect graph

2026-12-04, on the standing store (4790), with `recs-db --json cited-by ID --all`, standing records only, every edge but supersede, repeated on each record found until none was new (the generator repeats this walk and asserts it finds exactly the 28):
- `ADR-20261203-y5p4` ← 2nmq, j74y, vt72 (Context cites §Decision), 5ndw, v66m (cite §Decision).
- j74y ← 2nmq, hfmb, newa, cv30, ne4j, ptjt. vt72 ← cv30, n5p8, ptjt, y7ak. 5ndw ← v66m, y7ak, `Retire an accepted record` (1a1). v66m ← m1r8, qbmq, y7ak.
- hfmb ← 18ke, he72, v66m, y7ak. newa ← 18ke, 5ndw, y7ak. 18ke ← he72, v66m, y7ak. he72 ← gkr6, v66m, y7ak.
- cv30 ← qbmq, n5p8, ne4j, y7ak, Retire (5), Create (6), Supersede (5). ptjt ← 7f22, cv30, n5p8, y7ak. n5p8 ← phz1, Revise (4). y7ak ← ne4j, Retire, Create, Supersede. 7f22 ← qbmq, Review (3), e8m4.
- m1r8 ← Abandon (2a), Agree (5b1), Retire, Create, Supersede. qbmq ← Retire, Create, Supersede. phz1 ← Revise (4c). e8m4 ← Review (3), Agree (2). gkr6: no standing citer.
- Revise ← Review (4a), Agree (3a, 4a1, 5b2, 5c3). Abandon ← Review (4b), Agree (3b). Agree ← Review (4), `Change the standing records` (2b1). Supersede ← `Change the standing records` (var 1), Retire (3a2), Create (3a2). Create, Review, Retire ← `Change the standing records`; it is a summary nothing calls, and the walk ends there.
- No record found needs a change of its own beyond its edges, but y5p4.
- No proposed record is open (`projection KIND --proposed` for every kind: none).

Identifiers were drawn at random from `[0-9a-hjkmnp-tv-z]` and checked against `docs/`, `rework-material/`, `rework.org` and the standing store (`recs-db show`, in the generator): none was used.

## Dry run

Run 2026-12-04 on a fresh throwaway store in the session's scratchpad. The standing store (port 4790) was only read.
- **Store and service:** loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` ("no refusals"). Served with `RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_STORE=<scratch>/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 mix run --no-halt`. Each command ran from `recs_db/` with `RECS_SERVICE=http://127.0.0.1:4797 ./recs-db`.
- **Replay:** in order, each proposed and accepted, each exit 0: `ul-abandoned.json`, change 1, change 2; `ADR-20261015-p3cx` retired with change 3's reason; `ul-invalidated-sentence.json`, `change-the-standing-records.json`, `proposal-node.json`, `io-proposal-file.json`, `bc-business-rule.json`, `dd-proposal.json`, `edge-direction-repair.json`, `io-block.json`, `ul-four-terms.json`, `br-edge-wording.json`, `uc-write-rules.json`, `br-proposal-edges.json`, `uc-every-edge.json`, `uc-supersede-retire.json`, `uc-find-repoints.json`. Every projection (UC, UI, BR, IO, DD, ADR, UL, BC, F, UW, MSG) and `check citations` (8 lines) then matched the standing store's, byte for byte.
- **This draft (29 records):** `check form` against the standing store (4790) exit 0; on the throwaway store, `check form` exit 0, propose exit 0, accept exit 0.

```
== check citations before: exit 1 (8 lines), identical to 4790
== check citations after: exit 1 (8 lines), identical to before and to 4790
== projections after: 58 lines differ from 4790, the 29 superseded records gone and their 29 successors in
== lineage ADR-20261203-y5p4
Supersedes:
  ADR-20261202-09ta: Hold each proposal as a node that links the records it proposes and the accepted records it would retire (Superseded)
Superseded by:
  ADR-20261204-15qf: Hold each proposal as a node that links the records it proposes and the accepted records it would retire (Accepted)
== cited-by ADR-20261204-15qf
ADR-20261204-19gr: Migrate the records once: ..., at Context, cites §Decision
ADR-20261204-2p6t: Number each kind of record, and proposals, from a sequence of its own that the service draws, at Context, cites §Decision
ADR-20261204-3ayh: Send each record change as its smallest unique representation, at Context, cites §Decision
DD-20261204-7vs1: A retirement is the identifier of a record a proposal would retire, and the reason, cites §Decision
DD-20261204-d1p2: A proposal is its title, the records it proposes and the records it would retire, cites §Decision
== each of the 29 superseded records: Superseded, and no standing record has an edge to it but a supersede edge
```

The service and its Relate server were stopped by pid; nothing listened on 4797 or 17697 afterwards.

## Note on the form

The ADR's text holds no inline citation, as y5p4's does not; its citations are the edges beside the text. The 28 edge-only successors hold their predecessors' text exactly.
