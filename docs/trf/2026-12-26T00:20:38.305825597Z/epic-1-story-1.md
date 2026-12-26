---
reviewed: c9a9349193a380467ffb9213a9cf1cd24a0e0bd6
---
The tasks of user story 1 of epic-1.md.

1. recs-db holds what `--service` names to the form of a place, and ends 3 with the one line that says it is none, for `BR-266 §3: --service names the service's place for one call of recs-db` and `UI-146 §6: The reply recs-db gives when the service cannot be reached or fails`. From inferences 250 to 253. Files: main.ex, place.ex, http.ex and cli.ex of recs_db/lib/recs_db/, and their tests.
2. check citations names of each record that no longer stands only what superseded it, for `UI-149: The reply that lists each edge to a record that no longer stands`. From inference 254. Files: service/lib/recs_service/reads.ex and edge_moves_reads_test.exs.
3. Each citation of a withdrawn record in service/, recs_db/ and README.md becomes one of its successor, and what the code does already of the new records cites them, with a test where none held it, for `BR-264 §2, §3, §4: A record change names only what the records store holds`, `BR-265 §1, §2: An identifier takes the place of a handle only inside an edge`, `UI-146 §5: The reply recs-db gives when the service cannot be reached or fails`, `UI-149: The reply that lists each edge to a record that no longer stands`, `IO-191: A revision as sent to the service`, `IO-192: An agreement or an abandonment as sent to the service` and the successors epics.md names. From inferences 255 to 258. Comments and tests alone change. It comes last, so that no task before it adds a citation it must move.
