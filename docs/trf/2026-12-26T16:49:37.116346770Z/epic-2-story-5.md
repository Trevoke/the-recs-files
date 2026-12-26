---
reviewed: 0cfc6ffb695bd8a45350b1f4f3ee3ddc0b8962aa
---
# Reading list

User story 5 of epic 2: whoever clones a system's repository has its records. The skill is the files of skills/recs-kickstart/, agents-seed.md among them, from which each system's AGENTS.md is written, and its place in skills/skill-flow.dot. Not in this user story: when a later copy is made; the other lines of the system's AGENTS.md, the two lines around the recs files' text and its version files, which are user story 4's; and how the service starts, which its own checks cover.

Each opened with `./recs-db show ID`:
- `UC-258 §12, §i4, §4, §4a, §4b, §4b1, §5: Start a system's records from its reification`, with its success guarantee
- `ADR-203 §Decision, §Consequences: Copy the records store with relate clone while the service runs` and `ADR-209 §Consequences: Carry Relate inside the service's binary`
- `BR-249 §1, §3, §4, §5: Starting the records service loses no record change`, `BR-250: The records store is kept outside the repository by default`, `BR-252: The records service starts only where its records store's folder is named` and `BR-254: RECS_STORE names another folder for the records store`
- `UC-251 §1, §3, §3b, §3e: Start the records service` and `IO-186: The file that names the records store's folder`
- `IO-196 §text: The recs files' text in a system's AGENTS.md`: the text of the command is the same in every system
- `BR-247: Reification checks run on a records store of their own`, `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map`, `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them` and `IO-170: A reification map`

# Trying it before a release

The heart of the checks is Mara, who clones the lending library's repository on a machine where its service has never run, starts the service with the command the system's AGENTS.md gives, and reads the records Ola agreed to. It needs the binaries, and no release holds any: `sh packaging/build-binary.sh FOLDER ERLANG` makes both, as step 6 of epic-2-story-5-task-2.md does, and publishes nothing. Ola and Mara each have a home folder of their own, in a network of its own, so that the service at 127.0.0.1:4790 of this machine is not reached, from `BR-247: Reification checks run on a records store of their own`. A lending library whose .gitignore hides `*.log` or `manifest.json` is worth a check: the clone has the records all the same.

# Tasks

In order, each carried out, reviewed and committed alone; the text cites no record. Each is carried out by a Sonnet agent, since its plan gives the exact text and scripts, and reviewed, read only, against the records by an Opus agent.

1. The rows of the reification map and the skill flow name the use case that stands, for `UC-258: Start a system's records from its reification`, `IO-170 §record: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`. No text changes.
2. The agent copies the records store to records/store and commits the copy, last, and the system's AGENTS.md gives the command that makes another, for `UC-258 §12: Start a system's records from its reification`, `ADR-203 §Decision: Copy the records store with relate clone while the service runs` and `ADR-209 §Consequences: Carry Relate inside the service's binary`.
3. The place of the copy is not taken for the records store: where the record keeper names records/store, or a folder inside it, the agent says that it is for the copy, and asks again, for `UC-258 §4b, §4b1: Start a system's records from its reification`. And what the review of task 2 found is mended: the command that copies the records store leaves records/store as it is where that is the records store itself, or holds it, or holds files of the system's own; and AGENTS.md has the service started again only where a pull, a merge or a checkout has changed the copy, and at once, for `BR-257: The records store's folder is the service's own, and is replaced whole`, `UC-258 §i2: Start a system's records from its reification` and `BR-249 §1, §3: Starting the records service loses no record change`.
4. The place of the copy is not taken for the records store where the record keeper names a folder that holds records/store either, for `UC-258 §4b, §4b1: Start a system's records from its reification`; and the command that copies the records store deletes nothing and says why it stops, where the records store is in records/store or records/store.new, or in a folder that holds records/store, for `BR-257: The records store's folder is the service's own, and is replaced whole`. And what the review of task 3 found is mended: AGENTS.md has the service started again from the root of the git worktree whose copy changed, for `BR-249 §1: Starting the records service loses no record change`; and the reification map has the rows `IO-170 §record, §section: A reification map` asks for.

The checks. No eval case is added or changed, and none is run, from inference 78 of docs/trf/2026-12-23T19:06:21.417218014Z/inferences.md. Each task's plan has text checks, each seen to fail first. The user story's reification checks are written by another agent, from the reading list and "Trying it before a release" above, in epic-2-story-5-checks.md.

After the tasks nothing is copied to .claude/skills/ before the record keeper agrees to the difference, and docs/reification-skills.version stays as it is until user story 6.
