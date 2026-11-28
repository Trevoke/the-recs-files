/-- Each allocation, max rework, interlock and resident planner is written
    with the workcell it is addressed to first.  [candidate] helper name -/
structure Addressed (α : Type) where
  workcell : Address          -- DD-B3: the whole address
  item     : α

structure ProductionPlan where
  name             : Name
  processPlan      : ProcessPlan                         -- #:process-plan, exactly one (external)
  allocations      : List (Addressed Allocation)         -- #:allocation          (DD-B4)
  maxReworks       : List (Addressed MaxRework)          -- #:max-rework          (DD-B5) may be left out
  interlocks       : List (Addressed Interlock)          -- #:interlocks          (external) may be left out
  subscribers      : List Subscriber                     -- #:subscribers         (external) may be left out
  residentPlanners : List (Addressed PlannerPlacement)   -- #:resident-planners   (external) may be left out
  maxRevises       : List MaxRevise                      -- #:max-revise          (external) may be left out

/-- The allocations addressed to the workcell `a` reaches, however each wrote it. -/
def ProductionPlan.allocatedAt (p : ProductionPlan) (a : Address) : List Allocation :=
  (p.allocations.filter (fun x => p.reach x.workcell = p.reach a)).map (·.item)

/-- The max reworks that reach what `a` reaches. -/
def ProductionPlan.maxReworksAt (p : ProductionPlan) (a : Address) : List MaxRework :=
  (p.maxReworks.filter (fun x => p.reach x.workcell = p.reach a)).map (·.item)

/-- `f` is the facility whose module the production plan is written in. -/
structure ProductionPlan.Valid (f : Facility) (p : ProductionPlan) : Prop where
  namesDeclaredResources   : ∀ x ∈ p.allocations, x.item.In f                              -- DD-B4
  addressesDeclaredPlanner : ∀ x ∈ p.residentPlanners,
                               ∃ d, f.residentPlanner = some d ∧ x.item.planner = d.planner
  oneAllocationToAName     : ∀ a, ((p.allocatedAt a).map (·.declares)).Nodup               -- per capability, per device
  oneMaxReworkToAWorkcell  : ∀ a, (p.maxReworksAt a).length ≤ 1
  allocationsReach         : ∀ x ∈ p.allocations,      p.ReachesWorkcellOfPlan x.workcell   -- DD-B3
  plannersReach            : ∀ x ∈ p.residentPlanners, p.ReachesWorkcellOfPlan x.workcell
  maxReworksReach          : ∀ x ∈ p.maxReworks,       p.Reaches x.workcell
  interlocksReach          : ∀ x ∈ p.interlocks,       p.Reaches x.workcell
  everyCapabilityAllocated : EveryCapabilityAllocated p                                    -- BR-B10