-- DD-B1, part 1 of 3: the name and the three resources. DD-B4, DD-A1 and DD-C1 need Name before a facility can be written.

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
