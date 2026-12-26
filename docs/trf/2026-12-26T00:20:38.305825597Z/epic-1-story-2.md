---
reviewed: c9a9349193a380467ffb9213a9cf1cd24a0e0bd6
---
The tasks of user story 2 of epic-1.md, each a fault with a cause of its own; neither rests on the other, and both on the citations as user story 1 leaves them.

1. An answer recs-db writes into a file that its standard output shares with other commands stays whole, and in its turn, for `IO-182 §0, §1: Exit statuses and streams of recs-db`. From inference 259. Files: recs_db/lib/recs_db/main.ex, its test, and two headings of docs/knowledge-base/.
2. Where relate serve says that it listens and answers no connection, a start that fails and a running service that cannot come back say "relate serve did not answer", for `UI-143: The reply the service gives when a start fails`, `IO-185 §1: Exit status and stream of a start that fails`, `UI-145: The reply a running service gives when it cannot come back`, `IO-189 §1: Exit status and stream of a running service that cannot come back` and `BR-263: A running service that cannot come back ends, and says why`. From inferences 260 and 261. Files: service/lib/recs_service/start.ex, start_test.exs, and a new heading of docs/knowledge-base/.
