---
name: recs-subagent-driven-development
description: Use when the next task's plan is written and a subagent can be dispatched to carry it out — for systems that keep records as their source of truth.
---

# Subagent-Driven Development

## Overview

Have one subagent carry out the task's plan, have its work reviewed, then write the revision into the plan's front matter. Change no record, and no word of the plan but its front matter. The work ends once the task is carried out, and goes on to planning the next task, user story or epic, or, where no epic is left, to merging the reification of the change.

**Announce at start:** "I'm using the recs-subagent-driven-development skill to carry out the task's plan."

## The process

1. **Note the revision of the system's version control the work starts from, then dispatch one fresh subagent to carry out the task's plan,** and no other while it works. Tell it the path of the task's plan under docs/trf/[version]/, and, where the work goes on in a worktree, the worktree's path; that it reports what changed, the checks it ran after its last change and what they gave, and the revision its work ends at; that where neither one record nor records put together settle a decision, it brings the decision to you and stops; and that it stops once the task's checks pass, leaving the plan's front matter, and what comes after the task, to you.
2. **Where the subagent brings a decision that neither one record nor records put together settle,** ask the record keeper whether a record is missing, or a record is missing a section, an extension or a detail, framed as AGENTS.md says, and wait: act on nothing the question leaves to them before they answer. Where the answer needs a record change, say so. The record keeper changes the standing records with the answer, and the work goes back to finding each place in the reification that cites a withdrawn record or says a term the change superseded, the change now holding that record change, keeping the steps already carried out.
3. **Have the task's work reviewed by a read-only subagent,** on the revision noted before the dispatch and the revision the report gives: first with spec-reviewer-prompt.md, then with code-quality-reviewer-prompt.md, each as it stands. Send the subagent that carried out the task each finding the records bear out, to fix and report again as in step 1, and take a finding that rests on a decision neither one record nor records put together settle to step 2; the review runs again on the revision its new report gives, until it finds nothing; take up nothing else before then.
4. **Once the review finds nothing,** and the subagent's last report shows the checks run after its last change, replace false in the plan's front matter with the revision the last report gives, the one the task was carried out at, leaving the rest of the plan as written, and record that change in the system's version control on its own. The work then goes back to planning: the user story's next task, the epic's next user story, or the next epic; where no epic is left, it goes on to merging the reification of the change in the system's version control.

## Speak in the ubiquitous language

Speak in the system's terms, in what you say to the record keeper: one concept, one term, never a synonym. Where the records have no word for something, or its word is spelled like another term of its bounded context, build candidate words from terms the ubiquitous language already defines, none spelled like a term of its bounded context, whatever its case; ask the record keeper which word names it, and wait. No candidate enters any file before they agree to it.
