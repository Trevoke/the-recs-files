The checks run in one bash shell, in the order given, on a records store of their own, as `BR-247: Reification checks run on a records store of their own` says. `C` is the scratch checkout of the revision under check, set by whoever runs them; it holds no `records/store`, so the service starts on an empty records store. No port or records store below is that of the running service.

```bash
C=${C:?the scratch checkout, never the main one}
R=/home/stag/src/workbench/recs-files-relatedb/.relate/bin/relate
W=$(mktemp -d); P=4813; B=17813
rm -rf "$C/records/store"
(cd "$C/service" && mix deps.get && mix compile) && (cd "$C/recs_db" && mix escript.build)
start() { # start FOLDER: the service on the records store in FOLDER
  STORE=$1
  (cd "$C/service" && RECS_RELATE_BIN=$R RECS_STORE=$STORE RECS_PORT=$P RECS_RELATE_ADDRESS=bolt://127.0.0.1:$B exec mix run --no-halt) </dev/null >>"$W/service.log" 2>&1 &
  S=$!
  until curl -s "127.0.0.1:$P/projections/ADR" >/dev/null; do kill -0 $S || { tail "$W/service.log"; return 1; }; sleep 1; done
}
stop() { # the service, and its hold on the records store
  kill $S; wait $S 2>/dev/null
  until "$R" query --database "$STORE" 'RETURN 1 AS ok' >/dev/null 2>&1; do sleep 1; done
}
db() { (cd "$C/recs_db" && ./recs-db --service "http://127.0.0.1:$P" "$@"); }
version() { grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:]{8}(\.[0-9]+)?Z' | head -1; } # the first version read
holds() { # holds VERSION: each node of the graph with a property that holds it
  short=$(printf %s "$1" | sed -E 's/\.?0+Z$/Z/')
  db read "MATCH (n) UNWIND keys(n) AS k WITH n, k WHERE toString(n[k]) CONTAINS '$short' OR toString(n[k]) CONTAINS '$1' RETURN labels(n) AS labels, k AS property, properties(n) AS node"
}
gap() { # gap A B: the nanoseconds from version A to version B
  python3 -c '
import sys, datetime
def ns(v):
    d, f = (v[:-1].split(".") + ["0"])[:2]
    t = datetime.datetime.fromisoformat(d + "+00:00")
    return int(t.timestamp()) * 10**9 + int(f.ljust(9, "0"))
print(ns(sys.argv[2]) - ns(sys.argv[1]))' "$1" "$2"
}
clocknode() { db read "MATCH (n) WHERE NOT (n)--() RETURN labels(n) AS labels, properties(n) AS node"; } # the nodes no edge joins, the clock node among them
setclock() { # setclock VERSION: with the service stopped, set the last version, by the label L and the property K that check 1 finds
  "$R" query --database "$STORE" "MATCH (n:$L) SET n.$K = datetime('$1') RETURN n.$K AS last"
}
now() { date -u +%Y-%m-%dT%H:%M:%S.%NZ; }
usecase() { # usecase FILE TITLE: a proposal file of one use case
  cat >"$1" <<EOF
#+TITLE: $2
#+SOURCE_RECORD: ?one

* ?one $2
:PROPERTIES:
:KIND: UC
:END:
** Primary actor
Borrower

** Scope
The library

** Level
User goal

** Main success scenario
1. The library serves the borrower.
EOF
}
```

1. `start "$W/store"`, `usecase "$W/a.org" "Renew a loan"`, `x=$(now)`, `a=$(db propose "$W/a.org" | version)`, `y=$(now)`, then `clocknode` and `holds "$a"`: one node, and no more, is no record, status change or proposal and holds the last version, `$a`; it is the clock node, as `ADR-205 §Decision: Take each record change's version from Relate's clock` says. Set `L` to its label and `K` to the property that holds `$a`.
2. `gap "$x" "$a"` and `gap "$a" "$y"` are both over 0: where the reading has passed the last version, the version is the clock's reading, taken while the change was made, as `ADR-205 §Decision: Take each record change's version from Relate's clock` says.
3. `printf "%s\n" "$a" | grep -cE '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}\.[0-9]{9}Z$'` says 1: the version is a UTC time to the nanosecond, a date and a time of day, as `ADR-205 §Consequences: Take each record change's version from Relate's clock` says.
4. Make one change of each other kind, and run `clocknode` after each: revise TRF-1 with a file of `#+REVISES: TRF-1`, a blank line and `a.org`'s record headed `* UC-1 Renew a loan` with the step `1. The library renews the loan.`; `db accept TRF-1`; `usecase "$W/b.org" "Return a book"` and `db propose "$W/b.org"`; `db abandon TRF-2`. Each time the clock node holds the version of the change just made, which the reply to the revision and the proposal and `db show UC-1` and `db show UC-2` give for the four: every change sets the clock node to its version, as `ADR-205 §Decision: Take each record change's version from Relate's clock` says.
5. `usecase "$W/c.org" "Find a loan"`, `db propose "$W/c.org" --dry-run`, then `clocknode`: the last version is as it was, as only a record change sets the clock node, as `ADR-205 §Decision: Take each record change's version from Relate's clock` says.
6. `stop`, `t=$(date -u -d "+1 hour" +%Y-%m-%dT%H:%M:%S.%NZ)`, `setclock "$t"`, `start "$STORE"`, then propose `c.org` and three more use cases, each once the one before is answered, keeping their versions as `v1` to `v4`: `gap "$t" "$v1"`, `gap "$v1" "$v2"`, `gap "$v2" "$v3"` and `gap "$v3" "$v4"` are each from 1 to 1000000000: with the wall clock an hour behind the last version, each change takes the last version plus a step from one nanosecond to one second, as `ADR-205 §Decision: Take each record change's version from Relate's clock` says.
7. `clocknode` after check 6: the clock node holds `$v4`: a change that steps on from the last version sets the clock node to it too, as `ADR-205 §Decision: Take each record change's version from Relate's clock` says.
8. The four steps of check 6 are not all equal, and not each is 1: the step is drawn at random, as `ADR-205 §Decision: Take each record change's version from Relate's clock` says.
9. `stop`, then for each `i` in 1 to 5: `"$R" clone "$W/store" "$W/copy$i"`, `start "$W/copy$i"`, `usecase "$W/d$i.org" "Reserve a book"`, `w=$(db propose "$W/d$i.org" | version)`, `gap "$v4" "$w"`, `stop`: each copy carries the clock node, so each of the five versions goes on from `$v4`, by 1 to 1000000000 nanoseconds, and not from the wall clock, an hour behind, as `ADR-205 §Consequences: Take each record change's version from Relate's clock` says.
10. The five versions of check 9, each the first change of a copy stepping on from one same version, are all different (two copies give one version by a chance of about one in a thousand million), as `ADR-205 §Consequences: Take each record change's version from Relate's clock` says.
11. `start "$W/store"`, write ten files with `for i in $(seq 10); do usecase "$W/e$i.org" "Lend book $i"; done`, then send them at once with `for i in $(seq 10); do db propose "$W/e$i.org" >"$W/e$i.out" 2>&1 & p[$i]=$!; done; wait "${p[@]}"`, and `for i in $(seq 10); do version <"$W/e$i.out"; done | sort >"$W/at-once"`: `$W/at-once` holds ten versions, and `uniq -d "$W/at-once"` says nothing: changes written at once conflict on the clock node, and each gets a version no other has, as `ADR-205 §Consequences: Take each record change's version from Relate's clock` says.
12. In `$W/at-once`, the first version is from 1 to 1000000000 nanoseconds after `$v4`, and each other as far after the one before it, by `gap`; and `clocknode` holds the last of them: each change stepped on from the version of the change committed before it, so version order follows commit order, as `ADR-205 §Consequences: Take each record change's version from Relate's clock` says.
13. `stop`, `t=$(date -u -d "+40 seconds" +%Y-%m-%dT%H:%M:%S.%NZ)`, `"$R" clone "$W/copy1" "$W/soon"`, `STORE=$W/soon`, `setclock "$t"`, `start "$W/soon"`, wait until `now` is past `$t`, then `x=$(now)`, `usecase "$W/f.org" "Pay a fine"`, `u=$(db propose "$W/f.org" | version)`, `y=$(now)`: `$u` is later than `$t` and lies between `$x` and `$y`: once the reading has passed the last version, a change takes the clock's reading again, as `ADR-205 §Decision: Take each record change's version from Relate's clock` says.
14. `grep -rn "datetime.statement()" "$C/service/lib"` and `grep -rnE "utc_now|system_time|os_time" "$C/service/lib"`: the version of a record change is taken from `datetime.statement()`, in a statement of the transaction that writes the change, through the clock node, and from no clock of the service's own, as `ADR-205 §Decision: Take each record change's version from Relate's clock` says.
15. Stop the service with `stop`, then `rm -rf "$W"`: `curl -s 127.0.0.1:4813/projections/ADR` answers nothing, and nothing the checks made is left but the scratch checkout, whose removal is its maker's, as `BR-247: Reification checks run on a records store of their own` gives the checks a records store of their own.
