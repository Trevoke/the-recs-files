# The shipped skills against the standing records

Analysis for the record keeper, 2026-12-11, on branch `congruence` at
c16c48e. Read-only: no record change was made. The records were read from the
records store through the service. `rework.org`'s "The skills we ship" sets the
goal: four steps, (1) make the records congruent and complete enough, (2) plan,
(3) carry out the plan, (4) review. Kickstart and the evals are left out.

Every class below is one of:
- (a) rests on a standing record, which is cited;
- (b) a decision no standing record holds: a candidate record;
- (c) stale: it speaks of the old categories or records kept as files, names a recs-db command that does not exist, says "project" where the term is "system", or carries superpowers-era process that the records contradict;
- (d) generic engineering practice that needs no record. Under `ADR-178 §Consequences: Code reification skills are a prototype adapted from superpowers`, "how it serves them stands in no record, and changes without a record change".

Counts are per item as listed here. Where an item is mostly (a) but carries a
stale word, it is counted (c). Line numbers are those of `skills/<skill>/SKILL.md` unless a
file is named.

## The records this map cites

Use cases:
- `UC-174: Reify a change to the system` (summary)
  - §1: the record keeper tells the agent what the system should do
  - §1a1: the agent reads the use case the record keeper refers to first, and frames the change from it
  - §2: the agent reads the records that bear on it, and reads the system's reification modalities
  - §3: the agent and the record keeper settle the change; the record keeper changes the standing records
  - §3a: every decision already stands, so it continues at 4
  - §4: the agent reifies the change
  - §4a1: the record keeper declines the reification; the two settle what differs; back to 3
- `UC-197: Reify a change in the system's reification modalities` (subfunction)
  - §1: the agent finds each place in the reification that cites a superseded or retired record, or says a superseded term
  - §2: the agent names each place found, as `UI-104: The reply that names each place citing a withdrawn record` gives
  - §3: the agent writes a plan that reifies the change and brings each place up to date, each step citing the records it reifies
  - §4: the agent carries out the plan, checking each step against the records it cites
  - §4a1: a check fails; the agent finds the cause before changing the reification
  - §4a1a1: finding the cause takes a run, so the agent adds the fact to the knowledge base
  - §4b1, §4b2: the plan turns up a decision no record holds; the agent asks; the record keeper changes the records; back to 1, keeping the steps done
  - §4c1, §4c1a1: code performs a technical operation whose reason nothing shows; the agent cites the knowledge base heading, adding it if missing
  - §5: the agent shows the record keeper the reification and how it was checked
  - §6: the record keeper agrees
  - §6a: the record keeper declines, and the use case fails
- `UC-172: Bring the reification up to the standing records` (user goal)
  - §3: the agent finds each record accepted or withdrawn after the version the reification last followed
  - §3a1: no version is kept in AGENTS.md, so the agent asks which
  - §3b1: nothing changed, so the agent says the reification already follows
  - §4: the agent reifies the change those records make
  - §5: the agent keeps the version in the system's AGENTS.md
  - The minimal guarantee: the version is unchanged until the record keeper agrees to the reification.
- `UC-159: Read the system's reification modalities`
  - §1: the agent reads the modalities from AGENTS.md
  - §1a1, §1a2: none is named, so the agent asks the record keeper to choose one and names it in AGENTS.md
- `UC-188: Change the standing records`
  - §1: create a proposal
  - §2: agree to it
  - §2a1: review it first
- `UC-193: Create a proposal`
  - §2: place it by the placement tests
  - §3: validate that no standing record already decides it
  - §4: draft it
  - §5: find the governing use case and draft that use case's successor
  - §6: find what the proposal changes
  - §7: send it
- `UC-156: Draft a record in its category's form`
  - §1: the system gives the template and the examples
  - §2a: a new term is needed
  - §2d1: a missing fact is added to the knowledge base
- `UC-129: Find what a proposal changes`
  - §1–§8: follow edges, vet, find each invalidated sentence, draft successors and edge moves
- `UC-192: Review a proposal`; `UC-194: Agree to a proposal` (§5: the system accepts; §6–§7: what now needs attention); `UC-198: Abandon a proposal`; `UC-199: Revise a proposal`; `UC-200: Send a proposal`; `UC-176: Supersede an accepted record` (§3a1: a partial change takes a successor for the part that holds); `UC-177: Retire an accepted record`; `UC-186: Find an open proposal`; `UC-187: Validate a proposal against the standing records`; `UC-136: Validate that a record still stands`
- `UC-175: Learn what the system does in a situation` (§2: find the standing records that bear, and their sections; §3: answer as `UI-105: The reply that answers what the system does in a situation` gives)
- `UC-189: Answer a question the agent raises` (§3b1: candidate words built from terms the ubiquitous language defines)
- `UC-151: Add a fact to the knowledge base`

Decisions and rules:
- `ADR-135 §Decision, §Consequences: Write the skill text once, in words no harness owns`. Skill text that names one harness's own tool is reworded.
- `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`. The flow is `skills/skill-flow.dot`, and its edges cite use case steps.
- `ADR-171 §Consequences: The recs files live apart from any system that uses them`. Every example is invented, and a rule one system needs goes in that system's AGENTS.md.
- `ADR-178 §Decision, §Consequences: Code reification skills are a prototype adapted from superpowers`
- `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map`. The skills cite no record.
- `ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else`
- `ADR-183 §Consequences: Ship the recs files as skills`. The skills recommend; only the write rules bind; a record change goes through recs-db.
- `ADR-176 §Decision: Every change to what an accepted record says supersedes it`
- `ADR-186 §Decision: Number each category of record, and proposals, in its own sequence`. The service draws each number.
- `ADR-194 §Decision: A plan keeps the citations it was written with`
- `ADR-198 §Decision: The agent speaks in the ubiquitous language`. The skills tell the agent to.
- `ADR-199 §Decision: Make each change in one record, and follow edges to what it affects`. Affected records are found by edges, not by searching text.
- `ADR-200 §Decision: Name only the knowledge base's made-up records in an example`
- `BR-62: A concept goes by one term`; `BR-195: New terms wait for the record keeper's agreement`; `BR-197: A candidate word is spelled like no term of its bounded context`; `BR-207: Only standing records count in a decision`; `BR-213: An abandoned record keeps its text and its identifier`; `BR-216: Behaviour two or more use cases share is a subfunction each calls`; `BR-219: The agent acts on nothing a question leaves open until it is answered`; `BR-221: recs-db writes the identifiers the service drew into the file`; `BR-222: A use case leads to each record a proposal adds or would cut off`; `BR-200: Withdrawn or abandoned records and plans hold no invalidated sentence`
- Terms (Record management / Record reification): `UL-118: System`, `UL-144: Record keeper`, `UL-120: Reification modality`, `UL-137: Reification`, `UL-68: Invalidated sentence`, `UL-83: Placement tests`, `UL-100: Projection`, `UL-139: Abandoned`, `UL-141: Record`, `UL-113: Reification map`

## Summary table

| Skill | Step | Use case steps it carries out | a | b | c | d |
|---|---|---|---|---|---|---|
| recs-brainstorming | 1 | `UC-174 §1, §2, §3: Reify a change to the system`; `UC-159 §1, §1a1, §1a2: Read the system's reification modalities` | 8 | 2 | 8 | 4 |
| recs-writing-records | 1 | `UC-188 §1, §2: Change the standing records`, through `UC-193 §2–§7: Create a proposal`, `UC-156: Draft a record in its category's form`, `UC-176: Supersede an accepted record`, `UC-177: Retire an accepted record` (partly) | 6 | 2 | 20 | 0 |
| recs-writing-plans | 2 (low) | `UC-197 §3: Reify a change in the system's reification modalities` | 5 | 3 | 13 | 6 |
| recs-executing-plans | 3 | `UC-197 §4, §4b1` | 3 | 0 | 4 | 8 |
| recs-subagent-driven-development, with its three prompts | 3 (and per-task review) | `UC-197 §4, §4b1` | 9 | 1 | 17 | 16 |
| recs-test-driven-development | 3 | `UC-197 §4` (the check) | 5 | 0 | 8 | 7 |
| recs-systematic-debugging | 3 | `UC-197 §4a1` (not §4a1a1) | 5 | 0 | 5 | 2 |
| recs-using-git-worktrees | 3 (setup) | none | 2 | 0 | 3 | 7 |
| recs-requesting-code-review, with code-reviewer.md | 4 | `UC-197 §4` (checking against the cited records) | 8 | 1 | 7 | 12 |
| recs-receiving-code-review | 4 | `UC-197 §4a1, §4b1` | 5 | 0 | 5 | 8 |
| recs-verification-before-completion | 4 | `UC-197 §5` (partly) | 4 | 1 | 5 | 3 |
| recs-finishing-a-development-branch | 4 (close) | `UC-197 §6` (not asked), merge and push (no use case) | 3 | 2 | 3 | 7 |

Three things cut across every skill.

1. The ubiquitous language block appears in eleven of the twelve skills (all but recs-writing-records) and splits into three items:
   - "one word per concept" is (a), `BR-62: A concept goes by one term`;
   - "never write a new term before agreement" is (a), `BR-195: New terms wait for the record keeper's agreement`, but its closing words, "then sweep the agreed word everywhere in one pass", are (c): the sweep is retired (rework.org, TRF-127);
   - "combine terms first" is (a), `UC-189 §3b1: Answer a question the agent raises` and `BR-197: A candidate word is spelled like no term of its bounded context`.
2. "project" for "system" is (c) in every skill, descriptions included ("for projects that keep records as their source of truth"). The term is `UL-118: System`.
3. "your human partner" or "user" for the record keeper is (c) in recs-executing-plans, recs-test-driven-development, recs-systematic-debugging, recs-receiving-code-review, recs-verification-before-completion, recs-finishing-a-development-branch and recs-using-git-worktrees. The term is `UL-144: Record keeper`.

## Per skill

### recs-brainstorming: step 1

It carries out `UC-174 §1, §2, §3: Reify a change to the system` and `UC-159 §1, §1a1, §1a2: Read the system's reification modalities`, and hands off to recs-writing-records (`UC-188: Change the standing records`) and to recs-writing-plans (`UC-174 §4`). It does not carry `UC-174 §1a1` (start from the use case the record keeper names) or `UC-174 §3a` (everything already stands, so go to reification).

| # | Line | Item | Class | Rests on, or replaces |
|---|---|---|---|---|
| 1 | L10–12 | Turn ideas into designs grounded in the records | a | `UC-174 §3` |
| 2 | L17 | Read the records first; "commonly user workflows, … features, … a message catalog"; "AGENTS.md says where they live" | c | rests on `UC-174 §2`; replace with the ten categories, read through `recs-db context UC-n` and `projection KIND` |
| 3 | L18 | Cite on first reference, with the example `UW-4: Import contacts…` | c | the old category, and the example breaks `ADR-200 §Decision`; use an EX- made-up record |
| 4 | L19 | Read the "realization modalities"; ask when none; name the choice in AGENTS.md; files are not a choice | c | rests on `UC-159 §1, §1a1, §1a2`; "realization" becomes `UL-120: Reification modality` |
| 5 | L20 | Check files, docs and commits | d | |
| 6 | L23–25 | One question at a time; multiple choice preferred | a | `UC-189: Answer a question the agent raises`, through the question card of `UI-102: The reply that brings the record keeper a question` |
| 7 | L26 | Find which records the idea touches | a | `UC-174 §2` |
| 8 | L29–31 | Two or three approaches, with a recommendation | d | |
| 9 | L34–38 | Design presented in sections of 200–300 words | d | prototype |
| 10–12 | L42–48 | The ubiquitous language block | a, c, a | see the summary |
| 13 | L48 | Candidate words are discussed in conversation; none enters a file before agreement | a | `BR-195` |
| 14 | L52–59 | "Deriving features from the user workflows" | c | replace with: walk each step and extension of each use case touched; each one that takes or gives is a UI or I/O record; shared behaviour is a subfunction (`BR-216`); every new record is placed under its governing use case (`UC-193 §5`, `BR-222`) |
| 15 | L61–71 | Routing table: user workflow, feature, ADR, ubiquitous language, message catalog | c | rests on `UL-83: Placement tests` and `UC-193 §2`; replace the rows with the ten categories |
| 16 | L73 | Propose each record change with what it "falsifies", through recs-writing-records; never unbidden | c | rests on `UC-174 §3`, `UC-193 §6`, `ADR-183 §Consequences`; "falsified" becomes `UL-68: Invalidated sentence` |
| 17 | L76 | Leftovers go to `docs/plans/YYYY-MM-DD-<topic>-design.md` | b | design document; question 7 |
| 18 | L77 | Design-document decisions are not citable; a reason goes to the knowledge base and the comment cites its heading | a | `ADR-182 §Decision`, `UC-197 §4c1` |
| 19 | L78 | Use the elements-of-style skill if available | d | drop: another plugin's skill |
| 20 | L79 | Commit the design document; Tim Pope rules; conventional-commit types | b | question 2 |
| 21 | L82–84 | Then worktree, then writing plans | a | `UC-174 §4` |
| 22 | all | "project" | c | `UL-118` |

### recs-writing-records: step 1

It carries out `UC-188 §1, §2: Change the standing records` and parts of the following:
- `UC-193 §2, §3, §4, §6, §7: Create a proposal`
- `UC-156 §2a: Draft a record in its category's form`
- `UC-176 §3a1: Supersede an accepted record`
- `UC-177: Retire an accepted record`

It carries none of these:
- `UC-193 §5` (the governing use case's successor, `BR-222`)
- `UC-129: Find what a proposal changes` (it greps instead)
- `UC-192: Review a proposal`, with its review file
- `UC-199: Revise a proposal`
- `UC-198: Abandon a proposal`
- `UC-186: Find an open proposal`
- `UC-194 §6, §7: Agree to a proposal` (what now needs attention)
- `UC-200 §2a2, §2b1: Send a proposal` (the refusal replies)
- the drafting rules `BR-216`, `BR-228: A record holds one decision`, `BR-231: A record cites another record rather than restate it` and `BR-199: A record's title is short and tells its reader why and when to open it`

This skill is the most stale: it still describes records as org files under git.

| # | Line | Item | Class | Rests on, or replaces |
|---|---|---|---|---|
| 1 | L3 | The description: "workflow, feature, or exact failure text", "swept across the codebase" | c | the ten categories; no sweep |
| 2 | L10 | Records are the source of truth; the code follows | a | the vision; `UC-174` interest i1 |
| 3 | L12 | Change only at the record keeper's direction, "and … every sentence … changes with it, in one pass" | c | rests on `ADR-183 §Consequences`; the one-pass sweep is retired |
| 4 | L14 | AGENTS.md says which categories exist and where each projection lives | c | categories are fixed by the records; a projection is a service read (`UL-100: Projection`): `recs-db projection KIND` |
| 5 | L16–27 | Category table: Features (EARS), User workflows, Message catalog, and identifiers such as `UL-9` | c | replace with the ten categories and their form records, the forms `UC-156 §1` names |
| 6 | L29–36 | Placement tests, worded "it is a feature" | c | rests on `UL-83`, `UC-193 §2`; wording |
| 7 | L40 | Define by defining, never by contrast | b | question 10 |
| 8 | L41 | Be brief | a | `UL-141: Record` ("a short statement") |
| 9 | L42 | Record name, then title, in backticks | a | `SG-28: Citation`, `SG-32: Reference to a record`; inside a record, `IO-164: An edge in a record's text` |
| 10 | L43 | Keep each line that org reads whole; drawers | c | records live in the store; `IO-107: A block in a record's text`, `IO-126: A record in a file` |
| 11 | L44 | Read two neighbouring records and match their shape | c | `UC-156 §1`: the system gives the template and examples (attachments) |
| 12 | L48 | `recs-db search` "via `./bin/recs-db` or `skills/scripts/recs-db`", "hybrid semantic vector and Lucene" | c | rests on `UC-193 §2, §3`; `skills/scripts/recs-db` wraps the old `tools/recs_relate.py` |
| 13 | L49 | `recs-db blast-radius`; split into two records; map sections | c | no such command; `UC-129` by edges (`ADR-199`); the split rests on `UC-176 §3a1`, section mapping on `UC-129 §8` |
| 14 | L50–53 | New term: combine, check collisions, propose and wait | a | `UC-156 §2a`, `UC-189 §3b1`, `BR-197`, `BR-195` |
| 15 | L54–56 | Dated, random Crockford identifiers drawn in the shell | c | `ADR-186 §Decision`, `BR-221` |
| 16 | L58 | Proposal file, `check form`, "committed alone", propose, `accept TRF-n` only at agreement | c | mostly `UC-200 §1`, `UC-194 §3, §5`; "committed alone" is stale (git holds no records, TRF-80) |
| 17 | L59 | Name the words moved, then the "sweep" steps 1–3 find the falsified sentences | c | `UC-129 §1–§6` |
| 18 | L60 | Show the draft with its falsified sentences; wait; when declined, "mark the record Rejected" and remove its projection line | c | `UC-192 §3`, `UC-194 §2`; Rejected becomes `UL-139: Abandoned`, through `UC-198` and `BR-213` |
| 19 | L61 | Mark Accepted, move its line, `recs-db sync`, `recs-db stale-citations` | c | `UC-194 §5` (`recs-db accept`), `recs-db check citations`, `UC-194 §6, §7` |
| 20 | L65–72 | Statuses Proposed, Accepted, Rejected, Superseded, Retired; the projection lists standing and proposed | c | Rejected becomes Abandoned; the rest rests on `UL-130`, `UL-131`, `UL-135`, `UL-136`, `UL-100` |
| 21 | L76 | Never deleted; an identifier is never reused | a | `ADR-186 §Consequences`, `BR-213` |
| 22 | L78–81 | Superseded and retired, with examples "Supersedes F-7…" | c | rests on `UL-135`, `UL-136`, `UC-176`, `UC-177`; F- examples |
| 23 | L83 | Status is the only change; "propose with the sentences it falsifies … then sweep" | c | `ADR-176 §Consequences`; sweep |
| 24 | L85 | "A sweep is the one way a standing record's text changes … rewrite a standing record's sentences" | c | contradicted by `ADR-176 §Decision`: every change supersedes; only edges move |
| 25 | L87–106 | The Sweeps section (grep stems, count hits, verdicts, one pass, re-grep) | c | records: `UC-129`, by edges, not text search (`ADR-199`); reification: `UC-197 §1–§3`. Grepping a superseded term's stem may still serve `UC-197 §1` |
| 26 | L102–103, L155 | Plans keep their words and citations | a | `ADR-194 §Decision`, `BR-200` |
| 27 | L106–113 | One commit; Tim Pope rules | b | question 2 |
| 28 | L115–139 | A comment cites and does not restate; "how a citation is laid out … are the project's own" | c | rests on `ADR-182 §Decision`, which now sets the layout for any system; the example names ADR-7 and a real-looking KB file (`ADR-200`); belongs in the code reification skills, not here |
| 29 | all | "project" | c | `UL-118` |

### recs-writing-plans: step 2, low level

It carries out `UC-197 §3`. It does not carry:
- `UC-197 §1, §2` (find the places that cite withdrawn records and name them as `UI-104` gives)
- the "bring each place found up to date" part of §3
- `UC-197 §4b2` (a new plan for what remains, after a record change)

| # | Line | Item | Class | Rests on, or replaces |
|---|---|---|---|---|
| 1 | L10–12 | Comprehensive plan for a zero-context engineer; DRY, YAGNI, TDD, frequent commits | d | prototype |
| 2 | L14 | Plan against the records, "commonly user workflows … message catalog" | c | rests on `UC-197 §3`; categories |
| 3 | L16 | Plan and record disagree: the record wins; stop; raise | a | `BR-207`, `UC-197 §4b1` |
| 4 | L18 | Surface with no feature record stops the plan; "raised with the user" | c | rests on `UC-197 §4b1`; feature becomes UI or I/O record; user becomes record keeper |
| 5 | L20 | No "realization modality" stops the plan | c | rests on `UC-159 §1a1, §1a2`; wording |
| 6 | L22 | Announce at start | d | drop (question 11) |
| 7 | L24 | Run in a worktree made by brainstorming | d | |
| 8 | L26 | Save to `docs/plans/YYYY-MM-DD-<feature-name>.md` | b | question 6 |
| 9 | L30–36 | `recs-db context <WORKFLOW-OR-FEATURE-ID>` returns "sub-features, catalog error messages" | c | `recs-db context USE-CASE` exists and takes a use case |
| 10 | L38–42 | `recs-db stale-citations` before finishing | c | no such command; `check citations` checks only standing records; the plan rests on standing records (`BR-207`); finding places in the reification is `UC-197 §1` |
| 11–13 | L44–50 | The ubiquitous language block | a, c, a | |
| 14 | L54–59 | Steps of two to five minutes | d | |
| 15 | L63–77 | Plan header "> **For Claude:** REQUIRED SUB-SKILL" | c | `ADR-135 §Consequences` |
| 16 | L81–97 | Mandatory "How to Speak" (terms with their meanings) | b | question 6 |
| 17 | L99–111 | "Do Not Modify": record files and acceptance fixtures | c | records are not files; replace with "no recs-db write without the record keeper" (`ADR-183 §Consequences`) |
| 18 | L113–126 | Reading list with UW, ADR, F and MSG examples | c | form (b, question 6); examples break `ADR-200` |
| 19 | L128–143, L207 | "Cataloged-Text Ordering" | c | rework.org "Cataloged text goes": the rule asserts the UI record; question 4 |
| 20 | L147 | Every task cites the records it implements; surface cites its feature | c | rests on `UC-197 §3`; feature |
| 21 | L150–195 | Task template (Files, test-first steps, pytest, commit) | d | prototype; the example's `UW-3` is (c) |
| 22 | L197–200 | Snippets carry code, not comments; the built code's comment cites | a | `ADR-182 §Decision` |
| 23 | L202–205 | Plan holds what comes later; a comment says what is true now | a | `ADR-182 §Decision` (any other comment is removed) |
| 24 | L209 | Tim Pope commits | b | question 2 |
| 25 | L221 | "Reference relevant skills with @ syntax" | c | `ADR-135` |
| 26 | L226–243 | Hand-off: subagent-driven or parallel session | d | |
| 27 | all | "project" | c | `UL-118` |

### recs-executing-plans: step 3

It carries out `UC-197 §4, §4b1`. Missing: §4a sends nobody to recs-systematic-debugging, §4b2 (a new plan) is absent, and so is §4c1 (knowledge base citation).

| # | Line | Item | Class | Rests on, or replaces |
|---|---|---|---|---|
| 1 | L10–12 | Batches with checkpoints | d | |
| 2 | L14 | Announce | d | |
| 3 | L19–23 | Review the plan; check it against the cited records; the record wins; "human partner"; "Create TodoWrite" | c | rests on `UC-197 §4, §4b1`; `ADR-135`; `UL-144`; categories |
| 4 | L26–44 | Batch of three, report, continue | d | |
| 5 | L48–51 | Then recs-finishing-a-development-branch | d | |
| 6 | L55–57 | Never modify "record files"; a needed record change is a blocker; cite and wait | c | rests on `UC-197 §4b1`, `BR-219`; "record files" |
| 7 | L61–68 | Stop when blocked | d | |
| 8–10 | L72–76 | The ubiquitous language block | a, c, a | |
| 11 | L78–83 | A snippet's comment is yours, under the comment rule; true now | a | `ADR-182 §Decision` |
| 12 | L87–91 | Revisit earlier steps | d | |
| 13 | all | "project" | c | `UL-118` |

### recs-subagent-driven-development, with implementer-prompt.md, spec-reviewer-prompt.md and code-quality-reviewer-prompt.md: step 3, with per-task review

It carries out `UC-197 §4, §4b1`. The record keeper's 2026-12-08 ruling moves the spec and code quality reviews into a skill of its own, `recs-reviewing-code`.

SKILL.md:

| # | Line | Item | Class | Rests on, or replaces |
|---|---|---|---|---|
| 1 | L8–10 | Fresh subagent per task; two-stage review | d | prototype |
| 2 | L12 | "The spec" is the task and its records, "user workflows … catalog"; no subagent changes a record | c | rests on `UC-197 §4`; categories |
| 3 | L14–34 | When-to-use graph | d | |
| 4 | L40–87 | Process graph with "TodoWrite" | c | `ADR-135` ("keep a task list") |
| 5 | L95–97, L227 | "One writer per worktree"; implementers never in parallel | c | rework.org 2026-12-08: the one-writer rule is dropped (parallel implementers each take a worktree of their own) |
| 6 | L99–103 | Reviewers read-only, on frozen SHAs | d | keep |
| 7–9 | L105–111 | The ubiquitous language block | a, c, a | |
| 10 | L113–188 | Example workflow | d | |
| 11 | L190–220 | Advantages and cost | d | |
| 12 | L234 | "close enough on cataloged text" | c | question 4 |
| 13 | L252–254 | Fix subagent, not a manual fix | d | |
| 14 | L256–267 | Requesting-code-review as "code review template for reviewer subagents" | c | ruling 2026-12-08: `recs-reviewing-code` |
| 15 | all | "project" | c | `UL-118` |

implementer-prompt.md:

| # | Item | Class | Rests on, or replaces |
|---|---|---|---|
| 16 | "Task tool (general-purpose)" | c | `ADR-135` |
| 17 | "Records This Task Cites": "user workflows … cataloged text"; "Do not modify a record file" | c | rests on `UC-197 §4`; categories, files |
| 18 | Ask questions before starting | d | |
| 19 | Implement, test, commit, self-review, report | d | where "keep the test suite" lands |
| 20 | A snippet's comment is yours | a | `ADR-182` |
| 21 | Tim Pope commits | b | question 2 |
| 22 | Self-review: completeness, quality, discipline | d | "follow existing patterns" is where fixture reuse lands |
| 23 | Self-review: the ubiquitous language exactly | a | `ADR-198` |
| 24 | Self-review: the comment rule "in its AGENTS.md or equivalent" | c | `ADR-182` holds it; question 3 |
| 25 | Self-review: no forecast or reminiscence in comments | a | `ADR-182` |
| 26 | Self-review: no coined term | a | `BR-195` |
| 27 | Self-review: cataloged text character for character | c | question 4 |
| 28 | Self-review: "comments cite records only" | c | incomplete: `ADR-182` also allows knowledge base headings |
| 29 | Testing self-review; report format | d | |

spec-reviewer-prompt.md:

| # | Item | Class | Rests on, or replaces |
|---|---|---|---|
| 30 | Purpose: cataloged text verbatim | c | question 4 |
| 31 | "Task tool (general-purpose)" | c | `ADR-135` |
| 32 | Read-only, frozen SHAs | d | |
| 33 | Do not trust the report | d | |
| 34 | Missing, extra, misunderstood | d | |
| 35 | Task text drifts from its records: the record wins, and the disagreement is reported | a | `UC-197 §4`, `BR-207` |
| 36 | "Was any record file modified?" | c | records are not files; check for no unbidden proposal (`recs-db proposals`) |
| 37 | Comments obey "the project's comment rule" | c | `ADR-182` |
| 38 | No forecasting comments | a | `ADR-182` |
| 39 | Drift reported with the record name | a | `SG-28` |

code-quality-reviewer-prompt.md:

| # | Item | Class | Rests on, or replaces |
|---|---|---|---|
| 40 | Only after the spec review | d | |
| 41 | Read-only | d | |
| 42 | "Task tool (recs-code-reviewer)" with the template | c | ruling: `recs-reviewing-code`; `ADR-135` |

### recs-test-driven-development, with testing-anti-patterns.md: step 3

It carries out the check of `UC-197 §4`.

| # | Line | Item | Class | Rests on, or replaces |
|---|---|---|---|---|
| 1 | L8–14 | Iron law: test first, watch it fail | d | |
| 2 | L16 | Records, then tests, then code; "user workflows … message catalog" | c | rests on `UC-197 §4`; categories |
| 3 | L18–29 | When to use; exceptions | d | |
| 4 | L49–77 | "The Record Is the Red Phase": cataloged text, the MSG-4 example | c | question 4; examples by `ADR-200` |
| 5–7 | L79–85 | The ubiquitous language block | a, c, a | |
| 8 | L157–158, L262 | Test name ends with the record identifier: "rejects an empty email (MSG-3)" | c | `ADR-182 §Decision`: the check message says what the check asserts, and the record is cited on a line above |
| 9 | L265 | Section-header comments may cite records or "workflow steps" | c | rests on `ADR-182`; "workflow" becomes "use case step" |
| 10 | L88–390 | Red-green-refactor, good tests, rationalizations | d | |
| 11 | L405 | Checklist: no new term | a | `BR-195` |
| 12 | L406 | Checklist: "the project's comment rule" | c | `ADR-182`; question 3 |
| 13 | L407 | Checklist: no forecast | a | `ADR-182` |
| 14 | L418 | Test setup huge: extract helpers | d | where "reuse fixtures and test setup" lands |
| 15 | L419 | Record and code disagree on wording: the record wins; propose | a | `UC-197 §4b1` |
| 16 | L423 | Bug: failing test first, then debugging | d | |
| 17 | testing-anti-patterns.md | Mocks, test-only methods | d | |
| 18 | throughout | "your human partner" | c | `UL-144` |
| 19 | all | "project" | c | `UL-118` |

### recs-systematic-debugging, with root-cause-tracing.md, defense-in-depth.md, condition-based-waiting.md and find-polluter.sh: step 3

It carries out `UC-197 §4a1`. Missing: `UC-197 §4a1a1` (a fact that took a run goes into the knowledge base, through `UC-151`).

| # | Line | Item | Class | Rests on, or replaces |
|---|---|---|---|---|
| 1 | L16–22 | No fix without root cause | a | `UC-197 §4a1` |
| 2 | L46–208 | The four phases and the supporting techniques | d | |
| 3 | L72–77 | "A 'bug' may be code disagreeing with a record – then the remedy starts at the record, with the record keeper, not in code" | c | misreads the records: code that disagrees with a standing record is brought to the record (`UC-174` interest i1, `UC-172`); the record keeper is asked only where the record is in question (`UC-197 §4b1`) |
| 4 | L218 | 3+ failed fixes: raise against the recorded decision; never edit it | a | `UC-197 §4b1`, `ADR-183` |
| 5 | L266 | The record changes first, with the record keeper | a | `UC-197 §4b2` |
| 6–8 | L268–274 | The ubiquitous language block | a, c, a | |
| 9 | condition-based-waiting.md L100–107 | "Comment explaining WHY" (`// 200ms = 2 ticks…`) | c | `ADR-182 §Decision`, `UC-197 §4c1`: cite the knowledge base heading |
| 10 | throughout | "your human partner" and "project" | c | `UL-144`, `UL-118` |

### recs-using-git-worktrees: step 3, setup

No use case step; this is a prototype (`ADR-178`).

| # | Line | Item | Class | Notes |
|---|---|---|---|---|
| 1 | L14 | Announce | d | |
| 2 | L16–52 | Directory priority: existing, then AGENTS.md, then ask | d | a system fact (question 2) |
| 3 | L54–76 | Verify the directory is ignored | d | |
| 4 | L78–102 | Create the worktree | d | |
| 5 | L104–124 | Auto-detect setup | d | where "reusing test setup" lands |
| 6 | L126–132 | Linked packages may test the original checkout | d | a candidate knowledge base fact |
| 7 | L134–149 | Clean baseline before work | d | where "keeping the test suite" lands |
| 8–10 | L159–165 | The ubiquitous language block | a, c, a | |
| 11 | L41–52 | "Ask User" | c | `UL-144` |
| 12 | all | "project" | c | `UL-118` |

### recs-requesting-code-review, with code-reviewer.md: step 4

It carries out the check against the cited records in `UC-197 §4`. Missing: a check that the reification cites no withdrawn record, which is the success guarantee of `UC-174: Reify a change to the system` and is found through `UC-197 §1`.

| # | Line | Item | Class | Rests on, or replaces |
|---|---|---|---|---|
| 1 | L8–12 | Dispatch a reviewer; read-only, on frozen SHAs | d | |
| 2 | L16–24 | When to request | d | |
| 3 | L28–34 | Get the SHAs | d | |
| 4 | L38 | "Use Task tool with recs-code-reviewer type, fill template" | c | ruling 2026-12-08: `recs-reviewing-code`, loaded by a general subagent; `ADR-135` |
| 5 | L42 | Requirements are the plan task and the records it cites | a | `UC-197 §4` |
| 6 | L47–51 | Act on feedback by severity | d | |
| 7 | L53 | Tim Pope commits | b | question 2 |
| 8–10 | L55–61 | The ubiquitous language block | a, c, a | |
| 11 | L63–120 | Example, integration, red flags | d | |
| 12 | code-reviewer.md | Read-only | d | |
| 13 | code-reviewer.md | Compare to the task and the cited records; no scope creep | a | `UC-197 §4` |
| 14 | code-reviewer.md | Correctness and tests; YAGNI | d | |
| 15 | code-reviewer.md | Cataloged text, character for character (checklist, severities, example) | c | question 4 |
| 16 | code-reviewer.md | The ubiquitous language: one word, nothing coined | a | `ADR-198`, `BR-62`, `BR-195` |
| 17 | code-reviewer.md | Comment discipline: "the project's comment rule … it is the project's to set"; "each sentence … checkable" | c | `ADR-182` binds any system's code, and a comment holds citations, not sentences |
| 18 | code-reviewer.md | No forecasting comments | a | `ADR-182` |
| 19 | code-reviewer.md | "No record file modified" | c | records are not files |
| 20 | code-reviewer.md | Cite the record a drift departs from | a | `SG-28` |
| 21 | code-reviewer.md | Output format, severities | d | |
| 22 | all | "project" | c | `UL-118` |

### recs-receiving-code-review: step 4

It carries out `UC-197 §4a1, §4b1`.

| # | Line | Item | Class | Rests on, or replaces |
|---|---|---|---|---|
| 1 | L14–25 | Read, understand, verify, evaluate, respond, implement | d | |
| 2 | L30 | "You're absolutely right!" called "explicit AGENTS.md violation" | c | no such rule; a system's AGENTS.md is its own (`ADR-171`) |
| 3 | L40–57 | Unclear feedback: stop and ask | d | |
| 4 | L59–85 | External feedback: check it against the records | a | `UC-197 §4`, `BR-207` |
| 5 | L89–112 | YAGNI check; implementation order | d | |
| 6 | L114–131 | Push back on a conflict with a record; when the record is wrong, propose a record change | a | `UC-197 §4b1, §4b2` |
| 7 | L132 | "Strange things are afoot at the Circle K" | d | drop (question 11) |
| 8–10 | L134–140 | The ubiquitous language block | a, c, a | |
| 11 | L142–152 | Feedback that coins a term | a | `BR-195`, `BR-62`, `UC-189 §3b1` |
| 12 | L154–185 | No gratitude; correcting pushback | d | |
| 13 | L123, L221–225 | Examples naming `ADR-12: One connection per client` | c | `ADR-200` |
| 14 | L234–236 | GitHub thread replies | d | |
| 15 | throughout | "your human partner" and "project" | c | `UL-144`, `UL-118` |

### recs-verification-before-completion: step 4

It carries out part of `UC-197 §5`: it checks, but never has the agent show the record keeper the reification and how it was checked.

| # | Line | Item | Class | Rests on, or replaces |
|---|---|---|---|---|
| 1 | L16–22 | No claim without fresh evidence | a | `UC-197 §5` ("how it was checked") |
| 2 | L24–38 | Gate function | d | |
| 3 | L40–43 | The commands come from AGENTS.md and the CI configuration | b | question 2 |
| 4 | L53–55, L69 | `recs-db stale-citations` | c | no such command; `check citations` covers the records; the reification check is `UC-197 §1` |
| 5 | L68, L120–124 | "Cataloged text conforms" | c | question 4 |
| 6 | L78, L92 | Read the record fresh before claiming conformance | a | `UC-197 §4` |
| 7 | L97–131, L150–172 | Key patterns; when to apply | d | |
| 8–10 | L133–139 | The ubiquitous language block | a, c, a | |
| 11 | L141–148 | "24 failure memories", "your human partner said", "you'll be replaced" | c | superpowers author's own history; `UL-144` |
| 12 | all | "project" | c | `UL-118` |

### recs-finishing-a-development-branch: step 4, close

It carries out none of `UC-197 §6` (it never asks the record keeper to agree to the reification), `UC-197 §6a` or `UC-174 §4a1` (declined, back to 3), or `UC-172 §5` (keep the version after agreement). Merging and pushing are in no use case.

| # | Line | Item | Class | Rests on, or replaces |
|---|---|---|---|---|
| 1 | L186 | Announce | d | |
| 2 | L194–210 | Gate 1: the test suite passes | d | where "keeping the test suite" lands; which command is question 2 |
| 3 | L212–228 | Gate 2: findings raised, not written and not dropped | a | `UC-197 §4b1`, `ADR-183 §Consequences` |
| 4 | L232–247 | Detect the base branch; confirm | d | |
| 5 | L251–264 | Exactly four options: merge, PR, keep, discard | b | question 5 |
| 6 | L268–270 | Tim Pope for commits and PR text | b | question 2 |
| 7 | L272–338 | Run the choice | d | |
| 8 | L340–354 vs L366–371, L395–397 | Clean the worktree after options 1, 2 and 4 in Step 5, but 1 and 4 only in the quick reference | d | internal contradiction inherited from superpowers; fix |
| 9 | L356–362 | The ubiquitous language block | a, c, a | (3 items) |
| 10 | L245, L390 | "confirm with the user" | c | `UL-144` |
| 11 | all | "project" | c | `UL-118` |

## The record keeper's tweaks, and the other small decisions

| Tweak | Lands in | Does a record hold it? |
|---|---|---|
| Keeping the test suite (no test dropped or weakened; whole suite green before a claim) | recs-using-git-worktrees (baseline), recs-test-driven-development, the implementer prompt, recs-verification-before-completion, recs-finishing-a-development-branch (gate 1) | No. `UC-197 §4` says each step is checked against the records it cites, and the tests are that check; `ADR-182` says how a test cites. Nothing says a test stays. Question 8. |
| Reusing fixtures and test setup | recs-test-driven-development L418, the implementer prompt ("follow existing patterns"), recs-writing-plans' task template ("Files: Test:"), recs-using-git-worktrees L104–124 | No. This is generic practice (d), which can stay as prototype text under `ADR-178` unless it must hold. Question 8. |
| How comments and citations are kept | Code: recs-writing-plans, recs-executing-plans, the implementer prompt, the spec reviewer, code-reviewer.md, recs-test-driven-development, condition-based-waiting.md. Skills and AGENTS.md: the reification map. | Yes, for code: `ADR-182 §Decision`. The AGENTS.md comment rule is not unrecorded: ADR-182 holds it, worded for any system. Still open: whether a reification map holds code citations better (ADR-182's Consequences leave it undecided; rework.org "Code: comments as citations") and the map's name and form (rework.org "Where the skills and AGENTS.md meet the records"). For skills: `ADR-179 §Decision` holds that they cite nothing, but the map is unwritten, and so is `skills/skill-flow.dot`, which `ADR-136` requires. Question 3; question 13. |
| How a plan is written | recs-writing-plans | Partly: `UC-197 §3` (each step cites the records it reifies), `ADR-194`, `BR-200`, `BR-207`, and `UC-197 §4b2` (after a record change, back to 1). The location, header, mandatory sections and step size are prototype. rework.org "Where 'a changed record means a new plan' stands as a record" is open for a change the plan does not reify. Question 6. |
| How continuous integration runs | recs-verification-before-completion L40–43, recs-finishing-a-development-branch gate 1 | No. This repository's `.github/workflows` holds `package.yml` and `site.yml` and runs no test suite. Question 2. |
| What happens after the record keeper agrees (merge, push, keep the version) | recs-finishing-a-development-branch | Partly: `UC-197 §6` ends at agreement; `UC-172 §5` and its minimal guarantee say the version is kept in AGENTS.md only after agreement. Merging and pushing are in no use case (rework.org, "the situations no use case covers"). Question 5. |

## Use case steps no skill carries out

| Use case steps | What is missing | Candidate |
|---|---|---|
| `UC-172 §1–§5: Bring the reification up to the standing records`, all of it | Finding each record accepted or withdrawn since the version the reification last followed; asking for the version when none is kept; saying nothing changed; keeping the version in AGENTS.md after agreement. recs-db has `--as-of` on `projection`, so the change can be read as two projections compared; there is no "since" read. | A high-level planning skill, `recs-bringing-the-reification-up-to-the-standing-records` (candidate name). Question 1. |
| `UC-197 §1, §2` | Finding each place in the reification that cites a withdrawn record or says a superseded term, and naming it as `UI-104` gives. recs-writing-records' sweep greps after acceptance, inside the record flow; no reification skill does it. `recs-db check citations` covers standing records, not the reification. | The same high-level skill, which serves both `UC-172 §4` and `UC-174 §4` because `UC-197` is the subfunction both call. Question 1. |
| Mid-level ordering (rework.org "Planning for reification, to come") | Breaking the work into tasks of two kinds and ordering them to avoid rework | No record. No skill until the record keeper records it; the names of the two kinds wait for agreement. Question 9. |
| `UC-197 §4a1a1`, `§4c1a1`; `UC-151: Add a fact to the knowledge base` | Adding a fact to the knowledge base (org, source blocks, `ADR-184`) | A paragraph in recs-systematic-debugging and in the implementer prompt (candidate), not a new skill. Question 12. |
| `UC-197 §4b2` | After a record change, back to 1 with a new plan for what remains, keeping the steps already done | recs-executing-plans and recs-subagent-driven-development |
| `UC-197 §5, §6, §6a`; `UC-174 §4a1` | Showing the record keeper the reification and how it was checked; their agreement, or their declining | recs-verification-before-completion shows; recs-finishing-a-development-branch asks for agreement |
| `UC-174 §1a1`, `§3a` | Starting from the use case the record keeper names; skipping to reification when everything stands | recs-brainstorming |
| `UC-193 §5`; `UC-129`; `UC-192`; `UC-199`; `UC-198`; `UC-186`; `UC-194 §6, §7`; `UC-200 §2a2, §2b1` | The proposal lifecycle as the service now runs it | recs-writing-records, rewritten on recs-db's real commands (`propose`, `revise`, `accept`, `abandon`, `retire`, `proposal TRF-N --file`, `proposals`, `uses`, `cites`, `cited-by`, `lineage`, `check form`, `check citations`) |
| `UC-175: Learn what the system does in a situation` | Answering from the standing records, cited, in the form `UI-105` gives | No skill. AGENTS.md's "Records are read through recs-db" carries §2 only. Question 14. |
| `UC-189: Answer a question the agent raises` | Carried by AGENTS.md ("Framing a question"), which the record keeper ruled on 2026-12-08 | None needed |

Decisions that stand and are not yet reified:
- `ADR-136 §Decision`: `skills/skill-flow.dot` was never written.
- `ADR-179 §Decision`: there is no reification map.
- The ruling of 2026-12-08: `recs-reviewing-code` replaces the reviewer agent; `agents/recs-code-reviewer.md` and `.claude/agents/recs-code-reviewer.md` still exist.

## Questions, ordered by how much skill text each unblocks

1. **The high-level planning skill.** It would carry `UC-172 §1–§5` and `UC-197 §1, §2`, and unblocks recs-writing-plans, recs-finishing-a-development-branch and the new skill. No record is needed, since the use cases stand. The name is a name given in the system (`ADR-198`), so it waits for agreement.
   - (a) A new skill, `recs-bringing-the-reification-up-to-the-standing-records` (candidate), that also finds the places citing withdrawn records.
   - (b) Fold it into recs-writing-plans as that skill's first part.
   - Recommendation: (a). It is the "high level" of rework.org's planning by level, and both `UC-172 §4` and `UC-174 §4` enter `UC-197` at §1.
2. **System facts: commit message convention, check commands and CI, worktree directory, setup steps.** Unblocks 9 skills (recs-brainstorming, recs-writing-records, recs-writing-plans, the implementer prompt, recs-requesting-code-review, recs-verification-before-completion, recs-finishing-a-development-branch, recs-using-git-worktrees, recs-test-driven-development).
   - (a) Each system's AGENTS.md holds them, as `ADR-171 §Consequences` gives ("a rule one system needs … goes in that system's AGENTS.md"), and the skills say only "the system's own commit convention and check commands, from its AGENTS.md".
   - (b) An ADR (candidate) under `UC-197 §4` fixing a convention for every system.
   - (c) Keep Tim Pope and conventional commits in the skill text as prototype.
   - Recommendation: (a). It removes the five copies of the Tim Pope rule, and no record is needed.
3. **How the skills give the comment rule.** Unblocks 8: recs-writing-plans, recs-executing-plans, the implementer prompt, the spec reviewer, code-reviewer.md, recs-test-driven-development, condition-based-waiting.md, recs-writing-records. `ADR-182` holds the rule for any system; the skills point to "the project's comment rule in AGENTS.md".
   - (a) The skills state ADR-182's rule in their own words, uncited as `ADR-179` gives, in the code reification skills only; recs-writing-records drops its comment section; AGENTS.md keeps its copy until the reification map question is settled.
   - (b) The skills keep pointing at AGENTS.md.
   - (c) One small skill, loaded whenever code or a test is written.
   - Recommendation: (a). The test-name rule "(MSG-3)" then goes, replaced by the citation line above the check that ADR-182 gives.
4. **The test about what the system shows (formerly "cataloged text").** Unblocks 6: recs-test-driven-development, recs-writing-plans, the implementer prompt, the spec reviewer, code-reviewer.md, recs-verification-before-completion. The rework.org ruling reads "NO FAILING TEST ABOUT THE USER INTERFACE WITHOUT THE UI RECORD IT ASSERTS".
   - (a) Skill text only, prototype under `ADR-178`.
   - (b) A business rule in Record reification (candidate), governed by `UC-197 §4`: "A test of what the system shows asserts the UI record it rests on".
   - Recommendation: (b). `ADR-178 §Consequences` says a part of the prototype that must hold is raised as a record change, and this is the one record-specific discipline the code skills carry.
5. **After the record keeper agrees: merge, push, keep the version.** Unblocks recs-finishing-a-development-branch, recs-executing-plans and recs-subagent-driven-development.
   - (a) Steps after `UC-197 §6` (candidate successor): the agent integrates the reification as the record keeper chooses (merge, push, keep, discard). Per `BR-216`, behaviour that `UC-172` and `UC-174` share goes in the subfunction both call.
   - (b) A user-goal use case of its own (candidate).
   - (c) Prototype skill text, no record.
   - Recommendation: (a). `UC-172 §5` (keep the version) then sits right after it, in the same skill.
6. **How a plan is written.** Unblocks recs-writing-plans. The location (`docs/plans/`), the header, the four mandatory sections and steps of two to five minutes stand in no record.
   - (a) All prototype, under `ADR-178`. The plan carries only what `UC-197 §3` and `ADR-194` require: each step cites the records it reifies, with no How to Speak, no Do Not Modify and no Cataloged-Text section.
   - (b) An I/O record for a plan's form (candidate), under `UC-197 §3`.
   - Recommendation: (a) now, and (b) once mid-level planning is recorded.
7. **The design document from brainstorming.** Unblocks recs-brainstorming and recs-writing-plans.
   - (a) Drop it: every decision the change needs is a record (`UC-174 §3`), and the rest is the plan (`UC-197 §3`).
   - (b) Keep it as prototype.
   - Recommendation: (a).
8. **Keeping the test suite; reusing fixtures and test setup.** Unblocks recs-test-driven-development, recs-using-git-worktrees, the implementer prompt, recs-verification-before-completion and recs-finishing-a-development-branch.
   - (a) Skill text only (d): run the whole suite at the baseline and before any claim; extend existing fixtures and setup before writing new ones.
   - (b) An ADR for code reification (candidate) under `UC-197 §4`: "A test is removed only with the record it rests on withdrawn", read at `UC-197 §1`, where a test citing a withdrawn record is a place found.
   - Recommendation: (a) for fixtures, (b) for keeping the suite.
9. **Mid-level ordering.** It waits on rework.org's "Planning for reification, to come" and the words for the two kinds of task.
   - (a) Wait: no skill until it is recorded; recs-writing-plans keeps one plan for the change.
   - (b) A prototype skill now.
   - Recommendation: (a). The record keeper wanted it after the system is usable.
10. **"Define by defining."** Unblocks recs-writing-records.
    - (a) A business rule (candidate) in Record management, under `UC-156 §2`: "A term's definition says what the concept is".
    - (b) Fold it into the ubiquitous language record's form, `IO-166: The text of a ubiquitous language record`.
    - (c) Drop it.
    - Recommendation: (b), with the other text-writing rules rework.org lists as open.
11. **Superpowers residue:** announcing at start, the Circle K signal, the gratitude ban, "24 failure memories", "you'll be replaced", the elements-of-style skill.
    - (a) Drop it all, for minimal text.
    - (b) Keep it.
    - Recommendation: (a).
12. **Adding a fact to the knowledge base (`UC-151`) in the code skills.**
    - (a) A paragraph in recs-systematic-debugging and in the implementer prompt.
    - (b) A skill of its own.
    - Recommendation: (a).
13. **The skill flow and the reification map.**
    - (a) Write `skills/skill-flow.dot` in this pass, its edges citing use case steps as `ADR-136` gives, and let it serve as the skill-level part of the reification map.
    - (b) Wait for the map's form.
    - Recommendation: (a).
14. **`UC-175: Learn what the system does in a situation`.**
    - (a) No skill: AGENTS.md carries reading through recs-db, and the reply form of `UI-105` is added there.
    - (b) A small skill (candidate).
    - Recommendation: (a). AGENTS.md is loaded on every reply, and this is a reply.

Already settled by rulings (no question; carry them out):
- No old categories: F, UW, MSG and cataloged text go (rework.org 2026-12-09, option (a)).
- The one-writer rule is dropped (2026-12-08).
- The reviewer becomes `recs-reviewing-code` (2026-12-08).
- "realization" becomes "reification" (TRF-124).
- "falsified" becomes "invalidated" (TRF-82).
- The sweep goes, as a term and as a concept (TRF-127).
- Identifiers are drawn by the service (`ADR-186`).
- Every change supersedes (`ADR-176`).
- Words no harness owns (`ADR-135`): no TodoWrite, Task tool, "For Claude" or @ syntax.

## Biggest stale items, per skill

- recs-brainstorming:
  - the feature and user workflow derivation and the routing table (L52–71);
  - "realization modalities" (L19).
- recs-writing-records:
  - records as org files under git, committed alone (L43, L58);
  - dated random identifiers (L54–56);
  - nonexistent commands (`blast-radius`, `sync`, `stale-citations`), and `skills/scripts/recs-db` wrapping the old `tools/recs_relate.py`;
  - "Rejected";
  - the sweep that edits standing records in place, against `ADR-176` (L85–106).
- recs-writing-plans:
  - `recs-db stale-citations` and `context <WORKFLOW-OR-FEATURE-ID>`;
  - Cataloged-Text Ordering;
  - Do Not Modify "record files";
  - the "For Claude" header.
- recs-executing-plans:
  - TodoWrite;
  - "record files";
  - no path for a record change mid-plan (`UC-197 §4b2`).
- recs-subagent-driven-development:
  - one writer per worktree;
  - the `recs-code-reviewer` agent and "Task tool";
  - cataloged text in all three prompts;
  - "the comment rule in AGENTS.md".
- recs-test-driven-development:
  - "The Record Is the Red Phase" on MSG cataloged text;
  - test names ending "(MSG-3)", against `ADR-182`.
- recs-systematic-debugging:
  - "remedy starts at the record" when code disagrees with a record;
  - prose "Comment explaining WHY";
  - no knowledge base step.
- recs-using-git-worktrees: "Ask User" and "project" only; otherwise generic.
- recs-requesting-code-review:
  - the `recs-code-reviewer` agent type;
  - the comment rule "the project's to set";
  - the cataloged text example.
- recs-receiving-code-review:
  - "explicit AGENTS.md violation";
  - the ADR-12 examples;
  - "human partner".
- recs-verification-before-completion:
  - `recs-db stale-citations`;
  - cataloged text;
  - the superpowers author's "24 failure memories".
- recs-finishing-a-development-branch:
  - never asks the record keeper to agree to the reification (`UC-197 §6`);
  - never keeps the version (`UC-172 §5`);
  - its worktree clean-up rule contradicts itself.
