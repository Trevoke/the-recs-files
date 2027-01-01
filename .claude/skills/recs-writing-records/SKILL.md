---
name: recs-writing-records
description: Use when the record keeper changes the standing records - a decision or a UL term to record, a record to supersede or retire, a proposal to review, agree to, revise or abandon — for systems that keep records as their source of truth.
---

# Writing Records

## Overview

The records change only through a proposal the record keeper agrees to. You draft the proposal and send it with recs-db; it stands only once the record keeper agrees and recs-db accepts it. Draft no record change the record keeper has not asked for.

An accepted record is never edited. Every change to what it says, its title and a typo included, is a successor that supersedes it.

**Announce at start:** "I'm using the recs-writing-records skill to change the records."

Read the records with recs-db: `recs-db show ID` for one record, `recs-db search WORDS` for the records whose title, text or a section holds any one of the words, whole (at most twenty, without saying that more were found; `--limit N` for up to N), then up to ten standing records nearest in meaning, but for those it has listed already, which may not bear, `recs-db cited-by ID` for the records with an edge to one. Whatever you ask of recs-db, where you called it wrongly, a file it cannot read included, put your call right, make it once more, go on, and tell the record keeper which call you put right; where the second call is wrong too, give them its reply, in the words it said, and stop. Where the service cannot be reached or fails, give the record keeper its reply, in the words it said, and stop.

## The categories

The ten categories are those of step 1 below, each with its prefix. `recs-db projection PREFIX` lists a category's standing records, and with `--proposed` its proposed ones; `recs-db projection UL` lists the bounded contexts, and `recs-db projection UL BC-N` the UL terms of one.

## Making a proposal

1. **Place it.** Split it first, where it holds two decisions, each of which could change while the other does not. Most hold one. Three are easily missed:
   - why one way was taken over another that would work, and what it costs, beside what now holds; where that is an architectural decision itself, its reason stays in it;
   - the very words a person reads, or the very way something is written for a program to read, inside a rule or a step;
   - what a word means, beside what is said with it.

   What only completes the rest stays with it: a condition, an exception, what becomes of whatever breaks a rule. A reason that weighs no other way makes no record.

   Then ask of each record, in this order. The first yes is its category:
   1. Does it say what a word means? A ubiquitous language term (UL), a UL term for short. Or what one part of the work, with a language of its own, is there for? A bounded context (BC).
   2. Does it say what someone, or the system, does to reach a goal, step after step, or what is done when a step goes otherwise, as when a wait runs out? A use case (UC).
   3. Does it say what a person is shown? What a reply or a screen tells them, or a part of one: a UI record (UI). How one building block looks or is worded, whatever reply or screen it stands in: a style guide record (SG).
   4. Is it something those who use the system cannot observe: how the inside is built, or why it was made this way and not another? An architectural decision (ADR).
   5. Does it say how a file, a text or a message is written, what stands in it, in what order and with what marks? An I/O record (IO). Or which parts one thing has, however it is written, and what each may hold? A data description (DD).
   6. Does it say how long a use case may take to reach its goal, or how often it happens? A performance record (PERF).
   7. Otherwise it says what must hold, or what follows from what, on every occasion and between one thing and another: a business rule (BR).

   Where why a way was taken is split from what now holds, the record of what holds cites the architectural decision in what it says (`…, as [[?why]] gives`), where its category points to one, and the architectural decision does not cite it. Where the tests do not settle the category, ask the record keeper which category it goes in, with what each test found.
2. **Validate that no standing record decides it,** from the category's projection and `recs-db search`, asked what it would decide in a sentence of your own; open each in either list that might. Only standing records count: a proposed record decides nothing.
   Where a standing record already decides it, ask the record keeper whether to supersede that record (below); where they leave it as it is, stop.
3. **Draft it** in its category's form, from the template in `assets/` and the example in `references/`, each named for the category (`assets/use-case.org`, `references/use-case.md`); a performance record has neither yet. Replace each `<slot>`, and leave out each edge, section or line the record has none of. Name each record the proposal adds by a handle (`?renew`), never an identifier: the service draws the identifiers. A second decision found while drafting goes back to step 1. Then:
   - **No word takes a second meaning unasked,** even one the record keeper chose. Before the dry run, compare each word of the draft with what it means in the standing records of its bounded context: a loan is due on its last day, a fine that is due is owed. Where none of them uses it as you do, and a reader could take one meaning for the other, stop and propose nothing: show the record keeper each meaning, with a record that uses it so, and ask whether the word may keep them all. Where they give one another word, your draft says it, and each standing record that used the first word so takes a successor.
   - Where the record rests on what another record says, cite that record; never restate it. Its text gives the citation with the sections its edge has and no words, not as `recs-db show` prints it: `[[EX-12 §2]]` for the edge `EX-12 §2 from 3b`. Only a UL term it uses, or a use case it calls, has the words the sentence says. Where two UL terms would each use the other, reword the definition of one you draft so that it no longer says the other's word: no chain of edges leads back to the record it starts from.
   - Give each section that cites an edge of its own: `EX-12 §2 from 2; EX-12 §2 from 3b`. A section with none to that record goes by the whole record's edge, the one with no "from", and never by another section's: step 3b1 does not go by the edge of 3b. Text outside every section, such as a use case's list of business rules, goes by the whole record's edge too, or, where there is none, by any section's.
   - An image, such as a screenshot or a wireframe, or any other file text cannot hold, is written on one line of the text, in no block, as `[[file:PATH][WORDS]]`: PATH from the folder of the proposal file, and WORDS saying what it shows to a reader who does not open it. recs-db sends the file with the proposal, and the service keeps it. One the service keeps already is written `[[attachment:NAME][WORDS]]` and not sent again: NAME is what follows `/attachments/` in the address `recs-db show` gives for it, and the address itself is refused. What can be written as text, the source of a diagram included, goes in a block instead.
   - A short title that tells a reader of its category why and when to open it.
   - Behaviour that two or more use cases share is a use case of its own, of level Subfunction, that each calls.
   - **Each interest of a use case serves the vision.** Weigh each against `docs/vision.org`: what the stakeholder wants is part of what its one sentence promises, or of a need it says the system meets. Where one is not, even one the record keeper gave you, stop and propose nothing: ask them whether the interest goes or the vision changes. A Subfunction holds no interest, and serves those of the use cases that call it.
4. **A word the records do not define.** Stop before drafting around it. Build candidate words from UL terms the ubiquitous language already defines, none spelled like a UL term of its bounded context, whatever its case, and one concept going by one UL term. Ask the record keeper which word names it, and wait. Once they agree, draft the UL term's record into the same proposal. A UL term you draft that is spelled like another UL term of its bounded context is asked about the same way.
5. **A fact no heading of the knowledge base establishes.** Where the record rests on a fact about the system's subject or its tools, establish it, by a run or from a source, and add it to the knowledge base with where it came from and, where it can be run, the code that shows it and its output. Where neither a run nor a source establishes it, rest nothing on it, add no entry, and tell the record keeper what you looked for, and where.
6. **The use case that governs it.** Find the use case that governs the record and draft its successor, citing the record at the step that governs it. Where that use case already leads to the record this one supersedes, it needs no successor. Where no use case governs it, ask the record keeper which one does.
7. **Find what the proposal changes.**
   - Search and follow edges to find what bears; do not read the store through, but do read each record the edges give, however many.
     `recs-db cited-by` each record the proposal supersedes or retires, then each record that finds, leaving out each edge from a record to what it supersedes. Then `recs-db search`, in words of your own, for what the proposal says, one search for each thing it says. Open each standing record in either list whose title does not rule it out, and keep only those that bear on it: a sentence of the record applies where a sentence of the proposal applies.
     Where it said that some could not be compared yet, search again before you send the proposal.
   - Read each record kept, following its edges on past a record that needs no change of its own.
   - Find each sentence the proposal invalidates: one a sentence of the proposal says otherwise of, where both apply. A sentence applies where its record says, in its first sentence or its title, or else where each record with an edge to it applies. A sentence that cites a record to vary it in a narrower place does not say otherwise of it. A withdrawn or abandoned record holds no invalidated sentence, and neither does a plan.
   - Draft the wording that replaces each invalidated sentence, and a successor for each record that holds one, other than a record the proposal retires, and for each record with an edge to a record the proposal retires, without that edge.
   - Then take each edge to a record the proposal supersedes, of a standing record that the proposal neither retires nor gives a successor, and count the records of the proposal that supersede the record the edge names:
     - Two or more: the edge does not move. Say which of them, and which of their sections, carry what the record rests on: none, one or several. Then draft a successor for the record that holds the edge, with an edge to each that carries it, even where only one does, and none where none does.
     - One: give the successor, and the sections of it the edge moves to: those that carry what the record rests on. Where none of its sections carries it, or the record's category cannot point to the successor's, the edge does not move: draft a successor for the record that holds it, without that edge.
     - Where you cannot tell which successor or sections carry it, ask the record keeper, with the record's citation of the record superseded.
   - A record with a successor in the proposal has no move of any edge, one given before included: its successor has each such edge instead, to each record and section that carries it, once where two come to be one, and none where none does.
   - A record whose edges only move takes no successor, though its text cites the record superseded: as the proposal is accepted, the service moves the edge and rewrites the citation in that text.
8. **Send it.** Write the proposal file from `assets/proposal.org`, as in the example `references/proposal.md`: its title, its source record, each record under its handle, each retirement with its reason, each edge it moves. Dry-run it with `recs-db check form FILE`, then send it with `recs-db propose FILE`, whether its records are new, supersede others, or both. recs-db writes into the file the identifiers the service drew. Where recs-db does not say the proposal was made:
   - recs-db refuses the file, or the service finds it out of its form, as recs-db's "The change is malformed:" says: where the reply says that the file was sent already, or that a record carries an identifier already, the file was sent: take nothing out of it, give the record keeper recs-db's reply, and stop. Otherwise put right what the reply points at, asking the record keeper for what only they know, send the file again, and tell the record keeper what you put right; where recs-db refuses the file a second time, or the service finds it out of its form a second time, change nothing more in it, give the record keeper that reply, and stop.
   - A record it supersedes or retires no longer stands: say "[record] was superseded by [each successor] in the change of [version].", or "[record] was retired in the change of [version].", then "The records are as they were.", with the version and the successors found as in "Superseding and retiring". Where the record keeper asked you, or agreed, to supersede or retire a record, stop there and draft nothing more: they start a new proposal from the records as they now stand. Where they asked you to record something, validate again from step 2.
   - Another write rule refuses it, as recs-db's "The service refused the change:" says: under it recs-db's reply gives, on a line of its own, the title of each business rule or architectural decision that refused. For each, say "`[title of the business rule or architectural decision]` refuses this change:", the title alone, then each thing found on a line of its own, as "- [what the rule found]", in a sentence that names each record by its record name, or, where the file proposes it, by its handle and title (`?renew: Renew a loan`), and each section by its citation (`?renew §3: Renew a loan`). Say a move of an edge as "- the move of the [name of the edge] edge of [citation of the section that holds it] from [citation of what it names] to [citation of where it would move]". Once every rule is given, say "The records are as they were.", or, for a revision or an acceptance, "The change is left as it was proposed."; then draft again from step 3.
   - The service could not be reached, or failed: give the record keeper recs-db's reply, and stop. Before you send the file again, once they have you go on, see whether the proposal was made, by its title and its source record in `recs-db proposals`, or, for a revision, whether what `recs-db proposal TRF-N --file PATH` writes holds what the file changes. Where it was, name the proposal to the record keeper, and do not send the file again.

## Superseding and retiring

First validate that the record still stands (`recs-db show ID`); where it does not, say "[record] was superseded by [each successor] in the change of [version].", or "[record] was retired in the change of [version].", then "The records are as they were.", and stop. Name each record by its identifier and title. `recs-db show ID` gives the version, as "Superseded since" or "Retired since", and `recs-db lineage ID` the successors: name each that change wrote, one whose own `recs-db show ID` says it supersedes this record, neither proposed nor abandoned.

- **Supersede** when the record keeper says what has changed in what a standing record decides. Draft the successor; it names each record it supersedes. One successor may replace several records. Where only part of what the record decides has changed, the part that still holds goes in a successor of its own, carried over in its own words.
- **Retire** when a standing record no longer holds and nothing replaces it. A retirement carries its reason: where the record keeper gives none, ask why the record no longer holds. Where something does replace it, ask whether to supersede it instead.

Then find what the proposal changes and send it, as in steps 7 and 8. Where a write rule refuses a retirement, say so as step 8 does, and find what it changes again.

## Reviewing and agreeing to a proposal

Where the record keeper names no proposal, give them `recs-db proposals`, the open proposals, and let them name it.

1. **Validate it against the standing records:** that each record it supersedes or retires still stands, and, finding what it changes again, that it holds each successor drafted and each move of an edge given. Where a record it supersedes or retires no longer stands, name that record, the change and the successors it wrote, as in "Superseding and retiring", but end with "The change is left as it was proposed.", then validate that no standing record already decides what the proposal records. Where it lacks a successor, name the record it would succeed and each sentence it invalidates there; where it lacks a move, name the record that holds the edge, the edge, and the record superseded. Show it either way, with what you found.
2. **Show it.** `recs-db proposal TRF-N --file PATH` writes the proposal, with each record's text, to PATH. Your reply says what the proposal proposes and retires; gives each proposed record by its record name, then each retirement with its reason quoted, then the path; under "Invalidated sentences", each one with its record's citation, the wording that replaces it, and the successor that holds it; under "Moved edges", each edge the proposal moves; each successor whose only change is its edge; under "Set aside", each record you set aside from those found related, and why, so the record keeper can bring it back by revising. Where the proposal invalidates no sentence, say "This change does not invalidate standing records." in place of "Invalidated sentences"; where it moves no edge, leave out "Moved edges", and where you set no record aside, leave out "Set aside". Mark a title or a word not yet agreed "(candidate)". End: "Agree, revise, defer or abandon?" Where the record keeper asks for a record's second-order effects, find what changes because of it, and what changes because of that, and show them.
3. **Act on the answer, and only on it.**
   - **Agree:** validate again. Where it no longer holds, ask whether to revise it or accept it as it stands, with what you found. Then `recs-db accept TRF-N`.
   - **Revise:** draft each record they change, write a revision file from `assets/revision.org` holding only what it replaces, adds or removes, find what the proposal now changes, and send it with `recs-db revise FILE` (`--dry-run` first); give recs-db's reply and, where it says the proposal was revised, show it again. Where recs-db refuses the file, or the service finds it out of its form, could not be reached, or failed, do as step 8 says. A place that opens with `proposal.` is a move the proposal already holds, counted from 0 among those `recs-db proposal TRF-N` lists, run without `--file`, leaving out the moves of each record the file names: give every move of that record's edges again in the file, put right, or remove them there. Where a record it supersedes or retires no longer stands, validate the proposal again, as in 1, and ask the record keeper what to change; where a write rule refuses it, say so as step 8 does, and draft again. A record the revision removes is abandoned.
   - **Abandon:** `recs-db abandon TRF-N`. The proposal and every record it proposes are abandoned. Where the records store does not hold it, say so as step 8 does where a write rule refuses, ending "The records are as they were."; where it was accepted or abandoned before, say "[identifier and title] was accepted in the change of [version].", or "[identifier and title] was abandoned in the change of [version].", then "The records are as they were."
   - **Defer:** the proposal stays open, for a sitting of its own.
4. **After acceptance,** show the record keeper what now needs attention: each standing record and each open proposal with an edge to a record the proposal superseded or retired, as recs-db's reply gives them. `recs-db check citations` gives each edge of a standing record to a record that no longer stands, whatever proposal took it out of standing, and each standing record no use case leads to. Where the acceptance is refused:
   - A record it supersedes or retires no longer stands: validate it again, from 1.
   - It was accepted or abandoned before: say so as Abandon does.
   - A record of it has an edge to a record that no longer stands and that it does not supersede: say so as step 8 does, the title and then each such edge, followed by what the records now say of the record each edge names; the record keeper revises.
   - Another write rule refuses it: say so as step 8 does; the record keeper revises.
5. **Once it is accepted, see to the copy of the records store,** the backup of the records as they were last agreed to; the record keeper need not ask for it. No agreement waits on the copy: see to it only now. It is made on the machine the service runs on alone: the one `docs/records-service.place` in the system's repository names, or yours where there is no such file. Where that is another machine than yours, leave the copy as it is, ask nothing of it, and tell the record keeper that the agreement stands, that no copy was made from here, and that the next one made on that machine will hold it. Where it is yours, `recs-db check copy`, run in the git worktree the system's AGENTS.md has the copy made in, says whether the copy there, at `records/store`, holds a record change the records store lacks:
   - It holds none: make another copy in its place, and commit it alone, with the command the system's AGENTS.md gives, on the branch its rule for merging asks for, and tell the record keeper you did, and that it is not pushed. Push it only where they tell you to, or where the system's AGENTS.md says to push the copy, and then say that it is pushed: a word there on pushing merged changes alone does not take in the copy. Where the copying or the commit fails, tell them what failed, in the words it said; try no second time, and undo nothing.
   - There is no copy: make none.
   - It holds one, it cannot be read, or, here or in 4, the service could not be reached or failed: leave the copy as it is, commit nothing, and tell the record keeper why: that the copy holds a record change their records store lacks, what recs-db says keeps it from being read, or recs-db's reply.

## Statuses

- **Proposed:** submitted for the record keeper's agreement, and awaiting it. Nothing is based on it.
- **Accepted:** agreed to by the record keeper.
- **Superseded:** withdrawn, and replaced by one or more successors.
- **Retired:** withdrawn, and replaced by nothing.
- **Abandoned:** submitted, and dropped without agreement.

A standing record is an accepted record that is not withdrawn. A withdrawn or abandoned record keeps its text as written, and its identifier is never drawn again.

## Red Flags — STOP

| Excuse | Reality |
|--------|---------|
| "This record change is too small to ask about" | Records change only through a proposal the record keeper agrees to. Draft, show, wait. |
| "I'll call it a 'checker' for now and rename later" | A new UL term enters a record only once the record keeper agrees to it. Propose candidates and wait. |
| "Cutoff and deadline are close enough" | A concept goes by one UL term, and no synonym. |
| "It's only a wording fix, so I'll edit it in place" | Every change to what an accepted record says supersedes it, a wording fix included. |
| "Nothing cites this record any more, so I'll delete it" | Retire it. A withdrawn record stays readable, and its identifier stays taken. |
