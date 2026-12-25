Set-up, once for the file; its commands are for bash. `BASE` is the revision epic 2's work starts from, `REV` the merged revision, which is the one checked. Only the 28 test files named below are read: a test of any other file that cites no record is no fault here. No test is run. The records are read from a records store made for the checks, the copy the checkout holds, as `BR-247 §1: Reification checks run on a records store of their own` gives, in a network namespace of its own, so the live service is not met; each command keeps the user's own uid there. That every comment is a citation of a standing record, by its title and with keys it holds, is checked by epic-2-checks.md, run before these.

    R=/home/stag/src/workbench/recs-files-relatedb; BASE=<revision>; REV=<the merged revision>
    S=$(realpath "$(mktemp -d)"); W=$S/w; mkdir "$S/home" "$S/was"
    git -C $R worktree add --detach $W $REV && cp -a $R/service/deps $W/service/deps
    E=$(cd $W/service && dirname "$(asdf which mix)"); L=$(cd $W/service && dirname "$(asdf which erl)")
    unshare -rn sh -c 'ip link set lo up; exec sleep infinity' & echo $! >$S/ns.pid; sleep 1
    in_ns() { nsenter -t $(cat $S/ns.pid) -U -n --preserve-credentials unshare -U --map-user=$(id -u) --map-group=$(id -g) env -u RECS_HOST -u RECS_PORT -u RECS_SERVICE HOME=$S/home PATH=$E:$L:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_HOME=$S/hex HEX_OFFLINE=1 RECS_RELATE_BIN=$R/.relate/bin/relate RECS_STORE=$S/store RECS_PLACE=http://127.0.0.1:4900 "$@"; }
    (cd $W/service && in_ns mix compile) && (cd $W/recs_db && in_ns mix escript.build)
    (cd $W/service && in_ns sh -c 'echo $$ >'$S'/service.pid; exec mix run --no-halt' </dev/null >$S/service.log 2>&1 &)
    db() { (cd $W/recs_db && in_ns ./recs-db --service http://127.0.0.1:4900 "$@" </dev/null); }
    for i in $(seq 60); do db proposals >/dev/null 2>&1 && break; sleep 1; done; db proposals >/dev/null || cat $S/service.log
    git -C $R archive $BASE service | tar -x -C $S/was
    printf 'service/test/rules/%s_test.exs\n' a_proposal_retires_only_a_standing_record a_proposals_records_rest_only_on_standing_records_and_on_one_another a_proposed_record_belongs_to_one_proposal a_term_belongs_to_one_bounded_context belongs_to_runs_from_term_to_bounded_context cited_section_exists identifier_form identifier_unique one_status_change_per_change referenced_record_exists retirement_gives_reason revise_only_proposed status_move supersedes_standing >$S/named
    printf 'service/test/recs_service/%s_test.exs\n' proposals revise writer handles sequence stamp relate_process relate store_check change edge_moves_propose edge_moves_revise edge_moves edge_moves_reads >>$S/named
    # tests.exs: a line for each comment of each test, above it, above its describe or in it, and one for a test with none: the file, the test's line, its name, the comment's line, its record, its sections, its text
    cat >$S/tests.exs <<'EOF'
    for f <- System.argv() do
      src = File.read!(f)
      {ast, comments} = Code.string_to_quoted_with_comments!(src, token_metadata: true)
      at = Map.new(comments, &{&1.line, &1.text})
      lines = src |> String.split("\n") |> Enum.with_index(1) |> Map.new(fn {l, n} -> {n, String.trim(l)} end)
      above = fn n ->
        Stream.iterate(n - 1, &(&1 - 1))
        |> Enum.take_while(&(&1 > 0 and (Map.has_key?(at, &1) or String.starts_with?(lines[&1], "@"))))
        |> Enum.filter(&Map.has_key?(at, &1))
      end
      last = fn node ->
        {_, n} = Macro.prewalk(node, 0, fn
          {_, m, _} = x, n when is_list(m) -> {x, Enum.max([n, m[:line] || 0, m[:end][:line] || 0, m[:closing][:line] || 0])}
          x, n -> {x, n}
        end)
        n
      end
      {_, found} = Macro.prewalk(ast, [], fn
        {k, m, [name | [_ | _]]} = x, acc when k in [:test, :describe] -> {x, [{k, m[:line], last.(x), name} | acc]}
        x, acc -> {x, acc}
      end)
      say = fn n -> if is_binary(n), do: n, else: Macro.to_string(n) end
      for {:test, a, z, name} <- Enum.reverse(found) do
        group = Enum.find(found, fn {k, b, y, _} -> k == :describe and b < a and a <= y end)
        {of, title} = if group, do: {above.(elem(group, 1)), say.(elem(group, 3)) <> " / "}, else: {[], ""}
        own = Enum.uniq(Enum.sort(of ++ above.(a) ++ for(n <- a..z, Map.has_key?(at, n), do: n)))
        for n <- (if own == [], do: [nil], else: own) do
          text = String.trim_leading(at[n] || "", "#") |> String.trim()
          [id, on] = case Regex.run(~r/^([A-Z]+-\d+)(?: (§[^:]+))?: /u, text) do
            [_, id, on] -> [id, on]
            [_, id] -> [id, ""]
            nil -> ["", ""]
          end
          [f, a, String.replace(title <> say.(name), ~r/\s+/, " "), n, id, on, text] |> Enum.join("\t") |> IO.puts()
        end
      end
    end
    EOF
    (cd $S/was && in_ns xargs elixir $S/tests.exs <$S/named >$S/tests.was); (cd $W && in_ns xargs elixir $S/tests.exs <$S/named >$S/tests.now)
    # bare: the tests of a list that cite no record, with the heading of the knowledge base one may have
    bare() { awk -F'\t' '{k = $1 ":" $2 "\t" $3} !(k in t) {t[k] = ""; o[++n] = k} $5 != "" {c[k] = 1} $5 == "" && $7 != "" {t[k] = t[k] "\t" $7} END {for (i = 1; i <= n; i++) if (!(o[i] in c)) print o[i] t[o[i]]}' "$1"; }
    # gained: each comment that cites a record, of the tests that cited none at BASE
    awk -F'\t' 'NR == FNR {k = $1 FS $3; s[k] = 1; if ($5 != "") c[k] = 1; next} $5 != "" && ($1 FS $3 in s) && !($1 FS $3 in c)' $S/tests.was $S/tests.now >$S/gained

At the end: `cd /`; `kill $(cat $S/service.pid)`, and once it is gone `kill $(cat $S/ns.pid)`; `pgrep -af "$S"` shows nothing; `git -C $R worktree remove --force $W`; `rm -rf $S`.

Before the first check, see that `cut -f1 $S/tests.now | sort -u | wc -l` gives 28, and that `$S/gained` holds tests of `service/test/rules/` and of `service/test/recs_service/`, `cut -f1,2 $S/gained | sort -u | cut -f1 | uniq -c`: an empty list makes 2 to 5 hold for nothing. The lists show where to look, and a line in one is not yet a fault: each is judged by opening the record with `db show` and reading the test.

1. Run `bare $S/tests.now`, the tests that cite no record: for each, no standing record says what its checks assert, as `ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else` has the record a check rests on cited above it, and code that rests on none carry no comment. Look in the records the tests beside it cite, `awk -F'\t' '$5 != "" {print $1, $5}' $S/tests.now | sort -u`, and in those `db search` finds by the words of the test's name; the report of the test's task lists it among those that rest on none. A test whose checks all stand in a helper that has the citation above them is passed over, and so is one shown with a heading of `docs/knowledge-base/` where the entry alone establishes what it asserts. Fails where a record says it and the record keeper is not led there, the test's being in that report included.
2. Run `awk -F'\t' '$5 ~ /^BR-/ && $6 ~ /§[0-9]/ {print $5, $6, $1 ":" $2, $3}' $S/gained | sort -V`, the tests that came to cite an example of a business rule: for each, the test sets up what the example's Given says, does what its When says and asserts what its Then says, with records of its own in place of the example's, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` has a comment name the section carrying the claim, and `UL-143: Section` gives. Fails where the test plays out another example of the rule than the one named, or a case none of them holds, which rests on the Rule paragraph.
3. Run `awk -F'\t' '$5 !~ /^BR-/ || $6 !~ /§[0-9]/' $S/gained | awk -F'\t' '$1 != f {f = $1; n = 0; t = ""} $2 != t {t = $2; n++} n % 5 == 1'`, a sample: of each file's tests that came to cite something other than an example, in the order they stand, the first, the sixth, the eleventh and so on, each with all such citations. For each citation, put the section cited the other way round, so that it says the contrary: a check under the citation would then be wrong, and no other section of the record says more nearly what that check asserts, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` and `UL-129: Citation` give. Fails where the citation only sounds near, the record being of the same subject and the test passing whichever way it is put; where one of a file fails, read all of that file's.
4. Run `awk -F'\t' '{k = $1 ":" $2} !((k, $5) in s) {s[k, $5] = 1; c[k]++} {r[k] = r[k] "\n    " $4 ": " $7} END {for (k in c) if (c[k] > 1) print k r[k]}' $S/gained`, the tests that came to cite two records or more, each comment with its line: for each citation above the test, a check in it rests on that record; for each in the test, the check next below it does, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` has the record a check rests on cited on a line above it. Fails where one of the records is cited for what the test sets up and never asserts, or stands below the check that rests on it.
5. Run `awk -F'\t' '{k = $1 FS $2} NR == FNR {if ($5 ~ /^BR-/) b[k] = 1; next} !(k in b) {print $5, $6}' $S/gained $S/gained | sort | uniq -c`, the records cited by the tests that came to cite no business rule, and for each record `db cited-by <identifier> | /usr/bin/grep -E '^ *BR-'`, the business rules that lead to it: none of them is what the checks of those tests rest on, `awk -F'\t' '$5 == "<identifier>" {print $1 ":" $2, $3}' $S/gained` showing the tests, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` has the comment cite the business rule where the claim rests on one. Fails where a test asserts that something is refused, or is let through, and cites only the form of the file, the data or the reply, though a business rule says when.
