# Notes: identifiers of records no longer standing, rewritten in the standing records' text

One proposal, `proposal.org`, source record `?ui-100`: four successors that
change only, in their text, the identifiers of records that no longer stand,
and 41 moved edges of 21 records. Nothing is new, nothing is retired, no term
is new; each successor's edges are its predecessor's as they stand, the one
edge among the proposal's records (`?sg-33` cites `?sg-35`) by handle.

The direction: rework.org, "Text left naming superseded records after
TRF-191" (record keeper, 2026-12-11: "please do").

## The successors, each line changed

`?br-169` of `BR-169: A word cites a term only where its definition could replace it`, its Rule line:
- before: `as [[IO-149][IO-137: The text of a ubiquitous language record]] gives it.`
- after: `as [[IO-166][IO-166: The text of a ubiquitous language record]] gives it.`

`?sg-33` of `SG-33: Where a citation takes the record keeper`, its first paragraph:
- `[[SG-30][SG-17: A proposed record's section]]` → `[[SG-37][SG-37: A proposed record in a reply]]`
- `[[SG-32][SG-22: Reference to a record]]` → `[[SG-32][SG-32: Reference to a record]]`
- `[[SG-28][SG-15: Citation]]` → `[[SG-28][SG-28: Citation]]`
- `[[SG-35]]` → `[[?sg-35]]` (the edge to the proposal's own successor, by handle)

`?sg-35` of `SG-35: A withdrawn record's citation`, its first paragraph:
- `[[SG-28][SG-15: Citation]]` → `[[SG-28][SG-28: Citation]]`

`?ui-100` of `UI-100: The reply that says why a write rule refused a record change`, its three examples:
- `` `BR-84: No citation joins a missing record or section` `` → `` `BR-184: No citation joins a missing record or section` ``
- `` `BR-116: A proposed record's text cites only records it has an edge to` `` → `` `BR-185: A proposed record's text cites only records it has an edge to` ``
- `` `BR-147: A proposal moves each standing record's edge to what it supersedes` `` → `` `BR-186: A proposal moves each standing record's edge to what it supersedes` ``

Every other line of the four texts is the store's, word for word (diffed
against `/records/ID`).

A citation written with words (`[[ID][words]]`) keeps that form; its words
are rewritten to the record name of the record it names, the identifier and
the title the store gives now, as the ruling gives UI-100's record names. Only
`?sg-33`'s first changes a title with it: SG-37 is titled "A proposed record in
a reply", where SG-30 and SG-17 were "A proposed record's section".

SG-33's SG-22 and SG-15 and SG-35's SG-15 are beyond the three the ruling
names: the same fault, an identifier of a record that no longer stands, found
by the search below, fixed the same way. SG-35 is in the proposal for that
alone; it is otherwise untouched.

## Why TRF-191's moves left the text stale

`service/lib/recs_service/proposals/moves.ex` `make/4`, on agreement, moves the
edge (`shift_edge`) and then rewrites the citing record's text with
`RecsService.EdgeMoves.rewrite/4` (`edge_moves.ex`), keeping each rewritten
place on the EdgeMove node. The rewrite does change `[[ID]]` in the text, but
`citations/2` matches the form by the edge's name: a cites edge only in the
bare form `[[ID §…]]`, with the same sections as the edge; the form with words,
`[[ID][words]]`, only for a uses or calls edge (`described?/1`). BR-169 wrote
its cites edge to IO-149 as `[[IO-149][IO-137: …]]`, and SG-33 its edge to
SG-30 as `[[SG-30][SG-17: …]]`: neither matched, so the edge moved and the text
kept the old identifier.

The words inside held an older identifier still: `RecsService.Handles`
binds a handle in `[[?h][words]]` by rewriting the target only, never the
words. TRF-185's draft (`drafts/example-register`) wrote `[[?io-137][IO-137: …]]`
and `[[?sg-15][SG-15: Citation]]`; binding made them `[[IO-149][IO-137: …]]`
and `[[SG-28][SG-15: Citation]]`.

UI-100's record names are in backticks, not edges: no move reads them. They
were stale when TRF-191 proposed UI-100, which superseded BR-84, BR-116 and
BR-147 in the same proposal.

This draft's successors keep the form with words, as the ruling asks only the
identifiers: a later move of any of those cites edges would leave their text
stale again. (rework.org already holds the reification item "a move rewrites
the edge but not the identifier in the record's text".)

## The moved edges

Every edge of a standing record to BR-169, SG-33, SG-35 or UI-100, each a cites
edge: UI-100 from BR-76, BR-115 (5), BR-127, BR-128 (3), BR-133, BR-152 (2),
BR-160, BR-161, BR-165, BR-173 (4), BR-179 (3), BR-183 (2), BR-184 (3), BR-185
(3), BR-186 (4), UC-194 §5b1, UC-195 §2b1; BR-169 from UC-156 §2; SG-33 from
SG-34 and UI-102; SG-35 from UI-94.

Each of those records names BR-169, SG-33, SG-35 or UI-100 in the bare form
(`[[UI-100]]`, `[[BR-169]]`, `[[SG-33]]`, `[[SG-35]]`), which the move rewrites:
none is left stale, and none takes a successor.

`timeout 600 python3 rework-material/drafts/form-io/check-moves.py rework-material/drafts/stale-text/proposal.org`:
superseded: BR-169 → ?br-169, SG-33 → ?sg-33, SG-35 → ?sg-35, UI-100 → ?ui-100;
needed 41 held 41 missing 0 extra 0.

`./recs-db check form ../rework-material/drafts/stale-text/proposal.org`:
"The change would be applied; nothing was written." (exit 0).

Reachability (`BR-183: A use case leads to each record a proposal adds or would cut off`): each successor
holds every edge into its predecessor and every edge out of it, so nothing is
cut off: `?br-169` from UC-156 §2, `?ui-100` from UC-194 §5b1 and UC-195 §2b1,
`?sg-35` from UI-94 (from UC-182 §2), `?sg-33` from SG-34 and UI-102 as SG-33
was.

## Other identifiers of records no longer standing, in standing records' text

Searched: every standing record's text (194 records, every category), plain and
in double brackets, for an identifier of a record that does not stand (EX and
EXP left out).

- In the draft: those above.
- Left out: UI-94, `[[SG-28][SG-15: Citation]]`, the same fault. UC-182 §2
  cites UI-94 as `[[UI-94][UI-94: The reply that names each place citing a withdrawn record]]`;
  a successor of UI-94 would leave that text stale on the move, and a successor
  of UC-182 citing `?ui-94` with words could not hold UI-94's successor's
  identifier, since the service draws it and binding does not rewrite the words.
  It needs the record keeper's word (the bare form at UC-182, or UI-94 left until
  the reification rewrites the words).
- Not stale: ADR-186 says "UC-1, BR-12, TRF-13" as made-up identifiers showing
  their shape, in its prose; no fix of this kind.
