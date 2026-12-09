# Notes: The skill text is written once, in words no harness owns, and no rendering checks the skill flow

One proposal, `proposal.org`, source record `?adr-9`: two successors and one
move (1 edge). Nothing is retired, no term is new. The ruling is rework.org,
"Form questions, rulings 2026-12-09", under (33). Every record named here was
opened with `./recs-db show` before it was used: ADR-9, ADR-120, ADR-99,
ADR-119, ADR-132, ADR-133, ADR-134, ADR-103, ADR-93, BR-92, BR-80, BR-66,
BR-89, BR-90, IO-75, IO-79, IO-84, UL-74, UL-81, UL-82, UL-85, UL-86, BC-4.
`./recs-db search harness` names ADR-9, ADR-132, ADR-103 and ADR-93; of
these only ADR-9 says anything about how the skill text names a harness's
means. `cited-by ADR-9`: ADR-120 alone; `cited-by ADR-120`: ADR-133 alone.

"Harness capability", "harness profile" and "capability marker" appear in
neither successor. "Marker" and "package" are used as plain words, as ADR-9
used them; neither is a term, and neither is spelled like one.

## Supersede or retire

The ruling says ADR-9 "is retired" and that "a decision to that effect
replaces it". By `UL-85: Superseded` (Record management) a superseded record is
one "that one or more successors replace", and by `UL-86: Retired`
(Record management) a retired record is one "that nothing replaces". A new
decision that answers ADR-9's same forces replaces it, so the draft
supersedes ADR-9 with `?adr-9`, in one proposal.

The alternative, for the record keeper to choose instead:
- retire ADR-9 with a reason, e.g. "Never carried out: no marker was written
  in the skill text, and each harness's package carries the one skill text
  as it is."; and
- propose the new decision as a new record, with no SUPERSEDES edge, in the
  same proposal or its own.

Either way ADR-120 takes its successor and ADR-133's edge moves; under a
retirement `BR-80` would also have ADR-120's successor drop its edge to
ADR-9, which the draft does already. The difference is the lineage:
superseded, `./recs-db lineage` shows the new decision as ADR-9's successor;
retired, the two are not joined.

## The successors

1. `?adr-9` succeeds `ADR-9: Render each harness's package from capability markers and a harness profile`.
   - Title, new (`BR-90`; IO-75 form; the knowledge base entry on ADR titles,
     an imperative that states the choice): "Write the skill text once, in
     words no harness owns".
   - Context: ADR-9's two sentences of forces, kept, with the harness being
     the record keeper's choice cited to `ADR-132 §Consequences` ("We choose
     none of the harness, the model or the record keeper's own
     instructions"), as `BR-89` asks a record to cite what it rests on. A
     second paragraph sets the two choices side by side (markers rendered
     per harness, or words no harness owns) and states that no marker was
     ever written and that each package already carries the one skill text,
     with its own install notes and manifest (packaging/build.mjs).
     Strike the citation of ADR-132 if the record keeper prefers the Context
     without it.
   - Decision, new, one choice (ruling (32)): "We will write the skill text
     once, in words no harness owns, and each harness's package will carry
     it as it is."
   - Consequences, new: an agent on any harness reads the same text and takes
     each such phrase to its harness's own means; on the harness a phrase was
     once worded for, the words are less exact, the degradation the Context
     names, accepted; the evals and every install read `skills/` as it is,
     and a new harness takes a package and no change to the text; skill text
     that names one harness's own tool is out of step and is reworded (the
     ruling: ten skill files name Claude Code's tools, owed in the
     reification).
   - Edges: CITES `ADR-132 §Consequences` from Context; USES UL-6 and UL-74
     from Context, UL-74 from Consequences. ADR-9 had no edges.

2. `?adr-120` succeeds `ADR-120: Keep the order of the skills in a skill flow beside them` (title kept).
   - Context and Decision unchanged, word for word.
   - Consequences, old: "Rendering ([[ADR-9]]) checks every load and delegate
     capability marker against the skill flow's edges, and every edge's
     citation against the [[UL-1][records]] on disk. Orchestrators read the
     order from the skill flow."
   - Consequences, new: "Orchestrators read the order from the skill flow."
   - Edges: drops CITES ADR-9 and USES UL-1 from Consequences, whose
     sentence is gone. No edge to `?adr-9` is added: the skill flow does not
     rest on how the skill text names a harness's means.
   - The check to keep: ADR-120 already says one check that does not need
     markers, "every edge's citation against the records on disk", but it
     says it of rendering, as rendering's work. With no rendering, no record
     says who or what makes that check, so the draft drops it with the
     sentence (open question 1).

## Moves

Checked by script against `./recs-db --json cited-by` for ADR-9 and ADR-120,
leaving out edges of records the proposal supersedes (`BR-92` example 4):
1 edge needed, 1 held, none missing, none extra. ADR-120's edge to ADR-9 is
not moved, as ADR-120 is superseded in the same proposal.

- ADR-133, CITES ADR-120 §Decision from Consequences, to `?adr-120 §Decision`

ADR-133 still rests on what `?adr-120 §Decision` says, which is unchanged.

`./recs-db check form proposal.org`: "The change would be applied; nothing
was written."

## Open questions

1. `ADR-120 §Consequences` had rendering check every skill flow edge's
   citation against the records on disk. Does the successor keep that check
   with another actor (e.g. "Each edge's citation is checked against the
   records on disk."), or drop it with the rendering, as drafted?
2. Supersede (drafted) or retire ADR-9 and propose the new decision as a new
   record (above)?

## Found, not fixed

- The brief named BR-66 as giving an architectural decision edges only to
  terms; BR-66 gives a record edges to its own category as well, so an ADR
  may cite an ADR (BR-66 example 3). The draft's citation of
  `ADR-132 §Consequences` rests on that.
- BC-4 is the bounded context of `UL-81: Reification` and
  `UL-82: Reification modality`; an architectural decision has no edge to a
  bounded context (BR-66), so neither successor has one.
- `ADR-133 §Consequences` reads "The skill flow [[ADR-120 §Decision]] keeps
  already [[UL-80][cites]] use case steps beside the skills": "keeps already
  cites" is not grammatical. The move carries the sentence as it is.
- `ADR-120 §Decision` cites `[[ADR-119]]` with no section; its edge names no
  section either, so text and edge agree.
- The skill flow `skills/skill-flow.dot` was never written (rework.org
  already holds this, under Improvements).
