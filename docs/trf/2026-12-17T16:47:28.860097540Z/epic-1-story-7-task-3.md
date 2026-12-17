---
carried-out: 0c17968eed7d52d23d5b38a87e4aa12ac8b2c091
---
1. Write the tests that fail, for `UI-126: The reply recs-db gives when it is called wrongly` and `IO-182 §2: Exit statuses and streams of recs-db`, from inference 29: `cites` given --all ends 2 with 'cites was given the wrong arguments.', then the list, and sends nothing; the list gives `cites` --as-of alone, and `uses` and `cited-by` --all and --as-of as before; and `cites` without it lists an edge to a record that no longer stands, for `UI-128: The reply that lists a record's edges`.
2. Take --all from the options of `cites` and from its line of the list, in recs_db/lib/recs_db/cli.ex. A test that gave `cites` --all in a list of calls, for which `UI-129: The reply that lists the records with an edge to a record` was never its record, gives it --as-of or leaves it out.
