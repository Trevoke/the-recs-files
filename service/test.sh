#!/usr/bin/env bash
# docs/knowledge-base/mix-deals-the-test-files-to-its-partitions-in-turn-by-name-and-so-can-leave-nearly-all-of-a-suites-time-in-a-few-of-them.org: Mix deals the test files to its partitions in turn by name, and so can leave nearly all of a suite's time in a few of them
set -um
cd "$(dirname "$0")" || exit 1

parts=(
  "test/recs_service/start_copy_folder_test.exs test/recs_service/check_copy_test.exs test/recs_service/relate_process_test.exs"
  "test/recs_service/start_test.exs test/recs_service/fetch_test.exs"
  "test/recs_service/start_copy_test.exs test/recs_service/vectors_test.exs test/recs_service/check_compile_test.exs
   test/rules/a_proposals_data_descriptions_compile_with_those_that_rest_on_them_test.exs
   test/recs_service/edge_moves_agree_test.exs test/recs_service/web_test.exs test/recs_service/reads_test.exs"
)

for file in ${parts[*]}; do
  [ -f "$file" ] || { echo "test.sh names $file, which is not there" >&2; exit 1; }
done

parts+=("$(find test -name '*_test.exs' | grep -vxF -f <(printf '%s\n' ${parts[*]}) | LC_ALL=C sort)")

own=(unshare --user --map-current-user --keep-caps --net --pid --fork --mount-proc --kill-child
  sh -c 'ip link set lo up; setpriv --inh-caps=-all --ambient-caps=-all "$@"; exit $?' sh)

"${own[@]}" true || {
  echo "test.sh: no part can be given namespaces of its own here; plain 'mix test' in service/ still runs the whole suite, only slower" >&2
  exit 1
}

MIX_ENV=test mix compile || exit 1

failures=${MIX_BUILD_PATH:-${MIX_BUILD_ROOT:-_build}/test}/lib/recs_service/.mix/.mix_test_failures

work=$(mktemp -d "${TMPDIR:-/tmp}/recs-test-parts.XXXXXX") || exit 1
pids=()
trap 'for pid in ${pids[*]}; do kill -KILL "$pid" 2>/dev/null; done; wait; chmod -R u+rwX "$work"; rm -rf "$work"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

for i in "${!parts[@]}"; do
  mkdir "$work/$i" || exit 1
  [ ! -f "$failures" ] || cp "$failures" "$work/$i.failures" || exit 1
  TMPDIR=$work/$i RECS_TEST_FAILURES=$work/$i.failures "${own[@]}" \
    mix test ${parts[i]} "$@" </dev/null >"$work/$i.log" 2>&1 &
  pids+=($!)
done

failed=()
for i in "${!parts[@]}"; do
  wait "${pids[i]}" || failed+=("$i")
  echo "part $((i + 1)) of ${#parts[@]}: $(grep -E '^[0-9]+ tests?, ' "$work/$i.log" || echo 'no count of tests')"
done

elixir -e '
  [list | parts] = System.argv()
  read = fn file ->
    case File.read(file) do
      {:ok, binary} -> elem({1, _} = :erlang.binary_to_term(binary), 1)
      {:error, :enoent} -> %{}
    end
  end
  before = with :all <- read.(list), do: %{}
  ran = Enum.map(parts, read)

  joined =
    if :all in ran do
      :all
    else
      passed = Enum.flat_map(ran, &(Map.keys(before) -- Map.keys(&1)))
      Enum.reduce(ran, Map.drop(before, passed), &Map.merge(&2, Map.drop(&1, Map.keys(before))))
    end

  File.mkdir_p!(Path.dirname(list))
  File.write!(list, :erlang.term_to_binary({1, joined}))
' "$failures" $(for i in "${!parts[@]}"; do [ ! -f "$work/$i.failures" ] || echo "$work/$i.failures"; done)

for i in ${failed[*]}; do
  printf '\n==== part %d failed ====\n' $((i + 1))
  cat "$work/$i.log"
done

[ ${#failed[@]} -eq 0 ]
