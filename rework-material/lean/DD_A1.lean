-- written form: (define-resident-planner <word> <workcell>)

opaque Word : Type       -- external
opaque Name : Type       -- external
opaque Workcell : Type   -- external
axiom Workcell.results : Workcell → Nat         -- external: how many results the workcell reports
axiom Workcell.applied : Workcell → List Name   -- external: the names the workcell is written from

/-- What a form above defines under a name. -/
inductive Defined where
  | machine
  | workstation
  | workcell (w : Workcell)

/-- The forms above the resident planner: what each name is defined as, if anything. -/
abbrev FormsAbove := Name → Option Defined

/-- The planner's position: a workcell named, or written in place. -/
inductive WorkcellRef (above : FormsAbove) where
  | named (name : Name) (w : Workcell)
      (definedAbove : above name = some (Defined.workcell w))   -- §64, and §3 for a name that is a machine
  | writtenInPlace (w : Workcell)

def WorkcellRef.resolve {above : FormsAbove} : WorkcellRef above → Workcell
  | .named _ w _ => w
  | .writtenInPlace w => w

structure ResidentPlanner (above : FormsAbove) where
  word : Word
  workcell : WorkcellRef above   -- exactly one: a single field, no list, no keyword (§2, §58)
  reportsOneResult : workcell.resolve.results = 1                                     -- §3
  writtenFromDefined : ∀ n ∈ workcell.resolve.applied, (above n).isSome = true        -- §1, §65
