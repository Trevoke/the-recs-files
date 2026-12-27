# Changelog

## 1.0.0-beta.2

The records are no longer org files in the repository. A system's records are
kept in a records store, a graph database, behind a service, and are read and
changed with a program, `recs-db`. Nothing carries the records of v1.0.0-beta
over: see "If you have records of v1.0.0-beta" below.

### The records

- A system has one service, whoever works on it, usually at
  `http://127.0.0.1:4790`; `docs/records-service.place` names another place. The
  service keeps the records store outside the repository, in a folder under
  `~/.local/share/the-recs-files/stores/` that `docs/records-store.name` names.
- Use cases (UC) stand at the center, and cite the other records: business rules
  (BR), user interfaces (UI), style guides (SG), I/O formats (IO), data
  descriptions (DD), performance records (PERF), architectural decisions (ADR),
  terms (UL) and bounded contexts (BC). Features, user workflows and the message
  catalog are gone. The vision is still a file, `docs/vision.org`.
- The records change through a proposal, which may hold several records. The
  service gives each record its identifier, and refuses a proposal that breaks
  one of the rules it holds; the records stand once the record keeper agrees.
- A copy of the records store is committed in the repository, at `records/store`,
  as a backup. A new service starts from it only where the records store is
  missing.

### The programs

`recs-db` and `recs-service`, the service, are files of the
[release](https://github.com/Trevoke/the-recs-files/releases/tag/v1.0.0-beta.2),
and are not in the skills' package. They run on x86-64 Linux with glibc 2.39 or
later and `libgcc_s.so.1`, and need nothing else installed: the service carries
its database, [Relate](https://github.com/relatedb/relate) 1.2.0. Where they are
missing, the agent shows you the command that downloads them, and runs it once
you agree.

### The skills

- `recs-kickstart` starts the records of a system that has none. It asks whether
  to start the service where none answers, then settles with you the vision, the
  system's `AGENTS.md`, and its first use cases, one proposal at a time.
- `recs-writing-records` proposes, supersedes and retires records through
  `recs-db`.
- The development flow starts from the records that changed: the new
  `recs-finding-the-change` finds them and each place that cites a withdrawn one;
  the plans, in epics, user stories and tasks, are kept under `docs/trf/`; and
  the new `recs-reification-checks` writes checks from the records alone, and
  runs them on the merged work.
- `recs-requesting-code-review` and the agent `recs-code-reviewer` are replaced by
  `recs-reviewing-code`. `recs-verification-before-completion` is gone: its checks
  are part of `recs-finishing-a-development-branch`.
- What was called a realization is now a reification, and a project a system.

### If you have records of v1.0.0-beta

- These skills do not read your org files as records. To go on with those as they
  are, stay on v1.0.0-beta.
- To move, ask for `recs-kickstart`. It reads the old files as it reads any docs,
  and draws new records from them, which you agree to one use case at a time. It
  covers the heart of the system and what you are working on, not every old
  record, and leaves the old files where they are.
- The new records are numbered from 1 again. An `ADR-1` or a `UL-1` that your code
  cites from before may then name another record. Kickstart changes no code: it
  lists such comments for you to direct.
- Kickstart puts its own text in your `AGENTS.md` in place of the old. Rules you
  added among the old text may go with it: read what its draft removes before you
  agree.
- If you copied the skills by hand, delete the old `recs-*` folders and
  `recs-code-reviewer.md` before you copy the new ones.

### What does not work, or is not known to

- There are no programs for macOS, Windows or arm64, and without them these
  skills cannot be used.
- A start of a system's records has been tried in parts, not yet from the download
  to the last step.
- Nothing moves a system to a later release: the agent offers the download only
  where a program is missing, and does not replace an older one.
- The service asks nobody who they are: whoever can reach its place can read and
  change the records.
- No skill says what to do where git finds a conflict in `records/store`.
- Nothing compiles the Lean code of a data description, and a performance record
  has no template yet.
- The evals have not been run on these skills, so there are no results here. Their
  cases were written for records kept as org files.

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
