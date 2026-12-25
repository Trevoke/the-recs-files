Set-up, once for the file; its commands are for bash. `BASE` is the revision epic 2's work starts from, `REV` the merged revision, which is the one checked. Only the tests of `service/` and `recs_db/` are read, and what changed in them from `BASE` to `REV`. The records are read from a records store made for the checks, the copy the checkout holds, and each test that is run makes a records store of its own, as `BR-247 §1: Reification checks run on a records store of their own` gives, in a network namespace of its own, so the live service is not met; each command keeps the user's own uid there. Six tests have another name at `REV` than at `BASE`: the table under task 2 of epic-2-story-3.md gives both. Check 1 needs it, and so does whoever runs epic-2-story-2-checks.md, whose lists find a test by its name at `BASE` and so pass over the six: each is looked up there by its new name. A message at a check written `assert PATTERN = expression` is read here for its words; that such a check does not show it is no fault here, nor is a helper the tests hold twice, as both are left for later.

    R=/home/stag/src/workbench/recs-files-relatedb; BASE=<revision>; REV=<the merged revision>
    S=$(realpath "$(mktemp -d)"); W=$S/w; mkdir "$S/home" "$S/was" "$S/tmp"
    git -C $R worktree add --detach $W $REV && cp -a $R/service/deps $W/service/deps
    E=$(cd $W/service && dirname "$(asdf which mix)"); L=$(cd $W/service && dirname "$(asdf which erl)")
    unshare -rn sh -c 'ip link set lo up; exec sleep infinity' & echo $! >$S/ns.pid; sleep 1
    in_ns() { nsenter -t $(cat $S/ns.pid) -U -n --preserve-credentials unshare -U --map-user=$(id -u) --map-group=$(id -g) env -u RECS_HOST -u RECS_PORT -u RECS_SERVICE HOME=$S/home PATH=$E:$L:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_HOME=$S/hex HEX_OFFLINE=1 RECS_RELATE_BIN=$R/.relate/bin/relate RECS_STORE=$S/store RECS_PLACE=http://127.0.0.1:4900 "$@"; }
    (cd $W/service && in_ns mix compile) && (cd $W/recs_db && in_ns mix escript.build)
    (cd $W/service && in_ns sh -c 'echo $$ >'$S'/service.pid; exec mix run --no-halt' </dev/null >$S/service.log 2>&1 &)
    db() { (cd $W/recs_db && in_ns ./recs-db --service http://127.0.0.1:4900 "$@" </dev/null); }
    for i in $(seq 60); do db proposals >/dev/null 2>&1 && break; sleep 1; done; db proposals >/dev/null || cat $S/service.log
    # try: runs tests of service/, each on a records store the test makes
    try() { (cd $W/service && in_ns env -u RECS_STORE -u RECS_PLACE TMPDIR=$S/tmp mix test "$@" </dev/null); }
    git -C $R archive $BASE service/test recs_db/test | tar -x -C $S/was
    # apart.exs: writes each test file into the folder given, with no comment and no check message, and prints each check that has a message: the file, its line, the check, its message
    cat >$S/apart.exs <<'EOF'
    [to | files] = System.argv()
    flat = fn x -> x |> Macro.to_string() |> String.replace(~r/\s+/, " ") end
    with_one = %{assert: 2, refute: 2, assert_received: 2, refute_received: 2, assert_receive: 3, refute_receive: 3, flunk: 1}
    for f <- files do
      {ast, said} =
        f |> File.read!() |> Code.string_to_quoted!() |> Macro.prewalk([], fn
          {k, m, args} = x, said when is_atom(k) and is_list(args) ->
            if with_one[k] == length(args) do
              check = {k, m, Enum.drop(args, -1)}
              {check, [{m[:line], flat.(check), flat.(List.last(args))} | said]}
            else
              {x, said}
            end
          x, said -> {x, said}
        end)
      out = Path.join(to, f)
      File.mkdir_p!(Path.dirname(out))
      File.write!(out, Macro.to_string(ast) <> "\n")
      for {line, check, message} <- Enum.reverse(said), do: IO.puts(Enum.join([f, line, check, message], "\t"))
    end
    EOF
    apart() { find service/test recs_db/test -name '*.ex' -o -name '*.exs' | sort | in_ns xargs elixir $S/apart.exs $1; }
    (cd $S/was && apart $S/code.was >$S/said.was); (cd $W && apart $S/code.now >$S/said.now)
    # anew: each check with a message whose message, or what it asserts, is not as it was at BASE
    awk -F'\t' 'NR == FNR {s[$1 FS $3 FS $4] = 1; next} !(($1 FS $3 FS $4) in s)' $S/said.was $S/said.now >$S/anew
    # one: the test of a file of service/ whose name opens so, run alone
    one() { try "$1:$(/usr/bin/grep -nF "test \"$2" $W/service/$1 | cut -d: -f1)" 2>&1 | tail -n 25; }
    status() { one test/recs_service/edge_moves_reads_test.exs 'cited-by and uses of all give each record with an edge with its own status, now'; }
    folder() { one test/recs_service/start_test.exs 'a records store that is a relative path is refused'; }
    # changed: runs one of the two on a changed copy of a file of service/lib/recs_service/, shows the change, and puts the file back: the file, the function the change is in, the change, the test
    changed() { sed -i "/def.* $2/,/^  end/$3" $W/service/lib/recs_service/$1; git -C $W diff -U0 -- service/lib; $4; git -C $W checkout -q -- service/lib; }
    today='s/status_of("r", "status")/String.replace(status_of("r", "status"), "WHERE sc.at <= datetime($p)", "")/'

At the end: `cd /`; `kill $(cat $S/service.pid)`, and once it is gone `kill $(cat $S/ns.pid)`; `pgrep -af "$S"` shows nothing; `git -C $R worktree remove --force $W`; `rm -rf $S`.

Before the first check, see that `cut -f1 $S/said.was | sort | uniq -c`, and the same of `$S/said.now`, name files of `service/test/` and of `recs_db/test/`, and that `$S/anew` and `diff -rq $S/code.was $S/code.now` are not empty: an empty list makes 1 to 4 hold for nothing. The lists show where to look, and a line in one is not yet a fault: each is judged by reading the test, and the record it cites with `db show`.

1. Run `diff -r -U3 $S/code.was $S/code.now`, what changed in the tests and in what they share, comments and check messages apart, and `git -C $R diff --stat $BASE $REV -- recs_db/test/fixtures`: for each line that opens with `-`, and each file `Only in` the first folder, the test is still there, under its name or the one the table gives it, and what the line asserted is still asserted there, by the same check or by one that fails wherever it failed, on what the test set up before or on more; no test is newly tagged to be skipped, and no helper or fixture lets through what it refused. As `BR-238 §1, §2: A test is removed or loosened only where a record it cites was withdrawn` gives, anything less is found only where `db show` says a record the test cited is superseded or retired. Fails where a check was dropped as another was added beside it, where a case was replaced by the new one and the old is tried nowhere, or where a pattern put in place of an equality leaves out a part of the value.
2. Run `cat $S/anew`, each check whose message, or what is asserted under it, changed: the message, its fourth field, says what the check, its third, asserts, read in the test with the values it compares, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` gives, and names no record as what refuses. Fails where the message says more than the check compares, such as "alone" where others would pass too, or a reason the check would not tell from another; where it says the contrary of what is awaited; or where one message was copied to a check that asserts something else.
3. Run `awk -F'\t' '$4 ~ /by (BC|UL|UC|BR|UI|SG|IO|DD|PERF|ADR)-[0-9]+|-[0-9]+.s rule/ {print $1 ":" $2, $4}' $S/said.now`: no message is shown, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` has the record a check rests on cited on a line above it and the message say what is asserted; the same on `$S/said.was` shows 19, so the command finds them. Then run `awk -F'\t' '$4 !~ /(^|[^a-z])(is|are|was|has|does|do|stays?|stands?|comes?|goes|holds?|gives?|names?|sends?|answers?|ends?|says?|said|shows?|lists?|makes?|leaves?|writes?|asks?|differ|sorts?|reads?|replaces)([^a-z]|$)/ {print $1 ":" $2, $4}' $S/said.now`, the messages in which none of the usual verbs is found: each still says what is asserted, by another verb, and not the case alone. Fails where a message is only "from the root", "ended by kill" or the name of a value, and the record keeper who sees the check fail has to open the test to know what was asserted.
4. Run `diff -r -U0 $S/code.was $S/code.now | /usr/bin/grep -E '^(\+\+\+|\+ .*(assert|refute|flunk))'`, the checks that are new or changed, by file: for each one new, open the record cited above it, and put the section cited the other way round, so that it says the contrary: the check would then be wrong, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` and `UL-129: Citation` give. Then run `try` with the files of `service/test/` it names, each path from `test/` on: no test fails, as `BR-238 §2: A test is removed or loosened only where a record it cites was withdrawn` has the cause of a failing test found. Fails where the new check passes whichever way the section is put, such as two moves sent in an order the reply would have by itself, or rests on a record not cited.
5. Run `status`: it passes. Then run `changed reads.ex 'stood_citing(conn' "$today" status` and `changed reads.ex 'current_citing(conn' "$today" status`, each of which has cited-by give, as of an earlier version, the status a record has today, the first for a record whose edge moved, the second for one whose edge did not: each shows a change of one line, and the test fails at a check of a read as of the version before the move, as `ADR-191 §Consequences: Keep a node for each move of an edge` has a record read back exactly as it stood, and `UI-132 §2: The reply that lists the records with an edge to a record` has the reply give the status of one that does not stand. Fails where the test passes on either copy, no status it lists having changed since that version. Where no change is shown, the code was written otherwise: make the same change by hand, and judge the test by that.
6. Run `folder`: it passes. Then run `changed config.ex 'store do' 's/^ *value ->$/&\n        File.mkdir_p!(named_store())/' folder` and `changed config.ex 'store do' 's/^ *value ->$/&\n        File.mkdir_p!(value)/' folder`, each of which refuses a relative `RECS_STORE` in the same words once it has made a folder, the first the one the file names, the second the one at the relative path: each shows a change of one line, and the test fails at a check that the folder is not there, as `BR-254 §5: RECS_STORE names another folder for the records store` has no records store written at either. Fails where the test passes on either copy, or where it fails on the first only because no file names a folder there. Where no change is shown, the code was written otherwise: make the same change by hand, and judge the test by that.
