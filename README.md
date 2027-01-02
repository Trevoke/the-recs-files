# the-recs-files

Skills for working with an AI agent on a codebase whose records are the
source of truth.

`docs/vision.org` says what the system is for and whom it serves: the record
keeper, the person or team whose job is to manage a system's records.

> **Rework in progress:** `rework.org` holds the record keeper's rulings for it.

To set this up for your own system, see [Installing](#installing).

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
now:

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
Erlang installed. [Installing](#installing) says what the build needs. The first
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
says so, and answers once it has it: 661 MB to download, and 3.3 GB on disk, in
`~/.local/share/the-recs-files/lean-4.37.1/`. While it unpacks it, it needs 4 GB
of disk and half a gigabyte of memory. A start that cannot download it is
refused, and says why. Later starts, and those of another system's service, find
it there and need no network. `RECS_LEAN_BIN` names a `lean` program to use in
its place, and no Lean is then downloaded.

A search also gives the records nearest in meaning, which the service finds with
the model F2LLM-v2-1.7B, on the machine's processor:

- Its first start on a machine downloads the model too, from huggingface.co, says
  so, and answers once it has it: 3,450 MB to download, and as much on disk, in
  `~/.local/share/the-recs-files/F2LLM-v2-1.7B-c5650fe0573b810008b5fbf79f51ff9bfa1f2e83/`.
- A start needs 7,000 MB of memory free, and is refused, before it downloads
  anything, where less is. The service holds some 4 GB while it runs.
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
162 MB, into `~/.cache/xla`, and the tokenizers library, from GitHub.

Start the service from `service/` with the command in `AGENTS.md`, which writes
what the service says, a refused start's line included, to `recs-service.log`
in `$TMPDIR`, or in `/tmp` where that is not set. Once it answers, it says
so there, and where: "the service answers at http://127.0.0.1:4790".

`recs-db` reads with `show`, `search`, `uses`, `cites`, `cited-by`,
`lineage`, `projection`, `context`, `proposals`, `proposal`, and `read`, which
takes a query in Cypher and finds the standing records alone. It writes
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
4. Once the record keeper agrees, `./recs-db accept TRF-n` accepts it, in a
   commit of its own.

The records that govern this are the use cases, starting from
`UC-188: Change the standing records`, with `UC-283: Create a proposal`,
`UC-314: Send a proposal` and `UC-311: Agree to a proposal`. Read them with
`./recs-db show`; a use case whose steps rest on business rules names them.

## The skills

- `recs-kickstart`: start here in an existing system. It writes a first
  slice of records with the record keeper's agreement, and the system's
  AGENTS.md from `skills/recs-kickstart/agents-seed.md`.
- `recs-writing-records`: creates, supersedes and retires a record, and
  sweeps an agreed UL term across the codebase.
- `recs-brainstorming`, `recs-writing-plans`, `recs-executing-plans`,
  `recs-subagent-driven-development`, `recs-test-driven-development`,
  `recs-systematic-debugging`, `recs-reviewing-code`, `recs-reification-checks`,
  `recs-receiving-code-review`, `recs-using-git-worktrees`,
  `recs-finishing-a-development-branch`: the
  development flow, from brainstorming to a reification of the records.

The skills are generic: a system's own facts live in its AGENTS.md.

`workflows/skills-realization/` holds the `recs-skills-*` flow for changing
this system's own skill text; its README says how to set it up.

## Installing

These steps set the recs files up for your own system. Until the next release,
work from a clone of this repository. The published packages are of an older
version, 1.0.0-beta.

Clone it into a folder outside your system's repository. Run steps 1 to 4 from
the root of the clone.

1. Copy (or link) each folder `skills/recs-*` into a directory your agent reads
   skills from.
2. Get what the build needs, in this order:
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
3. Build the two programs, into a folder you choose:
   `sh packaging/build-binary.sh FOLDER`. The first build needs the network: it
   downloads XLA (162 MB) and the tokenizers library from GitHub.
4. Put them on your PATH as `recs-db` and `recs-service`, for example:

   ```sh
   mkdir -p ~/.local/bin &&
   install -m 755 FOLDER/recs-db-linux-amd64 ~/.local/bin/recs-db &&
   install -m 755 FOLDER/recs-service-linux-amd64 ~/.local/bin/recs-service
   ```

5. Open your system's repository and ask your agent for `recs-kickstart`.

Do step 4 before step 5. Where either program is missing, `recs-kickstart`
tries to download both from the release v1.0.0-beta.2, which is not made yet.

Starting the service needs 7,000 MB of free memory. Its first start downloads
Lean and a model: see [The records store](#the-records-store).

### Published packages

Use these from the next release on. Today they hold 1.0.0-beta.
`packaging/build.mjs` builds a package for each harness, and pushing a `v*`
tag publishes them, once the release of that tag is made:

| Harness | Install |
|---|---|
| Claude Code | `claude plugin marketplace add the-recs-files/the-recs-files-claude`, then `claude plugin install recs-files@the-recs-files` |
| Codex | `codex plugin marketplace add the-recs-files/the-recs-files-codex`, then `codex plugin add recs-files@the-recs-files` |
| pi | `pi install git:github.com/the-recs-files/the-recs-files-pi@v<version>` |
| Antigravity | `agy plugin install https://github.com/the-recs-files/the-recs-files-agy` |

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

MIT; see `LICENSE`. The development flow skills are derived from
[superpowers](https://github.com/obra/superpowers) by Jesse Vincent, also MIT.
