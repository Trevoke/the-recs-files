# The standing I/O records get their sections: the drafts

Ruling (rework.org, "The service and recs-db faults, 2026-12-16"): the I/O records
that already stand get their sections. How is a one-way door, so it is the
record keeper's to choose. Nothing here is sent; nothing in the store changed.

## The rule the sections come from

`IO-143 §Section: The text of an I/O record` (it is not held as a section yet, the very fault):
- §Section: each entry-key of each entry is a section, its key the entry-key, or
  the words it says where it is a uses edge; an entry of two entry-keys is two sections.

`ADR-180 §Decision: Store the graph of the records in a Relate database`:
- §Decision: each section a node of its own, held by its record.

`ADR-176 §Decision, §Consequences: Every change to what an accepted record says supersedes it`:
- §Decision: every change to what an accepted record says is a new record that supersedes it.
- §Consequences: an accepted record's status, and where its edges point, are the only
  things about it that change once it is written.

`ADR-193 §Consequences: Migrate the records once, in place`:
- §Consequences: the migration departed from ADR-176 and ADR-157 once, and is no precedent for either.

## The count (from `recs-db projection IO`, each text read by IO-143's grammar)

22 I/O records stand; 4 have no list of entries, so no sections, and need nothing:
IO-102, IO-107, IO-155, IO-166 (their lists are "The writer:" lists, which are no sections).
18 records get 101 sections:

| Record | n | Sections |
|---|---|---|
| IO-126 A record in a file | 12 | name, title*, KIND, SUPERSEDES*, BELONGS_TO, CITES, USES, CALLS, IMPORTS, citation, IDENTIFIER, text |
| IO-143 The text of an I/O record | 1 | Section |
| IO-147 Exit statuses and streams of recs-db | 4 | 0, 1, 2, 3 |
| IO-156 The text of a UI record | 1 | Section |
| IO-157 A handle or an identifier in a file | 4 | handle*, identifier, proposal-identifier, prefix |
| IO-158 A proposal file | 6 | title*, source record*†, proposal, record, retirement*, move |
| IO-159 The service's answer to a proposal | 9 | version*, proposal*, title*, ids, abandoned, dry_run, malformed, refused, error |
| IO-160 A revision file | 7 | revises, title*, record headed by an identifier†, record headed by a handle*†, retirement, move, removal |
| IO-161 The text of an architectural decision | 1 | Section |
| IO-162 The text of a use case | 11 | actor, scope, level, precondition, trigger, minimal_guarantee, success_guarantee, Interest, Step, Extension, Variation |
| IO-164 An edge in a record's text | 3 | name, section*, description |
| IO-165 The text of a data description | 1 | Violation |
| IO-167 A proposal as sent to the service | 14 | op, title*, source, records, retires, moves, dry_run, handle, kind, text, cites, supersedes*, fields, sections |
| IO-168 A review file | 6 | proposal-identifier, proposal-title, status, entry, moved, retired* |
| IO-169 The text of a business rule | 1 | Example |
| IO-170 A reification map | 5 | record, section, file, first, last |
| IO-171 A version file | 1 | version |
| IO-176 The files of a change's plans and inferences | 14 | epics, epic, story, task, epic-checks, story-checks, inferences, n, m, k, reviewed, done, revision, plan |

\* key taken from a uses edge's words (14 keys in 8 records): its spelling waits on the
normalization the other drafter is writing into IO-143's successor
(`rework-material/drafts/form-and-write-rules/`). Shown here as the bracket's words.
† key holds a space (3 keys): `IO-164 §section` and `IO-126 §citation`'s section-key
allow no space, so no citation could name these sections as they stand. The
normalization ruling has to settle them, or these entries' keys change.
No record has two entries of one key, so the duplicate-key refusal finds nothing here.

Edges: 26 standing records outside the 18 hold 76 edges to them; 15 of the 18 cite
one another (carried inside the proposal under (a)). About 100 bracketed citations sit
inside entries, and their edges would start from the entry's section.

## Option (a): successors, text as accepted — `option-a-successors.org`

One proposal: 18 successors (`?io-126` … `?io-176`), each text as accepted, but for
the identifiers of the other 17, which become their handles (IO-157's writer); each
edge an entry holds starts `from` its section; 26 `Move` entries for the 76 edges.

Moves naming sections (candidates, the record keeper's to agree; every other move
goes to the whole record):
- `UC-220` 4 → `?io-176 §epics, §epic-checks`; 5 → `§epic, §story-checks`; 6 → `§story`;
  7 → `§task`; 3a1 and 8b1 → `§inferences` (the fault at rework.org ~406).
- `UI-110` → `?io-171 §version`; `UI-108` → `?io-170 §file, §first, §last`.
- `UI-90`, `UI-92`, `UI-93`, `UI-101`, `UI-110` → `?io-147` whole for now; which exit
  status each cites waits on the two-way picks for empty replies.

Dry run (`./recs-db check form option-a-successors.org`), today: refused, exit 1, by
`cited_section_exists`, `citing_section_exists` and the edge-in-text rule, each because
recs-db sends no section of an I/O record yet. The same file with no `from` and no
section in its moves passes ("The change would be applied"), so the only obstacle is
epic 2. Sending that version would spend 18 identifiers on successors that hold no
sections either; it is not kept here.

Costs:
- 18 new identifiers; 76 edges of 26 records moved in place, none of them taking a
  successor; the moves above let the citers cite sections with no successor of their own.
- Reification: 93 rows of `docs/reification-skills-map.csv`, and lines of
  `recs_db/lib/recs_db/cli.ex`, `recs_db/test/recs_db/cli_test.exs` and
  `skills/skill-flow.dot` cite the 18 — a pass of `UC-219: Bring the reification up to the standing records`.
- Order: after epic 2 (docs/trf/2026-12-16T18:38:50.563083679Z/epics.md) is merged, and
  after IO-143's successor (normalized keys) is accepted. If that successor is sent after
  epic 2, it carries its own sections and IO-143 leaves this list (17 records, 100
  sections); if before, its successor joins this list in IO-143's place. Regenerate
  the file from the store then, with `generate-option-a.py` (it reads each record's
  `GET /records/ID` JSON and `cited-by` output saved to a folder, and a titles file).
- History stays true: read as of an earlier version, the I/O records show no sections, as then.

## Option (b): a decision record and a one-time write — `option-b-decision.org`

`?io-sections-in-place` (ADR) "Give the accepted I/O records their sections once, in
place" (candidate title): writes a section node for each entry key of each standing
I/O record, from its accepted text, and has each edge one entry holds start from it,
under one version of its own, with no proposal; departs once from `ADR-176 §Consequences`.
It cannot cite IO-143 (an ADR has no edge to an I/O record, BR-227, refused on the first
dry run), so it says the form's rule in words.

Governing use case (candidate, not settled): `UC-200: Send a proposal` §2, whose
successor `?send-a-proposal` stores each section its records' text gives
(`ADR-180 §Decision`) and those of the accepted I/O records (`?io-sections-in-place §Decision`).
No use case step carries out a one-off write, and `ADR-193` itself is reached by no
use case today (`recs-db cited-by ADR-193` is empty); the record keeper may name another.
4 moves: the calls of UC-176 §5, UC-177 §5, UC-193 §7, UC-199 §4.

Dry run: passes, exit 0 (so BR-222 finds both records reached).

Costs:
- A second departure from ADR-176, which ADR-193 said the migration was no precedent for.
- No edge to an I/O record moves, so no citer can be moved to a section; each citer
  that should cite a section (UC-220, UI-110, UI-108) takes a successor of its own later.
- The write is reification work outside any proposal: a one-off task in service/ or
  recs_db/, using epic 2's reader, against relate serve as the one writer (ADR-138).
- Sub-choices left open: whether the write comes through the clock node (drafted: yes,
  a version of its own) and whether a record change with no proposal is acceptable
  beside `ADR-192 §Decision` (drafted: yes, named by its version).
- Reification: UC-200's 5 skills-map rows only.
- Order: after epic 2 and the normalized keys, as for (a).

## Other ways the records allow

- (c) Staged successors: supersede now only the records a citer needs by section
  (IO-176, IO-171, IO-170, and IO-147 once the exit-status picks land), the rest at
  their next change. Cheaper, but leaves the ruling unmet for 14 records.
- (d) Sections read from the text at each read, never stored: needs a successor of
  ADR-180 §Decision and of every write rule that finds a section by its node
  (BR-223); the largest change, not recommended.

## Recommendation

(a), sent after epic 2 is merged and IO-143's successor is accepted. It keeps ADR-176
whole and ADR-193's "no precedent"; its moves let UC-220, UI-110 and UI-108 cite
sections without successors of their own, which is what the fault at ~406 asked for;
the history stays true. Its cost, 18 identifiers and a UC-219 pass over 93 map rows,
is mechanical. (b) is cheaper in identifiers, but buys a second in-place exception and
still leaves the citers to take successors.

## Terms

No new term is written. "Entry key" is IO-143's grammar word, used without an edge, as
IO-143 uses it. Should the record keeper want a word for "a section held by an I/O
record", candidates from existing terms: "I/O record section", "entry section".

## Files

- `option-a-successors.org`: the target proposal for (a), as it would be sent after epic 2.
- `option-b-decision.org`: the decision record and the UC-200 successor for (b).
- `count-sections.py`, `generate-option-a.py`: the count and the generator.
