/-- A name, written bare: haiku, anthropic, watcher, overnight. -/
structure Name where
  text : String
deriving DecidableEq

inductive Protocol where
  | openai | anthropic

structure LLMClient where
  name     : Name
  endpoint : String            -- #:endpoint  "an endpoint, as text"
  model    : String            -- #:model     "a model name, as text"
  protocol : Protocol          -- #:protocol  "a protocol, openai or anthropic"
  pool     : Option Name       -- #:pool      "a pool name"; none: its calls draw on no pool (BR-B2)
  auth     : Option Name       -- #:auth      "a secret name"

structure Pool where
  name          : Name
  maxConcurrent : { n : Nat // n > 0 }   -- #:max-concurrent "a concurrency budget, as a positive whole number"

/-- "Where a value is read from"; never the value, written as text.
    Its shape is not given by these requirements. -/
opaque SecretSource : Type

structure Secret where
  name   : Name
  source : SecretSource

/-- A resource is one of the three things a facility declares for its jobs to draw on. -/
inductive Resource where
  | llmClient (c : LLMClient)
  | pool      (p : Pool)
  | secret    (s : Secret)

/-- The resident planner a facility declares, with the allocations the facility writes for it.
    Written: (watcher #:allocation [(capability strong-reasoning sonnet #:fallback opus)]) -/
structure PlannerDeclaration where
  planner     : ResidentPlanner        -- external: agent A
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
  | residentPlanner (r : ResidentPlanner)
  | facility        (f : Facility)
  | somethingElse                         -- screen-machine, a machine

structure Definition where
  name  : Name
  value : Defined

abbrev Module := List Definition

/-- `n` is defined in `m` above the form at position `i`. -/
def Module.definedAbove (m : Module) (i : Nat) (n : Name) : Prop :=
  ∃ d ∈ m.take i, d.name = n