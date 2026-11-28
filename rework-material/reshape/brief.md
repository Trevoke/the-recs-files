# Reshaping Stone's feature records: shared brief

A trial. The record keeper wants to see how completely Stone can be described with a new set of record kinds that replaces the feature record. Output goes into an artifact page, not into Stone.

## Strict rules
- `/home/stag/src/projects/stone/` and `/home/stag/src/workbench/recs-files-relatedb/` are READ-ONLY. Never edit, create, git add or commit there.
- Write your output to the JSON file your task names. Use the Write tool. If Write is refused, use Bash (`cat > file <<'EOF'`). Only if both fail, put the JSON in your final reply.
- Use Stone's ubiquitous language. Read `/home/stag/src/projects/stone/docs/ubiquitous-language.org` and the term files you use. Never coin a word where a term exists. Mark any new word `[candidate]` and list it in `candidates`.
- Quote Stone exactly when you carry over a message text or an example's facts. Never invent behaviour: every rule, type, step and message must come from the requirements you were given. If a requirement is unclear, put the question in the record's `questions`. Don't guess.

## Inputs
- Your features: `/home/stag/src/projects/stone/docs/features/*-<code>-*.org`. Numbered requirements, each with optional "The one where" examples.
- Messages they cite: `/home/stag/src/projects/stone/docs/message-catalog/`.
- The use cases to extend: the list in `/tmp/claude-1000/-home-stag-src-workbench-recs-files-relatedb/a80ed164-94e7-4711-b96f-6ead5a018d97/scratchpad/reshape/use-cases.txt`. First column = the id to use.
  - Fully dressed text for S, RP, PP, 4cwz and consult is in `/tmp/claude-1000/-home-stag-src-workbench-recs-files-relatedb/a80ed164-94e7-4711-b96f-6ead5a018d97/scratchpad/stone-summary/draft.md`, sections 1 and 3. Read it: your extension keys must fit its step numbers.
  - Use cases with a Stone record (`Stone UW-…-<code>`) are in `/home/stag/src/projects/stone/docs/user-workflows/`.
- Cockburn background: `/home/stag/src/workbench/recs-files-relatedb/docs/knowledge-base/cockburn-use-cases.org`.

## The new record kinds (every requirement goes to exactly one primary home)

1. **Use case changes (behaviour).** A requirement that says what happens in an interaction becomes part of a use case:
   - a step;
   - an extension (a detected condition plus its handling, keyed to a step, e.g. "5b"; a refusal is an extension at the step that detects it);
   - a variation (the same outcome, a different how).

   Extend the listed use cases, or propose a new one with level and title (marked `[candidate]`) when a whole interaction has no home. Steps name the records they rely on by id. They never restate them.
2. **BR, business rule, in example-mapping form.** One rule per record:
   - `rule`: one declarative sentence whose subject is a ubiquitous-language term. Use "must" or "only", RuleSpeak style; no sequence of steps. The rule is what holds, not who does what next.
   - `examples`: concrete cases, each titled "The one where …", written Given / When / Then with Stone's own actors, values and names. Carry over the feature's existing examples (keep their facts exactly), and add a contrasting example where the rule has an edge.
   - `questions`: what the requirement leaves open.

   Merge requirements that state one rule. Split one requirement that states two.
3. **DD, data description.** The most precise definition of a thing's shape, in **Haskell with LiquidHaskell refinement types**. This is the record keeper's request for the most expressive notation that still reads aloud.
   - Use `data` / `newtype` / records, `Maybe`, `NonEmpty`, `Natural`, and sum types for "one of".
   - Write refinements as `{-@ type MaxRework = {v:Natural | v >= 0} @-}` or measures where a constraint needs them: exactly one, non-empty, no duplicates.
   - The type is the spec of the *written form or data*, not of Racket code. A refusal that is purely "the form is ill-typed" (keyword missing, wrong kind, written twice, a keyword it does not take, a value out of range) is absorbed by the type. Record which UI message reports each violation in `violations`.
   - Name types after Stone's terms.
4. **IO, input/output format.** How a data description crosses a boundary: a journal line's JSON layout, a published event, the plan language's surface syntax, a CLI or API call. Only where a requirement really specifies a format. Give `format` as concrete text: a grammar, a JSON sample, or a field order.
5. **UI, user interface.** Each message the requirements cite becomes a UI record carrying the message's exact text from its MSG file, quoted, plus any notes the MSG file gives on variants. Keep the MSG identifier in `from`. Any other requirement about what a console or the CLI shows to a person is also a UI record.
6. **Unchanged:** ubiquitous-language terms stay as they are. Cite them by their UL identifier.

Anything that is really an architectural decision goes in `leftover`, with a reason. Leftover is evidence; don't hide it.

## Identifiers
Use your agent letter (given in your task):
- `BR-<L><n>`, `DD-<L><n>`, `IO-<L><n>`, `UI-<msgcode>` (e.g. `UI-yx5b`, from MSG-20261113-yx5b), `UC-NEW-<L><n>` for a new use case.

A type another agent probably owns (Address, Workcell name, Production plan…): write a minimal placeholder only if you must, list it in `external_types`, and refer to it by name.

## Output JSON (one object)
```json
{
  "agent": "A",
  "features": ["F-20261124-fhqm", "..."],
  "rules": [{"id":"BR-A1","title":"headline sentence","rule":"…","examples":[{"title":"The one where …","given":["…"],"when":["…"],"then":["…"]}],"questions":["…"],"terms":["UL-…"],"uses":["DD-A2","UI-yx5b"],"covers":["F-20261124-fhqm §6","…"]}],
  "types": [{"id":"DD-A1","title":"…","haskell":"…multi-line…","violations":[{"what":"no workcell written","ui":"UI-2x4b"}],"terms":["UL-…"],"covers":["…"]}],
  "io": [{"id":"IO-A1","title":"…","format":"…","describes":"DD-…","covers":["…"]}],
  "ui": [{"id":"UI-2x4b","title":"MSG title","from":"MSG-20261026-2x4b","text":"exact text","notes":"variants, if any"}],
  "uc_changes": [{"use_case":"RP","where":"extension","key":"1a","text":"Cockburn-style line: condition :: handling, naming record ids","cites":["DD-A1","UI-2x4b"],"covers":["…"]}],
  "new_use_cases": [{"id":"UC-NEW-A1","title":"… [candidate]","level":"subfunction","primary_actor":"…","called_from":[{"use_case":"4cwz","key":"5d"}],"steps":["1. …"],"extensions":["1a. …"],"covers":["…"]}],
  "mapping": {"F-20261124-fhqm §1": ["DD-A1"], "F-20261124-fhqm §2": ["DD-A1","UI-2x4b"]},
  "leftover": [{"covers":"F-… §n","why":"…"}],
  "external_types": ["Address", "..."],
  "candidates": [{"word":"…","checked_against":["UL-…"]}],
  "notes": "the hard cases and judgement calls, briefly"
}
```

**Completeness check before you finish:** every numbered requirement of every one of your features appears as a key in `mapping`, and each maps to at least one record id, `uc:<use case id> <key>`, or `leftover`. State in `notes` how many requirements you mapped against how many exist.

Final reply: the path of your JSON file, plus at most 10 lines: counts per record kind, the requirements that didn't fit, and anything the shape strained on.
