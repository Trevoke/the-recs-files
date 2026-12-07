# Held terms not found: a verdict for each edge

The edges review.md lists under "Held terms not found", every subsection but "Only inside the underlined phrase of a call". The brief said 33; the subsections hold 35 (13 + 6 + 3 + 1 + 9 + 1 + 2): the two of "Only inside the longer term UL-6" are included.

Each record and term was read with `./recs-db show`. Stored text cites a record as `[[ID §section]]`, without its title. A rewording gives the sentence as the text holds it, with its line breaks joined.

## ODD

### `UC-48: Change the standing records`, `UC-78: Review a proposal`, `UC-79: Create a proposal`, `UC-80: Validate a proposal against the standing records`, `UC-81: Retire an accepted record`, `UC-82: Supersede an accepted record`: whole record, `UL-31: Recs files` (6 edges)
- Verdict: ODD. The recommendation is to bracket the term in the Scope section: `The [[UL-31][recs files]]`.
- Reason: in each of these use cases, "The recs files" appears only in its Scope section. The edge rests on the term's meaning, because the recs files are the use case's scope. A field is the body of its section, as `IO-53` gives it, so a bracket there would carry into the `scope` field. No record says whether a field may hold a bracket. review.md has a heading "Cited in a use case's scope, or inside quotes, the only place the text says it", but no edge is listed under it. `UC-74`, `UC-76`, `UC-77`, `UC-85`, `UC-86` and `UC-87` cite the same edge in a step instead.

## REWORD

### `ADR-79: Number each kind of record, and proposals, from a sequence of its own that the service draws`, at Consequences, `UL-40: Proposal`
- Reason: the section says "a draft" for what names a new record by a handle. A handle is "the name a proposal gives a record it proposes". The other trace of a proposal in the section is the identifier TRF-13. DROP is the alternative, if "draft" is meant to be the file before it is sent.
- Before: `Only the service knows the next number, so a draft cannot know its records' numbers: it names each new record by a handle of its own, which the service replaces, in the records' text and edges, with the number it draws.`
- After: `Only the service knows the next number, so a [[UL-40][proposal]] cannot know its records' numbers: it names each new record by a handle of its own, which the service replaces, in the records' text and edges, with the number it draws.`

### `ADR-83: Migrate the records once: …`, at Decision, `UL-20: Retired`
- Reason: "the direct retirement" is the record Context says was "retired directly". The status is meant. "Retirement" is UL-43's word, and UL-43 is a record a proposal would retire, which this record was not.
- Before: `We will run one migration that writes a proposal node for each past proposal, and one for the direct retirement, at their original versions and outside the clock node, …`
- After: `We will run one migration that writes a proposal node for each past proposal, and one for the record [[UL-20][retired]] directly, at their original versions and outside the clock node, …`

### `ADR-87: Each term and each bounded context is a record of its own`, at Context, `UL-7: Successor`
- Reason: "a new record that supersedes it" is what a successor is. The pass adds a bracket for `UL-19: Superseded` at "superseded" in the same section, so that term stays cited.
- Before: `Every change to an accepted record is a new record that supersedes it, as [[ADR-85 §Decision]] gives, and a term without an identifier could not be superseded.`
- After: `Every change to an accepted record is a [[UL-7][successor]] of it, as [[ADR-85 §Decision]] gives, and a term without an identifier could not be superseded.`

### `ADR-87: Each term and each bounded context is a record of its own`, at Decision, `UL-3: Category`
- Reason: the section says "kind", the word UL-3 is defined by ("The kind a record is … the prefix of its identifier"). A bracket's words are a form of the term, not a synonym, so the section says the term.
- Before: `We will keep each term as a ubiquitous language record, and each bounded context as a record of its own kind, prefix BC, and link each term to its bounded context by an edge.`
- After: `We will keep each term as a ubiquitous language record, and each bounded context as a record of its own [[UL-3][category]], prefix BC, and link each term to its bounded context by an edge.`

### `IO-46: A review file holds the proposal's name and status, each record's text, each retirement's reason and each edge it moves`, whole record, `UL-43: Retirement`
- Reason: the retired part is a retirement, a record the proposal retires with its reason. The title says "retirement", but the text gives the definition instead of the word.
- Before: `- retired: each record the proposal retires, by its record name, in identifier order, with the reason.`
- After: `- retired: each [[UL-43][retirement]] of the proposal: the record it retires, by its record name, in identifier order, with the reason.`

### `IO-69: A data description's text is a line citing its edges, …`, whole record, `UL-44: Handle`
- Reason: `?identifier` is a handle, and the prose after the first example says "drafted as" for it.
- Before: `One type, Retirement, built from the data description drafted as ?identifier, which the line before the block cites as the record's one IMPORTS edge; …`
- After: `One type, Retirement, built from the data description whose [[UL-44][handle]] is ?identifier, which the line before the block cites as the record's one IMPORTS edge; …`

### `DD-34: A move of an edge is an edge of a standing record, and the record of the proposal and sections it moves to`, whole record, `UL-7: Successor`
- Reason: the field is named `successor`, but its docstring describes the successor without saying the word. IO-69 says a data description's uses are cited in its citation line with the words its docstrings say, so the docstring must say the word.
- Before: `/-- The handle of the record of the proposal that the edge moves to. -/`
- After: `/-- The handle of the successor that the edge moves to. -/`, and the citation line gains `[[UL-7][successor]]`.

### `DD-35: A proposal is its title, its source record, the records it proposes, the records it would retire and the edges it moves`, whole record, `UL-43: Retirement`
- Reason: the field `retirements : List Retirement` is UL-43, but its docstring gives the definition instead of the word.
- Before: `/-- Each record the proposal would retire, in the order it was written. -/`
- After: `/-- Each retirement of the proposal, in the order it was written. -/`, and the citation line gains `[[UL-43][retirement]]`.

### `UI-15: The reply that tells the record keeper a record no longer stands`, whole record, `UL-7: Successor`
- Reason: outside the quoted reply, the text describes a successor without saying the word.
- Before: `… by its version, with the record name of each record that change wrote in its place, or the word retired.`
- After: `… by its version, with the record name of each [[UL-7][successor]] that change wrote in its place, or the word retired.`

### `UI-17: The reply that tells the record keeper the proposal is already accepted or abandoned`, whole record, `UL-36: Accepted` and `UL-37: Abandoned` (2 edges, 1 sentence)
- Reason: the two statuses are said only inside the quoted reply. The prose says "which of the two", which refers back to the title.
- Before: `The reply names the proposal by its name, says which of the two it is, and names the change that made it so, by its version, then says what became of the records.`
- After: `The reply names the proposal by its name, says whether it is [[UL-36][accepted]] or [[UL-37][abandoned]], and names the change that made it so, by its version, then says what became of the records.`

### `UC-77: Abandon a proposal`, at 2, `UL-37: Abandoned`
- Reason: one word, "Abandoned", carries both statuses, the proposal's and its records'. It is cited for UL-33, the record's status.
- Before: `2. The recs files mark the proposal and every record it proposes Abandoned.`
- After: `2. The recs files mark the proposal [[UL-37][Abandoned]], and every record it proposes [[UL-33][Abandoned]].`

## WRONG TERM

### `ADR-80: Send each record change as its smallest unique representation`, at Context, `UL-20: Retired`
- Verdict: the edge should point at `UL-43: Retirement`.
- Reason: "each retirement added or reworded" and "for a retirement, the record's identifier and the reason" are retirements of a proposal, a record with its reason. They are not the Retired status. Bracket at "retirement".

### `ADR-80: Send each record change as its smallest unique representation`, at Consequences, `UL-20: Retired`
- Verdict: the edge should point at `UL-43: Retirement`.
- Reason: "the retirement of one record is its identifier and its reason" is UL-43, which `DD-30` defines as "the identifier of a record a proposal would retire, and the reason". Bracket at "retirement".

### `UI-15: The reply that tells the record keeper a record no longer stands`, whole record, `UL-40: Proposal`
- Verdict: the edge should point at `UL-17: Proposed`.
- Reason: the text never says "proposal". It says the record keeper's change "was being proposed" or "was already proposed", which is the Proposed status. Bracket at "proposed". "The record keeper's change" also reads as `UL-39: Record change`, which UI-15 holds no edge to.

## BRACKET AS IS

### `ADR-79: Number each kind of record, and proposals, from a sequence of its own that the service draws`, at Consequences, `UL-39: Record change`
- Reason: "A refused change draws no number". The change is a record change refused by a write rule. Bracket: `A refused [[UL-39][change]] draws no number`.

### `BR-47: A proposal is accepted or abandoned once`, whole record, `UL-39: Record change`
- Reason: in example 2, "naming the change that accepted it", the change is a record change (accepting). Bracket: `naming the [[UL-39][change]] that accepted it`.

## DROP

### `ADR-80: Send each record change as its smallest unique representation`, at Consequences, `UL-31: Recs files`
- Reason: "Each feature of recs-db and the skills" names two members of the recs files, not the set. Rewording to "the recs files" would take in the service, which the sentence does not mean.

### `UC-79: Create a proposal`, at 5, `UL-35: Invalidated sentence`
- Reason: step 5 calls `UC-74: Find what a proposal changes`, which says invalidated sentence. The step says nothing of its own about one.

### `UC-85: Revise a proposal`, at 3, `UL-35: Invalidated sentence`
- Reason: as above. Step 3 calls `UC-74: Find what a proposal changes`, which carries the term.

### `UC-79: Create a proposal`, at 6, `UL-17: Proposed`
- Reason: step 6 calls `UC-87: Send a proposal`. The status is the called use case's to carry, and the step does not say it.

### `UC-81: Retire an accepted record`, at 5, `UL-17: Proposed`
- Reason: as above. Step 5 calls `UC-87: Send a proposal`.

### `UC-82: Supersede an accepted record`, at 5, `UL-17: Proposed`
- Reason: as above. Step 5 calls `UC-87: Send a proposal`.

### `BR-56: A proposal has a title`, whole record, `UL-25: Identifier`
- Reason: the rule and its examples say nothing about an identifier. "Its name carries" the title, and the name's identifier is not what the rule rests on.

### `UI-29: The reply that lists the open proposals, each by its source record`, whole record, `UL-27: Title`
- Reason: the reply gives record names, and a record name carries the title. `UL-29: Record name`, which UI-29 holds, carries it. The UI says nothing of a title on its own.

### `DD-35: A proposal is its title, its source record, the records it proposes, the records it would retire and the edges it moves`, whole record, `UL-7: Successor`
- Reason: the word appears only in code (`m.successor`, the field of `DD-34`, which DD-35 imports). Invariant v6 says "supersedes", which `UL-19: Superseded` carries.

### `IO-68: An edge is written in a record's text as …`, whole record, `UL-10: Standing record`
- Reason: the term appears only inside an example block, in the called phrase "validates the proposal against the standing records". The record's prose does not rest on it.

### `UC-81: Retire an accepted record`, at 1, `UL-1: Record`
- Reason: the word "record" is in "record keeper" and "standing record". `UL-10: Standing record`, which step 1 holds, carries it.

### `UC-87: Send a proposal`, at 2b1, `UL-1: Record`
- Reason: the step says "record" only in "record keeper". The record edge comes from no sentence of the step.

## Counts

| Verdict | Edges |
|---|---|
| ODD | 6 (one situation) |
| REWORD | 12 (11 sentences; UI-17's two edges share one) |
| WRONG TERM | 3 |
| BRACKET AS IS | 2 |
| DROP | 12 |
| Total | 35 |
