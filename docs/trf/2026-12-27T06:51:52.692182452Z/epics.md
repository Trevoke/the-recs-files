The reification is brought up to the records standing at 2026-12-27T06:51:52.692182452Z, which moved while the epic of docs/trf/2026-12-27T06:25:40.992265930Z/epics.md was being carried out. That folder keeps its work, on the branch trf-2026-12-27-lean-compiles; this one goes on from that branch at 27ca4c4b, its epic reviewed, and carries out the later epic it names, that the service fetches Lean at its first start.

The records since, in two proposals:
- TRF-260: `BR-276: An updated edge names the successor sections its record rests on`, which supersedes BR-208; `BR-277: A proposal moves each standing record's edge to what it supersedes`, which supersedes BR-225; and `UC-273: Find what a proposal changes`, which supersedes UC-244.
- TRF-261: `ADR-213: Fetch what the service's binary does not carry at its first start` and `UI-153: The reply the service gives when it fetches what its binary does not carry`, which are new; `ADR-214: Carry Relate inside the service's binary`, which supersedes ADR-209; `UC-274: Start the records service`, which supersedes UC-265; and `UI-154: The reply the service gives when a start fails`, which supersedes UI-152.

What the successors change:
- The edges of a record the proposal retires are not moved, nor are those of one it supersedes: the rule of BR-277 and its new §11, the rule of BR-276, and UC-273 at 8. The service does so already; no test shows §11.
- A start finds the Lean its release pins after the place it answers at and before the records store, and fetches it where it is not on the machine: UC-274 at 2 and its new 2g, 2g1 and 2g1a. UI-154 has a new §14 and §15 for the start that cannot. ADR-214 says that no start needs the network for Relate.
- Every other section of each has the same key and says what the places that cite it rest on.

The places that cite a withdrawn record, plans under docs/trf and what rework.org, rework-material/ and .claude/skills/ hold left out, at 27ca4c4b:
- BR-208: 4 lines of service/. The line of docs/knowledge-base/ that holds it is the output of a run, and stays.
- BR-225: 32 lines of service/.
- UC-244: 14 rows of docs/reification-skills-map.csv.
- ADR-209: 5 lines of service/, 4 of packaging/ and 1 row of the map.
- UC-265: 83 lines of service/, 1 of packaging/, 1 of docs/knowledge-base/ and 7 rows of the map.
- UI-152: 109 lines of service/, 2 of packaging/ and 4 rows of the map.

The epics, in order:

1. What cites the six withdrawn records cites those that stand, and `BR-277 §11: A proposal moves each standing record's edge to what it supersedes` has its test.
2. The service fetches Lean at its first start, at the version its release pins, for `ADR-213: Fetch what the service's binary does not carry at its first start`, `UC-274 §2, §2g, §2g1, §2g1a: Start the records service`, `UI-153: The reply the service gives when it fetches what its binary does not carry` and `UI-154 §14, §15: The reply the service gives when a start fails`; the test of the binary sees it, and README.md says what a first start downloads. It rests on epic 1, whose citations it stands beside.

Each of these has one user story, whose reification checks, in epic-1-story-1-checks.md and epic-2-story-1-checks.md, are the epic's.

A later epic, outlined and not planned here, as the text of the skills goes through the recs-skills-* flow, with an eval case first:

3. The skills say what the records now say. Its user stories, in outline:
   1. The agent gives no move of an edge of a record that the proposal supersedes or retires: skills/recs-writing-records/SKILL.md, step 7, its last point, for `UC-273 §8: Find what a proposal changes` and `BR-276: An updated edge names the successor sections its record rests on`; and checks 20 and 21 of epic-1-story-1-checks.md.
   2. The agent writes an edge that two sections of a record hold as two, each in full, with "; " between them, as `IO-126: A record in a file` gives it: an example in skills/recs-writing-records/references/proposal.md, such as "EX-3 §4 from 2; EX-3 §4 from 2a". An agent wrote "from 2, 2a", which no form gives.
   3. The agent's reply to a refusal by a write rule is the one of `UI-106: The reply that says why a write rule refused a record change`: the business rule by its title, what the rule found, "The records are as they were." or "The change is left as it was proposed.", and the step the work goes back to, as `UI-96: The end of a reply that refuses a record change` gives; SKILL.md, step 8, where it says what to do as the service refuses, and where it revises and agrees. The two last need only the text. Where the agent finds the title waits for the record keeper: the service's answer holds the name of the write rule alone, 18 of its 25 names do not turn into the title of their business rule by rewriting, and the store of another system holds none of our business rules.
   4. Whoever starts the service for the first time, and the agent that shows them the command, know before it that it downloads Lean, how large it is and that it takes as long as the download does, and that recs-db is not answered until then: skills/recs-kickstart/references/the-service.md, at 3, and "This system" and the lines on a start in skills/recs-kickstart/agents-seed.md, for `ADR-213 §Consequences: Fetch what the service's binary does not carry at its first start` and `UI-153: The reply the service gives when it fetches what its binary does not carry`. The words of the-service.md "A start that fails says why, in words that open "the service did not start:"" stay true: the line that says what is fetched comes before that one.
   docs/reification-skills-map.csv follows each.

What remains of earlier folders stays as docs/trf/2026-12-27T06:10:37.369041517Z/epics.md lists it. In a checks file written before, a check that has Lean at ~/.local/share/the-recs-files/lean/ gives way to those here.

Epic 3 is planned now, with the evals set aside by the record keeper: as a reification of the records, with checks and trials by fresh agents, in the form of epic 3 of docs/trf/2026-12-27T02:24:12.525213737Z/epics.md. No record stands at one version and not the other since the version this folder is named for. Its user stories are not those of the outline:

3. The skills say what the records now say, in three user stories, each with its reification checks, in epic-3-story-1-checks.md, epic-3-story-2-checks.md and epic-3-story-3-checks.md, which together are the epic's. It rests on epics 1 and 2, which are merged.
   1. The first start downloads Lean: the outline's 4.
   2. The edges that move, and an edge two sections hold: the outline's 1 and 2, with checks 20 and 21 of epic-1-story-1-checks.md.
   3. A data description that does not compile, for `BR-275: A proposal's data descriptions compile, with those that rest on them` and `UC-272 §2b: Draft a record in its category's form`, which the outline did not hold.

The outline's 3, how a reply to a refusal names its business rule, is left out: its records are with the record keeper. skills/skill-flow.dot needs no change: no skill calls another anew, and the records its nodes cite stand.
