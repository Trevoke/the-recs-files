# How UW-9: Answer a question the agent raises was converted (draft, unassisted)

Nothing here stands. `proposal.org` passes `./recs-db check form` ("The change would be applied; nothing was written."), run from `recs_db/` against the service on 4790 on 2026-12-07, after the record keeper's answer to Q1 and the framing rulings of c3f18d9 (`rework.org` "Framing a question", first three bullets). Records were read through `recs-db` (`show`, `cites`, `cited-by`, `uses`, `lineage`, `projection`, `search`, `proposals`, `check citations`); `docs/` was read only for the vision and the knowledge base. There were no open proposals.

## What the draft proposes

| Handle | Kind | Title | Supersedes / retires |
|---|---|---|---|
| `?uc-answer` (source record) | UC, subfunction | Answer a question the agent raises | supersedes `UW-9: Answer a question the agent raises` |
| `?ui-question` | UI | The reply that brings the record keeper a question (candidate) | none |
| `?sg-card` | SG | A question card illustrates the rule in the situation as a named case played out in Given, When and Then (candidate) | none |
| `?sg-citation` | SG | A citation gives a record's record name, with every section a sentence means after its identifier, in backticks, on one line (candidate) | none |
| `?sg-cite-when` | SG | A reply cites a record and each of its sections the first time it refers to them, and refers to them again in words that make plain which is meant (candidate) | none |
| retirement | — | — | retires `F-26: The agent brings the record keeper at most one situation at a time, as an example played out in steps` |
| retirement | — | — | retires `F-19: The agent cites a record` |
| retirement | — | — | retires `F-27: The agent writes an example` |

No successor of `IO-74: A business rule's text opens with its rule and numbers its examples`, and no I/O record for an example: Q1 (a) (`rework.org`, 2026-12-07).

Edges: `?uc-answer` cites `?ui-question` at 6, 7, 8, 1a1, 1b1, 1c1, 2a1, 3a1 and 4a1, `ADR-89 §Decision: The agent speaks in the ubiquitous language` at 6, `BR-83: Words their bounded context already has are not offered as candidates` and `BR-62: A concept goes by one term` at 3b1, `BR-64: New terms wait for the record keeper's agreement` at 3b2; it calls `UC-93: Create a proposal` and `UC-96: Supersede an accepted record` at 9a2. `?ui-question` cites the three style guide records; `?sg-cite-when` cites `?sg-citation`. Every term used is cited in double brackets, section by section (BR-60, `rework.org` 2026-12-06/07); the fields (Trigger, guarantees) hold none and their terms are whole-record uses edges (`rework.org`, "A use case's field … holds no bracket"); the interests' stakeholder names count as citing nothing (`rework.org`, 2026-12-07).

Terms used, each in Record management: `UL-1: Record`, `UL-6: Record keeper`, `UL-15: Term`, `UL-62: Identifier`, `UL-63: Section`, `UL-64: Title`, `UL-65: Reference`, `UL-66: Record name`, `UL-72: Record change`, `UL-74: Agent`, `UL-80: Citation`.

No moves of edges. `cited-by UW-9` is `F-19 §3` only, retired here; `cited-by F-26` is `UW-9` only, superseded here; `cited-by F-19` is `UW-9 §3` only; `cited-by F-27` is `F-26 §5` only, retired here. `BR-79: A proposal moves each edge of a standing record to a record it supersedes` counts only records still standing after the change (`uw-4-conversion/notes.md`), so none is needed. No standing record holds a sentence this proposal invalidates (search for "example", "question", "situation", "cite"; the walk over the callers of the records cited).

## What settled each choice

- **The order of a question** (`rework.org` "Framing a question", record keeper, 2026-12-07, c3f18d9). A question narrows its context layer by layer, down to the layer it is about and no further: the vision; the use case and its step, with what in the vision makes it a question; the bounded context and its terms; the business rule; then, as far as it matters, the I/O, UI and data description records. The business rule is its heart: which rule the agent takes the situation to be about, how it applies, and where the agent is unsure. Each layer is stated as the agent's understanding, which the record keeper may refute or answer. So the main success scenario finds one layer to a step (1 to 5), brings them in one reply (6), illustrates the rule (7) and asks (8). The reply's UI record gives the layers in that order. The steps that stop early are extensions: 1a (about the vision, continue at 8) and 3a (about what a term means, continue at 8). The ruling names no stop below the rule: there the records below only "as far as it matters" (step 5). The refutation is 9c (back to 6, after finding that layer again).
- **A use case, not a retirement.** `rework.org` "Categories and identifiers": "Remaining: UW-7, UW-8 and UW-9 to become use cases (UW-2 and UW-4 were retired, not converted)". UW-2 and UW-4 went because an ordinary record change carried them; nothing standing carries framing a question. Superseded by a use case of the same title, as `UW-5` and `UW-6` were (`uw-2-conversion/notes.md`).
- **Subfunction, primary actor Record keeper, scope The recs files**, as `UW-9` has them; `use-cases/review.md` §9 found the level right. Fields after `IO-76: A use case's text gives its fields and sections by its section headings and the keys of its lines`; a Trigger kept (`rework.org`, 2026-12-03: a use case may hold one).
- **Steps black-box, the agent for judgement** (`rework.org` "Actors", 2026-11-29); "user workflow" becomes "use case" (`rework.org`, TRF-83); "parts of them" becomes "sections" (`rework.org`, 2026-12-07: a section where it means one).
- **Interests.** The Agent's interest goes: the agent is not a stakeholder (`rework.org` "Actors", done TRF-83); its substance is the success guarantee. The interface's interest becomes the record keeper's (i4): the stakeholders are the record keepers (`rework.org` "Actors", 2026-11-28); `review.md` §9 proposed the same fold. The record keeper's interest is split in two (i1 the bounded question, i3 reading by title), and i2 (each layer stated so it can be refuted or answered) is the ruling's and written "wants …", as every standing use case's are.
- **The reply at steps 3 to 6 is a UI record; the question card and the citation rules are style guide records.** `rework.org` "No interface decision records": "the agent's reply at those steps has a UI record … how the reply is laid out, how each citation is written. The question card ("The one where…") is an SG record the replies that frame a question cite", and style guide records hold "the rules that apply to every message ('cite a record by its title')". The direction table (`rework.org`, 2026-12-03) lets a use case cite a UI record and a UI record cite a style guide record, never a use case a style guide record; so the steps cite `?ui-question` and it cites the three.
- **The UI record's form** follows `UI-37: The reply that shows a proposal` ("the reply:" bullets, `Say '…'` templates, examples on a made-up `EX` prefix, as `rework.org` 2026-12-03 requires). Its wordings ('We are in', 'The situation:', 'Question:', 'Also open:') are those `AGENTS.md`, the shipped text, already uses.
- **The style guide records' form.** No I/O record gives a style guide record's text form; they follow the knowledge base entry `Published style guide entries state one rule under a headword, in a sentence or two, with an example`: the rule in the imperative, then Recommended and Not recommended examples. The examples of `F-19` and `F-26` named real records; the new ones name made-up records only (`rework.org`, 2026-12-03).
- **The question card is a Wynne card, and presentation** (`rework.org` "Framing a question": the example is example mapping, the illustration of the rule in the situation, a UI matter). It is the complete card, with options in the Given and the Then played out under each, labelled `(a) … | (b) …` and never a bare `?`; clear, compact, complete. Its `Rule:` line holds the rule the agent takes the case to turn on. Where no record holds it, the line gives it in the agent's own words marked "(candidate)": the agent's best understanding, per the ruling, marked as `UI-37: The reply that shows a proposal` marks a word not yet agreed. This replaces `Rule: (none yet)`.
- **Extension 4a, no standing business rule**: the agent states the rule it takes the situation to need. This is my reading of "the agent says which rule it takes the situation to be about" where none stands.
- **F-19 in two style guide records**, as `dissolve/map.md` §12 proposed (one reason to change each: how a citation is written; when a reply cites). Its titles were candidates there and are here.
- **A term's bounded context** (`rework.org`, under the bracketing pass, 2026-12-07: wherever the agent shows a term, it gives its bounded context; "where it goes: the record for how a question is framed"). Placed in `?sg-citation`, which the framing reply cites, since the ruling says "wherever": in the reply record alone it would hold only for questions. The form, "`EX-40: Loan` (Lending)", is mine.
- **Extension 3b** (was `UW-9` 4a) offers candidate words and waits for agreement, with the rules `UC-100 §2a1, §2a2: Draft a record in its category's form` cites for the same moves (`BR-83`, `BR-62`, `BR-64`); "offers" in place of "proposes", since "propose" carries `UL-56: Proposed`'s meaning.
- **Extension 9a** (was `UW-9` 7a): its edges to `UW-1`, `UW-5` and `UW-3` go where their lineages stand (`BR-80: An updated edge goes to the successor and sections that carry what its record rests on`): `UW-1` to `UC-93: Create a proposal`, `UW-5` to `UC-96: Supersede an accepted record`; `UW-3` is retired (TRF-110), every change supersedes (`ADR-113: Every change to what an accepted record says supersedes it`), so it goes with no edge. The agent says so (9a1) and the record keeper calls the use case (9a2): the record keeper directs record changes (`ADR-99 §Consequences: Ship the system as skills`).
- **Endings.** 1b1 "the use case ends" becomes "the use case fails", 9a2 "succeeds": `rework.org` (2026-11-29) has an ending extension say succeeds where the goal is delivered and fails where not; in 1b no question is decided.
- **The features retire, not supersede**, each with a reason naming what carries it: the precedent of `F-15`, `F-11` (TRF-111), `F-3` (TRF-112) and `F-9` (TRF-113). Their examples fall away with them, as those did.

## Where each section of UW-9 went

| UW-9 | Went to |
|---|---|
| Interest, Record keeper | i1, i3; i2 from the framing ruling |
| Interest, Agent | dropped: not a stakeholder; the success guarantee holds it |
| Interest, an interface | i4, the record keeper's |
| Trigger | Trigger, without "a plan, a feature, a brainstorm, a clarification" (features and clarification are retired) |
| Minimal guarantee, Success guarantee | the same words |
| §1 | step 2 ("use case" for "user workflow"); brought at step 6 |
| §2 | steps 4, 5, by layer (the business rule; the I/O, UI and data description records); brought at step 6 |
| §3 | step 6, with `?ui-question` (citations by `?sg-cite-when`, `?sg-citation`) |
| §4 | step 6, the situation in the records' words, with `ADR-89 §Decision`; its words at step 3 |
| §5 | step 7, the example illustrating the rule, with `?ui-question` and `?sg-card` |
| §6 | step 8 |
| §7 | step 9 |
| (new, ruling) | step 1 the vision; step 3 the bounded context and terms; step 4 the rule's application and where unsure; 1a, 3a, 4a, 9c |
| 1a, 1a1 | 2a, 2a1 ('No use case holds this situation.'), continue at 3 |
| 1b, 1b1 | 1b, 1b1, "fails" |
| 4a, 4a1 | 3b, 3b1 (offers), 3b2 (agrees; continue at 3), with `BR-83`, `BR-62`, `BR-64` |
| 4b, 4b1 | 1c, 1c1, continue at 2: the situation taken is chosen before its layers are found |
| 7a, 7a1 | 9a, 9a1, 9a2, calling `UC-93`, `UC-96` |
| 7b, 7b1 | 9b, 9b1, back to 8 |
| 7c, 7c1 | 9d, 9d1, back to 1 |

## Where each requirement went

`F-26: The agent brings the record keeper at most one situation at a time, as an example played out in steps`, retired:

| § | Went to |
|---|---|
| 1 | step 2, brought at 6; layout: `?ui-question` |
| 2 | extension 2a; wording: `?ui-question` |
| 3 | steps 4, 5 (the rule; the records below it, as far as they matter), brought at 6; `?sg-cite-when` |
| 4 | steps 3 and 6, `ADR-89 §Decision` |
| 5 | step 7 (the illustration of the rule); its presentation: `?sg-card` ("numbered steps" replaced by the Wynne card) |
| 6 | `?sg-card` (options in the Given, Then under each, same actors, values and dates) |
| 7 | step 8; `?ui-question` and `?sg-card`: the question points at the Then |
| 8 | minimal guarantee; step 8 "and waits" |
| 9 | extension 9b |
| 10 | extension 1c (moved from step 4 to step 1: which situation is framed comes before its layers) |
| 11 | extension 1c1 (listing); `?ui-question` ('Also open:', one sentence, no example) |
| 12 | extension 1b; `?ui-question` (gives what was asked, brings none) |
| examples (7) | fall away; `?ui-question` and `?sg-card` carry examples of their own |

`F-19: The agent cites a record`, retired:

| § | Went to |
|---|---|
| 1 | the occasion: `?sg-cite-when`; the record name "as the record carries it" (was "as the record's heading carries it"): `?sg-citation` |
| 2, 3 | `?sg-cite-when` (also `rework.org`: never by the identifier alone) |
| 4 | `?sg-cite-when` |
| 5 | `?sg-citation` |
| 6 | `?sg-cite-when`, "§ and the section's key" (was "number"; `IO-76` keys a step `2a1`, and an architectural decision's sections are named) |
| 7, 8 | `?sg-citation` |
| 9 | `?sg-cite-when`, "not yet in the records database" (was "on disk": `ADR-94: Store the graph of the records in a Relate database`) |
| 10 | `?sg-cite-when`, "as the record holds them" (was "as the file holds it") |
| examples (16) | fall away; each style guide record has its own, on made-up records. The example under §3 that cited `UW-9 §3` goes, and with it the F-19 / UW-9 loop (`rework.org`, 2026-12-06) |

`F-27: The agent writes an example`, retired (Q1 (a)):

| § | Went to |
|---|---|
| 1, 5 | `?sg-card`, its name |
| 2 | `?sg-card`, the outcome in the Then alone |
| 3 | `?sg-card`, the Given |
| 4 | `?sg-card` keeps "only what the rule turns on", concrete actors, values and dates, one thing to a When; "a requirement of a feature record" falls away, feature records being retired with EARS |
| (for a business rule's examples) | `IO-74`, as it stands |
| examples (7) | fall away |

## Findings for the record keeper (not decisions)

- Once accepted, `recs-db check citations` loses 8 of its 12 lines: `UW-9 §7a` (3), `F-26 §1` (1), `F-19 §6, §10` (4). The four of `UW-7: Realize a change to the system` and `UW-8: Start a project's records from its realization` remain.
- Nothing calls the use case (also `review.md` §9); the three steps that ask the record keeper something are listed as open in `questions.md`.
- Five UI records show the citation form by their own example ("Each citation in it is written as `EX-1 §2: A loan is renewed at most twice` is."). The copy ruling (`rework.org` "Evals": "where a copy exists, record management updates it in the same change") is about a copy falling out of step; nothing here changes the form, so I gave them no successors and listed them as open.
- `AGENTS.md` "Framing a question" now trails the records: it has no bounded-context layer, no "how the agent understands the rule and where it is unsure", and numbered steps for the example. It is the shipped text, so it follows once agreed (`rework.org` "Two AGENTS.md").
- No I/O record gives a style guide record's text form, and none gives a UI record's; `UC-100 var 2'` names both as "drafted in its own form".
- Plain words that no ubiquitous language record holds, kept as `UW-9`, `F-26` and `AGENTS.md` use them: situation, question, example, open, reply, step, extension, key. "Question card" is the record keeper's name for the card (`rework.org` "No interface decision records"). No new term is written.

## How obvious it was

The use case was obvious: `UW-9` was already one in shape, and `rework.org` had placed every spoke (the reply's UI record, the question card and the citation rules as style guide records, the Wynne card). Each section of `F-26` and `F-19` had a home in the map (`dissolve/map.md` §12, §13) or a ruling; the retirements followed the four earlier ones; nothing needed a move. The one stop was `F-27`, answered as (a). The framing ruling then reordered the steps by layer, which moved most of `F-26`'s homes (the situation chosen first, at 1c; the rule at the heart, at 4) and added extensions where the question stops early. Smaller calls, each mine and noted above: where a term's bounded context sits, the fold of the interface's interest, "fails" at 1b1, the candidate rule at 4a and on the card's Rule line, 9c's return to 6, and splitting `F-19` in two. `check form` passed both times.
