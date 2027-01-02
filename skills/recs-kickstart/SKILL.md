---
name: recs-kickstart
description: Use when the record keeper wants to start the records of a system that has a reification, such as code, and keeps no records yet, or only scattered docs — before any other recs-* skill can be used there.
---

# Kickstarting a System's Records

## Overview

Start the records of a system that already does its work: its vision, the use case at the heart of its core domain, the use cases in active development, and the records they touch. What the system does is drawn from what it holds; why it does it, and what its words mean, come from the record keeper. No record stands before the record keeper agrees to it, and nothing in the reification changes. The rest of the records come later, each with the change that needs it. A start that an earlier session broke off once a record stood is not gone on with here: the use cases still to come go through recs-writing-records.

**Announce at start:** "I'm using the recs-kickstart skill to start the system's records."

Until the system's AGENTS.md says how to talk to the record keeper, do it as `agents-seed.md`, in this skill's directory, says under "How to talk to the record keeper", as far as there is a vision and there are records to cite. The draft of the vision in 4 and the names of 5 are put to them as `interviewing.md` says, and a vision they do not agree to as 4 says.

## The Flow

Before anything else, see that `command -v recs-db` names it: the records are read and changed with it. Where it is missing, offer the record keeper the download of it and the service, as `references/the-binaries.md` says; where they are not put in place, stop. Make each commit below on the branch that a rule for merging in the system's AGENTS.md asks for. Push none of them unless that AGENTS.md or the record keeper says to, and say at the end that they are not pushed.

1. **Read what the system holds,** before you ask anything of it: its AGENTS.md, README and docs, any record of a decision among them, its history, the bodies of the commits included, and its reification. Where the repository holds more than one system, ask the record keeper which one's records to start. Then dispatch two subagents in parallel, with the texts of `entry-point-analyzer-prompt.md` and `history-analyzer-prompt.md`. Open each file and line, and each commit, that a claim of theirs cites before the claim reaches the record keeper: a subagent's report is not evidence.
2. **The reification modalities.** Before any other question about the system, ask the record keeper to choose its reification modalities, one or several: the forms its reification takes, such as code or skills. Where its AGENTS.md already names them, ask the record keeper to confirm them instead, and to choose where they do not. Files already in the system are not a choice.
3. **The service.** The records are read and changed through the system's service, with recs-db, run in the system's repository. Take the service to be there. Where the record keeper has named another place for it than `http://127.0.0.1:4790`, first write that place down, as the end of `references/the-service.md` says. Then run `recs-db since 1970-01-01T00:00:00.000000000Z` and `recs-db proposals`. "No record stands at one version and not the other." and "No open proposals." say that it holds no records: go on to 4.
   - Where they name records or an open proposal, this skill has nothing to start: tell the record keeper the place the service answers at and what it holds, say "If these are another system's, name another place for this one, such as http://127.0.0.1:4800, and ask me again.", ask nothing, and stop.
   - Where recs-db cannot reach the service, give the record keeper its reply, in the words it said, ask whether to start the service on their machine, saying that each start needs 7,000 MB of memory free,
     and that the first one on a machine downloads two things the service works with, Lean, which checks the records that describe data, and a model that finds records by their meaning, some 4.1 GB, 7.0 GB on disk, and wait. Where they agree, go on as `references/the-service.md` says, then begin 3 again. Where they do not, stop.
4. **The vision.** Draft the system's vision from what you read, and show it to the record keeper, in three parts, each under a heading of its own: the vision, who it serves, and the needs it meets. Where docs/vision.org holds a vision already, show that as the draft. Write it to docs/vision.org once they agree to it, and commit that file alone. Where they do not agree, ask whether they can change it, in a reply that quotes the vision as you drafted it, gives the situation, then asks, with no question card, and wait. Where they can, they reword it, and you show what changed and ask again whether they agree; where they cannot, say that the system's records cannot be started without a vision they agree to, and stop.
5. **The names.** Name with the record keeper, one question at a time as `interviewing.md` says: the product's core domain; its bounded contexts; the use case at the heart of the core domain; and the use cases in active development. Draw each name you offer from what you read. A word that means two things in two parts of the system is a sign of two bounded contexts. Write none of them down yet: each bounded context is a record of its own category, and every UL term belongs to its bounded context, and both come in 8 with the use case that needs them. Once the use cases are named, dispatch two subagents in parallel, with the texts of `domain-name-analyzer-prompt.md` and `failure-text-analyzer-prompt.md`, and open what their claims cite, as in 1. Where one goes against a name agreed to, ask again.
6. **AGENTS.md and the version files.** Draft the system's AGENTS.md: what it holds already, unchanged but for a line that gives a fact "This system" gives, which is given once, there, then `agents-seed.md`, in this skill's directory, in place of the recs files' text where it is there already, with each `<…>` replaced by what it asks for. Ask only for what neither the system's files nor the record keeper's answers show: where the history shows one person committing straight to the main branch, leave the line on git worktrees out, and ask nothing of it; where docs/records-store.name is not in the repository, only they can tell you the folder of the records store and the command that starts the service. The two comment lines stay, and each fact of the system stands outside them. Where a tag stands after `tag=` in `references/the-binaries.md`, the first line names it, as in `<!-- The recs files' text, of release v1.1.0, begins here. -->`. For each reification modality draft its version file, docs/reification-code.version for code: one line, the version `recs-db since 1970-01-01T00:00:00.000000000Z` now prints first. Give the path of the whole draft, kept outside the repository, and show every line that differs from the seed, removals included, each line it held that you changed, and each version file; wait. Where they reword a line, redraft and show it again. Once they agree, write these files and commit them alone.
7. **The copy.** Back the records up from the first day, with a copy of the records store in the repository, where the service runs on the record keeper's machine. It runs on the one docs/records-service.place names, or on theirs where there is no such file. Where it runs on another, make none, tell them that no copy was made from here, and go on to 8. Otherwise add the lines `.cypherlite.lock` and `.cypherlite.writer` to .gitignore, where it lacks them, and commit that file alone: they are no part of the copy. Then run the command that makes a copy, as the system's AGENTS.md now gives it; it commits the copy alone. Where that commit or the command fails, tell the record keeper what failed, in the words it said, and that the start of the records is not finished, as no copy is committed; try no second time, undo nothing, and stop.
8. **The records, one use case at a time.** Take, in this order, the use case at the heart of the core domain, with the records its steps name; each use case in active development, with the records its steps name; and last the architectural decisions the reification follows. For each:
   - Draw it from what the system holds, as the table below says, and ask the record keeper for the rest.
   - Show them the use case's steps and extensions, and beside each step the titles of the records it names, and each new UL term it or they use, with the definition you would give it, before you write those records out.
   - The record keeper changes the standing records with it: the use case and the records its steps name, the UL terms and bounded contexts they need among them, go in one proposal, as a use case has to lead to each record a proposal adds. Begin the next once they have agreed to this one.
   - An architectural decision found on the way waits until each of those use cases stands: note it, cite it nowhere yet, and go on. It then goes in one proposal with the successor of the use case whose step cites it, or of the record that says what holds, where it says why; one proposal may hold several.
9. **Hand over the follow-ups.** Kickstart writes records, their copy in the repository, AGENTS.md, the version files, `.gitignore` and the knowledge base, and no code, test or comment, even where the record keeper agrees to the change. List every change the records now call for (renames, reworded messages, comments that contradict a record or point at none, missing tests) for the record keeper to direct through recs-writing-records and the development flow.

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
| "One list of UL terms for the whole system" | A word that means two things is a UL term in each of two bounded contexts. Find them before you define anything. |
| "The comment explains it" | A comment is a claim to check. It may be out of date. |
| "While I'm here, let me record the rest of the system" | The rest of the records come later, each with the change that needs it. |
| "The record keeper agreed, so I'll fix the code now" | Nothing in the reification changes here. List the change for the record keeper to direct. |
| "It happens at night, so that is an architectural decision" | When something happens is a step or a trigger of a use case, and what bounds it is a business rule. Only what those who use the system cannot observe, how its inside is built or why it was made this way, is an architectural decision. |
| "I only removed a sentence from the seed" | A removal is a change. Show it. |
