# Notes: the form of a ubiquitous language record

One proposal, `proposal.org`, source record `?io-ul`: one new I/O record
(`?io-ul The text of a ubiquitous language record`), one successor
(`?uc-141`, of `UC-141: Draft a record in its category's form`), and 4 moved
edges of 3 records. Nothing is retired. No term is new.

Rebased after TRF-151 (the I/O form) was accepted: `?uc-140` supersedes
`UC-140` (the successor of UC-133), `?io-ul` cites `IO-101: A record in a
file` (the successor of IO-91) and was read against `IO-100: The text of an
I/O record`. Rebased again after TRF-152 (the bounded context form,
`IO-102: The title and text of a bounded context`) was accepted: `?uc-141`
supersedes `UC-141` (the successor of UC-140).

Rebase changes, 2026-12-10:
- `?io-ul` CITES `IO-86; IO-91; IO-98` → `IO-86; IO-98; IO-101`; its writer
  line "which [[IO-91]] gives" → "which [[IO-101]] gives".
- `?io-ul` against `IO-100`: decision sentence on one line, then the
  "Format: ABNF (RFC 5234), for …" line, the grammar indented four spaces in
  a paragraph of its own, prose, "The writer:" list, then the examples last,
  each "Example…:", a blank line, a block, a blank line and one reading
  paragraph, the refused one "Example, refused:". It has no entries, so no
  list-word and no sections. Nothing IO-100 refuses was found; no other line
  changed.
- `?uc-133` → `?uc-140`, SUPERSEDES `UC-140`, regenerated from
  `./recs-db --json show UC-140`: §1 and its CITES edge `IO-100 from 1`, and
  var 2' ("an I/O record"), now as UC-140 has them; `?io-ul` added to §1.
- Moves from `cited-by UC-140`.

Rebase changes, after TRF-152:
- `?uc-140` → `?uc-141`, SUPERSEDES `UC-141`, from
  `./recs-db --json show UC-141`: §1 names `[[IO-102]]` with its CITES edge
  `IO-102 from 1`, and var 2' names "a bounded context", as UC-141 has them;
  `?io-ul` stays added to §1. Nothing else differs between UC-140 and
  UC-141 (diffed).
- Moves from `cited-by UC-141`.

Opened with `./recs-db show` before use: IO-94, IO-95, IO-99, IO-90 (the four
standing form records), IO-85 (the decision sentence and "Format:"), IO-86,
IO-91, IO-92, IO-98, UC-133 (after TRF-151: IO-100, IO-101, UC-140; after TRF-152: UC-141), BR-66, BR-62, BR-75, BR-86, BR-90, ADR-115,
DD-38, DD-44, UL-6, UL-15, UL-49, UL-50, UL-63, UL-65, UL-74, UL-76, UL-91,
UL-93, UL-99, UL-102, UL-104, UL-105, UL-106. `./recs-db cited-by UC-133`, `UC-140` and `UC-141`,
`lineage UC-133`, `check citations` (every standing record cites only
standing records), `proposals` (none open).

Sources: `rework-material/analysis/form-records-plan.md` §0 and §3;
`rework-material/form-research/ul.md`; the knowledge base entry
`docs/knowledge-base/published-glossary-entries-name-the-kind-a-term-is-and-what-sets-it-apart-and-keep-usage-and-behaviour-out.org`;
rework.org, "Form questions, rulings 2026-12-09" (Terms (17) to (20), the
status-terms rulings, (16), (8), (9)) and "Ruled (record keeper,
2026-12-10, agreeing with the foreman's recommendations)" (1) to (4);
`rework-material/drafts/term-definitions/`.

## Where each line of the form comes from

| Line of `?io-ul` | Settled by |
|---|---|
| Opens with the decision sentence, then "Format:" and the notation | 2026-12-10 (4); plan 0.5; `IO-85` |
| An I/O record, holding the form and nothing else; no why | plan 0.1, 0.2; ruling (7); 2026-12-10 (2) |
| No attachment | 2026-12-10 (1) |
| Cites only I/O records and uses only terms | `BR-66`; plan 0.4 (`BR-62`, `BR-75`, `BR-82`, `BR-86`, `BR-89`, `BR-90` neither cited nor restated) |
| Grammar: one sentence, and at most one more | ruling (20) |
| No fields and no sections (so no refused-words field, no example field) | `IO-101` ("a record of any other category has no fields and no sections"); ruling (19) |
| Titled with the term, as its bounded context spells it | titles ruling, option (b) (plan 3.1, 3.4) |
| The bounded context named nowhere in the text; the BELONGS_TO edge holds it | rework.org 2026-12-02; `IO-101` |
| What the thing is in general, then what sets it apart | **open**: plan 3.3 q3; followed by every TRF-142 successor; written in as the plan recommends (question 2 below) |
| Reads in place of the term; a participle phrase for an adjective | ruling (17); "Status terms (option (a))"; TRF-138 |
| No definition by a list | ruling (18); TRF-142 |
| Nothing on where or how it is written or shown; no behaviour | ruling (16); rework.org 2026-12-08 ("without behaviour"); TRF-129 |
| One refused example | ruling (8); plan 0.7 |
| Examples name only EX records | plan 0.6 |

Left out on purpose: which word forms a citation may take (question 1);
whether a term may use a term of another bounded context (question 3); a
second-sentence example (the bound is open, question 4).

The words "genus" and "difference" are no term and were not agreed, and
"kind" is the word refused for category; the writer line says "what it is in
general, then what sets it apart from the other things of that sort" in
plain words instead.

## The successor of `UC-141`

Only §1 changes: it names `?io-ul` beside the six standing forms, and takes
the CITES edge `?io-ul from 1`. `var 2'` already names "a ubiquitous
language record", so it is unchanged. Checked by script against
`./recs-db --json show UC-141`: old 42 edges, new 43, dropped none, added
`CITES ?io-ul from 1`.

Before:
> 1. The system gives the agent the template and the examples for the record's category, whose form IO-99, IO-94, IO-95, IO-90, IO-100 or IO-102 gives.

After:
> 1. The system gives the agent the template and the examples for the record's category, whose form IO-99, IO-94, IO-95, IO-90, IO-100, IO-102 or ?io-ul gives.

## Moves

From `./recs-db --json cited-by UC-141`, every edge of a standing record:
`UC-119 §4`, `UC-134 §2`, `UC-137 §3, §3a1`, all CALLS. Completeness, by
the script below: needed 4, held 4, missing 0, extra 0.

```python
# run from recs_db/: python3 -I moves.py ../rework-material/drafts/form-ul/proposal.org
import json, subprocess, sys, re
SUP = {"UC-141": "?uc-141"}
def run(*a):
    return subprocess.run(["./recs-db", "--json", *a], capture_output=True, text=True, check=True).stdout
needed = set()
for t in SUP:
    for e in json.loads(run("cited-by", t)):
        if e["status"] != "Accepted" or e["from"] in SUP: continue
        needed.add((e["from"], e["rel"], t, e["section"], tuple(e["sections"])))
held = set(); cur = None
for line in open(sys.argv[1]):
    m = re.match(r"\* Move (\S+) ", line)
    if m: cur = m.group(1); continue
    if line.startswith("* "): cur = None; continue
    m = re.match(r":(USES|CITES|CALLS|IMPORTS|BELONGS_TO): (.*)", line)
    if cur and m:
        for mv in m.group(2).split("; "):
            mm = re.match(r"(\S+)((?: §[^ ;]+,?)*)(?: from (.+?))? to (\S+)$", mv)
            secs = tuple(s.strip(", ") for s in mm.group(2).split() if s.strip(", "))
            held.add((cur, m.group(1), mm.group(1), mm.group(3), secs))
print(f"needed {len(needed)} held {len(held)} missing {len(needed-held)} extra {len(held-needed)}")
```

`./recs-db check form ../rework-material/drafts/form-ul/proposal.org`:

```
The change would be applied; nothing was written.
```

## The examples, read in place of their terms

- Reservation, "a borrower's claim on the next copy of a book to come back":
  "Ola places a reservation" → "Ola places a borrower's claim on the next
  copy of a book to come back" ✓
- Overdue, "still out after the last day of its loan": "an overdue book" →
  "a book still out after the last day of its loan" ✓. "out", not "lent":
  a participle citing a verb term would be the word-forms question.
- The refused Overdue: "an overdue book" → "a book a loan that is late,
  lost or damaged" ✗; a list; how it is shown; what is done with it.

## Questions for the record keeper

1. **Which word forms a term covers** (the one most likely to change the
   form). rework.org, Terms, open: "a verb that cites a status term does
   not pass the substitution test. The sources match a definition to its
   term's part of speech and give a word with two senses two labelled
   definitions". `IO-98` already lets a uses edge's description be "in
   whatever form the sentence needs". Not in the form. The plan's
   recommendation (3.3 q1): the form says a citation's words may be an
   inflected form only where the definition reads in their place; the
   record keeper decides separately between a labelled second sense and a
   verb term of its own.
2. **What it is in general first, then what sets it apart**: open (plan
   3.3 q3), never ruled, though every TRF-142 successor follows it. Written
   into "The writer:" as the plan recommends; strike the line if not agreed.
3. **May a term use a term of another bounded context?** Open from TRF-131
   (`UL-91: Quote` (Record management) uses `UL-75: Retirement` (Proposal
   context)). Left out of the form. Plan recommendation: allowed, cited
   with its context.
4. **The bound on a second sentence.** Ruling (20) allows one "in general";
   gap answer UL 5's bound ("a fact every instance carries, unless another
   record holds that fact") is open. The grammar allows one; the form says
   nothing of what it holds, and no example shows one.
5. **No example of an instance** (plan 3.3 q4): the form has no field for
   one, as the plan recommends; not ruled.
6. **The title line.** The four standing form records say nothing of their
   records' titles, which `BR-90` governs; the term's title being the word
   is in no record. Kept as the first line of "The writer:"; or leave it
   out and let a record hold it.
7. **The form record's own title**, "The text of a ubiquitous language
   record" (candidate), after the plan's candidate for the I/O form ("The
   text of an I/O record") and `DD-44`'s words for the category. The words
   after "Format:" ("ABNF (RFC 5234), for …") are as `IO-100` gives them.
8. **"Refused" with no reader.** recs-db does not read a term's form
   (`IO-101`: no fields, no sections), so the refused example names no
   reader, unlike `IO-86`'s; no `BR-106` or `IO-101` successor is needed.
   `IO-100`'s writer asks for a refused example "wherever a business rule
   refuses a text out of the form"; no business rule refuses a term's text,
   and the example is there by ruling (8).
   Whether recs-db should check any of it (research Q5) is not drafted.

## Other faults found (not fixed)

- The four standing form records (IO-90, IO-94, IO-95, IO-99) open with no
  decision sentence and no "Format:", and carry no refused example (logged).
- `UL-15: Term` uses "ubiquitous language" and "bounded context", which no
  term defines; `?io-ul` also says both, uncited, as `UC-141` and `IO-101`
  do.
- The standing terms the plan lists in 3.5 (`UL-51`, `UL-106`, `UL-66` and
  `UL-101`, `UL-74`, `UL-15`, `UL-105`) depart from this form; their
  successors come after it.
