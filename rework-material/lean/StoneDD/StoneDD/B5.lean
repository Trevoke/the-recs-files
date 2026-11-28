import StoneDD.B5.Part1
import StoneDD.B2

-- DD-B5, part 2 of 2: one max rework to a workcell, and what it allows.

-- Written under #:max-rework, the workcell's whole address first:  Addressed MaxRework  (DD-B2)
--   #:max-rework
--   [(triage.extraction    4)
--    (triage.investigation 2)]

/-- Declared once for a workcell. -/
def ProductionPlan.OneMaxReworkToAWorkcell (p : ProductionPlan) : Prop :=
  ∀ a, (p.maxReworksAt a).length ≤ 1

/-- The max rework a workcell has: the one addressed to it, and 0 where none is (BR-B11). -/
noncomputable def ProductionPlan.maxReworkOf (p : ProductionPlan) (a : WorkcellAddress p) : MaxRework :=
  match p.maxReworksAt a.val with
  | m :: _ => m
  | []     => ⟨0, Nat.le_refl 0⟩

/-- A max rework of n allows n reworks: n + 1 tasks, and n + 1 more under the
    allocation's fallback where it names one (BR-B12, BR-B19). -/
def tasksAllowed (m : MaxRework) (namesFallback : Bool) : Nat :=
  if namesFallback then 2 * (m.val + 1) else m.val + 1
