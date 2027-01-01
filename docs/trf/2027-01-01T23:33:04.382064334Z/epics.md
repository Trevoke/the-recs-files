The reification is brought up to the records standing at 2027-01-01T23:33:04.382064334Z. It follows them at 2027-01-01T13:43:59.900238726Z now, in both reification modalities, skills and code. Two proposals were accepted since:

- TRF-293, at 2027-01-01T23:14:34.066710768Z: `UI-189: The reply that shows a use case and the records it has edges to` supersedes UI-179, `UC-314: Send a proposal` supersedes UC-312, and BR-211 is retired.
- TRF-294, at 2027-01-01T23:33:04.382064334Z: `BR-327: A file or object is read in any case or order only where this rule says` supersedes BR-316.

What they change:
- UI-189: the UL terms each record of a context uses come once each, in the order of their identifiers. The service gives one for each edge, in the order of the edges. The records themselves come so already.
- UC-314: 2b1 no longer cites BR-211. Nothing the reification does changes.
- BR-211: `DD-64 §v1: Proposal` and `BR-309: A file or object not wholly in its form is refused whole` give what it ruled. Nothing the reification does changes.
- `BR-327 §10: A file or object is read in any case or order only where this rule says`: the keywords of a proposal file or a revision file are read in any order. recs-db reads them so already; no test sent them in another order and had the file read.
- Each place that cites one of the four cites what stands in its place. No text of a skill cites them; the map does, for UC-312.

With them, and resting on records that stand:
- The record keeper decided on 2027-01-01 that `recs-db supersede`, which no record names, goes: `propose` sends every proposal, as `UC-314 §1: Send a proposal` has it, and `UI-183 §2: The reply recs-db gives when it is called wrongly` gives what `supersede` is then answered.
- `IO-197 §refused: The service's answer to a record change` and `UI-170: The reply recs-db gives when the service refuses a record change`: recs-db gives a rule by its title, and by the write rule's name where it has none, which the service never sends.
- `BR-309: A file or object not wholly in its form is refused whole`, with `IO-232: A record in a file`, `DD-68 §v1, §v2: Proposed record`, `IO-224: A proposal file` and `IO-203: A revision file`: recs-db sends a record with no title or no text, a record or a move whose edges have no `:END:` where no wrong line follows them, and a revision file that gives no record, retirement, move or removal. The record keeper ruled on 2027-01-01 that one with a new title alone is refused too.

The epics, in order:

1. Whoever asks for a use case's context finds each UL term once and in order; whoever sends a proposal has one command for it, and is told at which line a file lacks what its form asks for. For `UI-189: The reply that shows a use case and the records it has edges to`, `UC-314: Send a proposal`, `DD-64 §v1: Proposal`, `UI-183: The reply recs-db gives when it is called wrongly`, `IO-197 §refused: The service's answer to a record change`, `UI-170: The reply recs-db gives when the service refuses a record change`, `BR-309: A file or object not wholly in its form is refused whole`, `IO-232: A record in a file`, `IO-224: A proposal file`, `IO-203: A revision file`, `UI-188: The reply recs-db gives when it refuses a file` and `BR-327: A file or object is read in any case or order only where this rule says`.

It has one user story, whose reification checks, in epic-1-story-1-checks.md, are the epic's.
