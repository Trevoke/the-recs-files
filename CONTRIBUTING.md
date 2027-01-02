# Contributing

This system's own records are in its records store; `AGENTS.md` says how to
work with them. The skills under `skills/` stay generic: no system's
vocabulary, branch name, file name or tool command is baked into one, and
a system's facts live in its own AGENTS.md. A language may appear in an
ecosystem example list beside npm, cargo and pytest.

## Testing a change to a skill

Follow `superpowers:writing-skills`: watch an agent fail without the change
before writing it.

A subagent inherits the repository's skill list, so a control arm told not to use
the skill under test can still load it on its own initiative. Forbid that skill
by name, forbid every other skill, and read the run's own tool calls to confirm
it loaded none. Check the outcome against the fixture directly; an agent's
report of its own run is not evidence.

## Evals

Each case's question is kept in `the-recs-files-evals`, checked out beside
this repository, and read from the directory `RECS_EVALS_QUESTIONS` names
(`ADR-177 §Decision, §Consequences: Keep the evals' questions in a repository of their own`);
a run fails without it.

```sh
git clone git@github.com:the-recs-files/the-recs-files-evals.git ../the-recs-files-evals
export RECS_EVALS_QUESTIONS="$PWD/../the-recs-files-evals"
```

The cases were written for records kept as org files, which the skills no longer
keep, so a run does not measure the skills as they are now.

`evals/` runs each case under `evals/cases/` with promptfoo, on each model in
`evals/promptfooconfig.yaml`, with the skills installed and without. Every
model runs in the same harness, pi (`evals/providers/pi.js`), reached through
OpenRouter. Each run starts from a fresh git repository of the case's fixture,
under the system's temporary directory so that no AGENTS.md above it is
loaded, with a pi configuration directory of its own. The checks in
`evals/checks/` read the files and commits the agent left behind. Each check
cites the record it tests.

```sh
cd evals
npm install
npm run eval            # every case, every arm
npm run eval -- --repeat 3 --filter-providers 'with-skills'
npm run view            # browse the results
node --test checks/*.test.mjs   # the checks' own tests
```

The runs need `OPENROUTER_API_KEY`, and `ANTHROPIC_API_KEY` for the
`llm-rubric` grader, and bubblewrap (`bwrap`): each run sees only the system,
node, pi and its own directory. Each run's transcript is kept beside its
project, as `pi.jsonl`.

The `claude-code-sonnet` arms run the `claude` CLI in the same sandbox, with
`skills/` copied into the run's `.claude/skills`, on your Claude subscription:
run `claude setup-token`, export what it prints as `CLAUDE_CODE_OAUTH_TOKEN`,
and run `npm run eval:claude-code`. A model in the run can read that token, so
keep its transcripts on your machine.

`npm run score:citations` scores the questions of
`citing-records-to-the-record-keeper` and `the-work-stops-on-a-situation` in
Claude Code: faults per citation under every check, per question and
overall, and with `--against` whether a wording beats another question by
question. Its judge runs the `claude` CLI, so it needs
`CLAUDE_CODE_OAUTH_TOKEN` too, and `RECS_EVALS_QUESTIONS` for the questions
and their situation files. How it is used to improve the skills' wording is in
`docs/knowledge-base/improving-skill-text-against-an-eval.org`.

## Releasing

Before you make a tag, write it after `tag=` in
`skills/recs-kickstart/references/the-binaries.md`, as `tag=v1.1.0-beta`, and
commit that: the agent downloads the binaries of the release named there, and
each package carries the line as it is. The tag marks that commit, or a later
one. It stays there until the next tag is written.

In the same commit, date the release's section of `CHANGELOG.md`, headed
`## 1.1.0-beta`, by adding ` — ` and the day of the tag, and write the tag in the
link to the changelog in `packaging/release.md` and in the command for pi in
`README.md`. Each package's release
takes its notes from the section whose heading names its version, and has none
where no heading does.

Where what the tag marks names another tag there, or none, the run fails before
anything is built, and no release is made: write the tag, commit it, and push the
tag anew.

Pushing a `v*` tag runs `.github/workflows/package.yml`, as the tag marks it. It
makes the tag's release in this repository, with the binaries of recs-db and the
service. Once that is made, and only then, it builds each package with
`packaging/build.mjs` and pushes it, tagged, to its repository; each package
repository then creates its own release from the CHANGELOG.

Where the release is not made, the run fails, the step that failed says what did,
and no package is published. Where the fault was outside this repository, re-run
the failed jobs; where it is in what the tag marks, a re-run fails the same way:
mend it, and push the tag anew. Where one package fails once the release is made,
the others are still published: re-run the failed jobs.

A tag moved and pushed again while its first run still builds has its release
made by the second run: the first fails, and says that the tag was moved.

A release, once made, stays as it was made. Pushing its tag again publishes
nothing: the run fails, and says that the release is already there. A fix goes
out under a new tag.

A release whose tag has a `-`, such as `v1.1.0-beta`, is made with GitHub's
`prerelease` setting on, and GitHub never shows it as the latest.

The workflow run by hand, with a tag, publishes the packages of that tag again.
It makes no release, and fails where the tag has none.

A package can be built and inspected locally:

```sh
node packaging/build.mjs claude /tmp/recs-claude v1.0.0-beta
```

The workflow makes the three files a release holds, `recs-db-linux-amd64`,
`recs-service-linux-amd64` and `SHA256SUMS`, with one command, which runs on
x86-64 Linux with glibc 2.38 or later and makes them in a new folder:

```sh
sh packaging/build-release.sh FOLDER .erlang
```

It builds the Erlang in `.erlang` where it is not there, builds both binaries
with it and runs them, as `README.md` says of each command, and needs what they
need; where one fails, it makes no folder. It publishes nothing.
`packaging/release.md` says which machines the files are for: it is the text of
the release.
