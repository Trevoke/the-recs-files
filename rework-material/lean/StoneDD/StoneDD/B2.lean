import StoneDD.B2.Part1
import StoneDD.B3
import StoneDD.B1.Part2
import StoneDD.B4

-- DD-B2, part 2 of 2: what reaches a workcell, and what makes a production plan valid for its facility.

open Classical in
/-- The allocations addressed to the workcell `a` reaches, however each wrote it. -/
noncomputable def ProductionPlan.allocatedAt (p : ProductionPlan) (a : Address) : List Allocation :=
  (p.allocations.filter (fun x => p.reach x.workcell = p.reach a)).map (·.item)

open Classical in
/-- The max reworks that reach what `a` reaches. -/
noncomputable def ProductionPlan.maxReworksAt (p : ProductionPlan) (a : Address) : List MaxRework :=
  (p.maxReworks.filter (fun x => p.reach x.workcell = p.reach a)).map (·.item)

axiom EveryCapabilityAllocated : ProductionPlan → Prop   -- external: BR-B10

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
