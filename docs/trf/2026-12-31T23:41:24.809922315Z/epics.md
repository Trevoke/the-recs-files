The reification is brought up to the records standing at 2026-12-31T23:41:24.809922315Z. It follows them at 2026-12-31T17:23:21.884917385Z now, in both reification modalities, skills and code. TRF-288 is all there is since:

- `BR-323: A proposal moves each standing record's edge to what it supersedes` supersedes BR-321. Its rule and its §12 are new where edges come to be one: the record holds the edge once.
- `BR-324: recs-db refuses a file that shows it would break an invariant` supersedes BR-300. An edge given twice in one record is new, with §5.
- `UC-312: Send a proposal` supersedes UC-310. §2d, §2d1 and §2d1a are new: the service finds what it was sent out of its form, and the agent puts it right once. §var 2, the dry run, takes in §2d.

Every other section keeps its key and its words.

What they change:
- The service, as it accepts a proposal, keeps one edge where two of its moves come to one, and rewrites the text at each place, as today.
- Each read as of an earlier version gives back both edges, for `ADR-191 §Consequences: Keep a node for each move of an edge`: it was by one edge for one move until now.
- recs-db refuses a proposal file or a revision file that gives one record an edge twice, and points at the line. The service's own refusal stays.
- recs-writing-records has the agent treat "The change is malformed:" as it does a file recs-db refuses.

§2d asks nothing new of recs-db: it gives the service's reply already, sent or as a dry run, for a proposal and for a revision, and tests hold it.

The epics, in order:

1. An edge is held once, reads back as it stood, and what is out of its form is put right once: BR-323, BR-324 and UC-312.

It has one user story, whose reification checks, in epic-1-story-1-checks.md, are the epic's.
