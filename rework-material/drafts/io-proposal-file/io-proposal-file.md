# The I/O format spoke: the proposal file, the revision file and the review file (draft)

Draft, 2026-12-03 (UTC), for Task 1 of `rework-material/plans/proposal-node-service.md` (Gate A), from the record keeper's decisions in `rework.org` ("Actors", the paragraph after "Retiring goes through a proposal", to its 2026-12-02 end: "The form of the proposal file and of the review file is an I/O format spoke", "the agent ... writes the term's edge into the proposal file as answered") and the standing records, read through `recs-db` against the service on port 4790. Nothing here is a record change: nothing is proposed or accepted in the records database. It was proposed and accepted into a throwaway store only (see "Dry run"). The records are in `io-proposal-file.json` beside this file.

The drafts are written under the format this draft recommends, org, which is not yet the record keeper's choice: it is question 1 under "Open". Under another format, the four IO records are rewritten in that format's shape, and the UI successor drops out.

## Reading guide

The 5 records of this change, in reading order. Each is in full under "The records, in full", with its edges.

The I/O format spoke, new:
1. `IO-20261203-8wg2: A record in a file is a heading of its handle or identifier and its title, a drawer of its kind and edges, and its text` — the block the other three files are built of.
2. `IO-20261203-z7x3: A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason` — what recs-db reads to make a proposal, and how it writes back the identifiers the service drew.
3. `IO-20261203-v6d1: A revision file names its proposal and holds only the records and retirements it replaces, adds or removes`
4. `IO-20261203-ezpt: A review file holds the proposal's name and status, each record's text and each retirement's reason` — what recs-db writes for the record keeper to read at review.

The UI record re-issued for the review file's form:
5. `UI-20261203-483q: The reply that shows a proposal` (successor of `UI-20261202-nw1z: The reply that shows a proposal`; text word for word but its example's path, `proposals/trf-14.org` for `proposals/trf-14.json`).

Count by kind: 4 IO, 1 UI. 1 successor, 4 new.

Then, in this order: open; the change; the words it moves; the records, in full; invalidated sentences; checked and still true; dry run; candidate words.

## Open

Blocking agreement: questions 1 and 2.

### Question 1: the format of the three files

We are in `UC-20261202-gwsw §6: Create a proposal`, `UC-20261202-htdx §4: Revise a proposal` and `UC-20261202-h0xd §3: Review a proposal`.
- `Create a proposal §6`: the agent proposes the record, with a successor for each record that holds an invalidated sentence
- `Revise a proposal §4`: the agent revises the proposal, with a successor for each record that holds an invalidated sentence
- `Review a proposal §3`: the agent shows the record keeper the proposal, with each sentence it invalidates and its replacement

`ADR-20261202-0v53 §Decision, §Consequences: Send each record change as its smallest unique representation`
- §Decision: recs-db sends each record change as the smallest unique representation of that change
- §Consequences: a proposal's text need not pass through the agent once it is drafted; how a proposal reaches recs-db and how the record keeper reads it at review are built under this constraint

`UI-20261202-nw1z: The reply that shows a proposal` gives, in its example, the review file's path as `proposals/trf-14.json`.

`ADR-20261128-1kjw §Decision: Write the knowledge base in org` chose org for the knowledge base, on org being plain text any editor opens; it decides nothing for these files.

The situation: no record says in what format the proposal file, the revision file and the review file are written. The file is what the record keeper and the agent read, and what recs-db sends from.

The one where Ola proposes the term Quote
Ola's agent has drafted one term, Quote, defined as "The price offered for a set of line items, valid until its expiry date.", in the bounded context BC-2, under the proposal title "Define a quote".

Under org (recommended):
1. The agent writes `proposals/define-a-quote.org`:
   ```
   #+TITLE: Define a quote

   * ?quote Quote
   :PROPERTIES:
   :KIND: UL
   :BELONGS_TO: BC-2
   :END:
   The price offered for a set of line items, valid until its expiry date.
   ```
2. recs-db reads it, sends the proposal, and writes `#+PROPOSAL: TRF-7` and `:IDENTIFIER: UL-36` into it.
3. At review, recs-db writes `proposals/trf-7.org`, which Ola opens in any editor and reads as the records were once kept in `docs/`.

Under JSON, as recs-db reads a change now:
1. The agent writes `proposals/define-a-quote.json`:
   ```
   {"title": "Define a quote",
    "records": [{"handle": "?quote", "kind": "UL", "title": "Quote",
                 "text": "The price offered for a set of line items, valid until its expiry date.\n",
                 "fields": {}, "parts": [], "cites": [{"to": "BC-2", "rel": "BELONGS_TO"}]}]}
   ```
2. recs-db reads it, sends the proposal, and writes `"proposal": "TRF-7"` and `"id": "UL-36"` into it.
3. At review, recs-db writes `proposals/trf-7.json`; a record of several paragraphs sits on one line, its line breaks written `\n`, and a use case's steps are written twice, in its text and in its parts.

Under Markdown with YAML front matter, or YAML:
1. The agent writes `proposals/define-a-quote.md` (or `.yaml`): the title and the edges in YAML, the text in a fenced block (or a YAML block scalar).
2. As under org; recs-db, which has no dependencies, reads YAML through a library or a subset of its own, and a record's `** Context` headings are not Markdown headings.
3. At review, recs-db writes `proposals/trf-7.md`, which a forge renders.

Only the format changes between the three, and with it what Ola reads at steps 1 and 3.

Recommendation: org. A record's text already takes org's shape (an architectural decision's `** Context`, a use case's `** Main success scenario`), so a record in a file is the heading, drawer and text the records had in `docs/`, read by any editor and by the record keeper's Emacs; the text is written once, never escaped. recs-db would read a subset of org (one-line headings, one drawer, `#+` keyword lines), as `service/lib/recs_service/org.ex` reads `docs/` now.

Question: at step 1, in what format does the agent write the proposal file, and at step 3 recs-db the review file: org, JSON, Markdown, YAML, or another?

### Question 2: whether a record's parts and fields are written once, in its text

Same use cases and `ADR-20261202-0v53 §Decision` as question 1. The situation: the service takes a record's text, and beside it its fields (a use case's actor, scope, level, guarantees) and its parts (steps, extensions, examples, sections), each of which the text already holds; `proposal-node.json` writes each twice. `IO-20261203-8wg2` as drafted has recs-db read the fields and parts from the text, by the category's form.

The one where Ola drafts a use case
Ola's agent has drafted a use case whose text holds `** Primary actor` with `Record keeper` under it, and the step `1. The record keeper asks the agent for a proposal.`

Read from the text (as drafted):
1. The agent writes the use case's text in the proposal file, and nothing else of it but its drawer.
2. recs-db sends the field `actor: Record keeper` and the part Step 1, read from those lines.

Written beside the text:
1. The agent writes the use case's text in the proposal file, and beside it the field `actor: Record keeper` and a Step 1 part holding the same sentence.
2. recs-db sends the field and the part as the file writes them, whether or not they still match the text.

Only the option changes, and with it what the file holds at step 1.

Question: at step 1, does the file hold a record's fields and parts only in its text, for recs-db to read out, or beside it as well?

### Also open (one line each; not framed)

- The handle's form: `IO-20261203-8wg2` narrows the plan's handle ("any non-empty string that does not begin like an identifier") to `?` and lowercase letters, digits and hyphens, so that a handle is found in a record's text; `ADR-20261202-00dr §Consequences` says only that the service replaces it there.
- Whether the review file shows a record a revision removed from the proposal, now Abandoned (`BR-20261202-fkdw: A record a revision removes from its proposal is abandoned`); drafted: it shows only the records the proposal proposes.
- Whether recs-db writes the review file over a file already at its path; drafted: it writes the file whole.
- The UI successor holds only under org; under JSON `UI-20261202-nw1z` stands as it is.
- No UI record presents recs-db's printed lines; this spoke gives only the files.

To confirm at the reading (agreeing to the records as drafted confirms them):
- Four IO records, one to each file and one for the record block they share, rather than one record for the three files.
- The examples use numbered identifiers (`UL-36`, `BC-2`, `TRF-7`), the form `ADR-20261202-00dr` decides, since the files exist only once the service draws numbers.
- A retirement in a proposal or a revision file is a heading `Retire <identifier> <title>`, and a removal `Remove <identifier> <title>`; recs-db sends only the identifier and, for a retirement, the reason.
- The review file holds no drawer and no edge: only what `Review a proposal §3` shows the record keeper.

## The change

The record keeper decided that a proposal lives in a file that recs-db reads and sends, so that its text need never pass through the agent (`rework.org`, 2026-12-01), and that the form of the proposal file and of the review file is an I/O format spoke (2026-12-02). `ADR-20261202-0v53: Send each record change as its smallest unique representation` is the constraint: a revision sends only what changes, a retirement its identifier and reason. The plan's Task 5 payload is what the service takes; these records say how recs-db maps a file onto it and back:

- a proposal file maps to `propose`: its title, each record with its handle, and each retirement;
- a revision file maps to `revise`: the proposal's identifier, a new title if any, each record replaced (by identifier) or added (by handle), each retirement added or reworded, each record or retirement removed;
- the service's answer (the proposal's identifier, and the identifier drawn for each handle) is written back into the file that was sent;
- the review file is what recs-db writes from a proposal as the records database holds it, for the record keeper to read.

The agent writes each term's BELONGS_TO into the proposal file as the record keeper answered (`rework.org`, 2026-12-02); the record block carries it.

## The words this change moves

No defined word changes its meaning. "Handle" and "open" are agreed (`rework.org`, 2026-12-02: "The proposal-node draft is agreed, its candidate words with it"); "proposal file" and "review file" are the record keeper's words (`rework.org`, 2026-12-02); "revision file" is a candidate. Stems swept in the standing records: `file`, `json`, `handle`, `review`, `revis`; verdicts under "Invalidated sentences" and "Checked and still true".

## The records, in full

Each record as `io-proposal-file.json` holds it, with its edges.

### `IO-20261203-8wg2: A record in a file is a heading of its handle or identifier and its title, a drawer of its kind and edges, and its text` (IO)

```
Form:

    * <handle or identifier> <title>
    :PROPERTIES:
    :KIND: <category prefix>
    :SUPERSEDES: <identifier>, ...
    :BELONGS_TO: <identifier or handle>
    :CITES: <citation>; ...
    :USES: <citation>; ...
    :CALLS: <citation>; ...
    :IMPORTS: <citation>; ...
    :IDENTIFIER: <identifier>
    :END:
    <text>

    <citation> ::= <identifier or handle> [§<section>, ...] [from <part key>]

- The heading is one line: the record's handle or identifier, then its title.
- A handle is a question mark followed by lowercase letters, digits and hyphens, unique within its file. It names a new record until the service draws the record's identifier.
- KIND is the prefix of the record's category, and every record has one.
- SUPERSEDES names, by identifier, each record the record supersedes.
- BELONGS_TO names a term's bounded context, and only a term has one.
- CITES, USES, CALLS and IMPORTS each list the record's edges of that kind, separated by semicolons. A citation names the record cited, then each section it means, then, where one part of the record holds the edge, "from" and that part's key.
- IDENTIFIER is written by recs-db, never by hand: the identifier the service drew for the record's handle.
- Each property is written once, on one line however long it runs; a property with nothing to hold is left out.
- The text is the record in its category's form. recs-db reads the record's fields and parts from it: an architectural decision's sections and a use case's fields by their "** " headings, a use case's steps, extensions, variations and interests by their keys, and a business rule's examples by their numbers.
- The text names another new record of the same file by its handle, and any other record by its identifier.

Example, a new term:

    * ?expiry Expiry date
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: BC-2
    :USES: ?quote
    :END:
    The last day on which a quote can be accepted.

A new term, Expiry date, in the bounded context BC-2, using the term its file names ?quote.

Example, a business rule whose second example cites a UI record:

    * ?late A quote past its expiry date is refused
    :PROPERTIES:
    :KIND: BR
    :USES: ?quote; ?expiry
    :CITES: UI-9 from 2
    :END:
    Rule: A quote is accepted only up to its expiry date.

    1. The one where Ola accepts on the last day
    Given Ola's quote expires on 3 March
    When Ola accepts it on 3 March
    Then the quote is accepted

    2. The one where Ola accepts a day late
    Given Ola's quote expires on 3 March
    When Ola accepts it on 4 March
    Then the acceptance is refused

The rule uses both new terms of its file, and its example 2 cites UI-9.
```

Edges: (record) cites ADR-20261202-00dr §Consequences; (record) cites ADR-20261202-tce7 §Decision; (record) cites UC-20261202-n4ej; (record) uses UL-20261015-0twc; (record) uses UL-20261026-3m08; (record) uses UL-20261028-chtt; (record) uses UL-20261015-3avc; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-sc9n; (record) uses UL-20261015-jvrn; (record) uses UL-20261015-aycy; (record) uses UL-20261027-1z2h

### `IO-20261203-z7x3: A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason` (IO)

```
Form:

    #+TITLE: <the proposal's title>
    #+PROPOSAL: <the proposal's identifier>

    <each record the proposal proposes, as IO-20261203-8wg2 gives it, headed by its handle>

    * Retire <identifier> <title>
    <reason>

- #+TITLE: is the proposal's title, on one line, and every proposal file has one.
- #+PROPOSAL: is written by recs-db, never by hand, once the service has made the proposal.
- Each record the proposal proposes is headed by its handle. A successor names the records it supersedes in its SUPERSEDES property.
- Each retirement is a heading of its own: "Retire", the retired record's identifier and its title, with the reason as its text, on one line or more.
- recs-db sends the title, each record, and each retirement's identifier and reason.
- Once the service answers, recs-db writes #+PROPOSAL: under the title, and into each record's drawer an IDENTIFIER property, the identifier drawn for its handle; it changes nothing else in the file.

Example, once the service has answered:

    #+TITLE: Define a quote
    #+PROPOSAL: TRF-7

    * ?quote Quote
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: BC-2
    :IDENTIFIER: UL-36
    :END:
    The price offered for a set of line items, valid until its expiry date.

    * Retire ADR-4 Use pub/sub for job notifications
    Job notifications are sent by email, and no broker carries them.

The proposal TRF-7, Define a quote, proposes the term UL-36, Quote, drafted as ?quote, and retires ADR-4 for the reason given.
```

Edges: (record) cites IO-20261203-8wg2; (record) cites ADR-20261202-0v53 §Decision; (record) cites ADR-20261202-00dr §Decision, §Consequences; (record) cites BR-20261202-w20k; (record) uses UL-20261202-za86; (record) uses UL-20261015-0twc; (record) uses UL-20261026-3m08; (record) uses UL-20261028-chtt; (record) uses UL-20261015-t5vd; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-sc9n

### `IO-20261203-v6d1: A revision file names its proposal and holds only the records and retirements it replaces, adds or removes` (IO)

```
Form:

    #+REVISES: <the proposal's identifier>
    #+TITLE: <the proposal's new title>

    * <identifier> <title>
    <drawer and text, as IO-20261203-8wg2 gives them>

    * <handle> <title>
    <drawer and text, as IO-20261203-8wg2 gives them>

    * Retire <identifier> <title>
    <reason>

    * Remove <identifier> <title>

- #+REVISES: names the open proposal the file revises, and every revision file has one.
- #+TITLE: is written only where the revision gives the proposal a new title.
- A record headed by its identifier replaces that record of the proposal whole.
- A record headed by a handle is added to the proposal.
- A retirement is added to the proposal, or, where the proposal already retires that record, its reason is reworded.
- "Remove" and an identifier removes that record from the proposal, or, where the proposal retires that record, that retirement; it has no text.
- What the file does not name stays as the proposal holds it.
- Once the service answers, recs-db writes into each added record's drawer an IDENTIFIER property, the identifier drawn for its handle, as in a proposal file.

Example:

    #+REVISES: TRF-7

    * UL-36 Quote
    :PROPERTIES:
    :KIND: UL
    :BELONGS_TO: BC-2
    :END:
    The price offered for a set of line items, valid for thirty days.

    * Remove ADR-4 Use pub/sub for job notifications

TRF-7 keeps its title, UL-36 takes the new wording, and the proposal no longer retires ADR-4.
```

Edges: (record) cites IO-20261203-8wg2; (record) cites IO-20261203-z7x3; (record) cites ADR-20261202-0v53 §Context, §Consequences; (record) cites UC-20261202-htdx §4; (record) cites BR-20261202-fkdw; (record) uses UL-20261202-za86; (record) uses UL-20261015-0twc; (record) uses UL-20261026-3m08; (record) uses UL-20261028-chtt; (record) uses UL-20261015-t5vd

### `IO-20261203-ezpt: A review file holds the proposal's name and status, each record's text and each retirement's reason` (IO)

```
Form:

    #+TITLE: <the proposal's name>
    #+STATUS: <open, Accepted or Abandoned>

    * <identifier> <title>
    <text>

    * Retire <identifier> <title>
    <reason>

- recs-db writes the file whole, at the path it is asked to write it to.
- #+TITLE: is the proposal's name: its identifier and its title.
- #+STATUS: is "open" while the proposal is neither accepted nor abandoned, and its status once it is.
- Each record the proposal proposes is a heading of its record name, in identifier order, with its text under it as the records database holds it.
- Each record the proposal retires follows, in identifier order: a heading of "Retire" and its record name, with the reason as its text.

Example:

    #+TITLE: TRF-7: Define a quote
    #+STATUS: open

    * UL-36 Quote
    The price offered for a set of line items, valid until its expiry date.

    * Retire ADR-4 Use pub/sub for job notifications
    Job notifications are sent by email, and no broker carries them.

The open proposal TRF-7 proposes UL-36 and retires ADR-4.
```

Edges: (record) cites UC-20261202-h0xd §3; (record) cites UI-20261203-483q; (record) cites BR-20261202-w20k; (record) uses UL-20261202-za86; (record) uses UL-20261028-wm45; (record) uses UL-20261026-3m08; (record) uses UL-20261028-chtt; (record) uses UL-20261015-t5vd; (record) uses UL-20261202-6rs9; (record) uses UL-20261202-71v4; (record) uses UL-20261015-0twc

### `UI-20261203-483q: The reply that shows a proposal` (UI)

Supersedes: UI-20261202-nw1z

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

    The proposal, with each record's text, is in proposals/trf-14.org.

    This change does not invalidate standing records

    Agree, revise, defer or abandon?
```

Edges: (record) cites UC-20261202-h0xd §3; (record) cites UC-20261202-kcn4 §2; (record) cites F-20261028-1mkt; (record) uses UL-20261028-wm45; (record) uses UL-20261128-yyb8; (record) uses UL-20261015-5wrg; (record) uses UL-20261015-aycy; (record) uses UL-20261015-qzvs; (record) uses UL-20261202-za86

## Invalidated sentences

Standing records only, quoted exactly as the records database holds them (read 2026-12-03); withdrawn records and plans are left as written. None is written before the record keeper agrees.

Count: 1 item, which holds only if the format is org (question 1).

1. `UI-20261202-nw1z: The reply that shows a proposal`, its example, invalidated by `IO-20261203-ezpt: A review file holds the proposal's name and status, each record's text and each retirement's reason`:
   ```
       The proposal, with each record's text, is in proposals/trf-14.json.
   ```
   Replacement, in `UI-20261203-483q: The reply that shows a proposal`:
   ```
       The proposal, with each record's text, is in proposals/trf-14.org.
   ```

## Checked and still true

- `ADR-20261202-0v53: Send each record change as its smallest unique representation`: the files are features built under it, as its §Consequences says; what recs-db sends from each file is the representation its §Context lists.
- `ADR-20261202-00dr §Consequences: Number each kind of record, and proposals, from a sequence of its own that the service draws` ("names each new record by a handle of its own, which the service replaces, in the records' text and edges"): the service replaces handles in what it writes; the file keeps them and gains the identifiers beside them.
- `ADR-20261202-tce7 §Decision: Each term and each bounded context is a record of its own`: the BELONGS_TO property is the edge it decides.
- `BR-20261202-w20k: A proposal has a title`: every proposal file has `#+TITLE:`; a file without one is sent without a title and refused.
- `UC-20261202-gwsw §6`, `UC-20261202-htdx §4, §4c`, `UC-20261202-h0xd §3`: say what an actor does, not how; the files are the spoke they name by doing so (`rework.org`, 2026-12-02).
- `UC-20261202-n4ej §1: Draft a record in its category's form` ("the template and the examples for the record's category"): the text of a record in a file is that form.
- `ADR-20261128-1kjw: Write the knowledge base in org`: about the knowledge base only.
- `ADR-20261026-y9zt: A record refers to another record by an org link to its file`, `ADR-20261128-0x9q §Context` (records once kept as org files): about how the records were kept, not about these files; `y9zt` is stale for its own reason (it is among `check citations`' lines).

## Dry run

Run 2026-12-03 (UTC) on a fresh throwaway store in the session's scratchpad; the standing store (served on port 4790) was not written, and afterwards still held no IO record and no `BR-20261203-rqpt`. Loaded from `docs/` with `mix recs.load_org ../docs --store <scratch>/store` from `service/` ("no refusals"). The service ran against it with `RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_STORE=<scratch>/store RECS_PORT=4797 RECS_RELATE_ADDRESS=bolt://127.0.0.1:17697 mix run --no-halt` (the first start found the loader's writer lock not yet released and stopped; the second started), and each command ran from `recs_db/` with `RECS_SERVICE=http://127.0.0.1:4797 ./recs-db`. Replayed in order, each exit 0: `ul-abandoned.json` proposed and accepted; `change-1-records-in-relate.json` proposed and accepted; `change-2-history-in-the-graph.json` proposed and accepted; `ADR-20261015-p3cx` retired with change 3's reason; `ul-invalidated-sentence.json` proposed and accepted; `change-the-standing-records.json` proposed and accepted; then `proposal-node.json` proposed and its 45 records accepted. Every projection and `check citations` (21 lines) then matched the standing store's line for line.

```
== check form io-proposal-file.json
The change would be applied; nothing was written.
exit 0
== propose io-proposal-file.json
Applied at 2026-12-03T01:04:26.332062274Z
exit 0
== accept its 5
Applied at 2026-12-03T01:04:26.545040095Z
exit 0
== check citations, after
exit 1 (21 lines)
identical to before
== projection IO
IO-20261203-8wg2: A record in a file is a heading of its handle or identifier and its title, a drawer of its kind and edges, and its text
IO-20261203-ezpt: A review file holds the proposal's name and status, each record's text and each retirement's reason
IO-20261203-v6d1: A revision file names its proposal and holds only the records and retirements it replaces, adds or removes
IO-20261203-z7x3: A proposal file holds the proposal's title, each record it proposes under a handle, and each retirement with its reason
== lineage UI-20261202-nw1z
Supersedes:
  UI-20261128-5qtt: The reply that shows a proposal (Superseded)
Superseded by:
  UI-20261203-483q: The reply that shows a proposal (Accepted)
```

The versions are the throwaway store's. What it shows: the five records are well formed and well joined against the standing records with the proposal-node change in them, and add no line to `check citations`. The service run was today's, so it shows nothing of the proposal operations, handles or the file's mapping, none of which exists yet. The business rule draft (`rework-material/drafts/bc-business-rule/`) was proposed and accepted after these, in the same run. The service was stopped by its pid.

## Candidate words awaiting agreement

None is written into a standing record before the record keeper agrees to it.

- The four IO titles.
- "revision file".
- The file's keywords and properties: `#+TITLE:`, `#+PROPOSAL:`, `#+REVISES:`, `#+STATUS:`; `KIND`, `SUPERSEDES`, `BELONGS_TO` (agreed as the edge's name), `CITES`, `USES`, `CALLS`, `IMPORTS` (the edges' names), `IDENTIFIER` (over org's own `ID`, which org-id reads as a link target); the headings `Retire` and `Remove`; `from`, for the part that holds an edge.
- The handle's written form, `?` and a word of lowercase letters, digits and hyphens.
