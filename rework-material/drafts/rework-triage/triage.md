# The open boxes of rework.org, by state

One row for each box marked `[ ]` or `[-]` in rework.org at 409c3646, under its line number there.
"Run" says that the command was run; otherwise the row rests on what was read.

DONE 79, OVERTAKEN 19, DECISION 25, WORK 46, LATER 40, UNCLEAR 3; 212 in all.

| Line | Box | Class | What shows it, or what is left | Size; where |
|---|---|---|---|---|
| 26 | EARS is retired, along with feature records. =ADR-20261015-p3cx= (EARS) goes. | DONE | No feature record stands: recs-db refuses `projection F`; the last ones were retired (TRF-118, TRF-120). |  |
| 27 | User workflow becomes use case, prefix =UC=. The spoke prefixes are BR, DD, IO, | DONE | No user workflow record stands; 24 use cases do. |  |
| 42 | This project's own 14 feature records dissolve too, as dogfooding. Done: | DONE | The same: the 14 feature records are retired (TRF-118, TRF-120), and use cases and business rules hold what they said. |  |
| 46 | Gherkin is constrained to ubiquitous-language verbs. | WORK | The rule that an example's verbs come from the ubiquitous language is in no record: neither `IO-169: The text of a business rule` nor `UC-156: Draft a record in its category's form` asks it. | small; records |
| 47 | =F-20261114-st19: The agent writes an example= and the knowledge base entry | WORK | The feature is retired, and `IO-169: The text of a business rule` and `SG-18: Question card` give the example's form. Left: `docs/knowledge-base/ears-over-gherkin.org`, last changed 2026-10-14, still argues for feature records; `wynne-example-mapping.org` stands beside it. | small; docs |
| 52 | The placement tests (=UL-20261015-es61=) are redone. | DECISION | Which questions settle a record's category. `UL-83: Placement tests` still gives the first two; step 1 of `recs-writing-records` asks those two; a longer draft is in `rework-material/cockburn-spokes/triage.md`. | medium; records, skills |
| 72 | The record keeper's user goals on a record are (record keeper, 2026-11-28): | WORK | The use cases stand (`UC-188: Change the standing records`, `UC-192: Review a proposal`, `UC-193: Create a proposal`, `UC-199: Revise a proposal`). Left of the item: image files beside the store, which no record provides for. | small; records |
| 100 | Git holds no records. The graph keeps its own history: records are immutable | DONE | `ADR-201: Keep the version the reification last followed in a file of its own per reification modality` and the store's own history; git holds a copy alone (`records/store`). |  |
| 104 | Where a project keeps its records database is not an architectural decision | DONE | `BR-250: The records store is kept outside the repository by default`, `BR-251: A committed file names the records store's folder, once`; the start is `UC-265: Start the records service`. |  |
| 105 | A projection is a read the service answers (record keeper, 2026-11-28: (a) over | DONE | `UI-112: The reply that lists a projection's records`; the repository holds no projection file. |  |
| 106 | The ubiquitous language projection is read in two tiers (record keeper, | WORK | `projection UL` and `UI-112: The reply that lists a projection's records` list every term in one list; nothing reads the ubiquitous language in two tiers. | medium; records, code |
| 115 | Every read goes through the service too (2026-11-26; narrowed 2026-11-28: the | WORK | recs-db reads through the service. Left: a read of the records as of a version for a query of one's own ("Accepted, as of P"); `read CYPHER` alone is there. | small; code |
| 129 | The point of the records is a timestamp from Relate's own clock | DONE | `ADR-201: Keep the version the reification last followed in a file of its own per reification modality`, `IO-171: A version file`, `docs/reification-skills.version`. |  |
| 134 | The Lean is a property of the record in the graph, and only there: the record | WORK | Part of the Lean piece: no Lean is run anywhere in service/ or recs_db/. | large; records, code |
| 135 | The compile is a write rule of the service (record keeper, 2026-11-29, settling | WORK | Part of the Lean piece: none of the 25 write rules in service/priv/rules compiles Lean. | large; records, code |
| 139 | Lean 4 is the skills' default for data descriptions, in every project; | WORK | Part of the Lean piece: the form asks for Lean (`IO-165: The text of a data description`), nothing compiles it; `UC-156 §2b: Draft a record in its category's form` rests on it. | large; records, code |
| 142 | recs-db ships with the skills, as part of the recs files, and the skills may | OVERTAKEN | `ADR-207: Ship the binaries as files of a release on GitHub`, `UC-252: Download the binaries of recs-db and the service`: the binaries ship apart from the skills, as files of a release. The skills name recs-db's commands. |  |
| 145 | The command set is a starting point: read (=show=, =search=, =uses=, =cites=, | WORK | Every read and write command is there but `check compile`: part of the Lean piece. | large; code |
| 146 | The queries must enable two kinds of work: Unverified. | UNCLEAR | Whether two hops of edges suffice to find root conditions and second-order effects: the box itself says "Unverified", and I found no test of it. See 823. |  |
| 190 | Improve the status terms, after the bracketing pass. UL-36 Accepted (Proposal | OVERTAKEN | Settled by TRF-138 and TRF-172: `UL-131: Accepted` and `UL-132: Accepted`, one in each bounded context. |  |
| 200 | Improvement, later: an interest's stakeholder name counting as citing a term, | LATER | Record keeper, 2026-12-07 ("improvement, later"). |  |
| 201 | Improvement, later: a term in the proposal context for a proposal not yet sent | LATER | Record keeper, 2026-12-07 ("improvement, later"). |  |
| 210 | Improvement, later: vector embeddings to help the agent judge whether words say | LATER | Record keeper, 2026-12-07; see 263. |  |
| 216 | recs composes a data description's import lines from its imports edges: the | WORK | Part of the Lean piece: imports edges stand, no import lines are written from them. | large; code |
| 229 | No fixed rule places a word like "due" (2026-11-26). It is situation dependent, | WORK | `UC-156 §2a, §2c: Draft a record in its category's form` ask on a missing term and on a like-spelled one; no text has the agent weigh an everyday word such as "due" that might be a term. | small; records, skills |
| 230 | =UL-20261015-jvrn: Term= is renamed — a clarification of its title, through | WORK | Untouched: `UL-15: Term` still stands under the old title, and 47 records use it. Every use has to be read. | medium; records, skills |
| 234 | "Cataloged text" goes. The rule reads: NO FAILING TEST ABOUT THE USER INTERFACE | DONE | `BR-237: No failing test of what the system shows without the UI record it asserts`; "cataloged" is in no skill. |  |
| 237 | Kickstart drafts use case by use case: it starts from the use case at the heart | DONE | `UC-269 §10: Start a system's records from its reification` and step 8 of `skills/recs-kickstart/SKILL.md`. |  |
| 238 | The entry-point analyzer owns timing evidence (2026-11-26): it reports each | DONE | `skills/recs-kickstart/entry-point-analyzer-prompt.md` has each "when" split in three. |  |
| 241 | The order of the first attempts: (1) move every eval fixture to a seeded Relate | LATER | The evals are set aside by the record keeper; their cases still have the old shape. |  |
| 244 | Every record reaches the vision through at least one stakeholder interest | WORK | Begun: `BR-245: A use case leads to each record a proposal adds or would cut off` and its write rule have a use case lead to each record a proposal adds. Not built: following a use case on to an interest and the vision, and over all standing records. | medium; records, code |
| 262 | The Lean compile is one of the service's write rules (2026-11-26): it runs on | WORK | Part of the Lean piece: the write rule is not there. | large; code |
| 263 | Embeddings (record keeper, 2026-11-27): the Python recs-db's choices | WORK | Nothing built: no vector or embedding in service/lib or recs_db/lib, though a model was chosen. | large; records, code |
| 269 | =AGENTS.md= holds only the guidance every reply needs and project facts | DONE | Procedures moved to the skills and forms to the records; AGENTS.md is 234 lines, over the 200 the knowledge base advises. |  |
| 270 | Two things ship, both built from this repository in Elixir (2026-11-26): the | DONE | `ADR-208: Build each binary with mix release, started by a program of our own`, 6bd9eb8, 8582d4e7, for x86-64 Linux. Other platforms put off (foreman, 2026-12-25). |  |
| 271 | The service fetches Lean 4, and the =relate serve= binary where it runs it (see | WORK | Lean half: part of the Lean piece. Relate half overtaken by `ADR-209: Carry Relate inside the service's binary`. | large; code |
| 273 | One centralized service for one system, regardless of the number of users | DONE | `BR-269: A system has one service, whoever works on it`; 57782250, 1dcbb545, 2d1fdb09. |  |
| 298 | Before the tag: CHANGELOG.md's unreleased part, which each package publishes as | WORK | Drafted on branch release-1.0.0-beta.2 (90529ed0, 0793ae78), not merged; held by the record keeper (line 299). Two texts that go out with the tag are still to be settled: whether packaging/release.md and the packages' README say what the recs files are, and that the skills need two programs and which machines those run on. | small; docs |
| 314 | A team shares one service (2026-11-27): each person's recs-db finds the service | WORK | The shared service is there (`BR-258: Every system's service is at one usual place by default`, `BR-259: A committed file names another place for a system's service`). Left: the one pinned Lean, part of the Lean piece. | large; code |
| 315 | Whether the service runs =relate serve= is a setting of its own, apart from the | OVERTAKEN | Ruling of 2026-12-22 (line 991), TRF-222 and TRF-223: `ADR-206: Run relate serve as the one writer of the records store`, `ADR-209: Carry Relate inside the service's binary`. |  |
| 316 | Where the service does not run =relate serve=, it asks the Relate it reaches | OVERTAKEN | As 315: the service always runs `relate serve` itself. |  |
| 334 | The use case changes first and the UI follows: that is the correct order, so a | WORK | No command reports a step a person sees that no UI record presents. | medium; records, code |
| 335 | A repoint that changes only a key, the cited text identical in the successor, | OVERTAKEN | `ADR-195: Move an edge to a superseded record's successor, in place`: edges move in place, and `UI-99: The reply that shows a proposal` gives moved edges apart from invalidated sentences. |  |
| 343 | In the recs files, where the use case's steps already say what the agent says, | DONE | `SG-18: Question card`. |  |
| 344 | Two AGENTS.md (record keeper, 2026-11-27). This repository's AGENTS.md tells | DONE | `skills/recs-kickstart/agents-seed.md` beside this repository's AGENTS.md. Its evals wait with the rest. |  |
| 346 | In an adopting project's AGENTS.md the shipped text sits in a marked section, | DONE | `IO-196: The recs files' text in a system's AGENTS.md`, TRF-243, and the seed's two lines. Bringing them up to date later: put off, 2026-12-26. |  |
| 352 | A vision is written to a template of three parts, after Pichler's Product | DONE | Kickstart's step 4 has the three parts. |  |
| 374 | Kickstart (UC-196 Start a system's records from its reification, | DONE | 2d1fdb09; only the walk-through is left, box 1219. |  |
| 396 | The kickstart seed still speaks of sweeps (L158, 300, 502–504, 516): check each | DONE | No "sweep" in skills/ or AGENTS.md. |  |
| 446 | The records service refuses a cite written with words in a proposed record's | DONE | `BR-244: A proposed record's text cites a record with no words of its own` and its rule file. |  |
| 447 | The service gives I/O records no sections (IO-171 has none), although IO-143 | WORK | The service gives sections to an I/O record that has them; 18 older ones do not. Same work as 900. | medium; records |
| 448 | The service's check of BR-222 does not follow a term's belongs-to edge to its | DONE | The rule file of `BR-245: A use case leads to each record a proposal adds or would cut off` counts belongs-to edges among those that would be cut off. Read, not run. |  |
| 450 | No record says whether a changed record means the plan for the whole change is | DONE | `IO-188: The files of a change's plans and inferences`: each version has a folder with its own plan for the whole change; `UC-240: Reify a change in the system's reification modalities`. |  |
| 453 | A version given with a UTC offset (+01:00) comes back in that spelling, not | DONE | Run: `since 2026-12-16T18:38:50+01:00` comes back in Z form. |  |
| 454 | A version recs-db cannot read as a time (--as-of nonsense, since nonsense): the | DONE | Run: `since nonsense` is refused as wrongly called, exit 2 (`UI-126: The reply recs-db gives when it is called wrongly`). |  |
| 455 | recs-db projection's empty reply in code ("No standing KIND records.") differs | DONE | `UI-112: The reply that lists a projection's records`; run with `projection PERF`. |  |
| 456 | Code comments in service/ and recs_db/ cite records that no longer stand | DONE | c340d93a; every record cited in a comment line of service/lib, service/priv and recs_db/lib stands. |  |
| 467 | How the graph tells decisions about one kind of reification (agentic: skills, | DECISION | How records about skills are told from records about code: the same question as the bounded contexts for reification. | with 1159 |
| 468 | Where the skills and AGENTS.md meet the records: a mapping kept apart from the | DONE | `ADR-179: Keep the skills' and AGENTS.md's citations in a reification map`, `IO-170: A reification map`, `docs/reification-skills-map.csv`. |  |
| 469 | Code: comments as citations may be the wrong vehicle too, and a mapping may be | DECISION | Whether citations of records stay in code comments or move to a map, as the skills have ("maybe", record keeper). `ADR-182: A comment in code or a test is a citation and nothing else` stands until then. | medium; records, code |
| 474 | Where "a changed record means a new plan" stands as a record: ADR-88 speaks | DONE | `ADR-194: A plan keeps the citations it was written with` and `IO-188: The files of a change's plans and inferences`: a new version gets new plans, old ones stay as written. |  |
| 475 | Planning for reification, to come (record keeper, 2026-12-08; more than the | DONE | `UC-240: Reify a change in the system's reification modalities`; `UL-148: Epic`, `UL-149: User story`, `UL-150: Task`; `BR-234: Work no end user sees comes before the work the end user sees that rests on it`, `BR-235: One epic, one user story and one task at a time, in order`, `BR-236: An epic or a user story is broken down only when work on it starts`. |  |
| 483 | The one-pass task: replace with a citation, or remove, every comment in | DONE | c340d93a for service/lib and recs_db/lib. The tests' rest is 1031. |  |
| 484 | How to write each kind of record becomes records, in Record management: | DONE | `IO-102: The title and text of a bounded context`, `IO-155: The text of a style guide record`, `IO-156: The text of a UI record`, `IO-161: The text of an architectural decision`, `IO-162: The text of a use case`, `IO-165: The text of a data description`, `IO-166: The text of a ubiquitous language record`, `IO-169: The text of a business rule`, `IO-181: The text of an I/O record`. The performance record's form waits for a first target, as ruled. |  |
| 511 | Each category's title form is its own decision (Parnas ruling), recorded with | DONE | Each of those form records gives its titles; the performance record's waits with its form. |  |
| 521 | May a bounded context's name be used uncited in other records? Outside the form. | DECISION | Whether a record may name a bounded context without citing it. | small; records |
| 524 | What a term's second sentence may hold: open; no example shows one yet. | DECISION | What a term's second sentence may say; `IO-166: The text of a ubiquitous language record` allows one and does not say. | small; records |
| 641 | No I/O record gives a revision, an agreement or an abandonment as recs-db sends | DONE | `IO-191: A revision as sent to the service`, `IO-192: An agreement or an abandonment as sent to the service`. |  |
| 642 | Reification: recs-db exits with status 2 when it refuses a file's form | DONE | Run: a file out of its form ends with exit 1, as `IO-182 §1: Exit statuses and streams of recs-db` gives. |  |
| 647 | Reification: a move rewrites a cites edge written with words too, or the | DONE | `BR-244: A proposed record's text cites a record with no words of its own`, `BR-265: An identifier takes the place of a handle only inside an edge`; edge_moves.ex rewrites both spellings. |  |
| 657 | Reification (found 2026-12-11): check form passes a proposal file with no | DONE | Run: `check form` refuses such a file, "?x carries an identifier already". |  |
| 660 | Reification: the reaching rule as a service write rule (a .cypher beside the | DONE | The rule file of `BR-245: A use case leads to each record a proposal adds or would cut off`. The vision half is 244. |  |
| 662 | ADR-135 and ADR-177 are reached by no use case: for a use case of the recs | DECISION | Which use case governs how the recs files' own skills are made. No use case leads to `ADR-177: Keep the evals' questions in a repository of their own`; `ADR-135: Write the skill text once, in words no harness owns` is by now led to through `ADR-207: Ship the binaries as files of a release on GitHub`. | medium; records |
| 663 | ADR-193 Migrate the records once, in place: retire once old identifiers outside | WORK | `ADR-193: Migrate the records once, in place` stands, `UI-119: The reply that shows a record` cites it, and dated identifiers are still in evals/, workflows/, docs/ and tests. | medium; records, code, evals |
| 664 | Reification: a move rewrites the edge but not the identifier in the record's | DONE | `ADR-195: Move an edge to a superseded record's successor, in place`; edge_moves.ex rewrites the text, sections and fields with the edge. |  |
| 676 | A summary use case above Bring the reification up to the standing records and | LATER | Record keeper ("not now"). |  |
| 677 | A record found when bringing the reification up to date that bears on a | DECISION | What the agent does with a changed record that bears on a part of the system AGENTS.md names no modality for; `UC-219: Bring the reification up to the standing records` and `UC-159: Read the system's reification modalities` have no such extension. | small; records, skills |
| 688 | ADR-188 (ADR-168's successor) has one uses edge, to UL-105 Edge, held from no | OVERTAKEN | The record is superseded; its successor `ADR-193: Migrate the records once, in place` uses many terms, each cited. |  |
| 700 | Owed by the ruling of 2026-12-10 (1): the ten form records take their | WORK | The form records have no attachments, and no record uses `UL-114: Attachment`. | medium; records |
| 701 | What Add a fact to the knowledge base does when a run establishes nothing, or | DECISION | What the agent does when a run establishes nothing or no source says the fact; `UC-151: Add a fact to the knowledge base` has no extensions. | small; records |
| 703 | AGENTS.md's "read it before explaining a mechanism": no use case step explains | LATER | Record keeper ("for now"). |  |
| 706 | ADR-168 names UL-31 Recs files among the terms the migration placed; UL-31 was | LATER | Goes when `ADR-193: Migrate the records once, in place` is retired (663). |  |
| 707 | Reification: AGENTS.md says "project" at 8 lines, and the skills at 140 lines | WORK | Done in AGENTS.md and the skills. "Project" is still in README.md, CONTRIBUTING.md and packaging/build.mjs. | small; docs |
| 708 | Reification: check form does not check a record's title against its category's | OVERTAKEN | Run: such a title still passes. The form records give a title as an instruction to the writer, outside the grammar recs-db checks, so no record asks for the check. |  |
| 717 | Reification, found 2026-12-10: the service once failed to start after a stop | DONE | relate_process.ex waits for `relate serve` to listen, and says so where it does not. |  |
| 722 | Reification: skills/recs-writing-records/SKILL.md step 7 still describes the | DONE | The step no longer says it. |  |
| 726 | Reification: check form does not check an I/O record's text against IO-100 (a | DONE | recs_db/lib/recs_db/record_text.ex, form("IO"). |  |
| 729 | Reification: the service reads no I/O or UI record's sections yet (`--json | WORK | Done for I/O records; no UI record has sections in the store. One work with 746, 844, 883. | medium; records, code |
| 734 | The reviewer agent: it came with the superpowers fork; it may need to be no | DONE | The reviewer is `recs-reviewing-code`. |  |
| 736 | After the items above: the situations no use case covers (a bug found outside a | DECISION | Which use case holds a bug found outside any plan, and one for pushing after the merge; the merge itself is `UC-240 §9: Reify a change in the system's reification modalities`. | medium; records |
| 746 | Open from TRF-139: IO-84 gives a UI record no sections, so UI-49's keyed lines | WORK | Sections for UI records. `IO-156: The text of a UI record` now says each condition is one; the store holds none, and some records need rewriting. | medium; records, code |
| 748 | Open from TRF-139: UI-51 has no "Back to …" line; giving it one is a new | DECISION | Whether the reply that says a proposal is already accepted or abandoned (`UI-91: The reply that says a proposal is already accepted or abandoned`) also says where the work goes on, by a "Back to …" line as other replies have. | small; records |
| 760 | Owed in the reification (found 2026-12-09, drafting the I/O record of recs-db's | DONE | The texts now follow `UI-117: The reply that lists the records a record supersedes and its successors` and those beside it. |  |
| 761 | Follow-on: the empty-listing words of search, cited-by, uses and cites have no | DONE | `UI-117: The reply that lists the records a record supersedes and its successors`, `UI-118: The reply that lists the records a search finds`, `UI-147: The reply that lists a record's edges`, `UI-148: The reply that lists the records with an edge to a record`, `UI-149: The reply that lists each edge to a record that no longer stands`. |  |
| 772 | IO-80's sentence that the service keeps the source with the proposal, a handle | WORK | `IO-167: A proposal as sent to the service` still carries "keeps source with the proposal"; its own rule is not written. Keeper said it becomes one. | small; records |
| 773 | Found 2026-12-09: check form did not refuse a record of a proposal citing a | DONE | `check form` is the service's dry run, under every write rule (`BR-220: A proposal's records rest only on standing ones and one another`). |  |
| 774 | Found 2026-12-09: check form does not check that a proposal holds every move of | OVERTAKEN | `BR-225 §2: A proposal moves each standing record's edge to what it supersedes` has a missing move refused at agreement; `UI-87: The reply that says a proposal lacks a successor or a move` and `UC-187 §2b: Validate a proposal against the standing records` have the agent name it before. |  |
| 793 | For the subfunction proposal: UC-122 §1b starts from the record keeper naming | OVERTAKEN | TRF-181 removed the extension. |  |
| 804 | Added 2026-12-10 to the item on the record keeper being told twice: UC-125 §5a | OVERTAKEN | `UC-268 §5a: Agree to a proposal`: named once, then back to 4. |  |
| 812 | Readability (an extension nested about four levels deep) as a second reason for | LATER | Readability alone; no harm. |  |
| 818 | Found 2026-12-10: search on a word stem ("invalidat") prints nothing, not even | DONE | Run: `search invalidat` answers "No standing record holds invalidat." as `UI-118: The reply that lists the records a search finds` has it. |  |
| 819 | Owed in the reification: recs-db prints a write rule's refusal in its own words | WORK | recs-db's own opening of a refusal, "The service refused the change:" (cli.ex:727), is in no UI record. One work with 931, 933, 1130, 1131. | small; records |
| 822 | Why the foreman read IO-98, ADR-131 and recs-db's output as contradicting SG-2, | DONE | It explains a past mistake; the remedies are 823, 826 to 829. |  |
| 823 | Remedy (reification): a recs-db command that walks from a record up to the | WORK | A command that goes up from a record to the use cases that lead to it. Its name needs the record keeper's agreement. | medium; records, code |
| 826 | Remedy (reification): the skills and AGENTS.md say a sentence is falsified or | DONE | `recs-writing-records` step 7 has the agent ask where a sentence applies. Its eval waits. |  |
| 827 | Remedy (records, later): a context edge for SG, IO and ADR records (BR-66, | LATER | Record keeper ("later"). |  |
| 828 | Remedy (reification): search groups its results by category. | DECISION | Whether search groups what it finds by category; `UI-118: The reply that lists the records a search finds` gives best match first. | small; records, code |
| 829 | Check whether part of the record for recs-db's output belongs with IO-85, since | OVERTAKEN | `IO-179: recs-db's answer under --json`, `IO-182: Exit statuses and streams of recs-db`. |  |
| 844 | The projection UI record has no keyed sections until UI records have sections | WORK | With 746. | medium; records, code |
| 883 | UI-49 keys its lines 1 to 5 and the store holds no sections for it; with the | WORK | With 746. | medium; records, code |
| 900 | Send the standing I/O sections proposal, after epic 2 and TRF-211 and TRF-212; | WORK | 18 standing I/O records hold no sections: IO-102, 107, 126, 155 to 158, 160 to 162, 164 to 167, 169 to 171, 179. The draft in rework-material/drafts/standing-io-sections is out of date. | medium; records |
| 903 | The version the plans of =docs/trf/2026-12-16T18:38:50.563083679Z/= bring the | DONE | Line 904 says so, and the plans' folder is as it says. |  |
| 914 | Open from it: IO-164's grammar line stands outside a block, so its successor | DECISION | Mostly done. Left: whether a record's text may link to a heading of the knowledge base (`UL-129: Citation` allows citing one, recs-db refuses the link). | small; records |
| 918 | Open from it: an entry line out of the grammar after an entry is refused | DONE | TRF-214. |  |
| 921 | Open from epic 3: the words of the reply to a call made wrongly, to a service | DONE | TRF-214. |  |
| 924 | Also open from epic 2: "entry key" or "entry-key"; a block in or as the | DONE | `IO-181: The text of an I/O record`. |  |
| 926 | For the record keeper: IO-181's grammar was put in a #+begin_example block by | OVERTAKEN | Accepted with TRF-214. |  |
| 929 | Open from the TRF-214 plans and checks: whether a proposed Requirement section | DONE | Rulings at lines 1132 and 1136; `DD-63: Identifier`, `IO-167: A proposal as sent to the service`. |  |
| 931 | Open from it: inferences 11-17 not yet seen by the record keeper; a tab beside | WORK | Inferences 11 to 17 were never shown to the record keeper; the words of a few replies stand in no record. With 819. | small; records |
| 933 | Open from it: inferences 18-20 not yet seen; no standing UI record gives "The | WORK | Inferences 18 to 20, the same. With 819. | small; records |
| 936 | Open from it: recs-db writes its answer into another file when standard output | WORK | What recs-db says after a proposal is agreed to or abandoned and its file cannot be written; with 819. | small; records |
| 938 | Open from it: where standard output is closed and its number goes to a file | LATER | A rare fault: standard output closed. |  |
| 951 | Fault: the service's test suite leaves an empty recs-test-* folder in /tmp for | DONE | 55581bf3; no recs-test-* folder is in /tmp today. |  |
| 976 | Open from TRF-219: this system needs its docs/records-store.name written once | DONE | `docs/records-store.name`. |  |
| 980 | Three are the checks' own: epic check 5 reads a record's "since", the time of | OVERTAKEN | Checks files stay as written (line 1122). |  |
| 981 | Epic check 34 (ADR-182): 19 check messages name a record, and about 29 checks | LATER | Left to the comment pass over the tests, put off by the record keeper on 2026-12-25 (1031). |  |
| 982 | Story 5's check 8: reads.ex latest/1 cites ADR-205 §Decision, though it only | WORK | reads.ex:333-335 still cites it. One citation to judge. | small; code |
| 983 | For the record keeper: whether the service refuses a revision that changes | DECISION | Whether a revision that changes nothing is refused, and what a row Relate sends is called. | small; records |
| 984 | For the switch: where a store's latest change is a revision of a title, a | OVERTAKEN | The switch is made; `BR-270: A start reads the copy only where the records store is missing`. |  |
| 985 | Found outside it, not built: a weak test of cited-by --all as of a version | LATER | A weak test and a rare fault; no harm. |  |
| 998 | For the record keeper, holding up nothing: what the agent does where recs-db is | DONE | TRF-235: `UC-244: Find what a proposal changes`, `UC-245: Validate that a record still stands`, `UC-247: Abandon a proposal`, `UC-268: Agree to a proposal`. |  |
| 1000 | For the record keeper, holding up nothing: whether BR-247 reaches an agent that | DECISION | Whether `BR-247: Reification checks run on a records store of their own` also holds while the agent repeats a failing check to find its cause. The foreman's pick: it does. | small; records, skills |
| 1001 | For the record keeper, with the question on calls other than sending: the same | DONE | TRF-235, as 998. |  |
| 1002 | For the record keeper, holding up nothing: what the agent does where the | DONE | `UC-243 §1c: Send a proposal`. |  |
| 1003 | For the record keeper, holding up nothing: superseding and retiring (UC-176, | WORK | Ruled 2026-12-11 (line 626, TRF-188): superseding or retiring a record that no longer stands fails. Step 8 of `recs-writing-records` still sends the agent back to step 2. | small; skills |
| 1007 | For the record keeper, after this change: mix deps.get in service/ (2026-12-24) | LATER | Security, record keeper, 2026-12-26. |  |
| 1014 | Later: where relate serve comes up and never answers, the reason in the line is | DONE | 96029070, 04927550. |  |
| 1025 | Found by the checks, not looked into: a start refused by UC-239 §3c1 leaves | OVERTAKEN | `BR-270: A start reads the copy only where the records store is missing`. |  |
| 1026 | Found by the checks, not looked into: recs-db's output to a plain file opened | DONE | 75174ef2. |  |
| 1027 | Found by the checks: a relate clone goes on for about 0.25 s after a stopped | LATER | Foreman. |  |
| 1031 | Later: its tasks 4 and 5, 168 tests, of the files recs-db reads and of its | LATER | Record keeper, 2026-12-25. |  |
| 1033 | Later (record keeper, 2026-12-25): tasks 3 and 4 of its third user story. Task | LATER | Record keeper, 2026-12-25. |  |
| 1045 | Later: the one that fails is of citations older than the change: ten tests in | LATER | Marked later in the box; ten tests cite a rule whole where a section holds it. |  |
| 1046 | Open: no record says what becomes of an edge that names one section twice. | LATER | Left as it is, line 1222. |  |
| 1048 | Open: nor what becomes of a record one section of which holds one edge twice. | LATER | Left as it is, line 1222. |  |
| 1049 | Open: that removing, by a revision, a record that does not exist is refused, | DONE | `BR-264: A record change names only what the records store holds`. |  |
| 1050 | What the service answers to an agreement and to an abandonment: IO-159 covers a | DONE | `IO-190: The service's answer to a record change`. |  |
| 1051 | The objects a revision, an agreement and an abandonment are sent as, and the | DONE | `IO-191: A revision as sent to the service`, `IO-192: An agreement or an abandonment as sent to the service`. |  |
| 1052 | Whether a title or a retirement's reason of spaces alone is empty: the service | DONE | `DD-64 §v1: Proposal`, `DD-65 §v1: Retirement`. |  |
| 1053 | That a revision of a record that does not exist, and an agreement to a proposal | DONE | `BR-264: A record change names only what the records store holds`. |  |
| 1054 | That a handle outside double brackets is left as written. | DONE | `BR-265: An identifier takes the place of a handle only inside an edge`. |  |
| 1055 | The order in which show, cites and cited-by give one section's edges, and what | DONE | `UI-147: The reply that lists a record's edges`, `UI-149: The reply that lists each edge to a record that no longer stands`. |  |
| 1057 | A request sent while the service starts waits, up to 120 seconds, and may then | LATER | Left as it is, line 1222. |  |
| 1058 | --service written without http:// gets the reply that the service cannot be | DONE | `UI-151 §6: The reply recs-db gives when the service cannot be reached or fails`; run. |  |
| 1059 | IO-157 has a file use a dated identifier, and DD-63 has an identifier hold a | WORK | `IO-157: A handle or an identifier in a file` still allows the dated form that `DD-63: Identifier` does not. With 663. | small; records |
| 1060 | ADR-182 is carried out for service/ and recs_db/ alone (inference 149); | LATER | Evals, set aside by the record keeper. |  |
| 1061 | What becomes of work in hand when the relate serve under it is killed is on no | LATER | Rare; nobody has met it. |  |
| 1066 | No use case holds a place named, or changed, once a system's records are | LATER | Until someone needs it. |  |
| 1068 | Open: what becomes of a user story's checks where the records change while that | DECISION | What becomes of the checks written for a user story when the records change while it is worked on. | small; records, skills |
| 1076 | At the switch: ~/.local/share/recs/ holds store, store-tetris, | UNCLEAR | It concerns ~/.local/share, which I was told to leave alone beyond its listing: the old folders `store`, `store-tetris` and three more are still in ~/.local/share/recs. |  |
| 1077 | For epic 3: start_test.exs:342 cites BR-254 §5 with no name file in place; | WORK | Tests: `checkout!` is still written twice (config_test.exs:32, start_test.exs:458). | small; code |
| 1086 | For epic 3: in start_copy_test.exs the kill -TERM half of the test of a start | DONE | The tests of a start ended by a signal (start_copy_test.exs:150, 1326) check what is said on TERM, not only the end. The half about the knowledge base I did not settle. |  |
| 1094 | Found apart, from before the epic: where the locale is not UTF-8, a RECS_STORE | LATER | Rare; the start on a non-ASCII folder name goes with 1120. |  |
| 1096 | For the record keeper, with what a start its user ended says: a TERM the start | LATER | Record keeper's, with the rare faults of a start. |  |
| 1099 | For the record keeper, later: the copy's place is taken by a rename beside it, | LATER | Marked "later" in the box. |  |
| 1100 | For epic 3: RelateCase.free_port can give a port another process takes, and | DONE | 6ca6628b: an answer counts only from the process the test started, and the port is drawn from outside the range the system hands out. |  |
| 1101 | Found in its planning, for later: a first start with no copy, killed within | LATER | Rare: a kill within a millisecond of a first start; no record change lost. |  |
| 1108 | Found by its drafting: IO-185's first sentence is untrue of a start that is | WORK | First sentence of `IO-185: Exit status and stream of a start that fails`, and the line end in `IO-171: A version file`, at each record's next change. | small; records |
| 1109 | Found apart: a relate serve that hangs when the service is killed outlives it | LATER | Rare. Its second half is done: 57782250. |  |
| 1112 | For the task: the knowledge base entry drafted in the draft's README is added | DONE | The knowledge base has the entry. |  |
| 1113 | Before user stories 4 and 5 let the copy take a records store's place (found by | OVERTAKEN | Ruling at line 1116; 9265de4. |  |
| 1117 | For user story 5: RECS_STORE a link to a folder on another filesystem, where a | DONE | copy.ex follows a link to its folder (357-370) and puts its copy beside that folder (275), so the rename stays on one filesystem. Read, not run across two. |  |
| 1118 | Fault, from before it: four ends of the relate serve within 5 seconds pass the | DONE | `BR-263: A running service that cannot come back ends, and says why`; 7a3eb190. |  |
| 1119 | Found apart, not built: a service started with RECS_PORT=0 moves to another | LATER | The part on RECS_PORT is settled (1e137a4); the rest is rare or about tests. |  |
| 1120 | Put off (foreman, 2026-12-24; told to the record keeper) until the service is | WORK | Now due: it waited until the service runs as a binary, which it does (`ADR-208: Build each binary with mix release, started by a program of our own`). Under LC_ALL=C in a folder whose path is not ASCII, the service may start on an empty records store without a word. config.ex has no mend; the task is written in 03026d9. | small; code |
| 1121 | At the switch: the other project's service (port 4791) runs a copy of this | UNCLEAR | It concerns the service on port 4791, which I was told to leave. |  |
| 1124 | For the plan: the start writes a fresh checkout's two lock files before it | OVERTAKEN | `BR-270: A start reads the copy only where the records store is missing`. |  |
| 1127 | Open from it: a writable proposal file does not keep its mode (0600 comes out | DECISION | Whether recs-db keeps a proposal file's permissions and links when it writes the file back. | small; records |
| 1128 | Open from the checks: standard output open for reading only gives Elixir's | LATER | A rare fault, as 938. |  |
| 1130 | Open from it: no record gives the words of a refused read, which moment a date | WORK | The words of a refused read, and the ways to write a time. With 819. | small; records |
| 1131 | Open from stories 2 and 6: no standing record gives recs-db's listing of a | WORK | The replies the box names have no record. With 819. | small; records |
| 1149 | A service told to use a Relate database that is not a records store (nodes, and | LATER | Record keeper, 2026-12-23. |  |
| 1151 | The records should say that an epic is carried out by several subagents, not | LATER | Record keeper, 2026-12-22 ("eventually"): who carries out a task and who reviews it. |  |
| 1152 | More complex forks of record evolution (record keeper, 2026-12-12): bringing | LATER | Record keeper. |  |
| 1153 | Possible improvement: the record keeper's way of working is one decision to a | OVERTAKEN | The box says the system need not enforce it; nothing is owed. |  |
| 1158 | Spelling alike beyond letter-by-letter lowercasing ("Straße" and "STRASSE"; | LATER | Record keeper. |  |
| 1159 | Bounded contexts for reification: one for reification in general, and one for | DECISION | What the bounded contexts for reification are. `BC-9: Record reification` is the one there is; another was made and retired (TRF-202). | large; records |
| 1161 | A use case of the realization flow (the reification flow, once renamed) carries | DONE | `UC-240 §1: Reify a change in the system's reification modalities`. |  |
| 1162 | A flow that extracts a component reused across UI records into a style guide | DECISION | Whether there is a way of working that turns something repeated across UI records into a style guide record. | medium; records, skills |
| 1167 | Rename "realization" to "reification" (2026-11-26). Records done: TRF-124 | WORK | Done in AGENTS.md and the skills. "Realization" is still in README.md, workflows/skills-realization/ and evals/. | small; docs, evals |
| 1175 | Build the binaries of the service and recs-db, as ADR-170 §Context has them | DONE | 6bd9eb8, 8582d4e7. |  |
| 1188 | In recs-writing-records: with the copy after each accepted proposal. | DONE | `recs-writing-records`, "Once it is accepted, see to the copy"; 1dcbb545, 2d1fdb09. |  |
| 1189 | Later: recs-db ends in a stack trace where something other than the service | LATER | Marked "later" in the box. |  |
| 1190 | Left out: the service failing at step 2 of agreeing to a proposal (5e stands | LATER | A rare fault, left out when the use case was written. |  |
| 1193 | The skills' text that carries out the copy after each accepted proposal: a | DONE | As 1188. |  |
| 1201 | Open: what an agent does where a pull conflicts in records/store. | DECISION | What the agent does when a git pull conflicts in the committed copy of the records. The knowledge base says one side has to be taken whole. | small; records, skills |
| 1202 | Open: no record says what happens where records/store already holds a copy at | OVERTAKEN | TRF-257, `UC-269: Start a system's records from its reification`: kickstart is for a system with no records. |  |
| 1206 | Later: this repository's own AGENTS.md holds our text without the two lines; | LATER | This repository's own AGENTS.md; marked "later". |  |
| 1207 | Still for the record keeper on kickstart: how recs-db can tell that the service | DONE | `UC-269 §4b: Start a system's records from its reification`. |  |
| 1219 | Kickstart's user stories 4 (AGENTS.md's lines and the version files), 5 (a | WORK | User stories 4 and 5 are merged; 6, the walk-through, waits for a published release. | small; skills |
| 1220 | For the record keeper: whether the agent may put right a wrong recs-db call of | DECISION | Whether the agent may correct its own mistyped recs-db command and go on. Five use cases have it stop. | medium; records, skills |
| 1221 | For the record keeper, small: where an abandoned proposal is agreed to, BR-202 | DECISION | Which of two replies is given when someone agrees to an abandoned proposal: `BR-202 §3: A proposal is accepted or abandoned once` and `UC-268 §5b1: Agree to a proposal` differ. | small; records |
| 1222 | Later: a start tests' 60 s limit is passed on a loaded machine; two rarer ways | LATER | Foreman, told to the record keeper. |  |
| 1224 | Open from it: no use case holds a teammate who lacks recs-db while the service | LATER | Until someone needs it. |  |
| 1227 | Open: where two releases are used on one machine, no record says which one's | DECISION | Which release's Relate is kept where two releases of the recs files are used on one machine. | small; records |
| 1237 | README.md's download for a person with no agent: planned | WORK | README.md's download by hand; waits for the release. | small; docs |
| 1238 | For the record keeper, small: a package run started by hand after a tag with a | DECISION | Whether a package made by hand after a tag was moved takes the skills of the tag or of the release. | small; records |
| 1243 | Later, with it: the libraries with security advisories (looked into 2026-12-26; | LATER | Security, record keeper, 2026-12-26. |  |
| 1244 | Its last user story: a person with no agent downloads and validates the | WORK | With 1237. | small; docs |
| 1247 | Open: where the skills are updated, the older binaries stay on the machine, as | DECISION | Whether updating the skills also offers the newer programs. | small; records, skills |
| 1248 | Owed by the skills: UC-248 (the download offered) and UC-250 §1a, §8, §9 in | DONE | `references/the-binaries.md`; every record the map names stands. |  |
| 1249 | Small, for the record keeper: Ctrl-C in the last moments of a start of | DECISION | Whether a Ctrl-C that says nothing, and a service that outlives its terminal, are right. | small; records |
