---
reviewed: d068b2441adc9d7329108df206d2d3750dc0d4b7
---
The tasks of user story 1 of epic-1.md, in order: 4 rests on 3, and 3 on 2.

1. The four headings of docs/knowledge-base/ that `ADR-208: Build each binary with mix release, started by a program of our own` and `ADR-209: Carry Relate inside the service's binary` quote are there. From inference 330. Files: four new ones in docs/knowledge-base/.
2. On a machine that keeps no certificates of authorities, recs-db asks the service as it does anywhere else, for `ADR-170 §Context: Write the records service in Elixir`, "nothing else installed to run it". From inference 328. Files: recs_db/lib/recs_db/http.ex and recs_db/test/recs_db/main_test.exs.
3. One command builds recs-db-linux-amd64, one file that runs recs-db with no Erlang installed, for `ADR-208 §Decision, §Consequences: Build each binary with mix release, started by a program of our own` and `IO-193 §program, §platform: The files of a release of the recs files`. From inferences 323 to 327 and 329. Files: packaging/binary-start.sh, packaging/build-binary.sh, recs_db/mix.exs, recs_db/lib/recs_db/main.ex, recs_db/test/recs_db/binary_test.exs and recs_db/test/test_helper.exs.
4. The tests of recs-db's exit statuses, streams and replies run against that file, and README.md says how it is built, for `IO-182: Exit statuses and streams of recs-db`, `UI-126: The reply recs-db gives when it is called wrongly` and `UI-146: The reply recs-db gives when the service cannot be reached or fails`. Files: recs_db/test/recs_db/main_test.exs and README.md.
