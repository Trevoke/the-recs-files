---
reviewed: d3df7b31646ec49aea9345238d486f1608bf1df0
---
# Reading list

User story 1 of epic 3. Carried out once epics 1 and 2, trf-2026-12-27-search-model and trf-2026-12-27-images are merged into congruence, which is merged into this branch first.

Each opened with `recs-db show ID`:
- `UL-155: Ubiquitous language term`, `BR-294: A concept goes by one UL term`, `BR-295: New UL terms wait for the record keeper's agreement` and `BR-296: A candidate word is spelled like no UL term of its bounded context`
- `BR-297: A proposed record's text cites each UL term used and use case called`, `BR-299: A UL term belongs to one bounded context` and `BR-304: No two UL terms of one bounded context are spelled alike`
- `UC-219: Bring the reification up to the standing records`, `UC-305: Reify a change in the system's reification modalities` and `ADR-224: A plan keeps the citations it was written with`
- `ADR-201: Keep the version the reification last followed in a file of its own per reification modality`, `IO-211: A version file` and `IO-227: A reification map`

In the code, rules.ex of service/lib/recs_service/.

# Tasks

Each carried out by a Sonnet agent of its own, since its plan gives the exact scripts, and reviewed, read only, against the records by an Opus agent of its own.

1. The titles the service gives, the tests, the skills and README.md say UL term. Its plan is epic-3-story-1-task-1.md.
2. Every citation names a record that stands. Its plan is epic-3-story-1-task-2.md. It rests on task 1, which puts the same titles right in the code that task 2 puts right in its comments.
3. The version the reification follows is kept for skills and for code. Its plan is epic-3-story-1-task-3.md. It is carried out after the reification checks and the report.

The user story's reification checks are in epic-3-story-1-checks.md, left as they were written.
