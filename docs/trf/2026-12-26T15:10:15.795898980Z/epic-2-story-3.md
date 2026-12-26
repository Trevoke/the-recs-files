---
reviewed: false
---
# Reading list

User story 3 of epic 2: whoever starts or reads a system's records gets recs-db and the service where their machine lacks either, and the record keeper starts the service. The skill is the files of skills/recs-kickstart/, agents-seed.md among them, from which each system's AGENTS.md is written, and its place in skills/skill-flow.dot. Not in this user story: the rest of the system's AGENTS.md and its version files, a copy of the records store in the repository, and a person with no agent, whom README.md serves.

Each opened with `./recs-db show ID`:
- `UC-250 §1, §8, §9, §1a, §1a1, §4a, §7a, §7a1, §8a, §8a1, §8a2, §10b, §10b1, §10b2, §10b3: Start a system's records from its reification`
- `UC-251 §1, §1b, §1b1, §2a, §2b, §2c, §2d, §2f: Start the records service`
- `UC-248 §1, §2, §3, §1a, §1a1, §2a, §3a, §3a1: Download the binaries of recs-db and the service`
- `IO-195: The files of a release of the recs files`, `ADR-207 §Decision, §Consequences: Ship the binaries as files of a release on GitHub`, `ADR-211 §Consequences: Publish each harness's package only once its release is made` and `ADR-212 §Decision, §Consequences: Have GitHub build and make each release when its tag is pushed`
- `UI-143: The reply the service gives when a start fails`, `UI-135: The reply the service gives when nothing names its records store's folder` and `UI-146: The reply recs-db gives when the service cannot be reached or fails`
- `IO-187: The file that names the service's place`, `BR-254: RECS_STORE names another folder for the records store`, `BR-258: Every system's service is at one usual place by default` and `BR-259: A committed file names another place for a system's service`
- `ADR-135 §Decision, §Consequences: Write the skill text once, in words no harness owns`, `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`, `ADR-171 §Decision, §Consequences: The recs files live apart from any system that uses them`, `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map` and `IO-170: A reification map`

# Trying it before a release

No release is published, and no text of the skills says that one is. A check that downloads puts a stand-in for curl first on the PATH, which gives the files of a folder for the addresses the command asks, as step 6 of epic-2-story-3-task-3.md does. A check that runs the programs takes the two binaries that `sh packaging/build-release.sh FOLDER .erlang` makes, in an invented system's repository, with a home folder and a network of its own, or RECS_PLACE set, and never at 127.0.0.1:4790 of this machine, from `BR-247: Reification checks run on a records store of their own`. That GitHub gives the files at those addresses is seen only once a release is published: user story 6 downloads from it.

# Tasks

In order, each carried out, reviewed and committed alone; the text cites no record. Each is carried out by a Sonnet agent and reviewed, read only, against the records by an Opus agent.

1. The rows of the reification map and the skill flow name the use cases that stand, for `IO-170 §record, §section: A reification map` and `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them`. No text changes.
2. The record keeper starts the service with the command they are shown, at the place they named where they named one, and the system's AGENTS.md gives that command, for `UC-250 §8, §9, §7a, §8a, §10b: Start a system's records from its reification`, `UC-251 §1: Start the records service` and `IO-187: The file that names the service's place`.
3. The agent offers the download of both programs wherever either is missing, for `UC-248: Download the binaries of recs-db and the service`, `UC-250 §1a, §1a1: Start a system's records from its reification` and `UC-251 §1b, §1b1: Start the records service`. It waits for the record keeper's answer to which release is downloaded:
   - (a) the newest release there is, whatever release the skills are of;
   - (b) the release the skills are of: its tag stands in the skill text, as `ADR-135 §Decision: Write the skill text once, in words no harness owns` has every package carry that text as it is, so it is written there before each tag is pushed. This needs a fourth task, which has a release refused where the text names another tag, in .github/workflows/package.yml and CONTRIBUTING.md; it is planned once (b) is the answer;
   - (c) the release the record keeper names, asked each time.

The checks. No eval case is added or changed, and none is run, from inference 78 of docs/trf/2026-12-23T19:06:21.417218014Z/inferences.md. Each task's plan has text checks, each seen to fail first. The user story's reification checks are written by another agent, from the reading list and "Trying it before a release" above, in epic-2-story-3-checks.md.

After the tasks nothing is copied to .claude/skills/ before the record keeper agrees to the difference, and docs/reification-skills.version stays as it is until user story 6.
