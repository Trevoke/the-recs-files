import StoneDD.B4.Part1
import StoneDD.B1.Part2

-- DD-B4, part 2 of 2: what an allocation declares, and how it fits a facility.

-- In a production plan an allocation is addressed:  Addressed Allocation  (DD-B2)
--   (triage.extraction (capability strong-extraction haiku #:fallback sonnet opus))
-- For a facility's resident planner it is written without a workcell (DD-B1):
--   (capability strong-reasoning sonnet #:fallback opus)

/-- What an allocation declares: a capability or a device, told apart though they share a name. -/
inductive Declared where
  | capability (c : Capability)
  | device     (d : Name)
deriving DecidableEq

def Allocation.declares : Allocation → Declared
  | .forCapability c _ _ _ => .capability c
  | .forDevice d _         => .device d

/-- The allocation names only resources the facility declares, each of the right kind. -/
def Allocation.In (a : Allocation) (f : Facility) : Prop :=
  match a with
  | .forCapability _ clients _ fallback =>
      (∀ n ∈ clients, n ∈ f.llmClients.map (·.name)) ∧
      (∀ fb, fallback = some fb → ∀ n ∈ fb.clients, n ∈ f.llmClients.map (·.name))
  | .forDevice _ pool => pool ∈ f.pools.map (·.name)

axiom EveryPlannerCapabilityAllocated : Facility → List Allocation → Prop   -- external: BR-B10

/-- The allocations a facility writes for its resident planner (DD-B1). -/
structure PlannerAllocationsValid (f : Facility) (allocations : List Allocation) : Prop where
  namesDeclaredResources    : ∀ a ∈ allocations, a.In f
  oneAllocationToACapability : (allocations.map (·.declares)).Nodup
  everyCapabilityAllocated  : EveryPlannerCapabilityAllocated f allocations     -- BR-B10
