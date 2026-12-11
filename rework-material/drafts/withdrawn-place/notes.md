# Notes: a place citing a withdrawn record

One proposal, `proposal.org`, source record `?uc-152`:
- `?uc-152`, a successor of `UC-152: Reify a change to the system`, with a new
  step 5;
- `?sg-23`, a successor of `SG-23: A withdrawn record's citation`, whose first
  sentence says only how the citation is written;
- `?ui-withdrawn-place`, a new UI record, The reply that names each place
  citing a withdrawn record, which step 5 cites;
- 1 moved edge of 1 record (`SG-24: Where a citation takes the record keeper`
  cites SG-23, moved to `?sg-23`).

Nothing is retired. No term is new.

The direction: rework.org, "A place citing a withdrawn record" (record keeper,
2026-12-11): (a), coming upon code or a plan that cites a withdrawn record and
telling the record keeper is a use case situation, not a style guide one;
UC-152 §4 says the agent names each place found to the record keeper, citing
the withdrawn record as SG-23 gives; SG-23 keeps only how the citation is
written.

Opened with `./recs-db show` before use: UC-152, SG-23, SG-24, BR-111, BR-148,
BR-149, UI-62, UI-70, IO-105 (`lineage`: nothing supersedes it), UL-15,
UL-129, UL-134, IO-118; `cited-by` of UC-152 (none),
SG-23 (SG-24), SG-24 (SG-26, UI-70), SG-15, UI-62; `projection UI`.

`./recs-db check form rework-material/drafts/withdrawn-place/proposal.org`:
"The change would be applied; nothing was written."
`python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/withdrawn-place/proposal.org`:
"needed 1 held 1 missing 0 extra 0".

## `?uc-152`: a step of its own, step 5

Step 4 finds each place; naming each place to the record keeper is a second
action, so it takes a step of its own, right after 4:

    5. The agent names each place found to the record keeper, citing the
       withdrawn record it cites, or whose term it says, as
       ?ui-withdrawn-place gives.

Its edges: UL-110 Agent, UL-119 Record keeper, UL-129 Citation (verb sense,
"citing"), UL-134 Withdrawn, UL-99 Record, UL-15 Term; it cites
`?ui-withdrawn-place` (a use case points to user interfaces, BR-111). "or whose term it says"
is there because step 4 also finds a place that says a term the change
superseded; that place cites no record, and the withdrawn record it rests on is
the term's.

The new step moves old steps 5 to 8 to 6 to 9, their extensions 6a, 6b, 6c to
7a, 7b, 7c and 8a to 9a, each "back to" and "continue at" with them (7a1 back to
7, 7a1a1 back to 7a1, 7c1 back to 7, 7c1a1 back to 7c1; 7b2 stays "back to 4"),
the Business rules entry "5, 6" to "6, 7", and the edges held from those
sections. No standing record cites a section of UC-152 (`cited-by UC-152` is
empty), so no edge moves. Nothing else changes.

No Business rules entry for step 5 cites SG-23: BR-111 gives a use case no
edge to a style guide. Step 5 reaches it through `?ui-withdrawn-place`, as
ruled (see the question below).

## `?sg-23`: the first sentence

Was: "Wherever the agent cites a withdrawn record to the record keeper, as code
or a plan may cite one, give its citation with the identifier and the sections
the code or plan gives, …"

Now: "Where the agent cites a withdrawn record to the record keeper, give its
citation with the identifier and the sections it is cited with, …"

"the sections the code or plan gives" named the situation too, so it reads
"the sections it is cited with". The rest of the text, the samples and the
title stay; the title still fits. Edges as SG-23's.

The samples show a code file and plans by path, as each place is named; they
show the citation, and stay. One sample states the situation rather than the
writing: the first "Not recommended" line, "… where the plan cites `EX-40: Loan`
(Lending), with the successor's citation in place of the one the plan gives".
At the record keeper's direction it shows the citation alone:

    `EX-46: Loan` (Lending), for `EX-40: Loan` (Lending), with the successor's citation in place of the withdrawn record's

## `?ui-withdrawn-place`: the reply that names each place

In IO-105's form (nothing supersedes IO-105): its first sentence names who
gives the reply, the agent to the record keeper, and when, it names each place
found; the words after "Say"; each condition where the words differ a numbered
section; the style guide records cited in one line; examples last, EX
identifiers only, places as a code file's and plans' paths. Edges: cites
`?sg-23` and SG-15; uses UL-15, UL-99, UL-110, UL-119, UL-129, UL-134.

How a withdrawn record's citation goes on (superseded with a matching section,
superseded with none, a successor withdrawn since, retired) is `?sg-23`'s rule;
the reply's own words do not differ there, so these are not conditions of the
UI record but are shown in its first example, drawn from SG-23's samples, and
the rule is cited, not restated. Its conditions are where its own words
differ:
- §1, a place that says a term of a withdrawn record (step 5's "or whose term
  it says"): '`[path of the place]` says "[the word]", for [citation of the
  withdrawn record].'
- §2, no place found (IO-105: a reply that lists what it finds gives the
  sentence it says where it finds nothing): 'No place cites a withdrawn
  record.'
The words of §1 and §2 are drafted, not ruled: the record keeper's to look at.

## Question: how step 5 reaches SG-23 (ruled: (a))

Ruled by the record keeper: (a), a new UI record, "The reply that names each
place citing a withdrawn record", in IO-105's form, citing `?sg-23` and SG-15;
step 5 names the places "as" it gives; SG-23's first "Not recommended" sample
shows the citation alone.

The vision: "Changing their mind safely, where a change leaves an older sentence
untrue and nobody sees it until it breaks something."

We are in `UC-152 §4, §5: Reify a change to the system` (the draft's §5).

The situation: the ruling has step 5 cite the withdrawn record "as SG-23
gives", a question because BR-111 gives a use case no edge to a style guide.
A use case reaches a style guide through a user interface (BR-111: a user
interface points to style guides); no standing UI record is the reply that
names a place found to the record keeper. UI-62 is the reply when a record
change is refused because a record no longer stands; UI-70 is the reply that
brings a question. SG-24 already reaches SG-23, cited from UI-70 and SG-26.

The rule: `BR-111: A record has edges only to its category and those it points
to`.

The one where step 5 names `src/loans.py`
Rule: A record has an edge only to a record of a category its category points to.
Given the change superseded `EX-12: Renew a loan`, and `src/loans.py` cites `EX-12 §2`
  And the options are:
      (a) a new UI record, "The reply that names each place citing a withdrawn record" (candidate title), cites SG-23, and step 5 says "as [that UI record] gives"
      (b) step 5 stays as drafted, with no "as … gives"; SG-23 is reached from SG-24 wherever the agent cites a record
      (c) a successor of BR-111 lets a use case point to style guides, and step 5's Business rules entry cites SG-23
When the agent comes to step 5
Then (a) step 5 cites the new UI record, which cites SG-23
   | (b) step 5 has no edge toward SG-23
   | (c) step 5 cites SG-23

Question: at the Then, (a), (b) or (c)?

## Other faults, listed, not fixed

- (Fixed at the record keeper's direction.) The first "Not recommended"
  sample of SG-23 stated the plan's situation.
