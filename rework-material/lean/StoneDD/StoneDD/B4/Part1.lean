import StoneDD.B1.Part1

-- DD-B4, part 1 of 2: the allocation's shape. DD-B2's ProductionPlan and DD-B1's Facility hold allocations, so it comes first.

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
