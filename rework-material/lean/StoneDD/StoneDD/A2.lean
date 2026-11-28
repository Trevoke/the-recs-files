import StoneDD.B3.Part1

-- DD-A2

/-- One entry of a production plan's #:max-revise. -/
structure MaxRevise where
  planner : Word   -- the word a resident planner is addressed under
  count   : Nat    -- a whole number from 0 (§51, §56, §60)

/-- A production plan's max revises, given the words its #:resident-planners
    addresses a planner under. -/
structure MaxRevises (addressed : List Word) where
  entries : List MaxRevise
  declaredOnce       : (entries.map (·.planner)).Nodup                    -- §57, §61
  everyPlannerNamed  : ∀ w ∈ addressed, w ∈ entries.map (·.planner)       -- §53, §62
  onlyPlannersNamed  : ∀ w ∈ entries.map (·.planner), w ∈ addressed       -- §55, §59

-- The same thing with nothing left to prove: one count for each addressed word.
abbrev MaxReviseOf (addressed : List Word) := (w : Word) → w ∈ addressed → Nat
