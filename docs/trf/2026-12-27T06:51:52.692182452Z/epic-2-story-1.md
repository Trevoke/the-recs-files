---
reviewed: b6bf81db53a0ad3465c0947982d4bda74a1f79bb
---
# Reading list

User story 1 of epic 2. Not in this user story: what the skills say of a first start, which is epic 3; and a machine that reaches the network only through a proxy, of which no record speaks.

Each opened with `recs-db show ID`:
- `ADR-213: Fetch what the service's binary does not carry at its first start` and `ADR-214: Carry Relate inside the service's binary`
- `UC-274: Start the records service`
- `UI-153: The reply the service gives when it fetches what its binary does not carry` and `UI-154: The reply the service gives when a start fails`
- `IO-185: Exit status and stream of a start that fails` and `IO-195: The files of a release of the recs files`
- `BR-275: A proposal's data descriptions compile, with those that rest on them`

In the knowledge base, the two entries on Lean's archive, that on httpc's certificates, and that on an abstract local socket name. In the code, config.ex, service.ex, start.ex, copy.ex and lean.ex of service/lib/recs_service/, and packaging/test-binary.sh.

# Tasks

Each carried out by a Sonnet agent, since its plan gives the exact scripts, and reviewed, read only, against the records by an Opus agent.

1. A start fetches the Lean its release pins where it is not on the machine, checks it, puts it in its folder and goes on, and is refused where it cannot. Its plan is epic-2-story-1-task-1.md.
2. The test of the binary sees the first start with no network refused, and goes on with a stand-in for Lean; README.md says what a first start downloads. Its plan is epic-2-story-1-task-2.md. It rests on task 1.

The user story's reification checks are in epic-2-story-1-checks.md, left as they were written.
