# Second-order effects inside a set of records: a walk over the Stone trial corpus

Material: the reshaped Stone graph (`relatedb-proto/db/use-cases.rl`, read-only), the reshape outputs
(`reshape/`), the Lean types (`lean/StoneDD/`), Stone's own records and code (`/home/stag/src/projects/stone/`).
Query script: `second-order-walk/q.py`; full record list with fan-in: `second-order-walk/records.txt`.

Kinds under test:
1. Records nobody touched change meaning.
2. The structure shifts.
3. The next change gets harder or easier, so writers change how they write.
4. Vocabulary is pulled in.
5. The realization falls out of step.
6. Work in flight is disturbed.

NEW kinds proposed (see the end):
- **N1 Copies fall out of step.**
- **N2 Reasons lose their premise.**

Each case gives the records by title, the hypothetical change, the first-order effects in one line, and
the second-order chains. Anything that flows straight from the change was dropped, or is noted as
first-order.

## Facts established in the corpus, used below

- **F1.** *Get a long job done without watching it* has 6 steps in the reshape and 5 in Stone's record.
  Stone's code cites the Stone keys:
  - `§Main success scenario 5` 16 times. That is the release ending; the reshape's step 5 is the walk, and the release ending is step 6.
  - `§Extensions 4c` 67 times. That is a machine raising; the reshape keys it 5g.
  - `§Extensions 2a` 21 times. That is a subscriber that cannot be built; the reshape keys it 2b, and its 2a is "the release does not validate".

  Each of these resolves if read against the reshaped use case, but to other content.
- **F2.** *Recover a job whose process died partway* 3b cites "(Get a long job done without watching it 4c)". The reshaped hub has no 4c. This citation was carried from Stone's numbering and dangles today.
- **F3.** Ranges stand in records as closed lists:
  - *Recover a job…* 1b reads "as at Get a long job done without watching it 2a (… 2c to 2r)", and the hub's 2a says "each one of 2c to 2r";
  - *Get a long job done* has an extension keyed "4–5a";
  - *Write a production plan for a process plan* has a variation keyed "4–6".
- **F4.** Step 5 of *Get a long job done* is one step with six clauses citing 25 records. The other five steps cite between 0 and 10.
- **F5.** *A running total is published at a checkpoint, at a result entry, at release and as a revise is counted, and on no other occasion* (BR-301):
  - It was built from the superseded Stone feature *The built-in events are always there and cannot be forged* (F-20261124-71tc §5, §6, §17, §18). Its successor F-20261126-c9dr adds §19: "Stone shall publish stone-running-total **only** for a machine or a workcell the active revision places".
  - It carries BR-C32's question "Is a machine's total published here?", while its own clause (1) now says "for the machine and every workcell enclosing it up to the planner". Its watch-machine example lists only watcher and watching.
- **F6.** Records restate what they cite:
  - *Interrupt a release* steps 4 and 4a say "five seconds" beside PERF-1.
  - *A job held by a breach* (UI-ejqh) quotes a full reading with twelve keys from the running-total shape (IO-206) and cites no IO record.
  - BR-111 is restated in the variations of *Declare a workcell's max rework* and *Write a production plan…*.
  - The Lean `maxReworkOf` in DD-105 encodes BR-111.
- **F7.** The Lean comments cite the pre-renumbering identifiers (`DD-B5`, `BR-B11`, `BR-B12`), and the graph names those records DD-105 and BR-111. The D overlay notes that IO-C6's "Published:" line still names BR-C6 and BR-C31 to BR-C33.
- **F8.** The graph has no UL and no ADR nodes. Terms are a property of each record. Stone's ADR *Every workcell and every machine publishes its own running total…* (ndg4) is cited from c9dr §5, and BR-301 cites no ADR.
- **F9.** *A revision a release makes counts toward no revisions* (BR-26) has fan-in 0. It is the one rule no use case reaches.
- **F10.** Use cases cite one another by title in prose ("as at Get a long job done without watching it 2a"). Stone's code carries the title after every identifier: 938 UW citations and 3,002 MSG citations.

---

## Use cases

### C1. Use case · steps · insert (supersede)

**Records.** *Get a long job done without watching it*; *Recover a job whose process died partway*; *Consult a resident planner*; *Interrupt a release*.

**Change.** Insert a new step 4, "Stone checks the interlocks due at release (Check the interlocks due)", between step 3 (the release entry is appended) and "Operator stops watching". BR-303 already makes interlocks due at release.

**First-order.**
- A successor record.
- Steps 4–6 become 5–7, and 5a–5h become 6a–6h.
- The in-record "rejoin at 5" lines are updated.

**Second-order.**
- a. *Consult a resident planner* 3a3 says "rejoin at 5". Consult has a step 5 of its own, and its caller's step 5 is now "Operator stops watching". The untouched line could be read as sending the job back to before the walk. [1]
- b. The extension keyed "4–5a" (an interrupt during the walk) would be renumbered to "5–6a", which leaves the new step 4 out. Kept as "4–5a", it takes the new step in.
  - Either way, whether an interrupt during the release-time interlock check goes to *Interrupt a release* is decided by how a key was renumbered, not by anyone. [1]
- c. *Recover a job…* step 2 already checks the interlocks due, and its step 4 "continues as Get a long job done without watching it".
  - Its silence on where it rejoins now takes in the new step, so a resumed job checks the interlocks twice at one release.
  - No record says whether a second breach entry is journalled. *Hold the job at a breach* 1a ("already breached in this release") happens to absorb it. [1]
- d. Code cites hub keys 83 times (F1), and the reshape has already moved them once. A second shift moves them again.
  - A sweep that repoints by key, not by content, lands every one of them on a neighbour.
  - The tests stay green, because a comment is not asserted. [5]
- e. Every insertion re-keys every later extension and every key citation, so writers will stop inserting steps. They fold new behaviour into an existing composite step or add an extension. F4, step 5's 25 citations, is what that looks like already. [3]

### C2. Use case · steps · remove (supersede)

**Records.** *Get a long job done without watching it*; *Take a problem to a complete job*; *Interrupt a release*.

**Change.** Remove step 4, "Operator stops watching". It cites nothing and carries no system response.

**First-order.**
- Steps 5 and 6 become 4 and 5.
- 5a–5h become 4a–4h.
- "4–5a" becomes "4a".

**Second-order.**
- a. The new keys 4a–4d are the very keys Stone's record used for other extensions: 4c was "a machine raises", and is now the fallback. Code citing `§Extensions 4c` 67 times would resolve, after a key-based sweep, to the fallback. [1][5]
- b. *Take a problem to a complete job* 4a, "Operator stays at a console: Oversee a facility", was an alternative to leaving, which no step of the sub use case now shows.
  - The summary's extension now describes the main path, and no record says what "without watching" excludes. [1]
- c. The interrupt extension was anchored to the span that began when the Operator left. Without that step, an interrupt before the walk starts (during validation, steps 2–3) belongs to no key. [2]

### C3. Use case · extensions · add (supersede)

**Records.** *Get a long job done without watching it*; *Recover a job whose process died partway*; *Resume a job under a plan you have since edited*; *Run the same plan somewhere else*.

**Change.** Add 2s: "A secret an LLM client's #:auth names is unset where the release runs: Stone refuses the release".

**First-order.**
- A successor record.
- The hub's 2a range is updated in the same record.
- A new UI record is needed.

**Second-order.**
- a. *Recover a job…* 1b collects "every failure found" as "2c to 2r" (F3), and three other use cases defer the same way (the D summary names p4xb 1b, es68 2b, f959 1b). Untouched, they now leave 2s out: on resume the failure is not among "every failure found". [1]
- b. To keep the ranges whole, the next writer appends refusals at the end of the run rather than next to their subject. 2s belongs beside 2e, the other secret refusal. Extension order stops grouping by subject, and ranges stop meaning a subject. [3]

### C4. Use case · extensions · retire (supersede)

**Records.** *Get a long job done without watching it*; *Start a workcell again under its allocation's fallback*; *Name an allocation's fallback*; *Rework a workcell*; DD-104 (an allocation); *A workcell goes under its allocation's fallback at most once, and only after its max rework is spent* (BR-128).

**Change.** Remove 5c, "A workcell fails with its max rework spent, and its allocation names a fallback…".

**First-order.**
- The hub no longer calls *Start a workcell again under its allocation's fallback*.
- BR-128 loses one citing site.

**Second-order.**
- a. *Name an allocation's fallback* still lets the Operator write a fallback.
  - The type DD-104 still admits it, and Lean `tasksAllowed` still doubles the tasks for it.
  - Refusals 2i and 2j still police it.
  - What the Operator writes now has no effect, and the records refuse a malformed version of something meaningless. [2]
- b. *Rework a workcell* 1b and 1c, untouched, still hand a spent workcell on to its fallback. They now contradict the hub, which reports the failure upward. [1]

### C5. Use case · precondition · supersede

**Records.** *Get a long job done without watching it*; *Write a production plan for a process plan*; *Take a problem to a complete job*; *Recover a job…*; the open question on BR-B1.

**Change.** The precondition "a facility holding a production plan" becomes "… a production plan that validates against it".

**First-order.**
- Extensions 2a–2r handle a condition the precondition now excludes.

**Second-order.**
- a. The release refusals must move to *Write a production plan…* 7a–7n, which the record keeper had decided against.
  - That reopens BR-B1's open reason ("no record states BR-B1's reason").
  - It answers, by side effect, the question whether F-20261125-9fqg §6 makes every refusal a release refusal. [6]
- b. *Take a problem to a complete job* step 3 now has to guarantee a production plan that validates. *Write a production plan…* cannot guarantee that: a planner's address is refused only at release (fhqm §4, §5), so the sub use case's guarantee falls short of the caller's precondition. [1]
- c. *Recover a job…* 1b, *Resume a job…* 2b and *Run the same plan…* 1b defer "as at Get a long job done 2a". Untouched, they now defer to an extension that no longer exists. [2]

### C6. Use case · trigger · supersede

**Records.** *Check the interlocks due*; *An interlock is due at a checkpoint within it, as a planner's revise is journalled, and at release* (BR-303); *Hold the job at a breach*; *Get a long job done without watching it* 5e.

**Change.** The trigger "An interlock is due (BR-303)" becomes the three occasions spelled out.

**First-order.**
- The trigger no longer cites BR-303.

**Second-order.**
- a. The closed list of occasions now exists twice. The next change to BR-303, for example due at a result entry as BR-301 (2) suggests by symmetry, is made in one copy and missed in the other. [N1]
- b. *Hold the job at a breach* and the hub's 5e still define "due" by BR-303, so "due" now has two definitions that agree only by coincidence. [N1]
- c. This reverses the decision that timing leaves the steps for rules (D decision 6), and reopens whether checking the interlocks is a sub use case at all. [6]

### C7. Use case · primary actor · supersede

**Records.** *Fix what stopped a job*; *Get a long job done without watching it* 2a; *Take a problem to a complete job* 4b; *A job held by a breach*; *A machine that raised instead of reporting a result*.

**Change.** The primary actor becomes the Reviewer.

**First-order.**
- Its stakeholders and steps are restated for a Reviewer.

**Second-order.**
- a. *Take a problem to a complete job* 4b, "Fix what stopped a job, then step 4 again", untouched, now hands the job from Operator to Reviewer and back with no step for either handover. [1]
- b. The messages that close the hub (UI-ejqh, UI-7atn) are console text for whoever ran the release. The Reviewer reads the journal, so the messages now address someone other than the one who acts on them. [1]

### C8. Use case · stakeholders and interests · supersede (remove an interest)

**Records.** *Get a long job done without watching it*; *A device call broken by an interruption has five seconds to end* (PERF-1); *Interrupt a release*.

**Change.** Drop the Operator's interest "to have an interrupted release end within seconds, whatever its devices are doing".

**First-order.**
- The hub's stakeholder list shrinks.

**Second-order.**
- a. PERF-1 has no rationale field, and that interest was its only reason. It still reads true, but nothing says why five seconds matters.
  - The next request to relax it (a device that needs eight seconds to stop) finds no one to weigh against. [N2]
- b. *Interrupt a release* is a candidate sub use case with no stakeholders of its own, and has lost the only "why" anywhere above it. [N2]

### C9. Use case · goal or title · clarify

**Records.** *Get a long job done without watching it*, and every use case that names it in prose (F10).

**Change.** The title becomes "Get a long job done unattended".

**First-order.**
- The heading, the projection line and the file name change.
- Every prose mention must be swept, and each mention is a record change.

**Second-order.**
- a. A hub clarification costs edits in at least six use cases and in 938 code comments that carry the title after the identifier. The record keeper will defer clarifying exactly the records read most, so hub titles drift furthest from what they hold. [3]
- b. A stale-title check, keyed on title text, flags hundreds of sites at once, which buries the few citations that are actually stale. [5]

### C10. Use case · variations · add (supersede)

**Records.** *Declare a workcell's max rework*; *A workcell's max rework is the one addressed to it, and 0 where none is* (BR-111); *Write a production plan…* variation 3.

**Change.** Add the variation "Addressed to the process plan's outermost workcell: reaches every instance within the plan", as an allocation does.

**First-order.**
- The new variation contradicts variation 1 and BR-111 ("whatever is addressed to the workcells enclosing it").

**Second-order.**
- a. A variation, which is meant as the same outcome by a different how, has carried a rule change. The disagreement between F-20261113-bj0q §3, §6 and F-20261124-gevc §2, §3 is now settled in a use case, where no business rule records it. [6]
- b. Once that works, the next contested rule is changed by a variation or an extension, because that is cheaper than superseding a rule cited from ten sites. [3]

### C11. Use case · calls · split (dissolve a sub use case into its callers)

**Records.** *Check the interlocks due*; *Get a long job done without watching it* 5e; *Consult a resident planner* 3a2a and 3a3; *Recover a job…* step 2; *Hold the job at a breach*; BR-304, BR-305 and BR-306.

**Change.** *Check the interlocks due* becomes extension conditions in its four callers. This is the D open question.

**First-order.**
- Four callers gain the steps and the extensions 1a and 1b.

**Second-order.**
- a. The breach and the "breach check raises" handling now exist four times.
  - The next change, for example what a raising breach check ends with (UI-1rzz), is made in four places or drifts. [N1]
  - So the next writer prefers to keep any shared handling as a sub use case. [3]
- b. *Get a long job done…* 5e cites "(Check the interlocks due 1a)". It now names a use case that no longer exists. [2]
- c. Step 2, "goes on from the step that made the interlocks due (BR-304, BR-305, BR-306)", was the only place those three bounds were cited together.
  - Each now lands at one caller, and BR-305's open question ("what does the bound hold back after a refused revise?") moves to *Consult a resident planner* 3a2a alone. [2][6]

### C12. Use case · merge

**Records.** *Resume a job under a plan you have since edited* merged into *Recover a job whose process died partway*; *Take a problem to a complete job* 4d; *See what a revision would do before releasing it*.

**Change.** The merge. Resume's step 4 already "continues as Recover a job… from step 3".

**First-order.**
- Resume's extensions (2a–2e) become Recover extensions and collide with Recover's 2a–2d.
- A successor of Recover is written, and Resume is retired.

**Second-order.**
- a. *Take a problem to a complete job* 4d still names the retired use case, and *See what a revision would do…* hands off to it in its last step. [2]
- b. Recover now has two goals (a dead process and an edited plan). The next writer splits it again by its 1a condition, and the merge-and-split churn re-keys the extensions twice. [3]
- c. Code cites `UW-…-p4xb §Extensions 3c` 66 times. The re-keying moves the content of 3c, and the citations resolve to a neighbour. [5]

### C13. Use case · accept

**Records.** *Check the interlocks due* (candidate); *Address an interlock to a workcell*; D's open questions.

**Change.** The record keeper accepts it as a sub use case.

**First-order.**
- Its status becomes Accepted.
- Its callers are fixed.

**Second-order.**
- a. The question "a sub use case, or extension conditions of its callers?" closes.
- b. The neighbouring question, whether the interlock refusals (intlk 2a) should move to *Write a production plan…* 7, gets harder to answer "move": the interlock now has a use case of its own beside them. [6][3]
- c. The code checks interlocks under F-20261123-b7cc citations, and none cite a sub use case. The realization now has an accepted record with no citing site. [5]

### C14. Use case · reject

**Records.** *Interrupt a release* (candidate); *Get a long job done…* "4–5a"; *Give a machine equipment* 3a; PERF-1.

**Change.** The record keeper rejects it.

**First-order.**
- "4–5a" must handle the interrupt inline.

**Second-order.**
- a. *Give a machine equipment* 3a already restates the interrupt with PERF-1, BR-221, BR-222 and UI-s0xa. It becomes the only full statement, so interrupt behaviour lives in a subfunction about equipment. This is first-order, close to the change; it is untagged.
- b. PERF-1's citing sites drop to *Oversee a facility* and *Give a machine equipment*, so the five-second bound is now reached only through equipment. [2]

## Business rules

### C15. BR · merge (the originating situation)

**Records.** BR-C6, BR-C31, BR-C32 and BR-C33 merged into *A running total is published at a checkpoint, at a result entry, at release and as a revise is counted, and on no other occasion* (BR-301). Also affected:
- *Get a long job done…* 5; *Recover a job…* 2 and 3c; *Consult a resident planner* 3a; *Oversee a facility* 3;
- *Every revise a planner's workcell produces counts toward revisions…* (BR-25), BR-305 and BR-306;
- *stone-running-total* (IO-206);
- the ADR *Every workcell and every machine publishes its own running total…*;
- F-20261124-dr0m.

**Change.** The merge into a closed list of four occasions.

**First-order.**
- One rule with 7 examples.
- Eight sites repoint to it.
- IO-C6's "Published:" line still names the old rules (F7). That is the sweep, so it is first-order.

**Second-order.**
- a. "On no other occasion" turns F-20261124-dr0m §11, §12 into excluded occasions. They say a planner's running total turns WIP into scrap, and say nothing about publishing.
  - The D overlay already records the question. [1]
- b. The closure meets a carried example. Under "and for these", the watch-machine example's silence on watch-machine now reads as "no total for the machine", which contradicts clause (1), "for the machine and every workcell enclosing it".
  - BR-C32's carried question is answered by the rule text and contradicted by its own example. [1][6]
- c. BR-301 was built from F-20261124-71tc, and Stone has since accepted F-20261126-c9dr, which adds a second "only" (§19: only for what the active revision places).
  - Two closed lists now bound *for whom*.
  - A proposal built in flight conflicts with a record accepted meanwhile. [6]
- d. The eight citing sites each rested on one occasion and now rest on all four. A change to any one occasion now reaches all eight sites for review. [2]
- e. That makes the next writer's choice uneven. Adding a fifth occasion now means superseding a rule with seven examples cited from eight sites, while writing "and publishes the running totals" in one step changes no rule.
  - The fifth occasion goes into a step, and "on no other occasion" is contradicted without anyone writing a supersession. [3]
- f. "Running total" has no UL term (it is among the ~30 missing). It is now load-bearing in an "only" sentence and must be agreed before the closure means anything exact. [4]
- g. The ADR's trade-off rests on cumulative totals: "a publication nothing receives costs nothing — the next carries everything it would have". That presumes a next publication.
  - Under a closed list, a scrap change after a job's last occasion has none, and the ADR's argument that interlocks are unharmed by a lossy bus loses its premise. [N2]
- h. Stone's code cites b7cc §9 and c9dr §5–§18 section by section. BRs have no sections, so the realization's citations coarsen to the whole rule, and a reader can no longer tell which occasion a code site realizes. [5]

### C16. BR · `Rule:` line · supersede

**Records.** *A workcell's max rework is the one addressed to it, and 0 where none is* (BR-111). Also affected:
- *Two max reworks for one workcell* (UI-28es), via BR-101;
- *Declare a workcell's max rework* variation 1, and *Write a production plan…* variation 4;
- DD-105 (a max rework, with its Lean);
- *Recover a job…* 3d;
- the UL term Max rework.

**Change.** The rule becomes "a workcell's max rework reaches every instance within it". This is the bj0q reading.

**First-order.**
- A successor rule.
- Its ten citing sites are repointed.

**Second-order.**
- a. Because max reworks now reach downward, BR-101 ("two max reworks reach one workcell", 2m and 7m) fires for any nesting. A production plan that validated yesterday (triage 2 around triage.extraction 4) is refused. [1]
- b. The same goes for jobs in flight: *Recover a job…* 1b refuses their resume. A resumed job that passes validation has 3d recount which WIP tasks are past what the max rework allows, and scraps work that was in budget. [1][6]
- c. The two variations restate the old rule word for word, and they stay false after the sweep, because they cite BR-111, which the sweep repointed. [N1]
- d. The Lean `maxReworkOf` (`[] => 0`) in DD-105 encodes the old rule in another record, so the formal type now contradicts the rule. [N1]
- e. "Reach" has no UL term, and the rule now depends on it. [4]
- f. Resolves the bj0q/gevc disagreement recorded in the reshape notes. [6]

### C17. BR · split

**Records.** *A workcell goes under its allocation's fallback at most once, and only after its max rework is spent* (BR-128). Its nine citing sites are:
- *Rework a workcell* 1b and 1c;
- *Name an allocation's fallback* variation 1;
- *Start a workcell again…* 1, 3a and variation 1;
- *Consult a resident planner* 3c;
- *Get a long job done…* 5c.

**Change.** Split into "at most once", "only after its max rework is spent", and "its failure then goes to the workcell enclosing it".

**First-order.**
- Three rules.
- Each citing site must choose among them.

**Second-order.**
- a. BRs have no numbered parts, so splitting is the only way to cite one clause. Writers learn to split for citability rather than for one reason to change, and the rule count grows by citation need. [3]
- b. BR-128's two questions (two allocations with one fallback; several facility allocations for the planner) attach to different halves. Re-homing them is a judgement call, and one is easily dropped. [6]

### C18. BR · examples · add

**Records.** *A consultation falls due wherever the plan is serial within the workcell the planner is addressed to* (BR-1). Its citing sites are BR-2, BR-34 and BR-36, and *Have a resident planner assess a workcell* variation 4.

**Change.** Add "The one where a fan-out of extract and probe ends at its fan-in, and digger's consultation falls due once both have finished".

**First-order.**
- The record changes without a successor, because an example "decides nothing".

**Second-order.**
- a. BR-1 carries the question "Is a fan-out one concurrent region, or does the region end at a fan-in?", and the example answers it.
  - A decision has entered with no proposal, no acceptance and no successor, and BR-2, BR-34, BR-36 and the variation inherit it. [6][1]
- b. Once examples can settle questions without supersession, the cheap route to a decision is an example, and examples drift into rules. [3]

### C19. BR · examples · reword

**Records.** BR-301's watch-machine example; c9dr §6; DD-5 (what a planner's machine may read); IO-7.

**Change.** Reword the example so it lists running totals for watch-machine, watcher and watching.

**First-order.**
- The example now agrees with clause (1).

**Second-order.**
- a. It answers BR-C32's carried question by rewording. [6]
- b. The brief requires examples to quote Stone's facts exactly. The reworded example no longer traces to c9dr §6, and a test written from c9dr's example asserts the old list. [5]

### C20. BR · terms used · supersede

**Records.** BR-128, using a newly agreed term "fallback" (missing today). Also affected:
- *Name an allocation's fallback*; *Start a workcell again under its allocation's fallback*;
- DD-104 ("optional fallback");
- the #:fallback keyword (IO-101 and IO-102);
- 2i and 2j.

**Change.** BR-128's terms adopt the UL term.

**First-order.**
- The term is agreed and swept.

**Second-order.**
- a. A UL term defines without behaviour, so the definition takes what a fallback *is* (LLM clients an allocation names).
  - BR-128's title, which defines a fallback by *when* it is used, then duplicates the term and has to be re-titled.
  - Two use case titles carry the word with the "when" sense. [4]
- b. The #:fallback keyword is surface syntax. By the realization test, a word that a change of realization would retire belongs to an ADR or IO record.
  - The sweep must keep the keyword apart from the term, or IO-101 ends up citing a UL term for its own syntax. [4]

### C21. BR · retire

**Records.** *A revision a release makes counts toward no revisions* (BR-26, fan-in 0). Also affected:
- *Every revise a planner's workcell produces counts toward revisions…* (BR-25);
- *Resume a job…* step 3;
- revisions interlocks (BR-31; *Have a resident planner…* variation 6);
- *Recover a job…* 2a.

**Change.** Retire it. Its first-order prompt is the orphan check.

**First-order.**
- The rule is gone.

**Second-order.**
- a. BR-26 was the exclusion beside BR-25. Without it, BR-25's silence about a release's revision is no longer exclusion but open.
  - *Resume a job…* step 3 appends a revision entry with the release as author. Does it count? [1]
  - This is the reverse of "silence becomes exclusion".
- b. Under one reading, a revising release can breach a revisions interlock at release (BR-303). *Recover a job…* 2a, "Ledger already at limit: the job holds again", now takes in a hold that nobody wrote. [1]
- c. An exclusion has no step that cites it, because nothing happens on it. An orphan check therefore flags every "never" and "none" rule, and record keepers acting on orphan reports retire exclusions systematically. [3]

### C22. BR · reject

**Records.** The proposed rule *An accepted revise's revision is active only once its consultation has ended* (from examples-analysis); example #20 (fhqm §43); *Consult a resident planner* 3a3.

**Change.** The record keeper rejects it.

**First-order.**
- Example #20 stays homeless.

**Second-order.**
- a. The requirement survives only as step order in 3a3, which can carry no example. The one case that pins it down sits in no record, and the next writer of a cycle under a revise has nothing in the records forbidding the new revision. [2]

## Data descriptions

### C23. DD · the Lean · supersede

**Records.** DD-105 (a max rework); *A production plan position holding a value it does not take* (UI-01gq, fan-in 15); BR-128; *Name an allocation's fallback*.

**Change.** A max rework may also be written unbounded (`#t`).

**First-order.**
- The type gains a case.
- The violation "count other than a whole number from 0" changes.

**Second-order.**
- a. UI-01gq is shared by the violations of five types. Its text, tuned to one of them, now misdescribes a refusal of DD-105 or forces a variant. A UI change that is caused by a type change reaches messages for other types. [1]
- b. Under an unbounded max rework, BR-128's "only after its max rework is spent" is never true, so the fallback is unreachable.
  - *Name an allocation's fallback* accepts a fallback that cannot run, and no refusal exists for the combination. [2]

### C24. DD · the description · clarify

**Records.** DD-103 (an address, fan-in 15); the UL term Address; the compile disagreement "two accounts of what an address reaches".

**Change.** Reword the English to pick one account. The Lean is unchanged.

**First-order.**
- The record is edited in place, because it is a clarification.

**Second-order.**
- a. Picking one account changes what fifteen sites mean, under a clarification that needs no proposal. Clarifying is cheaper than superseding, so contested meanings get settled as clarifications. [1][3]
- b. The description copies the UL term's definition ("the word of each workcell enclosing it, outermost first, then its own word"). One of the two now differs from the other. [N1]

### C25. DD · split

**Records.** DD-104 (an allocation, fan-in 29); DD-101 (a facility); *Two allocations for one name at one workcell* (UI-0y1x); *Get a long job done…* 2g–2j; the Lean module.

**Change.** Split DD-104 into an LLM allocation and a device allocation.

**First-order.**
- 29 sites choose.
- The Lean module splits.

**Second-order.**
- a. UI-0y1x refuses "one allocation for each capability and each device", and its "found:" field tells apart a capability and a device that share a name.
  - With two types, a capability and a device of one name are no longer obviously a collision. The message is either moot, or the rule it reports has to be re-derived. [1]
- b. Extensions 2g–2j each mix the two ("an allocation, or its #:fallback…"), so they split too.
  - The run 2c–2r grows past r, and every range citation (F3) shifts. [2][1]
- c. DD-101's Lean uses `Allocation` for the facility's allocations for its planner. The untouched DD-101 no longer compiles, so it must be superseded too, and the supersession cascades along imports. [2]

## Input/output formats

### C26. IO · syntax · supersede

**Records.** *stone-running-total* (IO-206); *A job held by a breach* (UI-ejqh); BR-301's examples; DD-201 (an interlock) and its Lean; *Have a resident planner…* variation 6; the running-total ADR.

**Change.** Add a measure `cost`, with `cost-as-built`, `cost-scrap` and `cost-wip`.

**First-order.**
- IO-206 and DD-203 gain keys.

**Second-order.**
- a. UI-ejqh's text quotes a full reading with the twelve old keys, and it cites no IO record.
  - Blast radius from IO-206 never reaches it.
  - Tests assert message text, so a test written from the record asserts a reading Stone no longer gives. [N1]
- b. The interlock's meter is a closed sum in DD-201 (tokens, revisions). Silence on cost interlocks becomes exclusion by the type, and the Operator cannot bound the new measure. [1]
- c. The ADR's decision names the measures ("tokens … unreported and revisions likewise"). It is now false in a record that may not cite IO. [N1]

### C27. IO · merge

**Records.** *The bus topics that carry journalled entries* (IO-205) and *stone-release-started, stone-release-ended and stone-warning* (IO-207). Also affected:
- *A subscriber is offered events only while fewer than 1024 wait for it* (PERF-3);
- *A release waits up to two seconds for what it published to reach its subscribers* (PERF-2);
- *Get a long job done…* 2r.

**Change.** Merge into one IO record of built-in topics.

**First-order.**
- The citing sites repoint.

**Second-order.**
- a. PERF-3 cited only the entry topics. After the merge its bound nominally covers stone-release-ended too.
  - Whether a full queue may drop the end-of-release event, which PERF-2 waits for, is a question nobody had while the two were apart. [1][6]
- b. 2r, "publishes nothing for the release (IO-207)", now cites a record that also names entry topics, so "nothing" widens. It matches practice, but nobody decided it. [1]

## User interface messages

### C28. UI · text · supersede

**Records.** *A production plan addressing a workcell the process plan does not name* (UI-yx5b, fan-in 16, four variants in its notes); *Two allocations for one name at one workcell*; every "found:" message.

**Change.** The "found:" field puts the address and its kind first.

**First-order.**
- The text and the tests that assert it change.

**Second-order.**
- a. The variants live in a notes field, not as citable parts, so no citing site says which variant it produces. The sweep cannot tell which of BR-101, BR-104, BR-107, BR-18, DD-2, DD-102 or DD-103 now gives which text, and each must be re-read. [2]
- b. The "found:" layout is a convention shared across messages, and no IO record states it.
  - Changing it in one message splits the family.
  - The next message's writer copies whichever layout they see first. [N1][3]

### C29. UI · merge

**Records.** *Two max reworks for one workcell* (UI-28es) and *Two allocations for one name at one workcell* (UI-0y1x); DD-105 and DD-104 violations; *Get a long job done…* 2h and 2m; *Write a production plan…* 7m.

**Change.** Merge into one message about a thing declared twice at a workcell.

**First-order.**
- The violations of two types report one message.

**Second-order.**
- a. The message's variants now carry the difference between two types. UI notes do a data description's work. [2]
- b. Extensions 2h and 2m now give the same response to sibling conditions, so the next writer merges them. The run 2n–2r renumbers, and *Recover a job…* 1b's "2c to 2r" range shifts under it. [3][1]

### C30. UI · variants · add

**Records.** Three refusal messages lacking a `revise:` variant (reshape notes); DD-8 (a refusal of a revise); DD-5 and IO-7 (what a planner's machine reads); IO-5 (structured output).

**Change.** Add the `revise:` variant to each.

**First-order.**
- The notes gain a variant.

**Second-order.**
- a. A refused revise reaches the planner's workcell, and its machine reads the refused revises. The text of a UI variant is therefore input to a structured LLM machine.
  - A wording change alters what a resident planner reads, and so what it decides.
  - *Consult a resident planner*, untouched, behaves differently. [1]

## Performance

### C31. PERF · the bound · supersede

**Records.** *A device call broken by an interruption has five seconds to end* (PERF-1); *Interrupt a release* steps 4 and 4a; *Give a machine equipment* 3a.

**Change.** Five seconds becomes ten.

**First-order.**
- A successor PERF.
- Its citing sites repoint.

**Second-order.**
- a. Steps 4 and 4a restate "five seconds" next to their PERF-1 citation. The citation sweep finds them already pointing at the current PERF-1, and leaves the text false. [N1]

## Ubiquitous language

### C32. UL · definition · supersede

**Records.** Max rework (UL-20261116-zfkm, used by 21 records); BR-111; *Declare a workcell's max rework*; 7 Stone code files.

**Change.** The definition becomes "… on how many times it, or any workcell within it, may be started again".

**First-order.**
- The term's successor.
- The term sweep.

**Second-order.**
- a. The sweep updates uses of the word, not rules. BR-111 ("whatever is addressed to the workcells enclosing it") now contradicts the term, and neither record cites the other's content. [1]
- b. A UL change is not checked for falsified requirements the way a rule change is. A behaviour change routed through a definition passes unexamined, and the cheap route invites more. [3]

### C33. UL · accept (a new term)

**Records.** "Running total" (missing); BR-301; *stone-running-total* (IO-206); the ADR.

**Change.** The record keeper agrees the term.

**First-order.**
- The term is swept.

**Second-order.**
- a. The sweep meets the topic name stone-running-total, which a change of realization would retire. The word splits into a term and an IO name, and every site has to be read to see which one it means. [4]
- b. Until it is agreed, BR-301's closed list ranges over an unagreed word, so each site waiting on it holds an open meaning. [6]

### C34. UL · merge or retire

**Records.** Max revise (UL-20261020-tst6) merged into Max rework. Also affected:
- DD-2 and DD-105;
- BR-114 and *Have a resident planner…* variation 4;
- UI messages quoting "max revise".

**Change.** One term for both limits.

**First-order.**
- The sweep.

**Second-order.**
- a. *Have a resident planner…* variation 4 ("each takes its max rework from its own word") and BR-114 become ambiguous between the planner workcell's rework limit and the planner's revise limit. [1]
- b. The message texts quote the retired word, and tests assert them. Retiring a term forces UI supersessions, which the term sweep does not include. [4][5]

## Architectural decisions

### C35. ADR · decision and trade-off · supersede

**Records.** *Every workcell and every machine publishes its own running total, and in it each measure's as-built, scrap and WIP* (Stone ADR ndg4); BR-301; PERF-3; BR-303.

**Change.** Running totals become deltas, not cumulative.

**First-order.**
- IO-206 changes.
- The fold changes.

**Second-order.**
- a. The cumulative design was what made PERF-3's lossy queue harmless.
  - Under deltas, every event dropped past 1024 is spend lost to an interlock, and BR-303's interlocks under-count.
  - PERF-3, untouched, now means data loss. [1]
- b. BR-301's closed list was safe only because "the next publication carries everything", so its closure is now a correctness question. [N2]
- c. The graph has no ADR nodes and BR-301 cites none (F8), so blast radius from the ADR reaches neither. This is a detection gap, not an effect; it is untagged.

### C36. ADR · accept

**Records.** A proposed ADR, "Validate every form only at release" (the missing reason for BR-B1); *Write a production plan…* 7a–7n; *Get a long job done…* 2c–2r.

**Change.** The record keeper accepts it.

**First-order.**
- BR-B1's reason is recorded.

**Second-order.**
- a. The 14 refusals "where written" now contradict the decision and move to release.
  - The run 2c–2r grows by 14, and every range citation shifts.
  - The question whether the interlock refusals move closes with them. [6][1]

## Clarifications with no second-order effect

### C37. IO · syntax · clarify (wording only)

**Records.** *log.jsonl: one entry to a line, keys in code-point order* (IO-401).

**Change.** "Keys in code-point order" becomes "keys sorted by code point".

**First-order.**
- None beyond the edit.

**Second-order.**
- None found. IO is cited by identifier, the title stays, and no record copies the phrase.

### C38. UI · title · clarify

**Records.** *A job held by a breach* (UI-ejqh).

**Change.** Retitle it "A job a breach holds".

**First-order.**
- The edit.

**Second-order.**
- Inside the records, none: use cases cite UI by identifier.
- In the realization, 3,002 MSG citations carry the title after the identifier, which is C9b's effect again. [5]

---

## NEW kinds, merged

- **N1 Copies fall out of step.** A record that repeats what another decides goes false when that one changes, and the citation beside the copy, where there is one, still looks sound. The repeated thing can be:
  - a bound in a step;
  - a data shape quoted in a message;
  - a rule in a type's definition;
  - a term's definition in a description;
  - an occasion list in a trigger;
  - a shared message convention.

  Seen in C6a, C6b, C11a, C16c, C16d, C24b, C26a, C26c, C28b, C31a. It is distinct from kind 1, where a record's own words stay true and the meaning of what it cites shifts. Here the record's own words become false.
- **N2 Reasons lose their premise.** A decision, bound or trade-off stands unexamined once the content that justified it changes: its text still reads true, and its reason is gone. Seen in C8a, C8b, C15g, C35b. It is distinct from kind 2's orphan, because the record is still cited. What it lost is its justification, not its citers.
