---
carried-out: false
---
1. See the fault: from service/, run the tests with TMPDIR naming an empty folder of the task's own and RECS_RELATE_BIN naming a file that is not there, and count the recs-test-* folders left in it: one for each test whose setup is RelateCase's.
2. Write the test that fails by it, as `BR-242: Code is written only after a failing test of it` has it, using RelateCase's setup as `BR-239: A test uses the tests' own fixtures and setup before adding its own` has it: a folder RelateCase gives a test is removed once the test ends though the test's relate serve did not start. Give the making of the folder a function of its own in service/test/support/relate_case.ex, which asks for the removal and then makes the folder, so that the test can reach it without a relate that is missing.
3. Have RelateCase's setup call that function before it starts anything, and look in service/test/ for each other place that makes a folder before it asks for its removal, putting it right the same way. No assertion of an existing test changes, as `BR-238: A test is removed or loosened only where a record it cites was withdrawn` has it.
4. Run step 1 again, and then the whole of the tests with relate found, each with TMPDIR naming an empty folder: neither leaves a folder of the tests' own, as `BR-241: Work is reported done only on checks run after its last change` has it.
