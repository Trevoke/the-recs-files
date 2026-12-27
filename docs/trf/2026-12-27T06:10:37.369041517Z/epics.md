The reification is brought up to the records standing at 2026-12-27T06:10:37.369041517Z, which moved once every epic of docs/trf/2026-12-27T02:24:12.525213737Z/epics.md was carried out, reviewed and merged. This folder goes on from there, with congruence at 696f86b6. The one record TRF-258 brought since: `BR-274: A use case leads to each record a proposal adds or would cut off`, which supersedes BR-245.

What the successor changes: a record the proposal retires needs no use case leading to it. The rule's sentence says so, §4 is turned round, a use case retired with the only rule it cites being proposed, and §7 and §8 are new. §1, §2, §3, §5 and §6 have the same keys and say the same.

The places that cite BR-245, plans under docs/trf and what rework.org, rework-material/ and .claude/skills/ hold left out: the write rule and its test, seven lines of service/test/recs_service/web_test.exs, two of service/test/support/relate_case.ex, two rows of docs/reification-skills-map.csv and one line of skills/skill-flow.dot. No skill's text names it, and none needs a change: the lines the two rows name speak only of a record a proposal adds.

The epics, in order:

1. A proposal that retires a record together with what leads to it is made and agreed to, for `BR-274 §4, §7, §8: A use case leads to each record a proposal adds or would cut off`: the write rule, its test, and every other place that cites BR-245.

A fault of recs-db, with the records as they stood, is an epic of its own:

2. Where the retirement of a proposal's source record gives no reason, recs-db says so at the retirement, and not that the file retires no such record. For `IO-158: A proposal file` and `UI-125: The reply recs-db gives when it refuses a file`: recs_db/lib/recs_db/proposal_file.ex and its test. It rests on nothing of epic 1.

Each epic has one user story, and its reification checks are that user story's, in epic-1-story-1-checks.md and epic-2-story-1-checks.md.

What remains of earlier folders: user story 6 of docs/trf/2026-12-26T18:17:53.296185084Z/epic-3.md, and epic 4 there, stay held until a release is published, and with them check 4 of docs/trf/2026-12-27T00:43:44.150839519Z/epic-2-story-1-checks.md and check 1 of its epic-1-checks.md. In a checks file written before, a check that expects what BR-245 §4 said gives way to those here.
