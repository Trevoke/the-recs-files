# Notes: cites written bare in UC-210, UC-212, UI-109 and IO-173

One proposal, `proposal.org`, source record `?uc-212`: successors of
`UC-212: Reify a change in the system's reification modalities`,
`UC-210: Bring the reification up to the standing records`,
`UI-109: The reply that names each record standing at one version and not the other`
and `IO-173: The files of a change's plans and inferences`. No move: every
edge into the four records comes from one of the four. Nothing new, nothing
retired, no new term.

The direction: rework.org "On cites written with words" (record keeper,
2026-12-12). TRF-203 moved UC-212's cites from IO-172 to IO-173 but its text
still names IO-172: the service rewrites on a move only a cite written bare,
as `IO-164: An edge in a record's text` gives (cited = "[[" name [sections]
"]]"; the writer writes no record name, title or description in a cite).

Each successor's text is the store's raw text, word for word, but each cite
written with words made bare, and each edge to a record of the proposal
named by its handle. A uses edge (a term) and a calls edge (a use case) keep
their words, as IO-164's described gives. A worded link inside an example is
left: an example shows a record's text as written. Edges: each record's as
the store holds them (UC-212 139, UC-210 89, UI-109 9, IO-173 9), the four
records' edges to one another named by handle.

Note: `recs-db show` displays every cite with its citation as words; the
store's raw text (GET /records/ID, record.text) was read for each record.

## UC-212 (19 lines; 22 cites made bare; 6 point to ?io-173)

The store's text still says IO-172 at 3a1, 4, 5, 6, 7, 8b1 (the stale cites);
each becomes `[[?io-173]]`. The others made bare: ADR-194 §Decision, UI-108,
UI-107, ADR-182 §Decision, ADR-182 §Consequences, ADR-179 §Decision, IO-170,
BR-234, BR-235, BR-236, BR-240, BR-207, BR-237, BR-238, BR-239, BR-241.
Left with words: the calls of UC-151 (3b1, 8a1a1, 8c1a1), UC-188 (3a1a2,
8b1a2, 11a1), UC-189 (3a1a1, 8b1a1), and every uses edge.

- before: `1. The [[UL-110][agent]] finds each place in the [[UL-137][reification]] that [[UL-129][cites]] a [[UL-141][record]] the change [[UL-136][superseded]] or [[UL-135][retired]], or says a [[UL-15][term]] it superseded, as [[ADR-194 §Decision][ADR-194 §Decision: A plan keeps the citations it was written with]] gives, and the lines given by each row of a [[UL-113][reification map]] that names such a record.`
  after: `1. The [[UL-110][agent]] finds each place in the [[UL-137][reification]] that [[UL-129][cites]] a [[UL-141][record]] the change [[UL-136][superseded]] or [[UL-135][retired]], or says a [[UL-15][term]] it superseded, as [[ADR-194 §Decision]] gives, and the lines given by each row of a [[UL-113][reification map]] that names such a record.`
- before: `2. The [[UL-110][agent]] names each place found to the [[UL-144][record keeper]], [[UL-129][citing]] the [[UL-134][withdrawn]] [[UL-141][record]] it cites, or whose [[UL-15][term]] it says, as [[UI-108][UI-108: The reply that names each place citing a withdrawn record]] gives.`
  after: `2. The [[UL-110][agent]] names each place found to the [[UL-144][record keeper]], [[UL-129][citing]] the [[UL-134][withdrawn]] [[UL-141][record]] it cites, or whose [[UL-15][term]] it says, as [[UI-108]] gives.`
- before: `4. The [[UL-110][agent]] writes the plan for the whole change, kept as [[IO-172][The files of a change's plans and inferences]] gives: its [[UL-148][epics]], in order, which [[UL-137][reify]] the change and bring each place found up to date, each with the reification checks that verify it is reified correctly.`
  after: `4. The [[UL-110][agent]] writes the plan for the whole change, kept as [[?io-173]] gives: its [[UL-148][epics]], in order, which [[UL-137][reify]] the change and bring each place found up to date, each with the reification checks that verify it is reified correctly.`
- before: `5. The [[UL-110][agent]] takes up the next [[UL-148][epic]], and breaks it into [[UL-149][user stories]], kept as [[IO-172][The files of a change's plans and inferences]] gives, in order, each with the reification checks that verify it is [[UL-137][reified]] correctly.`
  after: `5. The [[UL-110][agent]] takes up the next [[UL-148][epic]], and breaks it into [[UL-149][user stories]], kept as [[?io-173]] gives, in order, each with the reification checks that verify it is [[UL-137][reified]] correctly.`
- before: `6. The [[UL-110][agent]] takes up the next [[UL-149][user story]], and breaks it into [[UL-150][tasks]], kept as [[IO-172][The files of a change's plans and inferences]] gives, in order.`
  after: `6. The [[UL-110][agent]] takes up the next [[UL-149][user story]], and breaks it into [[UL-150][tasks]], kept as [[?io-173]] gives, in order.`
- before: `7. The [[UL-110][agent]] writes a plan for the next [[UL-150][task]], kept as [[IO-172][The files of a change's plans and inferences]] gives, each step of it [[UL-129][citing]] the [[UL-141][records]] it [[UL-137][reifies]].`
  after: `7. The [[UL-110][agent]] writes a plan for the next [[UL-150][task]], kept as [[?io-173]] gives, each step of it [[UL-129][citing]] the [[UL-141][records]] it [[UL-137][reifies]].`
- before: `10. The [[UL-110][agent]] gives the [[UL-144][record keeper]] a report of the [[UL-137][reification]] and how it was checked, listing each inference it made, with the [[UL-141][records]] it put together to make it, and the reification checks the record keeper runs, as [[UI-107][UI-107: The report that tells the record keeper a change is reified]] gives.`
  after: `10. The [[UL-110][agent]] gives the [[UL-144][record keeper]] a report of the [[UL-137][reification]] and how it was checked, listing each inference it made, with the [[UL-141][records]] it put together to make it, and the reification checks the record keeper runs, as [[UI-107]] gives.`
- before: `3a1. The [[UL-110][agent]] infers the decision from the [[UL-141][records]] that, put together, settle it, and keeps the inference for its report, as [[IO-172][The files of a change's plans and inferences]] gives; it goes on with the step that turned up the decision.`
  after: `3a1. The [[UL-110][agent]] infers the decision from the [[UL-141][records]] that, put together, settle it, and keeps the inference for its report, as [[?io-173]] gives; it goes on with the step that turned up the decision.`
- before: `8b1. The [[UL-110][agent]] infers the decision from the [[UL-141][records]] that, put together, settle it, and keeps the inference for its report, as [[IO-172][The files of a change's plans and inferences]] gives; back to 8.`
  after: `8b1. The [[UL-110][agent]] infers the decision from the [[UL-141][records]] that, put together, settle it, and keeps the inference for its report, as [[?io-173]] gives; back to 8.`
- before: `8c1. The [[UL-110][agent]] [[UL-129][cites]], where the code performs the operation, the heading of the [[UL-122][knowledge base]] that establishes the reason, as [[ADR-182 §Decision][ADR-182 §Decision: A comment in code or a test is a citation and nothing else]] gives; back to 8.`
  after: `8c1. The [[UL-110][agent]] [[UL-129][cites]], where the code performs the operation, the heading of the [[UL-122][knowledge base]] that establishes the reason, as [[ADR-182 §Decision]] gives; back to 8.`
- before: `8c1a1. The [[UL-110][agent]] [[UC-151][adds the reason to the knowledge base]], as [[ADR-182 §Consequences][ADR-182 §Consequences: A comment in code or a test is a citation and nothing else]] gives; back to 8c1.`
  after: `8c1a1. The [[UL-110][agent]] [[UC-151][adds the reason to the knowledge base]], as [[ADR-182 §Consequences]] gives; back to 8c1.`
- before: `8d1. The [[UL-110][agent]] keeps the [[UL-129][citations]] of what the changed lines [[UL-137][reify]] in the [[UL-113][reification map]] of the [[UL-120][reification modality]] they are in, and not in the lines, as [[ADR-179 §Decision][ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map]] gives, each written as [[IO-170][IO-170: A reification map]] gives; back to 8.`
  after: `8d1. The [[UL-110][agent]] keeps the [[UL-129][citations]] of what the changed lines [[UL-137][reify]] in the [[UL-113][reification map]] of the [[UL-120][reification modality]] they are in, and not in the lines, as [[ADR-179 §Decision]] gives, each written as [[IO-170]] gives; back to 8.`
- before: `- 4, 5: [[BR-234][BR-234: Work no end user sees comes before the work the end user sees that rests on it]]`
  after: `- 4, 5: [[BR-234]]`
- before: `- 5, 6, 7: [[BR-235][BR-235: One epic, one user story and one task at a time, in order]]`
  after: `- 5, 6, 7: [[BR-235]]`
- before: `- 5, 6: [[BR-236][BR-236: An epic or a user story is broken down only when work on it starts]]`
  after: `- 5, 6: [[BR-236]]`
- before: `- 7: [[BR-240][BR-240: A task's plan holds only its steps, each citing the records it reifies]]`
  after: `- 7: [[BR-240]]`
- before: `- 7, 8: [[BR-207][BR-207: Only standing records count in a decision]]`
  after: `- 7, 8: [[BR-207]]`
- before: `- 8: [[BR-237][BR-237: No failing test of what the system shows without the UI record it asserts]]; [[BR-238][BR-238: A test is removed or loosened only where a record it cites was withdrawn]]; [[BR-239][BR-239: A test uses the tests' own fixtures and setup before adding its own]]`
  after: `- 8: [[BR-237]]; [[BR-238]]; [[BR-239]]`
- before: `- 8, 10: [[BR-241][BR-241: Work is reported done only on checks run after its last change]]`
  after: `- 8, 10: [[BR-241]]`

## UC-210 (3 lines; 2 cites made bare)

Made bare: UI-109 at 3 (now `[[?ui-109]]`), IO-171 at 6. Step 5's call of
UC-212 keeps its words and names `?uc-212`. Left with words: the calls of
UC-159 (2) and UC-189 (3a1, 3c1), and every uses edge.

- before: `3. The [[UL-110][agent]] finds the [[UL-141][records]] as they stand at the latest [[UL-71][version]] of the records against the earliest version kept in the [[UL-118][system's]] docs/reification-[modality].version of its [[UL-120][reification modalities]] as the one the [[UL-137][reification]] last followed: each record that stands at the latest and did not stand at the earliest, and each that stood at the earliest and stands no more, as [[UI-109][UI-109: The reply that names each record standing at one version and not the other]] gives them.`
  after: `3. The [[UL-110][agent]] finds the [[UL-141][records]] as they stand at the latest [[UL-71][version]] of the records against the earliest version kept in the [[UL-118][system's]] docs/reification-[modality].version of its [[UL-120][reification modalities]] as the one the [[UL-137][reification]] last followed: each record that stands at the latest and did not stand at the earliest, and each that stood at the earliest and stands no more, as [[?ui-109]] gives them.`
- before: `5. The [[UL-110][agent]] [[UC-212][reifies the change]] those [[UL-141][records]] make.`
  after: `5. The [[UL-110][agent]] [[?uc-212][reifies the change]] those [[UL-141][records]] make.`
- before: `6. The [[UL-110][agent]] keeps the latest [[UL-71][version]] of the [[UL-141][records]] in the [[UL-118][system's]] docs/reification-[modality].version of each of its [[UL-120][reification modalities]] as the one the [[UL-137][reification]] last followed, as [[IO-171][IO-171: A version file]] gives.`
  after: `6. The [[UL-110][agent]] keeps the latest [[UL-71][version]] of the [[UL-141][records]] in the [[UL-118][system's]] docs/reification-[modality].version of each of its [[UL-120][reification modalities]] as the one the [[UL-137][reification]] last followed, as [[IO-171]] gives.`

## UI-109 (4 lines; 4 cites made bare)

Made bare: ADR-197 §Consequences, IO-147, IO-171, SG-31. Left with words:
every uses edge; its examples hold no worded link.

- before: `The reply recs-db gives when asked, with since, which [[UL-141][records]] [[UL-133][stand]] at one of two [[UL-71][versions]] of the records and not at the other, the earlier version given first and the later after --as-of, gives the later version on its first line, then each record that stands at one of the two and not at the other, one to a line, in the order of their [[UL-126][identifiers]]: its [[UL-128][record name]], and whether it stands at the later version. Where no later version is given, the later version is the latest version of the records, as [[ADR-197 §Consequences][ADR-197 §Consequences: Write each record change under a version of its own]] gives. Say '[later version]', then, on each line after it, '[record name of the record], stands' where the record stands at the later version and did not at the earlier, or '[record name of the record], no longer stands' where it stood at the earlier version and does not at the later.`
  after: `The reply recs-db gives when asked, with since, which [[UL-141][records]] [[UL-133][stand]] at one of two [[UL-71][versions]] of the records and not at the other, the earlier version given first and the later after --as-of, gives the later version on its first line, then each record that stands at one of the two and not at the other, one to a line, in the order of their [[UL-126][identifiers]]: its [[UL-128][record name]], and whether it stands at the later version. Where no later version is given, the later version is the latest version of the records, as [[ADR-197 §Consequences]] gives. Say '[later version]', then, on each line after it, '[record name of the record], stands' where the record stands at the later version and did not at the earlier, or '[record name of the record], no longer stands' where it stood at the earlier version and does not at the later.`
- before: `The reply's exit status and stream are as [[IO-147][IO-147: Exit statuses and streams of recs-db]] gives.`
  after: `The reply's exit status and stream are as [[IO-147]] gives.`
- before: `Each version in it is written as [[IO-171][IO-171: A version file]] gives a version.`
  after: `Each version in it is written as [[IO-171]] gives a version.`
- before: `Each [[UL-128][record name]] in it is written as [[SG-31][SG-31: A record name in a reply recs-db gives]] gives.`
  after: `Each [[UL-128][record name]] in it is written as [[SG-31]] gives.`

## IO-173 (1 line; 1 cite made bare)

Made bare: IO-171 in "Format:". Left with words: every uses edge.

- before: `Format: ABNF (RFC 5234), for the path of each file that keeps a plan of a change, or the inferences kept for its report, from the root of the system's repository, and for the text of a task's plan. version is as [[IO-171][IO-171: A version file]] gives it.`
  after: `Format: ABNF (RFC 5234), for the path of each file that keeps a plan of a change, or the inferences kept for its report, from the root of the system's repository, and for the text of a task's plan. version is as [[IO-171]] gives it.`

## Records that need no change, left out

Their raw text already writes each cite bare; each worded link in it is a
uses edge or sits in an example, or is grammar text.

- IO-155 (The text of a style guide record): cites IO-107, IO-164, ADR-200,
  IO-126 bare; `[[EX-37][due date]]` three times, in examples.
- IO-156 (The text of a UI record): cites bare; `[[EX-36][loan]]` twice, in
  examples.
- IO-164 (An edge in a record's text): cites IO-157, IO-107, ADR-152
  §Decision bare; `[[" name "][" description "]]` is grammar text, not a
  link; `[[EX-3 §2][EX-3 §2: Renew a loan]]`, `[[EX-15 §3][...]]`,
  `[[EX-36][loaned]]`, `[[EX-46][loaned]]`, `[[EX-70][takes the payment]]`,
  `[[?loan][loan]]`, in examples.
- IO-165 (The text of a data description): cites bare; `[[EX-36][loan]]`,
  in an example.
- IO-166 (The text of a ubiquitous language record): cites bare;
  `[[EX-19][borrower's]]`, `[[EX-19][borrower]]` twice, `[[EX-36][loan]]`
  twice, in examples.

## Moves

None (0 edges, 0 records): UC-210 has no citer; UI-109's only citer is
UC-210, IO-173's is UC-212, UC-212's is UC-210, all superseded here. The
earlier Move of UC-210 (calls UC-212 from 5) is carried by ?uc-210's own
edge, `?uc-212 from 5`.

## Checks

    $ timeout 600 python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/uc-212-bare/proposal.org
    superseded: {'UC-212': '?uc-212', 'UC-210': '?uc-210', 'UI-109': '?ui-109', 'IO-173': '?io-173'}
    needed 0 held 0 missing 0 extra 0

    $ ./recs-db check form ../rework-material/drafts/uc-212-bare/proposal.org
    The change would be applied; nothing was written.

## Questions

None. Also open: other standing records outside these eight may write cites
with words and go stale at their next move; not surveyed.
