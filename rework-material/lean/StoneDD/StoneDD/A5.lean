import StoneDD.C3
import StoneDD.C5

-- DD-A5

opaque Goal : Type                -- external
opaque MachineInstance : Type     -- external

/-- A result entry: an entry of DD-C5's `result` kind. -/
abbrev ResultEntry := { e : Entry // ∃ madeBy result inst read, e = Entry.result madeBy result inst read }

/-- A refused-revise entry: an entry of DD-C5's `refusedRevise` kind. -/
abbrev RefusedReviseEntry :=
  { e : Entry // ∃ revision refusal modules reason, e = Entry.refusedRevise revision refusal modules reason }

/-- The four names Stone gives a machine within a planner's workcell. -/
inductive ConsultationRead where
  | stoneGoal             -- stone-goal
  | stoneAsBuilt          -- stone-as-built
  | stoneRunningTotals    -- stone-running-totals
  | stoneRefusedRevises   -- stone-refused-revises

/-- What each name is given as. -/
structure ConsultationReads where
  stoneGoal           : Goal                      -- §12
  stoneAsBuilt        : List ResultEntry          -- §13; in the order journalled
  stoneRunningTotals  : List RunningTotal         -- §14
  stoneRefusedRevises : List RefusedReviseEntry   -- §15; in the order journalled

axiom MachineInstance.reads : MachineInstance → List ConsultationRead   -- external: the names it reads
axiom MachineInstance.withinPlannerWorkcell : MachineInstance → Prop    -- external: a resident planner's workcell encloses it

/-- Only a machine a resident planner's workcell encloses reads them (§16). -/
abbrev ReadsRightly :=
  { m : MachineInstance // m.reads ≠ [] → m.withinPlannerWorkcell }
