---
reviewed: false
---
# Reading list

User story 1 of epic 1.

Each opened with `recs-db show ID`:
- `ADR-229: Number each category of record, and proposals, in its own sequence`, `ADR-230: Build each binary with mix release, started by a program of our own`, `UI-188: The reply recs-db gives when it refuses a file`, `IO-232: A record in a file`, `BR-325: No record change waits for a standing record's vector` and `BR-326: A test is removed or loosened only where no standing record gives what it checks`
- `IO-216: The text of a use case`, `ADR-225: Move an edge to a superseded record's successor, in place`, `BR-323: A proposal moves each standing record's edge to what it supersedes` and `BR-302: recs-db sends a file's records as the file holds them`
- for task 6, `BR-318: An identifier takes the place of a handle only inside an edge`, `IO-230: A proposal as sent to the service`, `IO-218: An attachment in a record's text`, `BR-309: A file or object not wholly in its form is refused whole` and `UI-183: The reply recs-db gives when it is called wrongly`
- `ADR-182: A comment in code or a test is a citation and nothing else`, `DD-63: Identifier`, `UI-124: The reply recs-db gives to a dry run nothing refuses` and `UI-184: The reply recs-db gives when the service cannot be reached or fails`

In the code, form/4 of recs_db/lib/recs_db/record_in_file.ex; field_text/1 of record_text.ex, which reads a field out of its body; and rewrite/5 of service/lib/recs_service/edge_moves.ex.

# Tasks

Each carried out by a Sonnet agent of its own, since its plan gives the exact patches and scripts, and reviewed, read only, against the records by an Opus agent of its own.

1. Each citation in the code of ADR-186, ADR-208, UI-125, IO-229 and BR-284 names its successor. On the branch trf-2027-01-01-tests-records, first and alone: tasks 2 and 3 change files it changes.
2. recs-db: a text may open with empty lines; two tests go; binary_test.exs cites ADR-230. On the branch trf-2027-01-01-tests-records-a.
3. The service: a field is rewritten where its heading has it; MSG comes before UW; seven tests go, one of which task 6 puts back; the tests kept cite what gives them. On the branch trf-2027-01-01-tests-records-b.
4. The skills' text for BR-326, and the map. On the branch trf-2027-01-01-tests-records-c.
5. The branches merged, and a test in each suite that each test has a citation. On the branch trf-2027-01-01-tests-records, once 2, 3 and 4 are reviewed.
6. What the user story's review found: recs-db points at the first wrong line whatever is wrong with it; a use case's field is written from its body in the text; a move of an edge a field and its body do not both cite is refused, and its test stands again. On the branch trf-2027-01-01-tests-records, once 5 is carried out.
7. What the review of task 6 found: recs-db makes each check of a file on every record and move of it, whatever else is wrong there, and points at the first wrong line. On the branch trf-2027-01-01-first-wrong-line, from the merge of the others.
8. What the review of task 7 found: a use case whose interests stand under a second heading is refused at that heading; a line of a move outside its edges, and a keyword given twice, are refused. On the branch trf-2027-01-01-first-wrong-line, last.

Tasks 2, 3 and 4 go side by side once task 1 is committed, each in a worktree of its own: `git worktree add .worktrees/trf-2027-01-01-tests-records-a -b trf-2027-01-01-tests-records-a trf-2027-01-01-tests-records`, and b and c. Task 4 rests on none of them, and may start with task 1. No two change one file.
