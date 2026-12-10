# Notes: shorter architectural decision titles

One proposal, `proposal.org`, source record `?adr-114`: 13 successors of
standing architectural decisions whose titles are over 65 characters, each
titled by a shorter sentence stating the same decision, and 30 moved edges
of 23 records. Nothing is retired. No term is new. ADR-148 is not in the
proposal (see the questions).

Direction: rework.org, under "The standing UI, I/O, data description and
style guide titles take their category's form through successors": "long
architectural decision titles are shortened"; the titles ruling of
2026-12-09, option (b): "a sentence for a business rule and an architectural
decision"; `BR-90: A record's title is short and tells a reader of its category why and when to open it`
(the rule, and its example 4: the reason goes into the text, the title keeps
the rule). The working mark for "short" is 65 characters; BR-90 gives none.

Opened with `./recs-db show` before use: BR-90, BR-102, IO-115, IO-117,
ADR-134, ADR-136, ADR-147, and each of the 14 standing ADRs over the mark
(the whole text, from `--json show`). `./recs-db lineage` ADR-133, ADR-147.

## The titles

| Record  | Old title (chars) | New title (chars) |
|---------|-------------------|-------------------|
| ADR-93  | Keep the evals' questions in a repository of their own, beside the project (74) | Keep the evals' questions in a repository of their own (54) |
| ADR-96  | Keep a node for each move of an edge, with what the edge named before and the text it rewrote (93) | Keep a node for each move of an edge (36) |
| ADR-100 | Pass each version between the service and its clients as a string, to the nanosecond (84) | Pass each version as a string, to the nanosecond (48) |
| ADR-114 | A record's text cites each of its edges without the record name of the record it names, and a term or a called use case with the words its sentence says (152) | Write each edge in a record's text with no record name (54) |
| ADR-118 | Keep the history of the records as the time each record was written and a node for each status change (101) | Keep the history of the records as times and status-change nodes (64) |
| ADR-119 | The code reification skills are a prototype adapted from superpowers (68) | Code reification skills are a prototype adapted from superpowers (64) |
| ADR-126 | Make each change to the system in one record, and find what it affects through the graph (88) | Make each change in one record, and follow edges to what it affects (67) |
| ADR-133 | The skills and AGENTS.md keep their citations in a reification map (66) | Keep the skills' and AGENTS.md's citations in a reification map (63) |
| ADR-140 | Take each record change's version from Relate's clock, through one clock node (77) | Take each record change's version from Relate's clock (53) |
| ADR-142 | Write each record change to the records store under a version of its own (72) | Write each record change under a version of its own (51) |
| ADR-143 | Hold each proposal as a node that links the records it proposes and the accepted records it would retire (104) | Hold each proposal as a node, agreed to or abandoned whole (58) |
| ADR-144 | Number each category of record, and proposals, from a sequence of its own that the service draws (96) | Number each category of record, and proposals, in its own sequence (66) |
| ADR-145 | Check for a chain of edges leading back to its start up to eleven edges long, and let a longer one through (106) | Check for a chain of edges back to its start, up to eleven edges (64) |

What each title leaves to §Decision, where it stays word for word:
- ADR-93: "checked out beside the project", the variable, and the refusal under leash.
- ADR-96: what the node holds (the record and sections named before, the rewritten text, the time).
- ADR-100: "between the service and its clients".
- ADR-114: double brackets, the identifier and sections, and a term's or a called use case's words. "With no record name" is what the old title set apart ("without the record name").
- ADR-118: that the time is on each record's node and on each status-change node; edges carry no time.
- ADR-126: "state each truth in one record" and "to the system".
- ADR-140: "through one clock node".
- ADR-142: "to the records store" (where else a record change is written is not in question).
- ADR-143: the edges to the records it proposes and, with the reason, to the records it would retire; one version. The old title's "links" was a fault of words (`UL-105: Edge` is the term); the new one does not say it.
- ADR-144: "that the service draws" and "never drawing it again".
- ADR-145: "let a longer one through" (held in "up to").

## Changed beyond the title

- ADR-133 §Consequences, the logged fault (rework.org: "ADR-133's
  Consequences read 'keeps already cites', which is not grammatical; fix in
  its next successor"): "The skill flow [[ADR-136 §Decision]] keeps already
  [[UL-106][cites]] use case steps beside the skills." reads "The skill flow
  that [[ADR-136 §Decision]] keeps beside the skills already
  [[UL-106][cites]] use case steps." Edges unchanged.
- Nothing else. Each successor's text and edges are its record's
  (`--json show`), with an edge to a record of this proposal written to its
  handle (`?adr-118`, `?adr-140`, `?adr-142`, `?adr-143`); checked by
  script: every text but ADR-133's is its record's, handles aside.

## The other logged faults

- "ADR-115 and DD-38 say 'link' or 'linked'": ADR-115's successor,
  `ADR-147: Each term and each bounded context is a record of its own`, is
  63 characters, so out of scope; its text still says "linked" and "link"
  (four places). DD-38 untouched. Still open.
- "ADR-121 names 'the one recs-kickstart carries…'": listed only. ADR-121's
  line runs ADR-121, ADR-130, ADR-133; ADR-133 §Decision already says "any
  project's AGENTS.md", so the item looks done in TRF-134 and may be closed.

## Moves

30 edges of 23 standing records move to a successor: ADR-122, ADR-129,
ADR-131, ADR-132, ADR-134, ADR-136, ADR-147, ADR-148, BR-86, BR-87, BR-89,
BR-92, BR-103, BR-105, DD-37, DD-39, DD-41, DD-43, IO-106, IO-108, IO-117,
IO-119, UC-125. No citer's text names an old title in an edge's description
(checked on the raw text). `check-moves.py`: needed 30, held 30, missing 0,
extra 0.

## Check

`./recs-db check form rework-material/drafts/adr-titles/proposal.org`:
"The change would be applied; nothing was written." (exit 0).

## Questions, ruled

Ruled (rework.org, "On the ADR titles draft", record keeper, 2026-12-10): 1, 2 and 3 as drafted (ADR-148 stays out, an open item there; ADR-114's uses edge is part of how an edge is written; ADR-144's 66 characters stand, as BR-90 sets no number); 4, the alternatives, each keeping both halves of its decision, now the titles of `?adr-126` and `?adr-118` above.


1. ADR-148 (226 characters): `ADR-148: Migrate the records once: renumber each record, rewrite its citations as edges in double brackets and bring them into the categories each category points to in place, and write a node for each past proposal at its own versions`.
   Its §Decision holds one migration that does several things, some of them
   decisions in their own right: proposal nodes at past versions outside the
   clock node, renumbering in place, citations rewritten as edges, each
   term's edge to a bounded context (and where six terms go), and edges
   brought into the categories each category points to. Left out of the
   proposal, not split. Options: (a) it is one decision, to migrate once and
   in place, and takes a successor titled "Migrate the records once, in
   place" (34), the rest staying in §Decision; (b) it holds more than one
   decision and stays as it is until the record keeper says how it divides.
   It is a decision already carried out; rework.org rules (2026-12-09,
   option (a)) that a migration's sentences are not invalidated by its being
   done.
2. ADR-114: §Decision also says "A record that uses a term has a uses edge
   to it." Is that part of how an edge is written, or a decision of its own?
   The draft treats it as part of the one decision.
3. ADR-144's new title is 66 characters, one over the working mark. Shorter
   readings found ("Number each category, and proposals, …") read as numbering
   the categories. Keep it, or another wording?
4. ADR-126 and ADR-118 drop a clause the old title held ("and find what it
   affects through the graph"; "the time each record was written"). The
   draft takes each as detail of the decision (BR-90 example 4); if the
   record keeper reads either as the decision itself, the candidates are
   "Make each change in one record, and follow edges to what it affects"
   (67) and "Keep the history of the records as times and status-change nodes"
   (64).
