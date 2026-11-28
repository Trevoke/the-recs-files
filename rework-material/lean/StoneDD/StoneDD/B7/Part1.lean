import StoneDD.B2.Part1
import StoneDD.B6

-- DD-B7, part 1 of 2: the release entry. DD-C5's Entry holds it, so it comes first.

abbrev RevisionNumber := Nat

/-- The production plan the release read: each of the four as the production plan
    writes it, with the address of the workcell it is addressed to. -/
structure ProductionPlanRead where
  allocations      : List (Addressed Allocation)        -- (triage.screen (capability cheap-screening haiku))
  maxReworks       : List (Addressed MaxRework)         -- (triage.screen 1)
  interlocks       : List (Addressed Interlock)
  residentPlanners : List (Addressed PlannerPlacement)

opaque Time : Type   -- external

structure ReleaseEntry where
  job            : JobId
  time           : Time                   -- 23 November at 08:00
  activeRevision : RevisionNumber         -- BR-B24
  racketVersion  : String
  stoneVersion   : String
  productionPlan : ProductionPlanRead
