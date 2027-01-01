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

MIX_ENV=test mix compile || exit 1

work=$(mktemp -d "${TMPDIR:-/tmp}/recs-test-parts.XXXXXX") || exit 1
pids=()
trap 'for pid in ${pids[*]}; do kill -KILL "$pid" 2>/dev/null; done; wait; rm -rf "$work"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

for i in "${!parts[@]}"; do
  mkdir "$work/$i" || exit 1
  TMPDIR=$work/$i unshare --user --map-current-user --keep-caps --net --pid --fork --mount-proc --kill-child \
    sh -c 'ip link set lo up; setpriv --inh-caps=-all --ambient-caps=-all "$@"; exit $?' sh \
    mix test ${parts[i]} "$@" </dev/null >"$work/$i.log" 2>&1 &
  pids+=($!)
done

failed=()
for i in "${!parts[@]}"; do
  wait "${pids[i]}" || failed+=("$i")
  echo "part $((i + 1)) of ${#parts[@]}: $(grep -E '^[0-9]+ tests?, ' "$work/$i.log" || echo 'no count of tests')"
done

for i in ${failed[*]}; do
  printf '\n==== part %d failed ====\n' $((i + 1))
  cat "$work/$i.log"
done

[ ${#failed[@]} -eq 0 ]
