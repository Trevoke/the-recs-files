# Timing in the reshaped Stone records: trigger, step order, or rule?

Read from `A.json`, `B.json`, `C.json` (rules, examples, `uc_changes`, notes), the source requirements in `/home/stag/src/projects/stone/docs/features/` for the cases the task names, the draft use cases in `stone-summary/draft.md` §3.3 and §3.4, and `cockburn-use-cases.org`. Nothing in Stone or the workbench was changed.

## 1. The answer in short

**Timing in Stone is mostly split. No BR is a pure trigger.**

Of 35 timing BRs: 21 are rules (20 once BR-A34 merges into BR-A1), 12 split, 2 are step order, 0 are pure triggers. The pure occasions were already put in the use cases by the agents (one trigger, a handful of steps and extension conditions). What stayed behind in the BRs is something a trigger line cannot say.

A "When X, Stone shall Y" requirement in Stone carries up to three separate things:

| Part | What it is | Cockburn home | Deserves examples? |
|---|---|---|---|
| **Occasion** | the event itself: a checkpoint is reached, a release is asked for, an entry is appended | trigger of a sub use case, or the step at which an extension condition is detected | No. It becomes the When of other examples. |
| **Reach of the occasion** | which things the occasion touches: *which* interlocks are due, *which* places are seams, *for whom* a running total goes out | a definitional rule (it defines "due", "falls due") | Yes. This is where "once after the map, not once for each paper" lives. |
| **Bound** | what may not happen between the occasion and the response: "before the machine runs its next cycle", "before anything starts", "one consultation at a time" | a rule: an invariant a stakeholder relies on, true from every use case that reaches it | Yes, one example at the edge. |

The record keeper's hypothesis is **right for the occasion and wrong for the other two**:

- Right: the occasion gets no example of its own. Where an example's Then only says "and it happened then", it is redundant (10 examples, listed in §5).
- Right, and more common than expected: many examples filed under a timing BR are really examples of *another* rule (a count, an aggregation, a standing as WIP or scrap) with the timing as their When. 11 examples, and 3 more that were dropped, listed in §5 with the rule each belongs to.
- Wrong: the reach and the bound are real rules. "The planner is consulted once after the map over 200 papers" and "extract halts at 450 against a limit of 400 with three cycles journalled" say things no trigger line says.

Two families carry most of the timing, and they have the same shape:

| | Consultation | Interlock check |
|---|---|---|
| State-based trigger (Cockburn: "a time- or state-based initiation") | "A consultation of a resident planner falls due" starts *Consult a resident planner* | "An interlock breaches" starts *Hold the job at a breach* |
| Definitional rule: where the state arises | BR-A1, A2, A34–A38: the seams | BR-C3, C4, C5, C12: when an interlock is due |
| Bound | BR-A3 (nothing further starts), BR-A4 (one at a time), BR-A2/A37 (before the workcell finishes) | "before the next cycle", "before anything under a revised plan starts", "before anything starts" |

In both, the agents folded all three parts into each BR. Separating them gives one trigger line, one definition of "due", and one or two invariants per family.

## 2. Tests used

From Cockburn (`cockburn-use-cases.org`) and the rules-are-not-process principle:

1. **Trigger**: "what starts the use case, may be time event"; three kinds, the third "a time- or state-based initiation". Used where the sentence only names what starts an interaction.
2. **Extension condition**: "the condition says what was detected", numbered "by the step at which the condition is detected"; `*a` only for "a condition possible at any time". Used where the sentence names something found at a known step.
3. **Step order**: the sentence orders two things Stone does inside one run of one use case, and nothing outside that run can see the order.
4. **Rule**: holds from every use case that reaches it, can be restated with no "then", and can be broken in a way someone outside can see. Marks of a rule here: it spans two runs of a use case (two consultations, two releases), or it is cited from two use cases, or it says "only", "every", "at most one".
5. **Minimal guarantee**: "however it ends". Not asked for, but two requirements are this and nothing else.

## 3. Every timing BR, decided

Feature key: fhqm = `F-20261124-fhqm: A resident planner watches its workcell and revises the plan for the rest of the job`; 04jd = `F-20261124-04jd: A resident planner addressed to a workstation is consulted between its steps`; dr0m = `F-20261124-dr0m: A consultation begun and not ended is WIP, resumes where a release can resume it, and is scrap once another follows`; b7cc = `F-20261123-b7cc: A breach of any interlock holds the job`; 71tc = `F-20261124-71tc: The built-in events are always there and cannot be forged`; 9fqg = `F-20261125-9fqg: A job is released from a production plan in a facility`. Other codes are as the JSONs give them.

"Examples" column: **needed**, **redundant** (restates the timing), or **moves** (belongs to the rule named).

### Agent A: consultation

| BR | Covers | Decision | Why, and where the parts go | Examples |
|---|---|---|---|---|
| BR-A1 A consultation falls due wherever the plan is serial within the workcell | fhqm §6 | **RULE** (defines the trigger's occasion) | The occasion is already the consult trigger. What is left defines which places are seams. A trigger line cannot say "once after the map, not once for each paper". | Both needed. |
| BR-A2 Consulted after the last operation, or on reaching an empty workcell, before the workcell finishes | fhqm §7 | **SPLIT** | (a) Two more seams: join BR-A1's definition. (b) Bound: a workcell finishes only after that consultation. Rule. | not-known-yet: needed (edge of a). Adds an operation after summarise-work: needed (shows what b buys). |
| BR-A3 Nothing further starts while a consultation is due or under way | fhqm §8 | **RULE** | A While-state, not an occasion. Also what makes dr0m §1 true across releases. Cited by consult step 1 and p4xb 3e. | The one example was built by the agent from fhqm §10's case: redundant with BR-A4's. |
| BR-A4 One consultation at a time, the others in the order they fell due | fhqm §9, §10 | **RULE** | Spans two runs of *Consult a resident planner*. One use case run cannot state it. consult 1a is its detection. | Needed. Its Given says investigate's "falls due first" and its When says "both fall due at once": fix when carried. |
| BR-A10 A revise is checked only once the work beside the planner's workcell has finished | fhqm §23 | **STEP ORDER** | Already consult 3a1 before 3a2. Nothing outside the run sees it. | Redundant once 3a1 says "runs to its end". Or moves: the Given of BR-A19 (the revise leaves something after the work the journal holds). |
| BR-A11 A stage of the check runs only where the stages before it passed | fhqm §25 | **RULE**, restated without sequence | What is observable is what a refusal carries: the failures of the first stage that fails, with the missing reason beside them. DD-A8 holds the stage order. | Both needed (both built by the agent; the feature has none). |
| BR-A27 A breach where an accepted revise is to be appended holds the job only once its revision entry is appended | fhqm §46, dr0m §6 | **RULE** | Stated from two use cases (consult, p4xb), so no one sequence owns it. Timeless form: a held job's journal holds the revision entry of every accepted revise. | Redundant: same case as BR-C4's second example (watcher revisions 1). |
| BR-A34 A planner on a workcell enclosing a workstation is consulted about it as one operation | 04jd §1 | **RULE** (defines the occasion); merge into BR-A1 | 04jd §1 cites fhqm §6 and narrows one of its clauses. One rule. | Needed, as a third example of BR-A1. |
| BR-A35 A planner on a workstation is consulted after each task of the workcell in each role | 04jd §2 | **RULE** (defines the occasion) | The seams of a workstation. | Needed ("four times"). |
| BR-A36 Within a role's routed workcell, wherever the plan is serial; an operation and the step it ends are one seam | 04jd §3 | **RULE** (defines the occasion) | Same. | Both needed (two seams that coincide; a failure that ends the task). |
| BR-A37 The consultation after the step that gives a workstation its result is made before that result enters the as-built | 04jd §4 | **SPLIT** | (a) The last step's seam and the workstation's end are one seam: joins the definition. (b) Bound: the result enters the as-built only after it. Rule, the workstation's form of BR-A2 (b). | Needed for (a). Nothing shows (b). |
| BR-A38 Consulted about a failure only where an enclosing workcell reworks it | 04jd §5, §6 | **RULE** (defines the occasion) | §5 is one more seam. §6 is its edge: a failure that fails the job is no seam. §6 needs no extension of its own beyond 4cwz 5f. | Both needed; the second is the contrast. |
| BR-A43 A seam whose consultation ended is not consulted again | dr0m §2 | **RULE** | Holds across releases: at most one ended consultation to a seam in a task. | None, and none needed: BR-A47 and BR-A48 show the cases. |
| BR-A45 A resumed consultation is held to the max revise of the production plan it is released under | dr0m §7 | **SPLIT** | Rule: which max revise binds. Step order: "before the planner's workcell runs", already in p4xb 3g. | Both needed, for the rule. Neither shows the order. |
| BR-A50, BR-A51 A halted consultation is WIP until a later one follows; scrap once a later task reaches its seam | dr0m §11, §12 | **RULE** (two) | "Until" and "once" bound a standing (WIP, scrap) that interlocks read across releases. | Needed (4). |

Looked at, and not timing: BR-A6 ("when the consultation begins" fixes which revision is read), BR-A33 ("only once the inspection has accepted it" is a condition), BR-A44, A46, A47, A48 (what a release decides about a consultation). In all of these the occasion is already the When of every example, as the hypothesis expects.

### Agent B: release, rework, fallback

| BR | Covers | Decision | Why, and where the parts go | Examples |
|---|---|---|---|---|
| BR-B1 A facility and its production plans are validated where written and again at each release | 23 requirements | **SPLIT** | (a) Two occasions: steps that exist already (PP step 7, defrp step 2, 4cwz step 2). (b) "Before the release runs anything, with every failure found": extension 4cwz 2a. (c) The rule: which failures can only be found at release (an address within a resident planner). See undecided case 4. | 1, 2, 3: needed, for (c). 5: needed, for "every failure found". 4: redundant (a message's own example of one refusal). |
| BR-B9 An allocation's LLM clients are called in the order it names them | 77s9 §2–§4 | **RULE**, restated without sequence | "A model call is served by the first LLM client its allocation names that answers." An order of preference, not of time. | Both needed. |
| BR-B25 A release begins its job while the journal holds no revision entry | 9fqg §9, §10 | **RULE** (definition of begin and resume) | Could be two sentences in the ubiquitous language. | Both built by the agent, both redundant. The edge in its question (release entry appended, process dies before revision 0) is the example it needs. |
| BR-B26 A revision entry is appended only at a release that begins or revises its job | 9fqg §12 | **RULE** | "Only" closes over three steps (4cwz 3, es68 3, consult 3a3). No single use case can say "nowhere else". | Built by the agent, redundant. Its first question (a planner's revise is appended at no release) must be answered first. |
| BR-B28 A fallback starts its workcell again only once the max rework is spent | r72t §2, §3, §10, §11 | **SPLIT** | Trigger of *Start a workcell again under its allocation's fallback*: "a workcell fails with its max rework spent, its allocation naming a fallback it is not under" (4cwz 5c, rework 1b). Rule: rework first, then the fallback once, then the failure goes to the enclosing workcell. | 1, 2, 6, 7: move to BR-B11/B12/B19 (they show the count; the trigger is their Then). 3 (outermost workcell, whole job again): needed. 4 (before any failure is review's attempt's): needed. 5: the planner variation of fb. |

Looked at, and not timing: BR-B15, B16, B21 ("at a release" is p4xb's trigger and already the When of each example), BR-B19, B20, B23.

### Agent C: interlocks, journal, events

| BR | Covers | Decision | Why, and where the parts go | Examples |
|---|---|---|---|---|
| BR-C3 A tokens interlock is checked at every checkpoint of a machine its workcell encloses | b7cc §7 | **SPLIT** | Occasion: where the condition of 4cwz 5e is detected (step 5). Reach: tokens interlocks on workcells enclosing the machine: one clause of "when an interlock is due". Bound: no further cycle of that machine runs before the check. | Needed, for the bound: 450 against 400, three cycles journalled. It shows the overshoot is at most one cycle. |
| BR-C4 A revisions interlock is checked as each revision or refused-revise entry is appended | b7cc §8 | **SPLIT** | Occasion: detected at consult 3a3 and 3a2a. Reach: another clause of "due". Bound: nothing under a revised plan starts first. | First: needed. Second: moves to BR-A25/BR-A31 (it shows that a refused revise counts toward revisions; BR-A25 has the same facts). |
| BR-C5 At a release every interlock with spend or revisions counted is checked before anything starts | b7cc §10 | **SPLIT** | Occasion: p4xb step 2. Reach: third clause of "due". Bound: nothing starts first. | Second (held at 400213, holds again): needed. First (9,400 as scrap): moves to BR-C17 or the running total; it shows a total, not a check. Third: redundant with p4xb 2a. |
| BR-C6 At a release the running totals are published before anything starts | b7cc §9 | **STEP ORDER** | p4xb step 2 already holds it. See undecided case 2. | Moves to BR-C31 or DD-C3: asker's 20, 20, 20 and 60 show how a total gathers elements. |
| BR-C12 Every interlock due is checked, even where another breached | b7cc §16 | **RULE** | "Every" at one check; no sequence. It should cite the one definition of "due" in place of naming the three occasions again. | None; needs one (its own question is the case). |
| BR-C13 A job log holds one breach of an interlock per release | b7cc §18 | **RULE** | "At most one" over a release. | All three needed. |
| BR-C17 The task where a job-failing failure began is scrap from then on | hvf9 §11 | **RULE** | "From then on" bounds a standing. | Needed. |
| BR-C20 A broken device call has five seconds to end | f3aw §4, §5 | **RULE** (a duration) | A real rule about time. See undecided case 3. | Both needed. |
| BR-C21 An interrupted release journals nothing of a cycle that had not reached its checkpoint | f3aw §6 | **RULE** | A cycle is journalled whole at its checkpoint or not at all. The interruption is the When. | Needed (and it contradicts the rule's wording, as the agent says). |
| BR-C22 An interrupted release journals no change of the job's state | f3aw §7 | **RULE** | Same. | Redundant: it is UC-NEW-C1's main scenario told again. |
| BR-C30 Each published entry goes out as it is journalled, on stone- and its kind, as the same object | 71tc §2, §3 | **SPLIT** | Occasion: each step that journals. Topic and layout: IO-C5. Rule: what is published is the object the line holds. | First: redundant. Second (subscriber and jq read the same object): needed. |
| BR-C31 At a checkpoint a running total is published for the machine and every workcell enclosing it | 71tc §5, §17 | **SPLIT** | Occasion: 4cwz step 5. Reach: for whom. What a total gathers: DD-C3 and BR-C1. | First: needed (for whom). Second and third: move to BR-C1, which already has the same facts (500200; check-citations). |
| BR-C32 Within a planner's workcell, totals are published at the planner's name and carry the planner | 71tc §6 | **SPLIT** | Occasion: the same checkpoint. The rest is what the event carries: IO-C6. | Needed, for the format. |
| BR-C33 Running totals are published again when a result entry is journalled | 71tc §18 | **SPLIT**; see undecided case 2 | Occasion: a second point in step 5. What it shows: WIP becomes as-built. | Moves to the rule that a task's spend is WIP until its result is journalled (F-20261122-wr4v §6, which the source example cites). |

Looked at, and not timing: BR-C9, C10, C11 (precedence of failed over held; no sequence), C25, C27, C29 ("when it starts" is incidental; the rule is one edge entry to each predecessor), C34, C35.

### Counts for the BRs

| Decision | Count | Which |
|---|---|---|
| RULE | 21 | A1, A3, A4, A11, A27, A34, A35, A36, A38, A43, A50, A51, B9, B25, B26, C12, C13, C17, C20, C21, C22 |
| of which define a trigger's occasion | 5 | A1, A34, A35, A36, A38 |
| SPLIT | 12 | A2, A37, A45, B1, B28, C3, C4, C5, C30, C31, C32, C33 |
| STEP ORDER | 2 | A10, C6 |
| TRIGGER, pure | 0 | |

35 BRs in all. BR-A34 merges into BR-A1, which leaves 20 rule records.

## 4. Use case changes that are about when

| Use case change | Covers | Decision | Note |
|---|---|---|---|
| consult, trigger: "A consultation of a resident planner falls due" | fhqm §6, §7; 04jd §1–§6 | **TRIGGER**, correct | A state-based initiation. It should cite the one definition of where a consultation falls due, and not `covers` eight requirements: those are the rule's. |
| 4cwz 5d: "A resident planner's consultation is due" | | Extension condition, correct | The same state, seen from the caller. |
| consult 1b and p4xb 3e | dr0m §1 | Extension, correct | Follows from BR-A3; no example in the source. |
| consult 3a2a, 3a2b: the refused-revise entry is appended before the refusal reaches the planner | fhqm §40 | **STEP ORDER**; see undecided case 1 | |
| consult 3a3: end, then append, then run under the new revision | fhqm §43 | **STEP ORDER**; see undecided case 1 | Its lost example ("three cycles carry revision 1, the entry names revision 2") is not about order. It shows which revision a consultation's own entries carry: it moves to BR-C27 or a sibling of it. |
| p4xb 3i: an accepted revise never appended is checked again, before the interlocks are checked | dr0m §5 | **SPLIT** | Step order: "before anything further … and before the interlocks are checked". Rule, now missing: the revise is checked again against the *active* revision, not the one it was accepted against. Both lost examples (checked against revision 2; appended as revision 3) belong to that rule. |
| consult `*a` (A: fhqm §46; C: b7cc §8) | | Extension, **wrongly keyed** | `*` is for "a condition possible at any time". This one is detected where an entry is appended: key it to 3a3 and 3a2a. |
| hold step 1 "Stone checks each interlock that is due"; hold variation 1 (checkpoint, release, append) | b7cc §7, §8, §10 | **Not a step of hold, not a variation** | The check is how the callers detect the condition. *Hold the job at a breach* starts at "an interlock breaches". The three occasions are steps of three callers (4cwz 5, consult 3a3/3a2a, p4xb 2), each citing the definition of "due". A variation is "how differs while what is the same"; these are three places. |
| p4xb step 2: publish the totals and check the interlocks before anything starts | b7cc §9, §10 | **STEP ORDER**, correct | |
| 4cwz step 1: publish stone-release-started once subscribers are attached, before anything else | 71tc §1 | **STEP ORDER**, correct | Its example is carried by 4cwz 3b. |
| 4cwz step 2, PP step 7, defrp step 2: validate before running anything | 9fqg §6 | **STEP ORDER**, correct | |
| 4cwz step 3: the release entry first | 9fqg §7 | **STEP ORDER** | Its example is about what the entry carries (DD-B7), not about "first". |
| 4cwz minimal guarantee: the journal is closed however the release ended | 9fqg §13 | **MINIMAL GUARANTEE**, correct | B was right to add this as a fourth `where`. |
| 4cwz step 6: stone-release-ended "however it ends" | 71tc §8 | **MINIMAL GUARANTEE**, misfiled as a step | Same form as 9fqg §13. Now spread over step 6, 2a and 3b. Its example becomes the scenario of 3b. |
| 4cwz step 6: waits up to 2 seconds | 71tc §14 | A duration; see undecided case 3 | Sits in step text while BR-C20's five seconds is a rule. |
| UC-NEW-C1 step 5: closes the journal once every operation has stopped | f3aw §8 | **STEP ORDER**, correct | |

Counts: 1 trigger, 3 extension conditions (1 wrongly keyed, in two agents' versions), 8 step order, 1 split, 2 minimal guarantee, 1 use case whose first step and variation belong to its callers.

## 5. What happens to the examples

Of the 68 examples under the 35 timing BRs:

- **Needed where they are: 47.** Each shows a reach (which seams, which interlocks, for whom) or a bound (450 against 400; holds again before any call; one consultation at a time).
- **Redundant: 10.** BR-A3's, BR-A10's, BR-A27's, BR-B1's fourth, both of BR-B25's, BR-B26's, BR-C5's third, BR-C22's, BR-C30's first. Five of the ten were built by the agents because the form asked for an example and the feature had none; three more were carried in from a message or a workflow. Add BR-A11's two if the stage order in DD-A8 is thought enough.
- **Move to another rule, with the timing as their When: 11, and 3 that were dropped (the last two rows).**

| Example | From | Belongs to |
|---|---|---|
| triage's planner consulted once after extraction | BR-A34 | BR-A1 (one rule) |
| extraction's max rework is 2; no max rework addressed; sixth task fails; names no fallback | BR-B28 (4) | BR-B11, B12, B19: what "max rework spent" counts |
| watcher's first revise refused, second appended: revisions 2 | BR-C4 | BR-A25 / BR-A31: a refused revise counts toward revisions |
| extract spent 9,400 and faulted: tokens-scrap 9,400 | BR-C5 | BR-C17: spend of a failed task is scrap |
| asker spent 20 on each of three papers: 60 | BR-C6 | BR-C1 / DD-C3: a total gathers every element |
| paper 143 at 500200; check-citations over three papers | BR-C31 (2) | BR-C1, which carries the same facts already |
| screen's 2,600 goes from WIP to as-built | BR-C33 | F-20261122-wr4v §6 (outside the three agents) |
| three cycles carry revision 1 | lost from fhqm §43 | BR-C27 or a sibling |
| revise checked against revision 2; digger's appended as revision 3 | lost from dr0m §5 (2) | the missing rule in p4xb 3i |

So the examples were not useless. About a sixth were filed under the timing sentence only because that sentence was the requirement they were written beneath, and their facts belong to a rule about counting or standing. That part of the hypothesis holds: **the timing is their When, not their subject.**

The reverse loss also happened. Agent A's note 5 lists four examples dropped because the requirement became a step. Three of the four (fhqm §43, dr0m §5 twice) are in the table above: they were never about order, and a rule should have caught them.

## 6. Cases I cannot decide

Each needs the record keeper's choice. One example each, from Stone.

### 1. Is the order of writing to the journal a step order, or a rule about what the journal holds if the process dies?

Affects fhqm §40, fhqm §43, 9fqg §7, f3aw §6.

The one where the process dies between the entry and the refusal
watcher is in consultation 1 under (watcher 2). It has one refused revise journalled.
1. watcher's workcell produces a second revise on 22 November at 22:40.
2. Stone refuses it and appends its refused-revise entry.
3. The process dies before the refusal reaches watcher.
4. Ola releases the job again on 23 November at 08:00.
5. Stone reworks watcher's workcell with that refusal (dr0m §4, p4xb 3h).

- As **step order**: consult 3a2a says "appends, then the refusal reaches the planner". Step 5 is covered by p4xb 3h. No rule, no example. The reader must infer that 3h is possible only because of the order.
- As **rule**: "A refused revise must be journalled before it reaches its planner", with this example. The order then has a stated reason, and p4xb 3h cites it.

The choice: does Stone state what survives a death between two steps as rules, or leave it to step order plus the recovery extensions?

### 2. Are the occasions on which a running total is published four steps, or one rule?

Affects BR-C6 (at a release), BR-C31 (at a checkpoint), BR-C33 (at a result entry), and the last clause of fhqm §44 (as a revise is counted).

The one where screen reports after its last cycle
screen stands within screen-work within triage. At its last checkpoint its running total carries tokens 2,600 and tokens-wip 2,600.
1. screen reports a success, and its result entry is journalled.
2. A subscriber receives screen's running total again, carrying tokens-as-built 2,600 and tokens-wip 0.

- As **four steps**: each use case step that changes a total says "and publishes the running totals". This is what Stone's requirements say, one occasion at a time.
- As **one rule**: "A running total must be published whenever what it carries changes." The four occasions follow from it, and the example above becomes an example of WIP becoming as-built. Stone does not state this sentence anywhere I read; it would be a new requirement, and a fifth occasion would follow from it without being written.

The choice: is the list of occasions closed (four steps), or is it the consequence of a rule nobody has written?

### 3. Where does a duration or a capacity go?

Affects BR-C20 (five seconds), 71tc §14 (2 seconds, now step text in 4cwz 6), BR-C34 (1024 events; C's own leftover says it reads as an architectural decision).

The one where fetch-pdf ignores the break
Ola interrupts the release at 22:40 while fetch-pdf fetches 10.1/b.
1. Stone breaks the fetch-pdf call.
2. fetch-pdf is still running at 22:40:05.
3. Stone ends it where it stands; the place it held in its pool is not given back.

Cockburn lists "performance targets" beside business rules as a chapter of their own, and the hub-and-spoke figure has a Performance spoke. The brief has no such kind, so the three agents put one figure in a BR, one in a step, and one in a BR flagged as leftover.

The choice: keep durations and capacities as BRs (then 71tc §14 becomes one too), or add a record kind for them.

### 4. Is "where it is written" against "at each release" a rule, or a column of the type?

Affects BR-B1 and the 23 requirements it covers; B's note says fourteen of them "differ only by which form is refused and when".

The one where two addresses reach nothing
A production plan for triage addresses the resident planner watcher. It writes an interlock addressed to triage.nowhere and another addressed to watcher.watching.watch-wrk.
1. The production plan's module is compiled. Stone refuses it for triage.nowhere.
2. With that corrected, a job is released from it. Stone refuses the release for watcher.watching.watch-wrk.

- As a **rule** (BR-B1 as it stands): one sentence about occasions, with examples.
- As a **column**: each entry in a DD's `violations` says when it is found: where written, at release, or both. BR-B1 goes, and what remains is one short rule for the reason behind the split (a planner's workcell is the facility's, so an address into it cannot be read where the production plan is written).

The choice: is the occasion of a refusal a property of each violation, or one rule over all of them? B's first two questions under BR-B1 (which refusals name no occasion; whether the split by planner is the whole of it) have to be answered either way.

## 7. What I would change in the brief, if the trial is run again

1. A requirement of the form "When X, Stone shall Y" is taken apart before it is homed: the occasion to a trigger or step, the reach to a definitional rule, the bound to a rule.
2. A use case step may cite a rule for its occasion ("Stone checks each interlock that is due (BR-…)"), and the rule then never names the step.
3. An example is filed under the rule its Then is about. If its Then only repeats its When, it is dropped.
4. `where` gains "minimal guarantee" (B used it; C needed it).
5. No example is built to fill an empty slot. Five of the ten redundant examples came from that.
