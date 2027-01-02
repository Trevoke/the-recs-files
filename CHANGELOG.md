# Changelog

## 1.0.0-beta.2

You get skills for your coding agent, and two programs. With them, you write down
what your system does and why, in short numbered notes called records. Your agent
drafts them, and none counts until you agree to it. Before your agent changes your
system, it reads the records that matter and tells you which.

**If you used 1.0.0-beta,** read "If you used 1.0.0-beta" below before you install
anything.

### What to do first

1. Check that your machine can run it: see "What you need".
2. Install the package for your agent. For Claude Code:
   `claude plugin marketplace add the-recs-files/the-recs-files-claude`, then
   `claude plugin install recs-files@the-recs-files`. For Codex, pi or
   Antigravity, see
   [Installing](https://github.com/the-recs-files/the-recs-files#installing).
3. Open your system's repository and ask for `recs-kickstart`. Your agent shows
   you the command that downloads the two programs, and runs it once you agree.
4. Your agent then gives you the command that starts the service. Run it in a
   terminal of your own, and leave it running.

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

The service runs until you press Ctrl-C, and you start it again after the machine
restarts. It says what it downloads before it does, then nothing until that is
done: some ten minutes at 50 megabits a second. A download that is stopped starts
from the beginning. It then says that it is loading the model. It is ready when it
says "the service answers at http://127.0.0.1:4790".

**With Codex,** the commands your agent runs cannot reach the service, even on
`127.0.0.1`, unless you let them each time it asks, or put this in
`~/.codex/config.toml`, which lets them reach the whole network:

```toml
[sandbox_workspace_write]
network_access = true
```

### What does not work yet, or has not been tried

- **Other machines.** There are no programs for macOS, Windows, arm64, or Linux
  with an older glibc or none, such as Alpine. Windows with WSL 2 has not been
  tried. The skills cannot be used without the programs: your agent runs `recs-db`
  on your machine, wherever the service is.
- **No login.** The service asks nobody who they are. Whoever can reach it can read
  and change your records, so keep it on your own machine, or on a network you
  trust. A web page open in your browser may be able to reach it too.
- **A second system on one machine** needs an address of its own, such as
  `http://127.0.0.1:4800`: `recs-kickstart` stops where it finds another system's
  records, and says how to name one. Each service holds some 4 GB and needs 7,000
  MB free to start, so a laptop with 16 GB runs one at a time.
- **Behind a proxy.** The first start does not use one: it does not read
  `https_proxy`, and stops where it cannot reach GitHub and huggingface.co
  directly.
- **Search by meaning** cannot be turned off, so every machine that runs the
  service needs the memory and the download. It uses the processor alone. The first
  time the service meets records it has not prepared for search, it works through
  them while it runs, a quarter of an hour for 280 records on 8 threads, and a
  search says how many are left. New records are done first.
- **Images are never removed,** not even when you abandon the change that brought
  them, and each stays in your repository with the copy of your records. A search
  does not read what they show. One change may bring some 70 MB of them at most.

### If you used 1.0.0-beta

Your records are of the older kind: org files in your repository. This release
does not convert them, and its skills do not treat them as records.

- **To stay on 1.0.0-beta,** run `git checkout v1.0.0-beta` in your clone of the
  recs files, and do not pull. It needs no program, and runs wherever your agent
  does. The new skills do not work with its `AGENTS.md`.
- **To move,** first delete the old `recs-*` folders and `recs-code-reviewer.md`
  from where your agent reads them, or the links to them. Take the recs files' old
  text out of your `AGENTS.md`, and keep the rules you added: kickstart keeps what
  the file holds and adds the new text. Then install the new package, and ask for
  `recs-kickstart`.

What kickstart does with your old files:

- It offers your old `docs/vision.org` as the draft of the new vision.
- It reads your other old files as it reads any document, and drafts new records
  from them for you to agree to. It starts with the heart of your system and what
  you are working on. It does not bring over every old record.
- It leaves the old files where they are. Delete or move them once the new records
  hold what you need, so that your agent does not read both.

The new records are numbered from 1. So an `ADR-1` or `UL-1` that your code cites
may now name another record. Kickstart changes no code. It lists the comments that
disagree with a record or point at none, for you to decide about, but check old
numbers yourself.

### What changed since 1.0.0-beta

- **Where records live.** They were org files in your repository. Now they are in a
  database outside it, which `recs-service` holds and `recs-db` reads and changes.
  Switching branches does not change them, and everyone who works on a system uses
  the same service. A copy is committed at `records/store`, as a backup: a service
  that finds no records starts from it.
- **What a record is about.** User workflows, features and the message catalog are
  gone. A use case now says what someone does to reach a goal, and leads to the
  rest: business rules, screens and replies, style guides, file formats, what data
  is made of, speed targets, words and the parts of the business they belong to,
  and decisions. Every record is reached from a use case. 1.0.0-beta said its
  record forms and categories would stay for 1.0. They did not.
- **How records change.** Every change is now a proposal, which may hold several
  records. You read it whole, with each sentence it makes false in a record you
  agreed to, then agree, revise, put it off or drop it. A record's wording is no
  longer fixed in place: any change makes a new record that takes its place, and
  the old one is kept. A renamed or redefined word is such a change.
- **Refusals say why.** The service refuses a change that breaks a rule, such as
  one that cites a record since replaced, and says which rule and where. `recs-db`
  refuses a file that is not written as it should be, and points at the line.
- **Finding records.** A search gives the records that hold your words, then up to
  ten that are close in meaning. The model runs on the service's machine, and a
  search sends nothing off it. You can also ask which use cases lead to a record,
  what changed between two days, and how things stood on an earlier day.
- **New kinds of content.** A data description says what parts a thing has and what
  each may hold. It is written in Lean, a language a program can check, and one
  that does not compile is refused. A record can also hold a screenshot or other
  file.
- **The skills.** Your records now start with their vision, your `AGENTS.md` and
  first use cases, one proposal at a time. `recs-finding-the-change` is new: it
  finds what still cites a replaced record. `recs-reification-checks` is new: it
  writes checks from the records alone and runs them on the finished work.
  `recs-reviewing-code` replaces `recs-requesting-code-review` and the reviewer
  agent. `recs-verification-before-completion` is now part of
  `recs-finishing-a-development-branch`. Plans are kept under `docs/trf/`.
- **Words.** A realization is now called a reification: what is built from the
  records, such as code. A project is now a system.

### Tell us how it went

What worked, what did not, and which agent were you using? Please
[open an issue on GitHub](https://github.com/the-recs-files/the-recs-files/issues).
We want to make each package better, and need to know what goes wrong in each.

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
