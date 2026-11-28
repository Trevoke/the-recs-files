import StoneDD.B1.Part2
import StoneDD.B4

-- DD-B1, part 3 of 3: what makes a facility valid, and its module.

structure Facility.Valid (f : Facility) : Prop where
  eachResourceNamedOnce : f.resourceNames.Nodup
  drawsOnDeclaredPool   : ∀ c ∈ f.llmClients, ∀ p, c.pool = some p → p ∈ f.pools.map (·.name)
  authIsDeclaredSecret  : ∀ c ∈ f.llmClients, ∀ s, c.auth = some s → s ∈ f.secrets.map (·.name)
  plannerAllocations    : ∀ d, f.residentPlanner = some d → PlannerAllocationsValid f d.allocations   -- DD-B4

/-- The facility's module, in the order it is written. A facility holds values, so each name
    it writes under #:resident-planner and #:production-plans must resolve, above the
    facility, to a value of the slot's kind. -/
inductive Defined where
  | processPlan     (p : ProcessPlan)
  | productionPlan  (p : ProductionPlan)
  | residentPlanner (r : AnyResidentPlanner)
  | facility        (f : Facility)
  | somethingElse                         -- screen-machine, a machine

structure Definition where
  name  : Name
  value : Defined

abbrev Module := List Definition

/-- `n` is defined in `m` above the form at position `i`. -/
def Module.definedAbove (m : Module) (i : Nat) (n : Name) : Prop :=
  ∃ d ∈ m.take i, d.name = n
