opaque Goal : Type                -- external
opaque ResultEntry : Type         -- external
opaque RunningTotal : Type        -- external (DD-C3)
opaque RefusedReviseEntry : Type  -- external (DD-C5)
opaque MachineInstance : Type     -- external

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
