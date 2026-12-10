# Notes: the form of a style guide record

One proposal, `proposal.org`, source record `?io-sg`: one new I/O record
(`?io-sg The text of a style guide record`), one successor (`?uc-142`, of
`UC-142: Draft a record in its category's form`), and 4 moved edges of 3
records. Nothing is retired. No term is new.

Opened with `./recs-db show` before use: IO-100, IO-102, IO-103 (the models),
IO-86, IO-98, IO-101, SG-4 to SG-11 (every standing style guide record),
UC-142, BR-66, BR-90, BR-102, UL-15, UL-49, UL-63, UL-99, UL-102, UL-105,
UL-106. `./recs-db projection SG`, `projection UL`, `cited-by UC-142`,
`proposals` (none open).

Sources: `rework-material/analysis/form-records-plan.md` §0 and §4;
`rework-material/form-research/sg-design-systems.md` and
`sg-tokens-content.md`; the knowledge base entries
`published-style-guide-entries-state-one-rule-under-a-headword-in-a-sentence-or-two-with-an-example.org`
and
`style-guides-and-design-systems-head-an-entry-with-a-headword-that-names-what-it-governs-and-say-when-to-use-it-in-the-first-sentence.org`;
rework.org: "Ruled (record keeper, 2026-12-10, …)" (1) to (4), "On the I/O
form draft", "On the bounded context form draft", "On the term form draft",
"Style guide (record keeper, 2026-12-09)" (13), the rulings on a style guide
record's border (one component, one reason to change; Parnas), (14), (15),
the titles ruling (option (b)), TRF-131, TRF-144, TRF-146.

## Where each line of the form comes from

| Line of `?io-sg` | Settled by |
|---|---|
| Decision sentence, then "Format:" and the notation | 2026-12-10 (4); `IO-100` |
| An I/O record, holding the form and nothing else; no why; no attachment | plan 0.1, 0.2; ruling (7); 2026-12-10 (1), (2) |
| Cites only I/O records and uses only terms | `BR-66` (an I/O format points to data descriptions, architectural decisions and terms; its own category) |
| No fields and no sections; a sample is no section | `IO-101` ("a record of any other category has no fields and no sections"); plan 4.3 q2, as recommended, so no `IO-101` or `BR-106` successor |
| Title: a name for what the rule governs, not the rule | titles ruling, option (b); `BR-90` example 2 ("Date"); the term form ruling keeps the title line in the form |
| Where the rule applies, in the first sentence | ruling (13); TRF-144; `BR-102` (a sentence applies where its record says, in its first sentence or title) |
| In the imperative | "On the style guide form draft" (question 4) |
| A variation, or one built from another, cites it in the rule | rework.org 2026-11-27 ("No override"), ruling (2), TRF-144 (`SG-10` cites `SG-9`); "On the style guide form draft" (question 7) |
| Samples whole, indented; one-line samples may follow each other, a sample of several lines between blank lines | "On the style guide form draft" (question 5) |
| "Recommended:" then "Not recommended:", both required | "On the style guide form draft" (question 3) |
| Each sample not recommended ends in a clause on what makes it wrong | "On the style guide form draft" (question 1) |
| Samples name only EX records | plan 0.6 |
| Base rules and elements are one form; no rule on slots | rulings (15), (14): the form says nothing of either |
| One refused example | ruling (8); "On the bounded context form draft" |

The form record's own title, "The text of a style guide record", follows
`IO-100: The text of an I/O record` and `IO-103: The text of a ubiquitous
language record`, which hold their title line in "The writer:" as this one
does.

## The successor of `UC-142`

Regenerated from `./recs-db --json show UC-142`. Only §1 changes: it names
`?io-sg` beside the seven standing forms, and takes the CITES edge
`?io-sg from 1`. `var 2'` already names "a style guide record", so it is
unchanged. Checked by script (the JSON against the
draft's edge lines): old 43 edges, new 44, dropped none, added
`CITES ?io-sg from 1`; the text differs only at §1.

Before:
> 1. The system gives the agent the template and the examples for the record's category, whose form IO-99, IO-94, IO-95, IO-90, IO-100, IO-102 or IO-103 gives.

After:
> 1. The system gives the agent the template and the examples for the record's category, whose form IO-99, IO-94, IO-95, IO-90, IO-100, IO-102, IO-103 or ?io-sg gives.

## Moves

From `./recs-db --json cited-by UC-142`, every edge of a standing record:
`UC-119 §4`, `UC-134 §2`, `UC-137 §3, §3a1`, all CALLS. By the script in
`rework-material/drafts/form-ul/notes.md`, with `SUP = {"UC-142": "?uc-142"}`:
needed 4, held 4, missing 0, extra 0.

`./recs-db check form ../rework-material/drafts/form-sg/proposal.org`:

```
The change would be applied; nothing was written.
```

## Questions, ruled

Ruled (record keeper, 2026-12-10, rework.org "On the style guide form
draft"), agreeing with the recommendations:

1. **How a sample not recommended says what makes it wrong**: a clause
   after a comma at its end, on its last line for a sample of several
   lines. As drafted.
2. **The title line**: stays in the form (a name for what the rule
   governs); the form record's title is "The text of a style guide record".
   As drafted.
3. **"Not recommended:"**: required. As drafted.
4. **The imperative**: the rule is stated in the imperative. As drafted.
5. **The layout of samples**: one-line samples may follow one another; a
   sample of several lines sits between blank lines. As drafted.
6. **The border line**: "The rule covers one decision likely to change"
   leaves the form (ruling (7)); logged as a business rule candidate. The
   writer line "gives the rule for one decision likely to change, and
   leaves each other such decision to a record of its own" is removed from
   `?io-sg`.
7. **A record built from another**: cites it in the rule where it uses it.
   As drafted.
8. **Whether a title must be a term**: stays out of the form. As drafted.
9. **A "when not to use" part**: none. As drafted.

## Other faults found (not fixed)

For later successors, each at its next change:
- `SG-4: Question card` and `SG-5: Candidate mark` do not say where they
  apply in their first sentence (ruling (13)); 1 and 3 citers (plan 4.5).
- `SG-9: A citation gives a record's record name, …` is titled with its
  rule as a sentence, where the form gives a name; 11 citers.
- `SG-4` and `SG-5` say what makes each sample wrong in one trailing line,
  not a clause after each sample (if question 1 is agreed).
- `SG-6: Reference to a record`'s last two samples not recommended (the
  two-line sample and "…; it refuses a reserved widget.") and `SG-9`'s first
  (`EX-8 §3, §1: Frobnicate the widgets`) carry no clause saying what makes
  them wrong.
