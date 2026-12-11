# Notes: A use case fails with a called use case unless it says otherwise

One proposal, `proposal.org`, source record `?br-125`: two successors
(`?br-125` of BR-125, `?uc-135` of UC-135) and 2 moved edges of 2 records.
Nothing is retired. No term is new.

The ruling, rework.org, "A called use case that fails" (record keeper,
2026-12-11): (a), as Cockburn gives ("The outer, or calling, use case simply
builds on the success or failure of the step naming the sub use case", d3
p.39; `docs/knowledge-base/cockburn-use-cases.org` lines 383–386). BR-125's
successor holds for a called use case of any level; the steps that call a
user goal and say "the use case succeeds" drop it, an extension saying what
the caller does where it does something else.

Opened with `./recs-db show` before use: BR-125, BR-117, BR-148, BR-149,
ADR-182, IO-118, and every standing use case (UC-88, UC-119, UC-124, UC-129,
UC-132, UC-135, UC-136, UC-137, UC-138, UC-139, UC-146, UC-147, UC-149,
UC-151, UC-154, UC-155, UC-156, UC-158, UC-159, UC-160, UC-161).
`./recs-db lineage` UC-119, UC-120, UC-125, UC-126, BR-125. `./recs-db
cited-by` BR-125, UC-135.

## The rule

`?br-125 A use case fails with a called use case unless it says otherwise`
(61 characters; `BR-117: A record's title is short and tells its reader why and when to open it`).

> Rule: In a use case's text, a step that calls a use case, whatever its
> level, goes on as it is written only where the called use case succeeds;
> where the called use case fails, the use case that calls it fails with it,
> unless an extension of that step says what the use case does instead. The
> condition of such an extension names the failure, and its steps say only
> what the calling use case does: no use case repeats the steps with which a
> use case it calls handles its own extensions, since a record cites another
> record rather than restate it, as ADR-155 §Consequences gives.

Changed from BR-125: "a subfunction" becomes "a use case, whatever its
level", and each later "the subfunction" becomes "the called use case", "the
calling use case" or "a use case it calls". Its reason and its edges (cites
`ADR-155 §Consequences`, uses `UL-99: Record`) are unchanged.

No knowledge base citation: no standing record cites a heading of the
knowledge base or names Cockburn (every standing record's text searched).
`ADR-182 §Decision: A comment in code or a test is a citation and nothing else`
gives knowledge base citations to comments in code and tests, not to records.

### The examples

Examples 1 and 2 are kept word for word: example 1 states its called use
case's level (Subfunction), which still reads under the rule, and example 2
names no level. Example 3's title says "the called use case's extension" for
"the subfunction's extension", its point being level-free; its text names no
level. Example 4 is new, the case the ruling adds:

    4. The one where a user goal calls a user goal
    Given `EX-72: Reserve a book`, whose level is User goal, holds the extension "1a. The borrower already holds three reservations:", handled by "1a1. The system says so; the use case fails."
      And step 3 of `EX-73: Join a reading group`, whose level is User goal, calls `EX-72: Reserve a book` for the group's next book, and no extension of step 3 names its failure
    When Ola joins a reading group, and Ola already holds three reservations
    Then `EX-72: Reserve a book` says so and fails, and `EX-73: Join a reading group` fails with it at step 3: Ola does not join the group

Made up in the library of the other examples rather than from the store's
own use cases (the brief's "e.g." of Create a proposal and Supersede an
accepted record), as every other business rule's examples are; the call
sits at a step of the main success scenario so that the example does not
depend on how an extension ends (the question below). EX-72 and EX-73 are
used by no standing record.

## The steps that call a use case of level User goal or Summary

Every CALLS edge of every standing use case was read with its step. The
older steps the ruling names are now: UC-119 §3a2 (UC-119 still stands),
UC-120 §3a2 → `UC-138 §3a2: Retire an accepted record`, UC-125 §3a, §3b →
`UC-146 §3a, §3b: Agree to a proposal`, UC-126 §4a, §4b →
`UC-135 §4a, §4b: Review a proposal`.

| Record | Step | Calls (level) | Text after the call | Reading under the rule | Change |
|---|---|---|---|---|---|
| UC-88 | 1 | UC-119 (User goal) | none | fails with Create a proposal | none |
| UC-88 | 2 | UC-135 (User goal) | none; 2a, 2b name its outcomes | fails with Review a proposal unless 2a or 2b | none |
| UC-88 | 2b1 | UC-146 (User goal) | none; 2b1a fails, 2b1b back to 2b1 | 2b1b names Agree's deferral (UC-146 §3c, a failure) and retries: an extension doing something else | none |
| UC-119 | 3a2 | UC-137 (User goal) | "; the use case succeeds" | succeeds only where the supersession succeeds; fails with it otherwise | **left out: the question below** |
| UC-135 | 4 | UC-146 (User goal) | none | fails with Agree to a proposal (see Also open) | none |
| UC-135 | 4a | UC-155 (User goal) | "; back to 2" | back to 2 only where the revision succeeds; fails with it otherwise | none |
| UC-135 | 4b | UC-154 (User goal) | "; the use case succeeds" | 4b is the last step's extension: with the ending dropped, the scenario rejoins after step 4, the last, and ends in success where the abandonment succeeds; fails with it otherwise. As `UC-88 §2b1` already ends with a call and no ending | **dropped** |
| UC-138 | 3a2 | UC-137 (User goal) | "; the use case fails" | fails either way | none |
| UC-146 | 3a, 4a2, 5b2, 5c3 | UC-155 (User goal) | "; back to 2" | back to 2 only where the revision succeeds | none |
| UC-146 | 3b | UC-154 (User goal) | "; the use case fails" | fails either way | none |
| UC-149 | 6 | UC-88 (Summary) | none | fails with any change of the standing records it calls | none |
| UC-158 | 4a1 | UC-88 (Summary) | "; back to 3" | back to 3 only where the change succeeds | none |
| UC-160 | 4b2 | UC-88 (Summary) | "; back to 1, …" | back to 1 only where the change succeeds | none |
| UC-161 | 3 | UC-88 (Summary) | none | fails with Change the standing records | none |

`UC-88 var 1` names UC-137 and UC-138 in a variation, not a step.

No step was found that does something other than fail on the called use
case's failure without an extension saying so, so no failure extension is
added.

### `?uc-135` Review a proposal

`UC-135 §4b: Review a proposal`:
- §4b: the record keeper abandons the proposal; the use case succeeds

becomes "4b. The record keeper abandons the proposal." Nothing else changes;
its edges are UC-135's, word for word.

## The question: `UC-119 §3a2: Create a proposal`

The vision: "Every record keeper holds the whole truth of their system in
records that never contradict one another, each one short enough to read,
and the system they get back says what the records say."

We are in `UC-119 §3a, §3a2: Create a proposal`.
- §3a: a standing record already decides it
- §3a2: the record keeper supersedes the accepted record; the use case succeeds

The situation: the ruling has 3a2 drop "the use case succeeds"; 3a2 is in an
extension of step 3 of six, so with nothing after the call the extension
would rejoin the main success scenario at step 4 and the agent would draft a
second record. Under `?br-125` the ending as written already holds only
where `UC-137: Supersede an accepted record` succeeds.

The words: none of the ubiquitous language is in question.

The rule: `?br-125 A use case fails with a called use case unless it says otherwise`
(proposed). No record says where an extension with no ending goes on;
Cockburn: "Each will ends back in the MSS, at a separate success exit, or in
failure" [d3 p.2], "go to step N" written only when the return point is not
obvious [d99 p.75–76] (`docs/knowledge-base/cockburn-use-cases.org`, lines
375–382).

    The one where Ola supersedes the record that already decides it
    Rule: A use case fails with a called use case unless it says otherwise (proposed).
    Given Ola tells the agent "a loan is renewed at most three times"
      And BR-7 "A loan is renewed at most twice" stands
      And the options are:
          (a) 3a2 stays as it is: "The record keeper supersedes the accepted record; the use case succeeds."
          (b) 3a2 drops the ending: "The record keeper supersedes the accepted record."
    When Ola supersedes BR-7 at 3a2, and the supersession succeeds
    Then (a) Create a proposal succeeds; nothing further is drafted
       | (b) Create a proposal goes on at step 4, and the agent drafts the record again

Question: at the Then, (a), or (b), or another ending for 3a2?

My reading is (a): the ending stays, and under `?br-125` it holds only on
the supersession's success, so UC-119 takes no successor in this proposal.

## Also open

- `UC-135 §4: Review a proposal` calls `UC-146: Agree to a proposal`, which,
  shown by a review (`UC-146 §1a`), continues at 3, where the record keeper
  revises (§3a), abandons (§3b, the use case fails) or defers (§3c, the use
  case fails). Under `?br-125` an abandonment or a deferral inside Agree
  fails Review at step 4 unless Review's own 4b and 4c are read as naming
  those failures; 4b, as written, calls Abandon a proposal again. Review's
  4a to 4c and Agree's 3a to 3c say the same choices twice.

## Other faults, listed, not fixed

- `UC-88 §2b1a, §2b1b` are indented four spaces, at the level of 2b1, where
  `IO-118: The text of a use case` gives eight for an extension of a step of
  an extension.
- `UC-88 §2b1a` ("the proposal is abandoned: the use case fails") says what
  `?br-125` gives with no extension, as Agree fails when the proposal is
  abandoned (`UC-146 §3b`).
