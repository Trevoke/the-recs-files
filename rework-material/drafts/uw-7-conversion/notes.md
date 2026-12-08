# How UW-7: Realize a change to the system was converted (draft, unassisted)

Nothing here stands. `proposal.org` passes `./recs-db check form` (run from `recs_db/` against the service on 4790, 2026-12-07), on its first run and again after the two architectural decisions were added:

```
The change would be applied; nothing was written.
```

Records were read only through `recs-db` (`show`, `context`, `cites`, `cited-by`, `uses`, `lineage`, `projection`, `search`, `proposals`, `check citations`). There were no open proposals.

## What the draft proposes

| Handle | Kind | Title | Supersedes |
|---|---|---|---|
| `?uc-realize` (source record) | UC, summary | Realize a change to the system | `UW-7: Realize a change to the system` |
| `?adr-prototype` | ADR | The code realization skills are a prototype adapted from superpowers | `ADR-92: The code realization skills are a prototype adapted from superpowers` |
| `?adr-flow` | ADR | Keep the order of the skills in a skill flow beside them | `ADR-91: Keep the order of the skills in a skill flow beside them` |

No retirement.

Edges of `?uc-realize`:
- Steps 3 and 6b2 call `UC-88: Change the standing records`.
- Extensions 2a1 and 6b1 call `UC-104: Answer a question the agent raises`.
- Steps 5 and 6 cite `BR-61: Only standing records count in a decision` (its Business rules section).
- Each term a section uses is cited in double brackets in that section (`BR-60: A proposed record's text cites in double brackets each term it uses and each use case it calls`). The fields hold no bracket; the terms they use are uses edges from the whole record, as in TRF-120.

No edge needs a move:
- `cited-by UW-7` is empty.
- `cited-by ADR-92` is `ADR-91 §Decision` only, and `?adr-flow` supersedes ADR-91 and cites `?adr-prototype` instead (`BR-70: A proposal's records rest only on standing records and on one another`).
- `cited-by ADR-91` is empty.

Once accepted, `check citations` lists nothing: its three lines today are all UW-7's (`§3` cites `UW-1: Create a record` and `UW-5: Supersede a record`; `§5b` cites `UW-1`).

## What settled each choice

- **Converted, keeping its title.** `rework.org` "Categories and identifiers": "Remaining: UW-7 to become a use case". The UW-9 → `UC-103` and UW-8 → `UC-110` conversions kept their titles.
- **Step 3 and 6b2 call `Change the standing records`, not `UC-106: Create a proposal` and `UC-96: Supersede an accepted record`.** `UW-1`'s lineage ends at `UC-106: Create a proposal`, and `UW-5`'s at `UC-96: Supersede an accepted record`. Both only make a proposal. UW-7 §3 and §5b rest on a decision that stands ("once it stands, back to 5"; the minimal guarantee). `UC-88` carries making the proposal and agreeing to it, superseding included (`UC-88 var 1`). This follows `BR-80: An updated edge goes to the successor and sections that carry what its record rests on`, and the TRF-120 precedent, which replaced UW-8 §5's `UW-1` citation the same way.
- **Level Summary, over User goal.** Calling `UC-88`, a Summary, forces it, as it did for `UC-110: Start a project's records from its realization` (TRF-120). Cockburn (`cockburn-use-cases.org`, "Goal levels"): a summary "involves multiple user goals". Realizing a change runs over several sittings.
- **The stops for the record keeper's decision call `Answer a question the agent raises`.** `rework.org` "Framing a question" (2026-12-08): "Every extension where a use case stops for the record keeper's decision calls UC-103", now `UC-104` (TRF-119). These are 2a (no modality named) and 6b (a decision no record holds). The wording follows `UC-106 §2a, §3a: Create a proposal`: one call, then the caller's own continuation. 8a (the record keeper declines) is their own action and asks nothing, so it calls nothing.
- **Bringing the realization's citations up to date is this use case's (step 4, step 5, success guarantee, i3).** `rework.org` (2026-12-04):
  > code, tests, skills and plans that cite a record the proposal supersedes or retires are left coherently outdated, still citing the records as they stood, until realizing the change brings them up to date; that is a use case of Record realization, the successor of `Realize a change to the system`, still to be drafted.

  Step 4 finds each place in the realization that cites a record the change superseded or retired, or says a term it superseded. Step 5 plans bringing each up to date. "Says a term it superseded" carries the improvement parked from UW-4 (`rework.org` "Improvements": a use case of the realization flow carries an accepted rename into the code, tests and skills). A rename is an ordinary record change (TRF-117), so it reaches the realization like any other.
- **Plans are left out of step 4.** The ruling above names plans among what is left outdated. `ADR-88 §Decision: A plan keeps the citations it was written with` stands and says every sweep leaves a plan as written. Step 4 looks in the realization, and `UL-57: Realization` ("the code, skill text, or other work that makes a system do what its records say") holds no plan. See Findings.
- **Starting from an accepted proposal (1b, 3a).** `UC-109 §6, §7: Agree to a proposal` ends by showing what now needs attention among the records and open proposals; the realization is not walked (`rework.org` 2026-12-04: "A proposal neither finds nor changes the realization"). A proposal accepted outside this use case, such as a rename, is realized later. 1b lets the record keeper start from it; 3a skips settling when every decision already stands. The trigger stays as UW-7 has it, since the system not yet doing what an accepted proposal says is still "something it does not yet do".
- **The F-6 requirements survive where its accepted retirement reason (TRF-120) puts them.**
  - `F-6 §1` (ask when AGENTS.md names no modality, before working on the realization) → 2a, 2a1.
  - `F-6 §2` (name it in AGENTS.md) → 2a2.
  - `F-6 §3` (work only in a chosen modality) → step 6, "in the project's realization modalities", as UW-7 §5 had it.
- **No business rule for `F-6 §3`.** The `dissolve/map.md` "BR-modality" would restate step 6. TRF-120's retirement reason, which the record keeper accepted, names `UW-7 §5` as what carries it, and step 6 carries it with the same words. Nothing in the realization flow needs examples beyond the step.
- **Choosing a modality stays in each use case; no shared subfunction.** `UC-110 §3, §2a, §7: Start a project's records from its realization` and this draft's 2a both have the record keeper choose. The drafting check (`rework.org`, 2026-12-04) puts a repeated clause into a subfunction the callers already share, and they share none. Cockburn (`cockburn-gives-shared-behaviour-a-use-case-of-its-own-...org`): subfunctions are included "only as you have to … for readability, or because many other goals use them". Here there are two goals, and they behave differently:
  - UC-110 always chooses (step 3), confirms modalities already named (2a1), and names them in AGENTS.md together with the service (step 7).
  - This draft only reads them, and asks only where none is named.

  An extracted subfunction would also supersede `UC-110`, which was accepted the day before. My call; see `questions.md` "Also open".
- **Minimal guarantee reworded.** "proposed or rejected record" becomes "a record that does not stand". "Rejected" is no longer a status (`UL-67: Abandoned`, `UL-70: Abandoned`), and `BR-61: Only standing records count in a decision` is the rule. `dissolve/map.md` (its §2 of `F-20261014-pbwk: A record change is agreed before it stands`, "BR-standing") traced UW-7's minimal guarantee to that rule, so the draft cites it at steps 5 and 6.
- **Interests (new; UW-7 had none).** My wording, drawn from the vision:
  - i1 draws on "Getting from their agent the system they described".
  - i2 draws on "Changing their mind safely" and the minimal guarantee.
  - i3 draws on "Knowing what is true of their system, where a decision lives in … the code, and these disagree".
- **"user workflow" → "use case" in 1a.** No user workflow stands once UW-7 is superseded.
- **`ADR-92` and `ADR-91` take successors.** `Find what a proposal changes §5, §7` has the agent find each invalidated sentence and draft a successor for the record that holds it. The prototype skills serve UW-7's steps; once UW-7 is superseded, no user workflow stands. So these sentences are invalidated:
  - `ADR-92 §Consequences: The code realization skills are a prototype adapted from superpowers` reads:
    ```
    Each prototype skill serves the steps of a user workflow it serves; how it
    ```
    It becomes "the steps of a use case it serves".
  - `ADR-91 §Context, §Decision: Keep the order of the skills in a skill flow beside them`:
    - §Context: "a reader checking the skills against the user workflows" becomes "the use cases".
    - §Decision: "cites the user workflow step or extension it realizes" becomes "the use case step or extension".

  `?adr-flow`'s edge to ADR-92 goes to `?adr-prototype`. Everything else in both records is carried word for word.

## Where each section of UW-7 went

| UW-7 | Went to |
|---|---|
| actor, scope | same |
| level User goal | Summary |
| Trigger | same |
| Minimal guarantee | "a record that does not stand" for "a proposed or rejected record"; cites `BR-61` at 5, 6 |
| Success guarantee | same, plus "cites no record the change superseded or retired" |
| (none) | i1, i2, i3 (new) |
| §1 | step 1 |
| §2 | step 2 |
| §3 (cited UW-1, UW-5) | step 3, calling `UC-88: Change the standing records` |
| (none) | step 4 (find what the change leaves outdated in the realization) |
| §4 | step 5, plus bringing each place found up to date |
| §5 | step 6 |
| §6 | step 7 |
| §7 | step 8 |
| 1a, 1a1 | 1a, 1a1, "use case" for "user workflow" |
| (none) | 1b, 1b1 (start from an accepted proposal) |
| 2a, 2a1 | 2a; 2a1 calls `UC-104`; 2a2 names the modality in AGENTS.md |
| (none) | 3a (every decision already stands) |
| 5a, 5a1 | 6a, 6a1 ("back to 6") |
| 5b, 5b1 (cited UW-1) | 6b; 6b1 calls `UC-104`; 6b2 calls `UC-88`, back to 6 |
| 7a, 7a1 | 8a, 8a1 ("back to 3") |

## Findings (not decisions)

- **`rework.org` names plans among what realizing brings up to date (2026-12-04), while `ADR-88 §Decision: A plan keeps the citations it was written with` leaves plans as written.** The draft follows the standing record (`BR-61`).
- **`rework.org` "Framing a question" still says `UC-103`.** The standing record is `UC-104: Answer a question the agent raises` (TRF-119).
- **`ADR-91 §Decision` names `skills/skill-flow.dot`, which is not on disk.** Its §Consequences checks citations "against the records on disk", but the records are in the store. Neither comes from this change. The successor carries both as written.
- **`BR-72: No citation joins a missing record or section` §1, §2 have a UI record citing a step of a user workflow "Rename a term".** `BR-66: A record has edges only to its own category and the categories its category points to` gives UI no edge to a user workflow, and UW-4 Rename a term was retired by TRF-117. This is not from this change.
- **The realization still cites UW-7.** It is coherently outdated until this use case is realized:
  - `evals/promptfooconfig.yaml:255` cites `UW-20261015-nkb5 2a` by its dated identifier.
  - `skills/recs-brainstorming/SKILL.md` and `skills/recs-writing-plans/SKILL.md` carry F-6 §1–§3 in prose.

## How obvious it was

Mostly obvious:
- The rulings decided that UW-7 becomes a use case.
- Every stop calls `UC-104`.
- The successor of UW-7 brings outdated citations up to date (2026-12-04).
- The TRF-120 precedent settled calling `UC-88` and the Summary level.
- TRF-120's retirement reason named UW-7's carriers of F-6.

My own calls, each noted above:
- Adding step 4 and extensions 1b and 3a.
- Leaving plans out against the ruling's wording, since `ADR-88` stands.
- No subfunction for choosing a modality.
- No business rule for F-6 §3.
- The three interests.
- Pulling `ADR-91` and `ADR-92` in as invalidated by the last user workflow going.

None needed a question that stops the draft; the open ones are in `questions.md`.
