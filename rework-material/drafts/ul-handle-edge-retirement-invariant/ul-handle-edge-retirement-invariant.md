# Fill the record block placeholder, and define handle, edge, retirement and invariant

First draft, 2026-12-03 (UTC), from two items left open by the first data description (`dd-proposal/dd-proposal.md`, "Also open"):
- `IO-20261203-gkx5: A use case's text gives its fields and parts by its section headings and the keys of its lines` and `IO-20261203-8r65: An architectural decision's text holds its context, decision and consequences, in that order` each read "A block is as {REC} gives it": a placeholder never filled. It means the record block, `IO-20261203-7jmf: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text`.
- Handle, edge, retirement and invariant have no ubiquitous language record, though the accepted records use them.

It applies `rework.org` (1788a84): "A record that cites a record a change supersedes takes a successor in the same change, even where its only change is the identifier it cites, so the change leaves no stale citation behind", and `BR-20261203-rqpt: A term belongs to one bounded context`.

Nothing here is a record change: nothing is proposed or accepted in the records database. It was proposed and accepted into a throwaway store only (see "Dry run"). The records are in `ul-handle-edge-retirement-invariant.json` beside this file.

## Reading guide

The 14 records of this change, in reading order. Each is under "The records, in full", with its edges.

The placeholder, filled:
1. `IO-20261203-z3ad: A use case's text gives its fields and parts by its section headings and the keys of its lines` (successor of `IO-20261203-gkx5`, same title)
2. `IO-20261203-jfjg: An architectural decision's text holds its context, decision and consequences, in that order` (successor of `IO-20261203-8r65`, same title)

The successors the rule of 1788a84 gives, each changing only the identifiers it cites (see "To confirm", first item):
3. `IO-20261203-qxfd: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text` (successor of `IO-20261203-7jmf`): it cites `IO-20261203-gkx5` and `IO-20261203-8r65`.
4. `IO-20261203-yccs: A data description's text is one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered` (successor of `IO-20261203-wfrx`): it cites `IO-20261203-7jmf`.
5. `IO-20261203-s8ma: A proposal is sent to the service as one JSON object of its title, its records and its retirements` (successor of `IO-20261203-as63`): it cites `IO-20261203-7jmf`, `IO-20261203-8x1n` and `IO-20261203-x0p7`.
6. `IO-20261203-35ng: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle` (successor of `IO-20261203-x0p7`): it cites `IO-20261203-as63` and `IO-20261203-8x1n`.
7. `IO-20261203-tn65: A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason` (successor of `IO-20261203-8x1n`): it cites `IO-20261203-7jmf`.
8. `IO-20261203-pd74: A revision file names its proposal and holds only the records and retirements it replaces, adds or removes` (successor of `IO-20261203-ee61`): it cites `IO-20261203-7jmf` and `IO-20261203-8x1n`.
9. `IO-20261203-bkjx: A review file holds the proposal's name and status, each record's text and each retirement's reason` (successor of `IO-20261203-gt7r`): it cites `IO-20261203-7jmf` and `UI-20261203-wc6q`.
10. `UI-20261203-ppfw: The reply that shows a proposal` (successor of `UI-20261203-wc6q`): its edge to `IO-20261203-gt7r` goes to `IO-20261203-bkjx`; its text does not change.

The terms:
11. `UL-20261203-zwna: Handle`, in the Proposal context
12. `UL-20261203-x8qr: Edge`, in Record management
13. `UL-20261203-1ngk: Retirement`, in the Proposal context
14. `UL-20261203-x9dp: Invariant`, in Record management

Count by kind: 9 IO, 1 UI, 4 UL; 4 new, 10 successors.

## Open

No question stops this draft.

Also open (one line each; not framed):
- The standing records that use the four words take no USES edge to the new terms in this change (handle in `ADR-20261202-00dr` and four data descriptions; edge in five ADRs and three data descriptions; retirement in three ADRs, three business rules, two data descriptions, three F records and one UW record; invariant in no record outside this change), while `rework.org` (2026-11-26) has "a record that uses a UL term has an edge to it"; `Version` set the precedent of no successors for that.
- "Edge" in `ADR-20261202-09ta: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` and `ADR-20261202-2ay3: Migrate the records once: renumber each record in place, and write a node for each past proposal at its own versions` names any edge of the records database's graph, a proposal node's included, and in `ADR-20261019-bwyc: Keep the order of the skills in a skill flow beside them` a skill flow's edge: both wider than the term.
- The docstrings of `DD-20261203-bkh9`, `DD-20261203-1j3f` and `DD-20261203-mz1c` say what a handle, an edge and a retirement are, beside the terms; whether each data description should take a USES edge to its term, or the docstring say less, is not settled.
- `IO-20261203-7jmf` and the three text-form records it cites cite each other, so any later change to one of them supersedes the ten records here again.

## To confirm at the reading (agreeing to the records as drafted confirms them)

- The two successors cite the record block's successor, `IO-20261203-qxfd`, not `IO-20261203-7jmf`: `IO-20261203-7jmf` cites `IO-20261203-gkx5` and `IO-20261203-8r65`, so under 1788a84 it takes a successor in this change, and a citation of it would be stale at the agreement. The rule then reaches every record that cites a record this change supersedes, as the first data description's change did; that is the ten successors above. Nothing outside them cites any of the ten (`recs-db cited-by`, 2026-12-03).
- Each successor changes only the identifiers it cites, and the two placeholders; no successor takes a USES edge to the new terms, though `IO-20261203-qxfd`, `IO-20261203-s8ma` and others use the words.
- The CITES edge added to `IO-20261203-z3ad` and `IO-20261203-jfjg` names no section, as `IO-20261203-wfrx`'s edge to the record block names none.
- Handle is in the Proposal context: it is the name a proposal gives a record it proposes, and lives only while the proposal does; `Identifier`, which replaces it, is in Record management.
- Edge is in Record management, beside `Citation` and `Section`: it joins records, standing ones included, whatever proposal wrote them.
- Retirement is in the Proposal context: it is a part of a proposal, as `DD-20261203-mz1c` and `ADR-20261202-09ta` have it, and stays readable on a closed proposal. `Retired`, a record's status, stays in Record management; two words, two terms.
- Invariant is in Record management, beside `Section`: it is a part of a data description record, which a citation names as a section.
- Edge is defined over records and over a term's bounded context, as `DD-20261203-1j3f` and `IO-20261203-7jmf` give the six kinds; it says nothing of a proposal node's edges, which are the records database's (`ADR-20261202-09ta`).
- Invariant says nothing of Lean, docstrings or the v1, v2 numbering: those are the text form's, `IO-20261203-wfrx`'s, and the part kind stays Violation.

## Settled

- A record that cites a record a change supersedes takes a successor in the same change (`rework.org`, 1788a84).
- A term belongs to exactly one bounded context, by a BELONGS_TO edge (`BR-20261203-rqpt`; `ADR-20261202-tce7: Each term and each bounded context is a record of its own`); the agent places each term (`rework.org`, 2026-12-02).
- "{REC}" means the record block (`dd-proposal.md`, "Also open").
- Handle, edge, retirement and invariant are the record keeper's words, used in accepted records (`IO-20261203-7jmf`, `IO-20261203-wfrx`, `DD-20261203-bkh9`, `DD-20261203-1j3f`, `DD-20261203-mz1c`).

## The change

Two successors fill the placeholder with the record block's identifier, in their text and by a CITES edge. Eight more successors repoint their citations to the successors in this change and change nothing else. Four terms define the words, each linked to its bounded context.

## The words this change moves

No defined word changes its meaning. Handle, edge, retirement and invariant gain definitions drawn from the accepted records that use them; each standing use was read against its definition ("Checked and still true"). Stems swept in the standing records: `handle`, `edge` (as a word: `knowledge` and `acknowledge` excluded), `retirement`, `invariant`.

## The records, in full

Each record as `ul-handle-edge-retirement-invariant.json` holds it. The successors are given by what changes; their text and edges are otherwise the standing record's, word for word.

### `UL-20261203-zwna: Handle` (UL)

```
The name a proposal gives a record it proposes, until the record has an identifier.
```

Edges: belongs to `BC-20261202-rjt8: Proposal context`; uses `UL-20261202-za86: Proposal`, `UL-20261015-0twc: Record`, `UL-20261026-3m08: Identifier`.

Drawn from `DD-20261203-bkh9`'s docstring ("A handle is the name a proposal gives a record it proposes, until the service draws the record's identifier.") and `IO-20261203-7jmf` ("A handle names a record the file proposes, until the service draws its identifier"), with who draws the identifier left to them.

### `UL-20261203-x8qr: Edge` (UL)

```
A link from a record to a record it supersedes, cites, uses, calls or imports, or from a term to the bounded context it belongs to. An edge may name sections of the record it links to.
```

Edges: belongs to `BC-20261202-rngh: Record management`; uses `UL-20261015-0twc: Record`, `UL-20261015-sc9n: Superseded`, `UL-20261015-aycy: Citation`, `UL-20261015-jvrn: Term`, `UL-20261027-1z2h: Section`.

Drawn from `DD-20261203-1j3f` (its six cases) and `IO-20261203-7jmf` (SUPERSEDES, BELONGS_TO, CITES, USES, CALLS, IMPORTS, a citation's sections).

### `UL-20261203-1ngk: Retirement` (UL)

```
An accepted record that a proposal would retire, with the reason the proposal gives.
```

Edges: belongs to `BC-20261202-rjt8: Proposal context`; uses `UL-20261015-x3nr: Accepted`, `UL-20261015-0twc: Record`, `UL-20261202-za86: Proposal`, `UL-20261015-t5vd: Retired`.

Drawn from `DD-20261203-mz1c` ("A retirement is a record a proposal would retire, with the reason the proposal gives") and `ADR-20261202-09ta` ("an edge, carrying the reason, to each accepted record it would retire").

### `UL-20261203-x9dp: Invariant` (UL)

```
A condition that every value of the type a data description defines meets. Each invariant is a section of its data description.
```

Edges: belongs to `BC-20261202-rngh: Record management`; uses `UL-20261027-1z2h: Section`.

Drawn from `IO-20261203-wfrx` ("its type the proposition that holds"; "A citation names it as a section, §v2") and `rework.org`, "Data descriptions" ("the invariant as a proof field").

### `IO-20261203-z3ad: A use case's text gives its fields and parts by its section headings and the keys of its lines` (IO)

Supersedes `IO-20261203-gkx5`. Adds the edge: cites `IO-20261203-qxfd`.

```
Grammar (ABNF, RFC 5234), for the text of a record whose KIND is UC. h2 is "** ". A block is as {REC} gives it, and no line inside one is read by this grammar.
```
becomes
```
Grammar (ABNF, RFC 5234), for the text of a record whose KIND is UC. h2 is "** ". A block is as IO-20261203-qxfd gives it, and no line inside one is read by this grammar.
```

### `IO-20261203-jfjg: An architectural decision's text holds its context, decision and consequences, in that order` (IO)

Supersedes `IO-20261203-8r65`. Adds the edge: cites `IO-20261203-qxfd`.

```
Grammar (ABNF, RFC 5234), for the text of a record whose KIND is ADR. h2 is "** ". A block is as {REC} gives it, and no line inside one is read by this grammar.
```
becomes
```
Grammar (ABNF, RFC 5234), for the text of a record whose KIND is ADR. h2 is "** ". A block is as IO-20261203-qxfd gives it, and no line inside one is read by this grammar.
```

### `IO-20261203-qxfd: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text` (IO)

Supersedes `IO-20261203-7jmf`. Edges repointed: `IO-20261203-gkx5` to `IO-20261203-z3ad`, `IO-20261203-8r65` to `IO-20261203-jfjg`, `IO-20261203-wfrx` to `IO-20261203-yccs`.

```
- text: the record in its category's form. A use case's fields and parts are read from it as IO-20261203-gkx5 gives, a business rule's parts as IO-20261203-5jnz gives, an architectural decision's as IO-20261203-8r65 gives, a data description's as IO-20261203-wfrx gives; a record of any other category has no fields and no parts. It has no default.
```
becomes
```
- text: the record in its category's form. A use case's fields and parts are read from it as IO-20261203-z3ad gives, a business rule's parts as IO-20261203-5jnz gives, an architectural decision's as IO-20261203-jfjg gives, a data description's as IO-20261203-yccs gives; a record of any other category has no fields and no parts. It has no default.
```

```
- reads a block whole and reads nothing inside it but a data description's Lean, as IO-20261203-wfrx gives: no line of a block is a heading, an edge, or a part of IO-20261203-gkx5, IO-20261203-5jnz or IO-20261203-8r65, whatever it begins with;
```
becomes
```
- reads a block whole and reads nothing inside it but a data description's Lean, as IO-20261203-yccs gives: no line of a block is a heading, an edge, or a part of IO-20261203-z3ad, IO-20261203-5jnz or IO-20261203-jfjg, whatever it begins with;
```

### `IO-20261203-yccs: A data description's text is one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered` (IO)

Supersedes `IO-20261203-wfrx`. Edge repointed: `IO-20261203-7jmf` to `IO-20261203-qxfd`. Three sentences, each with `IO-20261203-7jmf` replaced by `IO-20261203-qxfd`:

```
Grammar (ABNF, RFC 5234), for the text of a record whose KIND is DD. A block is as IO-20261203-7jmf gives it.
```
```
    import     = "import «" name "»" LF   ; name as IO-20261203-7jmf gives it
```
```
- opens the block with an import of each data description the type is built from, naming it by its handle or identifier, and writes an IMPORTS edge to each, as IO-20261203-7jmf gives;
```

### `IO-20261203-s8ma: A proposal is sent to the service as one JSON object of its title, its records and its retirements` (IO)

Supersedes `IO-20261203-as63`. Edges repointed: `IO-20261203-7jmf` to `IO-20261203-qxfd`, `IO-20261203-8x1n` to `IO-20261203-tn65`, `IO-20261203-x0p7` to `IO-20261203-35ng`. Four sentences, each with the same identifiers replaced:

```
A handle is written "?" and its name, an identifier its category's prefix, "-" and its number, a prefix in capitals, as IO-20261203-7jmf gives them.
```
```
- fields and parts: what recs-db reads out of the text by the record's category, as IO-20261203-7jmf gives; a part with its kind (Interest, Step, Extension, Variation, Example, Section or Violation), its key, its text, and an interest's stakeholder. They are no part of the proposal: the text holds them. Absent, none.
```
```
The service reads the members in any order. It refuses an object with a member it does not read, a member of another type than this record gives, or a value that breaks an invariant of DD-20261203-fzpa, DD-20261203-rqsw, DD-20261203-mz1c, DD-20261203-1j3f, DD-20261203-bkh9 or DD-20261203-kf90; it answers as IO-20261203-x0p7 gives.
```
```
Example, the proposal of IO-20261203-8x1n's example, as recs-db sends it:
```

### `IO-20261203-35ng: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle` (IO)

Supersedes `IO-20261203-x0p7`. Edges repointed: `IO-20261203-as63` to `IO-20261203-s8ma`, `IO-20261203-8x1n` to `IO-20261203-tn65`. Three sentences, each with the same identifiers replaced:

```
Format: JSON (RFC 8259): one object, the body of the service's answer to IO-20261203-as63, of content type application/json. The HTTP status tells which object it is:
```
```
- malformed: each place where the object does not hold the form of IO-20261203-as63: at, the member's path from "change", e.g. "change.records[0].handle"; problem, what is wrong there.
```
```
recs-db, reading: on a 200 without dry_run, writes the proposal's identifier and each record's identifier into the proposal file, as IO-20261203-8x1n gives; on any other answer, changes nothing in the file.
```

### `IO-20261203-tn65: A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason` (IO)

Supersedes `IO-20261203-8x1n`. Edge repointed: `IO-20261203-7jmf` to `IO-20261203-qxfd`. Two sentences, each with `IO-20261203-7jmf` replaced by `IO-20261203-qxfd`:

```
Grammar (ABNF, RFC 5234). record and h1 are as IO-20261203-7jmf gives them.
```
```
- reads keyword names in any case, as IO-20261203-7jmf gives, and the word Retire as written;
```

### `IO-20261203-pd74: A revision file names its proposal and holds only the records and retirements it replaces, adds or removes` (IO)

Supersedes `IO-20261203-ee61`. Edges repointed: `IO-20261203-7jmf` to `IO-20261203-qxfd`, `IO-20261203-8x1n` to `IO-20261203-tn65`. Two sentences, each with the same identifiers replaced:

```
Grammar (ABNF, RFC 5234). record and h1 are as IO-20261203-7jmf gives them, retirement as IO-20261203-8x1n gives it.
```
```
- refuses the whole file, and sends nothing, where it has no revises, a keyword it does not read, a removal with text under it, one identifier named twice, or any of the faults IO-20261203-7jmf and IO-20261203-8x1n refuse; pointing at the line;
```

### `IO-20261203-bkjx: A review file holds the proposal's name and status, each record's text and each retirement's reason` (IO)

Supersedes `IO-20261203-gt7r`. Edges repointed: `IO-20261203-7jmf` to `IO-20261203-qxfd`, `UI-20261203-wc6q` to `UI-20261203-ppfw`. One sentence, `IO-20261203-7jmf` replaced by `IO-20261203-qxfd`:

```
Grammar (ABNF, RFC 5234). h1 is as IO-20261203-7jmf gives it.
```

### `UI-20261203-ppfw: The reply that shows a proposal` (UI)

Supersedes `UI-20261203-wc6q`. Edge repointed: `IO-20261203-gt7r` to `IO-20261203-bkjx`. Its text does not change.

## Invalidated sentences

Standing records only, as the records database holds them (read 2026-12-03). None is written before the record keeper agrees.

Count: 2, the placeholders, each held by its successor:
1. `IO-20261203-gkx5`: "A block is as {REC} gives it", held by `IO-20261203-z3ad` (above).
2. `IO-20261203-8r65`: "A block is as {REC} gives it", held by `IO-20261203-jfjg` (above).

Repointed, not invalidated: the 17 sentences quoted under the other eight successors, and their edges.

## Checked and still true

Each standing use of the four words, read against its term:
- handle: `ADR-20261202-00dr §Consequences: Number each kind of record, and proposals, from a sequence of its own that the service draws` ("names each new record by a handle of its own, which the service replaces"); `DD-20261203-bkh9`, `DD-20261203-1j3f`, `DD-20261203-rqsw`, `DD-20261203-fzpa`; the IO records of this change. All a proposal's name for a record it proposes.
- edge: `ADR-20261128-0x9q: Store the graph of the records in a Relate database` ("each citation an edge that names the sections it cites, and an edge from each successor to each record it supersedes"), `ADR-20261128-agq7: Keep the history of the records as the time each record was written and a node for each status change` ("A record's edges come from its own text"), `ADR-20261202-tce7` ("link each term to its bounded context by an edge"), `IO-20261203-gkx5` ("CITES edges"), the DD and IO records: the term's sense. `ADR-20261202-09ta`, `ADR-20261202-2ay3` and `ADR-20261019-bwyc` use it wider (under "Open", "Also open").
- retirement: `ADR-20261202-09ta`, `ADR-20261202-0v53: Send each record change as its smallest unique representation` ("for a retirement, the record's identifier and the reason"), `ADR-20261202-2ay3` ("the direct retirement"), `BR-20261202-73pr`, `BR-20261202-74at`, `BR-20261202-fkdw` ("Mara's retirement is agreed to", "removes a retirement"), `DD-20261203-mz1c`, `DD-20261203-fzpa`, the IO and UI records of this change: an accepted record a proposal would retire, with its reason. `F-20261015-wxwj`, `F-20261027-v2mt`, `F-20261028-1mkt` and `UW-20261014-zb7e` ("When a retirement is agreed") use it in the same sense; features and user workflows are no longer drafted, so they take no successor.
- invariant: `IO-20261203-as63` ("a value that breaks an invariant of DD-20261203-fzpa…") and `IO-20261203-wfrx`: the term's sense.
- `UL-20261015-t5vd: Retired` and `UL-20261015-aycy: Citation`: unchanged; Retirement and Edge use them.

## Dry run

Run 2026-12-03 (UTC) on a fresh throwaway store in the session's scratchpad; the standing store (served on port 4790) was not written, and afterwards still held none of the 14 identifiers. Loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` ("no refusals"). The service ran against it with `RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_STORE=<scratch>/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 mix run --no-halt`, started three seconds after the load, and each command ran from `recs_db/` with `RECS_SERVICE=http://127.0.0.1:4797 ./recs-db`. Replayed in order, each proposed and accepted, each exit 0: `ul-abandoned.json`, change 1, change 2; `ADR-20261015-p3cx` retired with change 3's reason; `ul-invalidated-sentence.json`, `change-the-standing-records.json`, `proposal-node.json`, `io-proposal-file.json`, `bc-business-rule.json`, `dd-proposal.json`. Every projection (UL, UC, BR, ADR, IO, UI, BC, DD, F, UW, MSG) and `check citations` (21 lines) then matched the standing store's line for line.

Then the change:

```
== check form
The change would be applied; nothing was written.
exit 0
== propose
Applied at 2026-12-03T15:15:51.642529414Z
exit 0
== accept its 14
Applied at 2026-12-03T15:15:51.859473250Z
exit 0
== check citations, after
exit 1 (21 lines)
identical to before
== projection IO
IO-20261203-35ng: The service answers a proposal with its version, its identifier and title, and the identifier it drew for each handle
IO-20261203-5jnz: A business rule's text opens with its rule and numbers its examples
IO-20261203-bkjx: A review file holds the proposal's name and status, each record's text and each retirement's reason
IO-20261203-jfjg: An architectural decision's text holds its context, decision and consequences, in that order
IO-20261203-pd74: A revision file names its proposal and holds only the records and retirements it replaces, adds or removes
IO-20261203-qxfd: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text
IO-20261203-s8ma: A proposal is sent to the service as one JSON object of its title, its records and its retirements
IO-20261203-tn65: A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason
IO-20261203-yccs: A data description's text is one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered
IO-20261203-z3ad: A use case's text gives its fields and parts by its section headings and the keys of its lines
== projection UI (the change's line)
UI-20261203-ppfw: The reply that shows a proposal
== projection UL (the change's lines)
UL-20261203-1ngk: Retirement
UL-20261203-x8qr: Edge
UL-20261203-x9dp: Invariant
UL-20261203-zwna: Handle
== lineage IO-20261203-gkx5
Superseded by:
  IO-20261203-z3ad: A use case's text gives its fields and parts by its section headings and the keys of its lines (Accepted)
== lineage IO-20261203-8r65
Superseded by:
  IO-20261203-jfjg: An architectural decision's text holds its context, decision and consequences, in that order (Accepted)
== lineage IO-20261203-7jmf
Supersedes:
  IO-20261203-8wg2: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text (Superseded)
Superseded by:
  IO-20261203-qxfd: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text (Accepted)
== show UL-20261203-zwna
UL-20261203-zwna: Handle
The name a proposal gives a record it proposes, until the record has an identifier.
belongs_to BC-20261202-rjt8: Proposal context
uses UL-20261015-0twc: Record
uses UL-20261026-3m08: Identifier
uses UL-20261202-za86: Proposal
```

After it, `cited-by` of each of the ten superseded records listed no standing record. The service was stopped by its pid.

## Candidate words awaiting agreement

None is written into a standing record before the record keeper agrees to it. Checked against the words the taxonomy owns: none redefines a term.

- The four titles, Handle, Edge, Retirement and Invariant: the record keeper's words, already in accepted records. The ten successors keep their predecessors' titles.
- In the definitions: "link" (Edge), "condition", "value" and "type" (Invariant), "name" (Handle). "Bounded context" is used as the category's name, as `BR-20261203-rqpt` uses it.
