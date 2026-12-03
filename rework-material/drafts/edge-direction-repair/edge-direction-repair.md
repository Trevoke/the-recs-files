# Bring the standing records into the direction rules, in place, in the migration (accepted)

Accepted (record keeper, 2026-12-03) into the records database: proposed at version 2026-12-03T20:41:16.021939424Z, accepted at version 2026-12-03T20:41:16.236515130Z, the 3 records of `edge-direction-repair.json`, with the candidate words and "To confirm" choices below. The edit list (`edge-edits.json`, drawn by `edge-edits-generator.py`) is applied in place by the migration and drawn again at the plan's Task 39. `check citations` stayed at 21 lines. What follows is the draft as it was agreed.

Third draft, 2026-12-03 (UTC), of the first of three proposals (`rework.org`, e7fa076, a8e5f4c), revised under the record keeper's answers of the same day (a8723b1, f52063e, 61fc9c3, 7813e0c, c3a7def): bring the standing records into the direction table, before the block record and the four terms. It states the record keeper's decisions in `rework.org`: "Every record is a hub, and edges flow in one direction, outwards from the use case"; the table (as revised in e7fa076 and 61fc9c3); "A record of any category may also cite records of its own category"; "No edges form a loop anywhere in the graph"; and "The repair is done in place, in the one-time migration, as the renumbering is".

Nothing here is a record change. It was proposed and accepted into a throwaway store only (see "Dry run"). Beside this file:
- `edge-direction-repair.json`: the three records of the proposal.
- `edge-edits.json`: the edit list, the migration's input (plan `rework-material/plans/proposal-node-service.md`, Tasks 39-40), not records. Each entry is one edge of one standing record, dropped or added, or one field removed, with why, the decision in `rework.org` it applies, and the text of the record that changes with it (old and new, exactly).

## Reading guide

1. `BR-20261203-f00j: A record cites only its own category and the categories its category points to` (new)
2. `BR-20261203-0zhs: No chain of citations leads back to the record it starts from` (new)
3. `ADR-20261203-s2t3: Migrate the records once: renumber each record and bring its citations into the categories each category points to in place, and write a node for each past proposal at its own versions` (successor of `ADR-20261202-2ay3: Migrate the records once: renumber each record in place, and write a node for each past proposal at its own versions`)

Nothing standing cites `ADR-20261202-2ay3` (`recs-db cited-by`, 2026-12-03), so no record takes a successor for repointing. The plan and the service's code cite it; the plan keeps its citations, and the code's are left to the sweep the migration's pairs file serves.

Count: 2 BR, 1 ADR; 2 new, 1 successor.

## Open

No question stops this draft. Each decision the repair needed is in `rework.org`, the last of them c3a7def: a bounded context is described by its purpose, in words no term defines, and the record keeper agreed the three wordings.

Also open (one line each; not framed):
- For proposal (2): its successor of `IO-20261203-gkx5` drops the "Used by" section name and the used_by field (a8723b1). If proposal (2) stands before the migration, the wfrx and Used by entries of the edit list apply to records it has superseded, and Task 39 draws them against its successors instead.

## To confirm at the reading (agreeing to the records as drafted confirms them)

- **Placement.** The two rules are business rules: each constrains what the records may hold, whatever realizes the recs files, as `BR-20261203-rqpt: A term belongs to one bounded context` does. They are two records because the record keeper decided them apart (5604ecf and 88ed545 for the table, 50821a3 for loops).
- **Wording.** They say "cites, uses, calls, imports or belongs to" in place of "edge", which proposal (3) defines. Once it stands, they use the word.
- **Examples.** The examples say the citation breaks the rule. No record says the recs files refuse such a proposal: no write rule is decided.
- **The rule's own edges.** The rules cite nothing but terms, and their examples name only made-up records (7813e0c).
- **Features and user workflows** stand outside the rule: they keep the citations it forbids until records of other categories replace them (listed under "Left as they are").
- **The ADR successor** names neither business rule, since an architectural decision points only to architectural decisions and terms. It drops its two USES of bounded contexts and keeps the text that names them. It keeps its three citations from §Consequences (`ADR-20261128-zvqv`, `ADR-20261128-agq7`, `ADR-20261202-3v8t`): it rests on those decisions, which it names as the ones it departs from.
- **Text changes go in the edit list, in place,** with the edges: every sentence that changes with a dropped citation, the "Used by" sections, the user interfaces' served steps, citation sentences and sample output, the definition of `UL-20261202-vjda: Version`, and the three bounded contexts' descriptions. None takes a successor. `Version` is a term whose definition changes in place ("The time a record change is written, shared by every record and status change in it." becomes "The time a set of record and status changes is written together."), as f52063e words it.
- **The user interface rewrites.** Each one removes the "Presents" paragraph and every sentence and example line that names a use case step. The cases a step told apart are kept by what happened instead:
  - `UI-20261202-nw6q`: "Where the record keeper's change was being proposed" / "Where it was already proposed";
  - `UI-20261202-rce8`: "Where the change was a proposal being made" / "Where it was a revision or an acceptance".
  Every record an example names, the "Back to" lines included, is a made-up EX record (7813e0c).
- **Architectural decisions that cite what follows from them.** The six §Consequences citations dropped (f52063e) each leave their sentence true:
  - `ADR-20261202-00dr` "as they already carry one clock on" (was → `3v8t`), and its handle sentence (was → `0v53`);
  - `ADR-20261202-09ta`'s first paragraph (was → `0hh9`);
  - `ADR-20261202-0hh9` "Records and proposals are numbered beside the versions, each from a sequence of its own" (was → `00dr` and `09ta`);
  - `ADR-20261202-3j3g` "the decision that the service draw each identifier's number [answers] the second" (was → `00dr`). It still names, by description, a decision that follows from it. Rewording it to drop that clause is the alternative.
- **The rest of the architectural decisions, checked for the same pattern.** Each other §Consequences citation names a decision it rests on, so each stays:
  - `ADR-20261202-3j3g` → `ADR-20261015-q54w` (the ubiquitous language decision it relies on), `ADR-20261128-dwfj` and `ADR-20261128-jkhk` (both earlier);
  - `ADR-20261202-09ta` → `ADR-20261128-agq7` (earlier);
  - `ADR-20261019-bwyc` → `ADR-20261019-71m6` (rendering, which the skill flow relies on; `71m6` says nothing of the skill flow).
- **What the edit list reverses.** Where a forbidden citation means the same written the other way, the edit list writes it from the record the table lets cite:
  - an I/O format's citation of the step it serves, or of the business rule it holds for;
  - a data description invariant's citation of the rule it restates;
  - `ADR-20261202-3j3g §Context`'s citation of `Create a proposal §2, §4, §5`;
  - a user interface's "Presents" line.
  It drops a citation with no allowed reverse, or whose reverse already stands.
- **Edges dropped with their text kept.** `UC-20261202-gpn4` var 1 keeps its text, which names the use cases still to be drafted. `ADR-20261202-09ta` keeps "in the proposal context". `UC-20261202-kcn4 §1a` keeps "A review has just shown the proposal: continue at 3" (f52063e).
- **The bounded contexts.** Each of the three takes the record keeper's wording verbatim (c3a7def), in place, and drops its USES of terms, so a bounded context cites nothing. `BR-20261203-f00j` needs no change for it: its rule line already ends "a bounded context to no other category", and its examples name no bounded context. The citations of the bounded contexts by terms (BELONGS_TO) and by `ADR-20261202-09ta`'s text stay as they are.
- **wfrx.** `IO-20261203-wfrx` drops its citation of `IO-20261203-7jmf` with three sentences. Until proposal (2)'s block record stands, it no longer says where a block and a name are defined.
- **Which records the list covers.** The edit list is drawn against the standing records of 2026-12-03, and Task 39 draws it again against the store it migrates.

## The records, in full

### `BR-20261203-f00j: A record cites only its own category and the categories its category points to` (BR)

```
Rule: A record cites, uses, calls, imports or belongs to only a record of its own category or of a category its category points to: a use case points to user interfaces, business rules, performance requirements, I/O formats, data descriptions, architectural decisions and terms; a user interface to style guides, I/O formats, data descriptions, architectural decisions and terms; a business rule to user interfaces, I/O formats, data descriptions, architectural decisions and terms; an I/O format to data descriptions, architectural decisions and terms; a data description to architectural decisions and terms; a style guide, a performance requirement and an architectural decision to terms; a term to bounded contexts; a bounded context to no other category.

1. The one where a use case step cites the screen it shows
Given the use case "Renew a loan" and the user interface "The renewal screen" stand
When Ola proposes a successor of "Renew a loan" whose step 3 cites "The renewal screen"
Then step 3 cites "The renewal screen", as a use case points to user interfaces

2. The one where a user interface cites the step it serves
Given the use case "Renew a loan" and the user interface "The renewal screen" stand
When Ola proposes a successor of "The renewal screen" that cites step 3 of "Renew a loan"
Then the citation breaks the rule, as a user interface points to no use case; step 3 of "Renew a loan" cites "The renewal screen" instead

3. The one where an architectural decision cites another
Given the architectural decision "Serve the catalogue over HTTP" stands
When Ola proposes an architectural decision whose context cites "Serve the catalogue over HTTP"
Then the citation holds, as a record may cite its own category
```

Edges: uses `UL-20261015-0twc: Record`, `UL-20261015-3avc: Category`, `UL-20261015-jvrn: Term`, `UL-20261015-aycy: Citation`.

### `BR-20261203-0zhs: No chain of citations leads back to the record it starts from` (BR)

```
Rule: No record cites, uses, calls, imports or belongs to a record from which a chain of citations, uses, calls, imports and belongings leads back to it.

1. The one where an I/O format cites the one that cites it
Given the I/O format "The loan export" cites the I/O format "The date format", and both stand
When Ola proposes a successor of "The date format" that cites "The loan export"
Then the citation breaks the rule, as "The date format" would lead back to itself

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

Drawn from the standing store of 2026-12-03, under the table as revised in 61fc9c3 and the answers of a8723b1 and f52063e. `ADR-20261202-2ay3`'s own two forbidden citations go with its successor and are not in the list. In all: 59 citations dropped, 28 added, 3 fields removed, and 39 text changes, each given exactly in the file.

**Reversed** (the table; 15 forbidden citations dropped, 18 written the other way):
- I/O format → use case step becomes the step citing the I/O format:
  - `IO-20261203-gkx5`, `5jnz` and `8r65` → `UC-20261202-n4ej §1`;
  - `IO-20261203-wfrx` → `UC-20261202-n4ej §1, §2b`, with its sentence "compiling it tells, as UC-20261202-n4ej §2b gives." cut to "compiling it tells.";
  - `IO-20261203-as63` and `8x1n` → `UC-20261202-gwsw §6`;
  - `IO-20261203-ee61` → `UC-20261202-htdx §4`;
  - `IO-20261203-gt7r` → `UC-20261202-h0xd §3`.
- I/O format → business rule becomes the rule citing the I/O format (BR → IO, 61fc9c3): `IO-20261203-8x1n` and `gt7r` → `BR-20261202-w20k`; `IO-20261203-ee61` → `BR-20261202-fkdw`.
- Data description invariant → business rule becomes the rule citing the invariant: `DD-20261203-fzpa` §v1 → `BR-20261202-w20k`, §v4 → `BR-20261202-ew84`; `DD-20261203-rqsw` §v4 → `BR-20261203-rqpt`.
- `ADR-20261202-3j3g` §Context → `UC-20261202-gwsw §2, §4, §5` becomes steps 2, 4 and 5 citing it.

**User interfaces name no step they serve** (a8723b1; 11 citations of use cases dropped, 9 "Presents" lines written from the use case):
- The steps' new citations:
  - `UC-20261202-gwsw` 6a2 → `UI-20261202-nw6q`; 6b1 → `UI-20261202-rce8`;
  - `UC-20261202-n46e` 1a1 → `UI-20261202-nw6q`; 2a1 → `UI-20261202-q1rx`;
  - `UC-20261202-n0rm` 2a → `UI-20261202-q8av`;
  - `UC-20261202-htdx` 4b1 → `UI-20261202-rce8`;
  - `UC-20261202-kcn4` 5b1 → `UI-20261202-rce8`; 2 → `UI-20261203-wc6q`;
  - `UC-20261202-h0xd` 3 → `UI-20261203-wc6q`.
- In each of the five user interfaces, the text changes:
  - the "Presents" paragraph goes;
  - each sentence naming a step is reworded by what happened, or goes where the step was all it said;
  - each example heading "Example, at `…`" loses the step;
  - each "Back to" line in an example names a made-up use case.

**Sample output names only made-up records** (7813e0c: a made-up prefix no category uses, never a real record or prefix). Every record a user interface's example names takes the prefix EX, numbered EX-1 to EX-14 across the five, with titles from a lending library:
- `UI-20261202-nw6q`: `ADR-20261128-jkhk` and `ADR-20261203-m3vt` become `EX-2: Serve the catalogue over HTTP` and `EX-3: Serve the catalogue over HTTP and gRPC`; its "Back to" line names `EX-4 §3: Renew a loan`.
- `UI-20261202-q1rx`: `ADR-20261015-q54w §Context` becomes `EX-5 §Context: Speak the library's language`, and the quoted sentence becomes "Librarians and readers meet at the front desk."
- `UI-20261202-q8av`: `TRF-14: Define a quote` becomes `EX-6: Define a due date`.
- `UI-20261202-rce8`: `BR-20261202-ar64` becomes `EX-7: A citation names a step that exists`, its finding `EX-8: The loan screen` cites `EX-9 §7: Lend a book`, and its "Back to" line names `EX-4 §4: Renew a loan`.
- `UI-20261203-wc6q`: its three examples are rewritten whole. `BR-20261203-k7qd`, `UI-20261203-r9md`, `UI-20261202-nw6q`, `UI-20261202-rce8` and `UI-20261203-r9nx` become EX-10 to EX-14, the quoted replies become a library's, and `proposals/trf-14.org` becomes `proposals/withdrawn-books.org`.
- After the edits, no example in the five names a real identifier or prefix.

**A citation example cites a made-up record** (a8723b1; 5 citations of `F-20261028-1mkt: The agent cites a record` dropped):
- In each of the five, "Each citation in it is written as `F-20261028-1mkt: The agent cites a record` has it." becomes "Each citation in it is written as `EX-1 §2: A loan is renewed at most twice` is."
- `UI-20261202-q8av` gains a USES edge to `UL-20261015-aycy: Citation`, which the other four have.

**A use case has no "Used by" section** (a8723b1; 8 citations dropped, 3 fields removed):
- The section and the used_by field go from `UC-20261202-n4ej` (→ gwsw §4, htdx §2), `UC-20261202-n46e` (→ h0xd §2, htdx §4a2, kcn4 §4) and `UC-20261202-n5w2` (→ gwsw §5, htdx §3, n46e §2).

**The loops** (f52063e):
- `UC-20261202-kcn4` 1a → `UC-20261202-h0xd §4` is dropped; the text stays.
- Six §Consequences citations of decisions that follow are dropped; no text changes:
  - `ADR-20261202-00dr` → `0v53`, `3v8t`;
  - `ADR-20261202-09ta` → `0hh9`;
  - `ADR-20261202-0hh9` → `00dr`, `09ta`;
  - `ADR-20261202-3j3g` → `00dr`.
- `UL-20261202-vjda: Version` drops its USES of `Record change`, and its text becomes "The time a set of record and status changes is written together."
- `IO-20261203-as63` drops its citation of `IO-20261203-x0p7`, with "; it answers as IO-20261203-x0p7 gives." in its text.
- `IO-20261203-wfrx` drops its citation of `IO-20261203-7jmf` (d923dba). Its three sentences lose the citation:
  - "A block is as IO-20261203-7jmf gives it." goes;
  - "; name as IO-20261203-7jmf gives it" becomes "; name the handle or identifier of a data description";
  - ", as IO-20261203-7jmf gives;" becomes ";".

**A bounded context is described by its purpose and uses no term** (c3a7def; 4 USES dropped, 3 texts replaced with the record keeper's wordings, verbatim):
- `BC-20261202-rjt8: Proposal context`: "The bounded context of making, revising, agreeing to and abandoning proposals." becomes "Gives the people who decide what a project holds true one place to put forward a set of changes to it, rework that set, and approve or drop it whole."; its USES of `UL-20261202-za86: Proposal` goes.
- `BC-20261202-rngh: Record management`: "The bounded context of record changes and of sweeping words through a project." becomes "Keeps what a project has decided, defined and required written down and current, and carries a changed word into every place that uses it."; its USES of `UL-20261202-x1rd: Record change` and `UL-20261015-hw61: Sweep` go.
- `BC-20261202-s3d6: Record realization`: "The bounded context of taking a project from brainstorming to a realization of its records, and of checking that realization against them." becomes "Takes a project from first ideas to working software, and checks that the software does what the project has written down."; its USES of `UL-20261015-0twc: Record` goes.

**Dropped, no reverse needed** (the table; 6):
- `IO-20261203-gt7r` → `UI-20261203-wc6q`, which cites it already.
- `UI-20261202-nw6q` → `BR-20261202-73pr` and `UI-20261202-q8av` → `BR-20261202-f4mf`: each rule cites its user interface already.
- `ADR-20261202-09ta` → `BC-20261202-rjt8`.
- `UC-20261202-gpn4` var 1 → `UW-20261014-wewg` and `UW-20261014-zb7e`.

**What the list leaves**, by its simulation on the standing graph (every drop names a standing edge, every old text is found exactly once in its record):
- 12 forbidden citations, all from features and user workflows: 11 from user workflows, 1 from a feature.
- 1 loop: the two user workflows.
- Nothing else: every record of the categories still drafted holds the table and lies on no loop.
- No example in the five user interfaces names a real identifier or prefix, a use case step or a feature.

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
Applied at 2026-12-03T20:37:36.216724656Z
exit 0
== accept
Applied at 2026-12-03T20:37:36.393997301Z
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

The edit list was not applied: the migration that reads it is the plan's (Tasks 35-40). It was checked against the standing store instead:
- every old text is found in its record exactly;
- every drop names an edge that stands;
- after it, the forbidden citations and loops that remain are the ones under "What the list leaves".

## Candidate words awaiting agreement

None is written into a standing record before the record keeper agrees to it.
- The three titles.
- "Points to", for what a category may cite; "chain", for a run of citations; "belongings", for a term's links to its bounded context; "loop".
- The category names in the rule: "user interface", "performance requirement", "style guide", "I/O format", "data description", "business rule", "architectural decision", "bounded context", "term", "use case".
- "Edit list", for the migration's input beside the pairs file.
- In the rewritten user interfaces: "Where the record keeper's change was being proposed", "Where it was already proposed", "Where the change was a proposal being made", "Where it was a revision or an acceptance".
- The made-up prefix EX, used for every record the user interfaces' examples name (EX-1 to EX-14), and their library titles ("Renew a loan", "A loan is renewed at most twice", "Serve the catalogue over HTTP", …). No category uses EX.
- Not candidates: the three bounded contexts' descriptions, which the record keeper agreed word for word (c3a7def).
- `Version`'s new definition: "The time a set of record and status changes is written together" (f52063e's words).
