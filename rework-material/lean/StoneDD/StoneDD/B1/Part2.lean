import StoneDD.B1.Part1
import StoneDD.B2.Part1

-- DD-B1, part 2 of 3: the facility. DD-B4's Allocation.In needs it before Facility.Valid can be stated.

/-- The resident planner a facility declares, with the allocations the facility writes for it.
    Written: (watcher #:allocation [(capability strong-reasoning sonnet #:fallback opus)]) -/
structure PlannerDeclaration where
  planner     : AnyResidentPlanner     -- DD-A1's ResidentPlanner, under the forms above it (DD-B2 part 1)
  allocations : List Allocation        -- DD-B4, each written without a workcell

structure Facility where
  name            : Name
  llmClients      : List LLMClient              -- may be left out
  pools           : List Pool                   -- may be left out
  secrets         : List Secret                 -- may be left out
  residentPlanner : Option PlannerDeclaration   -- #:resident-planner; one, or left out
  productionPlans : List ProductionPlan         -- #:production-plans; may be left out (DD-B2)

def Facility.resourceNames (f : Facility) : List Name :=
  f.llmClients.map (·.name) ++ f.pools.map (·.name) ++ f.secrets.map (·.name)
