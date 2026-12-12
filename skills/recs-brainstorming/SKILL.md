---
name: recs-brainstorming
description: Use when the record keeper wants the system to do something it does not yet do, or a reification check finds the reification wrong — for systems that keep records as their source of truth.
---

# Brainstorming

## Overview

Settle the change with the record keeper until each decision it needs stands in a record, agreed to before the reification rests on it. Nothing in the reification changes, and you make no record change the record keeper has not asked for. The work ends with the decisions in the records, and no design document.

**Announce at start:** "I'm using the recs-brainstorming skill to settle the change."

## The process

1. **Start from what the record keeper says the system should do.** Where they refer to a use case, or a step or extension of it, read that use case first, and frame the change from it. Where a reification check found the reification wrong, the change is what differs.
2. **Read the records that bear on the change,** and no others, with recs-db: `recs-db context USE-CASE` for a use case and its neighbourhood, `recs-db show ID` for one record, `recs-db search WORDS` for the records whose text holds the words. Only standing records count: a proposed record decides nothing.
3. **Read the system's reification modalities** from its AGENTS.md. Where it names none, ask the record keeper to choose one, and name the one they choose in AGENTS.md.
4. **Settle each decision the change needs.** Where one standing record decides it, or records put together settle it, say which. Only where neither does, ask the record keeper, framed as AGENTS.md says, and wait: act on nothing the question leaves to them before they answer.
5. **The record keeper changes the standing records with each decision that belongs in a record.** Where an answer needs a record change, say so. Where every decision the change needs already stands, say so, and the work ends.

## Speak using the ubiquitous language

A project that keeps a ubiquitous language owns its words (check AGENTS.md and the records).

- One word per concept, and always the project's word. Never rotate synonyms for variety — if the project says "interlock," it is never "gate," "threshold," or "guard."
- Never write a new term into any file — a record, a plan, a comment, code, a test name, a commit message — before the record keeper has agreed to that specific word. Propose candidates, wait, then sweep the agreed word everywhere in one pass.
- Where a word seems missing, first combine terms the project already owns (an "order" that needs checking gets an "order validator," not a "checker") before proposing a new one.

This holds during the dialogue too: candidate words are discussed freely in conversation, but none lands in any file until the record keeper has agreed to it.
