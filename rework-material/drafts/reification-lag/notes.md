# Notes: a reification that lags the records

One proposal, `proposal.org`, source record `?uc-lag`:
- `?uc-lag`, a new use case, Bring the reification up to the standing records,
  level User goal;
- `?uc-modalities`, a new subfunction, Read the system's reification
  modalities, holding UC-157's reading of the modalities (from its step 2) and
  its extension 2a;
- `?uc-reify`, a new subfunction, Reify a change in the system's reification
  modalities, holding UC-157's steps 4 to 9 and their extensions 7a, 7b, 7c,
  and 9a's condition;
- `?uc-157`, a successor of `UC-157: Reify a change to the system`, which calls
  the two subfunctions in place of those steps.

Nothing is retired. No term is new: the proposal says "the version of the
records the reification last followed", built on `UL-71: Version` (Record
management) and the plain verb follow (as `UC-157 §1b` said "the
reification does not yet follow"). Ruled (record keeper, 2026-12-11, rework.org
"On the reification-lag draft"): no new term; it is a version; the phrase
stays.

The direction: rework.org, "A reification that lags the records" (record
keeper, 2026-12-11): (b), a use case of its own, "Bring the reification up to
the standing records" (candidate title); it finds not proposals but the
records new since the last reification checkpoint (the record keeper's words;
a term to agree), then hands off to the reification workflow of each
reification modality; it and UC-157 may share one or more subfunctions
(`BR-103: Behaviour two or more use cases share is a subfunction each calls`).

Opened with `./recs-db show` before use: UC-157, UC-149, UC-156, UC-88,
UC-136, UC-151, UC-146, UL-137, UL-113, UL-120, UL-71, UL-103, UL-73, UL-99,
UL-131, UL-132, UL-133, UL-134, UL-135, UL-136, UL-50, UL-63, UL-105, UL-118,
UL-122, BR-103, BR-125, BR-148, BR-149, BR-61, IO-118, IO-137, ADR-187;
`lineage UC-157`; `cited-by UC-157` (none); `proposals` (none open);
`projection UC`; `docs/vision.org`.

`./recs-db check form rework-material/drafts/reification-lag/proposal.org`:
"The change would be applied; nothing was written."
`python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/reification-lag/proposal.org`:
"needed 0 held 0 missing 0 extra 0". No standing record has an edge to UC-157,
so no edge moves; the edges among the four records of the proposal are by
handle (`?uc-modalities`, `?uc-reify`).

Edges: `?uc-lag` 59 uses, 4 calls; `?uc-modalities` 11 uses, 1 call;
`?uc-reify` 5 cites, 41 uses, 4 calls; `?uc-157` 36 uses, 3 calls. Each
section's edges are those its brackets give, with the convention UC-157
followed: a call of `UC-147: Answer a question the agent raises` also uses
`UL-119: Record keeper`, and a call of `UC-88: Change the standing records`
also uses `UL-133: Standing record`, from the calling section; the call of
`?uc-modalities` uses UL-118 and UL-120, and of `?uc-reify` UL-137, as the
words of the call carry them. Edges held from no section, as UC-157's: the
actor and the guarantees.

## The vision path

The vision: "Every record keeper holds the whole truth of their system in
records that never contradict one another, each one short enough to read, and
the system they get back says what the records say." The new use case serves
its last clause.

No summary use case stands above it. `UC-88: Change the standing records` is
the summary above the record keeper's user goals on a record (rework.org,
2026-11-28), and changes records, not the reification. UC-157 is itself of
level Summary, but its trigger is the record keeper wanting the system to do
something new, and it calls no user goal. The new use case is drafted as a
user goal under no summary (question 5).

## `?uc-lag`: Bring the reification up to the standing records

Its steps, as the ruling gives them: read the modalities (calling
`?uc-modalities`); find the records accepted and withdrawn after the version
the reification last followed; reify the change those records make (calling
`?uc-reify`, which shows the record keeper the reification and takes their
agreement, as UC-157's steps 8 and 9 did); keep the version of the records as
the one the reification last followed.

It finds withdrawn records as well as accepted ones because a retirement
leaves no new record, yet the reification must stop citing what was retired;
`?uc-reify` step 1 finds those places from "the change".

Extensions:
- 3a: no version is kept in the system's AGENTS.md as the one the
  reification last followed (the first time on a system): the agent asks the
  record keeper which (question 3, ruled: ask).
- 3b: nothing accepted or withdrawn since: the agent says so; the use case
  succeeds.
- 4a: `?uc-reify` fails where the record keeper declines the reification
  (its 6a): the two settle what differs, the record keeper changes the
  standing records with each decision that belongs in a record, back to 3,
  where the new records are found with the rest. This names the failure and
  says only what the caller does, as
  `BR-125: A use case fails with a called subfunction unless it says otherwise`
  gives.

"A modality AGENTS.md doesn't name" is read as the system's AGENTS.md naming
no reification modality, which `?uc-modalities` 1a holds for both callers
(question 8).

## The shared subfunctions

UC-157 steps the new use case repeats, under BR-103 (a shared step with an
extension, or steps with their extensions, is a subfunction):
- step 2's reading of the modalities, with extension 2a: `?uc-modalities`;
- steps 4 (find each place citing a withdrawn record), 5 (name them, as
  `UI-82: The reply that names each place citing a withdrawn record` gives),
  6 (the plan), 7 (carry it out, with 7a, 7b, 7c), 8 (show the record keeper)
  and 9 (agrees): `?uc-reify`, renumbered 1 to 6, its extensions 4a, 4b, 4c,
  6a, each "back to" with them (4a1 back to 4, 4a1a1 back to 4a1, 4b2 back to
  1, 4c1 back to 4, 4c1a1 back to 4c1). The Business rules entry for BR-61
  moves with steps 6 and 7, now 3 and 4; the ADR-182 citations move with 7c.

Two subfunctions, not one: UC-157's step 3 (settle the change, change the
standing records) sits between the reading of the modalities and the rest.
Folding the reading into `?uc-reify` would move it after step 3 in UC-157,
a change to what UC-157 does (question 6).

9a's handling stays with each caller: in UC-157, 9a1 went back to step 3,
which is UC-157's own; `?uc-reify` 6a fails, and `?uc-157` 4a1 goes back to 3
as 9a1 did. Moving the settling into the subfunction with "back to 1" would
change UC-157's path (question 7).

`?uc-157`'s changed steps: 2 reads the records that bear on it and calls
`?uc-modalities`; 4 calls `?uc-reify`; old 5 to 9 go; extension 2a goes into
`?uc-modalities`; 7a, 7b, 7c go into `?uc-reify`; 9a becomes 4a, naming the
subfunction's failure, its step 4a1 unchanged; 1b and 1b1 go, with their
edges (question 4, ruled). Its fields, interests, 1a and 3a are unchanged; it has no Business rules section left.

## Candidate terms for the record keeper's "reification checkpoint"

None is written into the proposal. Each would be a term of
`BC-9: Record reification`, in the form
`IO-137: The text of a ubiquitous language record` gives. What it is: a
version, `UL-71: Version` (Record management), "The time a set of record and
status changes is written together."; what sets it apart is that the
reification was last brought up to the records at it. By
`ADR-187 §Consequences: Write each record change under a version of its own`,
"The version of the latest change is the version of the records", so the
phrase "the version of the records the reification last followed" says it with
existing terms, and the proposal uses that; a term is needed only if the
record keeper wants one word for it.

1. Reification checkpoint (the record keeper's word):

       The [[UL-71][version]] of the [[UL-99][records]] a [[UL-118][system's]] [[UL-137][reification]] was last brought up to.

   "the records accepted after the reification checkpoint" reads "the records
   accepted after the version of the records a system's reification was last
   brought up to". Checkpoint is a new word beside Version for one of them.

2. Reified version:

       The [[UL-71][version]] of the [[UL-99][records]] a [[UL-118][system's]] [[UL-137][reification]] was last brought up to.

   Built from Version and the verb sense of Reification ("reify: carry into
   what a system does"); it says it is a version.

3. Followed version:

       The [[UL-71][version]] of the [[UL-99][records]] a [[UL-118][system's]] [[UL-137][reification]] was last brought up to.

   Built on Version and the plain verb follow, as the proposal's phrase is.

None is spelled like a term of Record reification (Reification, Reification
modality, Reification map).

## Questions, and the record keeper's rulings

Ruled (record keeper, 2026-12-11, rework.org "On the reification-lag draft"):
- 1: no new term; it is a version (`UL-71: Version`); the phrase stays.
- 2: the version is kept in the system's AGENTS.md. Step 5 says so: "The
  agent keeps the version of the records in the system's AGENTS.md as the one
  the reification last followed."; 3a says "No version is kept in the
  system's AGENTS.md as the one the reification last followed:". Each adds a
  uses edge to `UL-118: System`. The guarantees name no place, and are
  unchanged.
- 3: the agent asks, as drafted.
- 4: `UC-157 §1b` and its step 1b1 go from `?uc-157`, with their edges; the
  new use case is the one path to that goal.
- 6, 7: as drafted.
- 5, 8, 9: logged, not in this proposal.

The questions as first put:


1. The term: no new term, the phrase "the version of the records the
   reification last followed" (as drafted); or one of the candidates above.

2. Where the version the reification last followed is kept, and how the agent
   reads it: in the system's AGENTS.md, in the reification map
   (`UL-113: Reification map`), in the records store, or elsewhere. Step 5
   says only that the agent keeps it.

   The vision: "the system they get back says what the records say."
   We are in `?uc-lag` step 5: the agent keeps the version of the records as
   the one the reification last followed.
   The words: `UL-71: Version` (Record management), `UL-137: Reification`
   (Record reification).
   The rule: the version the reification last followed is kept where the next
   run of the use case reads it (candidate).

   The one where Mara brings the reification up a second time
   Rule: the version the reification last followed is kept where the next run
   reads it (candidate).
   Given Mara brought the reification up to the standing records at the
   version of 10 December
     And the options are:
         (a) the version is kept in the system's AGENTS.md
         (b) the version is kept in the records store, beside the records
         (c) the version is kept in the reification map
   When Mara asks the agent, on 12 December, to bring the reification up to
   the standing records
   Then (a) the agent reads the version from AGENTS.md
      | (b) the agent reads the version from the records store
      | (c) the agent reads the version from the reification map

   Question: at the Then, (a), (b) or (c)?

3. The first run on a system, with no version kept (3a): the agent asks the
   record keeper which version (as drafted), or takes every standing record as
   new.

4. `UC-157 §1b` (the record keeper names an accepted proposal the
   reification does not yet follow) overlaps the new use case: it stays (as
   drafted), or goes once the new use case stands.

5. No summary use case stands above the new user goal; whether one should,
   above it and UC-157.

6. Two subfunctions (as drafted), or one, with the reading of the modalities
   as its first step, moving it after UC-157's step 3.

7. The record keeper declining the reification: each caller settles what
   differs on its own (as drafted, UC-157 back to its step 3), or the
   subfunction settles it and goes back to its step 1, which changes UC-157's
   path.

8. "A modality AGENTS.md doesn't name" read as AGENTS.md naming no
   modality (as drafted); if it means a record found at step 3 that bears on a
   modality AGENTS.md does not name, no extension holds it.

9. `UC-149 §9: Start a system's records from its reification` lists the
   changes to the reification the standing records call for, and keeps no
   version; whether it ends by keeping the version of the records as the one
   the reification last followed, or by calling the new use case. Not drafted.

## Other faults, listed, not fixed

- A call of `UC-151: Add a fact to the knowledge base` carries no uses edge to
  `UL-122: Knowledge base` from its step (UC-157 7a1a1 and 7c1a1, now
  `?uc-reify` 4a1a1 and 4c1a1), while calls of UC-147 and UC-88 carry uses
  edges for the terms their words say; kept as UC-157 had it.
- `UC-149 §2a, §3` read or choose the modalities in a way of their own
  (confirming them), not as `?uc-modalities` does; not a shared behaviour, so
  not changed.
