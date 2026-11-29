---
name: recs-brainstorming
description: "Use when asked to build, add, change or fix what a system does - a feature, a component, a behaviour - before any record, plan or implementation for it — for projects that keep records as their source of truth."
---

# Brainstorming Ideas Into Designs

## Temporary: where the records are (rework, 2026-11-28)

The records are in the records database, read through `recs-db` against the records service. `docs/` is a stale snapshot: do not read records from it. Wherever this skill says to open a record's file or read it from disk, run `recs-db show <ID>` instead (IDs are full, e.g. `UL-20261128-x9mt`).

- Run `recs-db` from inside `recs_db/` (`cd recs_db && ./recs-db ...`); elsewhere it fails with "corrupt atom table".
- Start the service if `curl -s 127.0.0.1:4790/projections/ADR` shows nothing: from `service/`, `RECS_RELATE_BIN=$PWD/../.relate/bin/relate nohup mix run --no-halt </dev/null >"${TMPDIR:-/tmp}/recs-service.log" 2>&1 &`, note the pid, wait about 20 seconds. Stop it by that pid when done, and leave no shell waiting on stdin.
- `show ID` reads a record. `search WORDS...` finds records by words. `projection KIND` lists the standing records of a kind (`--proposed` for proposals).
- `cites ID`, `cited-by ID`, `uses ID` give a record's outgoing and incoming citations and uses. `lineage ID` gives what it supersedes. `context UW-ID` gives a user workflow with its neighbourhood. `check citations` lists standing records citing one no longer standing.
- Drafts of record changes in progress are under `rework-material/drafts/`; the record keeper's working decisions are in `rework.org`.
- Never run `propose`, `supersede`, `revise`, `accept`, `abandon` or `retire`, and never write to the records database. A record change is made only at the record keeper's direction, by the foreman.

## Overview

Help turn ideas into fully formed designs and specs through natural collaborative dialogue, grounded in the project's records.

Start by reading the project's records, then ask questions one at a time to refine the idea. Once you understand what you're building, present the design in small sections (200-300 words), checking after each section whether it looks right so far. Then route each validated decision to the category it belongs in.

## The Process

**Reading the records first:**
- Before any dialogue, read the project's records - the project's AGENTS.md says where they live. Commonly: user workflows, architectural decisions, features, a ubiquitous language, and a message catalog.
- Cite a record the first time a reply refers to it ("that touches `UW-4: Import contacts from a spreadsheet`"), and refer to it again by its citation or its title, in backticks; never a paraphrase where a record already says it.
- Read which realization modalities AGENTS.md names: the forms the project's realization takes, such as code or skill text. Where it names none, ask the record keeper to choose one before anything else, and once they have, name it in AGENTS.md. Work only in a modality the record keeper chose; files already in the project are not a choice.
- Check out the current project state too (files, docs, recent commits).

**Understanding the idea:**
- Ask questions one at a time to refine the idea
- Prefer multiple choice questions when possible, but open-ended is fine too
- Only one question per message - if a topic needs more exploration, break it into multiple questions
- Focus on understanding: purpose, constraints, success criteria - and which existing records the idea touches, extends, or contradicts

**Exploring approaches:**
- Propose 2-3 different approaches with trade-offs
- Present options conversationally with your recommendation and reasoning
- Lead with your recommended option and explain why

**Presenting the design:**
- Once you believe you understand what you're building, present the design
- Break it into sections of 200-300 words
- Ask after each section whether it looks right so far
- Cover: surface (what each thing takes, what it produces), architecture, components, data flow, error handling, testing
- Be ready to go back and clarify if something doesn't make sense

## Speak using the ubiquitous language

A project that keeps a ubiquitous language owns its words (check AGENTS.md and the records).

- One word per concept, and always the project's word. Never rotate synonyms for variety — if the project says "interlock," it is never "gate," "threshold," or "guard."
- Never write a new term into any file — a record, a plan, a comment, code, a test name, a commit message — before the record keeper has agreed to that specific word. Propose candidates, wait, then sweep the agreed word everywhere in one pass.
- Where a word seems missing, first combine terms the project already owns (an "order" that needs checking gets an "order validator," not a "checker") before proposing a new one.

This holds during the dialogue too: candidate words are discussed freely in conversation, but none lands in any file until the record keeper has agreed to it.

## After the Design

**Deriving features from the user workflows:**

Before routing, walk every step and extension of each user workflow the design touches. Each step or extension where the system takes something from the user or gives something back is a feature, and the workflow refers to it. For each one:

- A feature already covers it → the workflow refers to that feature. If the design changes what the feature takes or produces, that is a new feature record superseding it.
- No feature covers it → propose a new feature record.

One feature may serve steps in several workflows, so search the features by the words the surface would use before proposing a new one. An interface no user meets is not a feature; it stays in the design document.

**Routing decisions to their categories:**

Walk each validated decision through the placement tests and route it to its category:

| The decision is... | It routes to... |
|---|---|
| What users must be able to do | A user workflow |
| A thing's surface - what it takes and what it produces; describing it names a verb, an argument, or a sequence of events | A feature |
| An invariant and its why - a word or pattern that would retire if the realization changed | An architectural decision |
| What a word means, in a sentence or two, no behaviour | The ubiquitous language |
| Exact refusal or error text | The message catalog |

Propose each record change to the record keeper - by category, with the record name of any record it supersedes - and wait. A change that supersedes a record or moves a word's meaning is proposed together with the sentences elsewhere it makes false; recs-writing-records finds those before anything is shown, so agreement covers the consequences and not only the record. Records change only at the record keeper's direction; use recs-writing-records to write the agreed ones. Never write into a record unbidden.

**Documenting what remains:**
- What routing leaves behind - purely implementation-level decisions - goes to `docs/plans/YYYY-MM-DD-<topic>-design.md`
- Design-doc decisions are not citable from code comments; if code needs to justify itself against a decision, that decision needs a record. A reason the code does not show ("X is done in Y way because the platform does Z") goes into the knowledge base, and the comment cites its heading.
- Use elements-of-style:writing-clearly-and-concisely skill if available
- Commit the design document to git: imperative subject of about 50 characters, blank line, body explaining why; conventional-commit types (feat:, fix:, docs:, refactor:) welcome

**Implementation (if continuing):**
- Ask: "Ready to set up for implementation?"
- Use recs-using-git-worktrees to create isolated workspace
- Use recs-writing-plans to create detailed implementation plan

## Key Principles

- **Records first** - Read the records before the dialogue, and speak in record names
- **One question at a time** - Don't overwhelm with multiple questions
- **Multiple choice preferred** - Easier to answer than open-ended when possible
- **YAGNI ruthlessly** - Remove unnecessary features from all designs
- **Explore alternatives** - Always propose 2-3 approaches before settling
- **Incremental validation** - Present design in sections, validate each
- **The project's word, or no word** - Candidate terms land in no file until agreed
- **Workflows yield features** - Every step and extension the design touches is checked for the feature it refers to
- **Route, then propose** - Every validated decision finds its category; a superseding record is proposed with what it falsifies, and record changes are never written unbidden
- **Be flexible** - Go back and clarify when something doesn't make sense
