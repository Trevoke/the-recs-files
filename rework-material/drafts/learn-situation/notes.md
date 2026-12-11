# Notes: Learn what the system does in a situation

One proposal, `proposal.org`, source record `?uc-learn`: two new records
(`?uc-learn` Learn what the system does in a situation, a use case;
`?ui-answer` The reply that answers what the system does in a situation, a UI
record, a candidate). Nothing is superseded or retired, so no edge moves:
`check-moves.py` gives needed 0, held 0, missing 0, extra 0. No term is new.
`./recs-db check form`: "The change would be applied; nothing was written."

The ruling, rework.org, "The record keeper asking about a situation" (record
keeper, 2026-12-11): (a), a user goal of its own, "Learn what the system does
in a situation": the record keeper wants to learn what the system does in a
situation; the agent finds the records that bear on it; where they settle it,
it answers citing them; where none does, it calls Answer a question the agent
raises (UC-147) and the record keeper rules.

Opened with `./recs-db show` before use: UC-147, UI-70, IO-118 (no
successor: `lineage IO-118`), BR-103, BR-111, BR-124, BR-148, BR-149, BR-150,
UC-156, UC-158, UC-161, UC-164, UI-82, IO-105, SG-15, SG-22, UL-115, UL-118,
UL-129, UL-133. `cited-by UC-147`, `lineage UC-147`, `projection UI`,
`projection UC`, `projection UL`, `search situation`.

## `?uc-learn`

Shape from UC-158 (a user goal with a trigger in the record keeper's words,
and the interest "wants each question the work raises brought to them
answerable from their own records"). Minimal guarantee as UC-158's first
clause. Extensions 2a and 2b call UC-147; under BR-150 the use case fails
with UC-147 where UC-147 fails, so neither says so.

## `?ui-answer`

No standing UI record gives a reply that answers from the records: UI-70
brings a question; its §4 gives what a reply answering a question about no
situation lists as open, not how the answer is written; UI-82 names places
citing a withdrawn record. Drafted in IO-105's form, citing SG-22 and SG-15
(BR-111: a UI record points to style guides). The service refused a citation
of `?ui-answer §1` (`cited_section_exists`), so 2c1 cites the record whole.

## Questions no record or ruling settles

1. Whether UC-147 is split so that its finding (steps 1–5) is a subfunction
   both call (BR-103). Drafted: not split; the new use case calls UC-147 whole.
   BR-103 keeps behaviour shared "as one step, with no extension of its own"
   a step of each, and the new use case's finding is one step (2) whose
   extensions are its own. A split would also cut across UC-147's own
   extensions (1a1 and 3a1, 3b1 continue at 8; 4a1 at 5; 9c1 back to 6),
   changing its text. At 2a1 UC-147 finds the layers again from step 1, with
   the records the agent already found at hand. Recommendation: no split.
2. 2b, the standing records that bear contradict one another. Drafted:
   the agent calls UC-147 for which of them holds, and the record keeper
   rules. Other option: the agent names the contradiction, citing each record,
   and the use case fails. Recommendation: as drafted; which record holds is
   the record keeper's decision, and UC-147 §9a1 already says where the answer
   needs a record change.
3. 2c, the situation is outside the system. Drafted: the agent says so,
   quoting the vision, as `?ui-answer` §1 gives; the use case succeeds. Other
   option: a question about the vision, UC-147 §1a. Recommendation: as
   drafted; the record keeper who wants the system to take it in asks for
   that, which Reify a change to the system (UC-161) holds.
4. `?ui-answer`: its title ("The reply that answers what the system does in a
   situation", the candidate given) and its text, drafted short, are the
   agent's. Recommendation: agree to it, or drop it and have step 3 say only
   "citing each standing record that settles it", with SG-22 then not reached
   from the use case (BR-111 gives a use case no edge to a style guide).
5. After the record keeper rules at 2a1 or 2b1, whether the use case goes on
   to change the standing records (UC-164), as UC-158 §4a1 does. Drafted: no;
   it succeeds once the record keeper has ruled, UC-147 §9a1 saying where the
   ruling needs a record change. Recommendation: as drafted; changing the
   records is a goal the record keeper starts, as with Review a proposal
   (ruling 2026-12-11).
6. UC-147 §1b, the first branch of §1c1 and §9d were kept "to be reached
   again once a use case of the record keeper asking about a situation calls"
   it (rework.org, TRF-136). §1c1's first branch and §9d are now reached from
   2a1 and 2b1. §1b (a question of the record keeper's about no situation) is
   still reached from no caller. Recommendation: UC-147 unchanged.

## Other faults (listed, not fixed)

- No use case holds the record keeper asking a question that is about no
  situation (UI-70 §4, UC-147 §1b), such as which records cite a record.
- The service refused a citation of `?ui-answer §1` (`cited_section_exists`),
  though IO-105 gives a UI record numbered sections; not checked whether
  the store keys a UI record's sections at all.
