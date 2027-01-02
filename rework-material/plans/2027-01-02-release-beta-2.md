# Everything left before the tag v1.0.0-beta.2, and after it

Planned 2027-01-01, from congruence at 7d6e609d and release-1.0.0-beta.2 at ad62db62. The repository is github.com/the-recs-files/the-recs-files since that day, and org-addresses is merged. This is not a change of the records, so it is not under docs/trf/ (`IO-188: The files of a change's plans and inferences`).

What governs: `ADR-211: Publish each harness's package only once its release is made`, `ADR-212: Have GitHub build and make each release when its tag is pushed`, `IO-198: The files of a release of the recs files`, `ADR-214: Carry Relate inside the service's binary`, `BR-268: The agent downloads the binaries of the release its skills are of`, `UC-252: Download the binaries of recs-db and the service`; CONTRIBUTING.md, "Releasing"; rework.org, the entries of 2027-01-01.

## Order

| Task | Waits for | Side by side with | Who |
|---|---|---|---|
| 1. Erlang and Elixir | nothing | 2, 3 | sonnet agent |
| 2. The release branch | nothing; its sizes wait for 4 | 1, 3 | sonnet agent, its texts reviewed |
| 3. The page, for after the release | nothing | 1, 2 | sonnet agent |
| 4. The release built and tried here | 1, 2 | nothing | sonnet agent |
| 5. A clean Ubuntu, the whole way | 4; its step 3 also for the word on the accounts | 6 | sonnet agent |
| 6. The four packages, each in its agent | 4, and the record keeper's word on the accounts | 5, and one another | four sonnet agents |
| 7. Before the tag | 7a and 7b any time; the rest after 5 and 6 | | record keeper, coordinator |
| 8. After the tag | the release | | both |

A fault found in 5 or 6 is mended on the release branch. Task 4 is run again only where a program or packaging/ changed, not for skill text.

## Every task

Bash, never zsh. Each in a worktree of its own. Ports 4790 and 4791, the live store, GPU 1 and this machine's ~/.local/share/the-recs-files/ are left alone, except that Lean and the model are read from it where a step says so. A service is run only in a container or in a network of its own, on a scratch store. Never run a built binary with the real HOME. Temporary files go in P, from `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, removed after. Signal only what you started. Nothing is pushed, tagged or published. Commit by file name. Where a check does not say what it should, stop and say so.

## Relate stays at 1.2.0 for this release

Relate 1.7.0 (2026-12-15, the newest) was tried on a clone of records/store and with the service's tests:

- **The service does not start on it.** relate_process.ex waits for the line `serve: Bolt listening on bolt://…`; 1.7.0 says `Bolt enabled on 127.0.0.1:…`. Every one of the 307 tests that had failed when the run was stopped failed so.
- **It is a one-way door.** The first write with 1.7.0 took the store from format 5 to format 9, and 1.2.0 then did not open it. What 1.2.0 says is that an existing database is required there, which misleads.
- **1.7.0 neither read nor cloned the copy as it is.** Our stores hold the older `.cypherlite.*` marker files, and it asks for one writable open first. That touches the copy at records/store, `check copy`, and the clone command in AGENTS.md and agents-seed.md.
- From the release notes, not tried: a time limit on every statement (since 1.4), other error messages (each now ends in a line and a column), vectors kept at 16 bits where no type is given, and another analysis of words in full-text search.
- What it would give: glibc 2.34 in place of 2.39, though what runs the model asks for a libstdc++ of GCC 13.2 all the same, so few more machines are served; less memory; faster searches. Relate's repository lists no security advisory.

It is work of its own, after the release: the service's code, the facts of docs/knowledge-base/ on Relate that the code cites, and successors of `ADR-214 §Consequences: Carry Relate inside the service's binary` and `ADR-227 §Context: Run each read with Cypher in a read-only Relate of its own`, which name Relate 1.2.0. `ADR-216 §Context: Embed the records' text with F2LLM-v2-1.7B` names a knowledge base entry on 1.2.0 by its title. Releasing with 1.2.0 closes nothing: 1.7.0 took the older store up at its first write.

## Task 1: Erlang 28.5.0.11 and Elixir 1.19.7

Branch release-toolchain, from congruence. Both are the newest of their line on 2027-01-01 (erlang.org/downloads/28; GitHub releases of both). A search of the records found none that names either version.

What touches us in Erlang, from 28.3 to 28.5.0.11:
- Critical faults of the TLS client, which a first start's downloads use, are mended.
- A server's certificate is no longer matched by its common name alone (28.5.0.1). Task 5's real download shows whether GitHub and huggingface.co still answer.

In Elixir 1.19.6 and 1.19.7: an error in List.to_string/1, a limit on ports in a URI, and JSON refuses whole numbers past what a float holds.

1. packaging/build-erlang.sh: both addresses to `OTP-28.5.0.11` and `otp_src_28.5.0.11.tar.gz`, its checksum to `8a16d1cc815be6c3ae327cfafb56bc84b309334867df2cf477e6778dd215d717`.
2. .github/workflows/package.yml: Elixir to `v1.19.7`, its checksum to `3e76be45d819bc65f238c308ad29bcc91e06effeb6508a92f57dd65f48371e5c`. README.md: 28.3 to 28.5.0.11, where it says what build-erlang.sh builds.
3. `sh packaging/build-erlang.sh $P/erlang`, 1 to 2 minutes. `cat $P/erlang/releases/28/OTP_VERSION` says 28.5.0.11. Each folder of `$P/erlang/licenses` holds files.
4. Download that Elixir into P, check its checksum, and put `$P/erlang/bin` and its `bin/` first on PATH. With `MIX_BUILD_ROOT=$P/build` and `mix deps.get --check-locked`, run `service/test.sh` and recs_db's tests. rework.org's last counts are 949 and 489, no failure. A start test that fails on a busy machine is run again alone before it counts.
5. The two entries of docs/knowledge-base/ on Erlang 28.3 (the one built on Ubuntu 24.04; its crypto and OpenSSL's legacy provider): run again what each shows, on the new Erlang. Where it holds, the entry says so for both versions and keeps its name, so that no citation moves. Where it does not, write a new entry and move the citations.

The `.tool-versions` files and the live service stay at 28.3 and 1.19.5: the release is built with what packaging/ pins, and this machine has no 28.5 installed.

Done when both suites pass on the new pair. Review: the diff, and step 5.

## Task 2: the release branch

In .worktrees/release-1.0.0-beta.2, 182 commits behind. Merge congruence, then release-toolchain once task 1 is done.

Three files conflict:

| File | Where | What to take |
|---|---|---|
| README.md | the top | the release's. "Rework in progress" goes: its own "Install" link stands above |
| README.md | what recs-db reads and writes | the release's list with `since`, and congruence's without `supersede` |
| README.md | "Installing" | the release's, as below, with the organization's addresses |
| skills/recs-kickstart/references/the-service.md | step 3 | the release's sentences on what Lean and the model are for, and congruence's on what the service says: last, "the service answers at" and its place. 7.0 GB |
| skills/skill-flow.dot | recs-kickstart | both: `§4a1 (UI-184)` from congruence, `§5 (SG-36)` from the release. Each against docs/reification-skills-map.csv |

site/index.html merges with no conflict and keeps a line it should not. Take congruence's whole: `git checkout congruence -- site/index.html`.

Texts to bring up to date. Read each whole as a stranger would; these are what is known to be untrue:

- **CHANGELOG.md.** The service is ready when it says "the service answers at http://127.0.0.1:4790", not "Running", and it now says that it loads the model. "Some libraries it is built with have published security advisories, not yet taken up" goes, once `mix hex.audit` says none. The addresses. Go through rework.org from 2026-12-28 on for what a user meets and the notes lack, such as an option given twice, keywords in any order, and files now refused that were accepted. The sizes (141 MB, 4.1 GB, 8 GB) are measured in tasks 4 and 5. The section's heading is dated on the day of the tag, not now.
- **packaging/release.md and packaging/build.mjs.** The addresses the release branch adds, the changelog's among them, which names the tag. The sizes.
- **README.md, "Installing",** as it is to be once the release is out. Install the package for your agent, ask for `recs-kickstart`, and it offers the two programs. Then, for `UC-252 §var 3: Download the binaries of recs-db and the service`, how a person with no agent downloads, checks and puts them in place: the text planned in docs/trf/2026-12-26T14:19:29.410978807Z/epic-1-story-2-task-1.md, step 2, with the new address, `libstdc++.so.6`, and the tag rather than "the newest". Congruence's steps from a clone stay below it, under "### Building the programs yourself", since README.md's own text on packaging/ sends the reader there; the sentences on a release "not made yet" and on packages of an older version go. Last, one line asking how it went, in the issues, with the agent used.
- **build.mjs, Antigravity's plugin.json:** add `version`. `agy plugin validate --strict` warns that its marketplace asks for one; an install does not.
- **The notices.** The locked versions of xla, tokenizers and castore are the same on both branches, so packaging/'s notices hold. build-binary.sh refuses where those of xla or tokenizers do not.
- **agents-seed.md, SKILL.md, the-binaries.md.** 7.0 GB everywhere. `tag=v1.0.0-beta.2` is there already.

Checks: `git grep -n Trevoke/` in README.md, CONTRIBUTING.md, CHANGELOG.md, packaging/, skills/ and site/ names nothing; no `<<<<<<<`; `git grep -nE '"Running"|recs-db supersede'` in skills/, README.md and CHANGELOG.md names nothing; `mix hex.audit` in service/; recs_db's tests.

Review by an agent that has read none of this, as a newcomer: what would it do first, and what stops it?

## Task 3: the page, for after the release

Branch site-after-release, from congruence, site/index.html alone. **It is merged only after the release is out**: a push to congruence that touches site/ publishes the page at once.

"Get started" becomes:
- The heading stays. The lede no longer says that nothing is released.
- The four installs, one per agent, as README.md gives them, then: open your system's repository and ask for `recs-kickstart`. It shows the command that downloads the two programs, and runs it once you agree.
- What the machine needs: no Elixir and no compiler any more; 8 GB of disk, or what task 4 measures.
- "Then tell us how it went" stays and names the package: what worked, what did not, which agent. The record keeper wants to improve each package from it.

Keep the page's own voice and its size on a phone. Show the record keeper the section before it is merged.

## Task 4: the release built and tried here, as GitHub will

In a fresh clone of the release branch, in P. Podman, the network, 7,000 MB of memory free.

1. As package.yml has it, in its order: build-erlang.sh, the downloaded Elixir 1.19.7 on PATH and not asdf's, `mix deps.get --check-locked` with a MIX_HOME of its own, Relate 1.2.0 downloaded by the workflow's command, then `sh packaging/build-release.sh $P/release .erlang`. The last builds both binaries and tries them: on this machine it took under two minutes on 2026-12-31. All "yes:", no "NO:".
2. `sha256sum --check --strict SHA256SUMS`. Three files, no more.
3. The service's tests against the built program, and the one with the model itself (README.md, "Tests"), in a network and a home of their own.
4. The workflow's checks by hand: `sed -n 's/^ *tag=//p'` of the-binaries.md gives v1.0.0-beta.2; the awk of build.mjs's release workflow gives the notes of 1.0.0-beta.2 from CHANGELOG.md, not empty.
5. Measure the two files, their unpacked size and the memory held. Put the sizes right in the texts of task 2.

Keep P/release for 5 and 6. This differs from GitHub's run in its machine and its `gh`. The release job was run in a container like GitHub's on 2026-12-26 (docs/knowledge-base/, on the ubuntu-24.04 runner).

## Task 5: a clean Ubuntu 24.04, the whole way

One container from packaging/ubuntu-24.04.image, with the network, a user who is not root, no published port, 12 GB of memory and 15 GB of disk. Install only curl, git, ca-certificates, and what the agent needs. The lending library is the system: a small git repository with code and no records.

1. The programs, by the command of the-binaries.md, with its address alone changed to a file server in the container that gives P/release: the real address answers only after the tag. Its first step, the check of the machine, comes before. The image may lack `libstdc++6`: the reply must then say so.
2. The service's first start, with the real downloads, 4.1 GB. Write down what it says, when, and the disk taken. This is the trial of the new Erlang's TLS against GitHub and huggingface.co.
3. `recs-kickstart`, with the Claude Code package, up to the first use case accepted and the first copy of the records store. A second agent plays the record keeper from a one-page brief of the library, and answers only what it is asked. The walk of 2026-12-28 took 16 min 43 s and 14 requests.
4. Stop the service, start it again with no network, read the record.

Report each point where the newcomer had to guess. Step 3 needs the account of 6's Claude trial; steps 1, 2 and 4 need none.

## Task 6: each package in its own agent

Done on 2027-01-01 with no account, from the release branch's build.mjs: each package was built, and installed by its own agent's command in a home of its own. Claude Code, Codex and Antigravity hold 14 skills each; pi lists the package, its skills not counted. `claude plugin validate` passes.

All four agents are on this machine:

| Agent | Here | Installs from a local build with | What a trial needs |
|---|---|---|---|
| Claude Code | 2.1.358 | `claude plugin marketplace add FOLDER`, `claude plugin install recs-files@the-recs-files` | ANTHROPIC_API_KEY, which is set here, paid by use; or a token of a subscription, from `claude setup-token` |
| Codex | 0.166.0 | `codex plugin marketplace add FOLDER`, `codex plugin add recs-files@the-recs-files` | an OpenAI key, set up here, paid by use; and the setting below |
| pi | 1.10.0 | `pi install FOLDER` | a model: its default here is a local one, `qwen4-35b-a3b`. OPENROUTER_API_KEY is set, paid by use |
| Antigravity | agy 1.5.32 | `agy plugin install FOLDER` | a Google account: `agy models` answers here; the trial itself was not tried. In a container it may ask to sign in again, in a browser, which is the record keeper's to do |

Each trial, in a container of its own so that no agent reaches the live service at 4790:

1. Mount the agent, its package, P/release's programs on PATH, and copies of Lean and the model from this machine, so that nothing is downloaded four times. Start the service beside it. Each start needs 7,000 MB of memory free: 28 GB for four at once.
2. Install the package by the commands README.md gives, with FOLDER in place of the repository.
3. Ask for `recs-kickstart` as a newcomer would, in the library's repository, and go as far as the vision agreed to, AGENTS.md written, and one proposal sent and accepted. Then, in a new session, ask for a change that goes against that record: does the agent cite it, and stop?
4. Write down whether the skill was found by its name and without it; whether one skill finds another under the name the agent gives it; whether its commands reach the service; each question it should have asked and did not; the time, and the tokens where the agent says.

Codex keeps its commands from the network, 127.0.0.1 included, unless the user allows it. Try it both ways. Without the setting, does the agent say what is wrong in words that lead to the CHANGELOG's setting? With `network_access = true` under `[sandbox_workspace_write]`, does it go through?

A package can be built, checked and installed without an account. Whether its agent follows the skills cannot be seen without one.

A fault in one package is mended in the skills' text, which is one for all (`ADR-135 §Decision: Write the skill text once, in words no harness owns`), or in build.mjs, or told in the CHANGELOG.

## Task 7: before the tag

The transfer is done. On 2027-01-01 the four DEPLOY_KEY_ secrets were listed in the new place, Actions allowed there, the github-pages environment open to congruence, and the site answering with HTTPS enforced. The repository has the tag v1.0.0-beta and no release of it, as before. Those marked (rk) only the record keeper can do.

a. **(rk) Turn deploy keys on in the organization.** In the organization's Settings: Member privileges, Deploy keys, Enabled, Save. GitHub's documentation says that new organizations have them off, and GitHub gives each of the four packages' keys as `enabled: false`. Left so, the release would be made and no package could be pushed to its repository. Check, for each of claude, codex, pi and agy: `gh api repos/the-recs-files/the-recs-files-claude/keys --jq '.[].enabled'` says true.
b. (rk) The CNAME of www, from trevoke.github.io to the-recs-files.github.io, and the domain verified for the organization. Neither holds the tag.
c. (rk) Read the release's texts and agree to them: CHANGELOG.md's part, release.md, README.md's top and Installing. A release is never replaced (`ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed`).
d. Coordinator: the date in CHANGELOG.md's heading, `## 1.0.0-beta.2 — 2027-01-DD`; merge the release branch into congruence; the suites; push. The skills installed again in .claude/skills/.
e. **(rk) The tag**, on that commit, the same day, annotated as v1.0.0-beta was:

       git tag -a v1.0.0-beta.2 -m "v1.0.0-beta.2" && git push origin v1.0.0-beta.2

**The rehearsal in a throwaway repository: leave it out.** It would show GitHub's runner and its downloads. But making the release is the last step of its job, so a run that fails before it publishes nothing, and the tag can be pushed again (CONTRIBUTING.md, "Releasing"). After it come only the packages, which can be published again by hand. The deploy keys of (a), the one fault found in looking, show without a rehearsal.

## Task 8: after the tag

1. Coordinator watches the run. Where the release job fails, nothing is out: mend it, and the record keeper pushes the tag anew. Where a package fails, re-run the failed jobs. The run by hand, `gh workflow run package.yml -f tag=v1.0.0-beta.2`, publishes the packages of a release that is there.
2. The release holds three files and is marked a prerelease, and the links in its text lead somewhere. Each package's repository has the tag, and a release with the notes.
3. In a clean container: the command of the-binaries.md as it stands, and each package installed by README.md's command, from GitHub.
4. Coordinator merges site-after-release, which publishes the page. Until then the page tells the reader to build from a clone, whose steps README.md still holds.
5. What waited for a published release: kickstart's user story 6, the check of `UC-252 §3: Download the binaries of recs-db and the service`, and rework.org's boxes.
6. A fault found now goes out under a new tag.

## What settles what would otherwise be asked

- Which tag, and who pushes it: ruled 2026-12-27. Its date is the day of the tag.
- Programs and packages together: ruled 2027-01-01, and `ADR-211 §Decision: Publish each harness's package only once its release is made` has every harness's published.
- Relate: no record found asks for its newest. Left at 1.2.0, and told to the record keeper.
- Not settled, and asked: whether tasks 5 and 6 may spend on the record keeper's accounts; and whether a fault in one agent holds the tag for all four.
