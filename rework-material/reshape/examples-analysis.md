# The examples of Stone's 18 features: which were carried, and what the others say

Read-only analysis of `A.json`, `B.json`, `C.json` against the 18 source features. Matching was on facts (actors, addresses, values, outcomes), first by token overlap against every BR example, then by hand for every example whose best match was weak or sat in a record its requirement was not mapped to (95 of 229 read by hand).

## 1. Counts

- Examples in the 18 features: **229**.
- Carried: **213**. Of these, 175 are a BR example; 38 are carried only outside a BR (a DD violation or comment, an IO sample, a UI note, or use case text; listed in §5).
- Not carried: **16**.

| Class | Examples | # |
|---|---|---|
| (a) a business rule is missing | 6 (5 rules) | 20, 60, 61, 65, 212, 226 |
| (b) belongs in an existing record, not moved | 7 | 3, 4, 32, 50, 100, 143, 219 |
| (c) duplicates a carried example | 1 | 29 |
| (d) scenario test of a flow | 0 | |
| (e) useless or wrong | 0 | |
| undecided | 2 | 22, 37 |

No example not carried needed (d): each one that looked like a flow (#22, #61, #65) turned out to illustrate something that holds. None is (e) either; two examples that contradict their own requirement were carried, and agent C raised them as questions (f3aw §6, 71tc §6).

Per feature:

| Code | Feature | Agent | Examples | Carried | Not carried |
|---|---|---|---|---|---|
| fhqm | `F-20261124-fhqm: A resident planner watches its workcell and revises the plan for the rest of the job` | A | 37 | 30 | 7 |
| 04jd | `F-20261124-04jd: A resident planner addressed to a workstation is consulted between its steps` | A | 13 | 12 | 1 |
| 7c4f | `F-20261025-7c4f: A resident planner may have an inspection and a diagnosis` | A | 5 | 5 | 0 |
| dr0m | `F-20261124-dr0m: A consultation begun and not ended is WIP, resumes where a release can resume it, and is scrap once another follows` | A | 21 | 18 | 3 |
| 1464 | `F-20261105-1464: A facility declares the resources every job released from it shares` | B | 4 | 4 | 0 |
| abnm | `F-20261105-abnm: A production plan allocates a facility's resources to one process plan` | B | 3 | 3 | 0 |
| bj0q | `F-20261113-bj0q: A production plan addresses one workcell of the plan by its whole address` | B | 12 | 12 | 0 |
| 77s9 | `F-20261117-77s9: Capabilities are allocated at release` | B | 5 | 4 | 1 |
| gevc | `F-20261124-gevc: A production plan declares how many times each workcell may rework` | B | 18 | 18 | 0 |
| r72t | `F-20261122-r72t: An allocation's fallback starts its workcell again once its max rework is spent` | B | 25 | 24 | 1 |
| 9fqg | `F-20261125-9fqg: A job is released from a production plan in a facility` | B | 3 | 3 | 0 |
| n8xj | `F-20261114-n8xj: A revision is journalled and published as one entry carrying its revision reason and its revision diff` | B | 5 | 5 | 0 |
| b7cc | `F-20261123-b7cc: A breach of any interlock holds the job` | C | 22 | 22 | 0 |
| hvf9 | `F-20261123-hvf9: A failure fails the job, its task is scrap, and it is journalled apart from the as-built` | C | 15 | 15 | 0 |
| j0rp | `F-20261113-j0rp: An unhandled error in a machine fails the release` | C | 4 | 4 | 0 |
| f3aw | `F-20261011-f3aw: An interrupted release stops its devices before it ends` | C | 2 | 2 | 0 |
| fsw5 | `F-20261114-fsw5: A job's record is one directory you can read` | C | 17 | 17 | 0 |
| 71tc | `F-20261124-71tc: The built-in events are always there and cannot be forged` | C | 18 | 15 | 3 |

Agent A's own note lists five lost examples (fhqm §43, §47; dr0m §5 twice; dr0m §10). All five are confirmed. The other eleven were lost silently: A lost six more, B two, C three.

## 2. The 16 examples not carried

### (a) A business rule is missing

**#20, fhqm §43.** "`watcher`'s consultation spans three cycles of `watch-machine`: each carries revision 1, and the revision entry appended after them names revision 2."
- Where the requirement went: `consult 3a3` only, a step citing BR-A25 (counting) and nothing about which revision a cycle carries.
- What holds: the revision a revise makes is not the active revision until its consultation has ended.
- Draft, **An accepted revise's revision is active only once its consultation has ended**: "A revision made by an accepted revise must become the active revision only once its consultation has ended; every cycle of that consultation carries the revision the consultation began under."

**#60 and #61, dr0m §5.** #60: "the process died after Stone accepted `watcher`'s revise against revision 1, a release revised the plan to revision 2, changing nothing `watcher`'s consultation rests on, and the revise is checked against revision 2." #61: "`watcher` and `digger` each had a revise accepted when the process died, `watcher`'s is appended as revision 2 … and `digger`'s is checked against revision 2 and appended as revision 3."
- Where the requirement went: `p4xb 3i` only, an extension that restates the requirement in full and cites BR-A44 (when a consultation resumes), which says nothing of checking again.
- What holds: an acceptance does not outlive the revision it was made against.
- Draft, **An accepted revise never appended is checked again against the active revision**: "A revise accepted in a consultation whose revision entry was never appended must be checked again, as the planner's workcell produced it, against the active revision of the release that resumes that consultation, and only then appended."
- #61 is the edge of the same rule (two planners; the first one's appended revision is what the second is checked against). Both belong under it. BR-A46 already holds the contrasting case with the same opening ("`watcher`'s appended revise rewords an instance upstream of `digger`'s workcell": `digger`'s consultation is scrap).
- The ordering clause of §5 ("before anything further in the planner's workcell starts and before the interlocks are checked") stays in `p4xb 3i`; neither example tests it.

**#65, dr0m §10.** "`digger`, addressed to `triage.investigate`, is being consulted when `screening`, beside `investigate` in a `fan-out`, fails `triage`'s first task: `digger`'s machine halts at its next checkpoint, and the journal holds a halt naming it, the entry it would hold had a breach held the job."
- Where the requirement went: `consult *c` only. BR-A49 and BR-A50 say what the halted task counts as (WIP); no rule says the machine halts, or what its entry is. BR-A44's first example carries the opening state ("`digger`'s machine halts, its task WIP") as a given.
- Draft, **A machine within a planner's workcell halts when a task around its consultation fails**: "A machine running within a resident planner's workcell must halt at its next checkpoint once the task of a workcell that planner is addressed to, or of a workcell enclosing it, fails, its halt entry naming the machine as a halt from any other cause does."
- The requirement cites F-20261123-7htv §9 and F-20261109-h3c0 §5, both outside the 18. If their reshape yields a general "a machine halts at its next checkpoint when a task around it fails" rule, this example moves under it as the planner's-workcell edge and the draft above is not needed.

**#212, 71tc §1.** "job `triage-1` is released, and a subscriber receives `stone-release-started` naming `triage-1` before the release opens the job's journal."
- Where the requirement went: `4cwz 1` and IO-C7. Agent C turned every other "when X, Stone shall publish" requirement of this feature into a BR "because their examples need a home" (71tc §5, §6, §17, §18 → BR-C31 to BR-C33); §1 is the one it left as a step.
- Draft, **stone-release-started is the first thing a release does once its subscribers are attached**: "`stone-release-started` must be published only once the release's subscribers are attached, and before the release does anything else, opening the job's journal included."
- The one new fact in the example is that opening the journal counts among "anything else". Example #222 (carried in `4cwz 3b`: the journal is held open by another release, and the subscriber still receives started, then ended) is this rule's edge and would move under it.

**#226, 71tc §16.** "`triage-1`'s production plan writes `#:subscribers [(dashboard "https://dash.local")]`, the dashboard server is down, and Stone runs `triage-1` without `dashboard`."
- Where the requirement went: `4cwz 2b`, `subs 2a`, UI-b3tv. The written form alone reached `subs 1`; the case did not.
- Draft, **A job runs without a subscriber that raises as it is built**: "A job must run without any subscriber that raises as it is built."
- It sits beside BR-C36 ("A job must run, and resume, the same whatever its subscribers do with what they receive"). The example's contrast is #225 (carried in `subs 1a`: a subscriber the production plan writes wrongly refuses the release and nothing is published).

### (b) Belongs in an existing record, and was not moved

| # | Feature § | Key facts | Belongs in | Reason |
|---|---|---|---|---|
| 3 | fhqm §4 | planner addressed to `triage.reading-each-paper`, "which a `map` runs, is refused, and one addressed to the workcell around the `map` judges every paper together" | DD-A6, as a sample on its `UI-pcey` violation | The refusal is DD-A6's refinement (`withinCombinator`); the violation is listed with no sample. The second half is the accepted counterpart and reads as an example of BR-A1. |
| 4 | fhqm §5 | planner addressed to `triage.screen-work.cited`, "the LLM inspector in `screen-work`'s inspection role, is refused" | DD-A6, sample on its `UI-8zk3` violation | Same violation as #50 with other names; keep one of the two. |
| 50 | 04jd §15 | `watcher` addressed to `triage.screen.check`, "the LLM inspector filling `screen`'s inspection role, and the release is refused" | DD-A6, sample on its `UI-8zk3` violation | Its sibling #49 (the structured LLM machine) survives only because MSG-20261113-8zk3's own text happens to use the same address. |
| 32 | fhqm §62 | "`#:resident-planners [(triage watcher)]`, written with no `#:max-revise`, is refused as the facility's module is compiled, and `#:max-revise [(watcher 0)]` is not" | DD-A2, sample on its `UI-20ap` violation | DD-A2 says "declared 0 times" and drops the contrast the example exists for: a max revise of 0 is a declaration. |
| 100 | 77s9 §9 | `(triage.investigate (capability cheap-screening llama))` and `(triage.investigate (capability cheap-screening haiku))` are refused | DD-B4 (or DD-B2), sample on the `UI-0y1x` violation | B gave most violations their sample; this one has none. BR-B1 carries a different two-allocation case, from the message file. |
| 143 | r72t §17 | `(triage (capability strong-extraction haiku #:fallback sonnet #:fallback opus))` is refused | DD-B4, sample on its `UI-fjaj` violation | The four violations before it in DD-B4 carry theirs; this one was skipped. |
| 219 | 71tc §7 | "the `map` in `triage` screens 200 papers with one machine, and the 200 running totals it publishes each carry the task id of the paper they total, so a subscriber charts paper 143's spend apart from paper 144's" | IO-C6, as a sample beside the `asker-machine` one | DD-C3 already states "task-id is written exactly where the total is a machine's". The "so a subscriber charts…" clause is a stakeholder's interest (use case `subs`), not a fact of the format. |

### (c) Duplicates a carried example

**#29, fhqm §54.** "`watcher`'s third revise in consultation 1 is refused at `(watcher 2)`, and the fail entry names `watcher#1.watching[1]`."
- The same facts are hvf9 §11's last example (#188), which cites fhqm §54 and is carried whole in BR-C17 ("The one where watcher's third revise in consultation 1 is refused at (watcher 2)"). They also stand as the opening state of BR-A47's example and in IO-A6's sample addresses.
- Nothing to move. Note that the two features held one example twice; the reshape kept the copy in agent C's half.

## 3. Undecided: the record keeper chooses

**#22, fhqm §47.** "`digger`, addressed to `triage.investigation`, is consulted after `dig` in `triage#1.investigation#1`, and its revise adding `tally` after `summarise` is accepted: `investigation` begins `triage#1.investigation#2`, `dig`'s task is reused in it, and `summarise` and `tally` run there."
- It illustrates a rule (a workcell carries on under an accepted revise in a new task, reusing each task still defined as before). That rule is the fold's: the requirement cites F-20261125-2v99 §1 and ADR-20261123-fkr2, both outside the 18, and agent A put it in `leftover` for that reason.
- The choice: (i) write the rule here, as (a), e.g. "A workcell a resident planner is addressed to must carry on, under the revision its consultation made, in a new task that reuses every task of it defined as before"; or (ii) hold the example until F-20261125-2v99 is reshaped and place it under the rule that feature yields, as (b). Under (ii) `consult 5` cites that rule and this trial shows the example as owed to a record that does not exist yet.
- BR-A40 already states the workstation form of the same thing (04jd §8, §9); if (i), check the two do not say one rule twice.

**#37, fhqm §70.** "`watcher`, addressed to `triage`, produces a revise whose plan runs `investigation` with a `map` over the leads, and `prober` is addressed to `triage.investigation`: the revise is refused."
- Agent A folded the requirement into DD-A6's violation list ("or to a workcell a revised plan runs within one (the revise is refused)"), with no sample.
- The choice: (i) it is DD-A6's constraint checked at one more occasion, so the example is a sample there, as (b); or (ii) it is a rule about a revise, as (a): "A revised plan must keep every workcell the production plan addresses a resident planner to outside every `map`, `filter`, `reduce` and `loop`." A's own criterion points to (ii): it made check stages two to five business rules "because each compares the revise with something outside it", and this one compares the revise with the production plan. Its neighbours fhqm §34 and §35 (the planner's reach) are BR-A16 and BR-A18.
- This is the general question behind agent B's BR-B1 too: when a type's constraint is checked at several occasions, is the occasion a rule?

## 4. What the signal says

- **Where a requirement's only behavioural home was a step or extension, its examples survived only where the agent wrote their facts into the use case text** (#146, #222, #225), against the brief's "steps never restate". The other eight were lost (#20, #22, #29, #60, #61, #65, #212, #226): six are a missing rule, one is the fold's, one a duplicate.
- **Refusals absorbed by a type lose their examples unless the agent writes samples into `violations`.** B wrote 12 of its 16 refusal examples into a violation or an IO sample and lost two (the other two sit in BR-B1 and a UI note); A wrote four, three of them cut to a parenthesis, and lost four. The DD record needs a place for samples: one accepted and one refused per violation.
- **No example needed class (d).** Every "flow-looking" example turned out to pin one thing that holds.
- **Extensions that restate a whole requirement mark the missing rules.** `p4xb 3i`, `consult *c`, `4cwz 2b` each carry their requirement's full text because no record exists for them to cite.

## 5. Carried, but not as a BR example (38)

These count as carried. Those with a note are thin: the facts survive in part, or only by coincidence with a message file's own sample.

- #1 fhqm §1: IO-A1 — sample
- #2 fhqm §3: DD-A1 violations — abbreviated to "(a machine; a workcell with 2 workcell exits)"
- #14 fhqm §21: DD-A3 violations
- #30 fhqm §58: DD-A1 violations — abbreviated to "(#:prompt)"
- #31 fhqm §59: UI-yx5b notes — only as the message's own "found: watchr, for a max revise"
- #33 fhqm §66: UI-4k8r notes
- #35 fhqm §68: IO-A5; UI-9bq0; consult 3e
- #36 fhqm §69: DD-A1 violations — abbreviated to "(42)"
- #49 04jd §15: UI-8zk3 text — only as the message's own "found: triage.extraction.extract, a structured LLM machine"
- #77 1464 §1: IO-B1; PP variation 1
- #78 1464 §4: DD-B1 violations; PP 1b
- #79 1464 §8: IO-B1
- #80 1464 §9: IO-B1
- #81 abnm §2: IO-B2
- #82 abnm §3: DD-B2 violations
- #83 abnm §8: DD-B2 violations
- #85 bj0q §2: DD-B3 violations; IO-B2
- #93 bj0q §9: UI-yx5b notes — address only: the note reads "found: triage.investigaton, for an allocation", the example is an interlock
- #101 gevc §1: DD-B5; IO-B2
- #110 gevc §8: DD-B5 violations
- #139 r72t §13: DD-B4 violations
- #140 r72t §14: DD-B4 violations
- #141 r72t §15: DD-B4 violations
- #142 r72t §16: DD-B4 violations
- #145 9fqg §7: DD-B7 — as comments on two fields
- #146 9fqg §15: 4cwz *a; UI-ejqh notes
- #148 n8xj §6: IO-B4
- #149 n8xj §6: IO-B4
- #150 n8xj §7: IO-B4
- #151 n8xj §7: IO-B4
- #152 b7cc §1: IO-C1
- #196 fsw5 §4: IO-C4
- #201 fsw5 §15: IO-C4
- #218 71tc §7: IO-C6
- #220 71tc §7: IO-C6 — the address pair only; "as the total of each workcell around that scrap does" is not there
- #221 71tc §7: IO-C6
- #222 71tc §8: 4cwz 3b
- #225 71tc §15: subs 1a

## 6. Inventory: every example, by feature and section

`#` is the example's position across the 18 features in the agents' order (A, B, C). Titles are cut at 170 characters; code blocks and record links are left out.

| # | Feature | § | Example | Status |
|---|---|---|---|---|
| 1 | fhqm | §1 | The one where `watcher` is the planner whose workcell is `watching` | carried: IO-A1 (sample) |
| 2 | fhqm | §3 | The one where `(define-resident-planner watcher watch-machine)` is refused for naming a machine, and one naming a workcell with 2 workcell exits is refused too. | carried: DD-A1 violations (abbreviated to "(a machine; a workcell with 2 workcell exits)") |
| 3 | fhqm | §4 | The one where a planner addressed to `triage.reading-each-paper`, which a `map` runs, is refused, and one addressed to the workcell around the `map` judges every paper… | **not carried** (b) |
| 4 | fhqm | §5 | The one where a planner addressed to `triage.screen-work.cited`, the LLM inspector in `screen-work`'s inspection role, is refused. | **not carried** (b) |
| 5 | fhqm | §6 | The one where the planner addressed to `triage` is consulted after `screen`, and once after the `map` over 200 papers, not once for each paper. | carried: BR-A1 |
| 6 | fhqm | §6 | The one where `investigate` has a planner of its own: that planner is consulted after `investigate`'s last operation, and the planner addressed to `triage` after `inve… | carried: BR-A1 |
| 7 | fhqm | §7 | The one where `not-known-yet` holds no operation, and its planner is consulted once it is reached, before it finishes with the empty set. | carried: BR-A2 |
| 8 | fhqm | §7 | The one where the planner on `triage.investigate` adds an operation after `summarise-work`, `investigate`'s last, and `investigate` runs it before it finishes. | carried: BR-A2 |
| 9 | fhqm | §10 | The one where the planners on `triage.investigate` and on `triage.screen-batch` fall due at once: `investigate`'s, due first, is consulted, and `screen-batch`'s starts… | carried: BR-A4 |
| 10 | fhqm | §11 | The one where `watch`, in `watcher`'s workcell `watching`, is written `watcher#1.watching[1]#1.watch` in consultation 1, `watcher#1.watching[1]#2.watch` where `watchin… | carried: BR-A5 |
| 11 | fhqm | §11 | The one where `digger`, addressed to `triage.investigation`, was consulted once in `investigation`'s first task, at `digger#1.digging[1]#1`, `investigation` is reworke… | carried: BR-A5 |
| 12 | fhqm | §12 | The one where a planner addressed to `triage`, the process plan's outermost workcell, reads `triage`'s goal. | carried: BR-A6 |
| 13 | fhqm | §13 | The one where `watcher` is addressed to `triage` under `(triage 1)`, `summarise` fails `triage`'s first task, and `watcher`, consulted after `retrieve` in `triage`'s s… | carried: BR-A7 |
| 14 | fhqm | §21 | The one where `watching` produces a revise whose `modules` is a single text, and the release ends. | carried: DD-A3 violations |
| 15 | fhqm | §23 | The one where the planner on `triage.investigate` produces a revise while `screen`, in the `fan-out` branch beside it, is in its third cycle, and Stone checks the revi… | carried: BR-A10 |
| 16 | fhqm | §34 | The one where `watcher`, addressed to `investigation`, rewords `investigation`'s goal: the revise is refused; a revise rewording only `dig`'s goal, within `investigati… | carried: BR-A16 (split into two examples) |
| 17 | fhqm | §35 | The one where `(triage.investigation tokens 50000)` stands, and `watcher`'s revise places `investigation` under the word `probe`: the revise is refused, and the planne… | carried: BR-A18 |
| 18 | fhqm | §39 | The one where `watcher`'s first revise in consultation 1 is refused after 700 tokens and its second is accepted after 500: the first task of `watching` is scrap, and `… | carried: BR-A22 |
| 19 | fhqm | §41 | The one where `watcher`'s workcell is `judging`, whose routing a process plan writes, Stone refuses `judging`'s first revise with and `judge`, in `judging`'s second ta… | carried: BR-A23 |
| 20 | fhqm | §43 | The one where `watcher`'s consultation spans three cycles of `watch-machine`: each carries revision 1, and the revision entry appended after them names revision 2. | **not carried** (a) |
| 21 | fhqm | §44 | The one where `watcher`'s first revise is refused and its second is appended as revision 1: `watcher`'s running total carries `(revisions . 2) (revisions-as-built . 1)… | carried: BR-A25 |
| 22 | fhqm | §47 | The one where `digger`, addressed to `triage.investigation`, is consulted after `dig` in `triage#1.investigation#1`, and its revise adding `tally` after `summarise` is… | **not carried** (undecided) |
| 23 | fhqm | §49 | The one where `judging` is addressed to `triage.rescoping` and `(judging #:as recheck-judging)` to `triage.rechecking`, and `(judging tokens 50000)` bounds `judging` a… | carried: BR-A29 |
| 24 | fhqm | §50 | The one where `digger`, addressed to `triage.investigation` under `(digger tokens 5000)`, spent 4,000 tokens in `investigation`'s first task and has spent 600 in its s… | carried: BR-A30 |
| 25 | fhqm | §50 | The one where `digger`'s accepted revise begins `triage#1.investigation#2` after `digger` spent 4,000 tokens, and the interlock reads 4,000 when `digger` is next consu… | carried: BR-A30 |
| 26 | fhqm | §50 | The one where `(watcher revisions 1)` stands, `watcher`'s first revise is refused and its second is appended, and the interlock, reading 2, breaches at the second. | carried: BR-A31 |
| 27 | fhqm | §51 | The one where `#:max-revise [(watcher 3)]` lets `watcher` follow three refused revises with another. | carried: BR-A32 |
| 28 | fhqm | §52 | The one where `watcher`'s consultation 4 ended with two refused revises under `(watcher 2)`, and consultation 5 begins with none counted. | carried: BR-A32 |
| 29 | fhqm | §54 | The one where `watcher`'s third revise in consultation 1 is refused at `(watcher 2)`, and the fail entry names `watcher#1.watching[1]`. | **not carried** (c) |
| 30 | fhqm | §58 | The one where `(define-resident-planner watcher watching #:prompt "converge")` is refused. | carried: DD-A1 violations (abbreviated to "(#:prompt)") |
| 31 | fhqm | §59 | The one where `#:max-revise [(watchr 1)]`, written beside `#:resident-planners [(triage watcher)]`, is refused as the facility's module is compiled. | carried: UI-yx5b notes (only as the message's own "found: watchr, for a max revise") |
| 32 | fhqm | §62 | The one where `#:resident-planners [(triage watcher)]`, written with no `#:max-revise`, is refused as the facility's module is compiled, and `#:max-revise [(watcher 0)… | **not carried** (b) |
| 33 | fhqm | §66 | The one where `watcher`'s revise changes `pick-lead` and `summarise-work` within `investigation`, where `pick-lead` runs first, and `pick-lead`'s message comes before … | carried: UI-4k8r notes |
| 34 | fhqm | §67 | The one where `watcher`'s revise binds `summarise-work`'s read to another location, and the revise draws one message, naming `triage.investigation.summarise-work`. | carried: BR-A17 |
| 35 | fhqm | §68 | The one where `watch-machine`'s model answers `{"decision": "ok", "proposed_revision": {"modules": [], "reason": "fine"}}` in cycle 1, its conversation gains a `user` … | carried: IO-A5; UI-9bq0; consult 3e |
| 36 | fhqm | §69 | The one where `(define-resident-planner watcher 42)` is refused. | carried: DD-A1 violations (abbreviated to "(42)") |
| 37 | fhqm | §70 | The one where `watcher`, addressed to `triage`, produces a revise whose plan runs `investigation` with a `map` over the leads, and `prober` is addressed to `triage.inv… | **not carried** (undecided) |
| 38 | 04jd | §1 | The one where `triage`'s planner is consulted once after `extraction` has finished, and not between `extract-work`'s attempts and `schema-ok`'s accepts and rejects. | carried: BR-A34 |
| 39 | 04jd | §2 | The one where `extraction`'s planner is consulted after `extract-work`'s first attempt, after `schema-ok` rejects it, after `thin-diagnosis` reports, and again after `… | carried: BR-A35 |
| 40 | 04jd | §3 | The one where `gathering` is `review`'s primary: `review`'s planner is consulted after `collect-work`, and once after `source-work`, which ends both `gathering` and `r… | carried: BR-A36 |
| 41 | 04jd | §3 | The one where `collect-work` fails in `gathering#1`: `review`'s planner is consulted once, at `[1]`, before `gathering#2` begins. | carried: BR-A36 |
| 42 | 04jd | §4 | The one where `screen-work`, a workstation whose primary is a machine, has its planner consulted once after each attempt, the last of them at its end. | carried: BR-A37 |
| 43 | 04jd | §5 | The one where `extraction` stands within `gathering`, `review`'s primary, fails with its max rework spent, and its planner is consulted on the failure before `review` … | carried: BR-A38 |
| 44 | 04jd | §7 | The one where `extraction`'s planner swaps `schema-ok` for `cited`, adds a diagnosis, or changes `extract-work`'s machine. | carried: BR-A39 |
| 45 | 04jd | §8 | The one where `gathering`, which holds `(sequence collect-work source-work)`, is `review`'s primary, `collect-work`'s task reports in `gathering#1`, `review`'s planner… | carried: BR-A40 |
| 46 | 04jd | §8 | The one where `screen-work`'s planner is consulted at `screen-work`'s end, and its revise leaves `screen-work` as it was: `screen-work`'s result enters the as-built. | carried: BR-A40 |
| 47 | 04jd | §9 | The one where `extraction`'s planner swaps `schema-ok` for `cited` after `extraction`'s first attempt: that attempt's tasks are scrap, each standing in the journal und… | carried: BR-A40 |
| 48 | 04jd | §12 | The one where `extraction`'s planner swaps `schema-ok`, which inspected the first attempt, and the revise is accepted. | carried: BR-A20 |
| 49 | 04jd | §15 | The one where `watcher` is addressed to `triage.extraction.extract`, the structured LLM machine filling `extraction`'s primary role, and the release is refused. | carried: UI-8zk3 text (only as the message's own "found: triage.extraction.extract, a structured LLM machine") |
| 50 | 04jd | §15 | The one where `watcher` is addressed to `triage.screen.check`, the LLM inspector filling `screen`'s inspection role, and the release is refused. | **not carried** (b) |
| 51 | 7c4f | §1 | The one where `revise-check` rejects a revise of `watch-work`'s: Stone does not check that revise, journals no refused revise for it, and reworks `watch-work`. | carried: BR-A33 |
| 52 | 7c4f | §1 | The one where `revise-check` rejects an ok of `watch-work`'s, and `watch-work` is reworked instead of an `assess` entry being journalled. | carried: BR-A33 |
| 53 | 7c4f | §2 | The one where Stone refuses `watch-work`'s revise for carrying no reason, the attempt is a failure whose part is the refusal's text, and `revise-explain`, which runs o… | carried: BR-A23 |
| 54 | 7c4f | §3 | The one where `watching`'s max rework is 0 and `watcher`'s max revise is 1: Stone refuses `watch-work`'s first revise, `watch-work` is reworked, and Stone accepts its … | carried: BR-A24 |
| 55 | 7c4f | §3 | The one where the facility's allocation of `strong-reasoning` for `watcher` names `sonnet`, with `opus` as its fallback, at a max rework of 1: within one consultation,… | carried: BR-A24 |
| 56 | dr0m | §3 | The one where the process died during `watcher`'s consultation 3 on 22 November, the job is released again on 23 November under the plan as it was, and consultation 3 … | carried: BR-A44 |
| 57 | dr0m | §3 | The one where the process died during consultation 3 of `watcher`, addressed to `triage.investigation`, Ola rewords `report`, which reads `investigation`, and releases… | carried: BR-A44 |
| 58 | dr0m | §3 | The one where `(watcher tokens 30000)` stands, `watch-machine`'s cycle in `watcher`'s consultation 3 takes `watcher` to 30,400 tokens on 22 November at 22:40, the inte… | carried: BR-A44 |
| 59 | dr0m | §3 | The one where `digger`, addressed to `triage.investigate`, is in consultation 1 on 22 November at 22:20 when `screening`, beside `investigate` in a `fan-out`, fails `t… | carried: BR-A44 |
| 60 | dr0m | §5 | The one where the process died after Stone accepted `watcher`'s revise against revision 1, a release revised the plan to revision 2, changing nothing `watcher`'s consu… | **not carried** (a) |
| 61 | dr0m | §5 | The one where `watcher` and `digger` each had a revise accepted when the process died, `watcher`'s is appended as revision 2, changing nothing `digger`'s consultation … | **not carried** (a) |
| 62 | dr0m | §7 | The one where `watcher`'s consultation 1 holds two refused revises when the process dies, the job is released again at `(watcher 5)`, and the consultation goes on. | carried: BR-A45 |
| 63 | dr0m | §7 | The one where `watcher`'s consultation 1 holds three refused revises when the process dies, the job is released again at `(watcher 2)`, and the fail entry names `watch… | carried: BR-A45 |
| 64 | dr0m | §9 | The one where `watching` holds `(fan-out judge-cost judge-progress)`, `judge-cost` fails in consultation 1 and its failure fails the job: `judge-cost`'s task is scrap,… | carried: BR-A49 |
| 65 | dr0m | §10 | The one where `digger`, addressed to `triage.investigate`, is being consulted when `screening`, beside `investigate` in a `fan-out`, fails `triage`'s first task: `digg… | **not carried** (a) |
| 66 | dr0m | §11 | The one where `screening` fails `triage`'s first task during `digger`'s consultation 1, no max rework allows a rework, and the job fails: `digger`'s machine, halted af… | carried: BR-A50 |
| 67 | dr0m | §12 | The one where `(triage 1)` lets `triage` rework after `screening` failed its first task during `digger`'s consultation 1: `triage`'s second task makes the consultation… | carried: BR-A51 |
| 68 | dr0m | §12 | The one where `screening`'s failure failed the job on 22 November with `digger`'s consultation 1 halted, its task WIP, and the job is released again on 23 November wit… | carried: BR-A51 |
| 69 | dr0m | §12 | The one where `scout` is addressed to `triage.not-known-yet`, which holds no operation, `screening` fails `triage`'s first task during `scout`'s consultation 1 under `… | carried: BR-A51 |
| 70 | dr0m | §13 | The one where the process died during consultation 3 of `watcher`, addressed to `triage.investigation`, Ola rewords `screen`, upstream of `investigation`, and releases… | carried: BR-A46 |
| 71 | dr0m | §13 | The one where `watcher` and `digger` each had a revise accepted when the process died, and `watcher`'s, appended as revision 2, rewords an instance upstream of the wor… | carried: BR-A46 |
| 72 | dr0m | §13 | The one where the process died during consultation 3 of `watcher`, addressed to `triage.investigation`, on 22 November, and on 23 November Ola rewords only `investigat… | carried: BR-A46; BR-A6 |
| 73 | dr0m | §14 | The one where the process died on 22 November during `digger`'s consultation 1, made in `investigation`'s second task under `(triage.investigation 1)`, and on 23 Novem… | carried: BR-A46 |
| 74 | dr0m | §15 | The one where the process died during consultation 3 of `watcher`, addressed to `triage.investigation`, each of its consultations made in `investigation`'s first task,… | carried: BR-A48 |
| 75 | dr0m | §16 | The one where `watcher` is addressed to `triage.investigation` under `(watcher 2)` and Ola releases job "triage-1" on 22 November at 22:00; in consultation 1, `watcher… | carried: BR-A47 |
| 76 | dr0m | §17 | The one where that job is released again on 23 November at 08:00 still under `(watcher 2)` instead: no consultation 2 is made, consultation 1's failure is taken again,… | carried: BR-A47 |
| 77 | 1464 | §1 | The one where `(define-facility bare)` holds no resources, no resident planner and no production plans. | carried: IO-B1; PP variation 1 |
| 78 | 1464 | §4 | The one where a secret's source holds a credential written as text, in place of where a value is read from. | carried: DD-B1 violations; PP 1b |
| 79 | 1464 | §8 | The one where `(define-facility overnight #:resident-planner (screen-machine))` is refused for naming the machine `screen-machine`. | carried: IO-B1 |
| 80 | 1464 | §9 | The one where `(define-facility overnight #:production-plans [triage])` is refused for naming the process plan `triage`. | carried: IO-B1 |
| 81 | abnm | §2 | The one where `(triage.screen (capability cheap-screening haiku))` allocates `haiku` to `cheap-screening` within `screen`. | carried: IO-B2 |
| 82 | abnm | §3 | The one where `#:interlocks [(tokens 100)]` is refused. | carried: DD-B2 violations |
| 83 | abnm | §8 | The one where `#:process-plan triag`, in a module defining only `triage`, is refused. | carried: DD-B2 violations |
| 84 | bj0q | §1 | The one where `triage` answers `'(triage triage.investigate triage.investigate.screen triage.screen-work triage.screen-work.cited triage.extraction triage.collate)`, a… | carried: BR-B4 |
| 85 | bj0q | §2 | The one where `(triage.screen-work tokens 500000)` addresses `screen-work` in `triage`, and `(screen-work tokens 500000)` reaches nothing. | carried: DD-B3 violations; IO-B2 |
| 86 | bj0q | §3 | The one where `(triage.screen-work tokens 500000)` bounds the 200 papers the `map` in `triage` works over, between them. | carried: BR-B5 |
| 87 | bj0q | §4 | The one where `(triage.screen-work[143] tokens 500)` is refused: an interlock reaches no one element, pass or attempt. | carried: BR-B5; DD-B3 violations |
| 88 | bj0q | §5 | The one where `investigation` and `(investigation #:as backup)` stand beside each other in a `fan-out` in `triage`: `(triage.investigation tokens 50000)` bounds `triag… | carried: BR-B5 |
| 89 | bj0q | §6 | The one where `(triage tokens 2000000)` bounds the night's work, and `(watcher tokens 30000)` bounds the resident planner `watcher`. | carried: BR-B6 |
| 90 | bj0q | §7 | The one where `watcher` reaches the resident planner `watcher`, and `watcher.watching.watch-work` reaches `watch-work` within `watching`, the planner's workcell. | carried: BR-B7 |
| 91 | bj0q | §8 | The one where `triage.asking.screen.screen` reaches nothing, `screen` being the machine in the workstation `screen`'s primary role, and `triage.asking.screen` reaches … | carried: BR-B4 |
| 92 | bj0q | §8 | The one where `triage.screen-work.cited.stone-cited-work` reaches nothing, and `triage.screen-work.cited` reaches the LLM inspector `cited`, both machines within it in… | carried: BR-B4 |
| 93 | bj0q | §9 | The one where an interlock addressed to `triage.investigaton` is refused. | carried: UI-yx5b notes (address only: the note reads "found: triage.investigaton, for an allocation", the example is an interlock) |
| 94 | bj0q | §9 | The one where an allocation addressed to `watcher`, the resident planner the production plan addresses, is refused. | carried: BR-B7 |
| 95 | bj0q | §10 | The one where an interlock addressed to `triage.nowhere` is refused where the production plan is written, and one addressed to `watcher.watching.watch-wrk` only at rel… | carried: BR-B1 |
| 96 | 77s9 | §1 | The one where `answering` is allocated `mock` at `putting-the-question` and `elsewhere` at the plan's outermost workcell: the machine within `putting-the-question` is … | carried: BR-B8 |
| 97 | 77s9 | §3 | The one where `cheap-screening` is allocated `llama` then `haiku`, and `llama` times out: the call goes to `haiku`. | carried: BR-B9 |
| 98 | 77s9 | §6 | The one where a model call and a device call allocated one pool at `#:max-concurrent 1` are never two in flight. | carried: BR-B3 |
| 99 | 77s9 | §7 | The one where `cheap-screening` is allocated only at `investigate`, and `screen`, which requires it, stands outside `investigate`. | carried: BR-B10 |
| 100 | 77s9 | §9 | The one where `(triage.investigate (capability cheap-screening llama))` and `(triage.investigate (capability cheap-screening haiku))` are refused. | **not carried** (b) |
| 101 | gevc | §1 | The one where `extraction` may rework four times, and `investigation` twice | carried: DD-B5; IO-B2 |
| 102 | gevc | §2 | The one where `(triage.extraction 4)` gives 4 to `extraction`, and `(triage 2)` gives 2 to `triage` and nothing to `screen-work` within it. | carried: BR-B11 |
| 103 | gevc | §3 | The one where a production plan written without `#:max-rework` reworks nothing. | carried: BR-B11 |
| 104 | gevc | §3 | The one where `(triage 2)` is the only max rework, and `screen-work`'s first failed attempt fails `screen-work`. | carried: BR-B11 |
| 105 | gevc | §4 | The one where `(triage.extraction 2)` lets `extraction` run three tasks: a first task and two reworks of it; a third rework does not start. | carried: BR-B12 |
| 106 | gevc | §4 | The one where `(triage.investigation 2)` is addressed to `investigation`, the workcell a `loop` in `triage` runs, and the `loop` runs it a forty-first pass when its ex… | carried: BR-B12 |
| 107 | gevc | §5 | The one where `(triage.screen-work.cited 1)` lets `cited` rework once, `stone-cited-work` and `stone-cited-structure-output` both starting afresh, and no address reach… | carried: BR-B13 |
| 108 | gevc | §6 | The one where `(triage 2)` leaves `watching`, the resident planner `watcher`'s workcell, at a max rework of 0, and `(watcher 1)` gives it 1. | carried: BR-B14 |
| 109 | gevc | §7 | The one where `watcher` is addressed to `triage` and `(watcher #:as dig-watcher)` to `triage.digging`, and `(watcher 1)` lets `watcher`'s `watching` rework once and le… | carried: BR-B14 |
| 110 | gevc | §8 | The one where `(triage 1.5)` is refused. | carried: DD-B5 violations |
| 111 | gevc | §9 | The one where `(watcher 1)` and `(watcher 2)` are refused at release. | carried: BR-B1 |
| 112 | gevc | §10 | The one where `(triage.extraction 4)` and `(triage.extraction 2)` are refused where the production plan is written. | carried: BR-B1 |
| 113 | gevc | §11 | The one where `extraction` fails the job at a max rework of 0, and, released again with `(triage.extraction 1)`, is reworked once, its second task standing within `tri… | carried: BR-B15 |
| 114 | gevc | §11 | The one where `extraction` fails the job in its third task with `(triage.extraction 2)` spent, its allocation naming no fallback, and, released again with `(triage.ext… | carried: BR-B15 |
| 115 | gevc | §11 | The one where `extraction` fails the job in its fourth task, its max rework of 1 spent on `haiku` and again under its allocation's fallback, `sonnet`, and, released ag… | carried: BR-B15 |
| 116 | gevc | §11 | The one where `extraction`'s count is spent under the new release too, `(triage 1)` is addressed, and the failure reported to `triage` starts `triage`'s second task. | carried: BR-B15 |
| 117 | gevc | §12 | The one where the process died with `extraction`'s second task WIP, its last under `(triage.extraction 1)` on `haiku`, and, released again unchanged, that task resumes… | carried: BR-B15 |
| 118 | gevc | §13 | The one where Ola's `extraction`, under `(triage.extraction 1)`, fails its tasks 1 and 2 on `haiku` and its task 3 on `sonnet` on 22 November, task 4 is cycling on `so… | carried: BR-B16 |
| 119 | r72t | §1 | The one where `strong-extraction` is served by `haiku` within `extraction`, and by `sonnet` then `opus` under the fallback | carried: IO-B2; DD-B4; BR-B17 |
| 120 | r72t | §1 | The one where the facility's allocation for its resident planner names a fallback the same way | carried: BR-B28; IO-B1 |
| 121 | r72t | §2 | The one where `extraction`'s max rework is 2: its first three tasks are served by `haiku`, and its fourth begins under the fallback. | carried: BR-B28 |
| 122 | r72t | §2 | The one where no max rework is addressed to `extraction`: its first task fails, and its second begins under the fallback. | carried: BR-B28 |
| 123 | r72t | §2 | The one where the allocation is addressed to `triage`, the outermost workcell, and no max rework is addressed to it: the first failure to reach `triage` starts the who… | carried: BR-B28 |
| 124 | r72t | §2 | The one where `gathering`, in `review`'s primary role, fails with `(triage.review.gathering 2)` spent, and the allocation addressed to `triage.review.gathering` names … | carried: BR-B28 |
| 125 | r72t | §3 | The one where `watching`, `watcher`'s workstation, fails at a max rework of 1 under `(watcher 1)`: `watching`'s first two tasks in the consultation are served by `sonn… | carried: BR-B28 |
| 126 | r72t | §4 | The one where `extract` requires `strong-extraction`, its calls in `extraction`'s fourth task go to `sonnet`, and to `opus` where `sonnet` comes back with no answer. | carried: BR-B17 |
| 127 | r72t | §5 | The one where `cheap-screening` is allocated `llama` at `triage.extraction.screen`, and `screen`'s calls go to `llama` while `extraction` runs under the fallback of `t… | carried: BR-B18 |
| 128 | r72t | §6 | The one where `extraction`'s max rework is 2: three tasks served by `haiku`, then three under the fallback, six in all. | carried: BR-B19 |
| 129 | r72t | §7 | The one where `(map extraction papers)` runs over 200 papers: paper 17's `extraction` runs its fourth task under the fallback, and paper 18's first task is served by `… | carried: BR-B20 |
| 130 | r72t | §7 | The one where `extraction` is in `audit`'s primary role, ran under the fallback in `audit`'s first task, and its first task within `audit`'s second task is served by `… | carried: BR-B20 |
| 131 | r72t | §7 | The one where `watching`, the resident planner `watcher`'s workcell, spent `(watcher 1)` in its twelfth consultation and ran under `opus`: its first task in the thirte… | carried: BR-B20 |
| 132 | r72t | §8 | The one where the process died in `extraction`'s fifth task at a max rework of 2, released again unchanged: the task resumes with its calls served by `sonnet`. | carried: BR-B21 |
| 133 | r72t | §8 | The one where `extraction` failed the job in its fourth task, under `sonnet` at a max rework of 1, and is released again with `(triage.extraction 2)`: its fifth task i… | carried: BR-B21 |
| 134 | r72t | §8 | The one where Ola's job "triage-7" died on 22 November at 22:35 with `extraction`'s third task WIP, begun on `haiku` under `(triage.extraction 2)`, and is released aga… | carried: BR-B21; BR-B16 |
| 135 | r72t | §9 | The one where `(investigation #:as backup)`, in its fourth task under `sonnet` at a max rework of 2, becomes `(investigation #:as second-opinion)`, the production plan… | carried: BR-B22 |
| 136 | r72t | §10 | The one where `extraction`'s max rework is 2 and its sixth task fails: the failure goes to the workcell enclosing `extraction`. | carried: BR-B28 |
| 137 | r72t | §11 | The one where `(triage.extraction (capability strong-extraction haiku))` names no fallback, and `extraction`'s third task's failure goes to the workcell enclosing it. | carried: BR-B28 |
| 138 | r72t | §12 | The one where `extract`'s first cycle entry in `extraction`'s fourth task says it began under the fallback, and each `cost` entry of that task names `sonnet` . | carried: BR-B23 |
| 139 | r72t | §13 | The one where `(triage (capability strong-extraction haiku #:fallback sonet))` is refused, the facility declaring `sonnet`. | carried: DD-B4 violations |
| 140 | r72t | §14 | The one where `(triage (capability strong-extraction haiku #:fallback anthropic))` is refused, `anthropic` being a pool. | carried: DD-B4 violations |
| 141 | r72t | §15 | The one where `(triage (device fetch-pdf anthropic #:fallback local))` is refused. | carried: DD-B4 violations |
| 142 | r72t | §16 | The one where `(triage (capability strong-extraction haiku #:fallback))` is refused. | carried: DD-B4 violations |
| 143 | r72t | §17 | The one where `(triage (capability strong-extraction haiku #:fallback sonnet #:fallback opus))` is refused. | **not carried** (b) |
| 144 | 9fqg | §1 | The one where `(release "walk-facility.rkt" 'walk-shop 'walking "walk-1")` releases `walk-1` from `walking`. | carried: IO-B3; BR-B25 |
| 145 | 9fqg | §7 | The one where Ola's production plan holds `(triage.screen (capability cheap-screening haiku))` and `(triage.screen 1)`, she releases job "triage-1" on 23 November at 0… | carried: DD-B7 (as comments on two fields) |
| 146 | 9fqg | §15 | The one where a breach holds the job, and `release-wait` raises . | carried: 4cwz *a; UI-ejqh notes |
| 147 | n8xj | §3 | The one where job `"triage-1"` is released with `#:revise-plan #t` and `#:revision-reason "loosen the screening threshold"` after `plan.rkt` was edited: revision 1's e… | carried: BR-B27 |
| 148 | n8xj | §6 | The one where revision 1 adds `dedupe` between `screen` and `extract`, `extract` still reading `screen`'s part: the diff reads `new work triage: its definition changed… | carried: IO-B4 |
| 149 | n8xj | §6 | The one where revision 0 is appended, and its diff lists each instance of the plan as `new work: added by the revision`. | carried: IO-B4 |
| 150 | n8xj | §7 | The one where `(investigation #:as backup)` becomes `(investigation #:as second-opinion)`: the entry's `tasks-matched-to-instances` holds `triage.second-opinion` with … | carried: IO-B4 |
| 151 | n8xj | §7 | The one where revision 0 is appended, and the entry's `tasks-matched-to-instances` is the empty object. | carried: IO-B4 |
| 152 | b7cc | §1 | The one where `(triage.investigate tokens 400000 trusted-max-tokens)` bounds the tokens spent within `investigate` at 400000, judged by the breach check `trusted-max-t… | carried: IO-C1 |
| 153 | b7cc | §5 | The one where `(triage.screen-work tokens 500000)` bounds the 200 papers a `map` screens at 500000 tokens between them, and the job holds when paper 143's cycle takes … | carried: BR-C1 |
| 154 | b7cc | §5 | The one where `(triage.screen-paper.check-citations tokens 30)` bounds `check-citations` within the `screen-paper` a `map` runs over three papers, and the job holds wh… | carried: BR-C1 |
| 155 | b7cc | §5 | The one where `(triage.investigation tokens 50000)` bounds `triage.investigation` at 50000 tokens, and `triage.backup`, the second instance of the same definition, not… | carried: BR-C1 |
| 156 | b7cc | §6 | The one where `(triage tokens 2000000)` bounds the night's screening and extraction, and `watcher`'s consultations draw on `(watcher tokens 30000)` alone. | carried: BR-C2 |
| 157 | b7cc | §7 | The one where `extract`'s third cycle takes `triage` to 450 tokens, past `(triage tokens 400)`, and `extract` halts at that checkpoint with three cycles journalled. | carried: BR-C3 |
| 158 | b7cc | §8 | The one where `(triage revisions 1)` stands, the planner's second revision is appended, and the job holds before anything under revision 2 starts. | carried: BR-C4 |
| 159 | b7cc | §8 | The one where `(watcher revisions 1)` stands, `watcher`'s first revise is refused and its second is appended as revision 1: the reading carries `revisions` 2, `revisio… | carried: BR-C4 |
| 160 | b7cc | §9 | The one where `asker` spent 20 tokens on each of three papers, the job is released again, and before anything starts a subscriber receives 20 at each paper's `asker`, … | carried: BR-C6 |
| 161 | b7cc | §10 | The one where `extract` spent 9,400 tokens within `investigate` and faulted, and the job is released again: before anything starts, `triage.investigate`'s running tota… | carried: BR-C5 |
| 162 | b7cc | §10 | The one where the job was held at 400213 tokens against a limit of 400000, is released again under the same limit, and holds again before any call is made. | carried: BR-C5 |
| 163 | b7cc | §11 | The one where `at-ninety-per-cent` answers false once `investigate` has spent 360000 of its 400000 tokens | carried: BR-C7 |
| 164 | b7cc | §11 | The one where `fewer-unreported-than` answers false once the unreported calls at its workcell reach its limit, however few tokens were reported. | carried: BR-C7 |
| 165 | b7cc | §11 | The one where `scrap-under` answers false once the tokens `investigate` spent on scrap reach its limit, however many it spent in all | carried: BR-C7 |
| 166 | b7cc | §12 | The one where `(triage tokens 400000)` stands, and the job carries on at 400000 and breaches at 400213. | carried: BR-C8 |
| 167 | b7cc | §12 | The one where `(triage.extraction tokens 2000)` stands, `extraction` has spent 2,200 tokens, 1,200 of them scrap, and the interlock breaches on the 2,200 its `tokens` … | carried: BR-C8 |
| 168 | b7cc | §13 | The one where the interlock on `triage.investigate` breaches, and `screen`, running outside `investigate`, halts at its next checkpoint . | carried: BR-C9 |
| 169 | b7cc | §15 | The one where `triage.extraction` fails and the interlock on tokens for `triage.investigate` breaches in one release: Stone journals the breach, the hold and the failu… | carried: BR-C11 |
| 170 | b7cc | §15 | The one where `watcher`'s revise is refused under `(watcher revisions 0)` and `(watcher 0)`: Stone appends the refused-revise entry, journals the breach and holds the … | carried: BR-C11 |
| 171 | b7cc | §18 | The one where `(triage.screen-work tokens 500000)` bounds a `map` of 200 papers worked three at a time, paper 143's cycle takes the total to 500200, papers 144 and 145… | carried: BR-C13 |
| 172 | b7cc | §18 | The one where `watcher`'s revision is appended at a release and breaches `(watcher revisions 0)`, the release's check before anything starts finds it breached still, a… | carried: BR-C13 |
| 173 | b7cc | §18 | The one where the job was held at 400213 tokens, is released again under the same limit, and that release journals a breach of its own. | carried: BR-C13 |
| 174 | hvf9 | §1 | The one where `screen`, the workcell `(filter screen papers)` runs, fails its last task with its max rework spent and its allocation naming no fallback, no workcell en… | carried: BR-C14; BR-C10 |
| 175 | hvf9 | §3 | The one where `watcher`'s revise is refused once its max revise of 0 is reached, and the job fails. | carried: BR-C14 |
| 176 | hvf9 | §5 | The one where `extract` fails on paper 77 in `extraction`'s third attempt, and the `fail` entry carries `triage#1.extraction[77]#3.extract-work#1.extract`. | carried: BR-C39 |
| 177 | hvf9 | §5 | The one where `extraction`'s inspector rejects its third attempt with the max rework spent, no machine having failed, and the `fail` entry carries `triage#1.extraction… | carried: BR-C39 |
| 178 | hvf9 | §6 | The one where the `map` in `triage` is given one paper where it needs a list, and the `fail` entry carries `triage` and `the map over triage.retrieve`. | carried: BR-C40 |
| 179 | hvf9 | §9 | The one where `extraction`'s inspector rejects its last attempt with "no sample size": the rejection is in the as-built, and the failure is in the `fail` entry. | carried: BR-C16 |
| 180 | hvf9 | §9 | The one where `collect` succeeds and `source` fails in `gathering`'s last task: `collect`'s result is in the as-built, and `gathering`'s last task has no entry. | carried: BR-C16 |
| 181 | hvf9 | §10 | The one where `triage.extraction` fails and the interlock on tokens for `triage.investigate` breaches in one release, and the job ends failed. | carried: BR-C11 |
| 182 | hvf9 | §11 | The one where Ola's `triage` holds `(fan-out screen extract)`, her production plan addresses no max rework and writes `(triage tokens 5000 scrap-below-300)`, `scrap-be… | carried: BR-C17 |
| 183 | hvf9 | §11 | The one where that job is released again on 23 November at 08:00 with only the limit raised to 6000: the fold lays the plan over the job log and finds that no rework f… | carried: BR-C17 |
| 184 | hvf9 | §11 | The one where that job is released again on 23 November at 08:00 with `(triage 1)` instead: the fold lays the plan over the job log and finds that a rework of `triage`… | carried: BR-C17 |
| 185 | hvf9 | §11 | The one where `extraction`'s inspector rejects its third attempt with the max rework spent, no machine having failed, and the `fail` entry names `triage#1.extraction[7… | carried: BR-C17 |
| 186 | hvf9 | §11 | The one where `collect` succeeds and `source` fails in `gathering`'s last task, and the failure fails the job: `source`'s task is scrap, `collect`'s spend stays as-bui… | carried: BR-C17 |
| 187 | hvf9 | §11 | The one where `watch-machine`, in `watch-work` in `watcher`'s workcell `watching`, fails in the first consultation, the job fails, and the `fail` entry's `planner-addr… | carried: BR-C17 |
| 188 | hvf9 | §11 | The one where `watcher`'s third revise in consultation 1 is refused at `(watcher 2)`, and the `fail` entry names the consultation, `watcher#1.watching[1]` : the consul… | carried: BR-C17 |
| 189 | j0rp | §1 | The one where `screen`, in `screen-work` of the plan `triage`, raises `"car: contract violation"` in cycle 1, and the operator reads that message naming `triage#1.scre… | carried: BR-C18 |
| 190 | j0rp | §2 | The one where a machine Stone writes within a structured LLM machine faults, and the entry carries `triage#1.screen-work[143]#1.cited#1.stone-cited-work` while the mes… | carried: BR-C19 |
| 191 | j0rp | §3 | The one where `screen` faults on 3 November at 22:05, the release ends with job "triage-1" failed, and Ola, having fixed `screen`, releases it again. | carried: BR-C11 |
| 192 | j0rp | §3 | The one where the interlock on `investigate` breaches at 23:40 and `screen`, outside `investigate`, faults before it halts: the release ends with "triage-1" failed, an… | carried: BR-C11 |
| 193 | f3aw | §4 | The one where `fetch-pdf` ignores the break: at five seconds it is ended, and the place it held in its pool is not given back. | carried: BR-C20 |
| 194 | f3aw | §6 | The one where `fetch-pdf` for 10.1/a has finished and `fetch-pdf` for 10.1/b is still running: the cycle that called both is not journalled, and the cost of 10.1/a is. | carried: BR-C21 |
| 195 | fsw5 | §1 | The one where job `triage-1`, begun on 21 August 2026 at 22:55:08 UTC, is kept in `journals/triage-1-20260821T225508Z`, and every later release of it writes there. | carried: BR-C23 |
| 196 | fsw5 | §4 | The one where `triage-1`'s hold is the line `{"entry":"hold","job":"triage-1","timestamp":"2026-08-21T23:40:12Z","workcell":"triage"}`. | carried: IO-C4 |
| 197 | fsw5 | §5 | The one where `triage-1` is held at paper 180 and released again the next morning: the second release's entries follow the first's, its release entry first. | carried: BR-C25 |
| 198 | fsw5 | §12 | The one where `collate` reads `(map screen papers)` over three papers, and its result entry carries the task ids of the three `screen` tasks. | carried: BR-C29 |
| 199 | fsw5 | §13 | The one where `screen`'s result entry carries `screen`, the result entry of `(workcell investigation #:goal "the lead confirmed" (sequence screen verify))` carries `in… | carried: BR-C37 |
| 200 | fsw5 | §13 | The one where `(investigation #:as backup)` is placed, and its result entry carries `investigation` as its `instance` and `triage.backup` as its `address`. | carried: BR-C37 |
| 201 | fsw5 | §15 | The one where `(triage.investigate tokens 400000)` breaches, and the entry's `workcell` is `triage.investigate`; where `(triage tokens 400000)` breaches, it is `triage`. | carried: IO-C4 |
| 202 | fsw5 | §20 | The one where `watch-machine`'s cycle entry in `watcher`'s third consultation, each made in the one task of the workcell `watcher` is addressed to, carries the `planne… | carried: BR-C38 |
| 203 | fsw5 | §22 | The one where `watch-machine`, in `watch-work` in `watcher`'s workcell `watching`, fails in the first consultation, and the `fail` entry's `planner-address` is `watche… | carried: BR-C39; BR-C17 |
| 204 | fsw5 | §22 | The one where `watch-work`'s inspection rejects its last attempt with the max rework spent, no machine having failed, and the `fail` entry's `planner-address` is `watc… | carried: BR-C39 |
| 205 | fsw5 | §22 | The one where `watcher`'s third revise in consultation 1 is refused at `(watcher 2)`, and the `fail` entry's `planner-address` is `watcher#1.watching[1]`. | carried: BR-C39 |
| 206 | fsw5 | §23 | The one where `screen`'s third cycle on the second paper carries its task id and the task address `triage#1.screen-work[2]#1.screen`, and so does the cost entry of eac… | carried: BR-C27 |
| 207 | fsw5 | §24 | The one where `dig` is cycling within `backup` when revision 1 writes `(investigation #:as second-opinion)` in its place: its cycles before carry `triage.backup.dig.di… | carried: BR-C27 |
| 208 | fsw5 | §25 | The one where `screen` halts on paper 2 and is restored at the next release: its cycles before and after the hold carry one task id, and its rework on the same paper c… | carried: BR-C28 |
| 209 | fsw5 | §26 | The one where `watcher`, addressed to `triage.investigate`, breaches `(watcher tokens 30)`, and the entry carries `watcher` as its `planner` and `triage.investigate` a… | carried: BR-C38 |
| 210 | fsw5 | §27 | The one where Ola's `(sequence screen extraction report)` runs, `screen` as task `t-01`, and `extraction` starts as task `t-02` reading nothing: its edge entry is the … | carried: BR-C29 |
| 211 | fsw5 | §27 | The one where `collate` reads `(map screen papers)` over three papers: it has three edge entries, one to each `screen` task, and its result entry carries the same thre… | carried: BR-C29 |
| 212 | 71tc | §1 | The one where job `triage-1` is released, and a subscriber receives `stone-release-started` naming `triage-1` before the release opens the job's journal. | **not carried** (a) |
| 213 | 71tc | §2 | The one where `screen`'s third cycle is journalled, and a subscriber receives its cycle entry on `stone-cycle`. | carried: BR-C30 |
| 214 | 71tc | §3 | The one where a subscriber and `jq` reading `log.jsonl` read `screen`'s cost entry as the same object. | carried: BR-C30 |
| 215 | 71tc | §4 | The one where `triage-1` is released again with the revision reason its last revising release gave, and a subscriber receives `stone-warning` carrying . | carried: BR-C41 |
| 216 | 71tc | §5 | The one where `screen`, within `screen-work` within `triage`, reaches a checkpoint, and a subscriber receives running totals for `screen`, for `screen-work` and for `t… | carried: BR-C31 |
| 217 | 71tc | §6 | The one where `watch-machine`, within the resident planner `watcher`'s workstation `watching`, reaches a checkpoint, and running totals are published for `watcher` and… | carried: BR-C32 |
| 218 | 71tc | §7 | The one where `asker` reaches a checkpoint on the second of three papers, and its machine's total carries `machine` `asker-machine`, its task id, and `address` `asking… | carried: IO-C6 |
| 219 | 71tc | §7 | The one where the `map` in `triage` screens 200 papers with one machine, and the 200 running totals it publishes each carry the task id of the paper they total, so a s… | **not carried** (b) |
| 220 | 71tc | §7 | The one where `triage`'s total carries `workcell` `triage` and `address` `triage`, and holds the spend on scrap as `tokens-scrap`, as the total of each workcell around… | carried: IO-C6 (the address pair only; "as the total of each workcell around that scrap does" is not there) |
| 221 | 71tc | §7 | The one where `extract`'s interrupted call spent 1,200 tokens, which are scrap, and its second performance 1,000, and `triage.extraction`'s total carries `tokens` 2,20… | carried: IO-C6 |
| 222 | 71tc | §8 | The one where another release holds `triage-1`'s journal open, so this release cannot journal its start, and a subscriber receives `stone-release-started`, then `stone… | carried: 4cwz 3b |
| 223 | 71tc | §11 | The one where a subscriber's dashboard server is down from 23:10 to 23:20 while `triage-1` publishes 3,000 events, and at 23:20 the subscriber takes the first 1,024 of… | carried: BR-C34 |
| 224 | 71tc | §13 | The one where a subscriber writing to a dashboard raises on every event, and the job completes as it would with no subscriber. | carried: BR-C36 |
| 225 | 71tc | §15 | The one where job `misheard-1`'s production plan writes a subscriber as `(subscriber 42 '())`, the release is refused with and the sample console hears nothing. | carried: subs 1a |
| 226 | 71tc | §16 | The one where `triage-1`'s production plan writes `#:subscribers [(dashboard "https://dash.local")]`, the dashboard server is down, and Stone runs `triage-1` without `… | **not carried** (a) |
| 227 | 71tc | §17 | The one where `screen` reaches a checkpoint on paper 143 of the 200 a `map` in `triage` screens, that paper has spent 2600 tokens and the 143 so far 500200 between the… | carried: BR-C31 |
| 228 | 71tc | §17 | The one where `check-citations` stands within the `screen-paper` a `map` runs over three papers, and a subscriber receives their total at `triage.screen-paper.check-ci… | carried: BR-C31 |
| 229 | 71tc | §18 | The one where `screen`, within `screen-work` within `triage`, reports a success after a last cycle that took its spend to 2,600 tokens: at that cycle's checkpoint `scr… | carried: BR-C33 |
