# the-recs-files

The recs files are skills for your coding agent, and two programs. With them,
what your system does and why is kept as short records. You agree to each one,
and your agent reads them before it changes the system.

For example, in a lending library: "A loan renews twice." Ask for a third
renewal, and your agent shows you that record and asks whether it is to change.

**You need** x86-64 Linux with glibc 2.39 or later (Ubuntu 24.04, say), 7,000 MB
of memory free, and 8 GB of disk. It does not run on macOS, Windows or arm64.

[Install](#installing) · [What is new, and what does not work yet](CHANGELOG.md)

To install, go to [Installing](#installing). Most of the rest is for people who
work on the recs files themselves.

`docs/vision.org` says what the system is for and whom it serves: the record
keeper, the person or team whose job is to manage a system's records.

## The idea

A system keeps **records**: short statements of what it does and
why, each about one thing, with an identifier and a title that states its
substance. The records are the source of truth for the **reification**. In
this system the reification is skill text: the `recs-*` skills under
`skills/`, checked by the evals under `evals/`. The record keepers are the
source of truth for the records: a record changes only at their direction.

`AGENTS.md` says how an agent works with the records: how it cites them, how
it frames a question for the record keeper, and which comments code may hold.
Read it whole before you work on this repository. It is for work here. It is not
a set of rules for your own system: `recs-kickstart` writes your system's own
AGENTS.md.

## The record kinds

Each record belongs to one **category**, named by the prefix of its
identifier. A category's standing records are its **projection**. Use cases
are the hub; most other categories are spokes that a use case's steps cite.

| Prefix | Category |
|---|---|
| UC | Use case: what a person is trying to achieve, step by step, with extensions (Cockburn) |
| BR | Business rule: one rule and its examples (Wynne's example mapping) |
| DD | Data description |
| IO | Input/output format |
| UI | User interface: what the user is shown |
| SG | Style guide: a rule that UI records cite |
| PERF | Performance target on one use case |
| UL | Ubiquitous language: what a UL term means (Evans) |
| BC | Bounded context |
| ADR | Architectural decision: a pattern the codebase follows, and why (Nygard) |

The sources of these forms are in `docs/knowledge-base/`. To see what stands
now, once `recs-db` is built and the service runs, as below:

```sh
cd recs_db
./recs-db projection UC
./recs-db show UC-188
```

## The records store

The records live in a Relate store, a directory store and not a single `.rl`
file, outside the repository: in the folder that `docs/records-store.name` names
under `~/.local/share/the-recs-files/stores/`, or in the one `RECS_STORE` names
by its absolute path. The service makes its records store only in a folder that
is not there or is empty: a start is refused where the folder holds other files
and no records store, in one line that names the folder and says what to do, and
the folder is left as it was. The records are no longer org files under `docs/`.

The service answers at the usual place, `http://127.0.0.1:4790`, or, where
another is named for it, at the one the committed file
`docs/records-service.place` holds, on one line: `http://`, the name or the
IPv4 address of the machine the service runs on, `:` and a port, as in
`http://127.0.0.1:4800`. `RECS_PLACE`, in the same form, names the place for
one start, and the file is then not read. A start whose place is taken, by a
service already running or by anything else, is refused, in one line that
gives the place and says where to name another.

This system commits a copy of its records store at `records/store`, made with
`relate clone` while the service runs; `AGENTS.md` gives the command. A start
reads the copy only where the records store is missing: the copy then becomes the
records store, or, where the repository holds no copy, an empty one is made.
The images and other files the records point to are kept beside the records
store, in the folder named as it is with `.attachments` after it, and beside the
copy, in `records/store.attachments`, from where such a start takes them.
Where a records store is there, the service starts on it, as it is, and leaves
the copy as it was, whatever each holds.

- `service/` is the records service, in Elixir. It supervises `relate serve`
  from `.relate/bin/relate` as the one writer of the store, holds the write
  rules as Cypher files in `service/priv/rules/`, and serves HTTP at its place,
  the usual one being `http://127.0.0.1:4790`.
- `recs_db/` is the `recs-db` client. Run `./recs-db` from `recs_db/`; with
  no arguments it prints its usage. `mix escript.build`, run in `recs_db/`,
  makes the `./recs-db` that AGENTS.md runs. It asks at the service's place:
  the one `docs/records-service.place` holds in the git worktree it is run in,
  or, where there is no such file, the usual one. `--service` names another for
  one call, as in `./recs-db --service http://127.0.0.1:4900 proposals`, and the
  file is then not read. `recs-db` does not read `RECS_PLACE`: where the service was
  started with it, give each call `--service`.

`sh packaging/build-binary.sh FOLDER` puts in FOLDER the two binaries for x86-64
Linux, `recs-db-linux-amd64` and `recs-service-linux-amd64`, which run with no
Erlang installed. [Building the programs yourself](#building-the-programs-yourself) says what the build needs. The first
run of each unpacks it into a folder under
`~/.local/share/the-recs-files/binaries/`.

Built so, they carry the Erlang of your machine, and need its libraries. For
binaries that run on any x86-64 Linux with glibc 2.39 or later, `libgcc_s.so.1`,
and `libstdc++.so.6` of GCC 13.2 or later:

1. `sh packaging/build-erlang.sh .erlang` builds Erlang/OTP 28.5.0.11 in the
   folder `.erlang`, which git ignores. It needs podman and the network, takes a
   minute or two and 169 MB, and is run once: the folder may be of another
   worktree.
2. `sh packaging/build-binary.sh FOLDER .erlang` builds the binaries with it, and
   the library that runs the model in a container, with podman and the network;
   it puts in each, in the folder `licenses/` it unpacks, the licenses of what it
   holds.
3. `sh packaging/test-binary.sh FOLDER` runs both in a container of Ubuntu 24.04
   with no Erlang and no network, and says what it found. It needs 7,000 MB of
   memory free, as each start does.

It is Relate and what runs the model, in the service's, that need
`libgcc_s.so.1`, and the latter `libstdc++.so.6`. Debian and Ubuntu install
`libgcc_s.so.1` with glibc, and `libstdc++.so.6` as `libstdc++6`.

`recs-service`, run in a git worktree of a system's repository, is that system's
records service. It carries Relate, with its license and notices, which are in
`packaging/relate/`, and each start puts Relate at
`~/.local/share/the-recs-files/bin/relate`, for `relate clone`. A SIGTERM or
Ctrl-C stops it.

The service compiles data descriptions with Lean 4.37.1, which its binary does
not carry. The first start on a machine downloads it from its release on GitHub,
says so, and answers once it has it: 661 MB to download, in
`~/.local/share/the-recs-files/lean-4.37.1/`. While it unpacks it, it needs 4 GB
of disk and half a gigabyte of memory. A start that cannot download it is
refused, and says why. Later starts, and those of another system's service, find
it there and need no network. `RECS_LEAN_BIN` names a `lean` program to use in
its place, and no Lean is then downloaded.

A search also gives the records nearest in meaning, which the service finds with
the model F2LLM-v2-1.7B, on the machine's processor:

- Its first start on a machine downloads the model too, from huggingface.co, says
  so, and answers once it has it: 3,450 MB to download, in
  `~/.local/share/the-recs-files/F2LLM-v2-1.7B-c5650fe0573b810008b5fbf79f51ff9bfa1f2e83/`.
  With Lean it takes 7.0 GB on disk.
- A start needs 7,000 MB of memory free, and is refused, before it downloads
  anything, where less is. The service holds some 4.5 GB while it runs.
- Each start takes some seconds more, to load it, and says so first.
- The first start on a records store with no vectors makes one for each standing
  record while it answers: a quarter of an hour for 278 records on 8 threads. Until
  then a search says how many cannot be compared yet. They are kept in the records
  store, and so in its copy.
- The model takes as many threads as the machine gives it: `nice -n 19 taskset -c
  0-7 recs-service` holds the service to eight, and behind other programs.

Running the service with `mix` from this repository is for working on the recs
files themselves. It reads this clone's `docs/records-store.name`, so it serves
the recs files' own records. For your own system, run `recs-service` in your own
repository.

To run the service from this repository, run `mix deps.get` in `service/` first, and
again where `service/mix.lock` has changed. The first start after that compiles
the libraries, which takes a minute or two and a C++ compiler, and downloads XLA,
157 MB, into `~/.cache/xla`, and the tokenizers library, from GitHub.

Start the service from `service/` with the command in `AGENTS.md`, which writes
what the service says, a refused start's line included, to `recs-service.log`
in `$TMPDIR`, or in `/tmp` where that is not set. Once it answers, it says
so there, and where: "the service answers at http://127.0.0.1:4790".

`recs-db` reads with `show`, `search`, `uses`, `cites`, `cited-by`,
`lineage`, `projection`, `context`, `since`, `proposals`, `proposal`, and `read`,
which takes a query in Cypher and finds the standing records alone. It writes
with `propose`, `revise`, `accept`, `abandon` and `retire`. It
checks with `check form FILE`, `check citations`, `check compile` and
`check copy`.

## Changing the records

A record change is a proposal, numbered `TRF-n`. In outline:

1. The agent drafts a proposal file under `rework-material/drafts/` and runs
   `./recs-db check form FILE` as a dry run.
2. The proposal file is committed alone, then sent with `./recs-db propose`.
3. The agent shows the record keeper the proposal, with each sentence it
   invalidates and the wording that replaces it.
4. Once the record keeper agrees, `./recs-db accept TRF-n` accepts it, and a new
   copy of the records store is committed, alone.

The records that govern this are the use cases, starting from
`UC-188: Change the standing records`, with `UC-283: Create a proposal`,
`UC-314: Send a proposal` and `UC-311: Agree to a proposal`. Read them with
`./recs-db show`; a use case whose steps rest on business rules names them.

## The skills

- `recs-kickstart`: start here in a system that keeps no records yet. It
  writes a first slice of records with the record keeper's agreement, and the
  system's AGENTS.md from `skills/recs-kickstart/agents-seed.md`.
- `recs-writing-records`: proposes, supersedes and retires records, UL terms among
  them, at the record keeper's direction.
- `recs-brainstorming`, `recs-finding-the-change`,
  `recs-writing-plans`, `recs-executing-plans`,
  `recs-subagent-driven-development`, `recs-test-driven-development`,
  `recs-systematic-debugging`, `recs-reviewing-code`, `recs-reification-checks`,
  `recs-receiving-code-review`, `recs-using-git-worktrees`,
  `recs-finishing-a-development-branch`: the
  development flow, from brainstorming to a reification of the records.

The skills are generic: a system's own facts live in its AGENTS.md.

`workflows/skills-realization/` holds the `recs-skills-*` flow for changing
this system's own skill text; its README says how to set it up.

## Installing

The recs files come in two parts. The skills are a package for your agent. Two
programs, `recs-db` and `recs-service`, store your records and read them. Install
the skills first. Your agent then shows you the command that downloads the
programs, and runs it once you agree.

You need:

- x86-64 Linux with glibc 2.39 or later, such as Ubuntu 24.04, with
  `libgcc_s.so.1` and `libstdc++.so.6` of GCC 13.2 or later. There are no
  programs for other machines.
- 7,000 MB of memory free each time the service starts.
- 8 GB of disk, and the network for the first start.

| Your agent | Install |
|---|---|
| Claude Code | `claude plugin marketplace add the-recs-files/the-recs-files-claude`, then `claude plugin install recs-files@the-recs-files` |
| Codex | `codex plugin marketplace add the-recs-files/the-recs-files-codex`, then `codex plugin add recs-files@the-recs-files` |
| pi | `pi install git:github.com/the-recs-files/the-recs-files-pi@v1.0.0-beta.2`, which needs `npm` on your `PATH` |
| Antigravity | `agy plugin install https://github.com/the-recs-files/the-recs-files-agy` |

With another agent that reads skills, copy (or link) each folder `skills/recs-*`
into the directory it reads skills from.

Then open your system's repository and ask for `recs-kickstart`. The service's
first start downloads two more things it needs: see
[The records store](#the-records-store). With Codex, first put the network
setting of the [changelog](CHANGELOG.md) in place, and start a new session.

`packaging/build.mjs` builds the packages, and pushing a `v*` tag publishes them,
once the release of that tag is made.

### Downloading the programs yourself

Your agent normally does this. To do it by hand:

1. Download `recs-db-linux-amd64`, `recs-service-linux-amd64` and `SHA256SUMS`
   from the
   [v1.0.0-beta.2 release](https://github.com/the-recs-files/the-recs-files/releases/tag/v1.0.0-beta.2)
   into one new folder.
2. In that folder, run `sha256sum --check SHA256SUMS`. It says `OK` for each
   program that arrived whole. If it does not say so for both, use neither, and
   download them again.
3. Put both in a folder on your `PATH`, such as `~/.local/bin`:

   ```sh
   mkdir -p ~/.local/bin
   install -m 755 recs-db-linux-amd64 ~/.local/bin/recs-db
   install -m 755 recs-service-linux-amd64 ~/.local/bin/recs-service
   ```

### Building the programs yourself

You only need this if you want the programs built from your own copy of the code.
Clone this repository into a folder outside your system's repository. Run these
steps from the root of the clone.

1. Get what the build needs, in this order:
   - x86-64 Linux.
   - Elixir 1.19 with Erlang/OTP 28.
   - A C++ compiler and `make`.
   - The service's libraries: run `mix deps.get` in `service/`. Where Mix has no
     Hex or rebar yet, run `mix local.hex --force` and `mix local.rebar --force`
     first.
   - Relate 1.2.0, at `.relate/bin/relate`. This fetches it and checks it against
     `packaging/relate/SHA256SUMS`:

     ```sh
     version=$(sed -n 's/^# relate-release-version: //p' packaging/relate/SHA256SUMS) &&
     mkdir -p .relate/bin &&
     curl -fsSL -o .relate/bin/relate-linux-amd64 "https://github.com/relatedb/relate/releases/download/$version/relate-linux-amd64" &&
     (cd .relate/bin && sha256sum --check --ignore-missing ../../packaging/relate/SHA256SUMS) &&
     mv .relate/bin/relate-linux-amd64 .relate/bin/relate &&
     chmod 755 .relate/bin/relate
     ```

     If you have Relate 1.2.0 already, set `RECS_RELATE_BIN` to its path instead.
2. Build the two programs, into a folder you choose:
   `sh packaging/build-binary.sh FOLDER`. The first build needs the network: it
   downloads XLA (157 MB) and the tokenizers library from GitHub.
3. Put them on your PATH as `recs-db` and `recs-service`, for example:

   ```sh
   mkdir -p ~/.local/bin &&
   install -m 755 FOLDER/recs-db-linux-amd64 ~/.local/bin/recs-db &&
   install -m 755 FOLDER/recs-service-linux-amd64 ~/.local/bin/recs-service
   ```

`recs-kickstart` uses the programs it finds on your `PATH`. It offers to download
them only where `recs-db` is missing.

### Tell us how it went

What worked, what did not, and which agent were you using? Please
[open an issue on GitHub](https://github.com/the-recs-files/the-recs-files/issues).

## Other directories

- `rework.org`: the record keeper's rulings for the ongoing rework.
- `docs/knowledge-base/`: what the system has established about its sources
  and its tools, each entry with where it came from.
- `CONTRIBUTING.md`: writing and testing a skill, running the evals, and
  releasing.

## Tests

```sh
(cd recs_db && mix test)
(cd service && RECS_RELATE_BIN=$PWD/../.relate/bin/relate RECS_LEAN_BIN=/path/to/lean ./test.sh)
```

`service/test.sh` runs the whole suite of `service/` in four parts side by side,
each with a network, processes and a folder for temporary files of its own, by
`unshare`, so it runs on Linux alone, where a user may make namespaces; where
namespaces are not allowed, plain `mix test` in `service/` still runs the whole
suite, only slower. It ends with each part's count of tests, and where a part
fails, ends 1 and prints all that part wrote; `mix test --failed` then runs what
failed in any part. Each argument given to it goes to every part's `mix test`, so
to run some of the tests, run `mix test` in `service/` with their files.

`RECS_LEAN_BIN` names the `lean` program of Lean 4.37.1. Without it, the tests look
for the one the service downloads; they download none, and those that compile a
data description fail where it is not there.

The tests of `service/` use a model of a few numbers in place of F2LLM-v2-1.7B,
and compile no XLA. Those marked `:binary` run the service's binary, where
`RECS_SERVICE_BINARY` names it by its absolute path; the one marked `:model` runs
it with the model itself, where `RECS_TEST_MODEL` names its folder too, and takes
some minutes:

```sh
(cd service && RECS_SERVICE_BINARY=/path/to/recs-service-linux-amd64 RECS_TEST_MODEL=/path/to/F2LLM-v2-1.7B-c5650fe0573b810008b5fbf79f51ff9bfa1f2e83 mix test --only model)
```

The evals are in `CONTRIBUTING.md`.

## License

Once a program has run, the licenses and notices of what it is built from are in
`licenses/`, and Relate's in `relate/`, in its folder under
`~/.local/share/the-recs-files/binaries/`.

MIT; see `LICENSE`. The development flow skills are derived from
[superpowers](https://github.com/obra/superpowers) by Jesse Vincent, also MIT.
