---
reviewed: false
---
# Reading list

User story 1 of epic 1.

Each opened with `recs-db show ID`:
- `UI-189: The reply that shows a use case and the records it has edges to`, `UC-314: Send a proposal`, `DD-64 §v1: Proposal`, `UI-183: The reply recs-db gives when it is called wrongly`, `IO-197 §refused: The service's answer to a record change`, `UI-170: The reply recs-db gives when the service refuses a record change`, `BR-309: A file or object not wholly in its form is refused whole`, `IO-232: A record in a file`, `IO-224: A proposal file`, `IO-203: A revision file` and `UI-188: The reply recs-db gives when it refuses a file`
- `DD-63: Identifier`, `DD-68: Proposed record`, `IO-191: A revision as sent to the service`, `IO-215: recs-db's answer under --json`, `UC-199: Revise a proposal`, `BR-327: A file or object is read in any case or order only where this rule says` and `BR-326: A test is removed or loosened only where no standing record gives what it checks`

In the code, context/3 of service/lib/recs_service/reads.ex; send_proposal_file and refused/5 of recs_db/lib/recs_db/cli.ex; read_fault/1 and form/4 of record_in_file.ex; and faults/5 and first_refused/2 of proposal_file.ex.

# Tasks

Each on the branch trf-2027-01-01-file-forms, in this order, as each patch is made on the work of those before it. Each is carried out by an agent of its own, since its plan gives the exact patches, and reviewed, read only, against the records by another.

1. Each citation of UI-179, UC-312 and BR-211 in the code, README.md and the map names what stands in its place.
2. The service gives each UL term a record of a context uses once, in the order of the identifiers. The service is started again once this is merged.
3. `recs-db supersede` goes: `propose` sends every proposal.
4. recs-db gives a rule that refused by its title alone.
5. recs-db refuses a record with no title or no text, a record's or a move's edges with no `:END:`, and a revision file that gives nothing. It waits for the sentences its step 2 names; 1 to 4 do not, and may be merged before it.
6. Each citation of BR-316 in the code names BR-327, a test sends a proposal file and a revision file with their keywords in another order, and the plans move to the version of TRF-294.
7. What follows a file's last line end is no line of it, so that an `:END:` or a text missing at the file's end is said at a line the file has, and a revision file with an empty `#+TITLE:` is refused. It mends what the review of the branch found.
