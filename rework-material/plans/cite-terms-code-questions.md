# Questions for the record keeper: the code that realizes TRF-114

`TRF-114: Cite each term a sentence uses and each use case a step calls, with the words the sentence says` (accepted 2026-12-07T00:21:51Z). The plan beside this file (`cite-terms-code.md`) does not stop on the question below: it builds what the records say and leaves the check out until the record keeper answers.

## The question: does anything check that a record's text and its edges agree?

From the vision: "Every record keeper holds the whole truth of their system in records that never contradict one another", and "Changing their mind safely, where a change leaves an older sentence untrue and nobody sees it until it breaks something."

We are in `UC-79 §4, §6: Create a proposal`, and in `UC-84 §2, §2b: Send a proposal`, which §6 calls.
- §4 (UC-79): the agent drafts the record in its category's form (`UC-76 §2: Draft a record in its category's form`)
- §6 (UC-79): the agent sends the proposal
- §2 (UC-84): the recs files make the proposal, or revise it
- §2b (UC-84): a write rule refuses the proposal; the agent tells the record keeper each rule that refused it and what it found

`ADR-86 §Decision, §Consequences: A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says`
- §Decision: "We will write each uses edge where a sentence uses the term, and each calls edge where a step calls the use case, in double brackets ... A record that uses a term has a uses edge to it. What a record's text cites in double brackets is one of the record's edges."
- §Consequences: "An edge the text cites is an edge the record has, so the text and the edges cannot part."

`IO-68: An edge is written in a record's text as the handle or identifier of the record it names and the sections it means, and a term's or a called use case's with the words its sentence says, in double brackets` gives the writer each of those duties, and gives recs-db and the service none that checks them: recs-db sends the text, shows it, and reads no edge inside a block; the service replaces handles and moves edges.

`IO-70: A record in a file is a heading of its handle or identifier and its title, its kind and edges, and its text` makes recs-db refuse a file "where a handle in an edge or a text heads no record of the file", and nothing about an identifier in the text that is none of the record's edges.

The situation: the records say the text and the edges cannot part, and say it of the writer; no record says recs-db or the service checks it, in either direction (each bracket is one of the record's edges; each uses and calls edge is bracketed where a sentence makes it). No write rule in `service/priv/rules/` checks it today, and `ADR-61: A record's text cites each of its edges without the record name of the record it names`, which `ADR-86` supersedes, said the same with no check either.

The one where Ola brackets a term her record holds no uses edge to

`UL-36: Quote` stands. Ola's proposal file holds, on lines 1-5:

```org
* ?expiry Expiry date
:PROPERTIES:
:KIND: UL
:END:
The last day on which a [[UL-36][quote]] can be accepted.
```

Under no check (what the records give the code now):
1. Ola sends the proposal on 7 December at 10:00.
2. The service makes TRF-115; `?expiry` is drawn as UL-60, its text cites UL-36 and it holds no uses edge to it.
3. Ola agrees to TRF-115 on 7 December at 10:05.
4. On 9 December a proposal supersedes `UL-36: Quote` with UL-61. UL-60 holds no edge to UL-36, so no move is held for it, and agreement is not refused.
5. UL-60's text still says `[[UL-36][quote]]`, and `recs-db check citations`, which reads edges, does not list it.

Under a check in recs-db, as for a handle that heads no record:
1. Ola sends the proposal on 7 December at 10:00.
2. recs-db refuses the file, pointing at line 5, and sends nothing.

Under a write rule in the service:
1. Ola sends the proposal on 7 December at 10:00.
2. The service refuses it, and the agent tells Ola the rule and what it found, as `UI-25: The reply that tells the record keeper why a write rule refused a change` gives.

Question: at step 2, is the proposal made, refused by recs-db, or refused by a write rule? And if it is checked, is it checked in the one direction (each bracket is an edge), or both (each uses and calls edge is also bracketed)? A check in both directions refuses any record that uses a term with no bracket until the bracketing pass has given each such record a successor; each check, wherever it sits, is a record change (a business rule, and an IO or ADR record for where it runs) before it is code.

## Also open

- A described edge whose move names sections: `IO-68`'s grammar gives a described edge no sections, so where a uses or calls edge moves to sections of a successor, the plan rewrites only the identifier in the text; no record says whether such a move can occur.
- A shown edge copied back as text: recs-db shows `[[IO-13]]` as `[[IO-13][IO-13: A record is named in a file by its handle or its identifier]]`, which reads as a described edge if an agent copies it from a review file into a proposal or revision file; no record says recs-db refuses it.
- A belongs-to edge stays uncited in the text (rework.org, the foreman's reading, not yet ruled); the plan's code reads no such bracket either way.
- The writer's side of `IO-68` and of `IO-69: A data description's text is a line citing its edges, where it cites any, and one Lean block that defines one type, with a docstring on it and on each field and case, and its invariants numbered`, and the 'Set aside' part of `UI-30: The reply that shows a proposal`, are the agent's to write: they are realized in the `recs-*` skill text, not in this plan's code.
