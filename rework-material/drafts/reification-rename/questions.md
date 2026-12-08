# Questions: the reification rename

Answered: option (b) (record keeper, rework.org "** Reification", first bullet, commit e355a37). The plan is part of the reification work; the agent carries out the plan. `proposal.org` now says "carries out the plan" in `UC-111 §6: Realize a change to the system` and "Carrying out the plan" in its §6b, with no edge to `Reification` for that verb. The question stays below as it was put.

## The question

The vision:
```
Every record keeper holds the whole truth of their system in records that
never contradict one another, each one short enough to read, and the system
they get back says what the records say.
```
and the need "Getting from their agent the system they described".

We are in `UC-111 §6, §6b: Realize a change to the system` (its successor is drafted as `Reify a change to the system`).
- §6: the agent realizes the plan in the project's realization modalities, checking each step against the records it cites
- §6b: realizing the plan turns up a decision no record holds

`UL-57: Realization` defines the term as
```
The code, skill text, or other work that makes a system do what its
[[UL-1][records]] say.
```

The situation: a verb is a use of a term where it carries the term's meaning, and takes an edge and a bracket; where it does not, it takes neither (rework.org, 2026-12-06). In §6 and §6b the verb's object is the plan, not the records. "Realize a plan" is also plain English for "carry out a plan", a sense that is not the term's. In §5 ("a plan that realizes the change", "the records it realizes") and in `ADR-116: The code realization skills are a prototype adapted from superpowers` and `ADR-117: Keep the order of the skills in a skill flow beside them`, the object is the change, the records or a use case step: the term's sense, and the draft gives each "reify" an edge and a bracket.

The one where the agent carries out a two-step plan
The record keeper has agreed to a successor of a use case. The agent has written plan `2026-12-09-renewals.md`, two steps, each citing the records it reifies.

Under (a), "reifies the plan", with an edge to `Reification` and a bracket, as first drafted:
1. Step 6 reads: "The agent [[?ul-57][reifies]] the plan in the project's [[?ul-55][reification modalities]], checking each step against the records it cites."
2. Extension 6b reads: "[[?ul-57][Reifying]] the plan turns up a decision no record holds".
3. Step 6 and extension 6b each hold a uses edge to `Reification`.

Under (b), "carries out the plan", with no edge (chosen):
1. Step 6 reads: "The agent carries out the plan in the project's [[?ul-55][reification modalities]], checking each step against the records it cites."
2. Extension 6b reads: "Carrying out the plan turns up a decision no record holds".
3. Neither holds a uses edge to `Reification`; step 6 keeps its edge to `Reification modality`.

Question: at step 6 and extension 6b, does the verb whose object is the plan mean the term, so it says "reifies" with an edge (a), or is it plain English for carrying out a plan, so it says "carries out" with no edge (b)?

Also open: the successor's title `Reify a change to the system` puts the term's verb on "a change"; if the record keeper reads "reify a change" as awkward, the title is reworded in the same revision.
