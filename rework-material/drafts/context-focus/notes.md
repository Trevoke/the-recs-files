# Notes: The agent performs best with only what the work needs in its context

## What is proposed

From rework.org, "Correction (record keeper, 2026-12-09)": the reason the
records stay focused is not that the agent "holds only what fits its context
window", but that a model performs worse the more divergent information its
context holds. The facts are in two knowledge base entries:
"Content a task does not need in a model's context lowers its accuracy, and
content that resembles what the task needs lowers it most" and "A model's
accuracy falls as its input grows longer, far inside its context window, even
when the task and the evidence stay the same".

One proposal, `proposal.org`, source record `?adr-127`: six successors and
seven moves (ten edges). Nothing is retired, no term is new, no title
changes. Every record named below was opened with `./recs-db show` before it
was used. Each successor's text is the stored text (`--json show`) with only
the replacements below; its edges are the original's, generated from
`--json show`, with each edge to a superseded record pointed at its successor.

## The successors, old and new

1. `?adr-127` succeeds `ADR-127: Ship the system as skills`.
   - §Context, old: "it reads and writes prose, follows instructions written
     as prose, runs recs-db's commands, and holds only what fits its context
     window, and what it does with one instruction varies from run to run."
   - §Context, new: "... runs recs-db's commands, and performs best with only
     what the work needs in its context, and what it does with one instruction
     varies from run to run. Content in its context that the work does not
     need makes it less accurate, most of all content that resembles what the
     work needs, and a longer context alone does too, long before it fills the
     context window."
   - §Consequences, old: "A project's records can outgrow the agent's context
     window, so the skills have it read them in bounded reads, ..."
   - §Consequences, new: "A project's records hold far more than any one piece
     of work needs, so the skills have the agent read them in bounded reads, ..."
   - §Decision and the title: verbatim.
2. `?br-85` succeeds `BR-85: A record cites another record rather than restate it`.
   - Old: "since the agent holds only what fits its context window, as
     [[ADR-127 §Context]] gives"
   - New: "since the agent performs best with only what the work needs in its
     context, as [[?adr-127 §Context]] gives"
3. `?br-88` succeeds `BR-88: A record's title is short and tells a reader of its category why and when to open it`.
   - Old and new as for `?br-85`. The stored citation was the long form
     `[[ADR-127 §Context][ADR-127 §Context: Ship the system as skills]]`; the
     successor writes the short form `[[?adr-127 §Context]]`.
4. `?adr-109` succeeds `ADR-109: Send each record change as its smallest unique representation`.
   Its §Context restates the capacity wording.
   - Old: "an LLM agent, which holds only what fits its context window, and
     every word it reads or writes takes the model's time, as
     [[ADR-127 §Consequences]] gives."
   - New: "an LLM agent, which performs best with only what the work needs in
     its context, and every word it reads or writes takes the model's time, as
     [[?adr-127 §Context, §Consequences]] gives."
   - The edge from §Context now means §Context and §Consequences.
5. `?adr-121` succeeds `ADR-121: The skills and AGENTS.md keep their citations in a reification map`.
   Its §Context restates the capacity wording.
   - Old: "and holds only what fits its context window, as [[ADR-127 §Context]]
     gives: every word of them takes room there on every read. A citation in
     them takes that room and gives the agent nothing it acts on."
   - New: "and performs best with only what the work needs in its context, as
     [[?adr-127 §Context]] gives: every word of them enters its context on
     every read. A citation in them enters it too, and gives the agent nothing
     it acts on."
6. `?adr-125` succeeds `ADR-125: A comment in code or a test is a citation and nothing else`.
   Its §Context restates "takes room", resting on `ADR-121 §Context`.
   - Old: "a citation in them takes room in its context window on every read
     and gives it nothing it acts on, as [[ADR-121 §Context]] gives."
   - New: "a citation in them enters its context on every read and gives it
     nothing it acts on, as [[?adr-121 §Context]] gives."
   - Its §Consequences edge to `ADR-121 §Decision` goes to `?adr-121 §Decision`.

## The moves

By `BR-79: A proposal moves each edge of a standing record to a record it supersedes`;
each to the same sections of the successor, which still carry what the
record rests on:

- to `?adr-127 §Context`: `UC-96: Supersede an accepted record` (3, 4),
  `UC-106: Create a proposal` (2, 4, 5), `UC-107: Retire an accepted record` (4).
- to `?adr-121 §Decision`: `ADR-122: The system lives apart from any project that uses it` (§Consequences).
- to `?adr-109`: `IO-78: A revision file names its proposal and holds only the records, retirements and moves of edges it replaces, adds or removes` (§Context, §Consequences);
  `IO-79: A proposal file holds the proposal's title, its source record, each record it proposes under a handle, each retirement with its reason, and each edge it moves`
  and `IO-80: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves` (§Decision, §Consequences).

`BR-85` and `BR-88` have no citers; `ADR-125` has none. The edges of
`ADR-109`, `ADR-121`, `BR-85` and `BR-88` to `ADR-127`, and of `ADR-125` to
`ADR-121`, need no move: those records are superseded here.

Checked by script: the 10 edges `./recs-db --json cited-by` gives for the six
superseded records, less those held by superseded records, equal the 10 edges
of the file's moves; none missing, none extra.

## Other capacity wording in the store

A scan of every standing record's text (all ten projections, `--json show`)
for "context window", "fits", "room", "outgrow", "holds only":

- All capacity wording is in the six records above.
- `ADR-109 §Context` keeps "passes it through the agent's context window each
  time it is sent": it says what the text passes through, not why the context
  is kept small. Left as it is.
- `ADR-93: Keep the evals' questions in a repository of their own, beside the project`:
  "fits them rather than the records" means matches, not capacity. Left.
- `DD-37` "holds only lowercase letters": unrelated.

## check form

`./recs-db check form /home/stag/src/workbench/recs-files-relatedb/rework-material/drafts/context-focus/proposal.org`, run from `recs_db/`:
```
The change would be applied; nothing was written.
```

## Choices no ruling settles

1. Wording: "performs best with only what the work needs in its context" in
   all five reason clauses, from the brief's suggestion; "context" is used as
   a plain word, not a term (no UL record defines it).
2. `?adr-127 §Context` adds a sentence giving the two facts (content not
   needed, most of all a near-miss; length alone, far inside the window). It
   names no knowledge base entry: a record's text cites records, and no
   record's form says how a decision cites the knowledge base. Should it name
   the two entries?
3. `?adr-127 §Consequences`: "can outgrow the agent's context window" was
   replaced by "hold far more than any one piece of work needs" as the reason
   for bounded reads. The old clause is still true; keeping it beside the new
   one is the other option.
4. `ADR-109`, `ADR-121` and `ADR-125` take successors under item 3 of the
   brief, since each restates the capacity wording; `ADR-125` rests on
   `ADR-127` only through `ADR-121`. "takes room" in `ADR-121` and
   `ADR-125` became "enters its context", as capacity framing too.
5. `?adr-109` cites `?adr-127 §Context, §Consequences` in one citation, in
   place of a second citation in the same sentence.
6. Not in this proposal: the rework.org item that `ADR-121`'s Decision should
   say any project's AGENTS.md. It could ride on `?adr-121`, but it is a
   second decision.
