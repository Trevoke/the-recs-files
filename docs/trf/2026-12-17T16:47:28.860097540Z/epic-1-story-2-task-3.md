---
carried-out: da7109a
---
Carried out in the worktree of epic 1, on its branch. The service running on 127.0.0.1:4790 is neither stopped nor restarted for it, nor written to; a service a step starts has a port, a records store and a RECS_RELATE_ADDRESS of its own, none of them 4790, 4791, bolt 17687 or bolt 17688. Each step writes its tests before it changes the code.

1. In service/test/rules/, beside the tests of the rules, write failing tests that the rows of a refusal naming records of several categories, two of one category with numbers letters would order the other way (9 and 10), come in the order of their identifiers, whole and exact, for `DD-63: Identifier`, from inference 8: for a rule whose rows are sorted by the record's prefix and number today, for one whose rows are sorted by the whole identifier, for a rule's second identifier, such as the record cited, and for the successors a row lists. They use the fixtures the tests hold.
2. Have each file under service/priv/rules/ that sorts by an identifier take its order from `RecsService.Ordering`, the prefixes written in that one place, as by `RecsService.Rules`'s load/1 putting `RecsService.Ordering`'s cypher/1 where the file asks for it, until the tests pass; a file that sorts by a section's key, a version or nothing keeps that. Cite `DD-63: Identifier` where the order is put in.
3. Add a test that no file under service/priv/rules/ orders by an identifier in any other way, so that a rule added later is found, for `DD-63: Identifier`.
4. Where an existing test pinned the order by letters, it asserts the exact new order, no row dropped, from `BR-238: A test is removed or loosened only where a record it cites was withdrawn`. Report each.
5. Run the whole test suites of the service and of recs-db and see them pass, for `BR-241: Work is reported done only on checks run after its last change`.
