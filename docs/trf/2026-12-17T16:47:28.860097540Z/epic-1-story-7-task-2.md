---
carried-out: b05d34634d6fbe4f2ae7517160fdcbd5523ae0d6
---
1. Write the tests that fail, for `UI-126: The reply recs-db gives when it is called wrongly` and `IO-182 §2: Exit statuses and streams of recs-db`, from inference 28: `projection` given --proposed and --as-of together, in either order, with --json and without, ends 2 with 'projection was given the wrong arguments.', then the list, and sends nothing; each alone is sent as before; and the list gives the two as one or the other, for `ADR-192 §Consequences: Hold each proposal as a node, agreed to or abandoned whole` and `UI-112: The reply that lists a projection's records`.
2. Change recs-db's list and its reading of the options by it, in recs_db/lib/recs_db/cli.ex, where its other calls made wrongly are refused. The service stays as it is.
