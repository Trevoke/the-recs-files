---
name: recs-executing-plans
description: Use when the next task's plan is written and is to be carried out — for systems that keep records as their source of truth.
---

# Executing Plans

## Overview

Carry out the task's plan in the system's reification modalities, step by step, checking each step against the records it cites. Change no record, and no word of the plan but its front matter. The work ends once the task is carried out, and goes on to planning the next task, user story or epic, or, where no epic is left, to merging the reification of the change.

**Announce at start:** "I'm using the recs-executing-plans skill to carry out the task's plan."

## The process

1. **Read the task's plan,** the epic-n-story-m-task-k.md under docs/trf/[version]/ whose front matter says `carried-out: false`. Open each record its steps cite with `recs-db show ID`. Only standing records count: a proposed record decides nothing.
2. **Carry out each step in order, as it is written,** in the reification modality it changes, and check it against the records it cites with the checks the system's AGENTS.md gives for that modality, skipping none; record the work in the system's version control as its AGENTS.md says. Work on one task at a time: take up nothing of the next task before this one is carried out.
