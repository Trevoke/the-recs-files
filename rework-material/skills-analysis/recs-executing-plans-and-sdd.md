# recs-executing-plans and recs-subagent-driven-development: how they should change

Skills: `skills/recs-executing-plans/SKILL.md` (EP below),
`skills/recs-subagent-driven-development/SKILL.md` (SDD), and its
`implementer-prompt.md` (IMP), `spec-reviewer-prompt.md` (SPEC),
`code-quality-reviewer-prompt.md` (CQ). Analysis only; no skill changed.
Neither skill's text cites any record, so there were no identifiers to
resolve; every record below was opened with `./recs-db show`.

## What the skills reify, and the records they rest on

Both skills reify `UC-114 §6, §6a, §6b: Reify a change to the system`:
- §6: the agent carries out the plan in the project's reification modalities, checking each step against the records it cites
- §6a: a check fails; the agent finds the cause before changing the reification, back to 6
- §6b: carrying out the plan turns up a decision no record holds; the agent asks the record keeper (`UC-104: Answer a question the agent raises`), the record keeper changes the standing records (`UC-88: Change the standing records`), back to 6

They lead into `UC-114 §7, §8, §8a: Reify a change to the system`:
- §7: the agent shows the record keeper the reification and how it was checked
- §8: the record keeper agrees
- §8a: the record keeper declines; the agent and the record keeper settle what differs, back to 3

They also serve the success guarantee of `Reify a change to the system` ("the reification does what those records say, checked against them, and cites no record the change superseded or retired") and its minimal guarantee ("no change to the reification rests on a record that does not stand").

Records they must rest on:
- `BR-61: Only standing records count in a decision` (the business rule of `Reify a change to the system` §5, §6)
- `ADR-88: A plan keeps the citations it was written with`, and the record keeper's ruling in `rework.org`, "Plans": a plan is never brought up to date; when a record changes, a new plan is written
- `UC-104: Answer a question the agent raises`, `UI-38: The reply that brings the record keeper a question`, `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then`
- `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`, `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`
- `UC-88: Change the standing records` (through `recs-writing-records`, as AGENTS.md now says)
- `ADR-89: The agent speaks in the ubiquitous language`, `BR-62: A concept goes by one term`, `BR-64: New terms wait for the record keeper's agreement`, `BR-83: Words their bounded context already has are not offered as candidates`
- `ADR-119 §Decision, §Consequences: The code reification skills are a prototype adapted from superpowers`
  - §Decision: executing plans and subagent-driven development are among the prototype skills adapted from superpowers
  - §Consequences: how a prototype skill serves its use case steps stands in no record and changes without a record change; a part that must hold is raised as a record change
- `ADR-120 §Decision: Keep the order of the skills in a skill flow beside them`
  - §Decision: `skills/skill-flow.dot` holds each load, hand off and delegate as an edge citing the use case step or extension it reifies
- `ADR-9 §Decision: Render each harness's package from capability markers and a harness profile`
  - §Decision: each harness-dependent phrase in skill text is a capability marker `{{trf: ...}}`
- `UL-81: Reification` (Record reification), `UL-82: Reification modality` (Record reification), `UL-80: Citation` (Record management), `UL-54: Sweep` (Record management), `UL-6: Record keeper`, `UL-74: Agent`

## Changes

### (a) Stale record citations and old identifiers

None. Neither skill cites a record by identifier. Items under (b) name
retired kinds of record in prose.

### (b) Old forms and words

1. EP:21. Now: "user workflows, architectural decisions, features, message catalog entries, whatever the project keeps". Records: the kinds `./recs-db projection` lists (UC, BR, UI, SG, IO, DD, PERF, UL, BC, ADR); feature records and user workflows are retired or converted (`rework.org`, "Categories and identifiers"). Change: name the kinds by the AGENTS.md list, or point at `./recs-db projection` rather than enumerating.
2. EP:55. Now: "never modify the project's record files - the user workflows, architectural decisions, features, ubiquitous language, message catalog". Records: records are in the store, read through `recs-db`; a record changes only through a proposal the record keeper agrees to (`UC-88: Change the standing records`; `ADR-99 §Consequences: Ship the system as skills`: "a record change the agent sends is the record keeper's"). Change: "never send a record change (`recs-db propose`, `revise`, `accept`, `abandon`) unless the record keeper directs it, through `recs-writing-records`"; drop "files" and the kind list.
3. SDD:12. Now: "the user workflows, architectural decisions, features, ubiquitous language, and any catalog of exact user-facing text". Same change as 1; the exact words a person is shown are a UI record's (AGENTS.md-moved "Where each thing about a use case is held").
4. IMP:21-23. Now: "FULL TEXT of the record sections the task cites - user workflows, architectural decisions, features, ubiquitous language entries, cataloged user-facing text". Change: "the `./recs-db show` output of each record the task cites, with the sections it cites"; drop the kind list.
5. IMP:26. Now: "Do not modify a record file." Change: "Send no record change." (see 2).
6. IMP:93-94, SPEC:7-9, SPEC:39-40, SPEC:83-85, SDD:161, SDD:165, SDD:234. Now: "user-facing text the project catalogs", "cataloged text", "catalogs exact user-facing text". Records: the exact words of a reply or refusal are a UI record's (e.g. `UI-38: The reply that brings the record keeper a question` gives the words to say). Change: "the exact words a UI record gives"; keep the character-for-character check.
7. SPEC:89. Now: "Was any record file modified?" Records: there are no record files to diff; in this project the store is at `records/store`, committed only with the service stopped (AGENTS.md). Change: ask whether the diff touches the store, and whether `./recs-db proposals` shows a proposal the task opened; see finding 6.
8. EP:22, EP:12, EP:88. Now: "your human partner", "architect review", "Partner updates the plan". Records: the actor is the record keeper (`UL-6: Record keeper`; `Reify a change to the system` names the record keeper as primary actor). Change: "the record keeper".
9. EP:57, SPEC:104-106. Now: "refer to the record by its record name", "cited by its record name". Records: `SG-2` and `SG-3` (above). Change: cite as SG-2 gives, with the sections meant, and refer again as SG-3 gives; or simply point at AGENTS.md "Citing a record".
10. SPEC:61, SPEC:74, SPEC:80. Now: "extra features", "unnecessary features", "the right feature but wrong way". "Feature" now names a retired kind of record. Change: say "behaviour" or "work" (generic words, no new term).
11. IMP:95-96. Now: "comments cite records only". Records: `UL-80: Citation` (Record management) is a reference to a record or to a heading of the knowledge base; AGENTS.md "How to work on the reification" allows both. Change: "a comment is a citation of a record or of a knowledge base heading, and nothing else".
12. EP:78-83, IMP:41-44, IMP:83-90, SPEC:91-98. Now: "A comment says what is true now: what will be true later belongs in the plan, and what used to be true belongs in the commit"; the forecast/reminisce checks; "the one in its AGENTS.md or equivalent, which says what a comment may explain". Records: the comment rule now in AGENTS.md says a comment is a citation and nothing else and never restates what it points at; under it a comment cannot forecast or reminisce at all. Change: replace each check with "every comment in the diff is a citation, one to a line, of a record and the section carrying the claim, or of a knowledge base heading, and restates nothing"; keep the point that a plan snippet's comments are not to be transcribed. The full rule now goes to `recs-test-driven-development` (agents-md-moved.md); point the implementer there instead of restating it.
13. Description lines and SDD:8, EP:14. Now: "implementation plan", "implement this plan". Records: `UC-114 §6: Reify a change to the system` says the agent "carries out the plan"; `rework.org`, "Reification": the plan is part of the reification work. Change: optional rewording to "carry out the plan"; "implement" is not a term, so this is low priority.
14. "sweep" (EP:75, SDD:110). Stays: `UL-54: Sweep` (Record management) stands. See finding 7.

### (c) Behaviour the use cases require that the skills lack

1. Questions from the implementer (SDD:49-50, SDD:68-70, SDD:241-244, IMP:28-36, IMP:58-59). Now: the controller "Answer[s] questions, provide[s] context". Records: `Reify a change to the system` §6b, and `BR-61: Only standing records count in a decision`. Change: the controller answers only from standing records it has opened; a question no standing record settles is §6b: the controller stops dispatching, asks the record keeper as `UC-104: Answer a question the agent raises` and `UI-38` give, and holds the implementer until the answer. Where the answer needs a record change (`Answer a question the agent raises` §9a), it goes through `recs-writing-records`, and execution resumes at §6. **Riskiest change**: today the controller can settle a record keeper's decision itself, silently.
2. Asking the record keeper, in EP (EP:20-22, EP:53-68). Now: "Raise them with your human partner"; "Stop, refer to the record by its record name, say what the plan needs from it, and wait." Records: `Reify a change to the system` §6b calls `Answer a question the agent raises`; the reply is `UI-38` (vision, use case step, words, rule, `SG-1` question card, question, `Also open:`). Change: replace both with "ask as `UC-104: Answer a question the agent raises` gives" (AGENTS.md "Framing a question" carries the frame); one situation at a time; the rest listed as open.
3. A failed check (EP:59-68 "test fails", "Verification fails repeatedly"; SDD:252-254 "Dispatch fix subagent with specific instructions"). Records: `Reify a change to the system` §6a: find the cause before changing the reification, back to 6. Change: on a failed check, load `recs-systematic-debugging` to find the cause before any fix (for SDD, the fix subagent is given the cause found); ask the record keeper only when the cause is a decision no record holds (§6b). Today EP stops and asks for every failing test, and SDD fixes without a cause.
4. Checking the plan's citations stand (EP:18-23, SDD:62 "note context and cited records"). Records: `BR-61`; the minimal guarantee of `Reify a change to the system`; `ADR-88 §Consequences`: a plan may cite a withdrawn record, and its reader follows the status to the successor; AGENTS.md "Records are read through recs-db". Change: before the first step, open each record the plan cites with `./recs-db show` and check it is Accepted; a cited record that is proposed, withdrawn or retired is not standing, so the plan cannot rest on it: stop, and (per the "Plans" ruling) a new plan is written, rather than the plan edited. See finding 1.
5. Checking each step against the records it cites (EP:28-32 "Run verifications as specified"). Records: `Reify a change to the system` §6. Change: EP checks each task against the records it cites, not only by the plan's own verifications; SDD's spec review already does this, and EP should say the same (it has no reviewer).
6. Citations in the reification name standing records (SPEC "Record drift"). Records: success guarantee and interest i3 of `Reify a change to the system` ("cites no record the change superseded or retired"; "each citation in the reification to name a standing record"). Change: add a spec review check: every citation the diff adds or keeps names a record that `./recs-db show` gives as Accepted, and a section it has.
7. Plans never change (EP:40-44 "Apply changes if needed", EP:85-89 "Partner updates the plan based on your feedback"). Records: `ADR-88: A plan keeps the citations it was written with`; `rework.org`, "Plans": "A plan is never brought up to date ... when a record changes, a new plan is written." Change: a plan is not edited during execution; where the record keeper's feedback changes what the system should do, the work returns to settling the change (`Reify a change to the system` §8a goes back to §3) and a new plan is written. Feedback that changes no record (a defect in how a step was carried out) is a fix, not a plan change. See finding 1.
8. Showing the reification (EP:34-38 "Ready for feedback"; SDD has no human checkpoint before `recs-finishing-a-development-branch`). Records: `Reify a change to the system` §7, §8, §8a. Change: at the end, show the record keeper the reification and how it was checked, each check against the records cited (SG-2/SG-3); a decline goes back to settling the change (§8a), not to further batches. Where step 7 lives (here, `recs-verification-before-completion`, or `recs-finishing-a-development-branch`) is the skill flow's to say; see 10.
9. Stale copies after a record change (SDD:62, SDD:205, IMP:19-23). Records: AGENTS.md "A session and its subagents carry what this file quotes; cite the store"; `UC-109 §7: Agree to a proposal` (the agent shows what now needs attention after an acceptance). Change: after §6b2, re-open with `./recs-db show` each record a remaining task cites before pasting it into a prompt; the text extracted at the start is stale.
10. The skill flow (SDD:16-32, SDD:42-87, SDD:256-267, EP:46-51). Records: `ADR-120 §Decision: Keep the order of the skills in a skill flow beside them`. Change: each load, hand off and delegate these skills make (to the three prompt templates, `recs-test-driven-development`, `recs-systematic-debugging`, `recs-requesting-code-review`, `recs-writing-records`, `recs-finishing-a-development-branch`, and between the two skills) becomes an edge of `skills/skill-flow.dot` citing `Reify a change to the system` §6, §6a, §6b or §7, or `ADR-119`. The file was never written (`rework.org`, "Improvements").
11. Harness phrases (EP:23 "Create TodoWrite", IMP:6 and SPEC:12 "Task tool (general-purpose)", CQ:15 "Task tool (recs-code-reviewer)", EP:49-50 "REQUIRED SUB-SKILL"). Records: `ADR-9 §Decision`. Change: write each as a capability marker (delegate, load, harness tool). No skill in `skills/` carries a marker today; see finding 5.
12. The reification modality (IMP:45-47 "run the project's test command (npm test, cargo test, pytest...)"). Records: `Reify a change to the system` §2, §6: the agent reads the project's reification modalities from AGENTS.md and carries out the plan in them. Change: tell the implementer the modality and its check as AGENTS.md names them (here: skill text, checked by evals), instead of assuming a code test command.

### (d) Text moved out of AGENTS.md that these skills should take

1. "recs-subagent-driven-development: one writer to a worktree's index". SDD:95-103 ("One writer per worktree") already holds every sentence of it, in fuller words, and SDD:227-228 repeats it under Red Flags. No change needed; optionally align the wording with the moved text. AGENTS.md keeps a three-line version; the two do not contradict.
2. Nothing is filed under recs-executing-plans.
3. Indirectly: the full comment rule is filed under `recs-test-driven-development` and `recs-requesting-code-review`. IMP, SPEC and EP should point at those (the implementer uses `recs-test-driven-development`; CQ already delegates to `recs-requesting-code-review/code-reviewer.md`), not restate the rule (see (b) 12).
4. Indirectly: "Framing a question, in full" is filed under `recs-brainstorming`, or dropped since `UC-104` and `UI-38` carry it. These skills should point at `UC-104: Answer a question the agent raises` and AGENTS.md, not copy it.

### (e) Text that belongs elsewhere or should go

1. EP:70-76 and SDD:105-111, "Speak using the ubiquitous language". AGENTS.md "No new term without agreement" carries it every reply, in a newer wording that the skills lack ("none spelled like a term of its bounded context", `BR-83`). Change: drop both sections, or cut each to one line citing `ADR-89: The agent speaks in the ubiquitous language` and `BR-64: New terms wait for the record keeper's agreement`. The same section is copied into `recs-verification-before-completion` and `recs-finishing-a-development-branch` (seen in passing).
2. EP:78-83, the paragraph on plan snippets' comments: keep the snippet point (not in AGENTS.md), drop the "true now / later / used to be" sentences (see (b) 12).
3. SDD:190-220 "Advantages": superpowers marketing; no use case step rests on it. Candidate to cut; low priority.

## Findings for the record keeper

1. `UC-114 §6b: Reify a change to the system` goes "back to 6" after the record keeper changes the standing records, i.e. carrying on with the same plan; the record keeper's ruling in `rework.org`, "Plans", says that when a record changes, a new plan is written (`Reify a change to the system` §5). The two seem to disagree on where §6b returns to.
   - §6b: carrying out the plan turns up a decision no record holds; ask, change the records, back to 6
2. No record holds the one-writer rule for a worktree's index, or that reviewers are read-only on frozen SHAs. AGENTS.md and SDD hold it. Under `ADR-119 §Consequences`, a part of the prototype that must hold is raised as a record change; this one looks like it must hold.
3. No record holds the comment rule (a comment is a citation and nothing else). AGENTS.md holds it, and it is filed for `recs-test-driven-development`. `UL-80: Citation` (Record management) defines a citation, but no record says code carries only citations.
4. No record holds the two-stage review (spec, then code quality) or batches with checkpoints; both are prototype behaviour under `ADR-119`. `Reify a change to the system` §6 says only "checking each step against the records it cites", and §7 shows "how it was checked". Whether the per-batch checkpoint of EP is wanted at all, beyond §7, is not said by any record.
5. `ADR-9: Render each harness's package from capability markers and a harness profile` stands, but no skill under `skills/` carries a `{{trf: ...}}` marker; only `docs/plans/2026-10-19-harness-rendering-design.md` does. Either the decision is not yet reified, or it no longer holds.
6. What the skills forbid ("no subagent modifies a record") is now about the store, which a spec reviewer on frozen SHAs cannot see in general (only here, where the store is committed at `records/store`). No record says how the agent tells whether a step sent a record change.
7. The brief lists "sweep" as an old word, but `UL-54: Sweep` (Record management) stands and AGENTS.md uses "sweep the agreed word". The skills' use of it stands with the record.
8. `UC-114 §5: Reify a change to the system` says the plan has "steps", each citing the records it reifies; the skills' plans have "tasks", each made of "bite-sized steps". No record says which unit a citation and a check attach to; the skills have no agreed word for a task.
9. No term names what SDD calls "the spec" (the task text and the records it cites); it is a superpowers word. No new term proposed here.

## Estimate

Medium rewrite for SDD and its three prompts (the dot graphs, the question path, the review checks); small to medium for EP. Most of (b) is mechanical. The riskiest change is (c) 1: routing an implementer's question that no standing record settles to the record keeper through `UC-104: Answer a question the agent raises` instead of letting the controller answer it, because it changes when the loop stops and depends on finding 1 (where execution resumes afterwards).
