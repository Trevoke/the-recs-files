---
name: recs-using-git-worktrees
description: Use before the first task of a change is carried out — for systems that keep records as their source of truth.
---

# Using Git Worktrees

## Overview

Carry out the change in a git worktree only where the system's AGENTS.md says to, and as it says. Where AGENTS.md says nothing of worktrees, the work goes on in place, with no worktree and no question.

**Announce at start:** "I'm using the recs-using-git-worktrees skill to choose where the work goes on."

## Where AGENTS.md has worktrees used

1. **Check that the folder it names is ignored by git,** with `git check-ignore`, before creating a worktree in it; where it is not, add it to .gitignore and commit that change on its own first.
2. **Create the worktree** in that folder with `git worktree add`, on a branch named as AGENTS.md says, and carry out the work there.
3. **Run the setup and the baseline checks AGENTS.md gives,** before any work, and report a failing baseline before going on. A package linked by path may resolve to the original checkout rather than the worktree: confirm the checks run on the worktree's own files.
