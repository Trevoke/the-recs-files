# Changelog

## 1.0.0-beta.2

The recs files are skills for your coding agent, and two programs. With them, what
your system does and why is kept as short records. You agree to each one, and your
agent reads them before it changes the system, and cites them to you.

In 1.0.0-beta the records were org files in your repository. They are now in a
database, read and changed with a program. Nothing carries the old files over: see
"If you have records of 1.0.0-beta" below.

### What you need

- x86-64 Linux with glibc 2.39 or later, such as Ubuntu 24.04, with
  `libgcc_s.so.1` and `libstdc++.so.6` of GCC 13.2 or later. Debian and Ubuntu
  have the first with glibc, and the second in the package `libstdc++6`.
- 7,000 MB of memory free each time the service starts: `free -m` shows it, under
  "available". The service holds some 4 GB while it runs.
- 8 GB of disk, and the network. The two programs are 141 MB to download. The
  first start on a machine then downloads 4.1 GB, once: Lean 4.37.1, which checks
  the records that describe data, and F2LLM-v2-1.7B, the model that searches by
  meaning. Later starts need no network.
- Claude Code, Codex, pi or Antigravity, or another agent that reads skills.

The service runs in a terminal of yours until you press Ctrl-C, and you start it
again after the machine restarts. At its first start it says what it downloads, and
then nothing until that is done: some ten minutes at 50 megabits a second. A
download that is stopped starts from the beginning. It is ready when it says
"Running" and `127.0.0.1:4790`, within half a minute or so of the last download, or
of a later start.

**With Codex,** the commands your agent runs cannot reach the service, even on
`127.0.0.1`, unless you let them each time it asks, or put this in
`~/.codex/config.toml`, which lets them reach the whole network:

```toml
[sandbox_workspace_write]
network_access = true
```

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
  and leads to the rest: business rules, screens and replies, file formats, what
  data is made of, what words mean, decisions. Every record has to be reached from
  a use case. Features, user workflows and the message catalog are gone.
- **Changes as proposals.** One proposal may hold several records. You read it
  whole, with each sentence it makes false in a record you agreed to before, then
  agree, revise, defer or abandon.
- **Refusals that name their rule.** The service refuses a proposal that breaks a
  rule, such as one that cites a record since replaced, and says which rule and
  where. `recs-db` refuses a file that is not written as it should be, and points
  at the line.
- **Search by words and by meaning.** A search gives the records that hold your
  words, then up to ten more that are near in meaning. The model runs on the
  service's machine, and a search sends nothing off it.
- **Other ways to find a record.** `recs-db show` says which use cases lead to a
  record; the words you defined are listed by the part of the business they belong
  to; and `recs-db read` takes a query in Cypher, a language for asking graph
  databases, one at a time and for a minute at most. Most reads can be asked as of
  an earlier day.
- **Descriptions of data that are checked.** A data description is a record that
  says what parts a thing has and what each may hold. It is written in Lean, a
  language a program can check, and one that does not compile is refused.
- **Images.** A record can hold a screenshot or any other file. It is sent with
  the proposal, opens in your browser from the address `recs-db show` gives, and
  is copied with the records.
- **The skills:**
  - `recs-kickstart` starts the records of a system that has none: its vision, its
    `AGENTS.md` and its first use cases, one proposal at a time.
  - `recs-writing-records` proposes, replaces and retires records. It asks you
    when a word takes a second meaning, or when a use case serves something the
    vision does not say.
  - The development flow starts from the records that changed. The new
    `recs-finding-the-change` finds what still cites a record that was replaced;
    plans are kept under `docs/trf/`; and the new `recs-reification-checks` writes
    checks from the records alone, and runs them on the merged work.
  - `recs-reviewing-code` replaces `recs-requesting-code-review` and the agent
    `recs-code-reviewer`. `recs-verification-before-completion` is now part of
    `recs-finishing-a-development-branch`.

### If you have records of 1.0.0-beta

- **To stay,** run `git checkout v1.0.0-beta` in your clone of the recs files, and
  do not pull. 1.0.0-beta needs no program, and runs wherever your agent does. The
  new skills do not read your org files as records, and do not work with the old
  `AGENTS.md`.
- **To move,** first delete the old `recs-*` folders and `recs-code-reviewer.md`
  from where your agent reads them, or the links to them. Then install the new
  skills, and ask for `recs-kickstart`.
- Kickstart takes your old vision as the draft of the new one. It reads the other
  old files as it reads any document, and drafts new records from them for you to
  agree to: the heart of the system and what you are working on, not every old
  record.
- Your `AGENTS.md` holds the text of 1.0.0-beta. See in kickstart's draft that the
  old text goes, and that the rules you added stay.
- The new records are numbered from 1. An `ADR-1` or `UL-1` your code cites from
  before may then name another record. Kickstart changes no code: it lists such
  comments for you to direct.
- Kickstart leaves the old files where they are. Delete or move them once the new
  records hold what you need of them, so that your agent does not read both.
- What was called a realization is now a reification: what is built from the
  records, such as code. A project is now a system.

### What does not work, or is not known to

- **Other machines.** There are no programs for macOS, Windows, arm64, or Linux
  with an older glibc or none, such as Alpine. Windows with WSL 2 has not been
  tried. The skills cannot be used without the programs: your agent runs `recs-db`
  on your machine, wherever the service is.
- **Security.** The service asks nobody who they are. Whoever can reach its place
  can read and change the records, so keep it on your own machine, or on a network
  you trust. A web page open in your browser may be able to reach it too. Some
  libraries it is built with have published security advisories, not yet taken up.
- **A second system on one machine** needs a place of its own: `recs-kickstart`
  stops where it finds another system's records, and says how to name one, such as
  `http://127.0.0.1:4800`. Each service holds some 4 GB, and needs 7,000 MB free to
  start, so a laptop of 16 GB runs one at a time.
- **Behind a proxy.** The service's first start does not use one: `https_proxy` is
  not read, and the start is refused where it cannot reach GitHub and huggingface.co
  directly.
- **Search by meaning** cannot be turned off, so every machine that runs the
  service needs the memory and the download. It uses the processor alone. The first
  start on records that were never searched so works through them while it answers,
  a quarter of an hour for 280 records on 8 threads, and a search says how many are
  left. This does not touch new records: the newest is always done first.
- **Images are never removed,** not even with an abandoned proposal, and each
  stays in your repository with the copy. A search does not read what they show. A
  proposal may bring some 70 MB of them at most.
- **Performance records,** which say how long a use case may take, have no template
  yet.
- **Starting a system's records.** One start has been walked through, to the first
  use case agreed to, with the downloads already made.
- **Moving to a later release** is done when you ask for it: your agent does not
  offer it, nor say that your programs are older than its skills.
- **The skills have not been measured.** The tests that run them with real agents
  (evals) were written for records kept as org files, so there are no results here.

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
