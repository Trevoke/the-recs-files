---
reviewed: 2c823d98a7a6e108ecfc47400f05abd735bb9332
---
# Reading list

User story 3 of epic 2: whoever starts or reads a system's records gets recs-db and the service where their machine lacks either, and the record keeper starts the service. The skill is the files of skills/recs-kickstart/, agents-seed.md among them, from which each system's AGENTS.md is written, and its place in skills/skill-flow.dot; and, for the release the skills are of, .github/workflows/package.yml and CONTRIBUTING.md, under Releasing. Not in this user story: the rest of the system's AGENTS.md and its version files, a copy of the records store in the repository, and a person with no agent, whom README.md serves.

Each opened with `./recs-db show ID`:
- `UC-250 §1, §8, §9, §1a, §1a1, §4a, §7a, §7a1, §8a, §8a1, §8a2, §10b, §10b1, §10b2, §10b3: Start a system's records from its reification`
- `UC-251 §1, §1b, §1b1, §2a, §2b, §2c, §2d, §2f: Start the records service`
- `UC-252 §1, §2, §3, §1a, §1a1, §2a, §3a, §3a1: Download the binaries of recs-db and the service` and `BR-268: The agent downloads the binaries of the release its skills are of`
- `IO-195: The files of a release of the recs files`, `ADR-207 §Decision, §Consequences: Ship the binaries as files of a release on GitHub`, `ADR-211 §Consequences: Publish each harness's package only once its release is made` and `ADR-212 §Decision, §Consequences: Have GitHub build and make each release when its tag is pushed`
- `UI-143: The reply the service gives when a start fails`, `UI-133: The reply the service gives when it refuses to start`, `UI-135: The reply the service gives when nothing names its records store's folder` and `UI-146: The reply recs-db gives when the service cannot be reached or fails`
- `IO-187: The file that names the service's place`, `BR-254: RECS_STORE names another folder for the records store`, `BR-256 §4: However the service ends, nothing it started still holds its records store`, `BR-258: Every system's service is at one usual place by default` and `BR-259: A committed file names another place for a system's service`
- `ADR-135 §Decision, §Consequences: Write the skill text once, in words no harness owns`, `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`, `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them`, `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map` and `IO-170: A reification map`

# Trying it before a release

No release is published, and no text of the skills says that one is. A check that downloads puts a stand-in for curl first on the PATH, which gives the files of a folder for the addresses the command asks, as step 6 of epic-2-story-3-task-4.md does. The text names no tag while no release is made, so such a check first writes a tag of its own after `tag=`, in a copy. A check that runs the programs takes the two binaries that `sh packaging/build-release.sh FOLDER .erlang` makes, in an invented system's repository, with a home folder and a network of its own, or RECS_PLACE set, and never at 127.0.0.1:4790 of this machine, from `BR-247: Reification checks run on a records store of their own`. That GitHub gives the files at those addresses is seen only once a release is published: user story 6 downloads from it.

# Tasks

In order, each carried out, reviewed and committed alone; the text cites no record. Each is carried out by a Sonnet agent and reviewed, read only, against the records by an Opus agent.

Tasks 1 and 2 are carried out, with their plans in docs/trf/2026-12-26T15:10:15.795898980Z/, at f93d41ae and 899db60d: the rows of the map and the skill flow name the use cases that stand, and the record keeper starts the service with the command they are shown. Task 3 there, the download, was not carried out; it falls away, and task 4 takes its place.

3. What the review of task 2 found is mended: all a start said is asked for and followed, a place named while the service runs is taken up, the first start is made where the files were written, and the record keeper sees whose records answer before they are asked for another place, for `UI-133: The reply the service gives when it refuses to start`, `UC-250 §8a, §10, §10b: Start a system's records from its reification`, `UC-251 §1: Start the records service`, `BR-254 §1: RECS_STORE names another folder for the records store` and `BR-259: A committed file names another place for a system's service`.
4. The agent offers the download of both programs wherever either is missing, from the release the skills are of, for `UC-252: Download the binaries of recs-db and the service`, `BR-268: The agent downloads the binaries of the release its skills are of`, `UC-250 §1a, §1a1: Start a system's records from its reification` and `UC-251 §1b, §1b1: Start the records service`.
5. A release is refused, before anything is built, where the skills its tag marks name another tag or none, and CONTRIBUTING.md says when the tag is written, for `BR-268: The agent downloads the binaries of the release its skills are of` and `ADR-212 §Decision: Have GitHub build and make each release when its tag is pushed`. The checks of the workflow in epic-1-story-1-checks.md, of docs/trf/2026-12-26T14:19:29.410978807Z/ and of docs/trf/2026-12-26T15:10:15.795898980Z/, hold as they stand; they come to this step and do not run it, so what it refuses is a check of this user story's own.
6. What the review of tasks 3 to 5 found is mended: the command that downloads stops at the first line that fails in whatever way an agent's harness runs it, the record keeper is told what to do where ~/.local/bin is not on the PATH, and the map has the lines they agree to, for `UC-252 §3, §3a1: Download the binaries of recs-db and the service`, `UC-250 §1a1, §10: Start a system's records from its reification` and `IO-170: A reification map`.

The checks. No eval case is added or changed, and none is run, from inference 78 of docs/trf/2026-12-23T19:06:21.417218014Z/inferences.md. Each task's plan has text checks, each seen to fail first. The user story's reification checks are written by another agent, from the reading list and "Trying it before a release" above, in epic-2-story-3-checks.md.

After the tasks nothing is copied to .claude/skills/ before the record keeper agrees to the difference, and docs/reification-skills.version stays as it is until user story 6.
