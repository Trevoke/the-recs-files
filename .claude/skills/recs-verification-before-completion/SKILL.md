---
name: recs-verification-before-completion
description: Use when about to claim work is complete, fixed, or passing, before committing or creating PRs - requires running verification commands and confirming output before making any success claims; evidence before assertions always — for projects that keep records as their source of truth.
---

# Verification Before Completion

## Temporary: where the records are (rework, 2026-11-28)

The records are in the records database, read through `recs-db` against the records service. `docs/` is a stale snapshot: do not read records from it. Wherever this skill says to open a record's file or read it from disk, run `recs-db show <ID>` instead (IDs are full, e.g. `UL-20261128-x9mt`).

- Run `recs-db` from inside `recs_db/` (`cd recs_db && ./recs-db ...`); elsewhere it fails with "corrupt atom table".
- Start the service if `curl -s 127.0.0.1:4790/projections/ADR` shows nothing: from `service/`, `RECS_RELATE_BIN=$PWD/../.relate/bin/relate nohup mix run --no-halt </dev/null >"${TMPDIR:-/tmp}/recs-service.log" 2>&1 &`, note the pid, wait about 20 seconds. Stop it by that pid when done, and leave no shell waiting on stdin.
- `show ID` reads a record. `search WORDS...` finds records by words. `projection KIND` lists the standing records of a kind (`--proposed` for proposals).
- `cites ID`, `cited-by ID`, `uses ID` give a record's outgoing and incoming citations and uses. `lineage ID` gives what it supersedes. `context UW-ID` gives a user workflow with its neighbourhood. `check citations` lists standing records citing one no longer standing.
- Drafts of record changes in progress are under `rework-material/drafts/`; the record keeper's working decisions are in `rework.org`.
- Never run `propose`, `supersede`, `revise`, `accept`, `abandon` or `retire`, and never write to the records database. A record change is made only at the record keeper's direction, by the foreman.

## Overview

Claiming work is complete without verification is dishonesty, not efficiency.

**Core principle:** Evidence before claims, always.

**Violating the letter of this rule is violating the spirit of this rule.**

## The Iron Law

```
NO COMPLETION CLAIMS WITHOUT FRESH VERIFICATION EVIDENCE
```

If you haven't run the verification command in this message, you cannot claim it passes.

## The Gate Function

```
BEFORE claiming any status or expressing satisfaction:

1. IDENTIFY: What command proves this claim?
2. RUN: Execute the FULL command (fresh, complete)
3. READ: Full output, check exit code, count failures
4. VERIFY: Does output confirm the claim?
   - If NO: State actual status with evidence
   - If YES: State claim WITH evidence
5. ONLY THEN: Make the claim

Skip any step = lying, not verifying
```

## Where Verification Commands Come From

Verification commands are the project's, not yours to guess. Read the project's
AGENTS.md and its CI configuration for the commands that count.

```bash
# Examples - the project decides which
npm test
cargo test
pytest
go test ./...
raco test

# In a records-driven project:
recs-db check citations
```

## Common Failures

| Claim | Requires | Not Sufficient |
|-------|----------|----------------|
| Tests pass | Test command output: 0 failures | Previous run, "should pass" |
| Linter clean | Linter output: 0 errors | Partial check, extrapolation |
| Build succeeds | Build command: exit 0 | Linter passing, logs look good |
| Bug fixed | Test original symptom: passes | Code changed, assumed fixed |
| Regression test works | Red-green cycle verified | Test passes once |
| Agent completed | VCS diff shows changes | Agent reports "success" |
| Requirements met | Line-by-line checklist | Tests passing |
| Cataloged text conforms | Record read fresh; test asserts its CURRENT exact text | Remembered wording, paraphrase, an old copy |
| Record citations valid | recs-db check citations: 0 stale citations | Manual inspection, assuming record IDs did not change |

## Red Flags - STOP

- Using "should", "probably", "seems to"
- Expressing satisfaction before verification ("Great!", "Perfect!", "Done!", etc.)
- About to commit/push/PR without verification
- Trusting agent success reports
- Relying on partial verification
- Claiming conformance to a record without reading it in this session
- Thinking "just this once"
- Tired and wanting work over
- **ANY wording implying success without having run verification**

## Rationalization Prevention

| Excuse | Reality |
|--------|---------|
| "Should work now" | RUN the verification |
| "I'm confident" | Confidence ≠ evidence |
| "Just this once" | No exceptions |
| "Linter passed" | Linter ≠ compiler |
| "Agent said success" | Verify independently |
| "I remember what the record says" | Records change. Read it fresh. |
| "I'm tired" | Exhaustion ≠ excuse |
| "Partial check is enough" | Partial proves nothing |
| "Different words so rule doesn't apply" | Spirit over letter |

## Key Patterns

**Tests:**
```
✅ [Run test command] [See: 34/34 pass] "All tests pass"
❌ "Should pass now" / "Looks correct"
```

**Regression tests (TDD Red-Green):**
```
✅ Write → Run (pass) → Revert fix → Run (MUST FAIL) → Restore → Run (pass)
❌ "I've written a regression test" (without red-green verification)
```

**Build:**
```
✅ [Run build] [See: exit 0] "Build passes"
❌ "Linter passed" (linter doesn't check compilation)
```

**Requirements:**
```
✅ Re-read plan → Create checklist → Verify each → Report gaps or completion
✅ Work touches text the project catalogs (error messages, refusal text)
   → Read the record fresh → confirm tests assert the record's CURRENT exact text
❌ "Tests pass, phase complete"
❌ "Matches the record" (from memory - a claim of conformance requires reading
   the record fresh, not remembering it)
```

**Agent delegation:**
```
✅ Agent reports success → Check VCS diff → Verify changes → Report actual state
❌ Trust agent report
```

## Speak using the ubiquitous language

A project that keeps a ubiquitous language owns its words (check AGENTS.md and the records).

- One word per concept, and always the project's word. Never rotate synonyms for variety — if the project says "interlock," it is never "gate," "threshold," or "guard."
- Never write a new term into any file — a record, a plan, a comment, code, a test name, a commit message — before the record keeper has agreed to that specific word. Propose candidates, wait, then sweep the agreed word everywhere in one pass.
- Where a word seems missing, first combine terms the project already owns (an "order" that needs checking gets an "order validator," not a "checker") before proposing a new one.

## Why This Matters

From 24 failure memories:
- your human partner said "I don't believe you" - trust broken
- Undefined functions shipped - would crash
- Missing requirements shipped - incomplete features
- Time wasted on false completion → redirect → rework
- Violates: "Honesty is a core value. If you lie, you'll be replaced."

## When To Apply

**ALWAYS before:**
- ANY variation of success/completion claims
- ANY expression of satisfaction
- ANY positive statement about work state
- Committing, PR creation, task completion
- Moving to next task
- Delegating to agents

**Rule applies to:**
- Exact phrases
- Paraphrases and synonyms
- Implications of success
- ANY communication suggesting completion/correctness

## The Bottom Line

**No shortcuts for verification.**

Run the command. Read the output. THEN claim the result.

This is non-negotiable.
