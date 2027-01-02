# Changelog

## 1.0.0-beta.2 — 2027-01-01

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
   pi's install needs `npm` on your `PATH`, which some packages of pi, such as
   Arch's, do not bring.
   With Codex, do "With Codex" below before step 3.
3. Open your system's repository and ask for `recs-kickstart`. Your agent shows
   you the command that downloads the two programs, and runs it once you agree.
   It puts them in `~/.local/bin`. Where that folder is not on your `PATH`, it
   stops there: log in again, restart your agent, and ask again.
4. Your agent then reads your repository and asks you a question or two. After
   that it gives you the command that starts the service. Run it in a terminal of
   your own, and leave it running. The first start is silent for minutes at a
   time while it downloads, and does not say how far it is: some ten minutes in
   all at 50 megabits a second. A download that is stopped starts from the
   beginning.

### What you need

- x86-64 Linux with glibc 2.39 or later, such as Ubuntu 24.04, with
  `libgcc_s.so.1`, and `libstdc++.so.6` of GCC 13.2 or later.
- 7,000 MB of memory free each time the service starts: `free -m` shows it, under
  "available". The service holds some 4.5 GB while it runs.
- 8 GB of disk, and the network. The two programs are 141 MB to download. The
  first start on a machine then downloads 4.1 GB, once: Lean 4.37.1, which checks
  the records that describe data, and F2LLM-v2-1.7B, the model that searches by
  meaning. Later starts need no network.
- Claude Code, Codex, pi or Antigravity, or another agent that reads skills.

The service runs until you press Ctrl-C, and you start it again after the machine
restarts. It is ready when it says "the service answers at
http://127.0.0.1:4790".

**With Codex,** do this before you ask for `recs-kickstart`. Put this in
`~/.codex/config.toml`, then start a new session: one already begun, even one you
resume, does not pick it up.

```toml
[sandbox_workspace_write]
network_access = true
```

It lets the commands your agent runs reach the whole network. Without it,
`recs-db` says "cannot reach the service at http://127.0.0.1:4790: not owner".
With or without it, approve two things when Codex asks. The first run of each
program unpacks it under `~/.local/share`, which Codex keeps read-only ("could
not be unpacked … Read-only file system"). So is `.git`, which each commit writes
to.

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
  records, and says how to name one. Each service holds some 4.5 GB and needs 7,000
  MB free to start, so a laptop with 16 GB runs one at a time.
- **Behind a proxy.** The first start does not use one: it does not read
  `https_proxy`, and stops where it cannot reach GitHub and huggingface.co
  directly.
- **Search by meaning** cannot be turned off, so every machine that runs the
  service needs the memory and the download. Records it has not prepared for
  search are worked through while it runs: a quarter of an hour for 280 records.
- **Antigravity** has been tried only as far as installing. By its documentation,
  its sandbox runs commands without the network, so `recs-db` may say that it
  cannot reach the service. To update the package, run the install command again.
- **pi** has been tried with one local model alone. It has no subagents of its
  own, so the steps of the skills that ask for them can be slow there.
- **Images are never removed** from your repository's copy of the records, even
  when you drop the change that brought them.

### If you used 1.0.0-beta

Your records are of the older kind: org files in your repository. This release
does not convert them. Until you bring an old record over, your agent does not
know its rule: the skills search the new records alone.

- **To stay on 1.0.0-beta,** do not update. If you copied the skills, or
  installed the Claude Code or pi package, nothing changes until you do. If you
  linked them to a clone, run `git checkout v1.0.0-beta` there. Do not mix the new
  skills with your old `AGENTS.md`.
- **Codex updates its package by itself** when it starts, so you may have the new
  skills already. To stay, remove the package as below, then run
  `codex plugin marketplace add the-recs-files/the-recs-files-codex --ref v1.0.0-beta`
  and `codex plugin add recs-files@the-recs-files`.
- **To move,** first remove the old skills, then install the new ones.
  - Claude Code: `claude plugin marketplace remove the-recs-files`, which also
    uninstalls the plugin.
  - Codex: `codex plugin remove recs-files@the-recs-files`, then
    `codex plugin marketplace remove the-recs-files`.
  - pi: `pi remove git:github.com/Trevoke/the-recs-files-pi`.
  - Antigravity: nothing to remove, as installing the new package replaces the
    old one.
  - Copied or linked: delete the `recs-*` folders and `recs-code-reviewer.md`.
- **In your `AGENTS.md`,** take out the recs files' old text, as kickstart keeps
  what the file holds and adds the new text. Keep the rules you added, and what
  was filled in about your system, such as what is built from the records and how
  tests run in a worktree. This shows how your file differs from
  [the one we started it from](https://github.com/the-recs-files/the-recs-files/blob/v1.0.0-beta/skills/recs-kickstart/agents-seed.md);
  the lines marked `>` are only in yours:

  ```sh
  curl -fsSL https://raw.githubusercontent.com/the-recs-files/the-recs-files/v1.0.0-beta/skills/recs-kickstart/agents-seed.md | diff - AGENTS.md
  ```

  Commit the result before you ask for `recs-kickstart`.
- **List your old numbers** before you start, and keep the list:

  ```sh
  git grep -nwE '(UL|ADR|UW|F|MSG)-[0-9]+' -- ':!docs'
  ```

  The new records are numbered from 1, so an `ADR-1` in your code may now name
  another record. Where the number and the title do not both match a new record,
  the comment is an old one. Kickstart changes no code.

What kickstart does with your old files:

- It offers your old `docs/vision.org` as the draft of the new vision. The vision
  now has three parts: what the system is for, whom it serves, and which needs it
  meets. Compare what your agent shows with your old file before you agree, as a
  sentence can be left out.
- It reads your other old files as it reads any document, and drafts new records
  from them for you to agree to. It starts with the heart of your system and what
  you are working on. It does not bring over every old record.
- It writes the new vision over `docs/vision.org`, and adds its text to
  `AGENTS.md`, once you agree to each. It leaves your other old files alone.

Once the new records hold what you need, delete these, so that your agent does
not read both: the folders `docs/features`, `docs/user-workflows`,
`docs/ubiquitous-language` and `docs/architectural-decisions`, each with its
`.org` file, and `docs/message-catalog.org`. Keep `docs/knowledge-base/` and
`docs/vision.org`.

### What changed since 1.0.0-beta

- **Where records live.** They were org files in your repository. Now they are in a
  database outside it, which `recs-service` holds and `recs-db` reads and changes.
  Switching branches does not change them, and everyone who works on a system uses
  the same service. A copy is committed at `records/store`, as a backup: a service
  that finds no records starts from it.
- **The kinds of record.** User workflows, features and the message catalog are
  gone. There are now these, and every record is reached from a use case:
  - use cases: what someone does to reach a goal
  - business rules
  - screens, replies and style guides
  - file formats and data descriptions, which are written in Lean and checked
  - speed targets
  - words, and the parts of the business they belong to
  - decisions
- **How records change.** Every change is now a proposal, which may hold several
  records. You read it whole, and it shows which sentences in your existing records
  would no longer be true. Then you agree, revise, put it off or drop it. A record
  is no longer edited in place: any change, a renamed word included, makes a new
  record that takes its place, and the old one is kept.
- **The skills.** `recs-finding-the-change` and `recs-reification-checks` are new
  ("reification" is what was called realization: what is built from the records,
  such as code). `recs-reviewing-code` replaces `recs-requesting-code-review` and
  the reviewer agent. `recs-verification-before-completion` is now part of
  `recs-finishing-a-development-branch`. A project is now called a system.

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
