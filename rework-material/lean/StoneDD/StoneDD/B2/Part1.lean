import StoneDD.External
import StoneDD.B1.Part1
import StoneDD.B3.Part1
import StoneDD.B4.Part1
import StoneDD.B5.Part1
import StoneDD.A1
import StoneDD.A2
import StoneDD.C1

-- DD-B2, part 1 of 2: the production plan's shape. DD-B1's Facility holds production plans, so it comes first.

/-- Each allocation, max rework, interlock and resident planner is written
    with the workcell it is addressed to first.  [candidate] helper name -/
structure Addressed (α : Type) where
  workcell : Address          -- DD-B3: the whole address
  item     : α

opaque Subscriber : Type         -- external
opaque PlannerPlacement : Type   -- external: a resident planner as a production plan addresses it, with #:as

/-- DD-A1's resident planner, under whichever forms stand above it. -/
abbrev AnyResidentPlanner := (above : FormsAbove) × ResidentPlanner above

axiom PlannerPlacement.planner : PlannerPlacement → AnyResidentPlanner   -- external: the resident planner it places

structure ProductionPlan where
  name             : Name
  processPlan      : ProcessPlan                         -- #:process-plan, exactly one (external)
  allocations      : List (Addressed Allocation)         -- #:allocation          (DD-B4)
  maxReworks       : List (Addressed MaxRework)          -- #:max-rework          (DD-B5) may be left out
  interlocks       : List (Addressed Interlock)          -- #:interlocks          (DD-C1) may be left out
  subscribers      : List Subscriber                     -- #:subscribers         (external) may be left out
  residentPlanners : List (Addressed PlannerPlacement)   -- #:resident-planners   (external) may be left out
  maxRevises       : List MaxRevise                      -- #:max-revise          (DD-A2) may be left out
