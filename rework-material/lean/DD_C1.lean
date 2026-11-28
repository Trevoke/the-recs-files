opaque Name : Type      -- external
opaque Address : Type   -- external: the whole address of one workcell, or a resident planner's word
axiom Number : Type     -- external: "a number"; nothing narrower is required
axiom Number.lt : Number → Number → Prop
instance : LT Number := ⟨Number.lt⟩
-- Reading is DD-C2's.

inductive Meter where
  | tokens
  | revisions

structure Limit where
  value : Number

/-- A breach check is named, or written in place. Either way it is a procedure
    of the reading and the limit. -/
inductive BreachCheck where
  | named (name : Name)                             -- e.g. trusted-max-tokens
  | inPlace (procedure : Reading → Limit → Bool)    -- "a procedure written in place"

structure Interlock where
  workcell    : Address
  meter       : Meter
  limit       : Limit
  breachCheck : Option BreachCheck   -- none: the default breach check (§12)

/-- The meter's reading. -/
def Meter.reading : Meter → Reading → Number
  | .tokens, r => r.tokens
  | .revisions, r => r.revisions

/-- §12: the default breach check answers false once the meter's reading is
    greater than the limit. -/
def IsDefaultBreachCheck (m : Meter) (check : Reading → Limit → Bool) : Prop :=
  ∀ (r : Reading) (l : Limit), check r l = false ↔ l.value < m.reading r
