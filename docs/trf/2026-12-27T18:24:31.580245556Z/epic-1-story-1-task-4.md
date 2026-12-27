---
carried-out: 6ff97da7cd505125ab5e10d60dcf9ac294815737
---
Every command is run in bash from the root of the worktree .worktrees/trf-2026-12-27-small-items, on the branch trf-2026-12-27-small-items, in one shell. P is a new folder of your scratchpad, made with `mktemp -d`, exported, and removed at the end. `block N` prints the patch or the script step N holds; run it as the step says, so that nothing is copied by hand. The service at 127.0.0.1:4790 is only read: never stop or start it. Nothing is pushed, merged or copied to .claude/skills/. Where a check does not say what its step has it say, stop and say so. These two lines come first:

       plan=docs/trf/2026-12-27T18:24:31.580245556Z/epic-1-story-1-task-4.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }

1. See the fault: `(cd recs_db && mix escript.build >/dev/null); ./recs_db/recs-db 2>&1 | head -n 3` says "corrupt atom table", as a folder above the repository names an older Erlang. No record speaks of it; the knowledge base's entry of step 2 says why.

2. Name the Erlang and the Elixir at the root of the repository, as recs_db/ and service/ do, and add the fact to the knowledge base, for `ADR-184 §Context: Write the knowledge base in org`: `block 2 >$P/mend.patch; git apply $P/mend.patch; ./recs_db/recs-db 2>&1 | head -n 1` says "usage: recs-db [--service URL] [--json] COMMAND", and `cmp .tool-versions recs_db/.tool-versions && cmp .tool-versions service/.tool-versions` says nothing.

       diff --git a/.tool-versions b/.tool-versions
       new file mode 100644
       index 00000000..1b175d46
       --- /dev/null
       +++ b/.tool-versions
       @@ -0,0 +1,2 @@
       +erlang 28.3
       +elixir 1.19.5-otp-28
       diff --git a/docs/knowledge-base/an-escript-otp-28-compiled-says-corrupt-atom-table-under-otp-27-and-asdf-runs-it-with-the-erlang-of-the-folder-it-is-called-from.org b/docs/knowledge-base/an-escript-otp-28-compiled-says-corrupt-atom-table-under-otp-27-and-asdf-runs-it-with-the-erlang-of-the-folder-it-is-called-from.org
       new file mode 100644
       index 00000000..c895c342
       --- /dev/null
       +++ b/docs/knowledge-base/an-escript-otp-28-compiled-says-corrupt-atom-table-under-otp-27-and-asdf-runs-it-with-the-erlang-of-the-folder-it-is-called-from.org
       @@ -0,0 +1,33 @@
       +#+TITLE: An escript OTP 28 compiled says "corrupt atom table" under OTP 27, and asdf runs it with the Erlang of the folder it is called from
       +
       +*What it establishes.* =recs_db/recs-db= is an escript: its first line has
       +=env= find =escript= on the PATH, and the code in it is of the Erlang that
       +compiled it. Under Erlang/OTP 27 the code OTP 28 compiled does not load, and
       +all that is said is "corrupt atom table". Where asdf gives the Erlang, its
       +=escript= is a shim that takes the version from the nearest =.tool-versions= at
       +or above the folder it is called from, and not above the script. So the same
       +=recs-db= runs from =recs_db/=, whose =.tool-versions= names 28.3, and fails from
       +the root of the repository where a folder above it names 27. A =.tool-versions= at
       +the root that names 28.3 too mends it for every folder of the repository, and
       +for each git worktree under it.
       +
       +*On the sources.* Runs on 2026-12-27, on Linux, with asdf 0.19.0 and Erlang
       +27.0.1 and 28.3 installed by it; =T= is a new folder, and =recs-db= was built by
       +=mix escript.build= in =recs_db/=.
       +
       +#+begin_src sh
       +mkdir -p $T/repository/recs_db
       +cp recs-db .tool-versions $T/repository/recs_db/
       +echo 'erlang 27.0.1' >$T/.tool-versions
       +cd $T/repository
       +recs_db/recs-db 2>&1 | grep -m1 -e corrupt -e usage
       +(cd recs_db && ./recs-db 2>&1 | grep -m1 -e corrupt -e usage)
       +cp recs_db/.tool-versions .
       +recs_db/recs-db 2>&1 | grep -m1 -e corrupt -e usage
       +#+end_src
       +
       +#+begin_example
       +  corrupt atom table
       +usage: recs-db [--service URL] [--json] COMMAND
       +usage: recs-db [--service URL] [--json] COMMAND
       +#+end_example

3. Commit by name, then the commit in this plan's front matter, in a commit of its own, with `block 3 >$P/commit.sh; plan=$plan bash $P/commit.sh`; then `rm -r $P`.

       set -e
       git add .tool-versions docs/knowledge-base/an-escript-otp-28-compiled-says-corrupt-atom-table-under-otp-27-and-asdf-runs-it-with-the-erlang-of-the-folder-it-is-called-from.org
       git commit -q -m "recs-db runs from the root of the repository: the Erlang it was built with is named there too" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
       sed -i "s/^carried-out: false$/carried-out: $(git rev-parse HEAD)/" $plan
       git add $plan
       git commit -q -m "docs/trf: small items, epic 1, user story 1, task 4 carried out" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
       Claude-Session: https://claude.ai/code/session_015f8R6hmufueYd4hZcXfsDz"
