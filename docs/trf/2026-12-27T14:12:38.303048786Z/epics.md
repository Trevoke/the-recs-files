The reification is brought up to the records standing at 2026-12-27T14:41:59.737885536Z. The folder is named for 2026-12-27T14:12:38.303048786Z, the version when its plans were begun: TRF-263 was accepted while they were written, before any was carried out, and is part of the change here. The version before, docs/trf/2026-12-27T06:51:52.692182452Z/, is carried out, reviewed and merged; this folder goes on from congruence at 9a7b13bf.

The records since, in two proposals.

TRF-262:
- `UI-156: The reply recs-db gives when the service refuses a record change`, which is new.
- `IO-197: The service's answer to a record change`, which supersedes IO-190; `UI-155: The reply that says why a write rule refused a record change`, which supersedes UI-106; and `BR-278: recs-db points the service's refusal at the named record's heading`, which supersedes BR-217.
- UC-275, which superseded UC-270 and stands no longer; `UC-276: Agree to a proposal`, which supersedes UC-271; and `UC-277: Abandon a proposal`, which supersedes UC-247.
- `ADR-215: Name only the knowledge base's made-up records in an example`, which supersedes ADR-200.

TRF-263:
- `BR-279: A proposed record's text cites the sections its edges mean`, which is new.
- `UC-278: Send a proposal`, which supersedes UC-275, adds BR-279 at its 2b1, and changes nothing else.

What the successors change:
- The service gives, beside the name of each write rule that refused, the title of the business rule it holds, or, where none, of the architectural decision, and gives the write rule once for each business rule the change breaks: `IO-197 §refused: The service's answer to a record change`.
- recs-db gives that title alone, each record by its record name, and each thing found on one line: `UI-156: The reply recs-db gives when the service refuses a record change`. It pointed at the file's line already, and now gives each line once.
- The agent says the title alone too: `UI-155: The reply that says why a write rule refused a record change`.
- The service refuses a proposed record whose text cites other sections than its edge means: `BR-279: A proposed record's text cites the sections its edges mean`.
- ADR-215 changes no place: no example of the skills names a record of the records store.
- Every other section of each successor has the key it had, and says what the places that cite it rest on.

The places that cite a withdrawn record, plans under docs/trf and what rework.org, rework-material/ and .claude/skills/ hold left out, at 9a7b13bf:
- UC-270: 1 line of README.md, 28 of service/, 78 of recs_db/ and 16 rows of docs/reification-skills-map.csv.
- UC-271: 1 line of README.md, 31 of service/, 14 of recs_db/, 1 of skills/skill-flow.dot and 32 rows of the map.
- UC-247: 5 lines of service/, 2 of recs_db/ and 6 rows of the map.
- BR-217: 5 lines of recs_db/.
- UI-106: 7 lines of service/ and 3 rows of the map.
- IO-190: 69 lines of service/ and 2 of recs_db/.
- BR-217 is also in one line of docs/knowledge-base/, the output of a run, which stays.
- UC-275 and ADR-200: none.

The epics, in order:

1. The service and recs-db give each rule that refused a record change by the title of its business rule or architectural decision, and what cites the withdrawn records cites those that stand: `IO-197 §refused: The service's answer to a record change`, `UI-156: The reply recs-db gives when the service refuses a record change`, `BR-278: recs-db points the service's refusal at the named record's heading`, `UC-278 §2a1, §2b: Send a proposal`, `UC-276 §5a1, §5b, §5c1: Agree to a proposal` and `UC-277 §2a, §2b: Abandon a proposal`.
2. The agent tells the record keeper of a refusal under that title alone: `UI-155: The reply that says why a write rule refused a record change`, `UI-96 §1, §2: The end of a reply that refuses a record change`, `UC-278 §2b1: Send a proposal`, `UC-276 §5b1: Agree to a proposal` and `UC-277 §2a, §2b: Abandon a proposal`. It rests on epic 1, whose reply the agent reads. The evals are set aside by the record keeper, so it is planned as epic 3 of the folder before is: as a reification of the records, with checks and trials by fresh agents.

3. The service refuses a proposed record whose text cites, in double brackets, other sections than its edge means, for `BR-279: A proposed record's text cites the sections its edges mean` and `UC-278 §2b1: Send a proposal`. It rests on epics 1 and 2, and is outlined below; it is planned in full, with its reification checks, once they are carried out.

4. recs-db reads the conditions of a UI record as its sections, for `IO-156: The text of a UI record`, `IO-126: A record in a file` and `BR-229: A file or object not wholly in its form is refused whole`: a fault found while epic 3 was carried out, since `BR-279: A proposed record's text cites the sections its edges mean` cannot hold condition by condition in a record with no sections. It rests on epic 3, and is planned in epic-4.md, one user story, whose reification checks are the epic's.

Each of the first two has one user story, whose reification checks, in epic-1-story-1-checks.md and epic-2-story-1-checks.md, are the epic's.

One part of epic 2 waits for the record keeper: how the agent's reply names the step the work goes back to, as inference 604 says.

Epic 3, in outline:
- Its write rule, in a file of its own in service/priv/rules/, tested by the nine examples of BR-279, and its title in the table of service/lib/recs_service/rules.ex, which the test of epic 1 holds to the citation in that file.
- What the write rule reads: `brackets` in service/lib/recs_service/edge_moves.ex says of each citation in a text only whether it gives sections, and has to say which.
- Which edge a citation goes by is as BR-279 says: in a section of the text, the edges of that section, or the whole record's where the section has none to the record cited; outside every section, the whole record's, or any section's where the whole record has none. A citation of a record with no edge at all stays with `BR-224: A proposed record's text cites only records it has an edge to`, and is not refused twice.
- It has to agree with `rewrite` in the same file, which, as an edge moves, rewrites a citation only where it gives the edge's sections, all and no other, in any order: whatever the write rule lets through, `rewrite` finds, seen by a test that proposes, agrees and moves edges of each case.
- What a row names: the record, the section the citation is in, the record cited, and, in a column of its own, the sections the citation gives.
- The citations: BR-279 beside those of BR-224 and BR-244 in edge_moves.ex.
- The skill recs-writing-records, step 3, has the text give the citation "as its edge does, with the same sections". That says less than the rule where only another step has the edge (§5) and where a section cites what the whole record's edge means (§6). The map gets the row of BR-279, and a trial has an agent draft such a record.
- No standing record breaks the rule, by the script of its drafter, whose draft is in rework-material/drafts/citation-sections/; the planning sees it again.
