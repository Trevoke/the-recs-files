import StoneDD.B1.Part1
import StoneDD.B3.Part1

-- DD-A1

-- written form: (define-resident-planner <word> <workcell>)

opaque Workcell : Type   -- external
axiom Workcell.results : Workcell → Nat         -- external: how many results the workcell reports
axiom Workcell.applied : Workcell → List Name   -- external: the names the workcell is written from

namespace A1
/-- What a form above defines under a name. -/
inductive Defined where
  | machine
  | workstation
  | workcell (w : Workcell)
end A1

/-- The forms above the resident planner: what each name is defined as, if anything. -/
abbrev FormsAbove := Name → Option A1.Defined

/-- The planner's position: a workcell named, or written in place. -/
inductive WorkcellRef (above : FormsAbove) where
  | named (name : Name) (w : Workcell)
      (definedAbove : above name = some (A1.Defined.workcell w))   -- §64, and §3 for a name that is a machine
  | writtenInPlace (w : Workcell)

def WorkcellRef.resolve {above : FormsAbove} : WorkcellRef above → Workcell
  | .named _ w _ => w
  | .writtenInPlace w => w

structure ResidentPlanner (above : FormsAbove) where
  word : Word
  workcell : WorkcellRef above   -- exactly one: a single field, no list, no keyword (§2, §58)
  reportsOneResult : workcell.resolve.results = 1                                     -- §3
  writtenFromDefined : ∀ n ∈ workcell.resolve.applied, (above n).isSome = true        -- §1, §65
