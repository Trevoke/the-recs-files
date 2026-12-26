The reification is brought up to the records standing at 2026-12-26T22:22:00.326262340Z, which moved while epic 1 of docs/trf/2026-12-26T20:01:16.897916045Z/epics.md was being carried out: its tasks 1 and 2 are carried out, at 19125d6b and fff5e780, and the findings of the review of task 2 at 90f8ff68, on the branch trf-2026-12-26-one-service; nothing of it is merged. This folder goes on from there. The records TRF-252 and TRF-253 brought since: `BR-273: A start takes only a folder not there or empty`, which supersedes BR-271; `UC-265: Start the records service`, which supersedes UC-261; `UI-152: The reply the service gives when a start fails`, which supersedes UI-143; and `UC-266: Start a system's records from its reification`, which supersedes UC-263 by way of UC-264.

What the successors change:
- BR-271, to BR-273: turned round. Where the folder holds no records store and holds anything else, the start is refused, with a copy and with none, and leaves the folder as it was (§1, §2, §3, §7); it takes a folder that is not there or is empty (§4), or holds only what an earlier start left there (§5). §3 of BR-271 is §6 of BR-273, and §4 is the file beside the folder in §4.
- UC-261, to UC-265: every section has the same key and says the same, but that §3a and §3b hold only where the folder holds no other file; §3d and §3d1, the refusal, are new.
- UI-143, to UI-152: §1 to §11 as they were; §12 and §13, the words of that refusal, are new.
- UC-260, to UC-266: for epic 2 to compare. Beside what TRF-251 changed, kickstart asks at 7 whether others will work on the system from other machines, §7b to §7b1a are new, and §8b also leads back to 4 from the refusal of `UC-265 §3d1: Start the records service`.

The places that cite a withdrawn record, plans under docs/trf left out, once task 3 of user story 1 of epic 1 is carried out:
- service/, recs_db/, README.md, packaging/ and docs/knowledge-base/: 145 lines in 24 files. UI-143 is cited in 68, UC-259 in 37, UC-251 in 30, UC-261 in 7 and BR-249 in 3. Task 4 of that user story takes 1 of them, and user story 2 the other 144.
- the skills modality: in docs/reification-skills-map.csv 61 rows cite UC-260, 6 UC-251, 4 BR-249, 2 BR-257, 2 UI-133, 2 UI-143 and 1 BR-253; and in skills/skill-flow.dot 11 lines hold UC-260, and one of them BR-249. No skill's text names one.

The epics, in order:

1. The service starts on its own records store, whatever the copy holds; it reads the copy only where the records store is missing, and refuses a folder that holds other files, for `UC-265: Start the records service`, `BR-270: A start reads the copy only where the records store is missing`, `BR-272: A first start with no copy makes an empty records store`, `BR-273: A start takes only a folder not there or empty` and `UI-152: The reply the service gives when a start fails`; and the places above in service/, recs_db/, README.md, packaging/ and docs/knowledge-base/ are brought up to date.
   Files: service/, recs_db/, README.md, packaging/binary-start.sh and docs/knowledge-base/.
2. The skills say what a start does with the copy and with a folder that holds other files, the record keeper is asked whether others will work on the system from other machines and names a place they reach, and the agent commits a new copy after each proposal the record keeper agrees to, for `UC-266: Start a system's records from its reification` and `UC-262: Agree to a proposal`: recs-kickstart, with SKILL.md, the-service.md and the text of agents-seed.md on what follows a pull; recs-writing-records, with the step after an acceptance; docs/reification-skills-map.csv and skills/skill-flow.dot.

What remains of the folders before this one:
- Of docs/trf/2026-12-26T20:01:16.897916045Z/: nothing apart. Its epic 1 goes on as epic 1 here, and its epic 2 as epic 2. The two checks files here take the place of the two there, some of whose checks expect a person's file to be given away. The reification reviews that its epic-1.md and epic-1-story-1.md still ask for are made of the work of both folders, once, for the files here.
- Epic 2 of docs/trf/2026-12-26T18:17:53.296185084Z/epics.md, the copy after each acceptance, is held, and is planned again in epic 2 here; its two plans are not to be carried out as they stand.
- User stories 4 and 6 of docs/trf/2026-12-26T18:17:53.296185084Z/epic-3.md, of recs-kickstart, are held, and are planned again after epic 2 here, as they change the same files.
- Epic 4 there, the download by a person with no agent, waits for a release, as it stands.

`recs-db check copy` stays, for `UC-262 §8: Agree to a proposal` and `UI-150: The reply that says whether the copy holds a record change the records store lacks`; as the record keeper may yet drop it, no other task rests on it.

The reification checks of epic 1 are in epic-1-checks.md.

Epic 1 is broken into its user stories in epic-1.md.
