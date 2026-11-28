-- DD-A9

/-- Where one revise a resident planner's workcell produced stands (§44). -/
inductive ReviseStanding where
  | asBuilt   -- its revision entry is appended
  | scrap     -- refused, or its consultation is scrap
  | wip       -- accepted, its revision entry not yet appended
  deriving DecidableEq

/-- The revisions meter in a resident planner's running total. -/
structure RevisionsCount where
  revisions        : Nat
  revisionsAsBuilt : Nat
  revisionsScrap   : Nat
  revisionsWip     : Nat
  sums : revisions = revisionsAsBuilt + revisionsScrap + revisionsWip

/-- The count of a given run of revises: each revise counted once, where it stands. -/
structure RevisionsCountOf (revises : List ReviseStanding) extends RevisionsCount where
  countsAll     : revisions = revises.length
  countsAsBuilt : revisionsAsBuilt = revises.count ReviseStanding.asBuilt
  countsScrap   : revisionsScrap = revises.count ReviseStanding.scrap
  countsWip     : revisionsWip = revises.count ReviseStanding.wip
