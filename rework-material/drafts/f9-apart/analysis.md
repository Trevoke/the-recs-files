# F-9 taken apart against the standing records, with UW-4

Read-only, through recs-db show, cites, cited-by, uses, search, projection and proposals, on 2026-12-06. There were no open proposals. Nothing here stands.

## The rulings measured against

From rework.org, lines 145–152:

- **R1 (l.145):** a redefinition or rename is an ordinary successor proposal. `ADR-76 §Consequences` reads: "A redefinition supersedes the term's record like any other record, with no exception, and so does a rename." Also from l.145: a user workflow calls out to features and business rules, and holds none of a feature's content.
- **R2 (l.146):** uses edges say which records use a term. Where in the text it is used is a small search.
- **R3 (l.147):** search rests on the graph first, then the vector search. Not every word is a term.
- **R4 (l.150–152, still open `[ ]`):**
  - A sentence cites a term in brackets, in any word form.
  - A record that uses a term without an edge gets one.
  - An old-word sentence is invalidated by the renaming proposal, which takes a successor (UC-74 §5–§7).
  - What is related is the record keeper's to determine.

## Facts the tables rest on

- Nothing cites, uses or calls F-9 or UW-4, and neither holds any edge.
- A uses edge names the sections it comes from. DD-29 gives it as `uses (term) (sections) (part)`, so the graph knows where a term is used down to the step.
- None of the 22 records citing `UL-15: Term` is a feature or a user workflow.
- R4 is in no record, and two standing records contradict it:
  - `IO-65`'s grammar is `"[[" name [SP section...] "]]"`, and its writer "writes no record name, title or description in it".
  - `ADR-61 §Decision` fills in the record name wherever the text is shown.
- No record says that a record using a term holds a uses edge to it.
- `UL-35: Invalidated sentence` ("A sentence that a record change makes untrue") does not settle whether an old-word sentence is invalidated.
- `UC-74 §3` reads "The agent vets that list, keeping each record that bears on the proposal".

## F-9: Every occurrence of a term is counted and given a verdict

| § | Says | Verdict | Carried by / ruling / gap |
|---|---|---|---|
| 1 | count every occurrence, stem, synonyms | Falls away; the finding is carried | R1–R3, as F-3 §3. `UC-74 §1` covers edges into the superseded term, and uses edges name sections (DD-29). `UC-74 §2` brings related records. A count adds nothing over `UI-26`. Synonyms: `BR-7` ("Each concept has one term and no synonym"). Residue: an edge-less use is found only by search until R4's "gets one" is recorded. F-3 was retired on the same footing. |
| 2 | other words for the same concept; the record keeper decides | Falls away in part; the decision is a gap | Under `BR-7` plus R4, such a word is the term, with an edge that moves. An edge-less one is found by `UC-74 §2`. Gap: the agent vets the list (`UC-74 §3`), and the record keeper sees only what was kept (`UC-86 §2`, `UI-26`) and may revise it (`UC-86 §3a` → `UC-85`). l.152 is not a record. |
| 3 | write the rule that tells a false sentence from a true one | Falls away | R1. `UC-74 §5` finds by judgement (`ADR-69 §Context`). Same footing as F-3 §2. |
| 4 | a verdict per occurrence: its replacement, or that it stands and why | Carried; "and why" falls away | Replacement: `UC-74 §6`, and `UI-26` "Invalidated sentences". Stands: `ADR-81 §Consequences` ("A record whose edges only move takes no successor"), `BR-45 §3`, and `UI-26` "Moved edges". "Why" is shown nowhere and falls with R1. |
| 5 | count again, show what wasn't shown | Carried; the count falls away | `UC-86 §4` (`UC-80 §2` re-runs UC-74), `UC-80 §2a` (UI-23), `UC-86 §5c` and `BR-57 §3`, the second paragraph of `UI-26` ("not shown before"), and `UC-86 §6–7`. |

## UW-4: Rename a term

| Part | Says | Verdict | Carried by / ruling / gap |
|---|---|---|---|
| Trigger | the spelling changes, the meaning is kept | Carried | `UC-82 §1`; `ADR-76 §Consequences`; `ADR-85 §Decision` ("its title and its wording included") |
| Minimal guarantee | nothing stands before agreement | Carried | the minimal guarantees of `UC-82` and `UC-86` |
| Success guarantee | the new spelling stands wherever the old one stood, except superseded and retired records and plans | Records: only once R4 is recorded. Exclusions: carried. Outside the records: open | The successor stands and edges move (`UC-86`, `ADR-81 §Decision`). The old word is replaced only under R4, and `IO-65` forbids the bracket form. Exclusions: `BR-22`, `ADR-4 §Decision`. Skills, code and AGENTS.md are unreached. `UL-13: Sweep` has no use case (Q3). |
| §1 | the term and its new spelling are given | Carried | `UC-82 §1` |
| §2 | the new spelling is checked against defined terms | Gap | `BR-10` binds only the agent's candidates (`UC-76 §2a1`), and `BR-53 §4` allows the same word in another bounded context. No record checks a word the record keeper gives against the terms of its bounded context. |
| 2a, 2a1 | it is already defined: name that term, propose candidates | Proposing: carried; the trigger: gap | `UC-76 §2a1` with `BR-10` and `BR-7`; the trigger is as §2 |
| 2a2 | the record keeper agrees to one | Carried | `UC-76 §2a2`, `BR-18` |
| §3 | find and count every occurrence, stem, synonyms | Falls away | as F-9 §1; feature content held in a step (R1) |
| 3a, 3a1 | other words for the same concept, renamed with it | Falls away in part; the decision is a gap | as F-9 §2. Renaming them with it means further successors in the same proposal (`UC-82` var 1, `UC-74 §7`). |
| §4 | show the count and each sentence with its replacement | Carried bar the count, once R4 is recorded | `UC-86 §2` / `UC-78 §3` with `UI-26` |
| 4a | the record keeper rewords | Carried | `UC-86 §3a`, `UC-78 §4a` → `UC-85` |
| 4b | the record keeper declines | Carried | `UC-86 §3b` (`UC-77`), `§3c` |
| §5 | the record keeper agrees | Carried | `UC-86 §3` |
| §6 | replace in one pass, count again | Carried once R4 is recorded; the count falls away | `UC-86 §5` (`ADR-75 §Decision`); `ADR-81 §Decision`; `IO-65` (the service rewrites name and sections only); the successors from `UC-74 §7` |
| 6a | the recount finds an occurrence not shown | Carried | `UC-86 §4a` via `UC-80 §2a`; `UC-86 §5c`, `BR-57 §3`; `UI-26` |

### Feature content held in UW-4's steps (R1)

None of these is called out to; each is written into the step:
- §2 and 2a are a business rule (the gap above).
- §3 and 3a are a search mechanism (R2, R3).
- §4 is a UI record (`UI-26`).
- §6's "one pass" is `UL-13`, which `UC-86 §5` now carries by accepting the proposal whole.

## What I'd do

### F-9: retire now

Each requirement is carried or falls away on F-3's footing, and nothing cites it. Only §2's "the record keeper decides" remains, and that is R4's own proposal to settle (Q2).

Draft reason:
```
Its requirements are carried or fall away: each record that uses a renamed or redefined term is found by its uses edge to that term, by UC-74 §1: Find what a proposal changes, and each record related in meaning by UC-74 §2, with no count and no search by stem or synonym, a word for the term's concept being that term by BR-7: A concept goes by one term; each invalidated sentence is given the wording that replaces it by UC-74 §6, and a record whose edge only moves takes no successor by ADR-81 §Consequences: Move each edge that says what a record rests on to the successor of the record it names, in place; a sentence not shown before is found before acceptance by UC-86 §4: Agree to a proposal; and no rule telling a false sentence from a true one, and no reason a sentence stands, is written, since a redefinition or a rename is an ordinary record change.
```

### UW-4: blocked

1. **R4 must be recorded.** That means successors to `IO-65` and `ADR-61 §Decision`, plus a record saying a sentence that says a renamed term's old word is invalidated (a successor to `UL-35`, or a business rule beside `BR-22`).
2. **The §2/2a word clash needs a ruling:** a business rule, or the record keeper rules it falls away (Q1).
3. **The reach outside the records needs a ruling:** rework.org l.169 ("through UW-4") and l.264, and `UL-13: Sweep` (Q3).

Draft reason, for once 1 and 2 stand:
```
Renaming a term is no use case of its own: a rename supersedes the term's record like any other record, as ADR-76 §Consequences: Each term and each bounded context is a record of its own gives, through UC-82: Supersede an accepted record and UC-86: Agree to a proposal; each record that uses the term is found by its uses edge, by UC-74 §1: Find what a proposal changes; a sentence that still says the old word is an invalidated sentence, by [record], reworded by the proposal, its record taking a successor in it, by UC-74 §5, §6, §7; a word already defined in the term's bounded context is refused, by [record]; and the recount is the validation before acceptance, by UC-86 §4.
```

## Questions

**Q1.** Should a write rule refuse two terms with the same word in one bounded context?

The one where Ola renames "Loan" to "Hold". The bounded context "Circulation" holds "Loan" and "Hold" (a reservation).
1. Ola proposes a successor of "Loan" spelled "Hold", in "Circulation".
2. The agent drafts the changed sentences.

At step 1, is Ola stopped, or do two "Hold" terms stand in "Circulation"?

**Q2.** l.152 says what is related is the record keeper's to determine, but `UC-74 §3` has the agent vet. Does `UC-74 §3` need a successor, or are review and revision at `UC-86 §2`/§3a enough?

**Q3.** Does a rename reach skills, code and AGENTS.md? If so, through which workflow once UW-4 goes (`UW-7: Realize a change to the system` is the nearest)? If not, rework.org l.169 and l.264 need rewording.

**Also open:** no record says that a record using a term holds a uses edge to it.
