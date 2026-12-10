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
| In the imperative | **not ruled**: all eight standing records, and the knowledge base entry (question 4) |
| One decision likely to change; another goes to a record of its own | rework.org 2026-12-08 (one component, one reason to change) and 2026-12-09 (Parnas) (question 6) |
| A variation, or one built from another, cites it in the rule | rework.org 2026-11-27 ("No override"), ruling (2), TRF-144 (`SG-10` cites `SG-9`); "in one line" open, plan 4.1 (question 7) |
| Samples whole, indented; one-line samples may follow each other, a sample of several lines between blank lines | **not ruled**: the layout of all eight standing records (question 5) |
| "Recommended:" then "Not recommended:", both required | plan 4.1, open, all eight standing records (question 3) |
| Each sample not recommended ends in a clause on what makes it wrong | plan 4.3 q1 recommendation (question 1) |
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

## Questions for the record keeper

1. **How a sample not recommended says what makes it wrong.** Drafted as the
   plan recommends (4.3 q1): a clause after a comma at the end of each
   sample, as `SG-6` to `SG-11` do; `SG-4` and `SG-5` give one trailing line
   for all the samples instead, as two research sources do. Not ruled. Also
   open with it: for a sample of several lines, the draft puts the clause on
   its last line, which no standing record does yet (`SG-4`'s samples of
   several lines take the trailing line).
2. **The title line.** Kept in "The writer:" (a name for what the rule
   governs, not the rule), by the titles ruling and the term form ruling.
   `SG-9`'s title is its rule as a sentence (logged in rework.org), out of
   this form. The form record's own title: "The text of a style guide
   record" (candidate), or "The title and text of a style guide record", as
   `IO-102` names the bounded context form whose grammar holds the title.
3. **Is "Not recommended:" required?** All eight standing records give it,
   and the plan leaves it open (4.1); `sg-tokens-content.md` makes it
   "where a wrong form is likely". Drafted as required.
4. **The imperative.** Every standing record's rule is imperative, as the
   published entries are; no ruling says so. Strike the words if not agreed.
5. **The layout of samples** (a sample of one line may follow another
   directly; a sample of several lines stands between blank lines): drawn
   from the eight standing records, which tell samples apart no other way;
   not ruled.
6. **The border line** ("gives the rule for one decision likely to change,
   and leaves each other such decision to a record of its own"): ruled as a
   decision (2026-12-08, 2026-12-09), but whether it belongs in the form, by
   ruling (7), or in a business rule that may cite the form, is not.
7. **An element built from another.** Drafted as citing the record in the
   rule where the rule uses it (as `SG-8`, `SG-10` do), not as a line of its
   own ("Each citation is written as … gives", as `SG-6`, `SG-11` do); plan
   4.1 leaves it open.
8. **Must the name be a term or built from terms?** (plan 4.3 q3) Left out
   of the form.
9. **A "when not to use" part** (plan 4.3 q4): none; "Not recommended:"
   holds it, as the plan recommends; not ruled.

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
