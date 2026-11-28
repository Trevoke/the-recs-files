-- DD-C2

axiom Number : Type   -- external: "each a number"
axiom Number.add : Number → Number → Number
noncomputable instance : Add Number := ⟨Number.add⟩

/-- The reading at a workcell: three measures, each with its as-built, its scrap
    and its WIP. Keys are the ones a running total carries (DD-C3). -/
structure Reading where
  tokens            : Number   -- tokens      : the tokens spent there
  tokensAsBuilt     : Number   -- tokens-as-built
  tokensScrap       : Number   -- tokens-scrap
  tokensWip         : Number   -- tokens-wip
  unreported        : Number   -- unreported  : the unreported calls counted there
  unreportedAsBuilt : Number   -- unreported-as-built
  unreportedScrap   : Number   -- unreported-scrap
  unreportedWip     : Number   -- unreported-wip
  revisions         : Number   -- revisions   : the revisions counted there
  revisionsAsBuilt  : Number   -- revisions-as-built
  revisionsScrap    : Number   -- revisions-scrap
  revisionsWip      : Number   -- revisions-wip

/-- OPEN: no requirement of these features asserts it, so it is a property a
    reading may have, not a field every reading must carry. -/
structure Reading.Sums (r : Reading) : Prop where
  tokens     : r.tokens     = r.tokensAsBuilt     + r.tokensScrap     + r.tokensWip
  unreported : r.unreported = r.unreportedAsBuilt + r.unreportedScrap + r.unreportedWip
  revisions  : r.revisions  = r.revisionsAsBuilt  + r.revisionsScrap  + r.revisionsWip
