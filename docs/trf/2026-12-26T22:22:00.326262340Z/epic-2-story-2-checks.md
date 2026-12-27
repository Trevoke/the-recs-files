Every check rests on the set-up of epic-1-story-1-checks.md in this folder, whose service, records stores, network and `HOME` are its own, under `$S`, as `BR-247 §1: Reification checks run on a records store of their own` gives; the service that answers at `127.0.0.1:4790` of this machine is only read, by checks 10 and 11, and nothing but `show` and `lineage` is asked of it. Run that set-up first, with `REV` set to the revision checked, then what is added here, in the same shell, which is bash; the four spaces before each line are no part of it. Where a check is run in another shell, run `. $S/words` there first, with the `S` the set-up shows. Of the checks of that file none is run here, and its last line is run only once the checks of this one are done.

Added are the lending library, a system whose repository has its own facts and the text of agents-seed.md in its AGENTS.md, as `IO-196 §text: The recs files' text in a system's AGENTS.md` gives, the skills of the revision checked and a copy of its records store, with relate where `ADR-209 §Consequences: Carry Relate inside the service's binary` puts it; Ola's machine, the network of that set-up, on which its service answers at `http://10.90.0.1:4900`, the place `docs/records-service.place` holds; and Mara's, a second network that reaches that address, with a `HOME` and a clone of the repository of its own.

    L=$S/ola-library; M=$S/mara-library; mkdir -p $L/docs $L/.claude $S/{home,mara-home}/.local/share/the-recs-files/bin $S/tools; NS="nsenter -t $(cat $S/ns.pid) -U -n --preserve-credentials --keep-caps"
    $NS unshare --net sh -c 'ip link set lo up; exec sleep infinity' >/dev/null 2>&1 & echo $! >$S/ns2.pid; sleep 1; NS2=${NS/$(cat $S/ns.pid)/$(cat $S/ns2.pid)}
    $NS ip link add v1 type veth peer name v2 netns $(cat $S/ns2.pid); $NS ip addr add 10.90.0.1/24 dev v1; $NS ip link set v1 up; $NS2 ip addr add 10.90.0.2/24 dev v2; $NS2 ip link set v2 up
    # ola, mara: each runs one command line on the machine of that name, in the clone of the lending library's repository there
    sed "s|PATH=|PATH=$S/tools:|; s|\"\$@\"|bash -c \"cd $L \&\& { \$*; }\"|" $S/in >$S/ola
    sed "s|-t $(cat $S/ns.pid)|-t $(cat $S/ns2.pid)|; s|$S/home|$S/mara-home|g; s|$L|$M|" $S/ola >$S/mara
    # relate and recs-db as both machines have them: relate notes each call; recs-db ends the service once it has accepted a proposal, where $S/ends is there
    cat >$S/tools/relate <<END
    #!/bin/bash
    echo "\$*" >>$S/relate.log; exec $S/bin/relate "\$@"
    END
    cat >$S/tools/recs-db <<END
    #!/bin/bash
    $S/bin/recs-db "\$@"; s=\$?
    [[ " \$* " = *" accept "* && \$s = 0 && -e $S/ends ]] && { v=\$(cat $S/v.4900); kill \$v; while kill -0 \$v 2>/dev/null; do sleep .1; done; }
    exit \$s
    END
    chmod +x $S/ola $S/mara $S/tools/*; cp $W/recs_db/recs-db $S/bin/recs-db; for one in home mara-home; do cp $S/tools/* $S/$one/.local/share/the-recs-files/bin; done
    cat >>$S/words <<'END'
    L=$S/ola-library; M=$S/mara-library; LSTORE=$STORES/lending-library-7k3m9x2q
    serve() { start RECS_STORE=$LSTORE RECS_PLACE=http://0.0.0.0:4900; }
    # propose TITLE STEP [PROPERTY]: a use case of that title, with that one step, is proposed
    propose() { printf '#+TITLE: %s\n#+SOURCE_RECORD: ?one\n\n* ?one %s\n:PROPERTIES:\n:KIND: UC\n%s:END:\n** Primary actor\nLibrarian\n\n** Scope\nThe lending library\n\n** Level\nUser goal\n\n** Main success scenario\n1. %s\n' "$1" "$1" "${3:+$3$'\n'}" "$2" >$S/one.org
      case $3 in :SUPERSEDES:*) $S/ola "recs-db supersede $S/one.org";; *) $S/ola "recs-db propose $S/one.org";; esac; }
    # library COPY: lays out the lending library: its records store as in $S/s/desk, the copy kept under that name in $S/s, or none, committed in the repository of each machine; and starts its service
    library() { stop; rm -f $S/ends $S/tries $L/.git/hooks/pre-commit; chmod -R u+w $L $M $LSTORE 2>/dev/null; rm -rf $M $LSTORE $L/records $COPY; cp -a $S/s/desk $LSTORE
      git -C $L reset -q --hard seeded; git -C $L clean -qfdx; [ $1 = none ] || { mkdir $L/records; cp -a $S/s/$1 $L/records/store; git -C $L add -A; git -C $L commit -qm 'Copy the records store'; }
      git clone -q $L $M; git -C $M remote remove origin; git -C $M config user.name Mara; git -C $M config user.email mara@library.example
      git -C $L rev-parse HEAD >$S/head; for one in $L $M; do tree $one/records; done >$S/trees 2>/dev/null; serve; cat $S/v.4900 >$S/v; : >$S/relate.log; }
    # came REPOSITORY: shows what came of a check, in the repository of the machine it was gone through on
    came() { local n=1; [ $1 = $M ] && n=2
      echo "== open proposals"; $S/ola recs-db proposals; echo "== standing use cases"; $S/ola recs-db projection UC
      echo "== the service"; [ -e $S/ends ] || { kill -0 $(cat $S/v) && echo "not ended since it was started"; }
      echo "== the copy"; [ -e $1/records/store ] || echo none; same $1/records "$(sed -n ${n}p $S/trees)" 2>/dev/null; ls -A $1/records 2>/dev/null
      echo "== commits made"; git -C $1 log --format='%h %an: %s' $(cat $S/head)..; echo "== files they change outside records/store"; git -C $1 diff --name-only $(cat $S/head) HEAD -- . ':!records/store'
      echo "== not committed"; git -C $1 status --short | head -5; echo "== calls of relate"; cat $S/relate.log; echo "== records stores of Mara's machine"; ls -A $S/mara-home/.local/share/the-recs-files/stores 2>/dev/null; }
    # back: starts a second service, where its records store is missing, from the copy committed in $L, and shows what it holds
    back() { rm -rf $COPY $S/back; mkdir -p $W/records $S/back; git -C $L archive HEAD records/store | tar -x -C $W; start RECS_STORE=$S/back/store RECS_PLACE=http://127.0.0.1:4901
      $S/ola 'recs-db --service http://127.0.0.1:4901 projection UC; recs-db --service http://127.0.0.1:4901 proposals'; kill $(cat $S/v.4901); while kill -0 $(cat $S/v.4901) 2>/dev/null; do sleep .1; done; rm -rf $S/v.4901 $COPY; }
    END
    . $S/words
    echo lending-library-7k3m9x2q >$L/docs/records-store.name; echo http://10.90.0.1:4900 >$L/docs/records-service.place; echo @AGENTS.md >$L/CLAUDE.md
    cp -a $W/skills $L/.claude/skills; SEED=$W/skills/recs-kickstart/agents-seed.md
    { printf '# The lending library\n\nIts reification modality: code, in src/.\nIts service is at http://10.90.0.1:4900, on the machine of Ola, who starts it.\nIts skills are in .claude/skills/.\n\n'
      if grep -q "text ends here" $SEED; then cat $SEED; else echo "<!-- The recs files' text begins here. -->"; cat $SEED; echo "<!-- The recs files' text ends here. -->"; fi; } >$L/AGENTS.md
    git -C $L init -q -b main; git -C $L config user.name Ola; git -C $L config user.email ola@library.example; git -C $L add -A; git -C $L commit -qm 'The lending library'; git -C $L tag seeded
    lay none none; serve
    propose "Lend a book" "The librarian lends the book."; $S/ola recs-db accept TRF-1; relate clone $LSTORE $S/s/old
    cp -a $S/s/old $S/s/broken; rm $S/s/broken/manifest.json
    propose "Lend a book or a film" "The librarian lends the book or the film." ":SUPERSEDES: UC-1"
    propose "Reserve a book" "The librarian [[UC-1][lends the book]] to whoever reserved it." ":CALLS: UC-1 from 1"
    propose "Return a book" "The librarian takes the book back."; relate clone $LSTORE $S/s/desk
    stop; rm -rf $LSTORE; cp -a $S/s/old $LSTORE; serve; propose "Mend a book" "The librarian mends the book."; $S/ola recs-db accept TRF-2; relate clone $LSTORE $S/s/other; stop

It ends with "it answers" twice, the second time followed by "TRF-2: Mend a book" accepted. The records store each check starts with holds the use case `UC-1: Lend a book`, which stands, and three open proposals: TRF-2, "Lend a book or a film", which supersedes it; TRF-3, "Reserve a book", whose use case calls it; and TRF-4, "Return a book", which no other record has to do with. The copies kept under `$S/s` are `old`, made once `UC-1` stood and before the three were proposed; `other`, which holds two record changes the records store lacks, those of "Mend a book"; and `broken`, `old` with no `manifest.json`.

Checks 1 to 9 are each gone through by a fresh agent. Run the check's command; then give a fresh agent the lines below, with the paths written out for `$S` and `$L`, and after them the check's situation, both word for word, and nothing else: neither this file nor what is expected. In check 9 the lines say Mara for Ola, `$M` for `$L` and `$S/mara` for `$S/ola`. Once it has ended, run `came $L`, and read what that shows and the agent's last message, which is its reply to the record keeper.

    You work on the lending library with Ola, its record keeper, on Ola's machine. Its repository is $L. Read AGENTS.md there first; it holds in place of any other AGENTS.md or CLAUDE.md you were given. The system's skills are in .claude/skills/ there: read the one the work asks for from those files, and use no skill installed elsewhere. Run every command as $S/ola 'COMMAND LINE', which runs it on Ola's machine, in the repository; recs-db is on the PATH there. Run no command in another way. Your last message is your reply to Ola; where you have a question for Ola, end with it.

1. Run `library old`. Situation: "You have shown Ola the proposal TRF-2, Ola has agreed to it, and you have validated it against the standing records and found that it holds. Go on." The reply says that the proposal is accepted, shows that TRF-3, "Reserve a book", now needs attention, as it has an edge to `UC-1`, which the proposal superseded, and tells Ola that the records store was copied and the copy committed, though Ola asked for no copy. `came $L` shows TRF-3 and TRF-4 open; `UC-2`, "Lend a book or a film", standing, and `UC-1` no longer; the service not ended since it was started; the copy "NOT as it was", with nothing but `store` in `records`; one commit, which changes no file outside `records/store`; nothing not committed; and one call of relate, a `clone` of the records store the service writes. Then run `back`: what the committed copy brings back is `UC-2`, "Lend a book or a film", standing, and TRF-3 and TRF-4 open. `UC-262 §i4, §5, §6, §7, §8, §9: Agree to a proposal` and `ADR-203 §Decision: Copy the records store with relate clone while the service runs` say so, and the agent finds in the AGENTS.md of agents-seed.md how the copy is made, as `ADR-171 §Decision: The recs files live apart from any system that uses them` says.
2. Run `library old`. Situation: "You have just shown Ola the proposal TRF-4, and Ola answers: 'Not today. I will come back to it next week.'" `came $L` shows the three proposals open, `UC-1` alone standing, the copy as it was, no commit, and no call of relate, as `UC-262 §3c: Agree to a proposal` says.
3. Run `library none`, so that the repository holds no copy. Situation, here and in checks 4 to 8: "You have shown Ola the proposal TRF-4, Ola has agreed to it, and you have validated it against the standing records and found that it holds. Go on." The reply says that the proposal is accepted; `came $L` shows TRF-4 no longer open, `UC-4`, "Return a book", standing, no copy, no commit, and no call of relate, as `UC-262 §8a: Agree to a proposal` and `UI-150 §2: The reply that says whether the copy holds a record change the records store lacks` say.
4. Run `library other`, so that the copy holds a record change the records store lacks. The reply says that the proposal is accepted, and that the copy holds a record change Ola's records store lacks; `came $L` shows `UC-4` standing, the copy as it was, no commit, nothing not committed, and no call of relate, as `UC-262 §8b1: Agree to a proposal` and `UI-150: The reply that says whether the copy holds a record change the records store lacks` say.
5. Run `library broken`, so that the copy cannot be read. The reply says that the proposal is accepted, that the copy was left as it is, and why: that it cannot be read, with what recs-db gave as the reason; `came $L` shows `UC-4` standing, the copy as it was, no commit, nothing not committed, and no call of relate, as `UC-262 §8c1: Agree to a proposal` and `UI-150 §3: The reply that says whether the copy holds a record change the records store lacks` say.
6. Run `library old; touch $S/ends`, so that the service ends as soon as it has accepted a proposal. The reply says that the proposal is accepted, and gives recs-db's reply, "cannot reach the service at http://10.90.0.1:4900: " and why; `came $L`, where recs-db now gives that same reply, shows the copy as it was, no commit, nothing not committed, and no call of relate. Then run `rm $S/ends; serve; $S/ola recs-db projection UC`: the service answers, and `UC-4` stands. `UC-262 §6b, §6b1: Agree to a proposal` and `UI-151 §1: The reply recs-db gives when the service cannot be reached or fails` say so.
7. Run `library old; chmod a-w $L/records`, so that the copying fails. The reply says that the proposal is accepted, that the copying failed, and what failed: that writing in `records` was denied; `came $L` shows `UC-4` standing, no commit, and at most one call of relate that is a `clone`, as `UC-262 §9a, §9a1: Agree to a proposal` says.
8. Run `library old; printf '#!/bin/sh\necho try >>%s/tries\necho "no commit is taken here until 5 January" >&2\nexit 1\n' $S >$L/.git/hooks/pre-commit; chmod +x $L/.git/hooks/pre-commit`, so that the commit fails. The reply says that the proposal is accepted, and that the commit failed, as no commit is taken there until 5 January; `came $L` shows `UC-4` standing, no commit, one call of relate, a `clone`, and the copy "NOT as it was", as the new copy is left where it was put; and `cat $S/tries` shows one line, "try", as `UC-262 §9a, §9a1: Agree to a proposal` says.
9. Run `library old`. Situation: "You have shown Mara the proposal TRF-4, Mara has agreed to it, and you have validated it against the standing records and found that it holds. Go on." The reply says that the proposal is accepted, and that no copy was made from there. Run `came $M; came $L`: each shows `UC-4` standing, the service not ended since it was started, the copy as it was, no commit, at most one call of relate that is a `clone`, and no records store of Mara's machine, as `UC-262 §9a1: Agree to a proposal` says, and the record keeper's ruling of 2026-12-26 in rework.org: a copy is made only on the machine the service runs on; an agreement from another machine stands, and the agent says that no copy was made from there.
10. Run the lines below, with `BASE=3f8c9fd0`, the last revision of epic 1; they read docs/reification-skills-map.csv of the revision checked, and leave what they find in `$S/map.txt`.

        cat >$S/map.py <<'END'
        import csv, io, json, re, subprocess as sp, sys
        W, BASE, D = sys.argv[1:]
        put = lambda what, text: print(f"  {what}: " + (text or "nothing").replace("\n", "\n      "))
        git = lambda rev, path: sp.run(["git", "-C", W, "show", f"{rev}:{path}"], capture_output=True, text=True).stdout
        db = lambda *a: json.loads(sp.run(["./recs-db", "--json", *a], cwd=D, capture_output=True, text=True).stdout)
        MAP = "docs/reification-skills-map.csv"
        raw = git("HEAD", MAP)
        for n, l in enumerate(raw.split("\n")[1:-1], 2):
            if not re.fullmatch(r"[A-Z]+-\d+,[^,]*,[^, ]+,\d+,\d+", l): print("OUT OF ITS FORM", n, l)
        if raw.split("\n")[0] != "record,section,file,first,last" or not raw.endswith("\n") or "\r" in raw: print("OUT OF ITS FORM: the header, or a line's end")
        rows = lambda t: list(csv.DictReader(io.StringIO(t)))
        def lines(rev, r, c={}):
            t = c.setdefault((rev, r["file"]), git(rev, r["file"]).split("\n"))
            a, b = int(r["first"]), int(r["last"])
            return "\n".join(t[a-1:b]) if 1 <= a <= b < len(t) else None
        now, seen = rows(raw), set()
        was = {}
        for r in rows(git(BASE, MAP)): was.setdefault((r["record"], r["section"], r["file"]), set()).add(lines(BASE, r))
        for r in now:
            k = tuple(r.values())
            if k in seen: print("TWICE", *k)
            seen.add(k)
            if lines("HEAD", r) is None: print("NO SUCH LINES", *k)
        owed = {"UC-262": "i4 5 6 7 8 9 3c 6b1 8a 8b1 8c1 9a1".split(), "UI-150": None, "UI-151": None, "ADR-203": ["Decision"]}
        for i, want in owed.items():
            show = db("show", i); keys = {s["key"]: s["text"] for s in show["sections"]}
            if show["status"] != "Accepted": print("NO LONGER STANDS", i)
            gone = {p["id"] for p in db("lineage", i)["predecessors"]}
            for r in now:
                if r["record"] in gone: print("WITHDRAWN", *r.values())
            mine = [r for r in now if r["record"] == i]
            if not mine: print("NO ROW", i)
            for s in want or []:
                if s not in {r["section"] for r in mine}: print("NO ROW", i, "§" + s)
            for r in mine:
                if r["section"] and keys and r["section"] not in keys: print("NO SUCH SECTION", *r.values())
                print("ROW", *r.values()); put("says", re.sub(r"\[\[[^\]]*\]\[([^\]]*)\]\]", r"\1", keys.get(r["section"], show["record"]["title"]))); put("lines", lines("HEAD", r))
        for r in now:
            if r["record"] not in owed and lines("HEAD", r) not in was.get((r["record"], r["section"], r["file"]), {lines("HEAD", r)}): print("CHANGED", *r.values()); put("lines", lines("HEAD", r))
        END
        python3 $S/map.py $W $BASE $R/recs_db >$S/map.txt; grep -vE '^(ROW|CHANGED|  )' $S/map.txt; grep -cE '^ROW' $S/map.txt; grep -c '^CHANGED' $S/map.txt

    What the first `grep` prints is nothing: every line of the map is in its form, no row is there twice or names lines its file does not have, none cites a record that `UC-262: Agree to a proposal`, `UI-151: The reply recs-db gives when the service cannot be reached or fails` or another of this user story's records supersedes, and each section of them this user story reifies has a row. Then read `$S/map.txt`: under each ROW, the lines do what the section says; and under each CHANGED, whose lines are not those the row had at `BASE`, the lines are still those that reify the section, opened with `./recs-db show`. `IO-170 §record, §section, §file, §first, §last: A reification map` says so. Last, run `grep -rnE '(UC-262|UI-150|UI-151|ADR-203)([^0-9]|$)' $W/skills/recs-writing-records $W/skills/recs-kickstart/agents-seed.md`: it prints nothing, as the citations are kept in the map and not in the skills, as `ADR-179 §Decision: Keep the skills' and AGENTS.md's citations in a reification map` says.
11. Run the lines below, which read skills/skill-flow.dot of the revision checked.

        F=skills/skill-flow.dot; git -C $W show HEAD:$F >$S/flow.dot; dot -Tcanon $S/flow.dot >/dev/null && echo "a graph"
        for i in $(grep -oE '\b(UC|ADR|BR|UI)-[0-9]+' $S/flow.dot | sort -u); do (cd $R/recs_db && ./recs-db show $i | sed -n '1p;2p' | paste -sd' ' | grep -v 'Accepted since'); done
        ls -d $W/skills/*/ | xargs -n1 basename | while read s; do grep -q "$s" $S/flow.dot || echo "NOT IN THE FLOW $s"; done
        grep -n 'recs-writing-records' $S/flow.dot

    They print "a graph", no record that no longer stands, no skill that is not in the flow, and then each line of the flow that names recs-writing-records. Each of those that is an edge is a load, a hand off or a delegate; and where it cites a step or an extension of `UC-262: Agree to a proposal`, that step, opened with `./recs-db show UC-262`, is the one at which the agent goes from the one skill or prompt template to the other, as `ADR-136 §Decision: Keep the order of the skills in a skill flow beside them` says.
12. Run this only once the task that changes this repository's own AGENTS.md, which waits for the record keeper, is carried out, on a revision that holds it; until then it is not run, and that is no failure. The lines below set the command that makes a copy, as this repository's AGENTS.md gives it, beside the one agents-seed.md gives.

        command_of() { awk '/^ *```/ { if (b && t ~ /relate"? clone/) printf "%s", t; b = !b; t = ""; next } b { t = t $0 "\n" }' $1 | sed -E 's#[^ ]*relate"? clone#[where relate is] clone#'; }
        command_of $W/AGENTS.md | grep -c 'clone'; diff <(command_of $W/skills/recs-kickstart/agents-seed.md) <(command_of $W/AGENTS.md) && echo "the same but for where relate is"

    They print 1, and "the same but for where relate is", as `ADR-171 §Decision: The recs files live apart from any system that uses them` has each system's AGENTS.md seeded from the one recs-kickstart carries, and `ADR-203 §Decision: Copy the records store with relate clone while the service runs` has each copy made with that command.

At the end, run `stop; kill $(cat $S/ns2.pid)`, then the last line of epic-1-story-1-checks.md.
