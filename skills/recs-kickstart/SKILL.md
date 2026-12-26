---
name: recs-kickstart
description: Use when the record keeper wants to start the records of a system that has a reification, such as code, and keeps no records yet, or only scattered docs — before any other recs-* skill can be used there.
---

# Kickstarting a System's Records

## Overview

Start the records of a system that already does its work: its vision, the use case at the heart of its core domain, the use cases in active development, and the records they touch. What the system does is drawn from what it holds; why it does it, and what its words mean, come from the record keeper. No record stands before the record keeper agrees to it, and nothing in the reification changes. The rest of the records come later, each with the change that needs it.

**Announce at start:** "I'm using the recs-kickstart skill to start the system's records."

Until the system's own AGENTS.md is drafted, talk to the record keeper as `agents-seed.md`, in this skill's directory, says under "How to talk to the record keeper", as far as there is a vision and there are records to cite.

## The Flow

1. **Read what the system holds,** before you ask anything of it: its AGENTS.md, README and docs, any record of a decision among them, its history, the bodies of the commits included, and its reification. Where the repository holds more than one system, ask the record keeper which one's records to start. Then dispatch two subagents in parallel, with the texts of `entry-point-analyzer-prompt.md` and `history-analyzer-prompt.md`. Open each file and line, and each commit, that a claim of theirs cites before the claim reaches the record keeper: a subagent's report is not evidence.
2. **The reification modalities.** Before any other question about the system, ask the record keeper to choose its reification modalities, one or several: the forms its reification takes, such as code or skills. Where its AGENTS.md already names them, ask the record keeper to confirm them instead, and to choose where they do not. Files already in the system are not a choice.
3. **The folder of the records store.** Where docs/records-store.name is in the repository, the folder is named: ask nothing, and change nothing in the file. Otherwise ask the record keeper where the system's records store is kept, in the words `references/the-records-store.md` gives, and wait. Where they name no folder, write docs/records-store.name as that file shows, once, and commit it. Where they name a folder of their own, write no such file: keep the folder's absolute path, which the service is started with in 6 and AGENTS.md gives in 7.
4. **The vision.** Draft the system's vision from what you read, and show it to the record keeper, in three parts, each under a heading of its own: the vision, who it serves, and the needs it meets. Write it to docs/vision.org once they agree to it. Where they do not agree, ask whether they can change it: where they can, they reword it, and you show the draft again; where they cannot, say that the system's records cannot be started without a vision they agree to, and stop.
5. **The names.** Name with the record keeper, one question at a time as `interviewing.md` says: the product's core domain; its bounded contexts; the use case at the heart of the core domain; and the use cases in active development. Draw each name you offer from what you read. A word that means two things in two parts of the system is a sign of two bounded contexts. Write none of them down yet: each bounded context is a record of its own category, and every domain term belongs to its bounded context, and both come in 6 with the use case that needs them. Once the use cases are named, dispatch two subagents in parallel, with the texts of `domain-name-analyzer-prompt.md` and `failure-text-analyzer-prompt.md`, and open what their claims cite, as in 1. Where one goes against a name agreed to, ask again.
6. **One category at a time:** vision → core user workflow → in-development workflows → features → message catalog → architectural decisions. For each:
   - show the **titles** first — a title is a headline, so the list is the skeleton;
   - then bodies, **at most 5–8 per batch**, items needing judgement first;
   - write an agreed batch through recs-writing-records before showing the next.
7. **AGENTS.md.** Draft the target's AGENTS.md from `agents-seed.md` in this skill's directory, with each `<…>` in it replaced by what it asks for: the reification modalities, with where each lives and how it is checked; where the service is, the place the seed gives unless the record keeper named another; the folder of the records store; whether git worktrees are used, and how; and how the work is recorded and a change is merged. Ask only for what neither the system's files nor the record keeper's answers show. Show every line that differs from the seed, removals included; wait. Add a provenance line naming the commit the analysis ran against.
8. **Hand over the follow-ups.** Kickstart writes records, AGENTS.md, `.gitignore` and the knowledge base, and no code, test or comment, even where the record keeper agrees to the change. List every change the records now call for (renames, reworded messages, comments that contradict a record or point at none, missing tests) for the record keeper to direct through recs-writing-records and the development flow.

## What Comes From Where

| Claim | Source | Never |
|---|---|---|
| What the code does | file:line, opened by you | an analyzer's say-so |
| Exact failure text | the string in the code, verbatim | a reworded version |
| Why a decision was made | the record keeper, or a cited commit/PR body | the code alone — a missing why is an open question in the record |
| What a word means | the record keeper | a definition you wrote and they never saw |
| A comment's claim | a question to the record keeper, citing the code it contradicts or confirms | truth |

## Red Flags — STOP

| Thought | Reality |
|---|---|
| "I'll ask all my questions at once to save the record keeper time" | A batch of questions is a blank page. One question, with your recommended answer. |
| "I'll write them all, then ask about the open points" | Every file written before agreement is an unbidden edit. Titles, then a batch, then write. |
| "The record keeper said the word, so I can define it" | The word is agreed; the definition is not until they see it. |
| "I know what Evans says" | Then cite where. A knowledge-base entry without a source is invented. |
| "I'll ask why they chose this storage" | Read the commit bodies first. Ask only what history and code cannot settle. |
| "One glossary for the whole system" | A word that means two things means two contexts. Find them before defining anything. |
| "The comment explains it" | A comment is a claim to check. It may be stale. |
| "While I'm here, let me record the rest of the codebase" | Thin slice. The rest grows through recs-brainstorming. |
| "The record keeper agreed, so I'll fix the code now" | Kickstart writes records. The code change is a follow-up the record keeper directs. |
| "That's a detail of the feature" | When something happens, and where, is a pattern the code follows. If a commit or the code says *when* or *where*, ask whether it is a decision, and ask why. |
| "I only removed a sentence from the seed" | A removal is a change. Show it. |
