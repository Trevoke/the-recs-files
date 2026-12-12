# Plan: recs-finding-the-change, step 2

Writes the new skill `skills/recs-finding-the-change/SKILL.md`, the first of
step 2 of the skills we ship (rework.org, "Reification", "The skills we
ship", 2026-12-11; "On the skill flow": it finds the records changed since the
version the reification last followed, and the places citing withdrawn
records), as minimal as can be. Run by `recs-skills-executing-plans`. The
models are `skills-step-1-writing-records.md` and
`skills-step-1-brainstorming.md` and what came of them (e5417d2..0084219).

Departures from `recs-skills-writing-plans`, by the same rulings:
- The evals are left aside. Each change's check is a read-only reviewer,
  through `recs-skills-requesting-review`, that opens the cited sections with
  `./recs-db show ID` and measures the changed text against them. Sections 3,
  5 and 7 of the planning skill are empty here.
- Saved under `rework-material/plans/`.

Where an eval would go later: one case per exit of `UC-205`, on a fixture
store and repository: no version file (`§3a1`), a named version earlier than
the one kept (`§3c1`), nothing stands at one version and not the other
(`§3b1`), and a superseded record cited in code and named by a map row, with a
plan citing it too (`UC-207 §1, §2`; `ADR-194 §Decision`). A check reads the
reply against `UI-104` and faults a record of the change left out
(`UC-205 §5a`). `evals/cases/superseding-two-features` is the nearest case now.

The skill text cites no record (`ADR-179 §Decision`), names only invented
examples (`ADR-171 §Consequences`), no harness's own tool
(`ADR-135 §Decision`) and no skill it hands off to or is handed from
(`ADR-136 §Decision`: the flow holds the edges in, from the record keeper at
`UC-205 §1` and back to 1 at `UC-207 §3a1a2, §8b1a2, §11a1`, and the hand-off
out at `UC-205 §5`, `UC-207 §3`). `UC-207 §3` and on belong to the planning
node of the flow, not to this skill. It writes no file and changes nothing in
the reification or the records: it ends once the places are named
(`UC-207 §2`), or at `UC-205 §3b1`. Its citations go in
`docs/reification-skills-map.csv` (change 12). `assets/` none; `references/`
only as Q3 rules.

Words the text avoids, none a term: "net difference", "kept version",
"target", "diff", "delta", "stale", "sweep" (retired, TRF-127). It says what
the records say: "the version the reification last followed", "the version it
is brought up to", "stands", "withdrawn", "superseded", "retired", "place".

## 1. Reading list

1. `UC-205: Bring the reification up to the standing records`: trigger, minimal and success guarantees, i3, i4, i5, §1, §1a1, §2, §3, §3a1, §3b1, §3c1, §4, §5, §5a1, §6 (§6 is not this skill's; read it to keep out of it)
2. `UC-159 §1, §1a1, §1a2: Read the system's reification modalities`
3. `UC-207: Reify a change in the system's reification modalities`: §1, §2; §3a1a2, §8b1a2, §11a1 (the ways back to 1)
4. `IO-171: A version file`; `ADR-201 §Decision, §Consequences`; `ADR-151 §Consequences` (versions compare as strings of one spelling)
5. `IO-170: A reification map`; `UL-113: Reification map` (Record reification); `ADR-179 §Decision`
6. `ADR-194 §Decision, §Consequences: A plan keeps the citations it was written with`
7. `UI-104: The reply that names each place citing a withdrawn record` (§1, §2 and the examples); `SG-39: A withdrawn record's citation`; `SG-28: Citation`
8. `UC-189: Answer a question the agent raises` §1–§9 (asked at `UC-205 §3a1, §3c1` and `UC-159 §1a1`, framed as AGENTS.md says)
9. `ADR-135 §Decision`, `ADR-136 §Decision`, `ADR-171 §Consequences`, `ADR-179 §Decision`
10. Terms: `UL-118: System`, `UL-144: Record keeper`, `UL-137: Reification`, `UL-120: Reification modality`, `UL-71: Version` (Record management), `UL-133: Standing record`, `UL-134: Withdrawn`, `UL-136: Superseded`, `UL-135: Retired`, `UL-15: Term`, `UL-129: Citation`

## 2. The text changes, in the order the skill runs

File `skills/recs-finding-the-change/SKILL.md`, new. Each change is one
attempt, kept or reverted on its own.

| # | Where | Reifies | What the text states or guides |
|---|---|---|---|
| 1 | front matter `name`, `description` | `UC-205` trigger, `§1`; `UC-207 §3a1a2, §8b1a2, §11a1`; `UL-118` | Loaded when the record keeper wants the reification to follow the standing records, or the records change while it is being brought up to them; "for systems that keep records as their source of truth". |
| 2 | title, Overview, "Announce at start" | `UC-205` minimal guarantee, i3; `UC-207 §1, §2`; ruling 2026-12-12 (2) | Find the records accepted or withdrawn since the version the reification last followed, and the places that cite the withdrawn ones; nothing in the reification, the records or the version files changes. Announce in the same form as the other two: "I'm using the recs-finding-the-change skill to find the change." |
| 3 | the version brought up to | `UC-205 §1a1`, `§3c1`; `IO-171`; ruling "On moving up to a version" (A), keep-version draft (2) | The latest version of the records, or the one the record keeper names, spelled as a version file holds it; never short of the latest unasked. A named version earlier than one kept: say so, ask for a later one, never go back. How the latest is fixed: Q1. |
| 4 | the reification modalities | `UC-205 §2`; `UC-159 §1, §1a1, §1a2` | Read them from the system's AGENTS.md; where it names none, ask the record keeper to choose one and name it there (the same lines as recs-brainstorming's). |
| 5 | the version the reification last followed | `UC-205 §3`, `§3a1`; `IO-171`; `ADR-201 §Consequences`; `ADR-151 §Consequences` | Read docs/reification-[modality].version for each modality and take the earliest, comparing the versions as strings; where a modality's file holds none, ask the record keeper which version it last followed, and go on with their answer. |
| 6 | the records of the change | `UC-205 §3`, `§3b1`, `§5a1`, i3 | Each record that stands at the version brought up to and did not stand at the earliest, and each that stood at the earliest and stands no more; every one, none left out. With recs-db: `projection KIND --as-of VERSION` for each kind at each of the two versions, compared by identifier (section "What recs-db offers"). None: tell the record keeper the reification already follows the records at that version, and the work ends. |
| 7 | the state the reification is in | `UC-205 §4` | Read what the reification holds since that earliest version, such as a plan carried out in part, from the system's version control and its plans, and start from there; only as much as orients the work. |
| 8 | the places | `UC-207 §1`; `ADR-194 §Decision, §Consequences`; `IO-170`; `UL-113` | Each place in the reification that cites a withdrawn record of the change, or says the word of a term the change superseded, plans skipped; and, in each modality's reification map, the lines of each row whose record is withdrawn (file, first to last). |
| 9 | naming the places | `UC-207 §2`; `UI-104` §1, §2; `SG-39`; `SG-28` | Name each place to the record keeper by its path, one to a line, with the withdrawn record's citation as the place gives it, said to stand no more and followed to each standing successor, or retired with nothing replacing it; a term's word in quotes; "No place cites a withdrawn record." where none. Example: Q3. |
| 10 | the way back | `UC-207 §3a1a2, §8b1a2, §11a1` | Where the records changed while the reification was being brought up, the change now holds those records too: find and name the places for them, keeping the steps already carried out. |
| 11 | whole file | `UL-118`, `UL-144`, `ADR-135 §Decision`, `ADR-136 §Decision` | "system", "record keeper"; no harness tool names; no skill named; no word of the avoided list. |
| 12 | `docs/reification-skills-map.csv` | `ADR-179 §Decision`; `UC-207 §8d1`; `IO-170` | One row per record section and the lines of SKILL.md (and of a reference file, if Q3 gives one) that reify it, `section` empty for a whole record; appended last, once the text settles; LF, no comma in a section, `last` ≥ `first`. |
| 13 | `skills/skill-flow.dot` | `ADR-136 §Decision` | The node loses `candidate=true`, the dotted style and "(candidate)"; its label lists what the map rows hold (adding `UC-159 §1, §1a1, §1a2` and `UC-205 §5a1`, as the brainstorming node lists `UC-159`). Edges unchanged. |
| 14 | `.claude/skills/recs-finding-the-change/` | the install, as 031d790 and 087ffb5 did | Copied whole from `skills/recs-finding-the-change/` after review. |

## 4. The checks

One read-only reviewer per change, given this reading list, the diff of that
change and its row's sections. A change is kept when the reviewer finds no
sentence the cited section does not carry, and, from the reviews of the
step 1 skills:
- no extension of a cited use case left out: `UC-205 §1a, §3a, §3b, §3c, §5a`;
  `UC-159 §1a`; the three ways back to `UC-207 §1`;
- no exit or refusal sent elsewhere than its use case sends it: `§3a1` and
  `§3c1` go back to 3 after asking; `§3b1` ends the work, succeeding;
  `§5a1` is a failure, so a record left out is never a stopping point;
- no word used as a term that no record defines (the avoided list above);
- no hand-off named, no harness tool, no record cited in the skill.

Change 12 is checked by a reviewer that reads the rows against `IO-170`,
prints each row's `first`..`last` of its file, opens its section, and faults a
row whose lines do not reify it, a row off by a line, and a sentence with no
row. Last, one reviewer reads the whole skill against the flow node and its
edges in and out (change 13).

## 6. The writer

Gets the reading list, the current text, the one change and the reviewer's
findings as record sections. Writes no record citation in the skill and,
last, the map rows. Opens records with `./recs-db show ID` from `recs_db/`;
runs no recs-db write command; changes nothing under `records/`.

## What recs-db offers for the two versions

- The records as they stand at a version: `projection KIND --as-of VERSION`,
  and `show`, `search`, `uses`, `cites`, `cited-by`, `context` with
  `--as-of` (service: `GET /projections/KIND?as_of=`, `/records/ID?as_of=`).
  Without `--as-of`, as they stand now.
- The records standing at one version and not the other: no command or
  route gives it. The skill gets it from `projection KIND --as-of` at each
  version for each of the ten kinds recs-db reads (UC, BR, UI, SG, IO, DD,
  PERF, UL, BC, ADR), comparing the identifiers: twenty reads.
- The latest version itself: no command or route names it. `show` prints
  each record's "Accepted since" or "Superseded since" version in the
  spelling a version file holds; `read CYPHER` can ask the store, in its
  schema, with Relate's spelling (`ADR-151 §Context`). See Q1.
- `check citations` finds standing records citing withdrawn ones, not places
  in the reification: of no use here.

## Decisions open

Q1. How the skill fixes "the latest version" (`UC-205 §3`, `§6`): the version
kept at `§6` must be the one whose records were found at `§3`, or a record
accepted in between is kept as followed and never reified (the minimal
guarantee). (a) The skill takes the latest "since" version `show` gives among
the records of the change, reads the projections again at it, and hands it
on; existing reads only, spelled as `IO-171` wants. (b) A `read` in Cypher for
the latest status change: bound to the store's schema, and Relate's spelling
may drop digits. (c) A recs-db read that names the latest version, a record
change and service work before this skill; until then the skill reads with no
`--as-of` and fixes nothing. Recommended: (a) now, (c) later.

Q2. `UC-205 §3b1` succeeds without reaching `§6`, so where the version kept is
earlier than the latest and nothing stands at one and not the other, the
version files stay as they were, against the success guarantee ("the version
it last followed is that version"). (a) The skill writes nothing at `§3b1`, as
the steps say. (b) The record keeper changes `UC-205` so that `§3b1`
continues at 6. Recommended: (a) for the skill, and the gap put to the record
keeper as a record change.

Q3. An example of the reply (`UI-104`). `UI-104`'s and `SG-39`'s examples name
plan files (`docs/plans/fines.md`) as places citing a withdrawn record, while
`UC-207 §1` finds places as `ADR-194 §Decision` gives, which skips plans.
(a) No example: the text states `UI-104`'s forms in words. (b) A
`references/` file with `UI-104`'s example, the plan paths swapped for paths
that are not plans. (c) `UI-104`'s example as it is. Recommended: (b), and
the examples' plan paths put to the record keeper for successors of `UI-104`
and `SG-39`.
