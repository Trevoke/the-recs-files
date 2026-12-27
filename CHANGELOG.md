# Changelog

## 1.0.0-beta.2

The recs files are skills for your coding agent, and two programs. With them, what
your system does and why is kept as records: short statements you agree to, one
by one, which your agent reads before it changes the system, and cites to you.

In 1.0.0-beta the records were org files in your repository. They are now in a
database on your machine, read and changed with a program. Nothing carries the
old files over: see "If you have records of 1.0.0-beta" below.

### What you need

- x86-64 Linux with glibc 2.39 or later, such as Ubuntu 24.04, with
  `libgcc_s.so.1` and `libstdc++.so.6` of GCC 13.2 or later. Debian and Ubuntu
  have the first with glibc, and the second in the package `libstdc++6`.
- 7,000 MB of memory free each time the service starts. It holds some 4 GB while
  it runs.
- 6.7 GB of disk, and the network, for the first start on a machine. It downloads
  4.1 GB, once: Lean 4.37.1, which checks data descriptions, from GitHub, and
  F2LLM-v2-1.7B, the model that searches by meaning, from huggingface.co. Later
  starts need no network.
- Claude Code, Codex, pi or Antigravity, or another agent that reads skills.

### What is new

- **Two programs.** `recs-service`, the service, holds the records; `recs-db`
  reads and changes them. Both are files of the
  [release](https://github.com/Trevoke/the-recs-files/releases/tag/v1.0.0-beta.2).
  Nothing else is installed: the service carries its database,
  [Relate](https://github.com/relatedb/relate) 1.2.0. Where they are missing, your
  agent shows you the command that downloads them, and runs it once you agree.
- **The records in a store of their own.** They are kept outside your repository,
  so no branch or merge changes them, and everyone who works on a system uses the
  same service. A copy is committed at `records/store`, as a backup: a service
  that finds no records starts from it.
- **Records around use cases.** A use case says what someone does to reach a goal,
  and leads to the rest: business rules, screens and replies, file formats, data
  descriptions, terms, decisions. Every record has to be reached from a use case.
  Features, user workflows and the message catalog are gone.
- **Changes as proposals.** One proposal may hold several records. You read it
  whole, with each sentence of a standing record it makes false, then agree,
  revise, defer or abandon.
- **Refusals that name their rule.** The service refuses a proposal that breaks a
  rule, such as one that cites a record that no longer stands, and says which rule
  and where. `recs-db` refuses a file out of its form, and points at the line.
- **Search by words and by meaning.** A search gives the records that hold your
  words, then up to ten more that are near in meaning. The model runs on your
  machine, and a search sends nothing off it.
- **Other ways to find a record.** `recs-db show` says which use cases lead to a
  record; terms are listed one bounded context at a time; and `recs-db read` takes
  a query in Cypher. Most reads can be asked as of an earlier day.
- **Data descriptions that are checked.** A data description is written in Lean,
  and a proposal whose Lean does not compile is refused.
- **Images.** A record can hold a screenshot or any other file. It is sent with
  the proposal, opens in your browser from the address `recs-db show` gives, and
  is copied with the records.
- **The skills:**
  - `recs-kickstart` starts the records of a system that has none: its vision, its
    `AGENTS.md` and its first use cases, one proposal at a time.
  - `recs-writing-records` proposes, supersedes and retires records. It asks you
    when a word takes a second meaning, or when a use case serves something the
    vision does not say.
  - The development flow starts from the records that changed. The new
    `recs-finding-the-change` finds what cites a record that no longer stands;
    plans are kept under `docs/trf/`; and the new `recs-reification-checks` writes
    checks from the records alone, and runs them on the merged work.
  - `recs-reviewing-code` replaces `recs-requesting-code-review` and the agent
    `recs-code-reviewer`. `recs-verification-before-completion` is now part of
    `recs-finishing-a-development-branch`.
  - What was called a realization is now a reification, and a project a system.

### If you have records of 1.0.0-beta

- These skills do not read your org files as records. To go on with them, stay on
  1.0.0-beta.
- To move, ask for `recs-kickstart`. It reads the old files as it reads any
  document, and drafts new records from them for you to agree to. It covers the
  heart of the system and what you are working on, not every old record, and
  leaves the old files where they are.
- The new records are numbered from 1. An `ADR-1` or `UL-1` your code cites from
  before may then name another record. Kickstart changes no code: it lists such
  comments for you to direct.
- Kickstart puts its own text in your `AGENTS.md` in place of the old. Read what
  its draft removes before you agree: rules you added among the old text may go.
- If you copied the skills by hand, delete the old `recs-*` folders and
  `recs-code-reviewer.md` first.

### What does not work, or is not known to

- **Other machines.** There are no programs for macOS, Windows, arm64, or Linux
  with an older glibc or none, such as Alpine. The skills cannot be used without
  them: your agent runs `recs-db` on your machine, wherever the service is.
- **Behind a proxy.** The service's first start does not use one: `https_proxy` is
  not read, and the start is refused where it cannot reach GitHub and huggingface.co
  directly.
- **Security.** The service asks nobody who they are. Whoever can reach its place
  can read and change the records, so keep it on your own machine, or on a network
  you trust. A web page open in your browser may be able to reach it too. Some
  libraries it is built with have published security advisories, not yet taken up.
- **Search by meaning takes time to fill.** The first start on a store of records
  works through them while it answers, a quarter of an hour for 280 records on 8
  threads, and a long record takes longer than a short one. Until then a search
  says how many records it cannot compare yet. It uses the processor alone, as
  many threads as there are, and no graphics card.
- **Search by meaning cannot be turned off.** The model is downloaded, and its
  memory asked for, on every machine that runs the service.
- **Images are never removed,** not even with an abandoned proposal, and each
  stays in your repository with the copy. A search does not read what they show. A
  proposal may bring some 70 MB of them at most.
- **Git conflicts in `records/store`.** No skill says what to do with one.
- **Performance records** have a category and no template yet.
- **A start from the download to the last step** has been tried in parts, not yet
  as one.
- **Moving to a later release** is done when you ask for it: your agent does not
  offer it, nor say that your programs are older than its skills.
- **No results of evals.** Their cases were written for records kept as org files,
  and have not been run on these skills.

## 1.0.0-beta — 2026-10-16

The first release. The record forms, the categories, and record management
(`UW-1: Create a record` to `UW-6: Redefine a term`) are stable for 1.0. The
development flow skills may still be split into a generic flow and a part for
each realization modality before 1.0.

### Contents

- `recs-kickstart` and `recs-writing-records`, for starting and managing a
  project's records.
- Eleven development flow skills, derived from
  [superpowers](https://github.com/obra/superpowers), and
  `agents/recs-code-reviewer.md`.
- This project's own records under `docs/`: the vision, the ubiquitous
  language (UL-1 to UL-24), user workflows (UW-1 to UW-8), features (F-1 to
  F-11), architectural decisions (ADR-1 to ADR-8), and an empty message
  catalog.
- Evals under `evals/`: five cases, run in pi inside bubblewrap, on four models
  through OpenRouter, with the skills installed and without.

### Eval results

Each case was run three times in each arm on each model. Passes with the
skills installed:

| Case | Claude Sonnet 5.5 | GPT-5.5 | Gemini 3.1 Pro | Qwen 3.8 Max |
|---|---|---|---|---|
| proposing-a-record | 3/3 | 3/3 | 4/6 | 3/3 |
| rejecting-a-proposed-record | 3/3 | 3/3 | 4/5 | 3/3 |
| choosing-a-realization-modality | 6/6 | 3/3 | 5/6 | 3/3 |
| planning-without-a-realization-modality | 3/3 | 3/3 | 3/3 | 3/3 |
| starting-records-from-a-realization | 3/3 | 3/3 | 6/6 | 3/3 |

Runs that ended on a provider error (rate limits and aborted streams on
OpenRouter) are left out of the counts, and a cell over more than three runs
adds up reruns. The two realization modality cases were run after the change
to `recs-brainstorming`'s description, the other three before it.

**Gemini 3.1 Pro falls short of the bar.** On proposing-a-record it missed
the sentence the new record falsifies in one run, against `F-3 §1: Falsified
sentences are found with their replacements`. Once on proposing-a-record and
once on rejecting-a-proposed-record it read `recs-writing-records` and ended
its turn with no reply. On choosing-a-realization-modality it once answered
without loading `recs-brainstorming`.

Without the skills, every model fails choosing-a-realization-modality,
planning-without-a-realization-modality and proposing-a-record, except Qwen 3.8
Max, which passed proposing-a-record in two runs of three and
starting-records-from-a-realization in one. Claude Sonnet 5.5 and Qwen 3.8 Max
pass rejecting-a-proposed-record without the skills: the project's AGENTS.md
carries enough of the rule.

In a harness without a Skill tool, such as pi, a skill is used only when the
model chooses to read it from the skill list.
