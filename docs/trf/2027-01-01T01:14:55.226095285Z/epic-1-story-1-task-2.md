---
carried-out: 1c5daaec
---
Every command is run in bash, never zsh, from the root of a worktree with the branch trf-2027-01-01-start-says in it, in one shell. P is a new folder of ~/.cache/the-recs-files-build/, made with `mktemp -d ~/.cache/the-recs-files-build/XXXXXX`, exported, and removed at the end, `chmod -R u+w $P` first. `block N` prints the script or patch step N holds, so that nothing is copied by hand; run it as the step says. The service at 127.0.0.1:4790 is only read: never stop or start it, and send it nothing that writes; signal no process you did not start; no test uses port 4790 or 4791. Nothing is published, pushed, installed or copied to .claude/skills/, and nothing is written under the ~/.local/share/ of this machine. Where a check does not say what its step has it say, or a patch does not apply, stop and say so. A commit's message ends with the attribution lines your own instructions give, for your own model. These lines come first:

       plan=docs/trf/2027-01-01T01:14:55.226095285Z/epic-1-story-1-task-2.md
       block() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" $plan | sed -n 's/^       //p; s/^$//p'; }
       first() { (plan=docs/trf/2027-01-01T01:14:55.226095285Z/epic-1-story-1-task-1.md; block $1); }

1. The tools: `first 1 >$P/env.sh`. `git grep -c 'say_where_it_answers' -- service/lib` names application.ex and service.ex, as task 1 is carried out; where it says nothing, stop.
2. Move each citation, for `UC-219 §i2: Bring the reification up to the standing records`: `block 2 >$P/citations.py; python3 $P/citations.py` says `111 citations moved in 18 files`; run again, `0 citations moved in 0 files`. Each keeps its section, as the successors keep the keys. It leaves UI-181, IO-201 and ADR-223 to TRF-289.

       import re, subprocess
       NEW = {"UC-308": "UC-313", "UI-182": "UI-186", "UI-135": "UI-187"}
       CITED = re.compile(r"\b(UC-308|UI-182|UI-135)\b")
       STARTS = ("The reply the service gives when a start goes on past what it met", "The reply the service gives as it starts")
       files = subprocess.run(["git", "grep", "-lE", CITED.pattern, "--", "service", "recs_db", "packaging", "docs/knowledge-base"], capture_output=True, text=True).stdout.split("\n")[:-1]
       count = 0
       for path in files:
           with open(path, encoding="utf-8", newline="") as f:
               lines = f.read().split("\n")
           for i, line in enumerate(lines):
               new, n = CITED.subn(lambda m: NEW[m[1]], line)
               if "UI-182" in line:
                   assert STARTS[0] in line, (path, line)
                   new = new.replace(*STARTS)
               lines[i], count = new, count + n
           with open(path, "w", encoding="utf-8", newline="") as f:
               f.write("\n".join(lines))
       print(count, "citations moved in", len(files), "files")

3. The binary's own test and README.md, for `UI-186 §3: The reply the service gives as it starts`: `block 3 >$P/texts.py; python3 $P/texts.py` ends 0 and says nothing.

       def sub(p, a, b):
           with open(p, encoding="utf-8") as f: s = f.read()
           assert s.count(a) == 1, (p, s.count(a), a[:80])
           with open(p, "w", encoding="utf-8") as f: f.write(s.replace(a, b))

       sub("packaging/test-binary.sh", """    cat said service.said
       """, """    cat said service.said
           # UI-186 §3: The reply the service gives as it starts
           is "the service says that it loads the model and then where it answers, and no more" \\
             [ "$(grep -E "^the service |Running" service.said)" = "the service is loading ${model%-*} before it starts
       the service answers at http://127.0.0.1:4790" ]
       """)
       sub("README.md", "- Each start takes some seconds more, to load it.\n", "- Each start takes some seconds more, to load it, and says so first.\n")
       sub("README.md", "in `$TMPDIR`, or in `/tmp` where that is not set. Check that it answers at the\nusual place with `curl -s http://127.0.0.1:4790/projections/ADR`; at another,\nput that place in the command.\n",
           "in `$TMPDIR`, or in `/tmp` where that is not set. Once it answers, it says\nso there, and where: \"the service answers at http://127.0.0.1:4790\".\n")

4. See that it is whole: `block 4 >$P/whole.sh; bash $P/whole.sh` says "so" three times. Then each suite whole, one after the other, in the background: `(. $P/env.sh; tests whole service)` says `1041 tests, 0 failures (7 excluded)` in some 16 minutes, and `(. $P/env.sh; tests whole-db recs_db)` says `464 tests, 0 failures (11 excluded)`.

       if git grep -qE '\b(UC-308|UI-182|UI-135)\b' -- service recs_db packaging README.md docs/knowledge-base; then echo "not so: a citation of a withdrawn record is left"; else echo "so: none is left"; fi
       if git diff -U0 HEAD -- service | grep -E '^[-+]' | grep -vE '^(---|\+\+\+) |^[-+] *# (UC-308|UC-313|UI-182|UI-186|UI-135|UI-187)\b' | grep -q .; then echo "not so: more than a citation changed in service/"; else echo "so: citations alone changed in service/"; fi
       if git grep -nE 'Running RecsService' -- . ':!docs' ':!records' ':!rework*' | grep -q .; then echo "not so: something waits on Bandit's line"; else echo "so: nothing waits on Bandit's line"; fi

5. Build the binaries once and run them in their container, as README.md says: `block 5 >$P/binary.sh; bash $P/binary.sh` lists the lines that open with "yes:", none that opens with "NO:", and, among them, "yes: the service says that it loads the model and then where it answers, and no more". It takes some 3 minutes, in the background, and needs podman, the network and 7,000 MB of memory free.

       main=/home/stag/src/workbench/recs-files-relatedb
       cp -a $main/.worktrees/trf-2026-12-26-binaries-epic-2/.erlang $P/erlang
       RECS_RELATE_BIN=$main/.relate/bin/relate sh packaging/build-binary.sh $P/binaries $P/erlang >$P/build.log 2>&1 || tail -20 $P/build.log
       sh packaging/test-binary.sh $P/binaries >$P/binary.log 2>&1
       grep -E '^(yes|NO|the service)' $P/binary.log

6. Commit by name: `block 6 >$P/commit.sh; bash $P/commit.sh`, with your attribution lines added to the message. Then replace false at the top of this file with the SHA of that commit, commit this file alone, for `IO-188 §done: The files of a change's plans and inferences`, and remove P. Once TRF-289 is merged and this branch has taken congruence in, the step 2 script is run again and the first line of step 4's says "so"; what it moved then is committed by name.

       git diff --name-only HEAD -- service packaging README.md docs/knowledge-base >$P/files
       git commit -q -m "Every citation in the code names a record that stands, up to 2027-01-01T01:14:55.226095285Z; the binary's test and README.md: what a start says" --pathspec-from-file=$P/files
