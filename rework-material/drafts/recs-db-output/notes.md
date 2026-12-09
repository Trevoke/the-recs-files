# Notes: recs-db's exit statuses and streams are held in one I/O record

One proposal, `proposal.org`, source record `?io-status`. It holds one new I/O
record, two successors, and one moved edge of one record. Nothing is retired,
and no term is new. The rulings it carries are in rework.org, under "Form
questions, rulings 2026-12-09":
- UI (1), "Exit statuses", "Streams", "Empty listings"
- I/O (7), (8), (9), "The words", (10), (11), "Reader lists", "Writer lists"
- the title ruling under "A record's title" (option (b)): an I/O record takes
  a name, and its text's first sentence states the decision.

Opened with `./recs-db show` before use: UI-35, UI-36, UI-46, UI-47, IO-73,
IO-74, IO-77, IO-79, IO-80, IO-81, IO-84, BR-66, BR-80, BR-89, BR-90, BR-92,
ADR-103, ADR-134 and UC-97. Also read: the titles of every standing IO, UI,
SG, UL and BC record (`./recs-db projection`), and `./recs-db cited-by UI-35`
and `UI-36`. Read from the knowledge base and the drafts:
`docs/knowledge-base/published-cli-output-guidance-*.org`,
`rework-material/form-research/titles.md`, `recs_db/lib/recs_db/cli.ex` and
`main.ex`.

`./recs-db check form proposal.org` gives: "The change would be applied;
nothing was written." (status 0).

## The new record

`?io-status Exit statuses and streams of recs-db` (candidate title)

- `BR-90: A record's title is short and tells a reader of its category why and when to open it`
  and the title ruling: the title is a name, and the first sentence states
  the decision.
- `BR-66: A record has edges only to its own category and the categories its category points to`:
  - an I/O format points to data descriptions, architectural decisions and
    terms. `?io-status` cites `ADR-103 §Decision: Serve the records service over HTTP`
    for the service it cannot reach.
  - a user interface points to I/O formats, so `?ui-35` and `?ui-36` cite
    `?io-status`.
  - An I/O record cannot cite a UI record. The words of each answer stay in
    the UI records, and `?io-status` does not name them.
- (7): the record holds the form alone. It does not say who reads recs-db's
  output (a person, a script, the agent), and it has no "The writer:" list
  and no "recs-db, reading:" list. recs-db is named only because the form is
  the form of recs-db's output.
- (11): each exit status is an entry, keyed 0 to 3. The examples are not
  entries.
- (8), one refused example: I judge that it does not apply here. Nothing reads
  this form and refuses it. Status 1 covers a refusal, but the refusal is an
  outcome of the command and not a refusal of this form. The four examples
  are one for each status, each named "Example, <what it shows>:".
- The examples send one stream to /dev/null and print `$?`. That shows which
  stream holds the answer without quoting any answer's words, except the
  first example, which reuses `UI-36: The reply that lists the open proposals, each by its source record`'s
  example line.

### The opening line of the list of entries, and the notation line

Chosen: "Each exit status:".

"The words" ruling (b) offers "Each rule:" (a grammar, ABNF), "Each member:"
(JSON) and "Each section:" (a category's form). None of the three fits:
- this record is not a grammar;
- it is not JSON;
- it is not the form of a category's text. "Each section:" there lists the
  sections of the text being described, not the record's own entries.

The ruling's principle is that each notation's own word opens the list. The
notation here is POSIX's utility description (XCU §1.4), which states a
utility's outcome under the heading EXIT STATUS and calls each entry a
"value". "Exit status" is POSIX's heading, the ruling's own words and the
knowledge base entry's words. Alternative: "Each value:" (POSIX's word inside
that section), which is shorter but says less on its own. Both are candidates
for the record keeper.

The notation line follows "Format: JSON (RFC 8259): …" in
`IO-80: A proposal is sent to the service as one JSON object of its title, its source record, its records, its retirements and the edges it moves`:
"Format: the exit status, standard output and standard error of a command, as
POSIX.1-2024 describes a utility's under EXIT STATUS, STDOUT and STDERR (XCU
§1.4)." I put it second, after the decision sentence, because the title ruling
puts the decision first. Which of the two opening lines comes first is a
matter for the I/O form record of (9), which does not exist yet (open
question 6).

## The title

Chosen: "Exit statuses and streams of recs-db" (candidate). It is a name, as
the ruling gives an I/O record, 6 words and 36 characters long, and it names
the two things the record keeper's rulings put in it.

Alternative: "recs-db exit statuses" (candidate). It is shorter and names
what a reader looks up first, but it leaves the streams out of the title.

Words: "exit status", "standard output", "standard error", "stream",
"command", "answer" and "called wrongly" are the rulings' and POSIX's plain
words. None of them is a term, and none is spelled like a term of Record
management or Proposal context.

## The successors: changed text, old and new

Only the one sentence that cites `?io-status` is added to each. Their other
text, examples and edges stay as they are, apart from the new CITES edge. The
added sentence is placed where each reply is given, before the plain-text
line. Neither record spoke of a stream or a status before.

`?ui-35` succeeds `UI-35: The reply recs-db gives when a proposal is revised`.
- Old: (no sentence)
- New, a paragraph after the second: "The reply's exit status and stream are
  as [[?io-status]] gives."
- Edges: CITES `?io-status` is added.

`?ui-36` succeeds `UI-36: The reply that lists the open proposals, each by its source record`.
- Old: (no sentence)
- New, a paragraph after the first: "The reply's exit status and stream are as
  [[?io-status]] gives."
- Edges: CITES `?io-status` is added.

A script compared each successor's text with `./recs-db --json show`. The
only difference is the added paragraph.

## Moves

`BR-92: A proposal moves each edge of a standing record to a record it supersedes`
requires each move, made as `ADR-134 §Decision: Move an edge to a superseded record's successor, in place`
gives, to the one successor, as
`BR-80: An updated edge goes to the successor and sections that carry what its record rests on`
gives.
- `UI-35: The reply recs-db gives when a proposal is revised`: 1 edge.
  `UC-97 §4: Revise a proposal` cites it whole (step 4: "gives the record
  keeper recs-db's reply, as UI-35 gives"). The edge moves to `?ui-35`.
- `UI-36: The reply that lists the open proposals, each by its source record`:
  no edges.

A script compared the `* Move` blocks with `./recs-db --json cited-by` for
UI-35 and UI-36: 1 move needed, 1 held, none missing, none extra. No proposal
is open (`./recs-db proposals`: "No open proposals.").

## Empty listings

The ruling: every recs-db command that lists records and finds none says so
in a sentence, with status 0, and the words go in its UI record.

Which UI records hold a recs-db listing (`./recs-db projection UI`): only
`UI-36: The reply that lists the open proposals, each by its source record`.
`UI-35: The reply recs-db gives when a proposal is revised` lists the records a
revision abandoned, but only where it abandoned some; it is not a listing that
can come back empty. UI-46 to UI-52 are the agent's replies, not recs-db's.
UI-36 already holds its empty sentence ("No open proposals."), so no successor
gains one. No UI record is created here.

What each command does today when it finds none (run 2026-12-09), and the
words I propose. Every word marked "(candidate)" is for the record keeper to
agree. Each sentence is built from the command's own words (AGENTS.md: "the
records whose text holds the words"; usage: "standing records that cite one no
longer standing") and existing terms: `UL-52: Standing record`,
`UL-78: Edge` and `UL-61: Projection` (Record management).

| Command | Today, when it finds none | Has a UI record | Candidate words |
|---|---|---|---|
| `search WORDS` | prints nothing, status 0 | no | 'No standing record's text holds [the words].'; under --all, 'No record's text holds [the words].' (candidate) |
| `cited-by ID` | prints nothing, status 0 | no | 'No standing record cites [record name].'; under --all, 'No record cites [record name].' (candidate) |
| `uses ID` | prints nothing, status 0 (it lists the records that use ID) | no | 'No standing record uses [record name].'; under --all, 'No record uses [record name].' (candidate) |
| `cites ID` | prints nothing, status 0 (it lists ID's own edges, of every kind) | no | '[record name] has no edges.' (candidate) |
| `lineage ID` | 'Nothing supersedes it, and it supersedes nothing.', status 0 | no | already says so; its words have no UI record |
| `context USE-CASE` | prints the record and its sections, and no cited record | no | I am not sure this is a listing that finds none, as the record itself is always shown. If it is: '[record name] cites no record.' (candidate) |
| `projection KIND` | 'No standing PERF records.' / 'No proposed PERF records.', status 0 | no | already says so; its words have no UI record. Flagged, not fixed: "PERF records" says the prefix where the category is meant. |
| `proposals` | 'No open proposals.', status 0 | UI-36 | already held |
| `check citations` | 'Every standing record cites only standing records.', status 0 | no | already says so; its words have no UI record |

As the ruling asks, this stops at the successors of existing UI records, and
none gains a sentence. A UI record for each command without one is a
follow-on (search, cited-by, uses, cites, lineage, context, projection, check
citations). Their words are above.

`uses`, `cites` and `cited-by` give status 0 and nothing for a record that is
not held (see below). Once each says its empty sentence, `uses EX-99` would
say "No standing record uses EX-99" for a record that does not exist. That
difference needs fixing before the empty sentences are added.

## Differences between the code and the rulings

Checked in `recs_db/lib/recs_db/cli.ex` and `main.ex`, and by running
recs-db. `Main.main` writes status 0 and 1 to standard output and every other
status to standard error, which holds the "Streams" ruling for nearly every
command. These are the differences. The draft records the rulings, not the
code.

1. A record not held, through `uses`, `cites` or `cited-by`: `uses EX-99` and
   `uses UC-9999` print nothing and give status 0. The ruling gives 1, and an
   answer on standard output. (`show`, `context` and `proposal` give 1 and "no
   record …".)
2. recs-db's own refusal of a proposal file or revision file (the refusals
   IO-79 and IO-84 list, pointing at the line), and a file it cannot read:
   status 2, on standard error. Example: "bad.org:2: ?y is the handle of no
   record of this file, and the identifier of none it retires", status 2. The
   ruling gives 1 to "a proposal refused" and puts "a refusal" on standard
   output. Whether recs-db's refusal of the file is "called wrongly" or "the
   answer is no" is not settled (question 1).
3. `--json`, when the proposal is made but the file cannot be written back:
   status 1, with the line "… was left as it was" written to standard error
   (cli.ex `send_op`). The ruling puts only 2 and 3 on standard error.
   Without `--json` the line goes to standard output.
4. The proposal or revision is made, but recs-db cannot write the identifiers
   back into the file (UI-35 paragraph 2): status 1. The command did what it
   was asked of the service, so status 0 is also a reading (question 2).
5. The service is reached but answers with a status recs-db has no case for
   (for example IO-77's 503 `{"error": …}`, or a 500): status 1, "the service
   answered 503: …", on standard output. The ruling's 3 is "cannot be
   reached"; this is neither clearly 1 nor 3 (question 3).
6. `projection XX`, a prefix that is no category's: status 1, "no projection
   of kind XX", on standard output. This could be read as called wrongly (2)
   (question 4).
7. `proposal TRF-N --file PATH`, when the review file cannot be written:
   status 1. This is not a "no" in the ruling's list (question 2).
8. `main.ex`: a failed write to standard output other than a broken pipe
   raises `File.Error`, so the process ends with an uncaught exception, not
   one of the four statuses.

Matches: an unknown command, a missing argument, an unknown option and `retire`
without `--reason` give 2, the usage, on standard error. A service that cannot
be reached gives 3, "cannot reach the service: …", on standard error. The
service's 409 and 400 refusals give 1, on standard output. `check citations`
gives 1 when it finds something. The 404 "no record …" gives 1, on standard
output.

## Open questions for the record keeper

1. recs-db's own refusal of a proposal or revision file (difference 2): is it
   "called wrongly" (2, standard error, as now) or "the answer is no" (1,
   standard output)? The ruling lists "a proposal refused" under 1, and I take
   that to mean the service's refusal. I am unsure whether a file recs-db
   refuses before sending counts as a proposal refused.
2. A change that is made, followed by a file recs-db cannot write
   (differences 3, 4 and 7): 0, since the command did what it was asked, or
   1? And does the "left as it was" line go to standard output under
   `--json` too?
3. A service that is reached but answers with an error that is not a refusal
   (difference 5): 1, 3, or a status of its own?
4. A projection of a prefix that is no category's (difference 6): 1 or 2?
5. Does the record say that the statuses and streams are the same under
   `--json`? recs-db gives the same statuses with `--json`. The rulings do not
   mention `--json`, so the draft says nothing about it.
6. The I/O opening lines (9): the decision sentence comes first and the
   "Format:" line second, as the title ruling asks. The I/O form record that
   sets the opening words does not exist yet.
7. The list word: "Each exit status:" (chosen) or "Each value:"?

## Other faults found (listed, not fixed)

- `IO-84: A record in a file is a heading of its handle or identifier and its title, its category and edges, and its text`
  gives an I/O record no sections ("a record of any other category has no
  fields and no sections"). Ruling (11) makes an I/O record's entries
  sections, so `?io-status`'s keys 0 to 3 are not sections recs-db reads,
  and the successors cite it whole. This is the same open matter as UI-49's
  keys (rework.org, "Open from TRF-139").
- UI-36 is cited by no record. Ruling (6) says an extension of UC-109 and of
  UC-92 cites it; that edge is not in the store yet.
- IO-73, IO-79, IO-80 and IO-84 still open their lists with "Each part" or
  "Each part of a record"; "Part goes" by "The words" ruling, at each one's
  next change.
- `cli.ex` cites superseded records in its comments: "UI-37: The reply that
  shows a proposal" (now `UI-47: The reply that shows a proposal`), "UI-34:
  The reply that tells the record keeper why a write rule refused a change"
  (now UI-52), and "ADR-109 §Consequences: Send each record change as its
  smallest unique representation" (now ADR-129). These are for the citation
  pass in the reification.
- The service answers `projection XX` with 404, as it answers a record that
  is not held, so recs-db cannot tell a prefix that is no category's from a
  record not held (question 4).
