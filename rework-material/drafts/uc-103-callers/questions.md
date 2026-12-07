# Questions the records do not settle (UC-103 callers)

## Q1. Whether `Answer a question the agent raises` may keep calling the user goals it hands an answer to

The vision: "Every record keeper holds the whole truth of their system in records that never contradict one another, each one short enough to read".

We are in `UC-103 §9a, §9a1, §9a2: Answer a question the agent raises`.
- §9a: the answer needs a record change
- §9a1: the agent says so
- §9a2: the record keeper creates a proposal (calls `UC-93: Create a proposal`) or supersedes an accepted record (calls `UC-96: Supersede an accepted record`); the use case succeeds

and in each extension that is to call it:

`UC-89 §8c, §8c1, §8c2: Find what a proposal changes`
- §8c: the agent cannot tell which successor, or which of its sections, carries what a record rests on
- §8c1: the agent shows the record keeper the record's citation of the superseded record, with each of its successors
- §8c2: the record keeper says which successor and sections carry it, or that none does; back to 8

`UC-93 §2a, §2a1, §2a2: Create a proposal`
- §2a: the placement tests do not settle the category
- §2a1: the agent shows the record keeper what each test found
- §2a2: the record keeper picks the category; continue at 3

`UC-100 §2a, §2a1, §2a2, §2c, §2c1, §2c2: Draft a record in its category's form`
- §2a: the record needs a term the ubiquitous language does not define
- §2a1: the agent offers candidate words, built from terms the ubiquitous language already defines
- §2a2: the record keeper agrees to one
- §2c: the record is a term spelled like another term of its bounded context
- §2c1: the agent names that term to the record keeper, and offers candidate words
- §2c2: the record keeper agrees to one; back to 2

The situation: each of these extensions is to call `Answer a question the agent raises`, as you agreed, and every such call closes a chain of edges back through §9a2, a question because the asking would otherwise stay said in four places, which the records' never contradicting one another rests on.

The words: `UL-74: Agent` (Record management), `UL-6: Record keeper` (Record management), `UL-72: Record change` (Record management), `UL-78: Edge` (Record management).

The rule: `BR-67 §1, §2: No chain of edges leads back to the record it starts from`.
- §1: an I/O format that cites the one that cites it breaks the rule
- §2: three decisions closing a loop break it

I take it to apply to calls edges as to citations (rework.org, 2026-12-03: "No edges form a loop anywhere in the graph"), with the service checking chains of up to eleven edges, as `ADR-112: Check for a chain of edges leading back to its start up to eleven edges long, and let a longer one through` gives. The chains are three edges long:
- `Find what a proposal changes` calls `Answer a question the agent raises`, which calls `Supersede an accepted record` (and `Create a proposal`), which calls `Find what a proposal changes`;
- `Create a proposal` calls `Answer a question the agent raises`, which calls `Create a proposal`;
- `Draft a record in its category's form` calls `Answer a question the agent raises`, which calls `Create a proposal`, which calls `Draft a record in its category's form`.

A dry run confirms the first: `loop-probe.org` here, a successor of `Find what a proposal changes` whose §8c1 calls `Answer a question the agent raises`, is refused by `no_chain_of_edges_leads_back_to_the_record_it_starts_from` (chain: the successor, UC-103, UC-96, UC-89), and by no other write rule.

I am unsure whether §9a2 needs its calls. When a caller asks, the caller is already making the record change, and Cockburn has the calling use case build on the success or failure of the step naming the sub use case (`docs/knowledge-base/cockburn-use-cases.org`, "Extensions"); a subfunction calling a user goal also runs against "Subfunction-level goals are those required to carry out user goals" (`cockburn-gives-shared-behaviour-…org`). But when you raise the question yourself (the trigger's "or the record keeper asks about one"), §9a2 is what says the answer goes on into a proposal.

The one where the agent cannot tell which successor carries a citation
Rule: No chain of edges leads back to the record it starts from.
Given Ola is creating a proposal that splits "Renew a loan" into "Renew a loan once" and "Renew a reserved loan"
  And the standing record "The renewal screen" cites "Renew a loan §2", and the agent cannot tell which successor carries it
  And the options are:
      (a) `Answer a question the agent raises` §9a ends where the answer needs a record change: the agent says so, and the use case succeeds, calling nothing; the caller, or Ola's own `Change the standing records`, makes the change
      (b) §9a2 keeps calling `Create a proposal` and `Supersede an accepted record`
When the agent asks Ola which successor carries what "The renewal screen" rests on
Then (a) the agent asks through `Answer a question the agent raises`, and Ola's answer goes back to `Find what a proposal changes` §8, which moves the edge; the four places that ask say it once
   | (b) `Find what a proposal changes` asks in its own words, as today, since its call of `Answer a question the agent raises` is refused; so do `Create a proposal` and `Draft a record in its category's form`

Question: at the Then, (a) or (b)?

Also open: which of `Answer a question the agent raises` and `Draft a record in its category's form` holds offering candidate words (it turns on Q1: under (a), the drafting check and the chain rule put it in `Answer a question the agent raises`, whose §3b would then end at the question, as §3a does; see notes.md).
Also open: `UC-93 §3a: Create a proposal`, `UC-95 §1a, §3a: Retire an accepted record`, `UC-102 §4a: Agree to a proposal` and `UC-92 §2a: Review a proposal` also leave a choice to the record keeper; whether any of them calls `Answer a question the agent raises`.
