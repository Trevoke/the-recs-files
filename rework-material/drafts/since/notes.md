# Notes: the reply of recs-db since

One proposal, `proposal.org`, source record `?since-reply`: a new UI record,
`?since-reply`, and a successor of `UC-208: Bring the reification up to the
standing records`, `?uc-208`, whose step 3 cites it. Nothing is retired, no
term is new, no edge moves.

The direction: rework.org, "On the recs-db read of the change since a
version", 2026-12-12, (1) to (3); the latest version is the version of the
latest record change, `ADR-197 §Consequences`.

## ?since-reply

Titled by its situation, a candidate: "The reply that names each record
standing at one version and not the other", from Record (UL-141), Standing
record (UL-133, as a verb) and Version (UL-71).

- Its first sentence names who gives it (recs-db), and when (asked with
  since, the earlier version first, the later after --as-of: ruling (2)); the
  latest version where no later one is given, citing `ADR-197 §Consequences`.
- Say: the later version, then one record name a line, in identifier order,
  each with ", stands" or ", no longer stands": ruling (1).
- §1: nothing differs: the version, then "No record stands at one version and
  not the other.": ruling (1).
- §2: the later version earlier than the other: "[later version] is earlier
  than [earlier version].", alone: ruling (3).
- Exit status and stream: `IO-147` (whole; it has no sections). §1 is an
  answer, exit 0; §2 is a refusal, the answer no, exit 1, on standard output,
  as `IO-147` gives a refusal.
- Each version is spelled as `IO-171` gives a version (to the nanosecond,
  nine digits; `ADR-151 §Consequences` behind it), so the first line is what
  `UC-208 §6` keeps in a version file.
- Each record name as `SG-31` gives (plain text, no backticks).
- Examples name only made-up records of the knowledge base (`ADR-200
  §Decision`): EX-4 Use pub/sub for overdue notices (retired), EX-6 A late
  book is fined (new), EX-29 Serve the catalogue over HTTP, superseded by
  EX-34 Serve the catalogue over HTTP and gRPC. The versions are made up;
  the later one is `IO-171`'s example.

## ?uc-208, the line changed

- 3: "...and each that stood at the earliest and stands no more." →
  "...and each that stood at the earliest and stands no more, as
  [[?since-reply]] gives them."

One edge added: cites `?since-reply` from 3. Every other line, and every
other edge, is `UC-208`'s as the store holds it, word for word.

3b and 3b1 are left as they are: 3b is the case of `?since-reply §1`, which
§3's citation of the whole reply already reaches; 3b1 is the agent's own
word to the record keeper, not recs-db's reply.

## The moves

None: no record has an edge to `UC-208` (`check-moves.py`: needed 0 held 0
missing 0 extra 0).

## Reached from a use case

`?uc-208` is of level User goal and leads to itself; its §3 cites
`?since-reply`, which cites `ADR-197`, `IO-147`, `IO-171` and `SG-31`, all
standing. Nothing `UC-208` led to is cut off: its edges carry over whole.

## The file

No `#+PROPOSAL` line and no `:IDENTIFIER:` lines: the proposal is not yet
sent.
