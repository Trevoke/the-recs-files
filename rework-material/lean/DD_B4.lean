/-- What a machine declares it needs of the model it calls, as a name:
    cheap-screening, strong-extraction, strong-reasoning. -/
structure Capability where
  name : Name
deriving DecidableEq

/-- The allocation's fallback: the LLM clients #:fallback names, in their order.
    [candidate]: no ubiquitous-language term. -/
structure Fallback where
  clients  : List Name
  nonEmpty : clients ≠ []

inductive Allocation where
  /-- written (capability cheap-screening llama haiku) -/
  | forCapability
      (capability : Capability)
      (clients    : List Name)            -- the LLM clients that serve it, in the order written
      (nonEmpty   : clients ≠ [])
      (fallback   : Option Fallback)      -- #:fallback, after the clients, at most once
  /-- written (device fetch-pdf anthropic) -/
  | forDevice
      (device : Name)
      (pool   : Name)                     -- "an allocation declaring a device draws on one pool"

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

/-- The allocations a facility writes for its resident planner (DD-B1). -/
structure PlannerAllocationsValid (f : Facility) (as : List Allocation) : Prop where
  namesDeclaredResources    : ∀ a ∈ as, a.In f
  oneAllocationToACapability : (as.map (·.declares)).Nodup
  everyCapabilityAllocated  : EveryPlannerCapabilityAllocated f as      -- BR-B10