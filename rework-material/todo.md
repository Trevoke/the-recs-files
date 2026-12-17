# Foreman's to-do list for the rework

The order of work. `rework.org` holds the record keeper's decisions alone.

## The approach (record keeper, 2026-11-28)
Use cases first. Review the nine user workflows (still named UW) against the
new rules: which level of use case each is, and whether any needs reworking,
recategorizing, or a reusable use case extracted. Then bring them in one at a
time, and for each, break down the records it refers to as we go, so the work
always reaches back to the vision and the stakeholders' interests.

## Now
- Review of the nine user workflows: done, in
  `rework-material/drafts/use-cases/review.md`. Suggested core: Create a
  record; import order Create, Answer, Supersede, Retire, Clarify, Rename,
  Redefine, Realize, Start. Open: review Q1-Q4 (Q2, agent as system or actor,
  bears on every step).
- Start with Create a record, the fundamental action (record keeper,
  2026-11-28). Supersede a record is the likely core, where teams spend their
  time; it comes next. The two shared fragments (Agree to a record change,
  Choose a word for a new concept) look like subfunctions by Cockburn's
  coffee-break test; level to confirm with the record keeper.
- Change 3 done (record keeper, 2026-11-28): `ADR-20261015-p3cx: Feature
  records are written in EARS` is Retired at stamp
  2026-11-28T21:08:24.606156560Z (`rework-material/drafts/change-3-retire-ears.md`).
  The 14 feature records in `docs/` still stand in EARS until each dissolves,
  use case by use case.
- Dissolve the 14 standing feature records as early as possible (record
  keeper, 2026-11-28). The dissolution map is drafted in
  `rework-material/drafts/dissolve/map.md`, with 8 questions (Q1-Q8) for the
  record keeper. Q1 (all of a feature's successors in one change?) blocks
  dissolving use case by use case.
- Changes 1 and 2 are corrected against the placement test: change 1 has seven
  records (accepted), change 2 five (accepted). The projection ADR is gone (it is a feature), and
  `Name the point of the records on the commit…` is cut whole (OPEN: a step
  of the Realize use case, or an ADR). `dissolve/map.md` still cites the
  removed projection ADR and sends material to `nz3v`'s successor: to refresh.
- Change 1 accepted (record keeper, 2026-11-28) into the records database:
  proposed at stamp 2026-11-28T20:28:50.030331386Z, accepted at stamp
  2026-11-28T20:28:52.794120530Z (`0x9q`, `1kjw`, `bt47`, `dpfk`, `dwfj`,
  `jkhk`, `2r7w`; `ADR-20261015-0v6s` Superseded). The change file is
  `rework-material/drafts/change-1-records-in-relate.json`. The replacements
  are held: the old records in `docs/` are replaced use case by use case, and
  `AGENTS.md` in the skills phase; the invalidated-sentence lists stay in
  `drafts/change-1-records-in-relate.md`. Change 3 (retiring `p3cx`) is done, below.
- Change 2 accepted (record keeper, 2026-11-28) into the records database:
  proposed at stamp 2026-11-28T21:03:16.397111051Z, accepted at stamp 2026-11-28T21:03:21.902715029Z (`zvqv`, `agq7`, `qd7w`, `szsy`,
  `4smt`; `ADR-20261015-nz3v` and `ADR-20261015-70tz` Superseded). The change
  file is `rework-material/drafts/change-2-history-in-the-graph.json`. The
  replacements are held: the old records in `docs/` are replaced use case by
  use case, and `AGENTS.md` in the skills phase; the invalidated-sentence lists
  stay in `drafts/change-2-history-in-the-graph.md`. The open questions it
  carried remain open (the cut `Name the point of the records on the commit...`
  record; a revision that drops a part another proposal cites; `hqcr`).

- Renamed (record keeper, 2026-11-28): "Falsified sentence" is "Invalidated sentence", and the verb is "invalidate". Proposed at stamp 2026-11-28T23:54:46.291938097Z and accepted at stamp 2026-11-28T23:54:50.121237362Z, written into the records database: `UL-20261128-yyb8: Invalidated sentence`, which supersedes `UL-20261015-wsw6: Falsified sentence`; the change file is `rework-material/drafts/ul-invalidated-sentence.json`. The sweep of the word is done in the drafts; the old records in `docs/`, `AGENTS.md`, the skills and the two accepted records of change 2 that cite `wsw6` (`zvqv`, `qd7w`) hold the old word, listed in the Change the standing records `.md` (`drafts/use-cases/change-the-standing-records/`).
- Change the standing records drafted (2026-11-28, redrafted from Create a record at
  the record keeper's user goals, `rework.org` "Actors"; retitled from Add a
  standing record the same day): 23 records in
  `rework-material/drafts/use-cases/change-the-standing-records/` (the summary
  Change the standing records; the user goals Create a proposal, Review a proposal, Revise
  a proposal, Agree to a proposal, Abandon a proposal; the subfunction Validate
  a proposal against the standing records; 10 business rules, 3 UI records,
  the UL records Proposal and Recs files, an ADR for acting through an LLM
  agent). It passes `check form` and was accepted into a throwaway store.
  Supersede and Retire are called as the old user workflows until their
  successors exist. Waiting on the record keeper: the form choices and the
  open list in its `.md`.
  Revised (2026-11-28, the record keeper's decisions in `rework.org`
  "Actors", 774faac): 24 records. Validate only reports and every change goes
  through Revise; Review can end by calling Agree, or deferred; retiring goes
  through a proposal; `Proposal` reworded; `UL-20261128-s1m6: Record change`
  supersedes `UL-20261015-4pyj`. Passes `check form`, accepted into a
  throwaway store. Superseding `4pyj` leaves 16 USES edges from nine accepted
  ADRs of changes 1 and 2 on the old term: their successors are a sweep still
  to do.
- Service: fixed (53af099). Accepting a successor whose predecessor is no
  longer Accepted is refused by `supersedes_standing`.
- Service: `status_move` allows Proposed to Accepted or Abandoned only; the
  `withdraw` operation is gone and `reject` sets Abandoned.

- Service: revising a proposed record is built (9df1c63, 2c163b6). Settled
  (record keeper, 2026-11-28): the verb is revise; `recorded_at` becomes the
  stamp of the revision; no earlier wording is kept. Open: a revision can drop
  a part another proposal cites.

- Drafts updated: Agree 2a revises; a declined proposal is Abandoned; `zvqv`
  is now `Every change to an accepted record supersedes it`. The rewording
  question (Withdrawn, Rejected or Superseded) and the Withdrawn conflict are
  settled by Abandoned. Settled (record keeper, 2026-11-28): the command is
  `abandon`, renamed in recs-db and the service op (`reject` is now
  malformed). Accepted (record keeper, 2026-11-28), written into the records
  database at stamp 2026-11-28T18:19:06.693174722Z: `UL-20261128-x9mt: Abandoned`,
  which supersedes `UL-20261015-fdb5: Rejected`; the change file is
  `rework-material/drafts/ul-abandoned.json`, and the Create drafts no longer
  carry it (the other "rejected" sentences have their replacements listed there). Create's `.md` dry-run section is re-run (2026-11-28, throwaway store
  loaded from `docs/`).

- Service: a USES edge to a superseded UL record counts as a use of its standing successor (rework.org, "A use of a term follows the term's lineage"): `check citations` and the write rules follow SUPERSEDES from a used UL record to its standing successor, and stop listing such uses as stale. Card for an agent, test-first.
- Supersede the accepted records of changes 1 and 2 so they point at the new UL records (`Recs files`, `Proposal`, `Invalidated sentence`, `Record change`) where their text names them, and replace their "falsify" wording (`zvqv`, `qd7w`). Record keeper, 2026-11-28: needed anyway, whatever the lineage rule saves.

- Proposal-node change accepted (record keeper, 2026-12-02) into the records database: 45 records proposed at version 2026-12-02T23:16:24.075559855Z and accepted at version 2026-12-02T23:16:44.565801554Z (`rework-material/drafts/proposal-node/`). The service takes the BC kind and the BELONGS_TO edge (be3e9db). `check citations` went from 28 lines to 21. Next: the proposal-node service change and migration, with the I/O format spoke; then redraft Supersede and Retire.
- Service: a term linked to a second bounded context is refused (43a620b).
- I/O format spoke and the bounded-context business rule accepted (record keeper, 2026-12-03) into the records database: the 8 records of `drafts/io-proposal-file/` proposed at version 2026-12-03T14:24:27.171941374Z and accepted at 2026-12-03T14:24:27.385900392Z; `BR-20261203-rqpt` proposed at 2026-12-03T14:24:27.579711995Z and accepted at 2026-12-03T14:24:27.770434836Z. Gates A and B of the plan are open. Next: the data description of a proposal, its JSON's IO record and the DD text form drawn from it, as one change; then the plan's code tasks.
- First data description accepted (record keeper, 2026-12-03): the 15 records of `drafts/dd-proposal/` (seven DDs, three IO, five successors) proposed at version 2026-12-03T15:10:46.356616244Z and accepted at 2026-12-03T15:10:46.572916497Z. Next, a small change of its own: successors of `IO-20261203-gkx5` and `IO-20261203-8r65` filling the "{REC}" placeholder with `IO-20261203-7jmf`, and UL records for handle, edge, retirement and invariant, each with its bounded context. Later: DDs for revise, agree and abandon; how the agent compiles a draft whose handles Lean refuses as module names.
- Direction repair accepted (record keeper, 2026-12-03): `BR-20261203-f00j`, `BR-20261203-0zhs` and `ADR-20261203-s2t3` (supersedes `ADR-20261202-2ay3`), proposed at version 2026-12-03T20:41:16.021939424Z and accepted at 2026-12-03T20:41:16.236515130Z (`drafts/edge-direction-repair/`). The edit list goes into the migration (plan Tasks 39–40; the plan needs updating for it, for the direction write rules and the no-loop rule). Next: proposal (2), the block record (rework.org d923dba, with "Used by" gone from the use case text form); then proposal (3), the four terms with their USES successors.
- Block proposal accepted (record keeper, 2026-12-03): the 13 records of `drafts/io-block/`, proposed at version 2026-12-03T21:13:53.754275085Z and accepted at 2026-12-03T21:13:53.960069997Z. Task 41 (was 39) drops the 17 edit-list entries they carry and retargets the 14 adds that point at records they superseded (listed in `io-block.md`). Next: proposal (3), the four terms with their USES successors.
- Four-term proposal accepted (record keeper, 2026-12-03): the 65 records of `drafts/ul-four-terms/` (Handle, Edge, Retirement, Invariant and 61 successors), proposed at version 2026-12-03T23:41:42.583530090Z and accepted at 2026-12-03T23:41:42.945753988Z; `check citations` 21 → 5 lines. Task 41 (was 39) drops or retargets the 68 edit-list entries they carry. Next: update the plan for the edit list, the direction and no-loop write rules and Task 39; reword `BR-20261203-f00j` and `BR-20261203-0zhs` to use "edge".
- The two rules reworded with "edge" (record keeper, 2026-12-03): `BR-20261203-5ybq: A record has edges only to its own category and the categories its category points to` and `BR-20261203-6c5x: No chain of edges leads back to the record it starts from`, supersede edges outside both, proposed at version 2026-12-04T01:18:19.412564155Z and accepted at 2026-12-04T01:18:19.612406925Z (`drafts/br-edge-wording/`). The service refuses a proposal that breaks either, checking the proposal's records only. Next: repoint the plan's Tasks 23–24 (and lines 92, 100, 1599–1600, 3688, 3707, 3789) to the successors and their new titles.
- The edge rules named in the use cases, and a proposal's records resting on standing records by every edge (record keeper, 2026-12-04): `drafts/uc-write-rules/` (5 use cases) proposed at 2026-12-04T05:03:12.153072004Z, accepted at 05:03:12.409907459Z; `drafts/br-proposal-edges/` (`BR-20261203-5x6q` and 5 use cases) proposed at 05:03:12.855579566Z, accepted at 05:03:13.111736021Z. Next: repoint the plan to the new use cases and `BR-20261203-5x6q` (Task 21 needs a test for a call, example 7); open: `ADR-20261203-y5p4 §Consequences` narrower wording; "cites or uses" in Agree §6, §6a, Review §3a1 and Find the sentences §1; recs-db runs only from `recs_db/`.
- Skill change (rework.org, 2026-12-04): `recs-writing-records` gains the shared-subfunction drafting check, through the `recs-skills-*` flow, with an eval case drawn from the uc-every-edge draft (the clause first written into Create §6, Revise §4 and Validate §2).
- Every edge but supersede counts as resting on a record, carried by one subfunction, `Find what a proposal changes` (record keeper, 2026-12-04): `drafts/uc-every-edge/` (7 use cases, 2 UI records) proposed at 2026-12-04T17:44:06.343165439Z, accepted at 17:44:06.600929768Z. Next: repoint the plan to the 9 successors (about 23 lines, plus 64, 135 and 3194 for the reply that shows a proposal; Task 25 needs tests for a call, an import and a bounded-context edge; Task 30 prints "belongs to it"); then the `ADR-20261203-y5p4 §Consequences` successor in its own proposal. Open: the reply's "shown again after a revision" paragraph names only a successor for an invalidated sentence; Agree §6 does not list the proposal's own successors.
- Plan repointed to the uc-every-edge successors (Task 25 +3 tests: a call, an import, a term's bounded context; Task 30 prints "belongs to it"; service 189 (197), recs-db 37). Open: no task builds `UI-20261204-2fg0: The reply that tells the record keeper a record the proposal changes has no successor`; the import test pairs I/O with I/O, which Task 23 may refuse.
- `Supersede an accepted record` and `Retire an accepted record` (record keeper, 2026-12-04): `drafts/uc-supersede-retire/` (7 records) proposed at 2026-12-04T20:30:27.429217472Z, accepted at 20:30:27.694989029Z. `check citations` is now 8 lines (the three user workflows citing `Supersede a record`); dry runs replay uc-supersede-retire after uc-every-edge. Next: repoint the plan (9g0x→w6ms, esee→9c74, fbfk→rhyh, pabt→grnt, p45q→e8m4); then the second proposal, a successor of `Find what a proposal changes` superseding `F-20261027-v2mt` (section repointing, the half of a split a citation meant, an unclear repoint shown first, code and skills: a question first on whether `Find what a proposal changes` reaches outside the records). Open: retire `Clarify a record`; a shared subfunction for proposing (new title); the reply names no superseded record.
- The sweep feature superseded (record keeper, 2026-12-04): `drafts/uc-find-repoints/` (`BR-20261204-8qcq`, `Find what a proposal changes` with 7a, 8 edge-only successors) proposed at 2026-12-04T23:05:34.012625321Z, accepted at 23:05:34.283782757Z; `check citations` stays 8; dry runs replay uc-find-repoints after uc-supersede-retire. The decision of rework.org (5fc444f, revised 462f1c8) is now carried in full. Next: repoint the plan (bmvj→zh3z, w6ms→y8p5, xg7w→ky5x, hwtm→14yg, 9c74→j6j5, az8b→zs2h, q7kk→p009, rhyh→jz3w, grnt→j8yx). Open: no reply record for showing an unclear citation (7a1); `UL-20261015-hw61: Sweep` and `ADR-20261015-engp` for the Record realization draft; a Record realization use case succeeding `Realize a change to the system` (realization left coherently outdated until then).
- `ADR-20261203-y5p4 §Consequences` says "have edges only to" (record keeper, 2026-12-04): `drafts/adr-proposal-edges/` (successor ADR-20261204-15qf and 28 edge-only successors) proposed at 2026-12-04T23:17:58.882226781Z, accepted at 23:17:59.202020323Z; `check citations` stays 8; dry runs replay adr-proposal-edges after uc-find-repoints. Next: repoint the plan to the 29 successors. Open, to frame: an edge points at one version, so one sentence near the root superseded 29 records; whether an edge should point at a record's lineage instead.
- Edges are moved, not read through a lineage (record keeper, 2026-12-05, rework.org line 60): "Lineage" (`drafts/ul-lineage/`, fd0d066) withdrawn; `drafts/edge-lineage/` (bb407b0) to be redrafted under the 2026-12-05 decisions: an edge moves in place to the successor, the moving version records its old target and rewrites the text link, a split gives each citing record a successor in the splitting proposal, edges of open proposals do not move.
- A term with no bounded context is refused (rework.org, 2026-12-02): a write rule switched on by the migration, once every standing term is linked. A new project's store starts with the bounded context Core domain, terms going into it by default. The agent asks, for each term it drafts, whether it is new and whether it goes into Core domain or a new bounded context, and reminds the record keeper to rename Core domain while it keeps that name (rework.org, plan question 2): a successor of `UC-20261202-n4ej: Draft a record in its category's form` §2a3, and the skills.

- recs-db's printed output needs a UI record (knowledge base, `published-cli-output-guidance-*`): refusals go to stdout, exit 1 has several meanings, diagnostics lack a `recs-db:` prefix, `--json` failures are plain text, empty results are uneven, and a refusal names no next step.

- Service org reader (`service/lib/recs_service/org.ex`, knowledge base `one-org-text-carries-a-ui-records-*`): a column-0 "2. …" inside a src block is read as requirement 2, and a `:Status:` property key crashes it with a MatchError. Fix test-first.

- A record's files (rework.org, 2026-12-03): the service keeps raster images in a directory beside the store, named by content hash; recs-db sends a file with its proposal. Needs its IO record (how a proposal file and a record name a file) and a service card; backup and clone copy the directory as a step of their own, including the plan's Task 40 backup.

- Next after the I/O change: the data description of a proposal, its JSON's I/O record, and the data description text form drawn from it (rework.org, 2026-12-03).

- Right after the TRF-214 epic is merged (record keeper, 2026-12-17): enable a read-only follower, so that committing and pushing the records' updates no longer needs the database taken down. Found, not tried: `relate serve --read-only=live` opens an existing store without the writer lease and follows the writer's commits; `relate clone SOURCE DEST` copies a store without writing the source, and does not follow. Open: what the follower is to serve; what git is to hold, as a follower of `records/store` reads the same files the writer changes; whether AGENTS.md's rule (committed only with the service stopped) goes. No standing record holds it: `ADR-175` gives one writing `relate serve` behind the service. Starts with recs-brainstorming.

## Held back
- `Every change to a record supersedes it` (in the change 2 drafts) abolishes
  clarification and retires three records. Take it as a change of its own,
  after changes 1–3.

## Open, for the record keeper to pick
- Projection feature: outlined in `drafts/change-1-records-in-relate.md`. No edge links a UL term to its bounded context in the store.
- Whether "a record is never edited" and "an identifier is never reused" are business rules, not ADRs.
- References inside a record's text, now that records have no file
  (`ADR-20261026-y9zt: A record refers to another record by an org link to its file`).
- What markup a record's text takes in the store.
- How a commit names the point of the records.
- Whether naming the point covers skill text in git.
- `rework.org` line on renaming `UL-20261015-jvrn: Term` "a clarification of
  its title" against "No clarify".
- "Point of the records" as a UL term.
- Service and recs-db: the UL projection in two tiers (bounded contexts, then one context's terms), once its feature is written. Open: how a UL term belongs to its bounded context in the graph.
- `docs/vision.org` lines 5-7, "read through a projection named after it".
- From the load: extension sub-steps as keys; CALLS against CITES; parts not
  loaded (triggers, guarantees, interests, examples).
- The Cypher read endpoint applying "Accepted, as of P"; citation edges
  checked against text; code as a second realization modality.

## Later
- Service: hold a pending retirement in a proposal. Retiring goes through a
  proposal, reviewed and agreed like any other (record keeper, 2026-11-28);
  today `retire` moves the record to Retired at once. Needed before `Retire an
  accepted record` can end at the proposal (Change the standing records `.md`, Open).
- Service and recs-db: `recs-db show` of a superseded record does not name its
  successor (seen on `UL-20261015-4pyj` in the Add a standing record dry run);
  only `lineage` of the successor gives the link.
- Setup use case: set up a project's recs files, with the step where the
  record keeper chooses where the records database is kept (record keeper,
  2026-11-28: the recommendation to keep it apart from the repository is not an
  ADR; `ADR-20261128-81jq` is dropped). Reason held from `81jq`: a store inside
  the repository is copied into every checkout and worktree, and git cannot
  merge two copies; a byte copy of a `.rl` file taken while the writer commits
  failed to open 36 of 40 (knowledge base,
  `docs/knowledge-base/a-copy-of-a-relate-store-is-whole-when-the-writer-takes-it-or-the-store-is-a-directory.org`).
  Also: a UI record for what is presented at that step, and a business rule for
  the service's default store location. None drafted.
- Done (2026-11-28): `ADR-20261128-6w7y` in the Create draft is redrafted
  against the published examples, and its Context and Consequences cite
  `ADR-20261128-dwfj` (change 1, accepted).
- Placement tests and forms, kind by kind, each a write rule.
- Reshape use case by use case.
- The conversation about `UI-20261128-5qtt: The reply that shows a proposal`, now that review shows the proposal from a file (rework.org, 2026-12-01).
- Undo the term-lineage rule (rework.org 2026-12-02): `check citations` reports a USES edge to a superseded UL record as stale again (reverses b4211e6). Then every standing record that uses a superseded term (e.g. `wsw6` Falsified sentence, `4pyj` Record change) needs a successor. The supersede-and-retire draft (`BR-20261201-agt1` example 3, `aq10`) leans on the old rule and is redrafted with its Q1.
- Skills and AGENTS.md, then evals.
  - The vision template (rework.org, "The vision, 2026-11-29") goes into the skills as reference advice, with its sources' examples; recs-kickstart drafts a vision to it.
  - Find a home for the domain and bounded contexts, or drop them, in the AGENTS.md rewrite.
  - Stale citations after Change the standing records: two ADRs cite superseded `nz3v` (with the change 1–2 successors); three UWs cite superseded `8c8f` (with the UW reshape).
- Lean compile, embeddings, binaries.
- Parked: `rework-material/parked/` (relate serve outlives a killed service).
- Edges move, not lineage (record keeper, 2026-12-05): `drafts/edge-move/` (28 records: ADR rpn5, s1v8, 70qm, fpbt, w0s5; UL Edge 6e7v; Send a proposal yjez; Find wa17, Validate 4thk, Agree h9yd, Create 1hf3, Supersede f51k, Retire dtxd, Revise 75td; the proposal's DD/IO forms; the two replies) proposed at 2026-12-05T22:11:10.013638978Z, accepted at 22:11:12.719318239Z. `check citations` goes 8 → 44: the 37 lines are the edges in `drafts/edge-move/moves.json`, which stay unmoved until the service moves edges. Next: implement the move of an edge in the service (recs-brainstorming → recs-writing-plans → subagent-driven), then apply moves.json once; dry runs replay edge-move after adr-proposal-edges.
- Plan gap found while building (2026-12-05, branch proposal-node): `Reads.projection` sorts records `ORDER BY id` as strings, so numbered identifiers misorder (`F-10` before `F-2`); the plan sorts proposals numerically but not records. Add a task after Task 17 (numbered identifiers only) that sorts every record list by kind and number. Also from reviews: an empty revision parses (Task 5), and a handle with a trailing newline passes the handle check (Task 5).
- The service and recs-db faults (2026-12-16, plans under `docs/trf/`): send and agree the epic 3 picks draft (`drafts/epic-3-picks/`, supersedes UC-221) only after epics 1 and 2 are finished and merged into congruence (record keeper). With it, plan the service faults it lists, and the F/UW/MSG fault: the service's category list (`Change.@kinds`, web.ex projections) still holds F, UW and MSG, for projections and for proposals. After that, the standing I/O sections proposal (`drafts/standing-io-sections/`, superseding IO-180 and IO-178), then commit the records store when no agent is using the service.
- With the epic 3 picks after the merge: the IO-180 corners draft (`drafts/io-180-corners/`: IO-180 and UI-113 successors; every refusal for a key breaking several rules). Sent together or in order, `?uc-221` (epic 3 picks) cites the UI-113 successor and the corners draft drops its move of UC-221 §1a1.
