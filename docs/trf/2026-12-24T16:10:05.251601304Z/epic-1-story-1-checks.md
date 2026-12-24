Set-up, once for the file; its commands are for bash. `BASE` is the revision the user story's work starts from, `END` the one it ends at, and `REV` the revision checked: `END` as the user story ends, the merged revision once the change is merged. The records are read from a records store made for the checks, the copy the checkout holds, as `BR-247 §1: Reification checks run on a records store of their own` gives, in a network namespace of its own, so the live service is not met; `RECS_PORT` is given beside `RECS_PLACE` for a revision whose service does not read `RECS_PLACE` yet. An identifier in a fixture, an example or recorded output is no citation.

    R=/home/stag/src/workbench/recs-files-relatedb; BASE=<revision>; END=<revision>; REV=<revision>
    S=$(realpath "$(mktemp -d)"); W=$S/w; mkdir "$S/home" "$S/was" "$S/now"
    git -C $R worktree add --detach $W $REV && cp -a $R/service/deps $W/service/deps
    E=$(cd $W/service && dirname "$(asdf which mix)"); L=$(cd $W/service && dirname "$(asdf which erl)")
    ( unshare -rn sh -c 'ip link set lo up; exec sleep infinity' & echo $! >$S/ns.pid ); sleep 1
    in_ns() { nsenter -t $(cat $S/ns.pid) -U -n --preserve-credentials env -u RECS_HOST -u RECS_SERVICE HOME=$S/home PATH=$E:$L:/usr/bin:/bin MIX_HOME=$(dirname $E)/.mix HEX_HOME=$S/hex HEX_OFFLINE=1 RECS_RELATE_BIN=$R/.relate/bin/relate RECS_STORE=$S/store RECS_PLACE=http://127.0.0.1:4900 RECS_PORT=4900 "$@"; }
    (cd $W/service && in_ns mix compile) && (cd $W/recs_db && in_ns mix escript.build)
    (cd $W/service && in_ns sh -c 'echo $$ >'$S'/service.pid; exec mix run --no-halt' </dev/null >$S/service.log 2>&1 &)
    db() { (cd $W/recs_db && in_ns ./recs-db --service http://127.0.0.1:4900 "$@"); }
    until db proposals >/dev/null 2>&1; do sleep 1; done
    cd $W; M=docs/reification-skills-map.csv
    # each comment, as path:line:text: Elixir's by its own reader, then the Cypher files' lines that may hold one
    git ls-files service recs_db | /usr/bin/grep -E '\.exs?$' | in_ns xargs elixir -e 'for f <- System.argv() do {_, cs} = Code.string_to_quoted_with_comments!(File.read!(f)); for c <- cs, do: IO.puts("#{f}:#{c.line}:#{c.text}") end' >$S/comments
    git ls-files service recs_db | /usr/bin/grep -E '\.cypher$' | xargs /usr/bin/grep -HnE '(^|[^:"])//|/\*|^ *\*' >>$S/comments
    /usr/bin/grep -Hn '' README.md >$S/readme
    # cited: turns path:line:text into one line for each citation: its place, its record, its sections, its title
    cat >$S/cited.py <<'EOF'
    import re, sys
    for l in sys.stdin:
        path, n, text = l.rstrip("\n").split(":", 2)
        for m in re.finditer(r"\b((?:UC|BR|UI|SG|IO|DD|PERF|UL|BC|ADR|UW|F)-\d+)\b(?: (§[^:`]+))?(?:: ([^`]+))?", text):
            print(f"{path}:{n}", m[1], m[2] or "", (m[3] or "").strip(), sep="\t")
    EOF
    # look: for each citation whose record does not stand, lacks the section or has another title, says so
    cat >$S/look.py <<'EOF'
    import json, re, sys
    held = {}
    for f in sys.argv[1:]:
        d = json.load(open(f)); held[f.rsplit("/", 1)[1][:-5]] = d
    n = 0
    for l in sys.stdin:
        n += 1
        place, id, sections, title = l.rstrip("\n").split("\t")
        d = held[id]
        if "record" not in d: print(place, id, "is not held"); continue
        keys = {s["key"] for s in d["sections"]} | set(re.findall(r"(?m)^(?:(?=\d+\. )|- (?=[^:\n]+: ))(\d+(?=\. )|[^:\n]+)", d["record"]["text"]))
        lacks = [k for k in re.split(r", (?=§)", sections) if k and k.strip().lstrip("§") not in keys]
        if d["status"] != "Accepted": print(place, id, d["status"], d["record"]["title"])
        if lacks: print(place, id, "has no", ", ".join(lacks))
        if title and title != d["record"]["title"]: print(place, id, "is titled", d["record"]["title"], "| cited as", title)
    print(n, "citations looked at")
    EOF
    look() { mkdir -p $S/held; cut -f2 "$1" | sort -u | while read -r i; do [ -s $S/held/$i.json ] || db --json show $i >$S/held/$i.json </dev/null; done; /usr/bin/python3 $S/look.py $S/held/*.json <"$1"; }

At the end: `cd /`; `kill $(cat $S/service.pid)`, and once it is gone `kill $(cat $S/ns.pid)`; `pgrep -af "$S"` shows nothing; `git -C $R worktree remove --force $W`; `rm -rf $S`.

1. Run `/usr/bin/python3 $S/cited.py <$S/readme >$S/r; cat $S/r; look $S/r`, and read each line of README.md that cites a record beside the record: `look` says nothing but how many it looked at, which is not 0, and the record, or the section named, says what the line says, as `UC-236: Send a proposal` does in place of UC-101, and the standing successors of UC-88, UC-93 and UC-102 do in place of those. A title `look` shows only for words that follow it in the same sentence is no fault. Fails where README.md still leads to a record that was replaced, or where the identifier alone was changed and the step it names now says something else.
2. Run `awk -F, 'NR>1 {print "'$M':" NR "\t" $1 "\t" ($2 == "" ? "" : "§" $2) "\t"}' $M >$S/m; look $S/m`, then `awk -F, 'NR>1 {c="wc -l <" $3; n=-1; c | getline n; close(c); if ($4<1 || $5<$4 || $5>n) print NR": "$0}' $M`, and read the lines of each row that `git diff $BASE $END -- $M` shows added, beside its section: `look` says nothing but how many it looked at, `awk` shows nothing, and the lines do what the section says, a row with no section standing for the record as a whole, its sections included, as `IO-170: A reification map` gives. Fails where a row names a record that was replaced, a section its successor does not have, or lines that a change to the file moved.
3. Run `/usr/bin/python3 $S/cited.py <$S/comments >$S/c; look $S/c`, and read each place it shows: each record that does not stand is UC-232, UI-137, UI-122 or IO-184, and the code or the test there is about one of three things alone, where the service is found, a start that is stopped, or the line ends of the file that names the records store's folder, which later user stories of the epic change; nothing lacks its section, as `ADR-182 §Decision, §Consequences: A comment in code or a test is a citation and nothing else` gives. At the merged revision it shows no record that does not stand. Fails where a citation of UC-225, UI-139 or UI-141 is left, or one of the four is left at anything else, such as the copy replacing the records store.
4. Run `git diff $BASE $END -- service recs_db`, and read each citation it adds beside the code or the test under it, opening each record: the section says what the code does there or what the test asserts, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` gives. Among them: the refusal of a relative `RECS_STORE` cites `UI-143 §2: The reply the service gives when a start fails`; the reply where the service cannot be reached, `UI-144 §1: The reply recs-db gives when the service cannot be reached or fails`; a step of sending a proposal, `UC-236: Send a proposal` by that step; and a step of starting the service, `UC-239: Start the records service` by that step. Fails where the identifier was replaced throughout with no record opened, so that a citation leads to a section that says something else.
5. Find where the code in `service/` replaces the records store's folder with the copy, and the tests of it, `/usr/bin/grep -E 'BR-257|UC-239 §3b' $S/comments`: the code cites `BR-257: The records store's folder is the service's own, and is replaced whole`, and a check of a test cites each of its §1, §3 and §4, §2 being the refusal that §1 shows does not come; then run each of those test files, its path taken from `$W/service`, with `(cd $W/service && in_ns mix test <the files>)`: every test passes, as `BR-257 §1, §2, §3, §4: The records store's folder is the service's own, and is replaced whole` and `UC-239 §3b1: Start the records service` give. Fails where the folder is replaced whole and nothing leads the record keeper from that code to the rule, or where a test asserts less than the example it cites, such as that the service starts, with no word of `notes.txt`.
6. See that nothing the system does changes from `BASE` to `END`. Run `for v in was:$BASE now:$END; do git archive ${v#*:} service recs_db | tar -x -C $S/${v%%:*}; done; git diff --name-only $BASE $END -- service recs_db | /usr/bin/grep -vE '(^|/)test/' >$S/changed`, then `/usr/bin/grep -E '\.exs?$' $S/changed | in_ns xargs -r elixir -e '[s | fs] = System.argv(); code = fn p -> if File.exists?(p), do: p |> File.read!() |> Code.string_to_quoted!() |> Macro.prewalk(fn n -> Macro.update_meta(n, fn _ -> [] end) end) end; for f <- fs, code.("#{s}/was/#{f}") != code.("#{s}/now/#{f}"), do: IO.puts(f)' $S`, and read `git diff $BASE $END -- $(/usr/bin/grep -vE '\.exs?$' $S/changed)` where that list is not empty: no file is shown, its comments and line numbers apart, but one whose only other change is a citation in a string that documents the code, and the other files change in their comments alone, as `ADR-182 §Decision: A comment in code or a test is a citation and nothing else` has a comment do nothing but cite. Fails where a user story about citations also changes a reply, a default or a step of the start.
