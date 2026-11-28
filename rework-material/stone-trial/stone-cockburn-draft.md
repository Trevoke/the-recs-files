# Stone's user workflows measured against Cockburn: the drafting agent's report

(A read-only trial: nothing in Stone was edited. Saved by the main session from the drafting subagent's report. Requirement quotes show each org link as its description in <angle brackets>; every other word was given as exact.)

Standard: /home/stag/src/workbench/recs-files-relatedb/docs/knowledge-base/cockburn-use-cases.org. All 16 Accepted workflows in /home/stag/src/projects/stone/docs/user-workflows/ were read in full; there are no Proposed ones.

## 1. Diagnosis

### Faults common to every workflow
- **No design scope anywhere.** No workflow carries `:SCOPE:`. Cockburn: "The use of symbols are completely optional. Labeling the scope and level are not."
  - The features use two subjects for "shall": "Stone shall …" and "the plan language shall …" (compare F-20261121-rkmg §9, §12 with its other sections).
  - That is two systems under discussion, and no use case says which one it is written against.
- **Half fully dressed.** The header of /home/stag/src/projects/stone/docs/user-workflows.org says "Cockburn form, casual". The records nonetheless use numbered steps, keyed extensions, Stakeholders & Interests and a Precondition.
  - No record has a Trigger, a Minimal Guarantee, a Success Guarantee or a Technology and Data Variations List.
  - Stone's AGENTS.md says "What a user gets when it succeeds | That user workflow's success guarantee", so the field the method relies on is missing everywhere.
- **Primary actors are not UL terms.** Planner, Operator and Reviewer are defined only in the projection's preamble. Guardian has a UL record.
- **The hub copies its spokes.** Steps restate feature text instead of naming the need. Worst cases:
  - UW-20261120-6s4z step 5 (about 190 words of rework mechanics)
  - UW-20261116-4cwz extension 4d
  - UW-20261116-gwmt extensions 3e and 3h
  - UW-20261120-m8c4 extension 3i
- **Design time and run time share one scenario.** Several workflows run planner-writes, then operator-declares, then Stone-runs: three sittings, two primary actors and two systems.

### Per workflow
| Workflow | :LEVEL: / :SCOPE: | Level by Cockburn's tests |
|---|---|---|
| UW-20261029-r6qk Oversee a facility | summary / none | Summary. Correct. |
| UW-20261116-4cwz Get a long job done without watching it | user goal / none | Summary (kite). Hours long, overnight; fails the single-sitting test. |
| UW-20261120-m8c4 Decompose a problem into a process plan | user goal / none | User goal, doubtful ("The activity users spend the most time on"). Duration NOT IN RECORDS. |
| UW-20260816-dskc See the job in your own terms | user goal / none | Not one use case. `:ACTOR: Planner, then Operator` breaks the one-primary-actor rule. |
| UW-20261116-gwmt Catch a job that is going wrong, while it is going wrong | user goal / none | Operator acts only in step 1 (a subfunction of the production plan); steps 2–4 are run time. |
| UW-20261116-xpe2 Decide how tightly to hold the job | subfunction / none | Steps 1–2 subfunction; steps 3–5 run time. |
| UW-20261116-t9bp Give a machine equipment | subfunction / none | Steps 1–2 subfunction; step 3 run time; 1a is the Operator's act. |
| UW-20261120-6s4z Make a workstation check its own work | subfunction / none | Three use cases: Planner (1–2), Operator (3–4), Stone at run time (5–6). |
| UW-20261029-848g Raise a limit on a running job | subfunction / none | Two steps. The step actor is the Guardian. A Guardian user goal, or a clam to merge into Oversee a facility 3a. |
| UW-20261108-whfd Steer a machine while its job runs | user goal / none | Correct; primary actor should be Guardian. |
| UW-20260816-es68 Resume a job under a plan you have since edited | user goal / none | Correct. |
| UW-20261125-7va0 See what a revision would do before releasing it | user goal / none | Correct. |
| UW-20261116-p4xb Recover a job whose process died partway | user goal / none | Correct. |
| UW-20261116-v8a9 Fix what stopped a job | user goal / none | Correct. |
| UW-20260816-f959 Run the same plan somewhere else | user goal / none | Correct. |
| UW-20260816-x5as Make the next job better than this one | user goal / none | Correct; step 2 names Decompose as a sub use case. |

### Mixed levels and missing sub-use-case names
- **m8c4:**
  - Step 2 fuses three subfunctions.
  - Step 3 lists six combinators.
  - Step 5 belongs to defining an LLM machine (F-20261117-zd34).
  - Equipment is never named.
- **6s4z:**
  - Steps 3–4 (fallback, max rework) are the Operator's, in the production plan.
  - Step 6 refers to "(5c)", the wrong step.
- **v8a9 step 4** should name Decompose, Give a machine equipment and the production-plan use case.
- **4cwz step 4** "Stone walks the plan" hides the whole correction ladder, which arrives only as extensions 4a–4d.
- **es68 step 4 and p4xb step 4** jump into another use case's step 3.
- **r6qk steps 1 and 3** achieve no goal.

### Extensions that are variations or no extension at all
- **Variations:**
  - 6s4z 1a, 2a, 3b, 4a
  - m8c4 1b, 2a, 2c, 3f, 3g, 3h
  - 4cwz 1a, 1c
  - f959 1a, 1c
  - xpe2 1c, 1d, 1f, 1g
  - gwmt 1a, 1c, 1i, 1j
- **Commentary with no handling:** xpe2 2b, dskc 2a, x5as 1a.
- **The next use case:** xpe2 5a.
- **A precondition that a step then handles:** gwmt's precondition says "plus interlocks addressed to the resident planner", and its step 1 is where they are addressed.

### Features holding scenario
Stone's AGENTS.md says "No sequence" in features. These carry one anyway:
- F-20261120-k6j5 §4 ("run the diagnosis … and then start a rework")
- F-20261120-gndj §1 ("before any further attempt begins")
- F-20261124-fhqm §10, §24, §40 ("in the order they fell due", "five stages, in this order", "before the refusal reaches the planner")

k6j5 §1–§5, gndj §1 and F-20261123-7htv §2 together are the main success scenario of a run-time "rework a rejected attempt" use case that no workflow holds.

## 2. Proposed hierarchy (+ summary, ! user goal, - subfunction; CANDIDATE = word Stone does not own)

**Summary**
- Get a long job done without watching it + (Operator): 4cwz, relabelled. Its steps:
  - name Decompose, Write a production plan ! and Release a job -;
  - then "Stone walks the plan", which names the run-time subfunctions;
  - then the journal is handed back.

  Its extensions name v8a9, p4xb and es68.
- Oversee a facility + (Operator): r6qk.

"A resident planner manages a job to success" can't stand at system scope. UL defines a resident planner as "A workcell declared in the facility that may revise the workcell it is addressed to", which puts it inside the system, and a primary actor must be outside it. It is a rung of step 4. It could be an actor in a white-box use case at subsystem scope, which is design.

**User goal**
- Decompose a problem into a process plan ! (Planner). Its steps name:
  - Define a machine -
  - Give a machine equipment -
  - Define a workstation that checks its own work -
  - Define a workcell -
  - Write a workcell's routing with combinators -
- Write a production plan for a process plan ! (Operator; CANDIDATE). Its steps name:
  - Declare a facility's resources -
  - Allocate a facility's resources to the plan's capabilities -
  - Name an allocation's fallback -
  - Declare a workcell's max rework -
  - Bound a workcell with an interlock - ("Bound" is CANDIDATE)
  - Address a resident planner to a workcell -
  - Subscribe to what a job publishes -
- Stay as they are: f959, p4xb, es68, 7va0, v8a9, x5as. whfd stays, with Guardian as its actor. 848g becomes a Guardian user goal, or a clam.

"A user defines a plan that survives multiple releases" is a property of the plan, not a goal. It is the vision's "Portable", and it belongs in Decompose's stakeholders and success guarantee. Sharing a workcell across plans or people is NOT IN RECORDS ("share" is CANDIDATE), and the vision rules out "No agent marketplace, no prompt library".

**Subfunction**
- **Design time:**
  - Define a machine - (kkfq, zd34, yamt, kmgr, gt18)
  - Have a machine publish what it knows -
  - Give a machine equipment -
  - Define a workcell - (wm7m, sy7y)
  - Define a workstation that checks its own work -, which names Define an inspector - (97rs, dmxq)
  - Write a workcell's routing with combinators -
  - Define a resident planner - (fhqm §1–§3, §58, §64, §65, §69)
- **Production plan:** the seven above.
- **Run time, under 4cwz step 4:**
  - Rework a workcell whose task failed - (7htv)
  - Rework a rejected attempt - (k6j5, gndj)
  - Start a workcell again under its allocation's fallback - (r72t)
  - Consult a resident planner -
  - Check a resident planner's revise -
  - Hold the job at a breach - (b7cc)

  Open: sub use cases, or business-rule spokes off step 4?

## 3. Vertical slice, fully dressed

### Get a long job done without watching it +
- **Context:** "Two hundred papers to screen and extract from, running overnight, on a fixed budget."
- **Scope:** Stone (system, black-box). **Level:** Summary (kite). **Primary actor:** Operator.
- **Stakeholders & interests:**
  - Operator: to know which LLM client and pool served each call; to have a job missing a secret refused at release; to hand a job's directory to somebody without handing them a credential; to have an interrupted release end within seconds; to write resources once, in the facility.
  - Reviewer (from x5as): to read what each job did beside what its plan told it to do.
- **Precondition:** NOT IN RECORDS.
- **Minimal guarantee:** NOT IN RECORDS as a field. The nearest are "The release ends with the job held, and nothing is lost" (xpe2 step 5) and the vision's "The hold lost nothing because the journal is the source of truth".
- **Success guarantee:** NOT IN RECORDS as a field. The nearest are 4cwz step 5 and UL Job state "*complete* when its plan has nothing left to run".
- **Trigger:** NOT IN RECORDS.

**Main success scenario**
1. Planner decomposes the problem into a process plan (Decompose a problem into a process plan !).
2. Operator writes a facility and a production plan for the process plan (Write a production plan for a process plan !).
3. Operator releases a job from the production plan and stops watching (Release a job -).
4. Stone walks the plan, unrolling it into the as-built and appending to the journal. It corrects work cheapest first: Rework a rejected attempt -, Rework a workcell whose task failed -, Start a workcell again under its allocation's fallback -, Consult a resident planner -.
5. The release ends and hands back the job's journal, which holds what the plan's leaves produced and what they cost.

**Extensions**
- 2a. A credential written into the facility, or a resource named twice: refused where written and again at release; the Operator corrects it.
- 3a. Operator interrupts the release: the release ends with the job still running.
- 4a. A call fails without an answer: Stone tries the next LLM client allocated to that capability; rejoin at 4.
- 4b. An interlock breaches: Hold the job at a breach -, then Fix what stopped a job ! or Recover a job whose process died partway !.
- 4c. A workcell fails with its max rework and fallback spent, and nothing encloses it to rework it: the job fails; then Fix what stopped a job !.
- 4d. A machine raises: the job fails by the fault; then Fix what stopped a job !.
- 4e. The process dies: Recover a job whose process died partway !.

**Technology and Data Variations**
- 2: with or without a resident planner; an allocation addressed to the whole plan or to one workcell; the sample console's subscriber or the Operator's own.
- 2: a local model for development, a hosted one for production.

### Decompose a problem into a process plan !
- **Scope:** Stone (system, black-box). **Level:** User goal (duration doubtful). **Primary actor:** Planner.
- **Context of use:** "A goal that is too large for one machine" (moved from the current precondition).
- **Stakeholders & interests:**
  - Planner: what they write is the order that runs; to place one definition at several places; a machine that tries again knowing what its workcell reported the last time; when a plan is refused, to be told what was expected, what arrived and where to look.
  - Operator: a plan that names no model.
- **Minimal guarantee:** NOT IN RECORDS as a field; the nearest is a refusal before anything runs (3d).
- **Success guarantee:** "it is authored, ready for release" (step 6), and it names no model (5a).
- **Trigger:** NOT IN RECORDS.

**Main success scenario**
1. Planner decides what the pieces of work are, and what each must assert on finishing.
2. Planner defines a machine for each piece of work (Define a machine -).
3. Planner gives equipment to each machine that acts on the world (Give a machine equipment -).
4. Planner defines a workstation that checks its own work wherever the work should check itself (Define a workstation that checks its own work -).
5. Planner defines a workcell for anything that should be accountable on its own (Define a workcell -).
6. Planner writes each workcell's routing with the combinators (Write a workcell's routing with combinators -).
7. Planner names the process plan, gives it a goal and writes its body (F-20261121-7ep3 §1, §2, §3).
8. Stone validates the process plan when its module compiles.

**Extensions**
- 1a. The decomposition is uncertain: a workcell with its goal and no operations (wm7m §10), then rejoin at 5.
- 2a. Planner names a model: refused (MSG-20261025-jb23).
- 2b. An LLM machine's capability is left out: refused when the module compiles.
- 6a. Planner routes into a workcell's middle: refused (MSG-20261027-zchg).
- 8a. A name is not on every route to its reader: a compile error before anything runs; the Planner corrects it and returns to 6.

**Variations**
- 2: a deterministic, LLM or structured LLM machine.
- 6: sequence, fan-out, fan-in, map, reduce, loop, match-on, filter.

### Define a workstation that checks its own work -
- **Scope:** Stone's plan language (a subsystem, if the keeper accepts the plan language as one). **Level:** Subfunction. **Primary actor:** Planner.
- **Stakeholders & interests:** Planner: a machine that tries again knowing what its workcell reported last time; a refused plan explained in the Planner's own words.
- **Minimal guarantee:** a wrongly written workstation is refused where it is written, before any job is released (rkmg §3, §5).
- **Success guarantee:** Stone defines a workstation with its roles filled and its goal (rkmg §1, §2).
- **Trigger:** "A piece of work should check its own result" (m8c4 extension 2b).

**Main success scenario**
1. Planner names the machine or workcell that does the work as the workstation's primary.
2. Planner names an inspector as its inspection: deterministic, LLM, or a workcell producing an accept or a reject (Define an inspector -).
3. Planner optionally names a diagnosis.
4. Planner gives the workstation its goal.
5. Planner has the machines in its roles read the attempt: the primary reads the workstation by its word; the inspector and the diagnosis read the primary.
6. Stone validates the workstation where it is written and defines it.

**Extensions**
- 1a. The primary is a workcell with no result and more than one workcell exit: refused (rkmg §5).
- 1b. A role names something no form above it defines: refused (rkmg §6). Also at steps 2 and 3.
- 1c. The primary or diagnosis is not a machine or a workcell: refused (rkmg §7).
- 2a. The inspection is not an inspector: refused (97rs §6).
- 2b. The inspection's workcell reports other than an accept or a reject: refused (97rs §11).
- 2c. A role is the same as another role: refused (rkmg §10).
- 3a. A diagnosis is written without an inspection: refused (rkmg §12).
- 4a. No goal: refused (rkmg §3).
- 6a. No primary: refused (rkmg §4).
- 6b. A keyword the workstation does not take, #:result included: refused (rkmg §9; wm7m §6).
- 6c. A keyword written twice: refused (F-20261121-y4pq §2).

**Variations**
- 1–3: each role named, or written in place; a machine, or a workcell reporting one result.
- 2: a deterministic inspector, an LLM inspector, or a workcell.
- 3: a machine or a workstation.

### Spokes per step (requirement quotes as given)

**Step 1, and steps 2–3 for their roles.** rkmg §1:
```
1. Where ~define-workstation~ is written, Stone shall define a workstation
   whose primary role is filled by the machine or workcell ~#:primary~ names
   or writes in place, its inspection role by the machine or workcell an
   optional ~#:inspection~ names or writes in place, and its diagnosis role by
   the machine or workcell an optional ~#:diagnosis~ names or writes in place,
   each role run as a task of its own within the workstation's task
   (<UL-20260816-p7yj: Workstation>, <UL-20261101-bsj4: Task>, <UL-20261013-3brv: Attempt>).
   - The one where ~screening~ fills its primary role with the machine
     ~screen~, its inspection role with the machine ~screen-check~, and its
     diagnosis role with the workstation ~screen-diagnose~:
     (define-workstation screening
       #:primary    screen
       #:inspection screen-check
       #:diagnosis  screen-diagnose
       #:goal       "every paper judged include or exclude, with a reason")
```

**Extensions 1a–1c.** rkmg §5, §6, §7:
```
5. If a workstation's ~#:primary~, ~#:inspection~ or ~#:diagnosis~ names a
   workcell that declares no result and has more than one workcell exit, then
   Stone shall refuse the workstation where it is written, whether or not a
   plan places it, with
   <MSG-20261025-8aj2: A slot naming something of the wrong kind>.
   - The one where ~investigation~ is ~(fan-out screen-work extract-work)~
     and declares no result, and
     ~(define-workstation w #:primary investigation #:goal "the work done")~
     is refused though no plan places ~w~.
6. If a workstation's ~#:primary~, ~#:inspection~ or ~#:diagnosis~ names a
   machine or a workcell that no form above it defines, then Stone shall
   refuse the workstation with
   <MSG-20261025-vmn4: A name with no definition above it>.
7. If a workstation's ~#:primary~ or ~#:diagnosis~ names other than a
   machine or a workcell, then Stone shall refuse the workstation where it is
   written with
   <MSG-20261025-8aj2: A slot naming something of the wrong kind>.
```

**Step 2.** 97rs §5, §6 (§11 refuses an inspection workcell whose declared result is not an accept or reject object):
```
5. Stone shall take a workstation's ~#:inspection~ to name an inspector, or
   a workcell reporting one result whose part is an accept or a reject.
6. If a workstation's ~#:inspection~ names a machine that is not an
   inspector, or a workstation whose primary is one, then Stone shall refuse
   the workstation with
   <MSG-20261025-8aj2: A slot naming something of the wrong kind>.
   - The one where ~checked-extraction~'s ~#:inspection~ names the machine
     ~extract~, and ~checked-extraction~ is refused where it is written,
     before any job is released.
```

**Extension 2c.** rkmg §10:
```
10. If a workstation's ~#:inspection~ or ~#:diagnosis~ names the machine or
    workcell another of its roles names, then Stone shall refuse the
    workstation where it is written with
    <MSG-20261109-7mg5: A workstation filling two roles with one workcell>.
```

**Step 3 and extension 3a.** rkmg §12:
```
12. If ~define-workstation~ is written with ~#:diagnosis~ and without
    ~#:inspection~, then the plan language shall refuse the workstation where
    it is written with
    <MSG-20261120-03g6: A diagnosis written without an inspection>.
```

**Step 4 and extension 4a.** rkmg §2, §3:
```
2. Stone shall take the text of ~define-workstation~'s ~#:goal~ as the
   workstation's goal.
3. If ~define-workstation~ is written without ~#:goal~, then Stone shall
   refuse the workstation where it is written with
   <MSG-20260912-1fj4: A required keyword missing>.
   - The one where ~(define-workstation screen-work #:primary screen)~ is
     refused before anything runs.
```

**Step 5.** F-20261121-51ky §17 (also kkfq §1 "Stone shall take a machine's ~#:reads~ as the names the machine reads"):
```
17. Where a location is written within a workstation's inspection role, the
    plan language shall take the instance in the primary role as placed
    upstream of it, and within the diagnosis role the instances in the primary
    and the inspection roles
    (<UL-20261022-j86k: Primary>, <UL-20261016-memw: Inspector>, <UL-20260816-cd38: Diagnosis>).
    - The one where ~explain~, in ~drafting~'s diagnosis role, reads ~draft~
      and ~tone-ok~, and is given the attempt's draft and its verdict.
```

**Extensions 6a–6c.** rkmg §4, §9 (wm7m §6 refuses #:result with the same message; y4pq §2 refuses a keyword written twice with MSG-20261113-fjaj):
```
4. If ~define-workstation~ is written without ~#:primary~, then Stone shall
   refuse the workstation where it is written with
   <MSG-20260912-1fj4: A required keyword missing>.
9. If ~define-workstation~ is written with any other keyword, then the plan
   language shall refuse it with
   <MSG-20261117-5tef: A keyword written on a kind that does not take it>.
```

**Requirements that fit no step**
- rkmg §8 belongs to the caller (Decompose step 6 or 8).
- rkmg §11 belongs to Define a workcell -.
- These are run-time spokes of Rework a rejected attempt -, under 4cwz step 4:
  - rkmg §13
  - 97rs §2–§4, §7
  - k6j5 §1–§8
  - gndj §1–§2
  - 7htv §2, §4, §5
- F-20261124-gevc §1–§3 belong to Declare a workcell's max rework -.

**Steps with no requirement**
- The trigger and the success guarantee: NOT IN RECORDS.
- Step 5 has no requirement that the primary must read the workstation's word. 6s4z 5e only describes the consequence, so it is a stakeholder interest with no requirement behind it.

## 4. What changes
- **Relabelled:**
  - 4cwz becomes a summary.
  - whfd and 848g get Guardian as their primary actor.
  - Every workflow gets a scope.
- **Split:**
  - 6s4z becomes three use cases.
  - dskc becomes two.
  - gwmt: step 1 becomes Address a resident planner -, steps 2–4 become Consult a resident planner -.
  - xpe2: steps 1–2 become Bound a workcell with an interlock -, steps 3–5 become Hold the job at a breach -.
  - t9bp: step 3 and 1a move out.
- **Re-cut:** m8c4 gets 8 steps naming 5 subfunctions.
- **New:** Write a production plan for a process plan ! (CANDIDATE).
- **Possible merge:** 848g into r6qk.
- **Moved:** about 25 extensions go to Variations lists.
- **Scattering features:**
  - rkmg: §1–§7, §9, §10, §12 to Define a workstation -; §8 to the caller; §11 to Define a workcell -; §13 to run time.
  - gevc: §1–§3, §8–§10 to max rework; §4, §5 a rule spoke; §11–§13 to p4xb; §6, §7 to Address a resident planner.
  - 51ky (28 requirements) is a shared spoke cited by six workflows, mixing compile time (§23–§27) and run time (§6–§10).
- **Biggest features:**
  1. fhqm (70 requirements) splits into:
     - Define a resident planner (§1–§3, §58, §64, §65, §69)
     - Address one (§4, §5, §49, §51, §53, §55–§57, §59–§62)
     - Consult one (§6–§11, §23, §42, §43, §47, §48)
     - a read data spoke (§12–§16)
     - an answer-format spoke (§17–§21, §68)
     - Check a revise (§24–§41, §63, §66, §67, §70)
     - counting toward interlocks and the max revise (§44–§46, §50, §52, §54)

     Four pairs state one rule at two detection points: §53/§62, §55/§59, §56/§60, §57/§61.
  2. rh36 (28): an I/O-format spoke, plus refusals keyed as 7va0 step 1 extensions.
  3. 51ky (28): the compile-time/run-time split.
  4. 0y3v (28): Give equipment (design time) and run-time command handling.
  5. fsw5 (27): a data-format spoke cited from success guarantees.

## Open questions
- Does Decompose pass one person, one sitting?
- Run-time correction: sub use cases, or spokes of "Stone walks the plan"?
- Is the plan language a subsystem scope?
- UL records for Planner, Operator and Reviewer.
- Candidates: Write a production plan for a process plan, Bound, share.
