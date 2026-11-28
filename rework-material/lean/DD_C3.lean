opaque Name : Type          -- external
opaque Address : Type       -- external
opaque TaskAddress : Type   -- external
opaque TaskId : Type        -- external
opaque JobId : Type         -- external
-- Reading is DD-C2's.

/-- What is totalled: one machine's one task, or one workcell with every task
    within it together. -/
inductive Totalled where
  | ofMachine (machine : Name) (address : TaskAddress) (taskId : TaskId)   -- keys: machine, address, task-id
  | ofWorkcell (workcell : Name) (address : Address)                       -- keys: workcell, address

/-- Present only within a resident planner's workcell. -/
structure WithinPlanner where
  planner        : Name      -- key: planner
  plannerAddress : Address   -- key: planner-address ; from the planner's word down, e.g. watcher.watching
                             -- and then `address` is that of the workcell the planner is addressed to

structure RunningTotal where
  job      : JobId                  -- key: job
  totalled : Totalled
  within   : Option WithinPlanner
  reading  : Reading                -- the twelve keys of DD-C2, flat in the same object

def Totalled.isMachine : Totalled → Bool
  | .ofMachine .. => true
  | .ofWorkcell .. => false
