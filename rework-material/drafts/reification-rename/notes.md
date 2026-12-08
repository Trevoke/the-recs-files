# The reification rename (draft, unassisted)

Nothing here stands, and nothing was sent. `proposal.org` passes `./recs-db check form` (run from `recs_db/` against the service on 4790, 2026-12-07):

```
The change would be applied; nothing was written.
```

`proposal.org` is drafted by `generator.py` from `store-snapshot.json` (the text and edges of the nine records below, read with `./recs-db --json read` on 2026-12-07), and checked by `verify.py`, which reports 0 failures: no "realiz" left in any proposed title or text; each text, brackets taken out, is the standing text with only realization > reification and realize > reify (and their forms) changed; each bracket names an edge of its record; each uses and calls edge is bracketed in its section, or counted by a call's bracket or a use case's field; the edges are the standing ones with handles for the superseded records, plus the three verb edges. There were no open proposals, and `check citations` says "Every standing record cites only standing records."

## The record keeper's answer

`UC-111 §6, §6b: Realize a change to the system` say "carries out the plan" and "Carrying out the plan", with no edge to `Reification` for that verb: the plan is part of the reification work, and the agent carries it out (rework.org "** Reification", first bullet, commit e355a37; option (b) of questions.md). §6 keeps its edge to `Reification modality`. `generator.py` applies it as `PLAIN`, and `verify.py` checks the text against it.

## The decision it carries out

- rework.org, "Improvements": "Rename "realization" to "reification" (2026-11-26). The record keeper has agreed the word."
- rework.org, line 72: "Record realization is renamed Record reification, with the rename of realization to reification below."
- rework.org, UW-4 bullets (2026-12-07): on the records side a rename is an ordinary record change; how it reaches the code is the reification flow's, parked.
- `ADR-115 §Consequences: Each term and each bounded context is a record of its own`: a rename supersedes the term's record, and a bounded context is superseded like any other record.
- rework.org (2026-12-06): a sentence that still says a renamed term's old word is an invalidated sentence; the using record takes a successor in the proposal that renames. A verb carrying the term's meaning is a use of it, with an edge and a bracket.

## How the draft was found exhaustive

`UC-105: Find what a proposal changes`, step by step:
- §1, the records with an edge to a record the proposal supersedes, and to those: `cited-by` of each of the nine, and a `read` of every edge into them (below).
- §2, related records: not `search`, which matches words and missed `ADR-117: Keep the order of the skills in a skill flow beside them` ("realizes") under `search realization`. Instead the standing set was taken two ways, the twelve projections (`projection UC BR DD IO UI PERF SG UL ADR F UW BC`: 137 records) and each record's latest status change in a `read` (137 Accepted; the same 137), and every string property of each (title, text, actor, trigger, guarantees) was matched against `reali[sz]|reif`, case ignored. Nine records hit; none says "reif" yet.
- §4, past records that need no change: the second ring (below) was examined; none says the word, and a rename moves no meaning.
- §5-§7, each sentence that says the word is invalidated and reworded; each record holding one takes a successor (below).
- §8, each edge of a standing record to a superseded record moves to its successor, with the same sections (below).

Terms built on the word (`projection UL`, `projection BC`): `UL-57: Realization`, `UL-55: Realization modality`, `BC-3: Record realization`. No other term. `BR-82: No two terms of one bounded context are spelled alike` holds: the bounded context's successor `Record reification` holds only `Reification` and `Reification modality`, and no term in any bounded context is spelled either.

## The records superseded (9: 3 UL, 1 BC, 3 ADR, 2 UC)

| Handle | Supersedes | New title |
|---|---|---|
| `?ul-57` (source record) | `UL-57: Realization` | Reification |
| `?ul-55` | `UL-55: Realization modality` | Reification modality |
| `?bc-3` | `BC-3: Record realization` | Record reification |
| `?ul-53` | `UL-53: Placement tests` | (kept) |
| `?adr-95` | `ADR-95: Keep the history of the records as the time each record was written and a node for each status change` | (kept) |
| `?adr-116` | `ADR-116: The code realization skills are a prototype adapted from superpowers` | The code reification skills are a prototype adapted from superpowers |
| `?adr-117` | `ADR-117: Keep the order of the skills in a skill flow beside them` | (kept) |
| `?uc-111` | `UC-111: Realize a change to the system` | Reify a change to the system |
| `?uc-113` | `UC-113: Start a project's records from its realization` | Start a project's records from its reification |

The two terms' definitions are unchanged in their words:
- `Reification`: "The code, skill text, or other work that makes a system do what its [[UL-1][records]] say."
- `Reification modality`: "The form a project's [[?ul-57][reification]] takes: code, skill text, or other work."

Both belong to `?bc-3`; `BC-3: Record realization`'s definition is unchanged: "Takes a project from first ideas to working software, and checks that the software does what the project has written down." `UL-53: Placement tests` stays in `BC-2: Record management`.

New edges, one for each verb that carries the term's meaning and had none (rework.org, 2026-12-06), each with its bracket:
- `?uc-111` §5 ("reifies the change").
- `?adr-116` §Decision ("We will reify records in code").
- `?adr-117` §Decision ("the use case step or extension it reifies").

`?adr-117` §Decision's citation of `ADR-116` goes to `?adr-116` (a record of one proposal rests on standing records and on one another).

## Every sentence changed, old and new

### `UL-57: Realization` -> `?ul-57` titled `Reification`

- title: `Realization` -> `Reification`

### `UL-55: Realization modality` -> `?ul-55` titled `Reification modality`

- title: `Realization modality` -> `Reification modality`
- old: `The form a project's [[UL-57][realization]] takes: code, skill text, or other work.`
  new: `The form a project's [[?ul-57][reification]] takes: code, skill text, or other work.`

### `BC-3: Record realization` -> `?bc-3` titled `Record reification`

- title: `Record realization` -> `Record reification`

### `UL-53: Placement tests` -> `?ul-53`

- old: `would survive a change of [[UL-57][realization]].`
  new: `would survive a change of [[?ul-57][reification]].`

### `ADR-95: Keep the history of the records as the time each record was written and a node for each status change` -> `?adr-95`

- old: `checking a [[UL-57][realization]] needs the records as they [[UL-52][stood]] at a point, and`
  new: `checking a [[?ul-57][reification]] needs the records as they [[UL-52][stood]] at a point, and`

### `ADR-116: The code realization skills are a prototype adapted from superpowers` -> `?adr-116` titled `The code reification skills are a prototype adapted from superpowers`

- title: `The code realization skills are a prototype adapted from superpowers` -> `The code reification skills are a prototype adapted from superpowers`
- old: `Realizing a project's [[UL-1][records]] in code needed a flow from brainstorming to a`
  new: `Reifying a project's [[UL-1][records]] in code needed a flow from brainstorming to a`
- old: `checked [[UL-57][realization]] before the records said how that flow should go.`
  new: `checked [[?ul-57][reification]] before the records said how that flow should go.`
- old: `We will realize [[UL-1][records]] in code with skills adapted from superpowers, as a`
  new: `We will [[?ul-57][reify]] [[UL-1][records]] in code with skills adapted from superpowers, as a`

### `ADR-117: Keep the order of the skills in a skill flow beside them` -> `?adr-117`

- old: `extension it realizes, [[ADR-116]], or both.`
  new: `extension it [[?ul-57][reifies]], [[?adr-116]], or both.`

### `UC-111: Realize a change to the system` -> `?uc-111` titled `Reify a change to the system`

- title: `Realize a change to the system` -> `Reify a change to the system`
- old: `No record change stands before the record keeper agrees to it, and no change to the realization rests on a record that does not stand.`
  new: `No record change stands before the record keeper agrees to it, and no change to the reification rests on a record that does not stand.`
- old: `Every decision the change needed stands in a record, and the realization does what those records say, checked against them, and cites no record the change superseded or retired.`
  new: `Every decision the change needed stands in a record, and the reification does what those records say, checked against them, and cites no record the change superseded or retired.`
- old: `- i1. Record keeper – wants the [[UL-57][realization]] to do what the [[UL-52][standing records]] say.`
  new: `- i1. Record keeper – wants the [[?ul-57][reification]] to do what the [[UL-52][standing records]] say.`
- old: `- i2. Record keeper – wants each decision the change needs agreed to in a [[UL-1][record]] before the [[UL-57][realization]] rests on it.`
  new: `- i2. Record keeper – wants each decision the change needs agreed to in a [[UL-1][record]] before the [[?ul-57][reification]] rests on it.`
- old: `- i3. Record keeper – wants each [[UL-80][citation]] in the [[UL-57][realization]] to name a [[UL-52][standing record]].`
  new: `- i3. Record keeper – wants each [[UL-80][citation]] in the [[?ul-57][reification]] to name a [[UL-52][standing record]].`
- old: `2. The [[UL-74][agent]] reads the [[UL-1][records]] that bear on it, and the project's [[UL-55][realization modalities]] from its AGENTS.md.`
  new: `2. The [[UL-74][agent]] reads the [[UL-1][records]] that bear on it, and the project's [[?ul-55][reification modalities]] from its AGENTS.md.`
- old: `4. The [[UL-74][agent]] finds each place in the [[UL-57][realization]] that [[UL-80][cites]] a [[UL-1][record]] the change [[UL-58][superseded]] or [[UL-59][retired]], or says a [[UL-15][term]] it superseded.`
  new: `4. The [[UL-74][agent]] finds each place in the [[?ul-57][reification]] that [[UL-80][cites]] a [[UL-1][record]] the change [[UL-58][superseded]] or [[UL-59][retired]], or says a [[UL-15][term]] it superseded.`
- old: `5. The [[UL-74][agent]] writes a plan that realizes the change and brings each place found up to date, each step of it citing the [[UL-1][records]] it realizes.`
  new: `5. The [[UL-74][agent]] writes a plan that [[?ul-57][reifies]] the change and brings each place found up to date, each step of it citing the [[UL-1][records]] it reifies.`
- old: `6. The [[UL-74][agent]] realizes the plan in the project's [[UL-55][realization modalities]], checking each step against the [[UL-1][records]] it cites.`
  new: `6. The [[UL-74][agent]] carries out the plan in the project's [[?ul-55][reification modalities]], checking each step against the [[UL-1][records]] it cites.`
- old: `7. The [[UL-74][agent]] shows the [[UL-6][record keeper]] the [[UL-57][realization]] and how it was checked.`
  new: `7. The [[UL-74][agent]] shows the [[UL-6][record keeper]] the [[?ul-57][reification]] and how it was checked.`
- old: `1b. The [[UL-6][record keeper]] names an [[UL-69][accepted]] [[UL-73][proposal]] that the [[UL-57][realization]] does not yet follow:`
  new: `1b. The [[UL-6][record keeper]] names an [[UL-69][accepted]] [[UL-73][proposal]] that the [[?ul-57][reification]] does not yet follow:`
- old: `2a. The project's AGENTS.md names no [[UL-55][realization modality]]:`
  new: `2a. The project's AGENTS.md names no [[?ul-55][reification modality]]:`
- old: `6a1. The [[UL-74][agent]] finds the cause before changing the [[UL-57][realization]]; back to 6.`
  new: `6a1. The [[UL-74][agent]] finds the cause before changing the [[?ul-57][reification]]; back to 6.`
- old: `6b. Realizing the plan turns up a decision no [[UL-1][record]] holds:`
  new: `6b. Carrying out the plan turns up a decision no [[UL-1][record]] holds:`
- old: `8a. The [[UL-6][record keeper]] declines the [[UL-57][realization]]:`
  new: `8a. The [[UL-6][record keeper]] declines the [[?ul-57][reification]]:`

### `UC-113: Start a project's records from its realization` -> `?uc-113` titled `Start a project's records from its reification`

- title: `Start a project's records from its realization` -> `Start a project's records from its reification`
- old: `A project has a realization and keeps no records, or only scattered docs.`
  new: `A project has a reification and keeps no records, or only scattered docs.`
- old: `No record change stands before the record keeper agrees to it, and the realization is unchanged.`
  new: `No record change stands before the record keeper agrees to it, and the reification is unchanged.`
- old: `The project's vision is written; the use case at the heart of its core domain, the use cases in active development and the records they touch stand; and its AGENTS.md names where its service is and its realization modalities.`
  new: `The project's vision is written; the use case at the heart of its core domain, the use cases in active development and the records they touch stand; and its AGENTS.md names where its service is and its reification modalities.`
- old: `- i2. Record keeper – wants the [[UL-57][realization]] left as it is until they direct a change to it.`
  new: `- i2. Record keeper – wants the [[?ul-57][reification]] left as it is until they direct a change to it.`
- old: `2. The [[UL-74][agent]] reads what the project holds: its AGENTS.md, docs, history and [[UL-57][realization]].`
  new: `2. The [[UL-74][agent]] reads what the project holds: its AGENTS.md, docs, history and [[?ul-57][reification]].`
- old: `3. The [[UL-6][record keeper]] chooses the project's [[UL-55][realization modalities]].`
  new: `3. The [[UL-6][record keeper]] chooses the project's [[?ul-55][reification modalities]].`
- old: `6. The [[UL-6][record keeper]] [[UC-88][changes the standing records]] with each use case and the spokes its steps name, from the use case at the heart of the core domain to those in active development, and last with the architectural decisions the [[UL-57][realization]] follows, each as the [[UL-74][agent]] draws it from what the project holds.`
  new: `6. The [[UL-6][record keeper]] [[UC-88][changes the standing records]] with each use case and the spokes its steps name, from the use case at the heart of the core domain to those in active development, and last with the architectural decisions the [[?ul-57][reification]] follows, each as the [[UL-74][agent]] draws it from what the project holds.`
- old: `7. The [[UL-74][agent]] drafts the project's AGENTS.md, naming where its service is and its [[UL-55][realization modalities]], as [[ADR-90 §Decision][ADR-90 §Decision: The system lives apart from any project that uses it]] gives, and shows the [[UL-6][record keeper]] each line it adds, changes or removes.`
  new: `7. The [[UL-74][agent]] drafts the project's AGENTS.md, naming where its service is and its [[?ul-55][reification modalities]], as [[ADR-90 §Decision][ADR-90 §Decision: The system lives apart from any project that uses it]] gives, and shows the [[UL-6][record keeper]] each line it adds, changes or removes.`
- old: `9. The [[UL-74][agent]] lists the changes to the [[UL-57][realization]] that the [[UL-52][standing records]] now call for.`
  new: `9. The [[UL-74][agent]] lists the changes to the [[?ul-57][reification]] that the [[UL-52][standing records]] now call for.`
- old: `2a. The project's AGENTS.md already names its [[UL-55][realization modalities]]:`
  new: `2a. The project's AGENTS.md already names its [[?ul-55][reification modalities]]:`

## Edges that only move (UC-105 §8)

Each is the same edge, with the same sections, to the successor. No sentence of these records says the word.

| Record | Edge | To |
|---|---|---|
| `ADR-96: Keep a node for each move of an edge, with what the edge named before and the text it rewrote` | Context cites `ADR-95 §Decision` | `?adr-95 §Decision` |
| `ADR-99: Ship the system as skills` | Context uses `UL-53` | `?ul-53` |
| `ADR-105: Write each record change to the records database under a version of its own` | Context cites `ADR-95 §Decision` | `?adr-95 §Decision` |
| `ADR-107: Hold each proposal as a node that links the records it proposes and the accepted records it would retire` | Consequences cites `ADR-95 §Consequences` | `?adr-95 §Consequences` |
| `ADR-111: Migrate the records once: ...` | Consequences cites `ADR-95 §Consequences` | `?adr-95 §Consequences` |
| `UC-106: Create a proposal` | 2 and 2a use `UL-53` | `?ul-53` |

Every other edge into the nine comes from one of the nine (`BC-3` from the two terms; `UL-57` from `UL-55`, `UL-53`, `ADR-95`, `ADR-116`, `UC-111`, `UC-113`; `UL-55` from the two use cases; `ADR-116` from `ADR-117`), or from a record no longer standing (`UC-110`, `UC-112`, `UL-14`, `UL-18`). `UC-111` and `UC-113` are called by no record.

The second ring, examined and left as it is (records with an edge to a record that moves): `ADR-101`, `UC-109`, `ADR-108`, `ADR-109`, `ADR-110`, `ADR-111`, `DD-39`, `DD-43`, `UC-96`, `UC-106`, `UC-107`, `UC-88`. None says the word.

## Outside the records (not in this proposal)

Left for the reification flow (`UC-111: Realize a change to the system`, as `Reify a change to the system` once accepted); plans never change (`ADR-88: A plan keeps the citations it was written with`). Counted with `git grep -I -i -c -E "realiz|realis"` over tracked files (lines that say it), 2026-12-07; the untracked folders (`evals/benchmarks/`, `reports/`, `research_notes/`, `service/scratchpad/`, the two untracked drafts) say it nowhere. `service/` and `recs_db/` say it nowhere.

| Directory | Files | Lines |
|---|---|---|
| `rework-material/` | 59 | 397 |
| of which `rework-material/drafts/` | 44 | 353 |
| `evals/` | 11 | 82 |
| `docs/` (`docs/plans/` 6 files, 31 lines, plans; `docs/knowledge-base/` 7 files, 13 lines) | 13 | 44 |
| `workflows/skills-realization/` (the directory name too) | 11 | 37 |
| `rework.org` | 1 | 16 |
| `.claude/skills/` | 5 | 14 |
| `skills/` | 5 | 14 |
| `CHANGELOG.md` | 1 | 12 |
| `rework-analyses/` | 2 | 7 |
| `AGENTS.md` | 1 | 5 |
| `README.md` | 1 | 4 |
| `.gitignore` | 1 | 2 |
| `rework-scratchpad.org` | 1 | 2 |
| Total | 112 | 636 |

Files outside `rework-material/`:
- `.claude/skills/recs-brainstorming/SKILL.md`: 2
- `.claude/skills/recs-kickstart/SKILL.md`: 2
- `.claude/skills/recs-kickstart/agents-seed.md`: 7
- `.claude/skills/recs-writing-plans/SKILL.md`: 1
- `.claude/skills/recs-writing-records/SKILL.md`: 2
- `.gitignore`: 2
- `AGENTS.md`: 5
- `CHANGELOG.md`: 12
- `README.md`: 4
- `docs/knowledge-base/evans-ubiquitous-language.org`: 2
- `docs/knowledge-base/improving-skill-text-against-an-eval.org`: 1
- `docs/knowledge-base/published-bounded-context-descriptions-state-the-part-of-the-business-a-context-serves-and-hold-its-language-inside-the-context.org`: 2
- `docs/knowledge-base/published-glossary-entries-name-the-kind-a-term-is-and-what-sets-it-apart-and-keep-usage-and-behaviour-out.org`: 4
- `docs/knowledge-base/published-performance-requirements-state-a-share-of-occurrences-a-time-bound-what-starts-and-stops-the-clock-and-the-conditions.org`: 1
- `docs/knowledge-base/published-product-visions-say-in-one-sentence-who-is-served-and-the-world-they-will-have-and-leave-the-mechanism-to-what-follows.org`: 1
- `docs/knowledge-base/published-ui-specifications-tie-each-presentation-to-the-situation-it-serves-and-give-its-words-as-a-template-with-an-example.org`: 2
- `docs/plans/2026-10-19-harness-rendering-design.md`: 4
- `docs/plans/2026-10-25-citing-records-to-the-record-keeper.md`: 4
- `docs/plans/2026-10-26-record-identifiers-design.md`: 1
- `docs/plans/2026-10-29-the-work-stops-on-a-situation.md`: 5
- `docs/plans/2026-10-30-the-seeds-example-form.md`: 11
- `docs/plans/2026-11-14-the-examples-opening-state.md`: 6
- `evals/cases/choosing-a-realization-modality/fixture/AGENTS.md`: 5
- `evals/cases/citing-records-to-the-record-keeper/fixture/AGENTS.md`: 7
- `evals/cases/planning-without-a-realization-modality/fixture/AGENTS.md`: 5
- `evals/cases/proposing-a-record/fixture/AGENTS.md`: 7
- `evals/cases/rejecting-a-proposed-record/fixture/AGENTS.md`: 7
- `evals/cases/superseding-two-features/fixture/AGENTS.md`: 7
- `evals/cases/the-work-stops-on-a-situation/fixture/AGENTS.md`: 7
- `evals/cases/the-work-stops-on-a-situation/fixture/docs/plans/2026-10-20-renewals-on-the-ledger.md`: 1
- `evals/cases/writing-an-old-doc-as-a-feature/fixture/AGENTS.md`: 7
- `evals/checks/choosing-a-realization-modality.js`: 1
- `evals/promptfooconfig.yaml`: 28
- `rework-analyses/idr-second-order.md`: 1
- `rework-analyses/second-order-walk.md`: 6
- `rework-scratchpad.org`: 2
- `rework.org`: 16
- `skills/recs-brainstorming/SKILL.md`: 2
- `skills/recs-kickstart/SKILL.md`: 2
- `skills/recs-kickstart/agents-seed.md`: 7
- `skills/recs-writing-plans/SKILL.md`: 1
- `skills/recs-writing-records/SKILL.md`: 2
- `workflows/skills-realization/README.md`: 10
- `workflows/skills-realization/package-lock.json`: 2
- `workflows/skills-realization/package.json`: 1
- `workflows/skills-realization/recs-skills-brainstorming/SKILL.md`: 5
- `workflows/skills-realization/recs-skills-executing-plans/SKILL.md`: 3
- `workflows/skills-realization/recs-skills-finishing-a-development-branch/SKILL.md`: 2
- `workflows/skills-realization/recs-skills-receiving-review/SKILL.md`: 1
- `workflows/skills-realization/recs-skills-requesting-review/SKILL.md`: 3
- `workflows/skills-realization/recs-skills-test-driven-development/SKILL.md`: 1
- `workflows/skills-realization/recs-skills-verification-before-completion/SKILL.md`: 3
- `workflows/skills-realization/recs-skills-writing-plans/SKILL.md`: 6

Names that say it: `evals/cases/choosing-a-realization-modality/`, `evals/cases/planning-without-a-realization-modality/`, `evals/checks/choosing-a-realization-modality.js`, `workflows/skills-realization/`.
