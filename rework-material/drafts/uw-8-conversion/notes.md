# How UW-8: Start a project's records from its realization was converted (draft, unassisted)

Nothing here stands. `proposal.org` passes `./recs-db check form` (run from `recs_db/` against the service on 4790, 2026-12-07):

```
The change would be applied; nothing was written.
```

Records were read only through `recs-db` (`show`, `context`, `cites`, `cited-by`, `uses`, `lineage`, `projection`, `search`, `proposals`, `check citations`). `docs/` was read for the vision and the knowledge base only. There were no open proposals.

## What the draft proposes

| Handle | Kind | Title | Supersedes / retires |
|---|---|---|---|
| `?uc-start` (source record) | UC, summary | Start a project's records from its realization | supersedes `UW-8: Start a project's records from its realization` |
| retirement | — | — | retires `F-6: The record keeper chooses a project's realization modalities` |

Edges of `?uc-start`:
- Step 6 calls `UC-88: Change the standing records`.
- Step 7 cites `ADR-90 §Decision: The system lives apart from any project that uses it`.
- Every term a section uses is cited in double brackets (`BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls`): `UL-1: Record`, `UL-6: Record keeper`, `UL-52: Standing record`, `UL-72: Record change`, `UL-74: Agent` (Record management), and `UL-55: Realization modality`, `UL-57: Realization` (Record realization).
- The fields hold no bracket. The terms they use are uses edges from the whole record (`rework.org`, "A use case's field … holds no bracket").
- In step 6, the words of the call's bracket cite `UL-52: Standing record` ("standing records") and `UL-6: Record keeper` (`rework.org`, 2026-12-06, a term inside a call's words). "Record keeper" has its own bracket there as well.

No edge needs a move:
- `cited-by UW-8` is empty.
- `cited-by F-6` is `UW-8 §3` only, and this proposal supersedes UW-8.
- `BR-79: A proposal moves each edge of a standing record to a record it supersedes` counts only records that still stand after the change.

Once the proposal is accepted, `check citations` loses its UW-8 line (`at 5, cites UW-1: Create a record`). Three lines of `UW-7: Realize a change to the system` remain.

## What settled each choice

- **Converted, not retired.** `rework.org` "Categories and identifiers": "Remaining: UW-7 and UW-8 to become use cases". No ordinary record change carries UW-8 the way one carried `UW-2` and `UW-4`. The successor keeps the same title, as `UW-9` → `UC-103` did.
- **Level Summary, over User goal.** Step 6 calls `UC-88: Change the standing records`, a Summary. Cockburn (`cockburn-use-cases.org`, "Goal levels"): a summary "involves multiple user goals; hours to years". The coffee-break test (one person, one sitting) fails because kickstart runs over several sittings. `use-cases/review.md` §8 found the same. Actor Record keeper and scope The recs files are kept as UW-8 has them.
- **Step 6 calls `Change the standing records`, not `UC-106: Create a proposal`.** UW-8 §5 rested on "each agreed batch is created": a proposal made and agreed to. `UW-1: Create a record`'s lineage ends at `UC-106: Create a proposal`, which only makes the proposal. `UC-88` carries both creating and agreeing. That is the replacement the earlier draft `use-cases/change-the-standing-records/change-the-standing-records.md` item 10 held for this very step ("each batch is proposed and agreed to", citing `Change the standing records`). It also follows `BR-80: An updated edge goes to the successor and sections that carry what its record rests on`: the edge goes where what the record rests on is carried.
- **Step 6 goes use case by use case, with architectural decisions last.** This follows `rework.org` "Kickstart":
  > Kickstart drafts use case by use case: it starts from the use case at the heart of the product's core domain … then the spokes its steps name … then the next use case, which links the spokes already agreed. Architectural decisions come last.

  That ruling falsifies "Category by category, the agent shows titles, then bodies in batches". "Titles, then bodies in batches" is also presentation, so it leaves the step. One use case and its spokes are one change of the standing records. `BR-70: A proposal's records rest only on standing records and on one another` forces this: a use case and the spokes it cites that do not yet stand must be in one proposal. The next use case then rests on spokes already agreed.
- **The record keeper chooses the modality in a step of their own (step 3), not through `UC-104: Answer a question the agent raises`.** The ruling that every stop calls `UC-104` (`rework.org` "Framing a question", 2026-12-08) covers extensions where the work stops for a decision. A decision the main scenario plans is the use case's own step, as `UC-106 §1: Create a proposal` and `UC-109 §3: Agree to a proposal` are (`uc-103-callers/notes.md`, "Left as they are").
- **AGENTS.md holds the realization modalities and where the service is.** The sources:
  - `ADR-90 §Decision: The system lives apart from any project that uses it`: "keep each project's facts in that project's AGENTS.md".
  - `rework.org` (2026-11-26): AGENTS.md holds "facts such as the realization modality and how to reach the service".
  - `rework.org` "recs-db" (2026-11-27): "A project's AGENTS.md says only where its service is". This is about what AGENTS.md says of recs-db.
  - F-6 §2 and `UW-7 §2a: Realize a change to the system` name AGENTS.md as well.

  So `dissolve/map.md` Q6 (what holds the modality) is settled by a standing record, and step 7 cites `ADR-90 §Decision`. "Names its projections" is falsified and goes: a projection is a read the service answers (`rework.org`, "Where a record change lives"), and the categories are the system's own (`DD-36: A category is one of the kinds of record, named by its prefix`). `use-cases/review.md` §8 found the same.
- **The vision becomes a step of its own (4).** It was in UW-8's success guarantee and, through "category by category", in step 5. The vision is a file, not a record (`AGENTS.md`, "The record kinds"), so it is "written" and does not "stand". It is drafted first because the core domain and the use case at its heart are found from it. The domain and the bounded contexts left the vision (`rework.org` "The vision", 842c47a), so naming them is step 5, apart from the vision. The bounded contexts are BC records, proposed through step 6.
- **Steps 7 to 9 and extension 8a** are UW-8 §6, §7, §8 and 7a, renumbered. "Shows every line it adds, changes or removes" stays in the step, since it says what is shown and not how. No UI record is drafted, because nothing about its layout is decided.
- **Trigger, minimal guarantee:** kept as UW-8 words them. Cockburn admits a state-based trigger (`cockburn-use-cases.org`, "Preconditions": "a time- or state-based initiation"). `review.md` §8 suggested the request as the trigger instead. I kept UW-8's trigger and its step 1.
- **Interests (new; UW-8 had none):**
  - i1 draws on the vision's first need ("Knowing what is true of their system") and the Kickstart ruling's starting point.
  - i2 is the minimal guarantee's "the realization is unchanged", as an interest.

  Every standing use case has interests, and `rework.org` "Evals" asks each record to reach the vision through one. These two are my wording.
- **F-6 is retired, not superseded.** The reason names what carries it. This follows the precedents `F-15`, `F-11` (TRF-111), `F-3` (TRF-112), `F-9` (TRF-113), and `F-26`, `F-19`, `F-27` (TRF-118).
- **No business rule for F-6 §3.** `dissolve/map.md` drafted one ("A realization is made only in a realization modality the record keeper chose"). Two things stop me drafting it now:
  - Only realizing a change bears on it. `UW-8`'s minimal guarantee leaves the realization unchanged, and the successor never works on it. That makes it `UW-7: Realize a change to the system`'s.
  - No user workflow can be proposed (`DD-40: A proposed record is a handle, a category other than a feature or a user workflow, a title, a text and edges`), so nothing could cite the rule. A record no use case needs has no reason to exist (`rework.org` "No interface decision records", 2026-11-27).

  `UW-7 §5: Realize a change to the system` carries §3 until UW-7 is converted, and that conversion decides whether §3 becomes a business rule.

## Where each section of UW-8 went

| UW-8 | Went to |
|---|---|
| Fields: actor, scope | same |
| Level User goal | Summary |
| Trigger | same |
| Minimal guarantee | same |
| Success guarantee | same, with "the vision is written", "use case" for "user workflow", and "where its service is" in place of "its projections" |
| (none) | i1, i2 (new) |
| §1 | step 1 |
| §2 | step 2 |
| §3 (cited F-6) | step 3; F-6's edge dropped, F-6 retired |
| §4 | step 5, with "use case" for "user workflow"; the vision split out to step 4 |
| §5 (cited UW-1) | step 6, calling `UC-88: Change the standing records`, use case by use case with architectural decisions last; vision to step 4 |
| §6 | step 7, citing `ADR-90 §Decision`; projections dropped, service added |
| §7 | step 8 |
| §8 | step 9 |
| 2a, 2a1 | 2a, 2a1, unchanged |
| 7a, 7a1 | 8a, 8a1 ("back to 7") |

## Where each requirement of F-6 went

| F-6 | Went to |
|---|---|
| §1 (ask when AGENTS.md names none, before working on the realization) | `?uc-start` step 3 and 2a; for work on the realization, `UW-7 §2a: Realize a change to the system` (already carries it; `dissolve/map.md` "dup") |
| §2 (name the chosen modality in AGENTS.md) | `?uc-start` step 7, with `ADR-90 §Decision`; `UW-7 §2a` |
| §3 (work only in a chosen modality) | `UW-7 §5: Realize a change to the system`; whether it is a business rule is for UW-7's conversion |

## Findings (not decisions)

- **The realization still cites the old records.** These are left coherently outdated until realizing the change brings them up to date (`rework.org`, 2026-12-04):
  - `evals/promptfooconfig.yaml` lines 218–277 cite `F-20261015-38qf §1, §2, §3` and `UW-20261015-nqdn` by their dated identifiers.
  - `skills/recs-kickstart/SKILL.md` step 5 puts the domain in `docs/vision.org`, which the vision ruling falsifies. Its step 6 still runs category by category, and its step 7 names "the paths of their projections". The Kickstart ruling and the success guarantee falsify both.
  - `skills/recs-brainstorming/SKILL.md` and `skills/recs-writing-plans/SKILL.md` carry F-6 §1–§3 in prose. That realizes `UW-7: Realize a change to the system`.
- **The agent draws, but the called use case has the record keeper tell.** `UC-106 §1: Create a proposal` reached through step 6 reads "the record keeper tells the agent what is to be recorded". In kickstart, the agent draws it from the realization and the record keeper reacts. No variation of `Create a proposal` says so.
- **Several records mean one thing by different words.** "use case at the heart of the core domain", "core domain", "spokes", "vision" and "AGENTS.md" are plain words that no ubiquitous language record holds. They are kept as the rulings and UW-8 use them. No new term is written.

## How obvious it was

Mostly obvious:
- `rework.org` had already ruled that UW-8 becomes a use case.
- The Kickstart ruling redraws step 5.
- `BR-70` forces one proposal per use case and its spokes.
- `ADR-90 §Decision` settles where the modality is named, and two other rulings falsify "projections".
- Each F-6 requirement already had a carrier, and the retirement follows five precedents.

Less obvious, each my own call and noted above:
- Summary over User goal. Calling a Summary forces it.
- Calling `UC-88` rather than `UC-106`, which an earlier held draft supports.
- Not drafting the business rule for F-6 §3 now.
- Splitting the vision into step 4, and folding the architectural decisions into step 6 to keep nine steps.
- The two interests.
- Keeping step 3 as the record keeper's own step rather than a call of `Answer a question the agent raises`.

Nothing needed a question to the record keeper. What the draft leaves aside is listed in `questions.md`.
