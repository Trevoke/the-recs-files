# Notes: Each term's definition says what the thing is, and the projection listing's order goes to a UI record

One proposal, `proposal.org`, source record `?ul-62`: eight term successors,
one new UI record, and 134 moves (502 edges). Nothing is retired, no title
changes, no term is new. The rulings are rework.org, "Form questions,
rulings 2026-12-09": Terms (17), (18), (20) and "Rulings on the questions
discussed" (16); background in `rework-material/gap-answers-best-guess.md`,
"## UL" 1 to 5, which the rulings override (on `UL-72: Record change`, (18)
drops the list that answer 3 let stand).

Opened with `./recs-db show` before use: UL-1, UL-61, UL-62, UL-64, UL-72,
UL-77, UL-78, UL-80, UL-15, UL-49, UL-52, UL-63, UL-65, UL-66, UL-71, UL-73,
UL-92, UL-93, UL-96, UL-97, UL-98, DD-38, DD-41, DD-44, SG-2, IO-90 (the
successor of IO-82), IO-91 (the successor of IO-84; `lineage IO-84` and
`lineage IO-82`), IO-98, BR-66, BR-76, BR-80, BR-89, BR-92, ADR-105, ADR-118,
ADR-134, UI-54, UI-55. `./recs-db cited-by` was run on each of the eight
terms. The knowledge base entry
`docs/knowledge-base/published-glossary-entries-name-the-kind-a-term-is-and-what-sets-it-apart-and-keep-usage-and-behaviour-out.org`
was read for the form of a definition (genus and difference; a second
sentence only for a fact the term always carries).

## Rulings on this draft (record keeper, 2026-12-09)

rework.org, "On the term-definitions draft": the projection reply's empty
sentences name the category in words ("No standing performance records."),
its example to match; `UL-72: Record change` is "A change to the records.",
without "written under one version" and its edge to UL-71. Every other
recommendation stands. The words for each category are those of DD-44's
docstrings ("A performance record, prefix PERF"). Moves unchanged: needed
502, held 502, missing 0, extra 0; check form passes. The text below is as
first drafted.

## The successors

Each keeps its title, its bounded context (`BC-2: Record management`) and
the uses edges its text still uses; the edges its text no longer uses are
dropped.

| Term | Old definition | New definition | Uses edges, old → new |
|---|---|---|---|
| `UL-1: Record` | A short statement of one truth about a system, with an identifier and a title that states its substance. Every record belongs to one category. | A short statement of one truth about a system, with an identifier and a title that states its substance. | none → none |
| `UL-61: Projection` | The listing of every standing or proposed record in one category, in identifier order, named after the category. | The listing of every standing or proposed record in one category, named after the category. | UL-1, UL-49, UL-52, UL-62, UL-92 → ?ul-1, UL-49, UL-52, UL-92 |
| `UL-62: Identifier` | The part of a record name that tells one record from every other: its category's prefix, then what is unique to it in that category. A record's file, heading, projection line and every citation of it carry it. | The part of a record name that tells one record from every other. | UL-1, UL-49, UL-66 → ?ul-1, UL-66 |
| `UL-64: Title` | The words that state what a record is about, which its heading carries after its identifier. | The words that state what a record is about. | UL-1, UL-62 → ?ul-1 |
| `UL-72: Record change` | Proposing, revising, accepting, abandoning, superseding or retiring a record, written under one version. | A change to the records, written under one version. | UL-1, UL-71, UL-92, UL-93, UL-96, UL-97, UL-98 → ?ul-1, UL-71 |
| `UL-77: Invariant` | A condition that every value of the type a data description defines meets, each one a section of that data description. | A condition that every value of the type a data description defines meets. | UL-63 → none |
| `UL-78: Edge` | What the records database holds from one thing to another: from a record to a record it supersedes, cites, uses, calls or imports; from a term to the bounded context it belongs to; or from a proposal to each record it proposes and each record it would retire. An edge may name sections of the record it names. | A relation from a record or a proposal to a record it names. An edge may name sections of the record it names. | UL-1, UL-15, UL-63, UL-73, UL-80, UL-92, UL-96, UL-97 → ?ul-1, UL-63, UL-73 |
| `UL-80: Citation` | A reference to a record by its record name, with any sections it means written after its identifier, or by its identifier and the words a sentence says for it; or to a heading of the knowledge base. | A reference to a record by its identifier, and to any sections of it a sentence means; or to a heading of the knowledge base. | UL-1, UL-62, UL-63, UL-65, UL-66 → ?ul-1, ?ul-62, UL-63, UL-65 |

Successors use each other by handle (`?ul-1`, `?ul-62`, `?ul-61`), as the
status-term draft did.

## Where each removed sentence is held

- `UL-1`, "Every record belongs to one category.": `DD-44: A record is of
  one category, named by its prefix` (ruling (20); the type Category, and
  the title).
- `UL-61`, "in identifier order": the new UI record, "in the order of their
  identifiers" (ruling (16)); nothing else held it.
- `UL-62`, "its category's prefix, then what is unique to it in that
  category": `DD-41: An identifier is a record's category and a number from
  that category's own sequence` (the structure Identifier: its category,
  "whose prefix the identifier opens with", and the number). My own call
  under "check each term yourself": "prefix, then" is how it is written;
  see Open question 5.
- `UL-62`, "A record's file, heading, projection line and every citation of
  it carry it.": the heading and the file, `IO-91: A record in a file is a
  heading of its handle or identifier and its title, its category and edges,
  and its text` (heading = h1 name SP title; the rule IDENTIFIER) and, for a
  data description's Lean file, `IO-90` (lean-file, the import line); the
  projection line, the new UI record; a citation, `SG-2` (a reply) and
  `IO-98` (a record's text).
- `UL-64`, "which its heading carries after its identifier": `IO-91`,
  heading = h1 name SP title, and the rule title, "the rest of the heading
  line".
- `UL-72`, the list of acts: replaced by what it lists, a change to the
  records. Each act is a use case under `UC-88: Change the standing
  records`: `UC-119: Create a proposal`, `UC-97: Revise a proposal`,
  `UC-121: Agree to a proposal`, `UC-91: Abandon a proposal`, `UC-96:
  Supersede an accepted record`, `UC-120: Retire an accepted record`.
- `UL-77`, "each one a section of that data description": `IO-90`, "Each
  section: Violation: each invariant of the type …".
- `UL-78`, the list of edges: a record's edges, `DD-38: An edge of a
  proposed record links it to a record it supersedes, belongs to, cites,
  uses, calls or imports`; a proposal's, `ADR-107 §Decision: Hold each
  proposal as a node that links the records it proposes and the accepted
  records it would retire`. What the list has in common is DD-38's "a record
  it names" (`Edge.target`), which the new definition says.
- `UL-80`, "by its record name, with any sections it means written after its
  identifier": `SG-2`; "or by its identifier and the words a sentence says
  for it": `IO-98` (its title: "… and a term's or a called use case's with
  the words its sentence says"). Both carry the identifier, which the new
  definition keeps as what sets a citation apart from a reference by title
  or description (Open question 3).

Other such sentences, checked in each term: none left. `UL-61`'s "listing"
and "named after the category" are kept (Open question 6).

## The new UI record

`?ui-projection The reply that lists a projection's records, in the order of
their identifiers`, cites `IO-85: Exit statuses and streams of recs-db`,
uses ?ul-1, ?ul-61, ?ul-62, UL-49, UL-52, UL-66, UL-92 (BR-66: a UI record
may cite IO and UL). Its form follows `UI-54: The reply that lists the open
proposals, each by its source record`: the reply in words, then "Say '…'",
the empty listing's sentence, the exit status line citing IO-85, the plain
text line, then examples. It holds what `recs_db/lib/recs_db/cli.ex`
prints now: one record name to a line; "No standing [KIND] records." or,
with `--proposed`, "No proposed [KIND] records.", where KIND is the prefix
typed.

Its examples: three terms, EX-2, EX-13, EX-40, which shows that the order
is by the number, not by the characters; and "No standing PERF records.",
as recs-db says it now (Open question 1).

## Moves

Generated by script from `./recs-db --json cited-by` on each superseded
term, keeping the edges of standing records (status Accepted) other than the
eight terms themselves (BR-92: the edges of a record the proposal supersedes
are left out; no proposal is open). Each edge is a USES edge with no section
on the term; each move keeps its "from" section key ("var 1", "var 2'" as
the status-term draft has them).

| Term | Edges in cited-by | From a superseded term | Moved | Records |
|---|---|---|---|---|
| UL-1 | 251 | 6 | 245 | 128 |
| UL-61 | 9 | 0 | 9 | 5 |
| UL-62 | 46 | 3 | 43 | 36 |
| UL-64 | 27 | 0 | 27 | 24 |
| UL-72 | 39 | 0 | 39 | 28 |
| UL-77 | 4 | 0 | 4 | 4 |
| UL-78 | 65 | 0 | 65 | 49 |
| UL-80 | 71 | 1 | 70 | 53 |

Completeness against the file: needed 502, held 502, missing 0, extra 0,
in 134 `* Move` sections.

The script (run from `recs_db/`; `gen` writes the moves, `check FILE`
compares):

```python
import json, subprocess, sys, collections, re
TERMS = {"UL-1":"?ul-1","UL-61":"?ul-61","UL-62":"?ul-62","UL-64":"?ul-64",
         "UL-72":"?ul-72","UL-77":"?ul-77","UL-78":"?ul-78","UL-80":"?ul-80"}
def cited_by(t):
    return json.loads(subprocess.run(["./recs-db","--json","cited-by",t],
        capture_output=True, text=True, check=True).stdout)
needed = set(); titles = {}
for t in TERMS:
    for e in cited_by(t):
        if e["status"] != "Accepted" or e["from"] in TERMS: continue
        assert not e["sections"], e
        needed.add((e["from"], e["rel"], t, e["section"])); titles[e["from"]] = e["title"]
def key(i):
    p, n = i.split("-"); return (p, int(n))
if sys.argv[1] == "gen":
    by = collections.defaultdict(lambda: collections.defaultdict(list))
    for (f, rel, t, s) in sorted(needed, key=lambda x: (x[2], x[3] or "")):
        by[f][rel].append(f"{t} from {s} to {TERMS[t]}" if s else f"{t} to {TERMS[t]}")
    for f in sorted(by, key=key):
        print(f"* Move {f} {titles[f]}\n:PROPERTIES:")
        for rel in sorted(by[f]): print(f":{rel}: " + "; ".join(by[f][rel]))
        print(":END:\n")
else:
    held = set(); cur = None
    for line in open(sys.argv[2]):
        m = re.match(r"\* Move (\S+) ", line)
        if m: cur = m.group(1); continue
        if line.startswith("* "): cur = None; continue
        m = re.match(r":(USES|CITES|CALLS|IMPORTS|BELONGS_TO): (.*)", line)
        if cur and m:
            for mv in m.group(2).split("; "):
                mm = re.match(r"(\S+)(?: from (.+?))? to (\S+)$", mv)
                held.add((cur, m.group(1), mm.group(1), mm.group(2)))
    print(f"needed {len(needed)} held {len(held)} missing {len(needed-held)} extra {len(held-needed)}")
```

`./recs-db check form rework-material/drafts/term-definitions/proposal.org`:

```
The change would be applied; nothing was written.
```

## Substitution tests

Each new definition read in place of its term in sentences of standing
records (✓ reads; ✗ does not).

Record, "a short statement of one truth about a system, with an identifier
and a title that states its substance":
- `BR-66`: "A record has an edge only to …" → "A short statement of one
  truth about a system, with an identifier and a title that states its
  substance, has an edge only to …" ✓
- `BR-76`: "A record takes at most one status change …" ✓

Projection, "the listing of every standing or proposed record in one
category, named after the category":
- `ADR-124`: "the projection keeps its order" → "the listing of every
  standing or proposed record in one category, named after the category,
  keeps its order" ✓ (the order is now the UI record's)
- `ADR-115`: "the projection cannot group them" ✓

Identifier, "the part of a record name that tells one record from every
other":
- `UI-54`: "in the order of their identifiers" → "in the order of the parts
  of their record names that tell each from every other" ✓
- `IO-91`: "IDENTIFIER: the identifier the service drew for the record's
  handle" → "the part of a record name that tells the record from every
  other, which the service drew for the record's handle" ✓
- `BR-97`: "a record the file retires by its identifier" ✓

Title, "the words that state what a record is about":
- `IO-91`: "title: the record's title, the rest of the heading line" → "the
  words that state what the record is about, the rest of the heading line" ✓
- `SG-2`: "each title a record is referred to by" → "the words that state
  what a record is about, by which it is referred to" ✓ (with a turn of the
  sentence)

Record change, "a change to the records, written under one version":
- `UL-73: Proposal`: "One or more record changes submitted together for the
  record keeper's agreement" → "One or more changes to the records, each
  written under one version, submitted together …" ✓ (but see Open
  question 4)
- `BR-76`: "at most one status change in a record change" → "in a change to
  the records, written under one version" ✓
- `ADR-105 §Decision`: "We will write each record change under one version
  of its own" → "each change to the records, written under one version,
  under one version of its own" ✓ but redundant (Open question 4)

Invariant, "a condition that every value of the type a data description
defines meets":
- `IO-90`: "each invariant of the type" → "each condition that every value
  of the type meets" ✓
- `BR-97`: "would break an invariant of DD-43 §v3 …" → "would break a
  condition that every value of the type DD-43 defines meets" ✓

Edge, "a relation from a record or a proposal to a record it names":
- `BR-92`: "each edge of a standing record to a record it supersedes" →
  "each relation from a standing record to a record it names and
  supersedes" ✓
- `BR-66`: "A record has an edge only to a record it supersedes …" → "has a
  relation to a record it names only …" ✓
- `ADR-134 §Decision`: "move, in place, an edge that names a record …" ✓
- The old genus, "what the records database holds", fails here: "each what
  the records database holds" ✗; hence the count noun (Open question 2).

Citation, "a reference to a record by its identifier, and to any sections of
it a sentence means; or to a heading of the knowledge base":
- `SG-2`: "Write a citation as the record's record name …" → "Write a
  reference to a record by its identifier, and to any sections of it a
  sentence means, as the record's record name …" ✓
- `ADR-114`: "each citation in a record's text is one of its edges" ✓
- `BR-66` example 1: "a use case step cites the screen" ✗: a verb, the
  open item on verbs (rework.org, Terms).

## Open questions

1. The UI record gives "No standing [category] records." as the ruling
   asks, but recs-db says the prefix typed ("No standing PERF records.")
   where the category is meant. Candidate words, not decided:
   (a) say the prefix, as now: 'No standing [prefix of the category]
   records.'; (b) say the category in words, 'No standing performance
   records.' (DD-44's docstrings give a word for each category); (c) 'No
   standing records of the category [prefix].'. The second example shows
   today's output and changes with the choice.
2. `UL-78: Edge`'s genus: the substitution test needs a count noun, so
   "what the records database holds" became "a relation". "Relation" is no
   term; it was not agreed. Alternatives: keep "what the records database
   holds" (fails "each edge"); "a connection" (close to "link", which the
   records avoid for an edge).
3. `UL-80: Citation` keeps "by its identifier" as what sets it apart from a
   reference by title or description (`UL-65: Reference`). Strictly
   removing only what SG-2 gives would leave "by its identifier and the
   words a sentence says for it", which is IO-98's text form alone.
   Alternative: "a reference to a record, and to any sections of it a
   sentence means, …" with no difference from a reference.
4. `UL-72: Record change`: what the list represents is a change to the
   records (UC-88's summary), not an act on one record: ADR-105 §Context
   says a record change "writes one or more records and the status changes
   it makes". Two things for the record keeper: whether "written under one
   version" stays, since it restates `ADR-105 §Decision` (BR-89 §3), which
   a term cannot cite; and whether the term is one record's change (b) "a
   change to one record's status, or to a proposed record's text, written
   under one version". `UL-73: Proposal` ("one or more record changes
   submitted together") reads either way, but with (a) a proposal's
   several record changes and ADR-105's one version per record change do
   not agree on what is written under one version.
5. `UL-62: Identifier` loses "its category's prefix, then what is unique to
   it in that category" as well as the sentence the ruling names: my call,
   as "prefix, then" is how it is written and DD-41 holds what it is.
6. `UL-61: Projection` keeps "the listing" and "named after the category".
   "Listing" may itself be how a projection is shown; no other genus is
   held. Left as it is.
7. The ruling names only "No standing [category] records."; the record
   also gives "No proposed [category] records.", which `projection
   --proposed` prints. Keep or drop?
8. The UI record has no keyed sections (ruling (4)): IO-91 gives a UI
   record no sections, the open item from TRF-139. Its line "Each record
   name in it is written in plain text, as EX-2: Loan is." follows UI-54
   and UI-55 until the style guide record of ruling (2) exists.

## Other faults found (not fixed)

- `ADR-115` says "a term is linked by an edge" and "one linked to that
  one"; `DD-38`'s title and docstrings say "links it to a record" and "a
  term's link to its bounded context": "link" where the term is edge.
- `UL-80: Citation` reaches "a heading of the knowledge base", which is no
  record, while its genus `UL-65: Reference` is "a mention of a record".
- `UL-62: Identifier` is "the part of a record name"; `UL-66: Record name`
  is "a record's identifier and its title": each defined by the other
  (UL-66 has no edge to UL-62).
- "Records database" (the old UL-78, ADR-105, ADR-94) and "records store"
  (AGENTS.md) name one thing; no term holds either.
- Verbs citing a term ("cites" → Citation, "proposes" → Proposed) fail the
  substitution test: the open item already in rework.org.
