import StoneDD.A3

-- DD-A4

-- stage one of the check: the revise itself

opaque JobTree : Type                                  -- external: the job's tree
axiom JobTree.liesWithin : JobTree → String → Prop     -- external: the path lies within the tree
axiom NamesFileDirectly : String → Prop                -- §28 "naming a file directly"; no requirement says more

-- ProposedRevision and A3.Module are DD-A3's.

/-- A path written plainly, within the job's tree (§28). -/
structure PlainPath (tree : JobTree) (p : String) : Prop where
  withinJobTree   : tree.liesWithin p
  namesFile       : NamesFileDirectly p
  noDotSegment    : ∀ s ∈ p.splitOn "/", s ≠ "." ∧ s ≠ ".."
  noTrailingSlash : p.endsWith "/" = false

/-- A revise Stone can check further. -/
structure ProposedRevision.WellFormed (tree : JobTree) (r : ProposedRevision) : Prop where
  hasReason       : r.reason ≠ none                              -- §26
  replacesAModule : r.modules ≠ []                               -- §27
  pathsPlain      : ∀ m ∈ r.modules, PlainPath tree m.path       -- §28
  eachPathOnce    : (r.modules.map (·.path)).Nodup               -- §29

abbrev WellFormedRevise (tree : JobTree) :=
  { r : ProposedRevision // ProposedRevision.WellFormed tree r }
