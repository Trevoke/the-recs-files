---
name: recs-skills-finishing-a-development-branch
description: Use after the record keeper agrees to a change to this project's skill text and the agreed text is installed — checks the branch is whole, then merges, pushes, keeps or discards it at the record keeper's choice; for the recs-* skills under skills/, not shipped.
---

# Finishing a development branch, for skill text

Follows `UW-20261015-nkb5 §7: Realize a change to the system`: the record
keeper has agreed, and `recs-skills-verification-before-completion` has
written what the loop established and installed the agreed text. No step of
the workflow holds what comes after; this skill does, until a record does.

**Core principle:** the branch carries what was agreed and nothing else, and
it leaves only at the record keeper's word.

## 1. The gates

Each must hold before the options are offered. Where one fails, say which,
and stop.

1. **The checks' own tests pass**, from `evals/`:
   `node --test checks/*.test.mjs`.
2. **The installed copy is the agreed text.** Each `skills/recs-*` matches
   its `.claude/skills/recs-*`, and `agents/` matches `.claude/agents/`:
   `diff -r` reports nothing. The `recs-skills-*` entries in
   `.claude/skills/` are links to `workflows/skills-realization/`, never
   copies.
3. **The log is closed.** The plan under `docs/plans/` ends with the
   record keeper's agreement, every attempt in it with its commit and
   verdict; what the loop established is under its heading in
   `docs/knowledge-base/improving-skill-text-against-an-eval.org`.
4. **Each open situation is raised.** Every situation the work left open
   has been put to the record keeper in one sentence, and is written as
   open in the plan or the knowledge base, as they directed. None is
   written into a record without their direction, and none is dropped.
5. **The tree is clean.** `git status --short` shows nothing: every
   attempt, log entry and install is committed, each by name.

## 2. The base branch

Read it from the repository, never assume it:
`git symbolic-ref refs/remotes/origin/HEAD`, or the branch the work split
from. Confirm it with the record keeper, and say how many commits the branch
is ahead: `git rev-list --count <base>..HEAD`.

## 3. The options

```
The change is agreed and installed. What would you like to do?

1. Merge back to <base-branch> locally
2. Push <branch>
3. Keep the branch as-is
4. Discard this work
```

Then wait. Nothing is pushed or merged before the record keeper chooses.

- **Merge:** merge into the base, run the checks' tests on the result, and
  `diff -r` the installed copy again; the base's `.claude/` now carries the
  agreed text.
- **Push:** `git push` the branch as it stands; never force-push without
  the record keeper asking.
- **Keep:** say where the branch and its worktree are.
- **Discard:** list the branch, its commits and its worktree, and wait for
  the record keeper to type `discard`. The installed copy goes with the
  branch.

## 4. Cleaning up

For merge and discard, remove the worktrees this change made — a baseline
checkout, an attempt's — after telling the record keeper which, by path.
A worktree of other work stays. The runs under `evals/runs/` stay: the log
cites them.

## Never

- push, merge or delete before the record keeper chooses;
- finish with a gate failing, or an open situation unraised;
- copy a `recs-skills-*` skill into `.claude/skills/`, or link a shipped
  one.
