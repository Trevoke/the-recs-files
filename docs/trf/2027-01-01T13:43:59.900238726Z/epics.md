The reification is brought up to the records standing at 2027-01-01T13:43:59.900238726Z. It follows them at 2027-01-01T01:14:55.226095285Z now, in both reification modalities, skills and code. Two proposals were accepted since:

- TRF-291, at 2027-01-01T13:43:56.698185344Z: `ADR-229: Number each category of record, and proposals, in its own sequence` supersedes ADR-186, `ADR-230: Build each binary with mix release, started by a program of our own` supersedes ADR-208, `UI-188: The reply recs-db gives when it refuses a file` supersedes UI-125, `IO-232: A record in a file` supersedes IO-229, and `BR-325: No record change waits for a standing record's vector` supersedes BR-284.
- TRF-292, at 2027-01-01T13:43:59.900238726Z: `BR-326: A test is removed or loosened only where no standing record gives what it checks` supersedes BR-238.

What they change:
- ADR-229: a record is found by the identifier it had before its number by each command that reads a record by its identifier, and by a search, as the service does already; and a record whose prefix no category has comes after every other, by its prefix, where the code puts MSG after UW.
- ADR-230: what a binary that cannot be unpacked says, as it says already.
- UI-188: of several lines refused before the service is asked anything, the first is pointed at, alone. recs-db points at a later one where a block has no end line, and where a record's edges, or the text of a use case, an architectural decision or a data description, hold two lines wrong in different ways; and where one of these stands above another wrong line of its record or its move: a heading that is no handle, or in a revision file no name, or that names a record the file names already, an attachment recs-db cannot read, an identifier the record carries already, a move to a record the file does not hold, and a Stakeholders and interests with nothing under it. Of two lines that say the file was sent, it points at the second.
- IO-232: empty lines before and after a text, and before and after what a heading in it opens, are no part of its form. recs-db refuses one before the text of a UI record, an I/O record or a business rule.
- BR-325: a vector that cannot be made is passed over, and the log says which and why (§7), as it does already.
- BR-326: a test no standing record gives goes where the record keeper agrees. They agreed to eight on 2027-01-01, and, the same day, to the service's own check for a missing version going, with what web_test.exs "a version Relate's datetime does not read, or an empty one, …" checks of its reply "since needs a version": recs-db refuses such a call itself, by `UI-183 §3: The reply recs-db gives when it is called wrongly`. They did not agree to "a field that cites the edge and is not found raises" going, which IO-216 gives: it stays.

With them, and resting on records that stand:
- `IO-216: The text of a use case` and `ADR-225 §Decision: Move an edge to a superseded record's successor, in place`: a proposal is not agreed to, answered 503, where a use case's field and one of its steps hold the same citation and it moves both edges.
- `BR-318: An identifier takes the place of a handle only inside an edge`, with IO-216: a use case's field keeps a handle, a file's path or a superseded record its text does not, where a block stands in its body.
- `BR-309: A file or object not wholly in its form is refused whole`, with `IO-224: A proposal file`, `IO-203: A revision file` and UI-188: recs-db drops, and says nothing of, a line of a move that stands above its `:PROPERTIES:` or under its `:END:`, and takes the last of a keyword a file gives twice.
- `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`: a test of each suite that each test has a citation, which is task 7 of rework-material/plans/2027-01-01-test-tidying.md.

The epics, in order:

1. Whoever writes a proposal's file may open a text with an empty line, and has a proposal agreed to whatever a use case's field and step both cite; and each test says what it rests on. For the six records, IO-216, ADR-225 and ADR-182.

It has one user story, whose reification checks, in epic-1-story-1-checks.md, are the epic's.
