import StoneDD.B3.Part1

-- DD-A7

/-- Counted from 1. -/
abbrev Pos := { n : Nat // n ≥ 1 }

/-- One consultation: watcher#1.watching[1] -/
structure ConsultationName where
  plannerWord  : Word   -- the word the planner is addressed under
  plannerTask  : Pos    -- the planner's tasks, counted from 1 across the job
  workcellWord : Word   -- the planner's workcell
  consultation : Pos    -- counted from 1 within each task of the workcell
                        -- the planner is addressed to

/-- One task of the planner's workcell within a consultation:
    watcher#1.watching[1]#2, and a machine in it: watcher#1.watching[1]#2.watch -/
structure ConsultationTask where
  within       : ConsultationName
  workcellTask : Pos         -- 1 in each consultation; each rework a further task
  below        : List Word   -- instances within the planner's workcell

/-- The planner's task and its workcell's bracket, with no # on the workcell's segment (§54). -/
def ConsultationName.written (word : Word → String) (c : ConsultationName) : String :=
  s!"{word c.plannerWord}#{c.plannerTask.val}.{word c.workcellWord}[{c.consultation.val}]"

/-- The tasks of the planner's workcell in one consultation run 1, 2, 3, … with none skipped (§11). -/
def CountedFromOne (tasks : List Pos) : Prop :=
  tasks.map (·.val) = (List.range tasks.length).map (· + 1)
