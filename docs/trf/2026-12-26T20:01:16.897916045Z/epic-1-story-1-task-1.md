---
carried-out: 19125d6bb15faead2c33cd1e980a2da3b7030080
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-26-one-service, on the branch trf-2026-12-26-one-service, all but the commit in one shell. Never print the environment. P is a new folder of your scratchpad, by its absolute path, outside any copy of the repository. No test may reach port 4790 of the machine, where the system's own service is, nor the record keeper's ~/.config, so every run of tests is in a network of its own, with a scratch HOME and XDG_CONFIG_HOME; the tools are named by their folders, as asdf finds none with another HOME. Never start, stop or restart the live service, and signal no process you did not start. The commands are

       main=/home/stag/src/workbench/recs-files-relatedb
       plan=docs/trf/2026-12-26T20:01:16.897916045Z/epic-1-story-1-task-1.md
       mkdir -p $P/home/.config $P/tmp $P/out
       [ -d service/deps ] || cp -a $main/service/deps service/deps
       elixir=$(cd service && asdf where elixir) erlang=$(cd service && asdf where erlang)
       export HOME=$P/home XDG_CONFIG_HOME=$P/home/.config TMPDIR=$P/tmp MIX_HOME=$elixir/.mix PATH=$erlang/bin:$elixir/bin:$PATH
       export RECS_RELATE_BIN=$main/.relate/bin/relate
       unset HISTFILE RECS_STORE RECS_PLACE RECS_DB_BINARY RECS_SERVICE_BINARY DO_NOT_TRACK RELATE_TELEMETRY
       own_network() { unshare --user --net --map-current-user --keep-caps sh -c 'ip link set lo up; exec setsid -w setpriv --inh-caps=-all --ambient-caps=-all "$@"' sh "$@"; }
       step() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan; }
       difference() { step $1 | sed -n '/^       diff --git/,$p' | sed -n 's/^       //p'; }
       script() { step $1 | sed -n '/^       python3 -I/,/^       END$/p' | sed 's/^       //'; }

The tests run in parts at once, each with a network, a HOME, a TMPDIR and a _build of its own; the longest file is run by its tests' lines, half and half, and whole_suite leaves out no test:

       part() { mkdir -p $P/$1/home/.config $P/$1/tmp && rm -rf "${P:?}/$1/_build" && cp -a service/_build $P/$1/_build && (cd service && export HOME=$P/$1/home XDG_CONFIG_HOME=$P/$1/home/.config TMPDIR=$P/$1/tmp MIX_BUILD_ROOT=$P/$1/_build && shift && own_network mix test "$@") >$P/out/$1.txt 2>&1; }
       longest=test/recs_service/start_copy_test.exs
       half() { grep -nE '^ +test "' service/$longest | cut -d: -f1 | awk -v half=$1 'NR % 2 == half { printf ":%s", $0 }'; }
       sums() { tail -qn 1 $P/out/one.txt $P/out/two.txt $P/out/three.txt; tail -qn 1 $P/out/one.txt $P/out/two.txt $P/out/three.txt | awk '{ t += $1; f += $3 } END { print t " tests in all, " f " failures" }'; }
       three_files() { part one $longest$(half 0) & part two $longest$(half 1) & part three test/recs_service/copy_test.exs test/recs_service/check_copy_test.exs & wait; sums; }
       whole_suite() { part one $longest$(half 0) & part two $longest$(half 1) & part three $(cd service && find test -name '*_test.exs' | grep -vxF $longest | sort) & wait; sums; }

Before any run of tests, `own_network curl -s -m 2 http://127.0.0.1:4790/; echo $?` gives 7, as nothing answers there; and `(cd service && MIX_ENV=test own_network mix compile)` ends 0. A run that takes more than two minutes goes in the background, its output to a file of $P.

1. The tests that show only the comparison, or the mending of a replacement cut short, go, as `BR-270: A start reads the copy only where the records store is missing` has neither. `script 1 | bash` takes 30 of the 80 tests written in service/test/recs_service/start_copy_test.exs out, with their citations and helpers, and leaves beside! and ahead_of!, which others use; `grep -cE '^ +test "' service/$longest` then gives 50, and no other file changes. They are the 17 it names; and the 13 of a records store set aside, from the first helper of those to latin1_service.

       python3 -I - <<'END'
       import re
       F = 'service/test/recs_service/start_copy_test.exs'
       s = open(F, encoding='utf-8').read()
       def out(i, j):
           global s
           s = s[:i] + s[j:]
       def between(a, b):
           i = s.index(a)
           out(i, s.index(b, i))
       def test(title):
           assert s.count('test "' + title) == 1, title
           at = s.index('test "' + title)
           first = s.rindex('\n', 0, at) + 1
           last = s.index('\n  end\n\n', at) + 7
           while (before := s.rindex('\n', 0, first - 1) + 1) and s[before:first].lstrip().startswith('#'): first = before
           out(first, last)
       between('  @chars String.duplicate', '  defp latin1_service')
       between('  defp proposal_made!', '  # BR-249 §1, §6, §7')
       between('  defp folder_with_lock!', '  # UC-251 §4: Start the records service\n  # BR-249')
       for title in '''a records store and a copy that each hold a rule of their own are refused
       a copy with one more rule replaces a records store as it was copied
       a copy that holds no record change is started on the records store
       a start that holds the records store removes the folders beside it
       a clone folder is not removed by a start that does not hold the records store
       a clone that holds more than the records store
       a copy that gains a record change as a start compares it replaces
       a start ended by kill -KILL or kill -TERM as it holds a clone
       a records store whose last folder name holds ü is mended
       a records store that is a link to a folder whose name holds ü is mended
       a copy with one more rule replaces a records store of mode 0750
       a copy that differs from a records store by a proposal alone
       a copy that cannot be taken is refused for a records store of one rule
       a start cut short at each step of the replacement
       of two starts with a copy of more
       a records store set aside once the records store is held
       a records store that is a link to a folder whose name is not UTF-8 is refused with'''.split('\n'):
           test(title)
       s = s.replace('  defp latin1_service', '''  defp beside!, do: make_folder!("recs-test-store-parent")
       
         defp ahead_of!(base) do
           ahead = store_as_copied!(base)
           [added] = write_rules!(ahead, [Enum.at(@titles, 1)])
           {ahead, added}
         end
       
         defp latin1_service''', 1)
       open(F, 'w', encoding='utf-8').write(s)
       END

2. The other tests, for `UC-261 §1a1, §3, §3a, §3a1, §3b, §3b1, §3c, §3c1, §4a1: Start the records service`, `BR-270 §1, §2, §3, §4: A start reads the copy only where the records store is missing`, `BR-271 §1, §2, §3, §4: The records store's folder is the service's own, and is replaced whole` and `BR-272: A first start with no copy makes an empty records store`. `difference 2 | git apply --whitespace=nowarn`. A test of a records store that is replaced becomes one of a records store that is missing; a records store that is there is started on in five cases, with a relate whose clone fails, so that a start that asks for one is found out. The tests of the latest version, which only the check of a copy still asks, move to check_copy_test.exs. `three_files` gives, in two to three minutes, 31 tests, 5 failures, 31 tests, 8 failures, and 13 tests, 1 failure: "75 tests in all, 14 failures". The 14, by `grep -hE '^ +[0-9]+\) test' $P/out/*.txt`, are those of: a records store that is there; the file a person put in the folder, that stays, that goes, and with no copy; a file whose name is not UTF-8; lock files and folders alone; a first start cut short; another start that makes the records store first; the three of data files no manifest.json names; a copy that cannot be taken; the link to a folder whose name is not UTF-8; and the latest version, as RecsService.CheckCopy is not there.

       diff --git a/service/test/recs_service/check_copy_test.exs b/service/test/recs_service/check_copy_test.exs
       index f780c2af..7901aff2 100644
       --- a/service/test/recs_service/check_copy_test.exs
       +++ b/service/test/recs_service/check_copy_test.exs
       @@ -3,7 +3,7 @@ defmodule RecsService.CheckCopyTest do
        
          import Plug.Test
        
       -  alias RecsService.{Config, RelateProcess, Web, Writer}
       +  alias RecsService.{CheckCopy, Config, RelateProcess, Web, Writer}
        
          @lock_files [".cypherlite.lock", "wal/.cypherlite.lock"]
          @held_files @lock_files ++ [".cypherlite.writer", "wal/.cypherlite.writer"]
       @@ -57,9 +57,27 @@ defmodule RecsService.CheckCopyTest do
        
          defp checked(ctx, copy), do: check(ctx, "?" <> URI.encode_query(copy: copy))
        
       -  # UC-259 §8: Agree to a proposal
       +  # ADR-205 §Decision: Take each record change's version from Relate's clock
       +  test "the latest version is that of the last record change, a proposal, a revision, an agreement or an abandonment, and none where there is no record change", ctx do
       +    assert CheckCopy.latest(ctx.conn) == nil, "a records store with no record change gives nil"
       +
       +    rule = draft("BR", "?first")
       +    {:ok, %{proposal: proposal, version: proposed}} = propose(ctx.writer, [rule | use_case_leading_to([rule], "?leading")])
       +    assert CheckCopy.latest(ctx.conn) == proposed, "a proposal's version is the latest"
       +
       +    for {said, change} <- [{"a revision", &revise(&1, proposal, %{"title" => "A new title"})}, {"an agreement", &agree(&1, proposal)}] do
       +      {:ok, %{version: version}} = change.(ctx.writer)
       +      assert CheckCopy.latest(ctx.conn) == version, "#{said} gives the latest"
       +    end
       +
       +    other = draft("BR", "?second")
       +    {:ok, %{proposal: proposal}} = propose(ctx.writer, [other | use_case_leading_to([other], "?leading")])
       +    {:ok, %{version: abandoned}} = abandon(ctx.writer, proposal)
       +    assert CheckCopy.latest(ctx.conn) == abandoned, "an abandonment gives the latest"
       +  end
       +
       +  # UC-262 §8: Agree to a proposal
          # UI-150 §1: The reply that says whether the copy holds a record change the records store lacks
       -  # BR-249 §2: Starting the records service loses no record change
          test "a copy of the records store holds no record change it lacks, as made and once the records store has gone on, and one that holds no record change neither", ctx do
            empty = copy_of!(ctx.store)
            late_book_fined!(ctx.writer, %{"title" => "A late book is fined"})
       @@ -73,9 +91,8 @@ defmodule RecsService.CheckCopyTest do
            assert checked(ctx, copy) == {200, @holds_none}, "a copy the records store has gone on from holds none it lacks"
          end
        
       -  # UC-259 §8b: Agree to a proposal
       +  # UC-262 §8b: Agree to a proposal
          # UI-150: The reply that says whether the copy holds a record change the records store lacks
       -  # BR-249 §1, §3: Starting the records service loses no record change
          test "a copy with a record change of its own holds one the records store lacks, whether or not the records store has one the copy lacks", ctx do
            late_book_fined!(ctx.writer, %{"title" => "A late book is fined"})
            copy = ahead_of!(ctx.store, "A reserved book is refused")
       @@ -87,7 +104,7 @@ defmodule RecsService.CheckCopyTest do
            assert checked(ctx, copy) == {200, @holds_one}, "a copy holds one the records store lacks where each holds one the other lacks"
          end
        
       -  # UC-259 §8b1, §8c1: Agree to a proposal
       +  # UC-262 §8b1, §8c1: Agree to a proposal
          # ADR-203 §Consequences: Copy the records store with relate clone while the service runs
          # docs/knowledge-base/writing-a-fresh-checkouts-two-lock-files-and-cloning-it-changes-nothing-git-holds-and-the-version-of-its-latest-change-is-read-without-its-sections.org: Writing a fresh checkout's two lock files and cloning it changes nothing git holds, and the version of its latest change is read without its sections
          test "a check adds the two lock files to the copy and changes nothing else in it, leaves the records store alone beside itself, and the service writes on", ctx do
       @@ -103,7 +120,7 @@ defmodule RecsService.CheckCopyTest do
            assert %{"?late" => _} = late_book_fined!(ctx.writer, %{"title" => "A lost book is replaced"}), "the service still writes"
          end
        
       -  # UC-259 §8a: Agree to a proposal
       +  # UC-262 §8a: Agree to a proposal
          # UI-150 §2: The reply that says whether the copy holds a record change the records store lacks
          test "where what is there is the records store itself, by its path or a link, there is no copy", ctx do
            link = Path.join(make_folder!("recs-test-check-copy"), "store")
       @@ -114,7 +131,7 @@ defmodule RecsService.CheckCopyTest do
            end
          end
        
       -  # UC-259 §8c: Agree to a proposal
       +  # UC-262 §8c: Agree to a proposal
          # UI-150 §3: The reply that says whether the copy holds a record change the records store lacks
          # docs/knowledge-base/a-git-merge-of-two-copies-of-records-store-conflicts-and-the-half-merged-copy-cannot-be-read-until-one-side-is-taken-whole.org: A git merge of two copies of records/store conflicts, and the half-merged copy cannot be read until one side is taken whole
          test "a copy that cannot be read is said so, with the cause a start gives and not the copy's path before it", ctx do
       @@ -158,7 +175,7 @@ defmodule RecsService.CheckCopyTest do
            for query <- ["", "?copy="], do: assert({400, %{"error" => "check copy needs copy"}} = check(ctx, query))
          end
        
       -  # UC-259 §8, §8b: Agree to a proposal
       +  # UC-262 §8, §8b: Agree to a proposal
          # UI-150 §1: The reply that says whether the copy holds a record change the records store lacks
          test "a running service checks a copy against the records store it writes, and answers on", ctx do
            late_book_fined!(ctx.writer, %{"title" => "A late book is fined"})
       diff --git a/service/test/recs_service/copy_test.exs b/service/test/recs_service/copy_test.exs
       index e75917ef..1d82f49e 100644
       --- a/service/test/recs_service/copy_test.exs
       +++ b/service/test/recs_service/copy_test.exs
       @@ -16,32 +16,16 @@ defmodule RecsService.CopyTest do
            head <> Integer.to_string(rem(String.to_integer(last) + 1, 10)) <> "Z"
          end
        
       -  # ADR-205 §Decision: Take each record change's version from Relate's clock
       -  test "a records store that holds no record change has no latest version", %{conn: conn} do
       -    assert Copy.latest(conn) == nil, "a records store with no record change gives nil"
       -  end
       -
          # ADR-204 §Consequences: Write each record change under a version of its own
       -  # BR-249 §6, §7: Starting the records service loses no record change
       -  test "the latest version is that of the last record change, and each record change's version is held", %{conn: conn, writer: writer} do
       +  test "each record change's version is held", %{conn: conn, writer: writer} do
            {:ok, %{proposal: proposal} = proposed} = propose(writer, rule("?first"))
            first = proposed.version
       -    assert Copy.latest(conn) == first, "a proposal's version is the latest"
        
            revised = version!(revise(writer, proposal, %{"title" => "A new title"}))
       -    assert Copy.latest(conn) == revised, "a revision of the title alone gives the latest"
       -
            revised_again = version!(revise(writer, proposal, %{"title" => "Another title"}))
       -    assert Copy.latest(conn) == revised_again, "a second revision gives the latest"
       -
            agreed = version!(agree(writer, proposal))
       -    assert Copy.latest(conn) == agreed, "an agreement gives the latest"
       -
            {:ok, %{proposal: other} = proposed_other} = propose(writer, rule("?second"))
       -    assert Copy.latest(conn) == proposed_other.version, "another proposal gives the latest"
       -
            abandoned = version!(abandon(writer, other))
       -    assert Copy.latest(conn) == abandoned, "an abandonment gives the latest"
        
            versions = [first, revised, revised_again, agreed, proposed_other.version, abandoned]
        
       @@ -61,8 +45,8 @@ defmodule RecsService.CopyTest do
            assert Copy.holds?(conn, version), "a move's node carries the version"
          end
        
       -  # BR-249 §5: Starting the records service loses no record change
       -  # UC-251 §4a, §4a1: Start the records service
       +  # BR-271: The records store's folder is the service's own, and is replaced whole
       +  # UC-261 §4a, §4a1: Start the records service
          # UI-143: The reply the service gives when a start fails
          test "a rename that finds a disk mounted on the records store's folder is refused by saying so, with the records store as given" do
            assert Copy.refusal("/disk/store/.", "/disk/store", :ebusy) ==
       diff --git a/service/test/recs_service/start_copy_test.exs b/service/test/recs_service/start_copy_test.exs
       index c305ba70..a03876d7 100644
       --- a/service/test/recs_service/start_copy_test.exs
       +++ b/service/test/recs_service/start_copy_test.exs
       @@ -102,14 +102,6 @@ defmodule RecsService.StartCopyTest do
            reply
          end
        
       -  defp each_lacks(store, copy) do
       -    [
       -      @did_not_start <>
       -        "the records store it writes, at #{store}, and the copy, at #{copy}, each hold a record change the other lacks; neither was changed",
       -      "to start on one, move the other to another folder and start the service again, then propose again what only the one you moved held"
       -    ]
       -  end
       -
          defp earlier_shape(copy) do
            [
              @did_not_start <>
       @@ -150,84 +142,87 @@ defmodule RecsService.StartCopyTest do
            store
          end
        
       -  # UC-251 §1a, §1a1: Start the records service
       +  # UC-261 §1a, §1a1: Start the records service
          # BR-256 §2: However the service ends, nothing it started still holds its records store
       -  # BR-249 §2: Starting the records service loses no record change
       +  # BR-270 §1: A start reads the copy only where the records store is missing
          # UI-143 §4: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
       -  test "a start ended by kill -KILL as the copy is cloned, or kill -TERM then or as the clone is held, leaves no relate serve, and the next gives each rule; on SIGTERM it ends 1 and says that it was stopped first, that line alone" do
       +  test "a start ended by kill -KILL or kill -TERM as the copy is cloned or the clone is held leaves no records store and the copy, which the next start takes; on SIGTERM it ends 1 and says that it was stopped first, that line alone" do
            base = store_with!([Enum.at(@titles, 0)])
       -    {ahead, added} = ahead_of!(base)
       -    rules = [rule_id(base), added]
        
       -    for {signal, moment, called} <- [
       -          {"KILL", "as the copy is cloned", "'clone '*"},
       -          {"TERM", "as the copy is cloned", "'clone '*"},
       -          {"TERM", "as the clone is held", "'serve '*.copy-*"}
       -        ] do
       -      store = store_as_copied!(ahead)
       -      {folder, _} = worktree!(base)
       +    for signal <- ["KILL", "TERM"], {moment, called} <- [{"as the copy is cloned", "'clone '*"}, {"as the clone is held", "'serve '*.copy-*"}] do
       +      {folder, copy} = worktree!(base)
       +      copy_before = snapshot(copy)
       +      store = Path.join(beside!(), "store")
              {relate, held} = relate_held_at!(called)
              begun = begin_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate}, folder)
       -      assert [_ | _] = relate_serve_held(store), "a relate serve holds the records store"
              stop_held!(begun, held, signal)
        
       -      assert relate_serves_gone?(store), "after kill -#{signal} #{moment} no relate serve holds the records store within 5 seconds"
       -      if signal == "TERM", do: assert({moment, refused_line!(await_started(begun))} == {moment, @stopped_first})
       -      answers!(run_service(%{"RECS_STORE" => store}, folder), rules, "the next start gives each rule, after kill -#{signal} #{moment}")
       +      ended = await_started(begun)
       +      if signal == "TERM", do: assert({moment, refused_line!(ended)} == {moment, @stopped_first})
       +      refute File.exists?(store), "the records store is not there, after kill -#{signal} #{moment}"
       +      assert snapshot(copy) == copy_before, "the copy is as it was, after kill -#{signal} #{moment}"
       +      answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the next start gives the rule, after kill -#{signal} #{moment}")
            end
          end
        
       -  # UC-251 §3, §4: Start the records service
       -  # BR-249 §2, §8: Starting the records service loses no record change
       -  test "a records store with one more rule than the copy is started as it is, and the copy is left with its two lock files" do
       +  # BR-270 §2, §3, §4: A start reads the copy only where the records store is missing
       +  # UC-261 §3, §4: Start the records service
       +  test "a records store that is there is started on as it is, and the copy is left as it was, whatever each holds" do
            base = store_with!([Enum.at(@titles, 0)])
       -    store = store_as_copied!(base)
       -    [ahead] = write_rules!(store, [Enum.at(@titles, 1)])
       -    {folder, copy} = worktree!(base)
       -    before = snapshot(copy)
       +    {ahead, _} = ahead_of!(base)
       +    other = store_as_copied!(base)
       +    write_rules!(other, [Enum.at(@titles, 2)])
       +    [first, added, others] = @titles
        
       -    reply = answer(run_service(%{"RECS_STORE" => store}, folder))
       +    cases = [
       +      {"the records store holds one more", ahead, base, [first, added], []},
       +      {"the copy holds one more", base, ahead, [first], [added]},
       +      {"each holds one the other lacks", ahead, other, [first, added], [others]},
       +      {"the records store holds no record change", store_with!([]), base, [], [first]},
       +      {"the copy cannot be read", base, :unreadable, [first], []}
       +    ]
        
       -    assert reply =~ ahead, "the records store's rule is given"
       -    assert snapshot(copy) == before, "the copy is as it was but for its lock files"
       -    assert File.read!(Path.join(copy, ".cypherlite.lock")) == "CYPHERLITE-LOCK-v1 root\n", "the copy's lock file names its root role"
       -    assert File.read!(Path.join(copy, "wal/.cypherlite.lock")) == "CYPHERLITE-LOCK-v1 wal\n", "the copy's write-ahead log lock file names its wal role"
       -    assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store"
       -  end
       +    for {said, store_from, copy_from, given, not_given} <- cases do
       +      store = store_as_copied!(store_from)
       +      {folder, copy} = worktree!(if(copy_from == :unreadable, do: base, else: copy_from))
       +      if copy_from == :unreadable, do: File.write!(Path.join(copy, "manifest.json"), "<<<")
       +      {store_before, copy_before} = {snapshot(store), bytes(copy)}
        
       +      started = run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_cloning("exit 1")}, folder)
        
       +      assert match?({:answering, _}, started), "the service answers, and does not end with #{inspect(started)}: #{said}"
       +      reply = answer(started)
       +      for title <- given, do: assert(reply =~ title, "each rule of the records store is given: #{said}")
       +      for title <- not_given, do: refute(reply =~ title, "no rule the copy alone holds is given: #{said}")
       +      assert snapshot(store) == store_before, "the records store is as it was: #{said}"
       +      assert bytes(copy) == copy_before, "the copy is byte for byte as it was, and holds no lock file: #{said}"
       +      assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store: #{said}"
       +    end
       +  end
        
       -  # UC-251 §3e, §3e1: Start the records service
       +  # UC-261 §3c, §3c1: Start the records service
          # UI-143: The reply the service gives when a start fails
       -  test "a copy whose manifest.json cannot be read is refused with its path, for a records store there and not there" do
       -    base = store_with!([Enum.at(@titles, 0)])
       -    there = store_as_copied!(base)
       -    not_there = Path.join(make_folder!("recs-test-store-parent"), "store")
       -
       -    for store <- [there, not_there] do
       -      {folder, copy} = worktree!(base)
       -      File.write!(Path.join(copy, "manifest.json"), "<<<")
       -      {store_before, copy_before} = {snapshot(store), snapshot(copy)}
       +  test "a copy whose manifest.json cannot be read is refused with its path, where the records store is not there" do
       +    {folder, copy} = worktree!(store_with!([Enum.at(@titles, 0)]))
       +    File.write!(Path.join(copy, "manifest.json"), "<<<")
       +    copy_before = snapshot(copy)
       +    store = Path.join(beside!(), "store")
        
       -      assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) ==
       -               [@did_not_start <> copy <> ": Failed to clone database: storage error: expected value at line 1 column 1"]
       +    assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) ==
       +             [@did_not_start <> copy <> ": Failed to clone database: storage error: expected value at line 1 column 1"]
        
       -      assert snapshot(store) == store_before, "the records store is as it was"
       -      assert snapshot(copy) == copy_before, "the copy is as it was"
       -    end
       +    assert snapshot(store) == :absent, "the records store is still not there"
       +    assert snapshot(copy) == copy_before, "the copy is as it was"
          end
        
       -
       -  # UC-251 §2, §2d1, §2e1, §3: Start the records service
       +  # UC-261 §2, §2d1, §2e1, §3: Start the records service
          # UI-143 §5, §7: The reply the service gives when a start fails
          # IO-187 §host: The file that names the service's place
          # UI-143: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
       -  test "a start whose place is refused, or has no address, replaces no records store with a copy that is ahead of it, and changes neither" do
       +  test "a start whose place is refused, or has no address, makes no records store of the copy" do
            base = store_with!([Enum.at(@titles, 0)])
       -    ahead = store_as_copied!(base)
       -    write_rules!(ahead, [Enum.at(@titles, 1)])
            no_address = "http://999.1.1.1:#{free_port()}"
        
            for {given, content, line} <- [
       @@ -235,24 +230,22 @@ defmodule RecsService.StartCopyTest do
                  {nil, "127.0.0.1:4800\n", &(&1 <> " does not name a place: 127.0.0.1:4800")},
                  {no_address, nil, fn _ -> no_address <> ": non-existing domain" end}
                ] do
       -      store = store_as_copied!(base)
       -      {folder, copy} = worktree!(ahead, content)
       +      store = Path.join(beside!(), "store")
       +      {folder, copy} = worktree!(base, content)
              file = Path.join(Path.dirname(folder), "docs/records-service.place")
              before = {snapshot(store), snapshot(copy)}
        
              assert refused_line!(run_service(%{"RECS_STORE" => store, "RECS_PLACE" => given}, folder)) == @did_not_start <> line.(file)
              assert {snapshot(store), snapshot(copy)} == before, "the records store and the copy are as they were"
       -      assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store"
       +      assert File.ls!(Path.dirname(store)) == [], "nothing is made where the records store is to be"
            end
          end
        
       -  # UC-251 §2f, §2f1, §3: Start the records service
       +  # UC-261 §2f, §2f1, §3: Start the records service
          # UI-143 §8, §9: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
       -  test "a start whose place is taken, or cannot be had, replaces no records store with a copy that is ahead of it, and what holds the place answers on" do
       +  test "a start whose place is taken, or cannot be had, makes no records store of the copy, and what holds the place answers on" do
            base = store_with!([Enum.at(@titles, 0)])
       -    ahead = store_as_copied!(base)
       -    write_rules!(ahead, [Enum.at(@titles, 1)])
            {:answering, %{http_port: port}} = holder = run_service()
            taken = "http://127.0.0.1:#{port}"
            elsewhere = "http://192.0.2.1:#{port}"
       @@ -262,13 +255,13 @@ defmodule RecsService.StartCopyTest do
                  {nil, taken <> "\n", taken <> " is taken; to name another place, write it in docs/records-service.place"},
                  {elsewhere, nil, elsewhere <> ": can't assign requested address"}
                ] do
       -      store = store_as_copied!(base)
       -      {folder, copy} = worktree!(ahead, content)
       +      store = Path.join(beside!(), "store")
       +      {folder, copy} = worktree!(base, content)
              before = {snapshot(store), snapshot(copy)}
              started = run_service(%{"RECS_STORE" => store, "RECS_PLACE" => given}, folder)
        
              assert {snapshot(store), snapshot(copy)} == before, "the records store and the copy are as they were"
       -      assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store"
       +      assert File.ls!(Path.dirname(store)) == [], "nothing is made where the records store is to be"
              assert refused_line!(started) == @did_not_start <> why
              assert http_get(port, "/projections/ADR") =~ ~r/\AHTTP\/1\.[01] 200 /, "what holds the place answers on"
            end
       @@ -276,14 +269,13 @@ defmodule RecsService.StartCopyTest do
            stop_service(holder)
          end
        
       -  # UC-251 §2, §2f, §2f1, §3: Start the records service
       +  # UC-261 §2, §2f, §2f1, §3: Start the records service
          # UI-143 §9: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
       -  test "a start has its place before it compares the records store with the copy, and another start there is refused as taken meanwhile" do
       +  test "a start has its place before it reads the copy, and another start there is refused as taken meanwhile" do
            base = store_with!([Enum.at(@titles, 0)])
       -    {ahead, added} = ahead_of!(base)
       -    store = store_as_copied!(base)
       -    {folder, _} = worktree!(ahead)
       +    store = Path.join(beside!(), "store")
       +    {folder, _} = worktree!(base)
            slow = relate_cloning("#{RecsService.Config.relate_bin()} \"$@\"\nstatus=$?\nsleep 4\nexit $status")
            place = "http://127.0.0.1:#{free_port()}"
        
       @@ -293,7 +285,7 @@ defmodule RecsService.StartCopyTest do
            assert refused_line!(run_service(%{"RECS_PLACE" => place})) ==
                     @did_not_start <> place <> " is taken; to name another place, set RECS_PLACE to it"
        
       -    answers!(await_started(first), added, "the first gives the added rule")
       +    answers!(await_started(first), rule_id(base), "the first gives the copy's rule")
          end
        
          defp rule_id(store) do
       @@ -306,8 +298,8 @@ defmodule RecsService.StartCopyTest do
            id
          end
        
       -  # BR-249: Starting the records service loses no record change
       -  # UC-251 §3a: Start the records service
       +  # BR-270: A start reads the copy only where the records store is missing
       +  # UC-261 §3, §4: Start the records service
          # BR-254 §1: RECS_STORE names another folder for the records store
          test "where the copy is the records store itself, by its path or a link, or there is no copy, relate is not asked to clone" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -328,24 +320,17 @@ defmodule RecsService.StartCopyTest do
            assert answer(run_service(Map.put(script, "RECS_STORE", store), no_copy)) =~ id, "no copy gives the records store's rule"
          end
        
       -  # BR-249: Starting the records service loses no record change
       -  # UC-251 §3, §3e, §3e1: Start the records service
       -  # BR-254 §1: RECS_STORE names another folder for the records store
       -  test "a records store and a copy apart are compared by relate clone, which is asked" do
       -    base = store_with!([Enum.at(@titles, 0)])
       -    store = store_as_copied!(base)
       -    {folder, copy} = worktree!(base)
       -
       -    [line] = refused_lines(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_cloning("exit 1")}, folder))
       -
       -    assert String.starts_with?(line, @did_not_start <> copy <> ":"), "the copy that relate clone could not read is named"
       +  # UC-261 §3c, §3c1: Start the records service
       +  # UI-143: The reply the service gives when a start fails
       +  test "a copy that relate clone cannot read, and says nothing of, is named with what relate clone ended with" do
       +    {folder, copy} = worktree!(store_with!([Enum.at(@titles, 0)]))
       +    env = %{"RECS_STORE" => Path.join(beside!(), "store"), "RECS_RELATE_BIN" => relate_cloning("exit 1")}
        
       -    # UI-143: The reply the service gives when a start fails
       -    assert line == @did_not_start <> copy <> ": relate clone ended with exit status 1", "the copy, and what relate clone ended with, are said"
       +    assert refused_line!(run_service(env, folder)) == @did_not_start <> copy <> ": relate clone ended with exit status 1"
          end
        
       -  # UC-251 §3d, §3d1: Start the records service
       -  # BR-253 §1: A first start with no copy makes an empty records store
       +  # UC-261 §3b, §3b1: Start the records service
       +  # BR-272 §1: A first start with no copy makes an empty records store
          # BR-254 §1: RECS_STORE names another folder for the records store
          test "a records store that is not there, named with a last /. or /./, is made empty where there is no copy, or the copy holds no record change" do
            empty = Path.join(make_folder!("recs-test-store-parent"), "store")
       @@ -368,8 +353,8 @@ defmodule RecsService.StartCopyTest do
            assert File.dir?(Path.join(parent, "x/y")), "the records store is made under the folders that were not there"
          end
        
       -  # UC-251 §3d, §3d1: Start the records service
       -  # BR-253 §1: A first start with no copy makes an empty records store
       +  # UC-261 §3b, §3b1: Start the records service
       +  # BR-272 §1: A first start with no copy makes an empty records store
          test "in a worktree with no copy, a records store that is not there is made empty" do
            {folder, _} = worktree!()
            store = Path.join(make_folder!("recs-test-store-parent"), "store")
       @@ -377,6 +362,23 @@ defmodule RecsService.StartCopyTest do
            assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ ~r/\r\n\r\n\[\]\z/, "no rule is given"
          end
        
       +  # UC-261 §3b, §3b1: Start the records service
       +  # BR-272: A first start with no copy makes an empty records store
       +  test "in a worktree with no copy, a folder that holds no records store, but a file a person put in it or a lock file alone, is started on as an empty records store, and the file stays" do
       +    for file <- ["notes.txt", ".cypherlite.writer"] do
       +      {folder, _} = worktree!()
       +      store = make_folder!("recs-test-store")
       +      File.write!(Path.join(store, file), "")
       +
       +      for said <- ["the first start", "the next"] do
       +        started = run_service(%{"RECS_STORE" => store}, folder)
       +        assert match?({:answering, _}, started), "#{said} answers, beside #{file}, and does not end with #{inspect(started)}"
       +        assert answer(started) =~ ~r/\r\n\r\n\[\]\z/, "#{said} gives no rule, beside #{file}"
       +        assert File.exists?(Path.join(store, file)), "#{file} is still there after #{said}"
       +      end
       +    end
       +  end
       +
          # ADR-206 §Decision: Run relate serve as the one writer of the records store
          test "a records store another relate serve holds is refused as locked, and the copy holds no lock file" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -390,9 +392,8 @@ defmodule RecsService.StartCopyTest do
            refute File.exists?(Path.join(copy, "wal/.cypherlite.lock")), "the copy holds no write-ahead log lock file"
          end
        
       -  # UC-251 §4a, §4a1: Start the records service
       +  # UC-261 §4a, §4a1: Start the records service
          # UI-143: The reply the service gives when a start fails
       -  # BR-249 §3: Starting the records service loses no record change
          test "a records store that is a file, or a folder no one may read, is refused with Relate's cause, beside a copy" do
            base = store_with!([Enum.at(@titles, 0)])
            parent = make_folder!("recs-test-store-parent")
       @@ -413,7 +414,7 @@ defmodule RecsService.StartCopyTest do
          end
        
          # BR-254 §1: RECS_STORE names another folder for the records store
       -  # UC-251 §3, §4: Start the records service
       +  # UC-261 §3, §4: Start the records service
          test "a records store named with a last /. or /./ is started as the folder it names, and nothing is made inside it" do
            base = store_with!([Enum.at(@titles, 0)])
        
       @@ -430,7 +431,7 @@ defmodule RecsService.StartCopyTest do
            end
          end
        
       -  # UC-251 §3, §4: Start the records service
       +  # UC-261 §3, §4: Start the records service
          # UI-143: The reply the service gives when a start fails
          test "a relate binary named by a path relative to the folder the service is started in is asked and run, and is said as given" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -447,7 +448,6 @@ defmodule RecsService.StartCopyTest do
          end
        
          # BR-254 §1: RECS_STORE names another folder for the records store
       -  # BR-249 §3: Starting the records service loses no record change
          test "a refused start makes no folder for a records store that is not there, named with a last / or /." do
            part = store_with_part_node!(Enum.at(@titles, 0))
        
       @@ -461,7 +461,7 @@ defmodule RecsService.StartCopyTest do
            end
          end
        
       -  # UC-251 §4a, §4a1: Start the records service
       +  # UC-261 §4a, §4a1: Start the records service
          # UI-143: The reply the service gives when a start fails
          test "a records store that is a link to a folder that is not there is refused with Relate's cause, not as one that is not there" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -479,7 +479,7 @@ defmodule RecsService.StartCopyTest do
            assert snapshot(copy) == copy_before, "the copy is as it was"
          end
        
       -  # UC-251 §3, §4: Start the records service
       +  # UC-261 §3, §4: Start the records service
          test "an absolute relate binary spelled through a link and .. is run as the system follows it" do
            base = store_with!([Enum.at(@titles, 0)])
            store = store_as_copied!(base)
       @@ -495,7 +495,7 @@ defmodule RecsService.StartCopyTest do
                   "the records store's rule is given"
          end
        
       -  # BR-249 §2: Starting the records service loses no record change
       +  # BR-270 §2: A start reads the copy only where the records store is missing
          # BR-254 §1: RECS_STORE names another folder for the records store
          test "a records store spelled through a folder that is not there and .. is the records store that is there" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -509,24 +509,24 @@ defmodule RecsService.StartCopyTest do
                   "the records store's rule is given"
          end
        
       -  # UC-251 §3e, §3e1: Start the records service
       +  # UC-261 §3c, §3c1: Start the records service
          # UI-143: The reply the service gives when a start fails
          test "a copy that cannot be written into is refused by the path of the lock file that cannot be written" do
            base = store_with!([Enum.at(@titles, 0)])
            {folder, copy} = worktree!(base)
       -    store = store_as_copied!(base)
       +    store = Path.join(beside!(), "store")
            closed!(copy)
        
            assert refused_line!(run_service(%{"RECS_STORE" => store}, folder)) ==
                     @did_not_start <> Path.join(copy, ".cypherlite.lock") <> ": permission denied"
          end
        
       -  # UC-251 §3e, §3e1: Start the records service
       +  # UC-261 §3c, §3c1: Start the records service
          # UI-143: The reply the service gives when a start fails
          test "a copy with no wal/ is refused by the path of the lock file that cannot be written, and no wal/ is made" do
            base = store_with!([Enum.at(@titles, 0)])
            {folder, copy} = worktree!(base)
       -    store = store_as_copied!(base)
       +    store = Path.join(beside!(), "store")
            File.rm_rf!(Path.join(copy, "wal"))
        
            assert refused_line!(run_service(%{"RECS_STORE" => store}, folder)) ==
       @@ -535,7 +535,7 @@ defmodule RecsService.StartCopyTest do
            refute File.exists?(Path.join(copy, "wal")), "the copy has no wal/ still"
          end
        
       -  # UC-251 §4a, §4a1: Start the records service
       +  # UC-261 §4a, §4a1: Start the records service
          # UI-143: The reply the service gives when a start fails
          test "a records store in a folder no one may write into is refused by the path of the folder, with a copy" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -546,7 +546,7 @@ defmodule RecsService.StartCopyTest do
                     @did_not_start <> Path.join(closed, "none") <> ": permission denied"
          end
        
       -  # UC-251 §4a, §4a1: Start the records service
       +  # UC-261 §4a, §4a1: Start the records service
          # UI-143: The reply the service gives when a start fails
          test "a records store in a folder that is a file is refused by the path of the file, with a copy" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -558,25 +558,19 @@ defmodule RecsService.StartCopyTest do
                     @did_not_start <> file <> ": not a directory"
          end
        
       -  for there? <- [true, false] do
       -    # UC-251 §4a, §4a1: Start the records service
       -    # UI-143: The reply the service gives when a start fails
       -    test "a folder for the clone that cannot be made beside a records store #{if there?, do: "that is there", else: "that is not there"} is refused by the clone's path" do
       -      base = store_with!([Enum.at(@titles, 0)])
       -      parent = make_folder!("recs-test-store-parent")
       -      store = Path.join(parent, "store")
       -      if unquote(there?), do: File.cp_r!(base, store)
       -      closed!(parent)
       -      {folder, _} = worktree!(base)
       -      before = snapshot(store)
       +  # UC-261 §4a, §4a1: Start the records service
       +  # UI-143: The reply the service gives when a start fails
       +  test "a folder for the clone that cannot be made beside a records store that is not there is refused by the clone's path" do
       +    parent = closed!(beside!())
       +    store = Path.join(parent, "store")
       +    {folder, _} = worktree!(store_with!([Enum.at(@titles, 0)]))
        
       -      line = refused_line!(run_service(%{"RECS_STORE" => store}, folder))
       +    line = refused_line!(run_service(%{"RECS_STORE" => store}, folder))
        
       -      assert line =~ ~r/\A#{Regex.escape(@did_not_start <> store <> ".copy-")}[0-9a-f]{32}: permission denied\z/,
       -             "the clone's folder is said, with its 32 characters: #{line}"
       +    assert line =~ ~r/\A#{Regex.escape(@did_not_start <> store <> ".copy-")}[0-9a-f]{32}: permission denied\z/,
       +           "the clone's folder is said, with its 32 characters: #{line}"
        
       -      assert snapshot(store) == before, "the records store is as it was"
       -    end
       +    assert File.ls!(parent) == [], "nothing is made where the records store is to be"
          end
        
          for {name, said, locks?} <- [
       @@ -587,7 +581,7 @@ defmodule RecsService.StartCopyTest do
                {"no-program", "relate binary cannot be run: ", true},
                {"no-interpreter", "relate binary cannot be run: ", true}
              ] do
       -    # UC-251 §4a, §4a1: Start the records service
       +    # UC-261 §4a, §4a1: Start the records service
            # UI-143: The reply the service gives when a start fails
            test "a relate binary #{name} is said as given, with nothing made beside the records store" do
              name = unquote(name)
       @@ -621,7 +615,7 @@ defmodule RecsService.StartCopyTest do
                {"no-program", "relate binary cannot be run: "},
                {"no-interpreter", "relate binary cannot be run: "}
              ] do
       -    # UC-251 §4a, §4a1: Start the records service
       +    # UC-261 §4a, §4a1: Start the records service
            # UI-143: The reply the service gives when a start fails
            test "a relate binary #{name} is said as given, with nothing made beside a records store that is there" do
              name = unquote(name)
       @@ -646,7 +640,6 @@ defmodule RecsService.StartCopyTest do
            end
          end
        
       -
          defp await_clone!(store, tries \\ 500) do
            case Path.wildcard(store <> ".copy-*/manifest.json") do
              [_ | _] = found -> found
       @@ -655,7 +648,6 @@ defmodule RecsService.StartCopyTest do
            end
          end
        
       -
          # BR-254 §1: RECS_STORE names another folder for the records store
          test "the folder of a records store named / stays /, and a last / and /. are taken off any other" do
            assert RecsService.Copy.folder_of("/") == "/"
       @@ -663,7 +655,7 @@ defmodule RecsService.StartCopyTest do
            assert RecsService.Copy.folder_of("/x/store/./") == "/x/store"
          end
        
       -  # BR-249: Starting the records service loses no record change
       +  # BR-270: A start reads the copy only where the records store is missing
          # BR-254 §1: RECS_STORE names another folder for the records store
          test "where the copy is the records store itself, spelled through a folder that is not there and .., relate is not asked to clone" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -691,37 +683,37 @@ defmodule RecsService.StartCopyTest do
          defp unnamed_line(given), do: [@did_not_start <> given <> " holds data files that no manifest.json names"]
        
          defp refused_unnamed!(base, none, prepare) do
       -    for {name, from} <- [{"one rule", base}, {"no record change", none}] do
       +    for {name, from} <- [{"a copy of one rule", base}, {"a copy of no record change", none}, {"no copy", nil}] do
              {given, store} = prepare.(store_as_copied!(base))
              {folder, copy} = worktree!(from)
              {store_before, copy_before} = {snapshot(store), snapshot(copy)}
              {store_bytes, copy_bytes} = {bytes(store), bytes(copy)}
        
              assert refused_lines(run_service(%{"RECS_STORE" => given}, folder)) == unnamed_line(given),
       -             "the start is refused, with a copy of #{name}"
       +             "the start is refused, with #{name}"
        
       -      assert snapshot(store) == store_before, "the records store is as it was, with a copy of #{name}"
       -      assert snapshot(copy) == copy_before, "the copy is as it was, with a copy of #{name}"
       -      assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store, with a copy of #{name}"
       -      assert bytes(store) == store_bytes, "the records store holds the same files, lock and writer files too, with a copy of #{name}"
       -      assert bytes(copy) == copy_bytes, "the copy holds the same files, lock and writer files too, with a copy of #{name}"
       +      assert snapshot(store) == store_before, "the records store is as it was, with #{name}"
       +      assert snapshot(copy) == copy_before, "the copy is as it was, with #{name}"
       +      assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store, with #{name}"
       +      assert bytes(store) == store_bytes, "the records store holds the same files, lock and writer files too, with #{name}"
       +      assert bytes(copy) == copy_bytes, "the copy holds the same files, lock and writer files too, with #{name}"
            end
          end
        
       -  # UC-251 §4a, §4a1: Start the records service
       +  # UC-261 §4a, §4a1: Start the records service
          # UI-143: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
       -  # BR-249: Starting the records service loses no record change
       +  # BR-270: A start reads the copy only where the records store is missing
          test "a records store of data files no manifest.json names, with no manifest.json and no .relate/, is refused, as STORE/." do
            refused_unnamed!(store_with!([Enum.at(@titles, 0)]), store_with!([]), fn store ->
              {take_names!(store) <> "/.", store}
            end)
          end
        
       -  # UC-251 §4a, §4a1: Start the records service
       +  # UC-261 §4a, §4a1: Start the records service
          # UI-143: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
       -  # BR-249: Starting the records service loses no record change
       +  # BR-270: A start reads the copy only where the records store is missing
          test "a records store of data files no manifest.json names, and no write-ahead log, is refused, as a link to it" do
            refused_unnamed!(store_with!([Enum.at(@titles, 0)]), store_with!([]), fn store ->
              take_names!(store, ["wal/*.log"])
       @@ -731,10 +723,10 @@ defmodule RecsService.StartCopyTest do
            end)
          end
        
       -  # UC-251 §4a, §4a1: Start the records service
       +  # UC-261 §4a, §4a1: Start the records service
          # UI-143: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
       -  # BR-249: Starting the records service loses no record change
       +  # BR-270: A start reads the copy only where the records store is missing
          test "a records store of data files whose manifest.json, written after, names none, is refused" do
            refused_unnamed!(store_with!([Enum.at(@titles, 0)]), store_with!([]), fn store ->
              take_names!(store)
       @@ -743,7 +735,7 @@ defmodule RecsService.StartCopyTest do
            end)
          end
        
       -  # UC-251 §4a, §4a1: Start the records service
       +  # UC-261 §4a, §4a1: Start the records service
          # UI-143: The reply the service gives when a start fails
          test "a records store whose manifest.json holds <<< is refused with Relate's line" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -755,7 +747,7 @@ defmodule RecsService.StartCopyTest do
                     [@did_not_start <> store <> ": storage error: expected value at line 1 column 1"]
          end
        
       -  # BR-249 §2: Starting the records service loses no record change
       +  # BR-270 §2: A start reads the copy only where the records store is missing
          test "a records store with a data file its manifest.json does not name, beside a version, is started as it is" do
            base = store_with!([Enum.at(@titles, 0)])
            store = store_as_copied!(base)
       @@ -783,15 +775,15 @@ defmodule RecsService.StartCopyTest do
          end
        
          # BR-256 §2: However the service ends, nothing it started still holds its records store
       -  # UC-251 §4: Start the records service
       -  test "a first start cut short, with a data file no manifest.json names, is started on as an empty records store" do
       +  # UC-261 §4: Start the records service
       +  test "a first start cut short, with a data file no manifest.json names, is there, and started on as an empty records store, whatever the copy holds" do
            store = cut_short_store!()
       -    {folder, _} = worktree!(store_with!([]))
       +    {folder, _} = worktree!(store_with!([Enum.at(@titles, 0)]))
        
            assert answer(run_service(%{"RECS_STORE" => store}, folder)) =~ ~r/\r\n\r\n\[\]\z/, "no rule is given"
          end
        
       -  # UC-251 §4a, §4a1: Start the records service
       +  # UC-261 §4a, §4a1: Start the records service
          # UI-143: The reply the service gives when a start fails
          test "a records store whose manifest.json holds <<< is refused with Relate's line at the first start of a relate that never ran" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -805,7 +797,7 @@ defmodule RecsService.StartCopyTest do
            assert refused_lines(run_service(env, folder)) == [@did_not_start <> store <> ": storage error: expected value at line 1 column 1"]
          end
        
       -  # UC-251 §4a, §4a1: Start the records service
       +  # UC-261 §4a, §4a1: Start the records service
          # UI-143: The reply the service gives when a start fails
          test "a refusal whose cause holds the path of the records store says it once" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -820,9 +812,9 @@ defmodule RecsService.StartCopyTest do
                     [@did_not_start <> "storage error: read-only open requires an existing database at " <> store]
          end
        
       -  # BR-249 §5: Starting the records service loses no record change
       -  # UC-251 §3b, §3b1: Start the records service
       -  # BR-253 §2: A first start with no copy makes an empty records store
       +  # BR-270 §1: A start reads the copy only where the records store is missing
       +  # UC-261 §3a, §3a1: Start the records service
       +  # BR-272 §2: A first start with no copy makes an empty records store
          # BR-254 §1: RECS_STORE names another folder for the records store
          test "a copy is taken for a records store not there, however it is named, and for an empty one of mode 0750, and nothing else is made" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -862,7 +854,7 @@ defmodule RecsService.StartCopyTest do
            assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"
          end
        
       -  # BR-249 §5: Starting the records service loses no record change
       +  # BR-270 §1: A start reads the copy only where the records store is missing
          # BR-254 §1: RECS_STORE names another folder for the records store
          test "a copy is taken for a records store that is a link to an empty folder, and the link stays" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -900,24 +892,30 @@ defmodule RecsService.StartCopyTest do
            assert Enum.sort(File.ls!(disk)) == ["none", "real", "second"], "nothing named .copy- is beside the link or the folder"
          end
        
       -  # UC-251 §3e, §3e1: Start the records service
       +  # UC-261 §3c, §3c1: Start the records service
          # UI-143: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
       -  # BR-253 §2: A first start with no copy makes an empty records store
       +  # BR-272 §2: A first start with no copy makes an empty records store
          test "a copy that cannot be taken is refused, for a records store not there and an empty one, which are as they were" do
            base = store_with!([Enum.at(@titles, 0)])
            ahead = store_as_copied!(base)
            write_rules!(ahead, [Enum.at(@titles, 1)])
            empty_store = store_with!([])
        
       +    named_none = take_names!(store_as_copied!(base))
       +    {:ok, :ok} = RelateProcess.with_store(named_none, fn _ -> :ok end)
       +
            cases = [
       +      {"data files its manifest.json does not name", named_none, nil, &unnamed_line/1},
       +      {"data files and no manifest.json", :no_manifest, nil, &unnamed_line/1},
              {"a node labelled Part", store_with_part_node!(Enum.at(@titles, 0)), nil, &earlier_shape/1},
              {"a clone of another store", ahead, "#{RecsService.Config.relate_bin()} clone #{base} \"$3\"", &clone_not_latest/1},
              {"a clone of an empty store", ahead, "#{RecsService.Config.relate_bin()} clone #{empty_store} \"$3\"", &clone_not_latest/1}
            ]
        
            for {said, from, lines, refusal} <- cases, kind <- [:not_there, :empty] do
       -      {folder, copy} = worktree!(from)
       +      {folder, copy} = worktree!(if(from == :no_manifest, do: base, else: from))
       +      if from == :no_manifest, do: take_names!(copy)
              parent = make_folder!("recs-test-store-parent")
              store = Path.join(parent, "store")
              if kind == :empty, do: File.mkdir_p!(store)
       @@ -933,7 +931,6 @@ defmodule RecsService.StartCopyTest do
            end
          end
        
       -
          defp relate_as_the_copy_gains(copy, gained, moment) do
            gain = "if [ -d #{gained} ]; then rm -rf #{copy} && mv #{gained} #{copy}; fi"
            clone = "#{RecsService.Config.relate_bin()} \"$@\""
       @@ -944,63 +941,41 @@ defmodule RecsService.StartCopyTest do
            end
          end
        
       -
       -  # BR-249 §1, §5: Starting the records service loses no record change
       -  test "a copy that gains a record change as a start clones it is taken where no records store is there, and the next start has what it gained" do
       +  # BR-270 §1: A start reads the copy only where the records store is missing
       +  test "a copy that gains a record change as a start clones it is taken with what it held, and left with what it gained" do
            base = store_with!([Enum.at(@titles, 0)])
        
       -    for {said, from} <- [{"a copy of one rule", base}, {"a copy with no record change", store_with!([])}],
       -        moment <- [:after_the_clone, :before_the_clone] do
       -      gained = store_as_copied!(from)
       -      [last] = write_rules!(gained, [Enum.at(@titles, 2)])
       +    for moment <- [:after_the_clone, :before_the_clone] do
       +      gained = store_as_copied!(base)
       +      write_rules!(gained, [Enum.at(@titles, 2)])
              gained_before = snapshot(gained)
       -      {folder, copy} = worktree!(from)
       -      store = Path.join(make_folder!("recs-test-store-parent"), "store")
       +      {folder, copy} = worktree!(base)
       +      store = Path.join(beside!(), "store")
              env = %{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate_as_the_copy_gains(copy, gained, moment)}
        
       -      started = run_service(env, folder)
       -
       -      assert match?({:answering, _}, started), "the service answers, #{said}, #{moment}, and does not end with #{inspect(started)}"
       -      reply = answer(started)
       -      assert from != base or reply =~ rule_id(base), "the rule the copy held is given, #{said}, #{moment}"
       -      assert moment == :after_the_clone or reply =~ last, "the rule the clone holds is given, #{said}, #{moment}"
       -      assert snapshot(copy) == gained_before, "the copy is as it was with the rule it gained, #{said}, #{moment}"
       -
       -      answers!(run_service(%{"RECS_STORE" => store}, folder), last, "the next start gives the rule the copy gained, #{said}, #{moment}")
       -      assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself, #{said}, #{moment}"
       +      answers!(run_service(env, folder), rule_id(base), "the rule the copy held is given, #{moment}")
       +      assert snapshot(copy) == gained_before, "the copy is as it was with the rule it gained, #{moment}"
       +      assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself, #{moment}"
            end
          end
        
       -  # BR-249 §2, §3: Starting the records service loses no record change
       -  test "another start that makes the records store first is not replaced, and is compared with" do
       +  # BR-270 §2: A start reads the copy only where the records store is missing
       +  test "a records store that another start makes as the copy is cloned is there, and started on as it is" do
            base = store_with!([Enum.at(@titles, 0)])
       -
       -    first = store_as_copied!(base)
       -    [added] = write_rules!(first, [Enum.at(@titles, 1)])
       +    other = store_with!([Enum.at(@titles, 2)])
            {folder, copy} = worktree!(base)
       -    store = Path.join(make_folder!("recs-test-store-parent"), "store")
       -    relate = RecsService.Config.relate_bin()
       -    script = relate_cloning("#{relate} \"$@\"\nstatus=$?\nif [ ! -e #{store} ]; then cp -r #{first} #{store}; fi\nexit $status")
       +    store = Path.join(beside!(), "store")
       +    script = relate_cloning("#{RecsService.Config.relate_bin()} \"$@\"\nstatus=$?\ncp -r #{other} #{store}\nexit $status")
            copy_before = snapshot(copy)
        
       -    answers!(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => script}, folder), added, "the rule of the records store made first is given")
       +    answers!(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => script}, folder), rule_id(other), "the rule of the records store made first is given")
        
            assert snapshot(copy) == copy_before, "the copy is as it was"
       -    assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"
       -
       -    other = store_with!([Enum.at(@titles, 2)])
       -    {folder, copy} = worktree!(base)
       -    store = Path.join(make_folder!("recs-test-store-parent"), "store")
       -    script = relate_cloning("#{relate} \"$@\"\nstatus=$?\nif [ ! -e #{store} ]; then cp -r #{other} #{store}; fi\nexit $status")
       -
       -    assert refused_lines(run_service(%{"RECS_STORE" => store, "RECS_RELATE_BIN" => script}, folder)) == each_lacks(store, copy),
       -           "each holds a record change the other lacks"
       -
            assert snapshot(store) == snapshot(other), "the records store made first is as it was"
            assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"
          end
        
       -  # BR-249 §5: Starting the records service loses no record change
       +  # BR-270 §1: A start reads the copy only where the records store is missing
          # ADR-206 §Decision: Run relate serve as the one writer of the records store
          test "of two first starts the one that renames first is taken, and the other is refused as locked" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -1019,7 +994,6 @@ defmodule RecsService.StartCopyTest do
            assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"
          end
        
       -
          defp beside!, do: make_folder!("recs-test-store-parent")
        
          defp ahead_of!(base) do
       @@ -1030,7 +1004,6 @@ defmodule RecsService.StartCopyTest do
        
          defp latin1_service(folder, env), do: run_service(Map.merge(%{"LANG" => "C", "LC_ALL" => "C"}, env), folder, fnu: false)
        
       -
          defp without_encoding_warning(lines), do: Enum.reject(lines, &String.starts_with?(&1, "warning: the VM is running with native name encoding"))
        
          defp link_to_umlaut!(target) do
       @@ -1041,9 +1014,8 @@ defmodule RecsService.StartCopyTest do
            {parent, link, Path.join(parent, target)}
          end
        
       -
       -  # BR-249 §5: Starting the records service loses no record change
       -  # UC-251 §3b, §3b1: Start the records service
       +  # BR-270 §1: A start reads the copy only where the records store is missing
       +  # UC-261 §3a, §3a1: Start the records service
          # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
          test "a copy is taken for a records store that is a link to a folder whose name holds ü, by a VM whose file names are latin1" do
            base = store_with!([Enum.at(@titles, 0)])
       @@ -1060,98 +1032,83 @@ defmodule RecsService.StartCopyTest do
            assert snapshot(copy) == copy_before, "the copy is as it was"
          end
        
       -  # BR-249 §5: Starting the records service loses no record change
       -  # UI-143: The reply the service gives when a start fails
       -  # IO-185 §1: Exit status and stream of a start that fails
       -  test "a records store that holds only a file whose name is not UTF-8 is refused with the cause of the rename, and not taken for an empty one without end" do
       +  # BR-271 §1, §2: The records store's folder is the service's own, and is replaced whole
       +  test "a copy takes the place of a folder that holds only a file whose name is not UTF-8" do
            base = store_with!([Enum.at(@titles, 0)])
       -    {folder, copy} = worktree!(base)
       +    {folder, _} = worktree!(base)
            store = Path.join(beside!(), "store")
            File.mkdir_p!(store)
            {_, 0} = System.cmd("sh", ["-c", ~S|touch "$1/$(printf 'bad\377')"|, "sh", store])
       -    {store_before, copy_before} = {bytes(store), snapshot(copy)}
       -
       -    assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) == [@did_not_start <> store <> ": file already exists"],
       -           "the start is refused with the folder and the system's words"
        
       -    assert bytes(store) == store_before, "the records store is as it was"
       -    assert snapshot(copy) == copy_before, "the copy is as it was"
       -    assert File.ls!(Path.dirname(store)) == ["store"], "nothing is left beside the records store"
       +    answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the start is not refused for the file, and the copy's rule is given")
       +    assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"
          end
        
       -
       -  # BR-257 §1, §2, §4: The records store's folder is the service's own, and is replaced whole
       -  # UC-251 §3b1: Start the records service
       -  test "a file a person put in the folder of a records store goes with it where the copy replaces it, and one beside the folder stays" do
       +  # BR-271 §1, §2, §4: The records store's folder is the service's own, and is replaced whole
       +  # UC-261 §3a, §3a1: Start the records service
       +  test "a file a person put in a folder that holds no records store goes with it where the copy takes its place, and one beside the folder stays" do
            base = store_with!([Enum.at(@titles, 0)])
       -    {ahead, added} = ahead_of!(base)
       -    store = store_as_copied!(base)
       +    store = Path.join(beside!(), "store")
       +    File.mkdir_p!(store)
       +    File.chmod!(store, 0o750)
            inside = Path.join(store, "notes.txt")
            beside = Path.join(Path.dirname(store), "notes.txt")
            for file <- [inside, beside], do: File.write!(file, "a note")
       -    {folder, _} = worktree!(ahead)
       +    {folder, copy} = worktree!(base)
       +    copy_before = snapshot(copy)
        
       -    answers!(run_service(%{"RECS_STORE" => store}, folder), added, "the start is not refused for the file, and the copy's added rule is given")
       +    answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the start is not refused for the file, and the copy's rule is given")
        
            refute File.exists?(inside), "the file in the folder is gone with it"
            assert File.read(beside) == {:ok, "a note"}, "the file beside the folder is as it was"
       +    assert Enum.sort(File.ls!(Path.dirname(store))) == ["notes.txt", "store"], "nothing else is left beside the records store"
       +    assert mode_of(store) == 0o750, "the folder has the mode it had"
       +    assert snapshot(copy) == copy_before, "the copy is as it was"
          end
        
       -  # BR-257 §3: The records store's folder is the service's own, and is replaced whole
       -  # UC-251 §3, §4: Start the records service
       -  test "a file a person put in the folder of a records store stays where the copy replaces nothing" do
       +  # BR-271 §3: The records store's folder is the service's own, and is replaced whole
       +  # UC-261 §3, §4: Start the records service
       +  test "a file a person put in the folder of a records store stays, whatever the copy holds" do
            base = store_with!([Enum.at(@titles, 0)])
       +    {ahead, _} = ahead_of!(base)
            store = store_as_copied!(base)
            inside = Path.join(store, "notes.txt")
            File.write!(inside, "a note")
       -    {folder, _} = worktree!(base)
       +    {folder, _} = worktree!(ahead)
        
            answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the start is not refused for the file, and the records store's rule is given")
        
            assert File.read(inside) == {:ok, "a note"}, "the file in the folder is as it was"
          end
        
       -
       -  # BR-249: Starting the records service loses no record change
       -  # UI-143: The reply the service gives when a start fails
       -  test "a copy replaces a records store that holds no record change, a folder of a lock file alone included, and not one of data files no manifest.json names" do
       +  # BR-270 §1: A start reads the copy only where the records store is missing
       +  # docs/knowledge-base/a-relate-killed-as-it-first-writes-a-store-can-leave-a-data-file-no-manifest-names-whose-log-holds-all-or-a-folder-no-writer-opens.org: A relate killed as it first writes a store can leave a data file no manifest names, whose log holds all, or a folder no writer opens
       +  test "a folder that holds lock files and folders alone holds no records store, and the copy takes its place" do
            base = store_with!([Enum.at(@titles, 0)])
       -    id = rule_id(base)
       -    lock_alone = Path.join(make_folder!("recs-test-store-parent"), "store")
       -    File.mkdir_p!(lock_alone)
       -    File.write!(Path.join(lock_alone, ".cypherlite.lock"), "CYPHERLITE-LOCK-v1 root\n")
        
       -    for {said, store} <- [{"no record change", store_as_copied!(store_with!([]))}, {"a lock file alone", lock_alone}] do
       +    for {said, files} <- [{"a lock file", [".cypherlite.lock"]}, {"each lock and writer file", @held_files}] do
       +      store = Path.join(beside!(), "store")
       +      for folder <- ["nodes", "relationships", "wal"], do: File.mkdir_p!(Path.join(store, folder))
       +      for file <- files, do: File.cp!(Path.join(base, file), Path.join(store, file))
              {folder, _} = worktree!(base)
        
       -      answers!(run_service(%{"RECS_STORE" => store}, folder), id, "the copy's rule is given for #{said}")
       -
       +      answers!(run_service(%{"RECS_STORE" => store}, folder), rule_id(base), "the copy's rule is given for #{said}")
              assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself, #{said}"
            end
       -
       -    store = cut_short_store!()
       -    {folder, _} = worktree!(base)
       -    before = bytes(store)
       -
       -    assert refused_lines(run_service(%{"RECS_STORE" => store}, folder)) == unnamed_line(store), "the start is refused"
       -    assert bytes(store) == before, "the file is as it was"
       -    assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself"
          end
        
       -
       -
          for signal <- ["KILL", "TERM"] do
       -    # BR-249 §1: Starting the records service loses no record change
       +    # BR-270 §1: A start reads the copy only where the records store is missing
            # BR-256 §1, §2: However the service ends, nothing it started still holds its records store
            # docs/knowledge-base/a-sigterm-that-reaches-an-erlang-vm-as-it-boots-is-dropped-with-no-trace-until-kernel-has-added-its-handler-and-a-second-one-ends-the-vm.org: A SIGTERM that reaches an Erlang VM as it boots is dropped with no trace until kernel has added its handler, and a second one ends the VM
            @tag timeout: 240_000
       -    test "a start ended by kill -#{signal} at any moment of the replacement leaves no relate serve, and the next start takes the copy and leaves the records store alone" do
       +    test "a start ended by kill -#{signal} at any moment as it takes the copy leaves no relate serve, and the next start gives each rule" do
              base = store_with!([Enum.at(@titles, 0)])
              {ahead, added} = ahead_of!(base)
              rules = [rule_id(base), added]
        
              for milliseconds <- [0, 100, 200, 300, 400, 500, 700, 1500] do
       -        store = store_as_copied!(base)
       +        store = Path.join(beside!(), "store")
                {folder, _} = worktree!(ahead)
                starts = Path.join(folder, "starts")
                starting = "File.write!(#{inspect(starts)}, \"\")\n{:ok, _} = Application.ensure_all_started(:recs_service)"
       @@ -1164,13 +1121,10 @@ defmodule RecsService.StartCopyTest do
                assert os_process_gone?(os_pid), "the start has ended within 5 seconds, #{after_it}"
                assert relate_serves_gone?(store), "no relate serve holds the records store within 5 seconds, #{after_it}"
                answers!(run_service(%{"RECS_STORE" => store}, folder), rules, "the next start gives each rule, #{after_it}")
       -        assert File.ls!(Path.dirname(store)) == ["store"], "the records store is alone beside itself, #{after_it}"
              end
            end
          end
        
       -
       -
          defp link_to_not_utf8!(from) do
            parent = beside!()
            link = Path.join(parent, "store")
       @@ -1179,32 +1133,23 @@ defmodule RecsService.StartCopyTest do
            {parent, link}
          end
        
       -
       -  # BR-249 §2: Starting the records service loses no record change
       +  # BR-270 §2: A start reads the copy only where the records store is missing
          # UI-143: The reply the service gives when a start fails
          # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
       -  test "a records store that is a link to a folder whose name is not UTF-8 is started as it is where it holds one more rule than the copy, and refused where the copy does" do
       +  test "a records store that is a link to a folder whose name is not UTF-8 is started on as it is, and where the folder is empty the start is refused with the link's path" do
            base = store_with!([Enum.at(@titles, 0)])
       -    {ahead, added} = ahead_of!(base)
       -
       -    for {vm, start} <- [{"UTF-8", &run_service(&2, &1)}, {"latin1", &latin1_service/2}] do
       -      {folder, _} = worktree!(base)
       -      {parent, link} = link_to_not_utf8!(ahead)
       -      {:ok, before} = :file.list_dir_all(parent)
       -
       -      answers!(start.(folder, %{"RECS_STORE" => link <> "/."}), added, "the records store's rule is given, by a VM whose file names are #{vm}")
       -      assert :file.list_dir_all(parent) == {:ok, before}, "nothing is left beside the link, by a VM whose file names are #{vm}"
       +    {ahead, _} = ahead_of!(base)
        
       +    for {vm, start} <- [{"UTF-8", &run_service(&2, &1)}, {"latin1", &latin1_service/2}], from <- [base, ""] do
              {folder, _} = worktree!(ahead)
       -      {parent, link} = link_to_not_utf8!(base)
       +      {parent, link} = link_to_not_utf8!(from)
              {:ok, before} = :file.list_dir_all(parent)
       -      store_before = snapshot(link)
       +      started = start.(folder, %{"RECS_STORE" => link <> "/."})
        
       -      assert start.(folder, %{"RECS_STORE" => link <> "/."}) |> refused_lines() |> without_encoding_warning() ==
       -               [@did_not_start <> link <> ": invalid argument"],
       -             "the link and the system's words are said, by a VM whose file names are #{vm}"
       +      if from == "",
       +        do: assert(started |> refused_lines() |> without_encoding_warning() == [@did_not_start <> link <> ": invalid argument"], "the link and the system's words are said, by a VM whose file names are #{vm}"),
       +        else: answers!(started, rule_id(base), "the records store's rule is given, by a VM whose file names are #{vm}")
        
       -      assert snapshot(link) == store_before, "the records store is as it was, by a VM whose file names are #{vm}"
              assert :file.list_dir_all(parent) == {:ok, before}, "nothing is left beside the link, by a VM whose file names are #{vm}"
            end
          end
       @@ -1235,12 +1180,11 @@ defmodule RecsService.StartCopyTest do
          end
        
          # BR-267 §1, §3: The service has Relate report no usage metrics
       -  # UC-251 §3b1, §4: Start the records service
       +  # UC-261 §3a1, §4: Start the records service
          test "each relate the service runs reports no usage metrics where the record keeper has turned them on, and leaves their setting as it is" do
            base = store_with!([Enum.at(@titles, 0)])
       -    {ahead, added} = ahead_of!(base)
       -    store = store_as_copied!(base)
       -    {folder, _} = worktree!(ahead)
       +    store = Path.join(beside!(), "store")
       +    {folder, _} = worktree!(base)
            {relate, told} = relate_noting_what_it_is_told!()
            config = make_folder!("recs-test-config")
            setting = Path.join(config, "relate/config.json")
       @@ -1249,10 +1193,10 @@ defmodule RecsService.StartCopyTest do
            turned_on = %{"XDG_CONFIG_HOME" => config, "RELATE_TELEMETRY" => "1", "DO_NOT_TRACK" => nil}
        
            env = Map.merge(turned_on, %{"RECS_STORE" => store, "RECS_RELATE_BIN" => relate})
       -    answers!(run_service(env, folder), added, "the copy's added rule is given")
       +    answers!(run_service(env, folder), rule_id(base), "the copy's rule is given")
        
            assert told |> File.read!() |> String.split("\n", trim: true) |> Enum.uniq() |> Enum.sort() ==
       -             ["--version 0", "-d 0", "clone 0", "serve 0"],
       +             ["-d 0", "clone 0", "serve 0"],
                   "each relate the service runs is told to report none"
        
            assert File.ls!(Path.dirname(setting)) == ["config.json"], "none of them leaves a usage event"

3. The start, for the same records and `UC-262 §8, §8b, §8c: Agree to a proposal`. From inferences 449 to 459. `difference 3 | git apply --whitespace=nowarn`. Copy.start_link does one of three things: the records store is there, and only data files no manifest.json names refuse it; it is missing and a copy is there, which is cloned beside it, tried, and renamed into its place; or neither is there. RecsService.CheckCopy, in check_copy.ex, holds what `recs-db check copy` alone needs. The reasons of UI-133 and of a records store set aside go from start.ex, and look_again from service.ex. The new entry of docs/knowledge-base/ says what lets Relate open a folder that holds a person's files, for `ADR-182 §Decision: A comment in code or a test is a citation and nothing else`. `three_files` gives "75 tests in all, 0 failures".

       diff --git a/docs/knowledge-base/a-writer-refuses-a-folder-that-holds-files-of-a-persons-alone-and-opens-it-as-an-empty-store-beside-them-once-its-two-lock-files-name-each-directorys-role.org b/docs/knowledge-base/a-writer-refuses-a-folder-that-holds-files-of-a-persons-alone-and-opens-it-as-an-empty-store-beside-them-once-its-two-lock-files-name-each-directorys-role.org
       new file mode 100644
       index 00000000..015e2f32
       --- /dev/null
       +++ b/docs/knowledge-base/a-writer-refuses-a-folder-that-holds-files-of-a-persons-alone-and-opens-it-as-an-empty-store-beside-them-once-its-two-lock-files-name-each-directorys-role.org
       @@ -0,0 +1,43 @@
       +#+TITLE: A writer refuses a folder that holds files of a person's alone, and opens it as an empty store beside them once its two lock files name each directory's role
       +
       +*What it establishes.* A writable =relate serve= (Relate 1.2.0) refuses a
       +folder that holds other files and nothing of Relate's, "ambiguous legacy
       +storage role", and changes nothing in it. Where =.cypherlite.lock= in the
       +folder and in its =wal/= name each directory's role, it opens the same folder
       +as an empty store, and leaves the other files as they are.
       +
       +*On the sources.* Run on Linux on 2026-12-26 with =.relate/bin/relate=
       +(v1.2.0), named by =R=, in a scratch folder, with =bash= and
       +=RELATE_TELEMETRY=0=. The two lines written are those of
       +[[./a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org][A committed copy of records/store opens only once its lock files name each directory's role]].
       +
       +#+begin_src sh
       +serve() { sleep 3 | timeout 2 $R serve --database $1 --bolt 0 --mcp stdio --auth none 2>&1 | grep -E 'Failed|Bolt listening' | cut -c1-120; }
       +mkdir -p a b/wal; echo 'a note' >a/notes.txt; cp a/notes.txt b
       +printf 'CYPHERLITE-LOCK-v1 root\n' >b/.cypherlite.lock; printf 'CYPHERLITE-LOCK-v1 wal\n' >b/wal/.cypherlite.lock
       +echo "a:"; serve a; ls -A a
       +echo "b:"; serve b; ls -A b b/wal; cat b/notes.txt
       +$R -d b --json "MATCH (n) RETURN count(n) AS n" 2>/dev/null | grep -o '"data":[^]]*]'
       +#+end_src
       +
       +The path of the scratch folder, cut short by the =cut=, is left out:
       +
       +#+begin_example
       +a:
       +Error: Failed to open Relate: storage error: ambiguous legacy storage role at ...
       +notes.txt
       +b:
       +serve: Bolt listening on bolt://127.0.0.1:33873 (auth: none)
       +b:
       +.cypherlite.lock
       +.cypherlite.writer
       +notes.txt
       +wal
       +
       +b/wal:
       +00000001.log
       +.cypherlite.lock
       +.cypherlite.writer
       +a note
       +"data":[{"n":0}]
       +#+end_example
       diff --git a/service/lib/recs_service/check_copy.ex b/service/lib/recs_service/check_copy.ex
       new file mode 100644
       index 00000000..423cf62d
       --- /dev/null
       +++ b/service/lib/recs_service/check_copy.ex
       @@ -0,0 +1,53 @@
       +defmodule RecsService.CheckCopy do
       +  alias RecsService.{Copy, Relate, Stamp, Start}
       +
       +  defmodule StoreFailed do
       +    defexception [:message]
       +  end
       +
       +  @latest "MATCH (k:Clock {id: 'recs'}) WHERE k.last > datetime('1970-01-01T00:00:00Z') RETURN toString(k.last) AS last"
       +
       +  # UC-262 §8, §8b, §8c: Agree to a proposal
       +  # UI-150 §1, §2, §3: The reply that says whether the copy holds a record change the records store lacks
       +  def check(held, store, copy) do
       +    if same_folder?(store, copy) do
       +      %{"copy" => false}
       +    else
       +      %{"copy" => true, "holds" => Copy.with_clone(store, copy, &holds_one_lacking?(&1, held))}
       +    end
       +  rescue
       +    # UI-151: The reply recs-db gives when the service cannot be reached or fails
       +    error in StoreFailed -> reraise error, __STACKTRACE__
       +    # UI-150 §3: The reply that says whether the copy holds a record change the records store lacks
       +    error -> %{"copy" => true, "cannot_be_read" => String.replace_prefix(Start.reason(error), copy <> ": ", "")}
       +  end
       +
       +  defp same_folder?(store, copy) do
       +    with {:ok, one} <- File.stat(store), {:ok, other} <- File.stat(copy) do
       +      {one.major_device, one.inode} == {other.major_device, other.inode}
       +    else
       +      _ -> false
       +    end
       +  end
       +
       +  # UI-150 §1: The reply that says whether the copy holds a record change the records store lacks
       +  # ADR-204 §Consequences: Write each record change under a version of its own
       +  defp holds_one_lacking?(cloned, held) do
       +    latest = latest(cloned)
       +    latest != nil and not of_store(fn -> Copy.holds?(held, latest) end)
       +  end
       +
       +  defp of_store(ask) do
       +    ask.()
       +  rescue
       +    error in RuntimeError -> reraise StoreFailed, [message: error.message], __STACKTRACE__
       +  end
       +
       +  # ADR-205 §Decision: Take each record change's version from Relate's clock
       +  def latest(conn) do
       +    case Relate.query!(conn, @latest) do
       +      [%{"last" => last}] -> Stamp.nine(last)
       +      [] -> nil
       +    end
       +  end
       +end
       diff --git a/service/lib/recs_service/config.ex b/service/lib/recs_service/config.ex
       index 2b91237d..8d09d2e5 100644
       --- a/service/lib/recs_service/config.ex
       +++ b/service/lib/recs_service/config.ex
       @@ -1,5 +1,5 @@
        defmodule RecsService.Config do
       -  # UC-251 §3, §4: Start the records service
       +  # UC-261 §3, §4: Start the records service
          def relate_bin do
            case relate_bin_as_given() do
              "" -> ""
       @@ -62,7 +62,7 @@ defmodule RecsService.Config do
            end
          end
        
       -  # UC-251 §1, §3a: Start the records service
       +  # UC-261 §1, §3a, §3b, §3c: Start the records service
          def copy do
            case worktree(File.cwd!()) do
              nil ->
       @@ -70,11 +70,7 @@ defmodule RecsService.Config do
        
              worktree ->
                copy = Path.join(worktree, "records/store")
       -
       -        case File.stat(Path.join(copy, "manifest.json")) do
       -          {:error, cause} when cause in [:enoent, :enotdir] -> nil
       -          _ -> copy
       -        end
       +        if RecsService.Copy.there?(copy), do: copy
            end
          end
        
       diff --git a/service/lib/recs_service/copy.ex b/service/lib/recs_service/copy.ex
       index 12e50fa6..b2fd3f4d 100644
       --- a/service/lib/recs_service/copy.ex
       +++ b/service/lib/recs_service/copy.ex
       @@ -1,12 +1,6 @@
        defmodule RecsService.Copy do
       -  defmodule StoreFailed do
       -    defexception [:message]
       -  end
       -
          alias RecsService.{Config, Relate, RelateProcess, Stamp, Start, StoreCheck}
        
       -  @latest "MATCH (k:Clock {id: 'recs'}) WHERE k.last > datetime('1970-01-01T00:00:00Z') RETURN toString(k.last) AS last"
       -
          @holds """
          RETURN EXISTS { MATCH (k:Clock {id: 'recs'}) WHERE k.last = datetime($v) }
            OR EXISTS { MATCH (r:Record) WHERE r.recorded_at = datetime($v) }
       @@ -17,168 +11,53 @@ defmodule RecsService.Copy do
        
          def child_spec(opts), do: %{id: __MODULE__, start: {__MODULE__, :start_link, [opts]}}
        
       -  # UC-251 §3, §3a, §3b, §3c, §3d, §3e: Start the records service
       -  # BR-249: Starting the records service loses no record change
       +  # UC-261 §3, §3a, §3b, §3c: Start the records service
       +  # BR-270: A start reads the copy only where the records store is missing
          def start_link(opts) do
       -    compare(Keyword.fetch!(opts, :store), Keyword.fetch!(opts, :copy))
       -  rescue
       -    error -> {:error, {error, __STACKTRACE__}}
       -  end
       -
       -  # UC-259 §8, §8b, §8c: Agree to a proposal
       -  # UI-150 §1, §2, §3: The reply that says whether the copy holds a record change the records store lacks
       -  # BR-249 §1, §2, §3: Starting the records service loses no record change
       -  def check(held, store, copy) do
       -    if same_folder?(store, copy) do
       -      %{"copy" => false}
       -    else
       -      case ask_clone(held, store, copy, fn outcome, _clone -> outcome end) do
       -        :ignore -> %{"copy" => true, "holds" => false}
       -        :take -> %{"copy" => true, "holds" => true}
       -        {:error, {:each_lacks, _, _}} -> %{"copy" => true, "holds" => true}
       -        {:error, reason} -> cannot_be_read(copy, reason)
       -      end
       -    end
       -  rescue
       -    # UI-151: The reply recs-db gives when the service cannot be reached or fails
       -    error in StoreFailed -> reraise error, __STACKTRACE__
       -    # UI-150 §3: The reply that says whether the copy holds a record change the records store lacks
       -    error -> cannot_be_read(copy, error)
       -  end
       -
       -  # UI-150 §3: The reply that says whether the copy holds a record change the records store lacks
       -  defp cannot_be_read(copy, reason),
       -    do: %{"copy" => true, "cannot_be_read" => String.replace_prefix(Start.reason(reason), copy <> ": ", "")}
       -
       -  @rounds 3
       -
       -  defp compare(store, copy, rounds \\ @rounds) do
       +    {store, copy} = {Keyword.fetch!(opts, :store), Keyword.fetch!(opts, :copy)}
            RelateProcess.make_folder!(Path.dirname(folder_of(store)))
        
       -    with :ok <- mend(store),
       -         {:again, rounds} <- if(copy == nil or same_folder?(store, copy), do: :ignore, else: settle(store, copy, rounds)),
       -         do: compare(store, copy, rounds)
       -  end
       +    cond do
       +      there?(store) -> refuse_unnamed_files!(store)
       +      copy != nil -> with_clone(store, copy, fn _cloned -> :ok end, &take(&1, store))
       +      true -> open_beside_files!(folder_of(store))
       +    end
        
       -  # BR-249: Starting the records service loses no record change
       -  # ADR-206 §Decision: Run relate serve as the one writer of the records store
       -  def look_again(store, conn) do
       -    with :ok <- remove_or_refuse_set_aside(conn, store), do: :ignore
       +    :ignore
          rescue
            error -> {:error, {error, __STACKTRACE__}}
          end
        
       -  # BR-249: Starting the records service loses no record change
       -  defp mend(store) do
       -    case set_aside(store) do
       -      [] ->
       -        :ok
       -
       -      [aside | _] ->
       -        if nothing_at?(place(store)) do
       -          with :ok <- unwrap(RelateProcess.while_held(aside, fn _ -> put_back(aside, place(store)) end, ends_by_kill: true)), do: mend(store)
       -        else
       -          refuse_unnamed_files!(store)
       -          unwrap(RelateProcess.while_held(store, &remove_or_refuse_set_aside(&1, store), ends_by_kill: true))
       -        end
       +  # UC-261 §3b, §3b1: Start the records service
       +  # BR-272: A first start with no copy makes an empty records store
       +  # docs/knowledge-base/a-writer-refuses-a-folder-that-holds-files-of-a-persons-alone-and-opens-it-as-an-empty-store-beside-them-once-its-two-lock-files-name-each-directorys-role.org: A writer refuses a folder that holds files of a person's alone, and opens it as an empty store beside them once its two lock files name each directory's role
       +  defp open_beside_files!(folder) do
       +    if match?({:ok, [_ | _]}, File.ls(folder)) do
       +      RelateProcess.make_folder!(Path.join(folder, "wal"))
       +      write_lock_files!(folder)
            end
          end
        
       -  defp nothing_at?(place), do: File.lstat(place) == {:error, :enoent} or File.ls(place) == {:ok, []}
       -
       -  # UI-143: The reply the service gives when a start fails
       -  # docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org: A writing relate serve whose store was renamed writes, as it ends, into whatever is at the old path, and one ended by SIGKILL does not
       -  defp put_back(aside, place) do
       -    with {:error, cause} <- File.rename(aside, place), true <- nothing_at?(place), do: RelateProcess.refuse!(place, cause)
       -    :ok
       -  end
       -
       -  # BR-249: Starting the records service loses no record change
       -  defp remove_or_refuse_set_aside(held, store) do
       -    Enum.reduce_while(set_aside(store), :ok, fn aside, :ok ->
       -      refuse_unnamed_files!(aside)
       -
       -      case unwrap(RelateProcess.while_held(aside, &remove_if_held(&1, held, store, aside), ends_by_kill: true)) do
       -        :ok -> {:cont, :ok}
       -        refused -> {:halt, refused}
       -      end
       -    end)
       -  end
       -
       -  defp remove_if_held(conn, held, store, aside) do
       -    latest = latest(conn)
       -    if latest == nil or holds?(held, latest), do: remove(aside), else: {:error, {:set_aside_ahead, store, aside}}
       -  end
       -
       -  # docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org: A writing relate serve whose store was renamed writes, as it ends, into whatever is at the old path, and one ended by SIGKILL does not
       -  defp remove(aside) do
       -    left = String.replace(aside, ~r/\.before-([0-9a-f]{32})\z/, ".copy-\\1")
       -    if File.rename(aside, left) == :ok, do: File.rm_rf(left)
       -    :ok
       -  end
       -
       -  defp set_aside(store), do: beside(store, ".before-")
       -
       -  defp beside(store, kind), do: [folder_of(store), place(store)] |> Enum.uniq() |> Enum.flat_map(&drawn(&1, kind))
       +  # BR-270 §1: A start reads the copy only where the records store is missing
       +  # BR-271 §1, §3: The records store's folder is the service's own, and is replaced whole
       +  # docs/knowledge-base/a-relate-killed-as-it-first-writes-a-store-can-leave-a-data-file-no-manifest-names-whose-log-holds-all-or-a-folder-no-writer-opens.org: A relate killed as it first writes a store can leave a data file no manifest names, whose log holds all, or a folder no writer opens
       +  def there?(store) do
       +    folder = folder_of(store)
        
       -  # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
       -  defp drawn(folder, kind) do
       -    parent = Path.dirname(folder)
       -    prefix = Path.basename(folder) <> kind
       -
       -    with {:ok, listed} <- :file.list_dir(parent) do
       -      names = Enum.map(listed, &on_disk/1)
       -
       -      for name <- Enum.sort(names),
       -          String.starts_with?(name, prefix),
       -          String.replace_prefix(name, prefix, "") =~ ~r/\A[0-9a-f]{32}\z/,
       -          path = Path.join(parent, name),
       -          match?({:ok, %File.Stat{type: :directory}}, File.lstat(path)),
       -          do: path
       -    else
       -      _ -> []
       +    case File.ls(folder) do
       +      {:ok, names} -> "manifest.json" in names or Enum.any?(["nodes", "relationships", "wal"], &holds_data?(Path.join(folder, &1)))
       +      {:error, _} -> File.lstat(folder) != {:error, :enoent}
            end
          end
        
       -  defp same_folder?(store, copy) do
       -    with {:ok, one} <- File.stat(store), {:ok, other} <- File.stat(copy) do
       -      {one.major_device, one.inode} == {other.major_device, other.inode}
       -    else
       -      _ -> false
       +  defp holds_data?(folder) do
       +    case File.ls(folder) do
       +      {:ok, names} -> names -- [".cypherlite.lock", ".cypherlite.writer"] != []
       +      {:error, cause} -> cause not in [:enoent, :enotdir]
            end
          end
        
       -  defp settle(store, copy, rounds) do
       -    case File.lstat(folder_of(store)) do
       -      {:error, :enoent} ->
       -        clone_and_ask(nil, store, copy, rounds)
       -
       -      _ ->
       -        case File.ls(store) do
       -          {:ok, []} ->
       -            clone_and_ask(nil, store, copy, rounds)
       -
       -          _ ->
       -            refuse_unnamed_files!(store)
       -
       -            # ADR-206 §Decision: Run relate serve as the one writer of the records store
       -            unwrap(
       -              RelateProcess.while_held(
       -                store,
       -                fn held ->
       -                  with :ok <- remove_or_refuse_set_aside(held, store) do
       -                    remove_left_over(store)
       -                    clone_and_ask(held, store, copy, rounds)
       -                  end
       -                end,
       -                ends_by_kill: true
       -              )
       -            )
       -        end
       -    end
       -  end
       -
       -  # BR-249: Starting the records service loses no record change
       +  # UC-261 §3a1: Start the records service
          # UI-143: The reply the service gives when a start fails
          # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
          defp refuse_unreadable_link!(store) do
       @@ -187,7 +66,7 @@ defmodule RecsService.Copy do
            if unread? or not String.valid?(place), do: RelateProcess.refuse!(folder_of(store), :einval)
          end
        
       -  # BR-249: Starting the records service loses no record change
       +  # UC-261 §4a, §4a1: Start the records service
          # UI-143: The reply the service gives when a start fails
          defp refuse_unnamed_files!(named) do
            folder = folder_of(named)
       @@ -210,8 +89,6 @@ defmodule RecsService.Copy do
                do: name
          end
        
       -  defp raise_unnamed(named), do: raise(ArgumentError, named <> " holds data files that no manifest.json names")
       -
          @epoch "1970-01-01T00:00:00Z"
        
          # docs/knowledge-base/a-relate-killed-as-it-first-writes-a-store-can-leave-a-data-file-no-manifest-names-whose-log-holds-all-or-a-folder-no-writer-opens.org: A relate killed as it first writes a store can leave a data file no manifest names, whose log holds all, or a folder no writer opens
       @@ -219,7 +96,7 @@ defmodule RecsService.Copy do
          defp go_on_or_refuse!(_named, false, {:version, @epoch}), do: :ok
          defp go_on_or_refuse!(_named, _manifest?, {:refused, ""}), do: :ok
          defp go_on_or_refuse!(named, true, {:refused, line}), do: raise(ArgumentError, RelateProcess.named(named, line))
       -  defp go_on_or_refuse!(named, _manifest?, _), do: raise_unnamed(named)
       +  defp go_on_or_refuse!(named, _manifest?, _), do: raise(ArgumentError, named <> " holds data files that no manifest.json names")
        
          # docs/knowledge-base/a-read-only-open-writes-nothing-and-tells-another-relate-database-from-an-empty-records-store-and-data-files-with-no-manifest-read-as-empty.org: A read-only open writes nothing and tells another Relate database from an empty records store, and data files with no manifest read as empty
          defp read_only_clock(folder) do
       @@ -237,44 +114,40 @@ defmodule RecsService.Copy do
            end
          end
        
       -  # UC-251 §4: Start the records service
       -  # ADR-206 §Decision: Run relate serve as the one writer of the records store
       -  defp remove_left_over(store), do: Enum.each(beside(store, ".copy-"), &File.rm_rf/1)
       -
       -  defp clone_and_ask(held, store, copy, rounds),
       -    do: ask_clone(held, store, copy, fn outcome, clone -> take(outcome, held, clone, store, rounds) end)
       -
       -  defp ask_clone(held, store, copy, answer) do
       +  # ADR-203 §Decision: Copy the records store with relate clone while the service runs
       +  # docs/knowledge-base/relate-clone-refuses-a-destination-that-exists-and-a-clone-killed-part-way-leaves-one-a-writer-opens-as-an-empty-store.org: relate clone refuses a destination that exists, and a clone killed part way leaves one a writer opens as an empty store
       +  def with_clone(store, copy, ask, then \\ fn _clone -> :ok end) do
            RelateProcess.check_bin!(Config.relate_bin(), Config.relate_bin_as_given())
       -    # docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org: A committed copy of records/store opens only once its lock files name each directory's role
       -    write_lock_file!(Path.join(copy, ".cypherlite.lock"), "CYPHERLITE-LOCK-v1 root\n")
       -    write_lock_file!(Path.join(copy, "wal/.cypherlite.lock"), "CYPHERLITE-LOCK-v1 wal\n")
       -
       -    # docs/knowledge-base/relate-clone-refuses-a-destination-that-exists-and-a-clone-killed-part-way-leaves-one-a-writer-opens-as-an-empty-store.org: relate clone refuses a destination that exists, and a clone killed part way leaves one a writer opens as an empty store
       -    clone = draw(store, ".copy-")
       +    write_lock_files!(copy)
       +    clone = draw(store)
        
            try do
              with {:error, cause} <- File.mkdir(clone), do: RelateProcess.refuse!(clone, cause)
              with {:error, cause} <- File.rmdir(clone), do: RelateProcess.refuse!(clone, cause)
        
       -      # BR-249 §1: Starting the records service loses no record change
              clock = read_only_clock(copy)
       -
       -      # ADR-203 §Decision: Copy the records store with relate clone while the service runs
              {output, status} = RelateProcess.run(Config.relate_bin(), ["clone", copy, clone])
              if status != 0, do: raise(clone_failed(copy, output, status))
              refuse_unnamed_files!(copy)
       +      version = version_of!(copy, clock)
       +
       +      case RelateProcess.while_held(clone, fn cloned -> check_clone!(cloned, copy, version) && ask.(cloned) end) do
       +        {:ok, answer} ->
       +          then.(clone)
       +          answer
        
       -      unwrap(RelateProcess.while_held(clone, &outcome(held, &1, store, copy, clock))) |> answer.(clone)
       +        {:error, reason} ->
       +          raise ArgumentError, Start.reason(reason)
       +      end
            after
              File.rm_rf(clone)
            end
          end
        
          # docs/knowledge-base/a-vm-whose-native-name-encoding-is-latin1-lists-a-folder-by-the-bytes-on-disk-as-characters-and-file-ls-turns-each-into-utf-8-so-the-bytes-of-a-listed-name-are-not-the-bytes-on-disk.org: A VM whose native name encoding is latin1 lists a folder by the bytes on disk as characters, and File.ls turns each into UTF-8, so the bytes of a listed name are not the bytes on disk
       -  defp draw(store, kind) do
       +  defp draw(store) do
            place = place(store)
       -    if(String.valid?(place), do: place, else: folder_of(store)) <> kind <> Base.encode16(:crypto.strong_rand_bytes(16), case: :lower)
       +    if(String.valid?(place), do: place, else: folder_of(store)) <> ".copy-" <> Base.encode16(:crypto.strong_rand_bytes(16), case: :lower)
          end
        
          defp clone_failed(copy, output, status) do
       @@ -292,33 +165,7 @@ defmodule RecsService.Copy do
            end
          end
        
       -  # UC-251 §3, §3a, §3b, §3c, §3d: Start the records service
       -  # BR-249: Starting the records service loses no record change
       -  defp outcome(nil, cloned, _store, copy, clock) do
       -    version = version_of_copy(copy, clock)
       -    if version == nil and latest(cloned) == nil, do: :ignore, else: check_clone!(cloned, copy, version)
       -  end
       -
       -  defp outcome(held, cloned, store, copy, clock) do
       -    copy_latest = latest(cloned)
       -    store_latest = of_store(fn -> latest(held) end)
       -
       -    cond do
       -      copy_latest == nil -> :ignore
       -      of_store(fn -> holds?(held, copy_latest) end) -> :ignore
       -      store_latest == nil and unnamed_files(folder_of(store)) != [] -> raise_unnamed(store)
       -      store_latest == nil or holds?(cloned, store_latest) -> check_clone!(cloned, copy, version_of_copy(copy, clock))
       -      true -> {:error, {:each_lacks, store, copy}}
       -    end
       -  end
       -
       -  defp of_store(ask) do
       -    ask.()
       -  rescue
       -    error in RuntimeError -> reraise StoreFailed, [message: error.message], __STACKTRACE__
       -  end
       -
       -  defp version_of_copy(copy, clock) do
       +  defp version_of!(copy, clock) do
            case clock do
              {:refused, line} -> raise ArgumentError, RelateProcess.named(copy, line)
              {:version, version} when version in [nil, @epoch] -> nil
       @@ -326,17 +173,23 @@ defmodule RecsService.Copy do
            end
          end
        
       +  # UC-261 §3a1: Start the records service
       +  # ADR-205 §Decision: Take each record change's version from Relate's clock
          defp check_clone!(cloned, copy, version) do
            if version != nil and not holds?(cloned, version),
              do: raise(ArgumentError, copy <> ": relate clone gave a clone that does not hold its latest record change")
        
            case Relate.query!(cloned, "MATCH (p:Part) RETURN count(p) AS n") do
       -      [%{"n" => 0}] -> :take
       +      [%{"n" => 0}] -> true
              _ -> raise ArgumentError, copy <> ": " <> StoreCheck.earlier_shape_line()
            end
          end
        
       -  defp take(:take, held, clone, store, rounds) do
       +  # BR-271: The records store's folder is the service's own, and is replaced whole
       +  # UC-261 §3a1: Start the records service
       +  # docs/knowledge-base/a-rename-puts-a-directory-in-the-place-of-an-empty-one-with-its-own-mode-and-is-refused-on-a-link-to-one.org: A rename puts a directory in the place of an empty one, with its own mode, and is refused on a link to one
       +  # docs/knowledge-base/a-relate-serve-that-finds-no-store-makes-its-folder-then-its-lock-file-and-opens-whole-a-store-renamed-onto-that-folder-between.org: A relate serve that finds no store makes its folder, then its lock file, and opens whole a store renamed onto that folder between
       +  defp take(clone, store) do
            refuse_unreadable_link!(store)
            place = place(store)
        
       @@ -344,48 +197,28 @@ defmodule RecsService.Copy do
                 {:error, cause} <- File.chmod(clone, Bitwise.band(mode, 0o7777)),
                 do: RelateProcess.refuse!(clone, cause)
        
       -    if held, do: replace(clone, place, store, rounds), else: put_first(clone, place, store, rounds)
       -  end
       -
       -  defp take(outcome, _held, _clone, _store, _rounds), do: outcome
       -
       -  # BR-249 §5: Starting the records service loses no record change
       -  # UC-251 §3b, §3b1: Start the records service
       -  # docs/knowledge-base/a-rename-puts-a-directory-in-the-place-of-an-empty-one-with-its-own-mode-and-is-refused-on-a-link-to-one.org: A rename puts a directory in the place of an empty one, with its own mode, and is refused on a link to one
       -  # docs/knowledge-base/a-relate-serve-that-finds-no-store-makes-its-folder-then-its-lock-file-and-opens-whole-a-store-renamed-onto-that-folder-between.org: A relate serve that finds no store makes its folder, then its lock file, and opens whole a store renamed onto that folder between
       -  defp put_first(clone, place, store, rounds) do
       -    if set_aside(store) != [] do
       -      {:again, rounds}
       -    else
       -      case File.rename(clone, place) do
       -        :ok -> :ignore
       -        {:error, cause} -> again_or_refuse(cause, place, store, rounds)
       -      end
       +    case File.rename(clone, place) do
       +      :ok -> :ok
       +      {:error, cause} when cause in [:eexist, :enotempty] -> if there?(store), do: refuse_unnamed_files!(store), else: put_whole(clone, place, store)
       +      {:error, cause} -> raise ArgumentError, refusal(store, place, cause)
            end
          end
        
       -  # BR-249 §1: Starting the records service loses no record change
       -  # BR-257: The records store's folder is the service's own, and is replaced whole
       -  # UC-251 §3b1: Start the records service
       -  # ADR-206 §Decision: Run relate serve as the one writer of the records store
       -  # docs/knowledge-base/a-writing-relate-serve-whose-store-was-renamed-writes-as-it-ends-into-whatever-is-at-the-old-path-and-one-ended-by-sigkill-does-not.org: A writing relate serve whose store was renamed writes, as it ends, into whatever is at the old path, and one ended by SIGKILL does not
       -  defp replace(clone, place, store, rounds) do
       -    aside = draw(store, ".before-")
       -    with {:error, cause} <- File.rename(place, aside), do: raise(ArgumentError, refusal(store, place, cause))
       +  # BR-271 §1: The records store's folder is the service's own, and is replaced whole
       +  defp put_whole(clone, place, store) do
       +    left = draw(store)
       +    with {:error, cause} <- File.rename(place, left), do: raise(ArgumentError, refusal(store, place, cause))
       +    put = if there?(left), do: {:error, :eexist}, else: File.rename(clone, place)
        
       -    case File.rename(clone, place) do
       -      :ok ->
       -        if rounds > 1, do: {:again, rounds - 1}, else: :ignore
       -
       -      {:error, cause} ->
       -        File.rename(aside, place)
       -        again_or_refuse(cause, place, store, rounds)
       +    if put == :ok do
       +      File.rm_rf(left)
       +    else
       +      with {:error, cause} <- File.rename(left, place), do: RelateProcess.refuse!(left, cause)
       +      {:error, cause} = put
       +      RelateProcess.refuse!(place, cause)
            end
          end
        
       -  defp again_or_refuse(cause, _place, _store, rounds) when cause in [:eexist, :enotempty] and rounds > 1, do: {:again, rounds - 1}
       -  defp again_or_refuse(cause, place, store, _rounds), do: raise(ArgumentError, refusal(store, place, cause))
       -
          # UI-143: The reply the service gives when a start fails
          def refusal(store, _place, :ebusy),
            do: store <> " is where a disk is mounted, and the copy cannot take its place whole: name a folder in it"
       @@ -418,8 +251,11 @@ defmodule RecsService.Copy do
            end
          end
        
       -  defp unwrap({:ok, outcome}), do: outcome
       -  defp unwrap({:error, _} = refused), do: refused
       +  # docs/knowledge-base/a-committed-copy-of-records-store-opens-only-once-its-lock-files-name-each-directorys-role.org: A committed copy of records/store opens only once its lock files name each directory's role
       +  defp write_lock_files!(folder) do
       +    write_lock_file!(Path.join(folder, ".cypherlite.lock"), "CYPHERLITE-LOCK-v1 root\n")
       +    write_lock_file!(Path.join(folder, "wal/.cypherlite.lock"), "CYPHERLITE-LOCK-v1 wal\n")
       +  end
        
          defp write_lock_file!(path, content) do
            case File.stat(path) do
       @@ -428,14 +264,6 @@ defmodule RecsService.Copy do
            end
          end
        
       -  # ADR-205 §Decision: Take each record change's version from Relate's clock
       -  def latest(conn) do
       -    case Relate.query!(conn, @latest) do
       -      [%{"last" => last}] -> Stamp.nine(last)
       -      [] -> nil
       -    end
       -  end
       -
          # ADR-204 §Consequences: Write each record change under a version of its own
          def holds?(conn, version) do
            [%{"holds" => holds}] = Relate.query!(conn, @holds, %{"v" => version})
       diff --git a/service/lib/recs_service/service.ex b/service/lib/recs_service/service.ex
       index dd4f1dab..f097423b 100644
       --- a/service/lib/recs_service/service.ex
       +++ b/service/lib/recs_service/service.ex
       @@ -1,7 +1,7 @@
        defmodule RecsService.Service do
          alias RecsService.Config
        
       -  # UC-251 §2, §2f, §2f1, §3: Start the records service
       +  # UC-261 §2, §2f, §2f1, §3: Start the records service
          def children do
            store = Config.store()
            place = Config.place()
       @@ -12,7 +12,6 @@ defmodule RecsService.Service do
              {RecsService.Copy, store: store, copy: Config.copy()},
              {RecsService.RelateProcess, bin: Config.relate_bin(), bin_as_given: Config.relate_bin_as_given(), store: store},
              {RecsService.Relate, relate: RecsService.RelateProcess},
       -      %{id: :look_again, start: {RecsService.Copy, :look_again, [store, RecsService.Relate]}},
              RecsService.StoreCheck,
              {RecsService.Writer, conn: RecsService.Relate},
              %{
       @@ -31,7 +30,7 @@ defmodule RecsService.Service do
            end
          end
        
       -  # UC-251 §2f, §2f1: Start the records service
       +  # UC-261 §2f, §2f1: Start the records service
          def hold!(place, ip) do
            case :gen_tcp.listen(place.port, ip: ip, reuseaddr: true) do
              {:ok, held} -> held
       @@ -39,7 +38,7 @@ defmodule RecsService.Service do
            end
          end
        
       -  # UC-251 §2f, §2f1: Start the records service
       +  # UC-261 §2f, §2f1: Start the records service
          # docs/knowledge-base/on-linux-a-listener-given-so-reuseport-after-its-bind-lets-another-that-has-it-listen-beside-it-and-keeps-out-one-that-has-not.org: On Linux a listener given SO_REUSEPORT after its bind lets another that has it listen beside it, and keeps out one that has not
          def start_bandit(place, ip, held, web \\ []) do
            beside = with :ok <- :inet.setopts(held, reuseport: true), do: bandit(place, ip, web, reuseport: true)
       diff --git a/service/lib/recs_service/start.ex b/service/lib/recs_service/start.ex
       index 14f27a32..a4d39448 100644
       --- a/service/lib/recs_service/start.ex
       +++ b/service/lib/recs_service/start.ex
       @@ -13,7 +13,7 @@ defmodule RecsService.Start do
          @impl :gen_event
          def init(_), do: {:ok, []}
        
       -  # UC-251 §1a, §1a1: Start the records service
       +  # UC-261 §1a, §1a1: Start the records service
          # UI-143 §4: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
          @impl :gen_event
       @@ -23,7 +23,7 @@ defmodule RecsService.Start do
          @impl :gen_event
          def handle_call(_, state), do: {:ok, :ok, state}
        
       -  # UC-251 §1a, §1a1, §4a, §4a1: Start the records service
       +  # UC-261 §1a, §1a1, §4a, §4a1: Start the records service
          # UI-143: The reply the service gives when a start fails
          # IO-185 §1: Exit status and stream of a start that fails
          # docs/knowledge-base/an-application-that-halts-the-vm-as-its-start-fails-leaves-no-report-of-the-runtimes-or-mixs-and-a-primary-filter-holds-back-what-its-children-log.org: An application that halts the VM as its start fails leaves no report of the runtime's or Mix's, and a primary filter holds back what its children log
       @@ -118,16 +118,7 @@ defmodule RecsService.Start do
            System.halt(1)
          end
        
       -  # UI-133: The reply the service gives when it refuses to start
       -  def reason({:each_lacks, store, copy}) do
       -    "the records store it writes, at #{store}, and the copy, at #{copy}, each hold a record change the other lacks; neither was changed\n" <>
       -      "to start on one, move the other to another folder and start the service again, then propose again what only the one you moved held"
       -  end
       -
          # UI-143: The reply the service gives when a start fails
       -  def reason({:set_aside_ahead, store, aside}),
       -    do: "the records store an earlier start set aside, at #{aside}, holds a record change the records store it writes, at #{store}, lacks; neither was changed"
       -
          def reason({:shutdown, {:failed_to_start_child, _child, reason}}), do: reason(reason)
          def reason({:refused, place, cause}), do: RecsService.Service.refusal(place, cause)
          def reason({:relate_serve_exited, status, _output}), do: "relate serve ended with exit status #{status}"
       diff --git a/service/lib/recs_service/web.ex b/service/lib/recs_service/web.ex
       index 3c9e4079..c66fe880 100644
       --- a/service/lib/recs_service/web.ex
       +++ b/service/lib/recs_service/web.ex
       @@ -1,7 +1,7 @@
        defmodule RecsService.Web do
          import Plug.Conn
        
       -  alias RecsService.{Copy, Reads, Writer}
       +  alias RecsService.{CheckCopy, Reads, Writer}
        
          @parsers Plug.Parsers.init(parsers: [:json], json_decoder: JSON, pass: ["*/*"])
        
       @@ -159,11 +159,11 @@ defmodule RecsService.Web do
          defp route(conn, "GET", ["checks", "citations"], o),
            do: reply(conn, 200, Reads.check_citations(o.relate, read_opts(conn)))
        
       -  # UC-259 §8, §8b, §8c: Agree to a proposal
       +  # UC-262 §8, §8b, §8c: Agree to a proposal
          # UI-150: The reply that says whether the copy holds a record change the records store lacks
          defp route(conn, "GET", ["checks", "copy"], o) do
            case conn.query_params["copy"] do
       -      copy when is_binary(copy) and copy != "" -> reply(conn, 200, Copy.check(o.relate, o.store, copy))
       +      copy when is_binary(copy) and copy != "" -> reply(conn, 200, CheckCopy.check(o.relate, o.store, copy))
              _ -> reply(conn, 400, %{"error" => "check copy needs copy"})
            end
          end

4. README.md says what a start does with the copy, for `BR-270: A start reads the copy only where the records store is missing` and `BR-271: The records store's folder is the service's own, and is replaced whole`. `difference 4 | git apply`.

       diff --git a/README.md b/README.md
       index 82a13db0..71c62d1d 100644
       --- a/README.md
       +++ b/README.md
       @@ -72,8 +72,10 @@ gives the place and says where to name another.
        
        This project commits a copy of its records store at `records/store`, made with
        `relate clone` while the service runs; `AGENTS.md` gives the command. A start
       -compares the two: it takes the copy where that is ahead, and refuses, changing
       -neither, where each holds a record change the other lacks.
       +reads the copy only where the folder of the records store holds none: the copy
       +then takes the place of that folder, whole. Where a records store is there, the
       +service starts on it, as it is, and leaves the copy as it was, whatever each
       +holds.
        
        - `service/` is the records service, in Elixir. It supervises `relate serve`
          from `.relate/bin/relate` as the one writer of the store, holds the write

5. For `BR-241: Work is reported done only on checks run after its last change`: `(cd service && own_network mix compile --force --warnings-as-errors)` ends 0, and `whole_suite` gives "828 tests in all, 0 failures", in about four minutes: the 858 before, less the 30 of step 1, less the one of step 2 that ran a second time for a records store that is there, and one more, of a folder that holds a person's file and no copy beside it. The six with the tag binary are left out by the suite itself. A test that depends on timing and fails there is run alone once before it is called a failure. recs_db/ is not changed, and holds the 421 it held.
6. `git grep -nE '\b(BR-249|UC-251|UC-259|BR-257|BR-253|UI-133)\b' -- $(git diff --name-only -- service)` gives nothing. `git status --short` names README.md, the new entry of docs/knowledge-base/, in service/lib/recs_service/ check_copy.ex, which is new, config.ex, copy.ex, service.ex, start.ex and web.ex, and in service/test/recs_service/ check_copy_test.exs, copy_test.exs and start_copy_test.exs, and nothing else in service/. Delete P, by its name, in a command of its own. Commit the eleven files from a shell with your own HOME, each staged by its name, with this message above the attribution lines your session gives you:

       service: a start reads the copy only where the records store is missing, and compares nothing (BR-270, BR-271, BR-272, UC-261)
