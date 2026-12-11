# Notes: UI-103's examples name the business rules that stand

One proposal, `proposal.org`, source record `?ui-103`: one successor of
`UI-103: The reply that says why a write rule refused a record change`, and 38
moved edges of 17 records. Nothing is new, nothing is retired, no term is new.
The successor's edges are UI-103's as they stand. Its title is UI-103's.

The direction: rework.org, "On the next-change draft" (4), and the open item
"UI-103's examples name BR-184, BR-185, BR-186 in plain text"; `ADR-200`'s
decision: a record whose example names this system's own record takes a
successor when that record does.

## The successor, each line changed

- `` `BR-184: No citation joins a missing record or section` `` → `` `BR-223: No citation joins a missing record or section` ``
- `` `BR-185: A proposed record's text cites only records it has an edge to` `` → `` `BR-224: A proposed record's text cites only records it has an edge to` ``
- `` `BR-186: A proposal moves each standing record's edge to what it supersedes` `` → `` `BR-225: A proposal moves each standing record's edge to what it supersedes` ``

BR-223, BR-224 and BR-225 hold the titles the examples gave; no title changed.
Every other line is the store's, word for word.

## Other identifiers of records no longer standing

Searched: the text of each of the 194 standing records, every category, for
`\b(UC|BR|UI|SG|IO|DD|PERF|UL|BC|ADR)-\d+\b` naming a record that does not
stand. Only UI-103 has any. `ADR-186` names UC-1 and BR-12, shape examples of
an identifier ("UC-1, BR-12, TRF-13"), left alone.

## The moves

38 edges (`needed 38 held 38 missing 0 extra 0`), all CITES to `UI-103`, from
17 records: BR-152, BR-196, BR-198, BR-202, BR-203, BR-205, BR-209, BR-210,
BR-211, BR-215, BR-220, BR-222, BR-223, BR-224, BR-225, UC-194 (§5b1), UC-200
(§2b1).

## The file

It has no `#+PROPOSAL` line: with one, `check form` answers "this file was sent
already", as the keyword names a proposal being revised.
