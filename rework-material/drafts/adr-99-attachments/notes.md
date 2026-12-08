# Notes: Keep each category's template and examples as attachments in the knowledge base

## What is proposed

From rework.org, "Open items from the skills analysis, 2026-12-08", the item
"How to write each kind of record becomes records", the sub-item that begins
"Templates and examples are not records (record keeper, 2026-12-08)". One
proposal, `proposal.org`, source record `?adr-99`: one successor, one new term,
and six moves (nine edges). Nothing is retired.

Every record named below was opened with `./recs-db show` before it was used.

## The successor

`?adr-99: Ship the system as skills` supersedes
`ADR-99: Ship the system as skills`. The title stays: the system still ships
as skills.

- §Context and §Decision: verbatim.
- §Consequences: verbatim but for one sentence.
  - Was: "Each category's template ships in a skill's =assets/= and its
    examples in that skill's =references/=, loaded when needed."
  - Now: "Each category's template and its examples are kept as files in the
    knowledge base, each an attachment of the record that gives the category's
    form, which points to it; reification uses the attachments, and the skills
    carry what reification makes of them, loaded when needed."
- Edges: every edge of `ADR-99`, from the same section, plus two from
  §Consequences: a uses edge to `UL-81: Reification` (Record reification) and
  one to `?attachment`.
- Each citation in the text is written in the short form, `[[ADR-104 §Decision]]`,
  as the prior draft wrote it; recs-db shows it with its title.
- The sentence says nothing of how the graph holds an attachment, and names no
  path: "the knowledge base", not a folder.

## The new term

`?attachment: Attachment` (Record management):
"A file kept outside the records that a record points to, which holds what a
record's text cannot, such as a category's template or an example of it."

- Genus: a file. Difference: outside the records, pointed to by a record,
  holding what a record's text cannot. No behaviour.
- Uses `UL-1: Record` and `UL-49: Category` (Record management).
- The record keeper agreed the word "attachment" (rework.org, 2026-12-08).
- `BR-82: No two terms of one bounded context are spelled alike`: no term of
  Record management is spelled "Attachment" (`./recs-db projection UL`), and
  `./recs-db search attachment` finds nothing.

## The moves

`BR-79: A proposal moves each edge of a standing record to a record it supersedes`
asks a move for each edge of a standing record to `ADR-99`. Built from
`./recs-db cited-by ADR-99`:

- `ADR-109: Send each record change as its smallest unique representation`,
  §Context cites §Consequences. It rests on "takes the model's time", a
  sentence that stays.
- `ADR-121: The skills and AGENTS.md keep their citations in a reification map`, §Context cites §Context.
- `BR-85: A record cites another record rather than restate it`, the whole record cites §Context.
- `UC-96: Supersede an accepted record`, steps 3 and 4 cite §Context.
- `UC-106: Create a proposal`, steps 2, 4 and 5 cite §Context.
- `UC-107: Retire an accepted record`, step 4 cites §Context.

Each moves to the same section of `?adr-99`. §Context is unchanged, so no
citing sentence is invalidated. `check form` does not check that the moves are
complete; they are complete because they were built from `cited-by`.

## For the record keeper to decide

1. The next sentence of §Consequences, kept verbatim, says "A word it coins or
   drifts to". "It" meant the agent before; it now follows a sentence whose
   last subject is reification. Keep it verbatim, or write "the agent"?
2. The successor gives no reason why the files sit in the knowledge base (the
   ruling's "they are the source of how records are written: knowledge").
   Should §Consequences say it, or §Context?
3. No record yet gives a category's form for six categories (UI, SG, IO, PERF,
   UL, BC). The sentence speaks of "the record that gives the category's form".
   It holds once those records exist; until then those categories have no
   record to hold their attachments.
4. `UC-108: Draft a record in its category's form` §1 says "The system gives
   the agent the template and the examples". It is not invalidated, but a
   later successor may say it gives the attachments. Not in this proposal:
   one decision.
5. The knowledge base has no term. `ADR-98: Write the knowledge base in org`
   says what it holds, in plain words. Is a term wanted?

## check form

`./recs-db check form ../rework-material/drafts/adr-99-attachments/proposal.org`, run from `recs_db/`:
```
The change would be applied; nothing was written.
```
