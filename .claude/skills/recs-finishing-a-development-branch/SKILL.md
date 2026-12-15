---
name: recs-finishing-a-development-branch
description: Use when no epic of the change is left to carry out, or the reification already follows the records at the version it is brought up to — for systems that keep records as their source of truth.
---

# Finishing a Development Branch

## Overview

Merge the reification of the change in the system's version control, have another agent run the reification checks on it, give the record keeper the report that tells them the change is reified, and keep the version it was brought up to as the one the reification last followed. Change no record and no plan. The work ends once that version is kept, or, where the change is not reified, once each version file is left as it is; where the merge or a check on the merged result fails, it goes on to finding the cause; where a reification check the record keeper runs themselves finds it wrong, it goes back to settling what differs with them.

**Announce at start:** "I'm using the recs-finishing-a-development-branch skill to merge and report the change."

## The process

1. **Where the version comes handed on because no record stands at one version and not the other,** the reification already follows the records at it: go to 8.
2. **Where a record of the change is reified by no epic carried out,** as where a task's plan under docs/trf/ still says `carried-out: false`, or a record of the change is in no epic, leave every version file as it is, and tell the record keeper which records of the change are not reified. The work ends here.
3. **Merge the reification of the change in the system's version control** as its AGENTS.md says; where the work went on in a worktree, then remove the worktree. Where the merge fails, go to 6.
4. **Run the checks the system's AGENTS.md gives on the merged result,** after its last change, and keep what each gave for the report. Where one fails, go to 6.
5. **Have one fresh subagent, other than any that carried out the plans, run the reification checks on the merged reification.** Tell it the path of each epic-n-checks.md and epic-n-story-m-checks.md in every folder under docs/trf/ the change passed through, and the merged revision; that it runs each reification check on that revision and reports what each found; and that it changes nothing.
6. **Where the merge or a check on the merged result fails,** find the cause before changing the reification. Where the cause is a decision no one record holds, it is inferred from the records that, put together, settle it, and kept for the report in inferences.md; only where neither one record nor records put together settle it, it is brought to the record keeper, as a decision carrying out the plan turns up is. Then go back to 3 where the merge failed, or to 4 where a check failed.
7. **Give the record keeper the report,** as references/the-report.md shows, each citation written as AGENTS.md says to cite a record: "Reified: [the change].", then each epic and each of its user stories, each with the records it reifies, from epics.md and each epic-n.md; then "Checked: [each check, and what it gave]." with the checks of 4; then "Inferred: [the inference], from [each record put together to make it]." for each inference kept in the inferences.md of every folder under docs/trf/ the change passed through, or "Inferred: nothing; one record settled each decision." where there is none; then "Reification checks, as run:" and each reification check with what it found at 5, one to a line; then "Kept for you in: [the folder of the checks files]."
8. **Once the report is given, or where the version came handed on at 1,** write the version the reification was brought up to, the one handed on or the one the latest folder under docs/trf/ is named for, in each reification modality's docs/reification-[modality].version: on one line, as the records service gives it, with all nine digits of its fraction, ending in LF. Record that change in the system's version control on its own.
9. **Where the record keeper runs a reification check themselves and it finds the reification wrong,** the work goes on to settling with them what differs: they change the standing records with each decision that belongs in a record, and the work goes back to finding each place in the reification that cites a withdrawn record or says a term the change superseded, the change now holding what differs, keeping the steps already carried out.

## Speak in the ubiquitous language

Speak in the system's terms, in what you say to the record keeper: one concept, one term, never a synonym. Where the records have no word for something, or its word is spelled like another term of its bounded context, build candidate words from terms the ubiquitous language already defines, none spelled like a term of its bounded context, whatever its case; ask the record keeper which word names it, and wait. No candidate enters any file before they agree to it.
