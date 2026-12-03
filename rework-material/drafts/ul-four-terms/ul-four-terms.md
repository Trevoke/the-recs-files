# Proposal (3): the four terms Handle, Edge, Retirement and Invariant (accepted)

Accepted (record keeper, 2026-12-03) into the records database: proposed at version 2026-12-03T23:41:42.583530090Z, accepted at version 2026-12-03T23:41:42.945753988Z, the 65 records of `ul-four-terms.json`. Task 39 drops or retargets the 68 edit-list entries the successors carry. `check citations` went from 21 lines to 5. What follows is the draft as it was agreed.

Draft, 2026-12-03 (UTC), of the third of three proposals (`rework.org`, through bfdd977). It holds one decision, the four terms, with the successors it requires: every standing record whose text uses one of the four words takes a USES edge to it (602519a), and every record that cites a record this change supersedes takes a successor (94f22a8). Nothing here stands: the records are in `ul-four-terms.json`, proposed and accepted only on a throwaway store. `ul-four-terms-generator.py` (with `parts.py`) wrote them from the standing store of 2026-12-03, after proposal (2).

## Reading guide

- `ul-four-terms.json`: 65 records: the 4 terms and 61 successors (18 ADR, 12 IO, 11 BR, 9 UC, 6 DD, 5 UI).
- This file: what is open, the four terms and their placement, what to confirm, the judgement calls, the invalidated sentences, each successor and why it is one, the edit-list entries the successors carry, the records left as they are, the dry run, and the candidate words.

## Open

No question stops this draft.

Also open (one line each; not framed):
- `BR-20261203-f00j: A record cites only its own category and the categories its category points to` and `BR-20261203-0zhs: No chain of citations leads back to the record it starts from` say "cites, uses, calls, imports or belongs to" where proposal (1) said they would use "edge" once it stands; they do not use the word, so this proposal gives them no successor, and rewording them is a change of its own.
- `ADR-20261026-y9zt: A record refers to another record by an org link to its file` still cites a superseded decision; it uses none of the four words and cites no record this change supersedes, so it is outside this change.
- The proposals' bounded context and the records' bounded context are both a knowledge graph (rework.org, open); Edge is placed in Record management until that is resolved (see the terms).

## The four terms

### `UL-20261203-f8qy: Handle`, in `BC-20261202-rjt8: Proposal context`

```org
The name a proposal gives a record it proposes, until the record has an identifier.
```

Edges: belongs_to BC-20261202-rjt8 (Proposal context); uses UL-20261202-za86 (Proposal); uses UL-20261015-0twc (Record); uses UL-20261026-3m08 (Identifier).

### `UL-20261203-40yg: Edge`, in `BC-20261202-rngh: Record management`

```org
A link the records database holds from one thing to another: from a record to a record it supersedes, cites, uses, calls or imports; from a term to the bounded context it belongs to; or from a proposal to each record it proposes and each record it would retire. An edge may name sections of the record it links to.
```

Edges: belongs_to BC-20261202-rngh (Record management); uses UL-20261015-0twc (Record); uses UL-20261015-sc9n (Superseded); uses UL-20261015-aycy (Citation); uses UL-20261015-jvrn (Term); uses UL-20261202-za86 (Proposal); uses UL-20261015-t5vd (Retired); uses UL-20261027-1z2h (Section).

### `UL-20261203-ecyy: Retirement`, in `BC-20261202-rjt8: Proposal context`

```org
An accepted record a proposal would retire, with the reason the proposal gives.
```

Edges: belongs_to BC-20261202-rjt8 (Proposal context); uses UL-20261015-x3nr (Accepted); uses UL-20261015-0twc (Record); uses UL-20261202-za86 (Proposal); uses UL-20261015-t5vd (Retired).

### `UL-20261203-s9e9: Invariant`, in `BC-20261202-rngh: Record management`

```org
A condition that every value of the type a data description defines meets, each one a section of that data description.
```

Edges: belongs_to BC-20261202-rngh (Record management); uses UL-20261027-1z2h (Section).

- **Handle.** Placed in the Proposal context: a handle is the name a proposal gives a record it proposes, and lives only while the proposal is drafted and sent; the identifier that replaces it is a record's, in Record management. Drawn from the docstring of `DD-20261203-bkh9: A handle is a name of lowercase letters, digits and hyphens for a record a proposal proposes` and from `IO-20261203-hk5q: A record is named in a file by its handle or its identifier`.
- **Edge.** Placed in Record management. 13c2741 makes an edge any edge of the graph, a proposal's edges included, and a term belongs to one bounded context. The graph is one, held by the records database, and Record management is the context that keeps what a project has decided written down and current, and carries a changed word into every place that uses it, by following USES edges. A proposal's edges outlive the proposal: an accepted or abandoned proposal keeps its edges and its reasons (`ADR-20261202-09ta §Consequences: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`), so they are part of what is kept. Should the open tension between the two contexts be settled as two graphs, Edge becomes two terms, one in each, as Version did; settled as one, it stays.
- **Retirement.** Placed in the Proposal context: a retirement is a part of a proposal, as `DD-20261203-mz1c: A retirement is the identifier of a record a proposal would retire, and the reason` and `ADR-20261202-09ta` have it, and stays readable on a closed proposal. `UL-20261015-t5vd: Retired`, the status a record takes, stays where it is; two words, two terms.
- **Invariant.** Placed in Record management, beside `UL-20261027-1z2h: Section`: an invariant is a part of a data description record, which a citation names as a section (`IO-20261203-9vkb: A data description's text is one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered`). It says nothing of Lean, docstrings or the v1, v2 numbering, which are the text form's, and the part kind stays Violation. The alternative is Record realization, where software is checked against the invariant.

## To confirm at the reading (agreeing to the records as drafted confirms them)

- **The definitions** are the earlier draft's (`ul-handle-edge-retirement-invariant/`), checked against the decisions since: Edge is widened to a proposal's edges (13c2741); the others stand as drafted, Retirement and Handle worded as the data descriptions and the name record now word them.
- **Placement**, as above: Handle and Retirement in the Proposal context; Edge and Invariant in Record management.
- **Which records take a USES edge**: 25 standing records whose text uses one of the words, docstrings and titles included (602519a), each as a USES edge of the whole record, held by no one part. The judgement calls below say where a use of the word is not the term.
- **Which records take a successor only because they cite one that does**: 36, found by following `cited-by` from the 25 until none was left (94f22a8). Each repoints its citations and its text's identifiers, and carries the edit-list entries for its record, so that it obeys the direction table now; the migration has not yet run on the standing store.
- **Citations of terms superseded before this change** (16, in 8 architectural decisions) go to the standing term in the successor: Record change, Agent, and Invalidated sentence. The one sentence that names the old word, in `ADR-20261128-zvqv: Every change to an accepted record supersedes it`, takes the agreed word ("A falsified sentence" becomes "An invalidated sentence").
- **The edge data description** takes a new title and docstring, so that it no longer defines every edge (see Invalidated sentences).
- **Fields and parts** of each successor are read again from its text by its category's form: the use cases' used_by field goes with their "Used by" sections (a8723b1).
- **Features and user workflows** that use a word are listed and left: no successor of kind F or UW can be proposed.

## Judgement calls: where the word is the term

- `ADR-20261019-bwyc: Keep the order of the skills in a skill flow beside them`: "Each edge is a …", "the skill flow's edges, and every edge's citation" name the link between two skills of a skill flow, which the records database does not hold. Not the term: no USES edge, no successor.
- `ADR-20261202-09ta: Hold each proposal as a node that links the records it proposes and the accepted records it would retire`, Context: "A retirement proposes no new record, and was written at once" names a retirement written directly, before retiring went through a proposal. Its Decision and Consequences use the term proper ("A retirement takes effect only when its proposal is agreed to"), so the record uses it; the historical sentence is left as written.
- `ADR-20261203-s2t3: Migrate the records once: …`: "one for the direct retirement" names the same direct retirement, which the migration writes as a proposal's retirement. Counted as the term.
- `IO-20261203-82bk: A block is read whole, from its begin line to its end line`: "an edge" is an edge line of a record in a file, the written form of the edge the records database will hold. Counted as the term, as are the edge lines of `IO-20261203-85vw: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`.
- `DD-20261203-1j3f: An edge links a proposed record to a record it supersedes, belongs to, cites, uses, calls or imports`: its Edge type is the edges a proposed record carries: a narrower thing than the term, which also covers a proposal's own edges. Counted as the term, and its title and docstring narrowed (Invalidated sentences).
- Titles count: `IO-20261203-kjgh: A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason` and `IO-20261203-k5ma: A review file holds the proposal's name and status, each record's text and each retirement's reason` use "retirement" in their titles.
- `DD-20261203-mz1c`'s docstring ("A retirement is a record a proposal would retire, with the reason the proposal gives") and `DD-20261203-bkh9`'s ("A handle is the name a proposal gives a record it proposes …") agree with the terms; their USES edges are added and their text is kept.

## Invalidated sentences

`DD-20261203-1j3f: An edge links a proposed record to a record it supersedes, belongs to, cites, uses, calls or imports` says, as its title and docstring, what an edge is, narrower than the term. In its successor `DD-20261203-18ke`:

```
An edge links a proposed record to a record it supersedes, belongs to, cites, uses, calls or imports
```
becomes
```
An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports
```
and
```
/-- An edge links a proposed record to a record it names: a record of the same proposal, by its handle, or a record the records database holds, by its identifier. -/
```
becomes
```
/-- An edge of a proposed record links it to a record it names: a record of the same proposal, by its handle, or a record the records database holds, by its identifier. -/
```

## The successors

Each with why it is one: "uses" names the terms it now uses; "cites" names the superseded records it cites. Every successor keeps its title, but the edge data description.

| Superseded | Successor | Uses | Cites a superseded record |
|---|---|---|---|
| ADR-20261128-0x9q Store the graph of the records in a Relate database | ADR-20261203-r04a | Edge |  |
| ADR-20261128-1kjw Write the knowledge base in org | ADR-20261203-2k1h |  | ADR-20261128-0x9q |
| ADR-20261128-2r7w Write the records service in Elixir | ADR-20261203-yrvs |  | ADR-20261128-dpfk |
| ADR-20261128-agq7 Keep the history of the records as the time each record was written and a node for each status change | ADR-20261203-w8q6 | Edge | ADR-20261128-0x9q, ADR-20261128-zvqv |
| ADR-20261128-bt47 Run relate serve as the one writer of the records database | ADR-20261203-28zd |  | ADR-20261128-0x9q |
| ADR-20261128-dpfk Manage concurrent access to the records through a service we ship | ADR-20261203-gvkt |  | ADR-20261128-0x9q, ADR-20261128-bt47 |
| ADR-20261128-dwfj Hold the write rules in the records service | ADR-20261203-rpte |  | ADR-20261128-bt47, ADR-20261128-dpfk |
| ADR-20261128-jkhk Serve the records service over HTTP | ADR-20261203-n1ha |  | ADR-20261128-dpfk |
| ADR-20261128-zvqv Every change to an accepted record supersedes it | ADR-20261203-m6dh |  | ADR-20261128-0x9q |
| ADR-20261202-00dr Number each kind of record, and proposals, from a sequence of its own that the service draws | ADR-20261203-j74y | Handle, Edge | ADR-20261128-dpfk, ADR-20261202-09ta, ADR-20261202-0v53, ADR-20261202-3v8t |
| ADR-20261202-09ta Hold each proposal as a node that links the records it proposes and the accepted records it would retire | ADR-20261203-y5p4 | Edge, Retirement | ADR-20261128-agq7, ADR-20261202-0hh9 |
| ADR-20261202-0hh9 Write each record change to the records database under a version of its own | ADR-20261203-t91j |  | ADR-20261128-0x9q, ADR-20261128-agq7, ADR-20261128-dpfk, ADR-20261128-zvqv, ADR-20261202-00dr, ADR-20261202-09ta |
| ADR-20261202-0v53 Send each record change as its smallest unique representation | ADR-20261203-vt72 | Retirement | ADR-20261202-09ta, ADR-20261202-3j3g |
| ADR-20261202-3j3g Ship the recs files as skills | ADR-20261203-2rnh |  | ADR-20261128-dwfj, ADR-20261128-jkhk, ADR-20261202-00dr, UC-20261202-gwsw |
| ADR-20261202-3v8t Take each record change's version from Relate's clock, through one clock node | ADR-20261203-f2k0 |  | ADR-20261128-bt47, ADR-20261202-0hh9 |
| ADR-20261202-3yct Pass each version between the service and its clients as a string, to the nanosecond | ADR-20261203-462c |  | ADR-20261128-2r7w, ADR-20261128-jkhk, ADR-20261202-3v8t |
| ADR-20261202-tce7 Each term and each bounded context is a record of its own | ADR-20261203-tjg9 | Edge | ADR-20261128-0x9q, ADR-20261128-zvqv |
| ADR-20261203-s2t3 Migrate the records once: renumber each record and bring its citations into the categories each category points to in place, and write a node for each past proposal at its own versions | ADR-20261203-2nmq | Edge, Retirement | ADR-20261128-agq7, ADR-20261128-zvqv, ADR-20261202-00dr, ADR-20261202-09ta, ADR-20261202-3v8t, ADR-20261202-tce7 |
| BR-20261202-73pr A successor replaces only a standing record | BR-20261203-8rrx | Retirement | UI-20261202-nw6q, UI-20261202-rce8 |
| BR-20261202-74at A proposal retires only a standing record | BR-20261203-r6hv | Retirement | UI-20261202-nw6q, UI-20261202-rce8 |
| BR-20261202-ar64 No citation joins a missing record or section | BR-20261203-fkvg |  | UI-20261202-rce8 |
| BR-20261202-dewm Only a proposed or an accepted record changes status | BR-20261203-kn0t |  | UI-20261202-rce8 |
| BR-20261202-ew84 One status change per record per record change | BR-20261203-m1r8 |  | UI-20261202-rce8 |
| BR-20261202-f4mf A proposal is accepted or abandoned once | BR-20261203-3nxp |  | UI-20261202-q8av, UI-20261202-rce8 |
| BR-20261202-fkdw A record a revision removes from its proposal is abandoned | BR-20261203-phz1 | Retirement |  |
| BR-20261202-g84g A proposed record belongs to one proposal | BR-20261203-31qg |  | UI-20261202-rce8 |
| BR-20261202-g8p7 A proposal's records rest only on standing records and on one another | BR-20261203-xkmb |  | UI-20261202-rce8 |
| BR-20261202-w20k A proposal has a title | BR-20261203-qbmq |  | UI-20261202-rce8 |
| BR-20261203-rqpt A term belongs to one bounded context | BR-20261203-gkr6 |  | UI-20261202-rce8 |
| DD-20261203-1j3f An edge links a proposed record to a record it supersedes, belongs to, cites, uses, calls or imports | DD-20261203-18ke | Handle, Edge | ADR-20261202-tce7, DD-20261203-bkh9, DD-20261203-kf90 |
| DD-20261203-bkh9 A handle is a name of lowercase letters, digits and hyphens for a record a proposal proposes | DD-20261203-hfmb | Handle | ADR-20261202-00dr |
| DD-20261203-fzpa A proposal is its title, the records it proposes and the records it would retire | DD-20261203-v66m | Handle, Edge, Retirement | ADR-20261202-09ta, BR-20261202-ew84, BR-20261202-w20k, DD-20261203-1j3f, DD-20261203-bkh9, DD-20261203-mz1c, DD-20261203-rqsw |
| DD-20261203-kf90 An identifier is a record's category and a number from that category's own sequence | DD-20261203-newa |  | ADR-20261202-00dr |
| DD-20261203-mz1c A retirement is the identifier of a record a proposal would retire, and the reason | DD-20261203-5ndw | Retirement | ADR-20261202-09ta, DD-20261203-kf90 |
| DD-20261203-rqsw A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges | DD-20261203-he72 | Handle, Edge | BR-20261203-rqpt, DD-20261203-1j3f, DD-20261203-bkh9 |
| IO-20261203-2sx2 An architectural decision's text holds its context, decision and consequences, in that order | IO-20261203-cmbh |  | IO-20261203-82bk |
| IO-20261203-7vb7 A revision file names its proposal and holds only the records and retirements it replaces, adds or removes | IO-20261203-n5p8 | Handle, Edge, Retirement | ADR-20261202-0v53, IO-20261203-85vw, IO-20261203-hk5q, IO-20261203-kjgh |
| IO-20261203-82bk A block is read whole, from its begin line to its end line | IO-20261203-tjhx | Edge |  |
| IO-20261203-85vw A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text | IO-20261203-ptjt | Handle, Edge | ADR-20261202-00dr, ADR-20261202-0v53, ADR-20261202-tce7, IO-20261203-2sx2, IO-20261203-82bk, IO-20261203-9vkb, IO-20261203-hk5q, IO-20261203-hw8s, IO-20261203-w0wa |
| IO-20261203-9vkb A data description's text is one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered | IO-20261203-t2t9 | Handle, Edge, Retirement, Invariant | IO-20261203-82bk, IO-20261203-hk5q |
| IO-20261203-hk5q A record is named in a file by its handle or its identifier | IO-20261203-c0yv | Handle, Edge |  |
| IO-20261203-hw8s A use case's text gives its fields and parts by its section headings and the keys of its lines | IO-20261203-e2xj | Edge | IO-20261203-82bk |
| IO-20261203-jjx2 The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle | IO-20261203-ne4j | Handle | ADR-20261128-dwfj, ADR-20261202-00dr, ADR-20261202-3yct, IO-20261203-kjgh, IO-20261203-ngt4 |
| IO-20261203-k5ma A review file holds the proposal's name and status, each record's text and each retirement's reason | IO-20261203-7f22 | Retirement | IO-20261203-85vw, IO-20261203-hk5q |
| IO-20261203-kjgh A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason | IO-20261203-cv30 | Handle, Edge, Retirement | ADR-20261202-00dr, ADR-20261202-0v53, IO-20261203-85vw, IO-20261203-hk5q |
| IO-20261203-ngt4 A proposal is sent to the service as one JSON object of its title, its records and its retirements | IO-20261203-y7ak | Handle, Edge, Retirement, Invariant | ADR-20261128-jkhk, ADR-20261202-0v53, DD-20261203-1j3f, DD-20261203-bkh9, DD-20261203-fzpa, DD-20261203-kf90, DD-20261203-mz1c, DD-20261203-rqsw, IO-20261203-85vw, IO-20261203-hk5q, IO-20261203-kjgh |
| IO-20261203-w0wa A business rule's text opens with its rule and numbers its examples | IO-20261203-f1t3 |  | IO-20261203-82bk |
| UC-20261202-gpn4 Change the standing records | UC-20261203-7n8g |  | UC-20261202-gwsw, UC-20261202-h0xd, UC-20261202-kcn4 |
| UC-20261202-gwsw Create a proposal | UC-20261203-y3pe |  | BR-20261202-73pr, BR-20261202-ar64, BR-20261202-dewm, BR-20261202-ew84, BR-20261202-g84g, BR-20261202-g8p7, BR-20261202-w20k, UC-20261202-n4ej, UC-20261202-n5w2 |
| UC-20261202-h0xd Review a proposal | UC-20261203-c77a |  | UC-20261202-htdx, UC-20261202-kcn4, UC-20261202-n0rm, UC-20261202-n46e |
| UC-20261202-htdx Revise a proposal | UC-20261203-fh80 |  | BR-20261202-73pr, BR-20261202-74at, BR-20261202-ar64, BR-20261202-fkdw, BR-20261202-g84g, BR-20261202-g8p7, UC-20261202-n46e, UC-20261202-n4ej, UC-20261202-n5w2 |
| UC-20261202-kcn4 Agree to a proposal | UC-20261203-zs3h |  | ADR-20261202-0hh9, BR-20261202-73pr, BR-20261202-74at, BR-20261202-dewm, BR-20261202-ew84, BR-20261202-f4mf, BR-20261202-g8p7, UC-20261202-h0xd, UC-20261202-htdx, UC-20261202-n0rm, UC-20261202-n46e |
| UC-20261202-n0rm Abandon a proposal | UC-20261203-fhv3 |  | BR-20261202-dewm, BR-20261202-ew84, BR-20261202-f4mf |
| UC-20261202-n46e Validate a proposal against the standing records | UC-20261203-ym03 |  | BR-20261202-73pr, BR-20261202-74at, UC-20261202-h0xd, UC-20261202-htdx, UC-20261202-kcn4, UC-20261202-n5w2 |
| UC-20261202-n4ej Draft a record in its category's form | UC-20261203-4y25 |  | UC-20261202-gwsw, UC-20261202-htdx |
| UC-20261202-n5w2 Find the sentences a proposal invalidates | UC-20261203-zmam |  | UC-20261202-gwsw, UC-20261202-htdx, UC-20261202-n46e |
| UI-20261202-nw6q The reply that tells the record keeper a record no longer stands | UI-20261203-4prr |  | BR-20261202-73pr, UC-20261202-gwsw, UC-20261202-htdx, UC-20261202-n46e |
| UI-20261202-q1rx The reply that tells the record keeper an invalidated sentence has no successor | UI-20261203-kqgc |  | UC-20261202-htdx, UC-20261202-n46e |
| UI-20261202-q8av The reply that tells the record keeper the proposal is already accepted or abandoned | UI-20261203-nv78 |  | BR-20261202-f4mf, UC-20261202-n0rm |
| UI-20261202-rce8 The reply that tells the record keeper why a write rule refused a change | UI-20261203-0r5b |  | UC-20261202-gwsw, UC-20261202-htdx, UC-20261202-kcn4 |
| UI-20261203-41zt The reply that shows a proposal | UI-20261203-2qxr |  | IO-20261203-k5ma |

## Proposal (1)'s edit list: entries the successors carry (Task 39 drops them)

68 entries (37 drop, 28 add, 3 remove-field); each add is drawn to the successor of the record it names where that record is superseded here or in proposal (2):

- entry 77: ADR-20261202-00dr drop CITES ADR-20261202-0v53 §Decision from Consequences → carried by ADR-20261203-j74y
- entry 78: ADR-20261202-00dr drop CITES ADR-20261202-3v8t §Consequences from Consequences → carried by ADR-20261203-j74y
- entry 62: ADR-20261202-09ta drop USES BC-20261202-rjt8 from Consequences → carried by ADR-20261203-y5p4
- entry 79: ADR-20261202-09ta drop CITES ADR-20261202-0hh9 §Decision from Consequences → carried by ADR-20261203-y5p4
- entry 80: ADR-20261202-0hh9 drop CITES ADR-20261202-00dr §Decision from Consequences → carried by ADR-20261203-t91j
- entry 81: ADR-20261202-0hh9 drop CITES ADR-20261202-09ta §Decision from Consequences → carried by ADR-20261203-t91j
- entry 29: ADR-20261202-3j3g drop CITES UC-20261202-gwsw §2, §4, §5 from Context → carried by ADR-20261203-2rnh
- entry 82: ADR-20261202-3j3g drop CITES ADR-20261202-00dr §Decision from Consequences → carried by ADR-20261203-2rnh
- entry 26: BR-20261202-ew84 add CITES DD-20261203-fzpa §v4 → carried by BR-20261203-m1r8
- entry 20: BR-20261202-fkdw add CITES IO-20261203-ee61 → carried by BR-20261203-phz1
- entry 18: BR-20261202-w20k add CITES IO-20261203-8x1n → carried by BR-20261203-qbmq
- entry 22: BR-20261202-w20k add CITES IO-20261203-gt7r → carried by BR-20261203-qbmq
- entry 24: BR-20261202-w20k add CITES DD-20261203-fzpa §v1 → carried by BR-20261203-qbmq
- entry 28: BR-20261203-rqpt add CITES DD-20261203-rqsw §v4 → carried by BR-20261203-gkr6
- entry 23: DD-20261203-fzpa drop CITES BR-20261202-w20k from v1 → carried by DD-20261203-v66m
- entry 25: DD-20261203-fzpa drop CITES BR-20261202-ew84 from v4 → carried by DD-20261203-v66m
- entry 27: DD-20261203-rqsw drop CITES BR-20261203-rqpt from v4 → carried by DD-20261203-he72
- entry 63: UC-20261202-gpn4 drop CALLS UW-20261014-wewg from var 1 → carried by UC-20261203-7n8g
- entry 64: UC-20261202-gpn4 drop CALLS UW-20261014-zb7e from var 1 → carried by UC-20261203-7n8g
- entry 10: UC-20261202-gwsw add CITES IO-20261203-as63 from 6 → carried by UC-20261203-y3pe
- entry 12: UC-20261202-gwsw add CITES IO-20261203-8x1n from 6 → carried by UC-20261203-y3pe
- entry 30: UC-20261202-gwsw add CITES ADR-20261202-3j3g §Context from 2 → carried by UC-20261203-y3pe
- entry 31: UC-20261202-gwsw add CITES ADR-20261202-3j3g §Context from 4 → carried by UC-20261203-y3pe
- entry 32: UC-20261202-gwsw add CITES ADR-20261202-3j3g §Context from 5 → carried by UC-20261203-y3pe
- entry 33: UC-20261202-gwsw add CITES UI-20261202-nw6q from 6a2 → carried by UC-20261203-y3pe
- entry 37: UC-20261202-gwsw add CITES UI-20261202-rce8 from 6b1 → carried by UC-20261203-y3pe
- entry 16: UC-20261202-h0xd add CITES IO-20261203-gt7r from 3 → carried by UC-20261203-c77a
- entry 40: UC-20261202-h0xd add CITES UI-20261203-wc6q from 3 → carried by UC-20261203-c77a
- entry 14: UC-20261202-htdx add CITES IO-20261203-ee61 from 4 → carried by UC-20261203-fh80
- entry 38: UC-20261202-htdx add CITES UI-20261202-rce8 from 4b1 → carried by UC-20261203-fh80
- entry 39: UC-20261202-kcn4 add CITES UI-20261202-rce8 from 5b1 → carried by UC-20261203-zs3h
- entry 41: UC-20261202-kcn4 add CITES UI-20261203-wc6q from 2 → carried by UC-20261203-zs3h
- entry 76: UC-20261202-kcn4 drop CITES UC-20261202-h0xd §4 from 1a → carried by UC-20261203-zs3h
- entry 36: UC-20261202-n0rm add CITES UI-20261202-q8av from 2a → carried by UC-20261203-fhv3
- entry 34: UC-20261202-n46e add CITES UI-20261202-nw6q from 1a1 → carried by UC-20261203-ym03
- entry 35: UC-20261202-n46e add CITES UI-20261202-q1rx from 2a1 → carried by UC-20261203-ym03
- entry 68: UC-20261202-n46e drop CITES UC-20261202-h0xd §2 → carried by UC-20261203-ym03
- entry 69: UC-20261202-n46e drop CITES UC-20261202-htdx §4a2 → carried by UC-20261203-ym03
- entry 70: UC-20261202-n46e drop CITES UC-20261202-kcn4 §4 → carried by UC-20261203-ym03
- entry 71: UC-20261202-n46e remove-field used_by → carried by UC-20261203-ym03
- entry 1: UC-20261202-n4ej add CITES IO-20261203-gkx5 from 1 → carried by UC-20261203-4y25
- entry 3: UC-20261202-n4ej add CITES IO-20261203-5jnz from 1 → carried by UC-20261203-4y25
- entry 5: UC-20261202-n4ej add CITES IO-20261203-8r65 from 1 → carried by UC-20261203-4y25
- entry 7: UC-20261202-n4ej add CITES IO-20261203-wfrx from 1 → carried by UC-20261203-4y25
- entry 8: UC-20261202-n4ej add CITES IO-20261203-wfrx from 2b → carried by UC-20261203-4y25
- entry 65: UC-20261202-n4ej drop CITES UC-20261202-gwsw §4 → carried by UC-20261203-4y25
- entry 66: UC-20261202-n4ej drop CITES UC-20261202-htdx §2 → carried by UC-20261203-4y25
- entry 67: UC-20261202-n4ej remove-field used_by → carried by UC-20261203-4y25
- entry 72: UC-20261202-n5w2 drop CITES UC-20261202-gwsw §5 → carried by UC-20261203-zmam
- entry 73: UC-20261202-n5w2 drop CITES UC-20261202-htdx §3 → carried by UC-20261203-zmam
- entry 74: UC-20261202-n5w2 drop CITES UC-20261202-n46e §2 → carried by UC-20261203-zmam
- entry 75: UC-20261202-n5w2 remove-field used_by → carried by UC-20261203-zmam
- entry 42: UI-20261202-nw6q drop CITES F-20261028-1mkt → carried by UI-20261203-4prr
- entry 43: UI-20261202-nw6q drop CITES UC-20261202-htdx §1 → carried by UI-20261203-4prr
- entry 44: UI-20261202-nw6q drop CITES UC-20261202-n46e §1a1 → carried by UI-20261203-4prr
- entry 45: UI-20261202-nw6q drop CITES UC-20261202-gwsw §3, §6a2 → carried by UI-20261203-4prr
- entry 60: UI-20261202-nw6q drop CITES BR-20261202-73pr → carried by UI-20261203-4prr
- entry 46: UI-20261202-q1rx drop CITES F-20261028-1mkt → carried by UI-20261203-kqgc
- entry 47: UI-20261202-q1rx drop CITES UC-20261202-htdx §1 → carried by UI-20261203-kqgc
- entry 48: UI-20261202-q1rx drop CITES UC-20261202-n46e §2a1 → carried by UI-20261203-kqgc
- entry 49: UI-20261202-q8av drop CITES F-20261028-1mkt → carried by UI-20261203-nv78
- entry 50: UI-20261202-q8av drop CITES UC-20261202-n0rm §2a → carried by UI-20261203-nv78
- entry 51: UI-20261202-q8av add USES UL-20261015-aycy → carried by UI-20261203-nv78
- entry 61: UI-20261202-q8av drop CITES BR-20261202-f4mf → carried by UI-20261203-nv78
- entry 52: UI-20261202-rce8 drop CITES F-20261028-1mkt → carried by UI-20261203-0r5b
- entry 53: UI-20261202-rce8 drop CITES UC-20261202-kcn4 §5b1 → carried by UI-20261203-0r5b
- entry 54: UI-20261202-rce8 drop CITES UC-20261202-htdx §1, §2, §4b1 → carried by UI-20261203-0r5b
- entry 55: UI-20261202-rce8 drop CITES UC-20261202-gwsw §4, §6b1 → carried by UI-20261203-0r5b

No entry for a record outside this change names a record it supersedes, so none is left for Task 39 to retarget.

## Left as they are: features and user workflows

They use "retirement", and cannot take a successor:
- `F-20261015-wxwj: A retired record gives its reason`
- `F-20261027-v2mt: A sweep repoints or removes citations, and leaves plans as written`
- `F-20261028-1mkt: The agent cites a record`
- `UW-20261014-zb7e: Retire a record`

None of them cites a record this change supersedes.

## Dry run

Run 2026-12-03 (UTC) on a fresh throwaway store in the session's scratchpad; the standing store (port 4790) was only read, and afterwards held none of the four terms.
- **Store and service:** loaded from `docs/` with `mix recs.load_org` ("no refusals"), served on 4797 against Bolt 17697.
- **Replay:** in order, each proposed and accepted, each exit 0: `ul-abandoned.json`, change 1, change 2; `ADR-20261015-p3cx` retired with change 3's reason; `ul-invalidated-sentence.json`, `change-the-standing-records.json`, `proposal-node.json`, `io-proposal-file.json`, `bc-business-rule.json`, `dd-proposal.json`, `edge-direction-repair.json`, `io-block.json`. Every projection (UC, UI, BR, IO, DD, ADR, UL, BC) and `check citations` (21 lines) then matched the standing store's.

```
== check form
The change would be applied; nothing was written.
exit 0
== propose
Applied at 2026-12-03T21:21:10.942005531Z
exit 0
== accept
Applied at 2026-12-03T21:21:11.280142340Z
exit 0
== check citations after: exit 1 (5 lines)
== projection UL (the change's lines)
UL-20261203-40yg: Edge
UL-20261203-ecyy: Retirement
UL-20261203-f8qy: Handle
UL-20261203-s9e9: Invariant
== lineage DD-20261203-1j3f
Superseded by:
  DD-20261203-18ke: An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports (Accepted)
== cited-by of each term (count)
UL-20261203-f8qy 12
UL-20261203-40yg 17
UL-20261203-ecyy 13
UL-20261203-s9e9 2
```

`check citations` fell from 21 lines to 5: the 16 citations of superseded terms in the architectural decisions are gone, and the 5 left are the ones the change does not reach, in `ADR-20261026-y9zt` and three user workflows. Every citation of the 65 records obeys the direction table, and none lies on a loop; the three loops left in the store (two through the bounded contexts, one between two user workflows) are the migration's to remove. The service was stopped by its pid.

## Candidate words awaiting agreement

None is written into a standing record before the record keeper agrees to it.
- The four titles, Handle, Edge, Retirement and Invariant: the record keeper's words, already in accepted records.
- In the definitions: "link" and "thing" (Edge), "condition", "value" and "type" (Invariant), "name" (Handle).
- The edge data description's new title, "An edge of a proposed record links it to a record it supersedes, belongs to, cites, uses, calls or imports".
- "Invalidated sentence" in `ADR-20261128-zvqv: Every change to an accepted record supersedes it` is the agreed term (yyb8), swept in, not a candidate.
