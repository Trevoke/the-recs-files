---
carried-out: 48447367b2a8aa7a81894128f861df504987da26
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-kickstart-story-4, on the branch trf-2026-12-27-kickstart-story-4, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the script step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is published, pushed, or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T02:24:12.525213737Z/epic-2-story-1-task-1.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

It is carried out after task 1 of user story 1 of epic 1, as both change the map and the skill flow. It changes citations alone, and no behaviour of the code: step 3 shows it, as each file of code is the same before and after once Elixir has parsed it, which leaves out its comments.

1. Write the checks to a file, and see them fail on the text as it is, for `UC-268 §8d, §8d1: Agree to a proposal` and `IO-170: A reification map`: `block 1 >$P/checks.sh; bash $P/checks.sh` says "not so" 3 times.

       say() { if [ "$1" = "$2" ]; then echo "so: $3"; else echo "not so: $3"; fi; }
       count() { git grep -h "$1" -- "${@:2}" | wc -l; }
       say "$(count UC-262 service recs_db README.md docs/reification-skills-map.csv skills AGENTS.md CONTRIBUTING.md docs/knowledge-base packaging)" 0 'no place names the withdrawn record'
       say "$(for d in service recs_db README.md docs/reification-skills-map.csv skills/skill-flow.dot; do count UC-268 $d; done | paste -sd' ')" '31 14 1 32 1' 'each place that named it names its successor'
       say "$(/usr/bin/grep -c '^UC-268,8d1\{0,1\},skills/recs-writing-records/SKILL.md,70,70$' docs/reification-skills-map.csv)" 2 'the map has the rows of a service on another machine'

2. The citations, and the two rows for a service on another machine, which recs-writing-records says already: every section cited has the same key and says the same in UC-268 as in UC-262. `block 2 >$P/edit.sh; bash $P/edit.sh` says nothing.

       git grep -lz UC-262 -- service recs_db README.md docs/reification-skills-map.csv skills/skill-flow.dot | xargs -0 sed -i 's/UC-262/UC-268/g'
       sed -i '/^UC-268,8c1,skills\/recs-writing-records\/SKILL.md,/a UC-268,8d,skills/recs-writing-records/SKILL.md,70,70\nUC-268,8d1,skills/recs-writing-records/SKILL.md,70,70' docs/reification-skills-map.csv

3. See that nothing but the citation differs: `block 3 >$P/same.sh; bash $P/same.sh` says "15 files of code compared" alone.

       git diff --name-only | while read -r file; do
         cmp -s <(git show "HEAD:$file" | sed 's/UC-262/UC-268/g') <(/usr/bin/grep -v '^UC-268,8d1\{0,1\},' "$file") || echo "$file differs in more than the citation"
       done
       git diff --name-only -- service recs_db >$P/code
       while read -r file; do mkdir -p "$P/before/$(dirname "$file")"; git show "HEAD:$file" >"$P/before/$file"; done <$P/code
       cat >$P/same.exs <<'END'
       [before, now, list] = System.argv()
       files = list |> File.read!() |> String.split()
       for file <- files do
         [one, other] = for root <- [before, now], do: Path.join(root, file) |> File.read!() |> Code.string_to_quoted!()
         if one != other, do: IO.puts("#{file} differs in code")
       end
       IO.puts("#{length(files)} files of code compared")
       END
       root=$PWD; (cd recs_db && elixir $P/same.exs $P/before $root $P/code)

4. See the checks pass, and the files as they were tried: `bash $P/checks.sh` says "so" 3 times, and `block 4 | sha256sum -c --quiet` says nothing.

       9d3381d09570737f4affd334c8a9199cbb4b4d0f178c1bbe6446dd905839db29  README.md
       50c4638cec1ea4b480c3c5dfab9ab7449f5166fdb4cc4189db43f682c43468a3  docs/reification-skills-map.csv
       c4ccc10eb6a9d490fb64074a38e1da47103cba12d704814ee5543cbe819f6d31  recs_db/lib/recs_db/cli.ex
       5259ee20267a82501504e12b61e4a7f4ead8e1de70117a03ac20482140bf828e  recs_db/lib/recs_db/copy.ex
       d62c0fa73960af634db8f95081dbf33a4333c99a2a7095d7d02746f39780ad1e  recs_db/test/recs_db/cli_test.exs
       87879d38d59029f1496e1a8060ce1a07b1462d079f31d17985941b84572a72ba  recs_db/test/recs_db/main_test.exs
       051acf1057b2b0ceef697e1fa29db2d38a9e615d057677c07525a800a4d4ccfb  service/lib/recs_service/check_copy.ex
       37d9bef9e43a85c2fb4953fe1478221a9522c2c65a0e7334c5592dbd737dfa25  service/lib/recs_service/proposals.ex
       06af9150a67ce9f03da8bb1dcc2a15729c42bb9036fe9c882b5eb17a3ed753e9  service/lib/recs_service/reads.ex
       c5bc6195704f45348836e80efea1b6b06b68f1ccffe47ca17edc17e8d60d74d1  service/lib/recs_service/web.ex
       9c4875be40c4f0462c8091b7bf4be7f446de3d22d92f484a3ae726a94c620672  service/test/recs_service/check_copy_test.exs
       db44401cc2a67334d7c467bdf3f7debcaeca5a4d9aa087cc21157b1c2fc27f8f  service/test/recs_service/edge_moves_agree_test.exs
       80143f079a44b0cc2507c83f2151dd88470293a0b93ed167fc8cf49f80a65ad5  service/test/recs_service/proposals_test.exs
       315acea823f0e9493e38bf4fc036af02a1b8b0105b9cf1b3696cc59609b2c364  service/test/recs_service/revise_test.exs
       97881c80f024184c378df18b65fd241046b506101666358fbbc8c76825bab8a5  service/test/recs_service/web_test.exs
       a560f38e267eebd2c1b7b235a7ece473fca283fb04fa4de4621532bae378838a  service/test/rules/a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off_test.exs
       a3d46906801c8487155bd2c8ee80940e0d8dd24ee87cc41f32ba5ce73416975a  service/test/rules/supersedes_standing_test.exs
       ebe7b08467427677b853ab1b33ffbab0852013dd8ab32db576a01ce1aabb7d2f  skills/skill-flow.dot

5. See that each row of the map that names UC-268, or is on recs-kickstart, names a record that stands, a section it has and lines its file has, and that no row is there twice: `block 5 >$P/rows.sh; bash $P/rows.sh` says 1555 alone.

       map=docs/reification-skills-map.csv
       awk -F, '$1 == "UC-268" || $3 ~ "^skills/recs-kickstart/"' $map | while IFS=, read -r record key file first last; do
         [ -e $P/$record ] || (cd recs_db && /home/stag/src/workbench/recs-files-relatedb/recs_db/recs-db show $record </dev/null) >$P/$record
         sed -n 2p $P/$record | /usr/bin/grep -q '^Accepted since ' || echo "$record does not stand"
         [ -z "$key" ] || awk -v k="$key" '/^(Section|Step|Extension|Interest|Variation) / { s = $0; sub(/^(Section|Step|Extension|Interest|Variation) /, "", s); if (index(s, k ":") == 1 || index(s, k " (") == 1) f = 1 } index($0, k ". ") == 1 || index($0, "- " k ": ") == 1 { f = 1 } END { exit !f }' $P/$record || echo "$record has no $key"
         [ "$last" -ge "$first" ] && [ "$last" -le "$(wc -l <$file)" ] || echo "$record,$key: $file has no lines $first to $last"
       done
       sort $map | uniq -d
       wc -l <$map

6. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 6 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add README.md docs/reification-skills-map.csv skills/skill-flow.dot $(cat $P/code)
       git commit -q -m "Cite UC-268 where UC-262 was cited, and nothing else (UC-268)" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out:$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: UC-268 cited in place of UC-262, epic 2, user story 1, task 1 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
