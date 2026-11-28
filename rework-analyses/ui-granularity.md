# How finely a UI record ties to its use case (subagent report 2026-11-27, condensed by main session)

Options: (A) per step/extension; (B) per span or whole use case; (M) mix: leaves tie to steps, composites are made of screens.
Already decided: "or the flow between them" is a screen, so pure A is ruled out; live choice is B vs M.

## Cockburn [d99]
- "preserves the steps of the use case" (p.100) — tie runs UI→steps, silent on grain.
- snapshot "at the bottom" of the use case (p.100); "UI Links:" one field per use case (p.165, p.168) — B or M.
- screen-flow state machine (p.100) — screens distinct from steps.
- wizard: "the screens presented depend on the answers" in one step (p.149).
- shared part: "the same line repeated across multiple use cases" (p.101).
- sub-screen from field cluster (p.91); dialog "brittle, and overconstrained" (p.59); 10–20 step use cases leak UI (p.127); UI-ish use cases "if that is the purpose" (p.117).
Silent on citation grain, renumbering, shared screens.

## Second-order effects
S1 Under A, cross-step layout has no home and drifts into SG.
S2 Under A, key collisions across per-step records (Emacs keymap) are invisible to the graph.
S3 Under A, inserting a step supersedes every later UI record; writers use extensions where a step was meant.
S4 Repoint-only successors bury real UI changes; guard: classify repoints whose cited text is unchanged.
S5 A refusal moved to another step gets a key repoint that resolves but is wrong (kind 1).
S6 Under B, steps get shaped to screens ("fills in the claim form") — Cockburn's named mistake.
S7 A range claims an inserted step; a list forgets it (needs coverage check).
S8 A dashboard serving several use cases is a merge point for work in flight (kind 6).
S9 Version-pinned citations cascade up composites; composition flattens, or composites left on old versions.
S10 UI-only changes change no BR Then; the gap question becomes noise.
S11 BR examples tempted to copy UI wording.
S12 Flow tests have no record under A; under B, tests need sections inside screen records.
S13 In the recs files, per-step UI records restate the steps (they already say what the agent says).
S14 Positive: a dashboard record brings stakeholder interests of several use cases together.
S15 Cockburn's keys name no transition; a flow record cites the extension holding the return clause.

Key tension: A = mechanical sweep that bends use cases; B = judged sweep that bends them the other way; M puts judgement only where layout crosses steps, paying with a version cascade.

## Candidate rule for a mix (inference)
1. One reason to change per UI record: a leaf spans exactly the steps whose presentation cannot change apart.
2. Leaves cite steps by enumerated keys, never a range.
3. Composites cite screens by version, steps only for the flow they add.
4. Coverage check: every step a person sees has a leaf.
5. A screen serving several use cases is a composite, one leaf per use case.
6. Recs files: a leaf is a whole reply over its span, holding only what the steps don't say.

## Open questions
1. Cite steps by enumerated keys, range, or whole use case?
2. Is a key-only repoint a supersession, or something lighter?
3. May a UI record cite a data description (field-cluster sub-screen)?
4. May a UI record cite a business rule, or must it restate it?
5. May a BR example's Then cite a UI record for wording?
6. How does a flow record cite a transition?
7. Multi-use-case screen: one record or composite of leaves?
8. Is "one reason to change" the test for a leaf's span?
9. Should the service report steps a person sees with no UI record?
10. A composite left on an old sub-screen version: standing? testable?
11. Recs files: one UI record per reply span, none per step?
12. Does the gap question apply to UI-only changes?
