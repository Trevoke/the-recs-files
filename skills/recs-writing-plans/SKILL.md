---
name: recs-writing-plans
description: Use when the records of a change and the places in the reification citing a withdrawn record are found, or when a task of the change is carried out and the next task, user story or epic is to be planned — for systems that keep records as their source of truth.
---

# Writing Plans

## Overview

Plan the reification of the change in the system's reification modalities: the plan for the whole change, which holds its epics in order; then the next epic's user stories, the next user story's tasks, and the next task's plan, one at a time. Write plans only: change nothing else in the reification, and no record. The work ends once the next task's plan is written.

**Announce at start:** "I'm using the recs-writing-plans skill to plan the change."

## The process

Keep the plans of the change, and the inferences kept for the report on it, in the system's repository under docs/trf/[version]/, where version is the version of the records the reification is brought up to: the plan for the whole change in epics.md; the user stories of its nth epic in epic-n.md; the tasks of that epic's mth user story in epic-n-story-m.md; the plan for that user story's kth task in epic-n-story-m-task-k.md, each counted from 1; and the inferences in inferences.md.

1. **Work out what reifying each record of the change means,** from the records of the change and the places named, and not from every record, starting from the state the reification is in, such as a plan of the change carried out in part. Open each record of the change with `recs-db show ID`, and read only as much of the reification as working it out needs. Only standing records count: a proposed record decides nothing.
   Where working it out takes a run to establish a fact about the system's subject or its tools that no heading of the knowledge base establishes, add the fact to the knowledge base, with where it came from and, where it can be run, the code that shows it and its output; then go on working out the change.
2. **Write the plan for the whole change** in epics.md: its epics, in order, which reify the change and bring each place named up to date, each with the records it reifies and the reification checks that verify it is reified correctly. Put work no end user sees before the work the end user sees that rests on it; where neither rests on the other, either may come first.
3. **Take up the next epic, and only now break it into user stories** in epic-n.md, in order, against the reification as the epic before it left it, each with the records it reifies and the reification checks that verify it is reified correctly. Each user story gives one stakeholder something of value: the end user, or the record keeper where no end user sees the work. Put work no end user sees before the work the end user sees that rests on it.
4. **Take up the next user story, and only now break it into tasks** in epic-n-story-m.md, in order, each small enough for one implementer to carry out from a plan of its own.

## A decision no one record holds

Where working out the change, planning the epics, breaking an epic into user stories, breaking a user story into tasks or writing a task's plan turns up a decision no one record holds:

1. **Infer it from the records that, put together, settle it,** keep the inference with those records for the report that tells the record keeper the change is reified, adding it to inferences.md after those kept before, and go on with the step that turned it up.
2. **Only where neither one record nor records put together settle it,** ask the record keeper whether a record is missing, or a record is missing a section, an extension or a detail, framed as AGENTS.md says, and wait: act on nothing the question leaves to them before they answer. Where the answer needs a record change, say so.
3. **The record keeper changes the standing records with the answer.** The work then goes back to finding each place in the reification that cites a withdrawn record or says a term the change superseded, the change now holding that record change, keeping the steps already carried out.

## Speak using the ubiquitous language

A project that keeps a ubiquitous language owns its words (check AGENTS.md and the records).

- One word per concept, and always the project's word. Never rotate synonyms for variety — if the project says "interlock," it is never "gate," "threshold," or "guard."
- Never write a new term into any file — a record, a plan, a comment, code, a test name, a commit message — before the record keeper has agreed to that specific word. Propose candidates, wait, then sweep the agreed word everywhere in one pass.
- Where a word seems missing, first combine terms the project already owns (an "order" that needs checking gets an "order validator," not a "checker") before proposing a new one.

## Bite-Sized Task Granularity

**Each step is one action (2-5 minutes):**
- "Write the failing test" - step
- "Run it to make sure it fails" - step
- "Implement the minimal code to make the test pass" - step
- "Run the tests and make sure they pass" - step
- "Commit" - step

## Plan Document Header

**Every plan MUST start with this header:**

```markdown
# [Feature Name] Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use recs-executing-plans to implement this plan task-by-task.

**Goal:** [One sentence describing what this builds]

**Architecture:** [2-3 sentences about approach]

**Tech Stack:** [Key technologies/libraries]

---
```

## Mandatory Sections

**Every plan MUST carry these four sections, between the header and the first task.** They are not decoration; the executor obeys them the way it obeys the task steps.

### 1. How to Speak

Points at the project's ubiquitous language and lists the defined terms this plan's work touches — each with its recorded meaning, so the executor never has to guess.

```markdown
## How to Speak

The ubiquitous language is in [where the project's AGENTS.md says it is].
This plan's work touches these defined terms:

- **[term]** — [the record's meaning, in a sentence]
- **[term]** — [the record's meaning, in a sentence]

Use them exactly, in code, tests, comments, and commit messages. Coin nothing.
```

### 2. Do Not Modify

Lists the project's record files and any acceptance fixtures. The executor treats them as read-only.

```markdown
## Do Not Modify

- `[path to each record file]`
- `[path to each acceptance fixture]`

If any task seems to require changing one of these, STOP and raise it with
the user. The plan does not proceed around it.
```

### 3. Reading List

The records this plan is built against, in reading order, each cited by its record name — never a bare identifier.

```markdown
## Reading List

Read before executing any task, in this order:

1. `UW-3: [title]` — the workflow this plan implements
2. `ADR-12: [title]` — the invariant the design must hold
3. `F-7: [title]` — the surface being built
4. `MSG-4: [title]` — the exact refusal text task 3 asserts
```

### 4. Cataloged-Text Ordering

Where a task touches user-facing text the project catalogs — error messages, refusals — the record's wording changes first, at the record keeper's direction, and the failing test asserts the record's exact current text. Task steps are ordered accordingly.

```markdown
## Cataloged-Text Ordering

Tasks [N, M] touch cataloged text (`MSG-4: [title]`). For each:

1. The catalog record's wording is settled first, at the record keeper's direction.
2. The failing test asserts the record's exact current text, character for
   character.
3. Only then is the implementation written to emit it.
```

If no task touches cataloged text, the section says so in one line — its presence is what proves the question was asked.

## Task Structure

Every task refers to the records it implements, by record name. A task that builds surface refers to its feature.

```markdown
### Task N: [Component Name]

**Records:** `F-7: [title]`; `ADR-12: [title]`

**Files:**
- Create: `exact/path/to/file.py`
- Modify: `exact/path/to/existing.py:123-145`
- Test: `tests/exact/path/to/test.py`

**Step 1: Write the failing test**

```python
def test_specific_behavior():
    result = function(input)
    assert result == expected
```

**Step 2: Run test to verify it fails**

Run: `pytest tests/path/test.py::test_name -v`
Expected: FAIL with "function not defined"

**Step 3: Write minimal implementation**

```python
def function(input):
    return expected
```

**Step 4: Run test to verify it passes**

Run: `pytest tests/path/test.py::test_name -v`
Expected: PASS

**Step 5: Commit**

```bash
git add tests/path/test.py src/path/file.py
git commit -F - <<'EOF'
feat: add order validator

`UW-3: [title]` requires every order checked on arrival.
Validator added with its first passing test.
EOF
```
```

**Snippets carry code, not comments.** A plan's prose restates records — that is
what a derivation is — and a comment in the built code may not. Where the built
code should carry one, the task refers in prose to the record it cites, and to nothing of what that record says; the comment itself is written against the code once it
exists, by whoever writes that code.

A plan is where what-comes-later lives. That is what a plan is for, and it is
why the code a plan specifies must not carry it: a comment says what is true
now, what will be true later belongs in the plan, and what used to be true
belongs in the commit that changed it.

For a task on cataloged text, Step 1's test asserts the catalog record's exact current text, and a step before it confirms that wording is settled (see Cataloged-Text Ordering).

**Commits follow Tim Pope's rules:** imperative subject around 50 characters, blank line, body explaining why — which for this methodology means referring to the record the change serves. Conventional-commit types (feat:, fix:, docs:, refactor:) are welcome in the subject.

## Remember
- Exact file paths always
- Complete code in plan (not "add validation") — code, not comments
- Claims about existing code are checked against it, never predicted
- What comes later stays in the plan; the code it specifies never forecasts
- Exact commands with expected output (pytest, cargo test, npm test, raco test — whatever the project uses)
- Every task cites its records by record name
- The project's words, exactly; coin nothing
- A record that disagrees with the plan stops the plan
- Surface with no feature record stops the plan
- Reference relevant skills with @ syntax
- DRY, YAGNI, TDD, frequent commits

## Execution Handoff

After saving the plan, offer execution choice:

**"Plan complete and saved to `docs/plans/<filename>.md`. Two execution options:**

**1. Subagent-Driven (this session)** - I dispatch fresh subagent per task, review between tasks, fast iteration

**2. Parallel Session (separate)** - Open new session with recs-executing-plans, batch execution with checkpoints

**Which approach?"**

**If Subagent-Driven chosen:**
- **REQUIRED SUB-SKILL:** Use recs-subagent-driven-development
- Stay in this session
- Fresh subagent per task + code review

**If Parallel Session chosen:**
- Guide them to open new session in worktree
- **REQUIRED SUB-SKILL:** New session uses recs-executing-plans
