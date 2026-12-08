# The code reviewer: an agent, a skill, or a prompt template

Question (record keeper, 2026-12-08; `rework.org`, Improvements): the recs
skills dispatch the agent type `recs-code-reviewer`, which came with the
superpowers fork. Does it need to be an agent? Could it be a skill the
dispatching skill tells the harness to run as a subagent? What does each cost?

Analysis only; nothing changed but this file.

## What stands today

Files:

- `agents/recs-code-reviewer.md` (51 lines): the source of the agent. Its
  copy `.claude/agents/recs-code-reviewer.md` is the same file, byte for byte;
  it is what this repository's own sessions load.
- Frontmatter: `name`, a 1,186-character `description` holding two superpowers
  examples, and `model: inherit`. No `tools` line.
- Body: 435 words of generic senior-reviewer guidance. The analysis
  `rework-material/skills-analysis/recs-code-review.md` (e5, c8, d1) found it
  mostly repeats `code-reviewer.md`, and in two places contradicts it: it says
  "recommend plan updates", and its comment bullets assume a comment carries
  prose.
- Two places dispatch the type:
  - `skills/recs-requesting-code-review/SKILL.md:38`: "Use Task tool with
    recs-code-reviewer type, fill template at `code-reviewer.md`"
  - `skills/recs-subagent-driven-development/code-quality-reviewer-prompt.md:15`:
    `Task tool (recs-code-reviewer):`
- The template `code-reviewer.md` (865 words) carries the review itself: it is
  read-only, has a checklist and severities, and gives the output form.
- The other reviewers already work without a type of their own:
  - the spec reviewer (`spec-reviewer-prompt.md`) is `Task tool
    (general-purpose):` with an inline prompt;
  - this project's skill-text reviewer (`recs-skills-requesting-review`) is a
    prompt inside its skill, with no agent type.

### Correction to the question's premise: the agent does ship, for two of four harnesses

`packaging/build.mjs` renders four packages: `claude`, `codex`, `pi`, `agy`.

| Package | Does it carry the agent? |
|---|---|
| `claude` | yes: `copy('agents')`, offered as `recs-files:recs-code-reviewer` (`docs/knowledge-base/claude-code-as-an-eval-harness.org`, "A subagent is a `Task` tool use naming its `subagent_type`") |
| `agy` | yes: rewritten with `tools: view_file, grep_search, run_command` |
| `codex` | no: the skills only |
| `pi` | no: the skills only |

Three other routes leave the agent behind:

- opencode takes the Claude Code rendering's `.claude/skills` only
  (`docs/plans/2026-10-19-harness-rendering-design.md`, "opencode").
- A project that copies `skills/` by hand does not get it.
- Neither does pi's `.agents/skills` (`docs/knowledge-base/pi-as-an-eval-harness.org`).

On those routes, and on `codex` and `pi`, the skills name a type that does not
exist. The design for harness rendering already planned a "role file" for
Codex and pi, derived from the agent's body. That rendering was never built:
there is no `packaging/profiles/`, no `{{trf:` marker in `skills/`, and no
`skills/skill-flow.dot`.

### What restricts the reviewer's tools today: nothing on Claude Code

- The agent has no `tools` line. "Inherits every tool available to subagents
  if omitted" (code.claude.com/docs/en/sub-agents).
- This session's own agent listing shows `recs-code-reviewer` with "All tools".
- On Claude Code the reviewer is read-only only because the template tells it
  so. The `agy` package lists `run_command`, so `git add` stays open there too.
- The reviewer needs a shell to run `git diff`, `git show` and `./recs-db show`.
  Any tool list that lets it work leaves `git add` reachable. A tool
  restriction can take away Edit and Write. It cannot make the shell read-only.

### Records that bear

`ADR-99 §Context, §Consequences: Ship the system as skills`
- §Context: skills are "instructions in prose that the agent loads when the work needs them".
- §Consequences: "We choose none of the harness, the model or the record keeper's own instructions".

`ADR-122 §Decision, §Consequences: The system lives apart from any project that uses it`
- §Decision: the system lives in a repository of its own. Each project's facts live in its own AGENTS.md.
- §Consequences: a project adopts the skills; every example in them is invented.

`ADR-121 §Context: The skills and AGENTS.md keep their citations in a reification map`
- §Context: "The agent reads AGENTS.md and each skill it loads whole … every word of them takes room there on every read".
- This is the measure used for context cost below.

`ADR-9 §Decision, §Consequences: Render each harness's package from capability markers and a harness profile`
- §Decision: a harness-dependent phrase is a capability marker. "delegate" and "restrict" are separate harness capabilities.
- §Consequences: "a new harness is a new harness profile".

`ADR-119 §Consequences: The code reification skills are a prototype adapted from superpowers`
- §Consequences: how a prototype skill serves its steps "stands in no record, and changes without a record change".
- So the choice below needs no record change.

`ADR-120 §Decision: Keep the order of the skills in a skill flow beside them`
- §Decision: the skill flow's nodes are "the skills and the prompt templates they delegate".
- An agent type is neither a skill nor a template, so the flow has no node for it.

## What each mechanism gives on Claude Code

Sources: code.claude.com/docs/en/sub-agents and /skills, as read on 2026-12-08.

**Agent definition (`agents/*.md`)**
- System prompt: the body becomes the subagent's system prompt, "not the Claude Code system prompt".
- Tools: `tools` or `disallowedTools` can restrict them. Omit both and the agent gets every tool.
- Model: `model` sets it. A per-call `model` on the Agent tool overrides it.
- Selection: it is selectable as a `subagent_type`. A plugin's agent is named with the plugin's prefix (`recs-files:recs-code-reviewer`). Whether the bare name works as `subagent_type` is not documented.
- Context: it loads CLAUDE.md, unless `omitClaudeMd` is set.
- Description: its description is listed in the controller's Agent tool in every session.

**Skill (`skills/*/SKILL.md`)**
- Loading: it enters the conversation whole when invoked and stays there.
- Files beside it enter only when read.
- Forked: with `context: fork` (and optionally `agent:`), Claude Code "starts a new subagent of the type set in the `agent` field and gives it the skill content as its prompt", with no conversation history. The result comes back to the controller.
- Tools: `allowed-tools` pre-approves tools and restricts nothing. `disallowed-tools` restricts.
- `context: fork` and `agent:` are Claude Code frontmatter. Another harness reads the skill inline.
- Its description is listed in every session.

**Built-in types**
- `general-purpose` has every tool.
- `Explore` and `Plan` exclude Edit, Write and NotebookEdit but keep Bash. Both skip CLAUDE.md, and both carry system prompts written for search and for planning.

## The options

### A. Keep the agent and ship it everywhere

Changes:
- Rewrite the body per the code-review analysis (c8, d1).
- Cut the description's superpowers examples.
- Add `disallowedTools: Edit, Write, NotebookEdit`.
- Build ADR-9's rendering so that Codex and pi get a role file. Until then, add the role file to `build.mjs` by hand.

What it gives:
- The only option that can declare a tool restriction. That restriction removes file edits, not `git add`.
- Its body costs the controller nothing.

What it costs:
- Two review texts, the agent body and the template, kept in step. They have already drifted (c8, d1).
- The description is listed in every session on Claude Code. Today that is about 300 tokens. Cut down, it is about 40.
- The bare name in the skill text may not match the plugin's prefixed name.
- A file outside `skills/` that the skill flow (`ADR-120`) has no node for.
- Rendering work for two harnesses before the skills work there.
- Hand-copied `skills/` and opencode still miss it.

Files touched:
- `agents/recs-code-reviewer.md` and `.claude/agents/recs-code-reviewer.md`
- `packaging/build.mjs`, for the role file
- possibly `skills/recs-requesting-code-review/SKILL.md:38` and `code-quality-reviewer-prompt.md:15`, for the name

### B. Make it a skill run as a forked subagent

A new skill, say `skills/recs-reviewing-code/`, would carry `context: fork`,
`agent: general-purpose` and `disallowed-tools`. The SHAs and the plan step are
passed as arguments.

What it gives:
- It ships in `skills/`.
- On Claude Code the controller pays only the arguments and the returned report.
- It can restrict tools as A can.

What it costs:
- The fork is Claude Code's alone. On Codex, pi, agy and opencode, `context: fork` is unread. The controller loads the reviewer's text inline and reviews its own work. That is no fresh reviewer, and the review rules sit in the controller's context.
- To fix that, `ADR-9` would need a delegate marker whose argument is a skill. No harness profile is designed for one.
- It adds a 14th skill to the listing in every session.
- An agent can invoke it outside any review, since skills are model-invocable. `disable-model-invocation` would stop the dispatching skill from invoking it as well.
- The arguments passed through a fork replace the template's placeholders. That mechanism is untested here.
- Whether a forked skill's `agent:` may name a plugin agent is not documented. With `general-purpose` the question does not arise.

Files touched:
- new `skills/<name>/SKILL.md`, built from `code-reviewer.md` and the distinct part of the agent body
- delete `agents/recs-code-reviewer.md`, `.claude/agents/recs-code-reviewer.md` and `skills/recs-requesting-code-review/code-reviewer.md`
- `skills/recs-requesting-code-review/SKILL.md`, `skills/recs-subagent-driven-development/code-quality-reviewer-prompt.md` and the final-review node in `skills/recs-subagent-driven-development/SKILL.md`
- `packaging/build.mjs`: the `contents` lines, `copy('agents')` and the `agy` block
- the evals: `evals/providers/claude.js` (`recsAgents`, and the copy into `.claude/agents` in `prepare`) and `evals/providers/claude.test.mjs` (lines 25, 65, 69, 73, 77, which assert the agent is offered)
- `evals/scripts/score-citations.mjs:175`: the `.claude/agents` exclude is harmless
- `LICENSE:30`
- the reviewer row of the design table in `docs/plans/2026-10-19-harness-rendering-design.md`
- the install in `.claude/skills/`

### C. A prompt template inside the requesting skill, dispatched as a general subagent

`code-reviewer.md` stays the one review text. It takes whatever of the agent
body is not already in it. The analysis found that to be nearly nothing once
c8 and d1 are applied. Both dispatch sites become `Task tool
(general-purpose):`, as the spec reviewer and `recs-skills-requesting-review`
already are.

What it gives:
- One review text, shipped in `skills/` to every harness and every install route.
- It needs only the delegate capability that `ADR-9` already plans to render. Every harness that can delegate at all gets the same reviewer.
- The skill flow (`ADR-120`) gets a template node, as it has for the other two reviewers.
- No description is listed in any session.
- The naming question disappears.

What it costs:
- Read-only rests on the prompt alone, on every harness. In effect that is today's state on Claude Code, but no tool restriction can be added without bringing an agent back. `ADR-9` keeps "restrict" as its own capability for that day.
- Context: the controller reads the template (865 words) and writes the filled prompt into the dispatch. The template stays in the controller's context, and so does each dispatch.
- In `recs-subagent-driven-development` that is one dispatch per task, so a plan of N tasks carries about N copies.
- Today's agent route pays the same, because the controller already fills the same template for the agent. C adds only what is folded in from the body.
- A cheaper form, not measured: the dispatch passes the template's path and the placeholders, and the subagent reads the template itself. That needs the installed path, which differs by harness and install route.
- `general-purpose` loads CLAUDE.md, so the reviewer sees the project's AGENTS.md through the `@AGENTS.md` import. The template already tells it to read the comment rule there.

Files touched:
- `skills/recs-requesting-code-review/code-reviewer.md`, the fold
- `skills/recs-requesting-code-review/SKILL.md:38`
- `skills/recs-subagent-driven-development/code-quality-reviewer-prompt.md:15`
- delete `agents/recs-code-reviewer.md` and `.claude/agents/recs-code-reviewer.md`
- `packaging/build.mjs`, the evals files listed under B, `LICENSE:30`, and the row in the design table

No eval case exercises a review, so no case's expected behaviour changes. The
provider and its tests change because they assert that the agent is offered.

### C′. A variant of C, dispatched as `Plan` on Claude Code

`Plan` strips Edit, Write and NotebookEdit with no file to ship. It costs:
- a planning system prompt in place of a reviewer's;
- no CLAUDE.md;
- a type name that only Claude Code has.

It is not measured, and `git add` stays open through Bash. Not recommended
without an eval.

## Comparison

| | A agent | B forked skill | C template |
|---|---|---|---|
| Adopting project gets it | claude and agy only, until rendering | yes | yes |
| Fresh reviewer off Claude Code | Codex and pi need a role file | no: read inline | yes, wherever the harness delegates |
| Controller context per review | the filled template + about 40–300 tokens listed every session | arguments + report; a listed description | the filled template + what the fold adds |
| Tool restriction declarable | yes (Edit and Write, not git) | yes on Claude Code only | no |
| Model choice | `inherit`; per-call `model` overrides any | the same | per-call `model`; the same in effect |
| Names in the skill text | `recs-code-reviewer`; the plugin name is prefixed | the skill's name | `general-purpose`, already used |
| Review texts to keep in step | 2 | 1 | 1 |
| Files touched | 2–5 | about 12 + 1 new | about 10 |

## Recommendation

C: fold the agent into `code-reviewer.md` and dispatch it as a general subagent.

Why C:
- It is the only option that gives every adopting project, on every harness, the same reviewer from `skills/` alone (`ADR-99 §Decision: Ship the system as skills`, `ADR-122 §Decision: The system lives apart from any project that uses it`).
- It ends the drift between two review texts.
- It matches the other two reviewers.
- Its context cost matches today's, because the controller already fills the same template.
- The agent's one real advantage, a declarable tool restriction, is unused today. Even used, it cannot stop `git add`.

Riskiest consequence: read-only becomes a promise in the prompt and nothing
else, on every harness, with no place left to declare a restriction.
- A reviewer that ignores it and runs `git add` stages its files into the writer's next commit, the failure the one-writer rule exists to prevent.
- Today's exposure is the same. What C gives up is the easy route to fix it: restoring a restriction later means bringing an agent file back for Claude Code, or rendering `ADR-9`'s "restrict" capability.
- If the record keeper wants read-only to bind rather than recommend, that is a part of the prototype that must hold. `ADR-119 §Consequences: The code reification skills are a prototype adapted from superpowers` says such a part is raised as a record change. It is then decided as a record, not by keeping the agent.
