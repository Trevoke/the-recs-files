---
name: recs-subagent-driven-development
description: Use when the next task's plan is written and a subagent can be dispatched to carry it out — for systems that keep records as their source of truth.
---

# Subagent-Driven Development

## Overview

Have one subagent carry out the task's plan, have its work reviewed, then keep the plan's front matter. Change no record, and no word of the plan but its front matter. The work ends once the task is carried out, and goes on to planning the next task, user story or epic, or, where no epic is left, to merging the reification of the change.

**Announce at start:** "I'm using the recs-subagent-driven-development skill to carry out the task's plan."

## The process

1. **Dispatch one fresh subagent to carry out the task's plan,** and no other while it works. Tell it the path of the task's plan under docs/trf/[version]/; that it reports what changed, the checks it ran after its last change and what they gave; and that it stops once the task's checks pass, leaving the plan's front matter, and what comes after the task, to you.
