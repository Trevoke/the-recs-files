---
name: recs-kickstart
description: Use when the record keeper wants to start the records of a system that has a reification, such as code, and keeps no records yet, or only scattered docs — before any other recs-* skill can be used there.
---

# Kickstarting a System's Records

## Overview

Start the records of a system that already does its work: its vision, the use case at the heart of its core domain, the use cases in active development, and the records they touch. What the system does is drawn from what it holds; why it does it, and what its words mean, come from the record keeper. No record stands before the record keeper agrees to it, and nothing in the reification changes. The rest of the records come later, each with the change that needs it.

**Announce at start:** "I'm using the recs-kickstart skill to start the system's records."

Until the system's AGENTS.md says how to talk to the record keeper, do it as `agents-seed.md`, in this skill's directory, says under "How to talk to the record keeper", as far as there is a vision and there are records to cite. The draft of the vision in 4 and the names of 5 are put to them as `interviewing.md` says, and a vision they do not agree to as 4 says.

## The Flow

Before anything else, see that `command -v recs-db && command -v recs-service` names both: the records are read and changed with these two programs. Where either is missing, offer the record keeper the download of both, as `references/the-binaries.md` says; where they are not put in place, stop.

1. **Read what the system holds,** before you ask anything of it: its AGENTS.md, README and docs, any record of a decision among them, its history, the bodies of the commits included, and its reification. Where the repository holds more than one system, ask the record keeper which one's records to start. Then dispatch two subagents in parallel, with the texts of `entry-point-analyzer-prompt.md` and `history-analyzer-prompt.md`. Open each file and line, and each commit, that a claim of theirs cites before the claim reaches the record keeper: a subagent's report is not evidence.
2. **The reification modalities.** Before any other question about the system, ask the record keeper to choose its reification modalities, one or several: the forms its reification takes, such as code or skills. Where its AGENTS.md already names them, ask the record keeper to confirm them instead, and to choose where they do not. Files already in the system are not a choice.
3. **The folder of the records store.** Where docs/records-store.name is in the repository, the folder is named: ask nothing, and change nothing in the file. Otherwise ask the record keeper where the system's records store is kept, in the words `references/the-records-store.md` gives, and wait. Where they name no folder, write docs/records-store.name as that file shows, once, and commit that file alone. Where they name `records/store` in the repository, a folder inside it, or one that holds it, as the folder `records`, the repository and each folder above it do, say that `records/store` is for the copy made in 9, and that the records store is kept in a folder apart from it, and ask again. Where they name another folder of their own, write no such file: keep the folder's absolute path, which the service is started with in 6 and AGENTS.md gives in 7.
4. **The vision.** Draft the system's vision from what you read, and show it to the record keeper, in three parts, each under a heading of its own: the vision, who it serves, and the needs it meets. Where docs/vision.org holds a vision already, show that as the draft. Write it to docs/vision.org once they agree to it, and commit that file alone. Where they do not agree, ask whether they can change it, in a reply that quotes the vision as you drafted it, gives the situation, then asks, with no question card, and wait. Where they can, they reword it, and you show what changed and ask again whether they agree; where they cannot, say that the system's records cannot be started without a vision they agree to, and stop.
5. **The names.** Name with the record keeper, one question at a time as `interviewing.md` says: the product's core domain; its bounded contexts; the use case at the heart of the core domain; and the use cases in active development. Draw each name you offer from what you read. A word that means two things in two parts of the system is a sign of two bounded contexts. Write none of them down yet: each bounded context is a record of its own category, and every domain term belongs to its bounded context, and both come in 6 with the use case that needs them. Once the use cases are named, dispatch two subagents in parallel, with the texts of `domain-name-analyzer-prompt.md` and `failure-text-analyzer-prompt.md`, and open what their claims cite, as in 1. Where one goes against a name agreed to, ask again.
6. **The records, one use case at a time.** They are read and changed through the system's service, with recs-db, run in the system's repository. Before the first use case, have the record keeper start the service as `references/the-service.md` says, with `RECS_STORE` set to the folder they named in 3 where they named one of their own, and wait. Then run `recs-db since 1970-01-01T00:00:00.000000000Z` and `recs-db proposals`: "No record stands at one version and not the other." and "No open proposals." say that no record stands and no proposal is open, as before the first proposal. Where either names what is not this system's, the service is another system's, or started on another's records: propose nothing, show the record keeper what it named, and stop. Where they name this system's own, the work was begun before: go on with it, an open proposal first. Where recs-db cannot reach the service, give them its reply, and stop. Then take, in this order, the use case at the heart of the core domain, with the records its steps name; each use case in active development, with the records its steps name; and last the architectural decisions the reification follows. For each:
   - Draw it from what the system holds, as the table below says, and ask the record keeper for the rest.
   - Show them the use case's steps and extensions, and beside each step the titles of the records it names, before you write those records out.
   - The record keeper changes the standing records with it: the use case and the records its steps name, the terms and bounded contexts they need among them, go in one proposal, as a use case has to lead to each record a proposal adds. Begin the next once they have agreed to this one.
   - An architectural decision goes in one proposal with the successor of the use case whose step cites it; one proposal may hold several.
7. **AGENTS.md.** Draft the target's AGENTS.md from `agents-seed.md` in this skill's directory, with each `<…>` in it replaced by what it asks for: the reification modalities, with where each lives and how it is checked; where the service is, the place the seed gives unless the record keeper named another; the folder of the records store; the command that starts the service; whether git worktrees are used, and how; and how the work is recorded and a change is merged. Ask only for what neither the system's files nor the record keeper's answers show. Show every line that differs from the seed, removals included; wait. Where they name another place for the service now, write it as `references/the-service.md` says, have them stop the service and start it again, show them the lines that change, and wait. Add a provenance line naming the commit the analysis ran against.
8. **Hand over the follow-ups.** Kickstart writes records, their copy in the repository, AGENTS.md, `.gitignore` and the knowledge base, and no code, test or comment, even where the record keeper agrees to the change. List every change the records now call for (renames, reworded messages, comments that contradict a record or point at none, missing tests) for the record keeper to direct through recs-writing-records and the development flow.
9. **The copy.** Last, give whoever clones the repository the records. Where `records/store` is there already, and does not hold both `manifest.json` and `nodes`, it is no copy of the records store: change nothing in it, show the record keeper what it holds, and stop. Otherwise add the lines `.cypherlite.lock` and `.cypherlite.writer` to .gitignore, where it lacks them, and commit that file alone: each clone's service writes these files for itself. Then, while the service runs, run the command that makes another copy, as `agents-seed.md` gives it, with `RECS_STORE` set to the folder they named in 3 where they named one of their own: it puts the copy in the place of one made before, and commits it alone. Where the commit of .gitignore or the command fails, tell the record keeper what failed, in the words it said, and that the start of the records is not finished, as the copy is not committed; try no second time, undo nothing, and stop.

## What Comes From Where

| Claim | Source | Never |
|---|---|---|
| What the system does | the file and line, opened by you | a subagent's report alone |
| The text of a refusal or a failure | the words in the reification, character for character | a reworded version |
| Why a decision was made | the record keeper, or the body of a commit, cited | the reification alone: where no reason is written down, ask |
| What a word means | the record keeper | a definition you wrote and they never saw |
| What a comment says | the record keeper, shown what it contradicts or confirms | the comment alone |

## Red Flags — STOP

| Thought | Reality |
|---|---|
| "I'll ask all my questions at once to save the record keeper time" | Several questions at once are a blank page. One question, with the answer you would guess. |
| "I'll draft every use case, then ask about the open points" | The second use case rests on the records of the first. One proposal, agreed to, then the next. |
| "The record keeper said the word, so I can define it" | The word is agreed to; its definition is not until they see it. |
| "I'll ask why they chose this storage" | Read the bodies of the commits first. Ask only what the history and the reification do not settle. |
| "One list of terms for the whole system" | A word that means two things is a term in each of two bounded contexts. Find them before you define anything. |
| "The comment explains it" | A comment is a claim to check. It may be out of date. |
| "While I'm here, let me record the rest of the system" | The rest of the records come later, each with the change that needs it. |
| "The record keeper agreed, so I'll fix the code now" | Nothing in the reification changes here. List the change for the record keeper to direct. |
| "It happens at night, so that is an architectural decision" | When something happens is a step or a trigger of a use case, and what bounds it is a business rule. Only a pattern the reification follows, and why, is an architectural decision. |
| "I only removed a sentence from the seed" | A removal is a change. Show it. |
