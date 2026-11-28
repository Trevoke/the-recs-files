-- Every entry names its kind in its `entry` field (fsw5 §9).
-- A field marked (key?) has no JSON key given by these features.

opaque Name : Type          -- external
opaque Address : Type       -- external
opaque TaskAddress : Type   -- external
opaque TaskId : Type        -- external
opaque JobId : Type         -- external
opaque UTCTime : Type       -- external
opaque Json : Type          -- external
opaque Result : Type        -- external
opaque Spend : Type         -- external
axiom Number : Type         -- external
-- Meter is DD-C1's.

/-- Where a task-made entry was made (fsw5 §19, §20, §23). -/
inductive MadeBy where
  | inPlan (taskId : TaskId) (address : TaskAddress)   -- its task address under the active revision at writing
  | inPlanner (taskId : TaskId)
      (planner : Name)                 -- the resident planner's name
      (address : Address)              -- the workcell the planner is addressed to, in place of a task's
      (plannerAddress : TaskAddress)   -- key: planner-address ; from the planner's word down

inductive ServedBy where
  | llmClient (name : Name)
  | device (name : Name)

/-- Counts from 1 whenever the machine starts over and at each rework attempt. -/
abbrev CycleNumber := { n : Nat // n ≥ 1 }

/-- Where a failure began. -/
inductive FailedAt where
  | task (madeBy : MadeBy)                                 -- hvf9 §5
  | combinator (workcell : Address) (combinator : String)  -- (keys?) hvf9 §6: its kind and what it works over

inductive Entry where
  | cost (madeBy : MadeBy)
      (spent : Spend)             -- (key?) what one call spent
      (served : ServedBy)         -- (key?) the LLM client or the device
      (pool : Name)               -- (key?) the pool that served it
  | cycle (madeBy : MadeBy)
      (stateDelta : Json)         -- (key?) the machine's state delta at its checkpoint
      (result : Option Result)    -- where the cycle produced one
      (number : CycleNumber)      -- (key?)
  | result (madeBy : MadeBy)
      (result : Result)           -- what a machine or a workcell reported
      (inst : Name)               -- key: instance ; the word its definition gave it
      (read : List TaskId)        -- (key?) the task id of each task whose parts it read
  | fault (madeBy : MadeBy)       -- at the machine's task address (j0rp §2)
      (raised : Json)             -- (key?) what the machine raised instead of reporting a result
  | halt (madeBy : MadeBy)
  | fail (began : FailedAt)
      (failure : Json)            -- (key?)
      (machine : Option Name)     -- key: machine ; null where no machine reported the failure
      (reported : Option Json)    -- (key?) the failure that machine reported, where one did
      (reportedByAMachine : reported ≠ none → machine ≠ none)
      (read : List TaskId)        -- (key?)
  | breach
      (workcell : Address)        -- key: workcell ; as the production plan wrote it
      (meter : Meter)             -- (key?)
      (reading : Number)          -- (key?) the reading that breached
      (ofPlanner : Option (Name × Address))   -- keys: planner, address ; where the interlock is addressed to a resident planner
  | hold (job : JobId) (timestamp : UTCTime)
      (workcell : Name)           -- key: workcell ; the word of the process plan's outermost workcell
  | refusedRevise
      (revision : Nat)            -- (key?) the revision the revise was checked against
      (refusal : String)          -- (key?) the refusal's text
      (modules : Json)            -- (key?) the modules the revise carried
      (reason : Option String)    -- (key?) the revision reason it carried; null where none
  | edge (fromTask : TaskId) (toTask : TaskId)   -- keys: from, to ; and nothing else
  | release | revision | assess                                             -- external
  | guardianMessage | guardianMessageDelivered | guardianMessageNotDelivered -- external

/-- The task that made the entry, for the six kinds fsw5 §23 names. -/
def Entry.madeBy? : Entry → Option MadeBy
  | .cost m _ _ _ => some m
  | .cycle m _ _ _ => some m
  | .result m _ _ _ => some m
  | .fault m _ => some m
  | .halt m => some m
  | .fail (FailedAt.task m) _ _ _ _ _ => some m
  | _ => none

/-- The kinds Stone publishes. -/
def Entry.published : Entry → Bool
  | .cost .. | .cycle .. | .result .. | .fault .. | .refusedRevise .. => true
  | .assess | .guardianMessage | .guardianMessageDelivered | .guardianMessageNotDelivered => true
  | _ => false

-- A task id is one task's across every entry, and no other task's: a property
-- of a whole job log, and Task is not a type here.
