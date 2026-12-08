# recs-code-review: how recs-requesting-code-review and recs-receiving-code-review should change

Files analysed:

- `skills/recs-requesting-code-review/SKILL.md` (120 lines)
- `skills/recs-requesting-code-review/code-reviewer.md` (176 lines), the reviewer's prompt template
- `skills/recs-receiving-code-review/SKILL.md` (244 lines)
- `.claude/agents/recs-code-reviewer.md` (51 lines), the agent type the requesting skill dispatches. It is not under `skills/`.
- Read for context, not analysed: the installed copies under `.claude/skills/recs-{requesting,receiving}-code-review/`, which add a "Temporary: where the records are" section; `skills/recs-subagent-driven-development/code-quality-reviewer-prompt.md`, which dispatches the same template.

Neither skill cites a single record today. The one identifier either skill uses is a made-up example (see a1).

## Use cases reified, and the records the skills must rest on

Both skills reify one use case, `UC-114: Reify a change to the system`, at the steps where the agent checks and shows the reification:

- §6: the agent carries out the plan in the project's reification modalities, checking each step against the records it cites. Review is a check of a step, so recs-requesting-code-review reifies the checking half of §6.
- §6a, §6a1: a check fails, and the agent finds the cause before changing the reification. recs-receiving-code-review's "verify before implementing" reifies this.
- §6b, §6b1, §6b2: carrying out the plan turns up a decision no record holds. The agent asks the record keeper through `UC-104: Answer a question the agent raises`, and the record keeper changes the standing records through `UC-88: Change the standing records`. A review finding that a record is wrong, or that no record holds the case, takes this path.
- §7: the agent shows the record keeper the reification and how it was checked. The reviewer's report is part of the "how it was checked".
- §4 and the success guarantee: the reification "cites no record the change superseded or retired". Interest i3 adds that each citation in the reification names a standing record. A reviewer is the natural place to check this.
- The minimal guarantee: "no change to the reification rests on a record that does not stand".

The records the skills must rest on, all opened with `show`:

- `BR-61: Only standing records count in a decision`. UC-114 cites it at §5 and §6.
- `ADR-88: A plan keeps the citations it was written with`. A plan may cite a withdrawn record, and its reader follows that record's status to its successor.
- `BR-65: Withdrawn records, abandoned records and plans hold no invalidated sentence`
- `ADR-119: The code reification skills are a prototype adapted from superpowers`. "requesting and receiving code review" are in its Decision, and its Consequences say how a prototype skill serves its use case's steps "stands in no record".
- `ADR-120: Keep the order of the skills in a skill flow beside them`. Each edge cites the use case step it reifies. `skills/skill-flow.dot` was never written (rework.org, Improvements).
- `ADR-89: The agent speaks in the ubiquitous language`, `BR-62: A concept goes by one term`, `BR-64: New terms wait for the record keeper's agreement`, `BR-83: Words their bounded context already has are not offered as candidates`
- `UC-104: Answer a question the agent raises`, `UI-38: The reply that brings the record keeper a question`, `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then`, `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line`, `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`
- `UC-88: Change the standing records`, which calls `UC-106: Create a proposal` and `UC-92: Review a proposal`; the route by which a reviewer-found record error reaches the records.
- Terms: `UL-6: Record keeper` (Record management), `UL-81: Reification` (Record reification), `UL-80: Citation` (Record management), `UL-52: Standing record` (Record management), `UL-54: Sweep` (Record management). "Sweep" still stands, so it is not an old word.

No record holds the comment rule or the one-writer rule. Both live in AGENTS.md "How to work on the reification" and in `rework-material/agents-md-moved.md` (see d).

## Changes

### (a) Stale record citations and old identifiers

a1. **`recs-receiving-code-review/SKILL.md:123` and `:224`**
- Now: the skill gives `ADR-12: One connection per client` as the example of a record a reviewer's suggestion conflicts with.
- Records: `ADR-12` is a real identifier. In the store it is `ADR-12: Identify a record by the date it was drafted and four random characters`, which is superseded. The records' own examples use a prefix no category has: `EX-8` in `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line` and `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`, and `X-8` in AGENTS.md.
- Change: rewrite the example with an `EX-`/`X-` identifier, so an agent never takes it for a standing record.

a2. **All four files: no record cited at all**
- Now: neither skill nor the template names the use case it serves.
- Records: `ADR-120: Keep the order of the skills in a skill flow beside them` wants each load, hand-off and delegate edge to cite the use case step it reifies. The skill text itself is not required to cite.
- Change: none to the skill text. When the skill flow is written, give it these edges:
  - recs-requesting-code-review delegates to code-reviewer.md, citing `UC-114 §6: Reify a change to the system`.
  - The hand-off to recs-receiving-code-review cites `UC-114 §6a: Reify a change to the system`.

### (b) Old forms and words

b1. **receiving SKILL.md, 13 places (lines 52, 61, 83, 84, 87, 99, 122, 123, 130, 150, 198, 224, 229): "your human partner"**
- Records: `UL-6: Record keeper` (Record management) is "the person or team who directs a project's record changes". UC-114's actor is the record keeper. `BR-62: A concept goes by one term`.
- Change: say "record keeper" throughout. The table at :198 and the one at :199 then say the same person, as they should.

b2. **requesting SKILL.md:41 `{WHAT_WAS_IMPLEMENTED}`, :3 "implementing major features", :18 "After completing major feature"; code-reviewer.md:12, :18 "What Was Implemented", :22 "Requirements/Plan", :47 "Spec and records", :90 "Missing requirements"; agent definition :8, :16 "planned functionality has been implemented"**
- Records: the work is the reification (`UL-81: Reification` (Record reification)). "Feature" is a retired category: `DD-40` says a proposed record's category is never a feature or a user workflow. "Requirement" was the EARS feature's sentence.
- Change: name what is reviewed as the reification of a plan step, and what it is checked against as "the plan step and the records it cites". Drop "spec", "requirements" and "major feature".
- The placeholders `{WHAT_WAS_IMPLEMENTED}` and `{PLAN_OR_REQUIREMENTS}` are renamed with them. They are shared with `recs-subagent-driven-development/code-quality-reviewer-prompt.md`, so both change together.
- "Implement" in the generic sense ("implement a fix") may stay. Whether it does is a finding, F3.

b3. **code-reviewer.md:50–51 "Where the project catalogs exact user-facing text", :87 "cataloged text that drifts from its record", :116 "Check cataloged text against the record itself", :139–144 and :173, the example "Cataloged text drifts from its record"**
- Records: the message catalog is gone. The exact wording a person sees is held by a UI record (rework.org, "Placement between UI and SG": "the exact wording each shows. A screen is a UI record"; see `UI-31` to `UI-38` in this project). A business rule's example cites the UI record that holds the message (rework.org, "Cite, never restate").
- Change: say "the exact wording a UI record holds". The example's catalog record becomes a UI record.
- Add the AGENTS.md rule that where code refuses on a business rule, the business rule is cited, not only the UI record that gives the wording.

b4. **code-reviewer.md:71–72 "Records untouched: No record file modified, except as the record keeper directed?"**
- Records: records are not files. They are in the records store, read with `recs-db` (AGENTS.md "The records store").
- A record change is a proposal that goes through `UC-88: Change the standing records`, and nothing stands before the record keeper agrees (`UC-114: Reify a change to the system`, minimal guarantee). This project also commits its store at `records/store` (AGENTS.md).
- Change: ask whether the range carries any record change other than one the record keeper agreed to, such as a commit touching the store or a proposal file. Drop "record file".

b5. **receiving SKILL.md:30 "'You're absolutely right!' (explicit AGENTS.md violation)"**
- Records: no line in AGENTS.md, and no record, forbids it. The claim is carried over from superpowers.
- Change: drop the parenthesis.

b6. **requesting SKILL.md:38 "Use Task tool with recs-code-reviewer type"**
- Records: `ADR-9: Render each harness's package from capability markers and a harness profile` puts harness tool names behind capability markers.
- Change: name the dispatch as the harness-neutral "dispatch a subagent" capability. Do it when rendering exists; until then this is one item, not a rewrite.

b7. **Agent definition :40 "Suggestions (nice to have)" versus template :92 "Minor (Nice to Have)"**
- Change: use one word for the third severity (`BR-62: A concept goes by one term`, applied to the skill's own words).

b8. **receiving SKILL.md:123, :129 "Cite records by record name"**
- Records: SG-2's rule is that a citation is the record name with every section the sentence means.
- Change: "cite records as `SG-2: A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line` gives". Cite each section a pushback rests on.

### (c) Behaviour the use cases now require that the skills lack

c1. **The reviewer reads the records from the store**
- Where: code-reviewer.md:2–13, the task list.
- Now: "Compare against … the records it cites", with no word on how to read them.
- Records:
  - AGENTS.md, "Records are read through recs-db": "Open a record with `./recs-db show ID` before you … measure code, a test, a plan or a design against it".
  - A subagent knows only its prompt. The installed copy patches this with a temporary section that still says "user workflow" and dated identifiers.
- Change: the template tells the reviewer to open each record the plan step cites with `recs-db show` before measuring the code against it, and to open each record a citation in the diff names. The template points at the project's AGENTS.md for how to reach `recs-db`.
- The reviewer's read-only rule extends to the store: no `propose`, `revise`, `accept`, `abandon`, `retire`.

c2. **The reviewer measures against standing records, not the plan's citations**
- Where: code-reviewer.md:13, :48.
- Now: "Implementation matches the plan task AND the records it cites?"
- Records: `ADR-88 §Consequences: A plan keeps the citations it was written with`.
  - §Consequences: a plan may cite a withdrawn record, and its reader follows the withdrawn record's status to its successor
  - `BR-61: Only standing records count in a decision`
  - `UC-114: Reify a change to the system`, minimal guarantee
- Change: where a plan step cites a record that no longer stands, the reviewer follows `recs-db lineage` to its successor and measures against that. The plan's stale citation is not an issue (`BR-65: Withdrawn records, abandoned records and plans hold no invalidated sentence`). A citation of the withdrawn record in the code or tests is an issue.

c3. **The reviewer checks each citation in the reification names a standing record, at the section carrying the claim**
- Where: code-reviewer.md, "Comment discipline" (:59–69).
- Now: nothing checks a citation's target.
- Records: `UC-114 §4: Reify a change to the system`.
  - §4: the agent finds each place in the reification that cites a record the change superseded or retired, or says a term it superseded
  - UC-114's success guarantee: the reification "cites no record the change superseded or retired"
  - UC-114's interest i3: each citation names a standing record
  - The comment rule (AGENTS.md): cite "the section carrying the claim".
- Change: add the check. Running `recs-db show` on each cited identifier in the diff, and confirming it is standing and that the section exists, is a read-only check. It also covers a term the change superseded appearing in identifiers or test names.

c4. **Reviewer feedback that exposes a decision no record holds goes through UC-104**
- Where: receiving SKILL.md:83–84 "IF conflicts with your human partner's prior decisions: Stop and discuss with your human partner first"; :122 "Conflicts with your human partner's architectural decisions"; :130 "Involve your human partner if architectural".
- Records: `UC-114 §6b, §6b1: Reify a change to the system`.
  - §6b: carrying out the plan turns up a decision no record holds
  - §6b1: the agent asks the record keeper for the decision, through `UC-104: Answer a question the agent raises`
  - The question is framed as `UI-38: The reply that brings the record keeper a question` gives. The example is a card as `SG-1: A question card illustrates the rule in the situation as a named case played out in Given, When and Then` gives.
  - `UC-104: Answer a question the agent raises` has the minimal guarantee: act on nothing the question leaves to the record keeper before they answer.
- Change: replace "stop and discuss" with "ask the record keeper through `Answer a question the agent raises`". Frame the question from the use case step the reviewed work is in, down to the business rule the feedback turns on, with one question card. Wait for the answer.
- Where a standing record already settles the point, the pushback cites it, per c6, and no question is asked.

c5. **A reviewer right that a record is wrong leads to a record change, not code**
- Where: receiving SKILL.md:123 "that goes to your human partner as a proposed record change"; :224 "I'll raise a record change with my human partner".
- Records: `UC-114 §6b2: Reify a change to the system`.
  - §6b2: the record keeper changes the standing records with the decision, through `UC-88: Change the standing records`
  - AGENTS.md: a record change goes "only at the record keeper's direction, through `recs-writing-records`". `UC-92: Review a proposal` and `UC-109: Agree to a proposal` decide it.
- Change: say that the agent brings the question (c4), and drafts a proposal through recs-writing-records only once the record keeper directs it. The reification stays on the standing record until the proposal is accepted (`BR-61: Only standing records count in a decision`).

c6. **Pushback and acknowledgements to the record keeper cite per SG-2 and SG-3**
- Where: receiving SKILL.md:114–131, :154–185.
- Records: `SG-3: A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant`.
- Change: one line saying that a reply about review feedback cites each record and section on first reference, with the section's content under it. Change the receiving skill's "Record Conflict" example (:221–225) to that form.

c7. **The review's result reaches the record keeper as "how it was checked"**
- Where: requesting SKILL.md:47–51, "Act on feedback".
- Now: fix and move on. Nothing is shown to the record keeper.
- Records: `UC-114 §7: Reify a change to the system`.
  - §7: the agent shows the record keeper the reification and how it was checked
- Change: the review's verdict, with the records each issue was measured against, is kept for the step-7 report. Recs-verification-before-completion likely owns the showing (finding F2). The requesting skill only needs to say the verdict and its citations are kept.

c8. **Plans never change**
- Where: agent definition :47 "If you identify issues with the original plan itself, recommend plan updates"; :46 "ask the coding agent to review and confirm the changes".
- Records: `ADR-88 §Decision: A plan keeps the citations it was written with`.
  - §Decision: every word and citation in a plan is left as written
  - rework.org, Plans: "A plan is never brought up to date … when a record changes, a new plan is written."
- Change: a reviewer that finds the plan wrong reports it as an issue for the record keeper. If the issue is a record gap, it goes through c4. If a new plan is needed, it is written new. The reviewer never recommends a plan update.

c9. **Terms in feedback: candidates per BR-83**
- Where: receiving SKILL.md:142–152, "Feedback That Coins a Term".
- Now: "Propose the word to your human partner first".
- Records:
  - `UC-104 §3b, §3b1: Answer a question the agent raises`
    - §3b: the records have no word for the situation, or the word is spelled like another term of its bounded context
    - §3b1: the agent brings candidate words built from terms the ubiquitous language already defines
  - `BR-83: Words their bounded context already has are not offered as candidates`
  - `BR-64: New terms wait for the record keeper's agreement`
- Change: say that a reviewer's word for a missing concept is brought to the record keeper through `Answer a question the agent raises`, with candidates, none spelled like a term of its bounded context.

### (d) Text moved out of AGENTS.md that these skills should take

d1. **The comment rule, in full**
- Source: `rework-material/agents-md-moved.md`, section "recs-test-driven-development and recs-requesting-code-review: the comment rule, in full", lines 225–272.
- Destination: code-reviewer.md "Comment discipline" (:59–69) and the agent definition §4 (:31–37).
- Now: both point the reviewer at AGENTS.md ("read it there rather than from memory"). Both then add their own sentences, which contradict the rule:
  - "Each sentence is true of the code as committed, and checkable against the code it sits beside."
  - "No comment forecasts or reminisces. A comment says what is true now…"
  - These assume a comment carries prose. The rule says a comment "is the citation and nothing else. It carries no prose of its own".
- rework.org (line 269) moves the comment rule "into the skill that does the work".
- Change: replace the two bullets with the reviewer's checks, drawn from the moved text and saying "reification":
  - each comment is a citation line, of a record or of a knowledge-base heading, and nothing else
  - no citation restates what it points at
  - a comment that rests on a business rule cites the business rule
  - a test's check message says what the check asserts, with the record it rests on as a citation line above it
  - each other comment is an issue
- Keep AGENTS.md's brief version as the pointer. "Assume any other comment is wrong… dispatch a subagent to find whether a record can be pointed to" goes to the receiving side, since the reviewer is read-only. The knowledge-base paragraph goes with it, since the template's own example (:152–157) already sends a reason to a knowledge-base heading.

d2. **One writer to a worktree's index**
- Source: agents-md-moved.md lines 197–203, filed under recs-subagent-driven-development; AGENTS.md:192–194 keeps three lines of it.
- Now: requesting SKILL.md:12, :34, :113 and code-reviewer.md:5–9 already hold the reviewer's part of it, in agreement with the moved text.
- Change: none. The moved text belongs to subagent-driven development, as filed.

### (e) Text the skills hold that belongs elsewhere or should go

e1. **"Speak using the ubiquitous language" (requesting SKILL.md:55–61, receiving SKILL.md:134–140)**
- Now: the same block appears in both skills, and in other recs-* skills.
- Records: AGENTS.md now holds "No new term without agreement" in every session, with BR-83's bounded-context test, which these copies lack. `ADR-89: The agent speaks in the ubiquitous language` makes it the skills' job, but AGENTS.md is loaded every session.
- Change: drop both copies, or cut each to one line pointing at AGENTS.md. Keep "Feedback That Coins a Term" (c9), which is review-specific.

e2. **requesting SKILL.md:53 "Fixes are commits like any other: Tim Pope's rules … conventional-commit types welcome"**
- Records: none. This is commit style, not review.
- Change: move it to whichever skill owns commits (TDD or finishing), or drop it. Raised as F4.

e3. **receiving SKILL.md:132 "Signal if uncomfortable pushing back out loud: 'Strange things are afoot at the Circle K'"**
- Records: none. It is a superpowers in-joke, and it asks the record keeper to learn a code phrase. That is a word no record holds (`BR-64: New terms wait for the record keeper's agreement` in spirit).
- Change: drop it.

e4. **receiving SKILL.md:87, :99 "your human partner's rule: …"**
- Now: rules attributed to a person.
- Records: neither is a record. Under `ADR-119 §Consequences: The code reification skills are a prototype adapted from superpowers`, how a prototype skill serves its steps "stands in no record", so the skill may keep them as its own guidance.
  - §Consequences: how a prototype skill serves its use case's steps stands in no record and changes without a record change
- Change: drop the attribution and keep the instruction.

e5. **The agent definition lives in `.claude/agents/`, not under `skills/`**
- Now: requesting SKILL.md:38 and code-quality-reviewer-prompt.md:15 dispatch the `recs-code-reviewer` type, but the definition is outside what ships. An adopting project has no such type.
- Records: `ADR-99: Ship the system as skills` and `ADR-90: The system lives apart from any project that uses it`.
- Change: either ship the definition with the skill, or fold its content into code-reviewer.md and dispatch a general subagent with the template. The second is simpler, since the definition mostly repeats the template, and repeats it worse (c8, d1). Raised as F1.

e6. **receiving SKILL.md:236 "GitHub Thread Replies"**
- Change: none. It is harmless generic guidance.

## Findings for the record keeper

- F1. **The reviewer's agent type does not ship.**
  - Fact: `.claude/agents/recs-code-reviewer.md` is outside `skills/`, so a project adopting the recs files gets a skill that dispatches an agent type it lacks.
  - Bearing records: `ADR-99: Ship the system as skills`, `ADR-90: The system lives apart from any project that uses it`
  - Open: no record says whether the system ships agent definitions alongside skills.
- F2. **No record says what "how it was checked" holds for a review.**
  - Fact: `UC-114 §7: Reify a change to the system` says the agent shows the record keeper the reification and how it was checked. No UI record gives that reply, so whether review issues and their citations appear in it is unsettled.
  - Open: whether a UI record for the step-7 reply is wanted. Its likely home is recs-verification-before-completion.
- F3. **"Implement" and "implementation" sit beside "reification".**
  - Fact: `UL-81: Reification` (Record reification) is the term for the work. The skills say "implement" for the same work and for fixing an item of feedback.
  - Open: whether "implement" is a synonym `BR-62: A concept goes by one term` rules out, or an ordinary verb for a different act.
- F4. **Neither the comment rule nor the commit-message rule stands in a record.**
  - Fact: both are prototype guidance under `ADR-119: The code reification skills are a prototype adapted from superpowers`.
  - Open: the comment rule is what a reviewer flags as an issue, and Critical/Important severity rests on it. If it must hold, ADR-119's Consequences say it is raised as a record change.
- F5. **The installed copies are stale in their own way.**
  - Fact: `.claude/skills/recs-{requesting,receiving}-code-review/` carry a "Temporary: where the records are" section. It still names user workflows (`context UW-ID`) and dated identifiers (`UL-20261128-x9mt`), and calls edges "citations and uses".
  - Open: whether to re-install the copies once `skills/` changes, or to fix them separately.
- F6. **Code review is not a step of its own in `UC-114: Reify a change to the system`.**
  - Fact: review is folded into "checking each step" at §6. Nothing in the records distinguishes a check by a test from a check by a reviewer.
  - Bearing: `ADR-119: The code reification skills are a prototype adapted from superpowers` allows this.
  - Open: whether it should stay so. No contradiction found.

## Estimate

**Medium rewrite.**
- recs-requesting-code-review and its template: about a third of the lines change. The checklist and severities are rewritten: b3, b4, c1–c3, d1.
- recs-receiving-code-review: mostly word changes (b1 alone is 13 places) plus three behaviour sections (c4, c5, c9).
- The agent definition is either folded into the template or reduced.

**Riskiest change:** d1 with c3, putting the full comment rule and citation checks into the reviewer's template.
- The template is shared with `recs-subagent-driven-development/code-quality-reviewer-prompt.md`, so the change reaches every per-task review in that flow at once.
- A reviewer that now flags every prose comment as an issue, and runs `recs-db show` on every citation, changes how much review output each task produces. Without evals, which this round skips, that effect is unmeasured.
