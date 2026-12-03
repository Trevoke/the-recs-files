# Bring the standing records into the direction rules, in place, in the migration

First draft, 2026-12-03 (UTC), of the first of three proposals (`rework.org`, e7fa076, a8e5f4c): bring the standing records into the direction table, before the block record and the four terms. It states the record keeper's decisions in `rework.org`: "Every record is a hub, and edges flow in one direction, outwards from the use case"; the table (as revised in e7fa076); "A record of any category may also cite records of its own category"; "No edges form a loop anywhere in the graph"; and "The repair is done in place, in the one-time migration, as the renumbering is".

Nothing here is a record change. It was proposed and accepted into a throwaway store only (see "Dry run"). Beside this file:
- `edge-direction-repair.json`: the three records of the proposal.
- `edge-edits.json`: the edit list, the migration's input (plan `rework-material/plans/proposal-node-service.md`, Tasks 39-40), not records. Each entry is one edge of one standing record, dropped or added, with why, and the sentence of the record's text that changes with it.

## Reading guide

1. `BR-20261203-f00j: A record cites only its own category and the categories its category points to` (new)
2. `BR-20261203-0zhs: No chain of citations leads back to the record it starts from` (new)
3. `ADR-20261203-s2t3: Migrate the records once: renumber each record and bring its citations into the categories each category points to in place, and write a node for each past proposal at its own versions` (successor of `ADR-20261202-2ay3: Migrate the records once: renumber each record in place, and write a node for each past proposal at its own versions`)

Nothing standing cites `ADR-20261202-2ay3` (`recs-db cited-by`, 2026-12-03), so no record takes a successor for repointing. The plan and the service's code cite it; the plan keeps its citations, and the code's are left to the sweep the migration's pairs file serves.

Count: 2 BR, 1 ADR; 2 new, 1 successor.

## Open

### The question: does a use case keep naming the use cases that call it?

We are in `UC-20261202-n4ej §2: Draft a record in its category's form`.
- §2: the agent drafts the record in its category's form

`IO-20261203-gkx5: A use case's text gives its fields and parts by its section headings and the keys of its lines`, its section names and its field:
```
    section-name  = "Primary actor" / "Scope" / "Level" / "Used by" / "Precondition"
```
```
- used_by: "Used by". Absent, the use case is used by none.
```

`UC-20261202-n4ej: Draft a record in its category's form`, its "Used by" section:
```
** Used by
`UC-20261202-gwsw §4: Create a proposal`; `UC-20261202-htdx §2: Revise a proposal`
```

`rework.org` (50821a3): "No edges form a loop anywhere in the graph, and the way back is `cited-by`, never a written edge." This proposal states the loop rule as `No chain of citations leads back to the record it starts from` (proposed).

The situation: a use case that others call names its callers in its "Used by" section, and each name is a citation of the caller. The caller calls it from a step, so every call makes a loop. Three standing use cases do this: `UC-20261202-n4ej`, `UC-20261202-n46e: Validate a proposal against the standing records` and `UC-20261202-n5w2: Find the sentences a proposal invalidates`, eight citations in all. With the user interfaces' citations of use cases (the next question), they are what keeps the proposal use cases in one loop after the settled edits.

The one where Ola reads "Draft a record in its category's form" after the migration
Before the migration, `UC-20261202-n4ej` holds the "Used by" section above, and `UC-20261202-gwsw §4` and `UC-20261202-htdx §2` each call it.

Under no "Used by" section:
1. The migration removes the "Used by" section and its two citations from `UC-20261202-n4ej`, and from the other two use cases.
2. Proposal (2) supersedes `IO-20261203-gkx5` without the "Used by" section or the used_by field.
3. Ola asks `recs-db cited-by UC-20261202-n4ej` and reads `Create a proposal` and `Revise a proposal`.

Under a "Used by" section kept as text, with no citation:
1. The migration drops the two citations and keeps the section's text.
2. recs-db reads the section as the used_by field, and writes no citation from it.
3. Ola reads the section in the record. When `Revise a proposal` is superseded on 4 December, nothing points at the section, and it still names `UC-20261202-htdx`.

Question: at step 1, does the migration remove the "Used by" section, or keep its text with no citation?

Recommendation: remove it. `rework.org` makes `cited-by` the way back, and a section that cites nothing goes stale with no check to find it.

Also open (one line each; not framed):
- A user interface names the use case steps it serves, in its "Presents" line, in its body ("At `Create a proposal §6a2`, then say…", "that step is the first of `Revise a proposal`") and in its examples ("Back to `UC-20261202-gwsw §3: Create a proposal`"). The "Presents" lines are reversed in the edit list, but no record settles how a user interface tells its cases apart without naming the steps. This covers 11 citations from 5 user interfaces.
- `F-20261028-1mkt: The agent cites a record` gives the form of every citation in the five user interfaces ("Each citation in it is written as … has it"). A user interface may not cite a feature, and a feature takes no successor, so where that form goes is not settled (5 citations).
- A bounded context's text uses terms ("of record changes and of sweeping words") and holds a USES edge to each (4 edges, 2 loops with the terms that belong to it). The table gives a bounded context no category to point to, while `rework.org` (602519a) gives every record whose text uses a term a USES edge to it.
- `UC-20261202-kcn4 §1a: Agree to a proposal` ("A review has just shown the proposal: continue at 3") cites `UC-20261202-h0xd §4: Review a proposal`, which calls it: an extension that names its caller.
- Six architectural decisions cite one another in a loop (ADR-00dr, 09ta, 0hh9, 0v53, 3j3g, 3v8t; 10 citations). Which way each goes is a reading of their arguments.
- `UL-20261202-vjda: Version` and `UL-20261202-x1rd: Record change` each use the other.
- `IO-20261203-as63` (the proposal's JSON) and `IO-20261203-x0p7` (the service's answer) cite each other.
- `IO-20261203-wfrx` cites `IO-20261203-7jmf` for what a block is and how a record is named, and `IO-20261203-7jmf` cites it back. `rework.org` settles the direction (no text form cites the record in a file), and proposal (2) supersedes both. Whether the migration still drops that citation, with its three sentences, depends on proposal (2) standing first.

## To confirm at the reading (agreeing to the records as drafted confirms them)

- **Placement.** The two rules are business rules: each constrains what the records may hold, whatever realizes the recs files, as `BR-20261203-rqpt: A term belongs to one bounded context` does. They are two records because the record keeper decided them apart (5604ecf and 88ed545 for the table, 50821a3 for loops).
- **Wording.** They say "cites, uses, calls, imports or belongs to" in place of "edge", which proposal (3) defines. Once it stands, they use the word.
- **Examples.** The examples say the citation breaks the rule. No record says the recs files refuse such a proposal: no write rule is decided.
- **What the rules cite.** The rules cite nothing but terms, so nothing points back at them from another category.
- **Features and user workflows** stand outside the rule: they keep the citations it forbids until records of other categories replace them. Their 12 forbidden citations and their one loop are listed under "Left as they are".
- **The ADR successor** names neither business rule, since an architectural decision points only to architectural decisions and terms. It says what the migration does in its own words. It drops its two USES of the bounded contexts, as an architectural decision points to none, and keeps the text that names them ("to the proposal context", "to Record management").
- **What the edit list reverses.** Where a forbidden citation means the same written the other way, the edit list writes it from the record the table lets cite:
  - an I/O format's citation of the step it serves becomes the step's citation of the I/O format;
  - a data description invariant's citation of the rule it restates becomes the rule's citation of that invariant (`BR-20261202-w20k` cites `DD-20261203-fzpa §v1`);
  - `ADR-20261202-3j3g §Context`'s citation of `Create a proposal §2, §4, §5` becomes those three steps' citation of the decision.
- **What the edit list drops.** It drops a citation with no allowed reverse, or whose reverse already stands (a user interface's citation of the business rule that cites it).
- **gpn4.** `UC-20261202-gpn4` var 1 drops its calls of two user workflows and keeps its text, which names the use cases still to be drafted ("_supersedes an accepted record_", "_retires an accepted record_").
- **09ta.** `ADR-20261202-09ta` drops its USES of the proposal context and keeps "in the proposal context" in its text.
- **Presents lines.** The use case side of each "Presents" line is added now, though the user interface side waits on the open question; the migration applies the whole list at once.
- **Which records the list covers.** The edit list is drawn against the standing records of 2026-12-03. Task 39 draws it again against the store it migrates. A record superseded by then (proposal (2) supersedes `IO-20261203-gkx5`, `8r65`, `5jnz`, `wfrx` and `7jmf`) is covered by its successor, which must already hold the rules.

## The records, in full

### `BR-20261203-f00j: A record cites only its own category and the categories its category points to` (BR)

```
Rule: A record cites, uses, calls, imports or belongs to only a record of its own category or of a category its category points to: a use case points to user interfaces, business rules, performance requirements, I/O formats, data descriptions, architectural decisions and terms; a user interface to style guides, I/O formats, data descriptions, architectural decisions and terms; a business rule to user interfaces, data descriptions, architectural decisions and terms; an I/O format to data descriptions, architectural decisions and terms; a data description to architectural decisions and terms; a style guide, a performance requirement and an architectural decision to terms; a term to bounded contexts; a bounded context to no other category.

1. The one where a use case step cites the screen it shows
Given the use case "Renew a loan" and the user interface "The renewal screen" stand
When Ola proposes a successor of "Renew a loan" whose step 3 cites "The renewal screen"
Then step 3 cites "The renewal screen", as a use case points to user interfaces

2. The one where a user interface cites the step it serves
Given the use case "Renew a loan" and the user interface "The renewal screen" stand
When Ola proposes a successor of "The renewal screen" that cites step 3 of "Renew a loan"
Then the citation breaks the rule, as a user interface points to no use case; step 3 of "Renew a loan" cites "The renewal screen" instead

3. The one where an architectural decision cites another
Given the architectural decision "Serve the records service over HTTP" stands
When Ola proposes an architectural decision whose context cites "Serve the records service over HTTP"
Then the citation holds, as a record may cite its own category
```

Edges: uses `UL-20261015-0twc: Record`, `UL-20261015-3avc: Category`, `UL-20261015-jvrn: Term`, `UL-20261015-aycy: Citation`.

### `BR-20261203-0zhs: No chain of citations leads back to the record it starts from` (BR)

```
Rule: No record cites, uses, calls, imports or belongs to a record from which a chain of citations, uses, calls, imports and belongings leads back to it.

1. The one where an I/O format cites the one that cites it
Given the I/O format "A record in a file" cites the I/O format "A use case's text", and both stand
When Ola proposes a successor of "A use case's text" that cites "A record in a file"
Then the citation breaks the rule, as "A use case's text" would lead back to itself

2. The one where three decisions close a loop
Given the architectural decision "Retry from one queue" cites "Queue jobs in Postgres", which cites "Run one database", and all three stand
When Ola proposes a successor of "Run one database" whose context cites "Retry from one queue"
Then the citation breaks the rule, as "Run one database" would lead back to itself through the other two

3. The one where two decisions cite a third
Given the architectural decisions "Retry from one queue" and "Queue jobs in Postgres" each cite "Run one database", and all three stand
When Ola proposes a decision that cites both "Retry from one queue" and "Queue jobs in Postgres"
Then the citations hold, as no chain leads back to the new decision
```

Edges: uses `UL-20261015-0twc: Record`, `UL-20261015-aycy: Citation`.

### `ADR-20261203-s2t3: Migrate the records once: renumber each record and bring its citations into the categories each category points to in place, and write a node for each past proposal at its own versions` (ADR)

Supersedes `ADR-20261202-2ay3`. Its edges are the predecessor's, less its two USES of `BC-20261202-rjt8` and `BC-20261202-rngh`. What changes in its text:

§Context gains a paragraph after its last:
```
Measured on 2026-12-03, 834 citations, uses, calls, imports and belongings
joined standing records. 55 joined a record to a category its category does
not point to: 43 from records of the categories still drafted, and 12 from
features and user workflows. Seven groups of records cited one another in a
loop, one of them two user workflows. A record holding such a citation could
take a successor, and with it every record that cites it, which supersedes
most of the standing records again; or the migration could bring each
citation into the categories each category points to where it stands, as it
renumbers.
```

§Decision:
```
under, and links the six terms written since, as the record keeper placed
them: Proposal and Invalidated sentence to the proposal context, and Record
change, Agent, Abandoned (a record's) and Recs files to Record management.
```
becomes
```
under, links the six terms written since, as the record keeper placed
them: Proposal and Invalidated sentence to the proposal context, and Record
change, Agent, Abandoned (a record's) and Recs files to Record management,
and brings each standing record's citations, uses, calls, imports and
belongings into the categories its category points to, with no loop, in
place: one the categories forbid is written the other way, from the record
they let cite, where it means the same written that way, and dropped where it
does not, each with the sentence of the record's text that names it. A
feature's and a user workflow's are left as they are.
```

§Consequences:
```
The migration departs from two decisions, once. It changes accepted records
without superseding them, when it renumbers them and when it links each term
to its bounded context; and it writes versions that do not come through the
clock node.
```
becomes
```
The migration departs from two decisions, once. It changes accepted records
without superseding them, when it renumbers them, when it links each term
to its bounded context, and when it writes a citation the other way or drops
it; and it writes versions that do not come through the clock node.
```
and, after "outside the records reads them without the service.":
```
Each citation written
the other way or dropped, and each sentence that changes with it, is listed
record by record in an edit list the migration reads, as it reads the
titles of the past proposals. A feature or a user workflow keeps citations
the categories forbid until records of other categories replace it.
```

## The edit list (`edge-edits.json`)

Drawn from the standing store of 2026-12-03 under the table as revised in e7fa076. `ADR-20261202-2ay3`'s own two forbidden citations go with its successor and are not in the list. 21 drops and 24 additions, all settled; the open groups are not in the list.

Reversed (12 forbidden citations dropped, 24 written the other way):
- An I/O format's citation of a use case step becomes the step's citation of the I/O format:
  - `IO-20261203-gkx5`, `IO-20261203-5jnz` and `IO-20261203-8r65` cite `UC-20261202-n4ej §1`; `UC-20261202-n4ej` cites each from 1.
  - `IO-20261203-wfrx` cites `UC-20261202-n4ej §1, §2b`; `UC-20261202-n4ej` cites it from 1 and from 2b. Its sentence changes:
    ```
    Whether the Lean compiles is not read from the text; compiling it tells, as UC-20261202-n4ej §2b gives.
    ```
    becomes
    ```
    Whether the Lean compiles is not read from the text; compiling it tells.
    ```
  - `IO-20261203-as63` and `IO-20261203-8x1n` cite `UC-20261202-gwsw §6`; the step cites each from 6.
  - `IO-20261203-ee61` cites `UC-20261202-htdx §4`; the step cites it from 4.
  - `IO-20261203-gt7r` cites `UC-20261202-h0xd §3`; the step cites it from 3.
- A data description invariant's citation of a business rule becomes the rule's citation of the invariant:
  - `DD-20261203-fzpa` §v1 cites `BR-20261202-w20k`; the rule cites `DD-20261203-fzpa §v1`.
  - `DD-20261203-fzpa` §v4 cites `BR-20261202-ew84`; the rule cites `DD-20261203-fzpa §v4`.
  - `DD-20261203-rqsw` §v4 cites `BR-20261203-rqpt`; the rule cites `DD-20261203-rqsw §v4`.
- `ADR-20261202-3j3g` §Context cites `UC-20261202-gwsw §2, §4, §5`; steps 2, 4 and 5 each cite `ADR-20261202-3j3g §Context`.
- The "Presents" line of each user interface (its own side waits on the open question; see "Open"):
  - `UC-20261202-gwsw` cites `UI-20261202-nw6q` from 6a2.
  - `UC-20261202-n46e` cites `UI-20261202-nw6q` from 1a1, and `UI-20261202-q1rx` from 2a1.
  - `UC-20261202-n0rm` cites `UI-20261202-q8av` from 2a.
  - `UI-20261202-rce8` is cited from `UC-20261202-gwsw` 6b1, `UC-20261202-htdx` 4b1 and `UC-20261202-kcn4` 5b1.
  - `UI-20261203-wc6q` is cited from `UC-20261202-h0xd` 3 and `UC-20261202-kcn4` 2.

Dropped (9; no allowed reverse, or its reverse already stands; no text changes):
- I/O format to business rule: `IO-20261203-8x1n` → `BR-20261202-w20k`, `IO-20261203-ee61` → `BR-20261202-fkdw`, `IO-20261203-gt7r` → `BR-20261202-w20k`.
- I/O format to user interface: `IO-20261203-gt7r` → `UI-20261203-wc6q` (which cites it already).
- User interface to business rule: `UI-20261202-nw6q` → `BR-20261202-73pr`, `UI-20261202-q8av` → `BR-20261202-f4mf` (each rule cites its user interface already, from its examples).
- Architectural decision to bounded context: `ADR-20261202-09ta` §Consequences USES `BC-20261202-rjt8`.
- Use case to user workflow: `UC-20261202-gpn4` var 1 CALLS `UW-20261014-wewg` and `UW-20261014-zb7e`.

What the list leaves, by its simulation on the standing graph: 20 forbidden citations outside features and user workflows, and 7 loops, one of them the two user workflows'. All of them are in the question and the "Also open" items:
- the "Used by" sections;
- the user interfaces' citations of use cases and of `F-20261028-1mkt`;
- the bounded contexts' USES;
- the architectural decision loop, Version and Record change, `IO-20261203-as63` and `IO-20261203-x0p7`, `IO-20261203-wfrx` and `IO-20261203-7jmf`;
- the user workflow loop.

## Left as they are: features and user workflows

The edit list leaves these features and user workflows, and their citations, as they stand:
- `F-20261114-18sq` cites `UW-20261014-q1yj` (from 1).
- `UW-20261015-nqdn` cites `F-20261015-38qf` (from 3).
- `UW-20261028-838j` cites `F-20261028-1mkt` (from 3) and `F-20261114-18sq` nine times (from 1, 1a, 1b, 2, 4, 4b, 5, 6, 7b).
- `UW-20261014-q1yj` and `UW-20261014-wewg` cite each other (from 4a and 1a): a loop.

## Invalidated sentences

None in a standing record. The text the migration changes in place is in the edit list, not invalidated sentences; this proposal invalidates only what `ADR-20261202-2ay3` decided, and its successor holds it.

## Dry run

Run 2026-12-03 (UTC) on a fresh throwaway store in the session's scratchpad; the standing store (port 4790) was not written, and afterwards held neither new business rule.
- **Store and service:** loaded from `docs/` with `mix recs.load_org` ("no refusals"), served on 4797 against Bolt 17697.
- **Replay:** in order, each proposed and accepted, each exit 0: `ul-abandoned.json`, change 1, change 2; `ADR-20261015-p3cx` retired with change 3's reason; `ul-invalidated-sentence.json`, `change-the-standing-records.json`, `proposal-node.json`, `io-proposal-file.json`, `bc-business-rule.json`, `dd-proposal.json`. Every projection and `check citations` (21 lines) then matched the standing store's.

```
== check form
The change would be applied; nothing was written.
exit 0
== propose
Applied at 2026-12-03T19:43:18.005595473Z
exit 0
== accept
Applied at 2026-12-03T19:43:18.197641801Z
exit 0
== check citations after: exit 1 (21 lines)
identical
== projection BR (the change's lines)
BR-20261203-0zhs: No chain of citations leads back to the record it starts from
BR-20261203-f00j: A record cites only its own category and the categories its category points to
== lineage ADR-20261202-2ay3
Superseded by:
  ADR-20261203-s2t3: Migrate the records once: renumber each record and bring its citations into the categories each category points to in place, and write a node for each past proposal at its own versions (Accepted)
```

The service read each business rule's three examples as its parts. It was stopped by its pid, and nothing was left on the scratch store.

The edit list was not applied: the migration that reads it is the plan's (Tasks 35-40). It was checked by simulation against the standing graph instead:
- every drop names an edge that stands;
- after it, the forbidden citations and loops that remain are exactly the open ones above.

## Candidate words awaiting agreement

None is written into a standing record before the record keeper agrees to it.
- The three titles.
- "Points to", for what a category may cite; "chain", for a run of citations; "belongings", for a term's links to its bounded context; "loop".
- The category names in the rule: "user interface", "performance requirement", "style guide", "I/O format", "data description", "business rule", "architectural decision", "bounded context", "term", "use case".
- "Edit list", for the migration's input beside the pairs file.
