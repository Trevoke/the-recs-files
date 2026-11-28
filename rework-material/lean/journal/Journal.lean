--@@ DD-J1
-- External types: opaque here, each another record's.
opaque JobId : Type            -- job id, as the release names it
opaque TaskId : Type           -- UL Task id: a UUID v4, one task's across the job log
opaque TaskAddress : Type      -- UL Task address, written as its text: "triage#1.screen-work[2]#1.screen"
opaque Address : Type          -- UL Address of an instance, written as its text: "triage.investigate"
opaque Name : Type             -- a word of the plan or the facility, written as a JSON string
opaque Json : Type             -- any JSON value (F-20261105-ek9p)
opaque Timestamp : Type        -- UTC to the second, "YYYY-MM-DDTHH:MM:SSZ"

/-- A number Stone counts: an exact integer is written bare; any other real is
    written as {"$num": its text}, e.g. {"$num":"1/3"}. -/
inductive Quantity where
  | whole (n : Int)
  | exact (text : String)

/-- Every entry but an edge entry opens with the job and the time it was written. -/
structure Stamp where
  job : JobId
  timestamp : Timestamp

/-- A result: its type ("success", "failure", or a match-on's word) and its part. -/
structure Result where
  type : Name
  part : Json

/-- Counted from 1. -/
abbrev Ordinal := { n : Nat // n ≥ 1 }

/-- One item of a task's inputs (F-20261121-xjer): the task id of a task whose part
    it read (null where a position reads none), or a place it stands within. -/
inductive Input where
  | read (task : Option TaskId)                                  -- "<task id>" or null
  | element (n : Ordinal)                                        -- {"element": n}
  | pass (n : Ordinal)                                           -- {"pass": n}
  | attempt (n : Ordinal) (primary : Option TaskId)              -- {"attempt": n, "primary": id?}
  | task (n : Ordinal)                                           -- {"task": n}
  | consultation (n : Ordinal)                                   -- {"consultation": n}

/-- Where a task-made entry was made. -/
inductive MadeAt where
  /-- "address": the task's task address under the active revision. -/
  | plan (address : TaskAddress)
  /-- Within a resident planner's workcell: "address" is the workcell the planner
      is addressed to, "planner" its name, "planner-address" the task address
      from the planner's word down. -/
  | planner (address : Address) (planner : Name) (plannerAddress : TaskAddress)

/-- What only a task's first work entry carries: "inputs", and "allocation":
    "fallback" where it began under its allocation's fallback. Both keys are
    absent from every later entry of the task. -/
structure FirstWork where
  inputs : List Input
  underFallback : Bool

--@@ DD-J2
/-- "entry":"release" -/
structure ReleaseEntry where
  stamp : Stamp
  revision : Nat                        -- the active revision at the release
  racketVersion : String                -- "racket-version"
  stoneVersion : String                 -- "stone-version"
  /-- "production-plan": each form as the production plan writes it, as text. -/
  allocation : List String              -- "(triage.screen (capability cheap-screening haiku))"
  maxRework : List String               -- "max-rework": "(triage.screen 1)"
  interlocks : List String              -- "(triage tokens 400000)"
  residentPlanners : List String        -- "resident-planners"

--@@ DD-J3
/-- Who wrote a revision. -/
inductive RevisionAuthor where
  | release                                        -- "author":"release", no "address" key
  | planner (planner : Name) (address : Address)   -- "author": the planner's name; "address": its workcell

/-- "entry":"revision" -/
structure RevisionEntry where
  stamp : Stamp
  revision : Nat                        -- the job's new revision number
  tree : String                         -- "source/<revision + 1>", in the job's directory
  planModule : String                   -- "module": the process plan's module path
  binding : String                      -- the process plan's binding
  author : RevisionAuthor
  reason : String                       -- the revision reason; "initial release" at revision 0
  modules : List String                 -- the modules it replaced, sorted; [] at revision 0
  /-- "tasks-matched-to-instances": address → task ids; {} at revision 0. -/
  matching : List (Address × List TaskId)
  revisionDiff : List String            -- "revision-diff": one line per instance

--@@ DD-J4
/-- "entry":"cost": one call, at the call that spent it. -/
structure CostEntry where
  stamp : Stamp
  taskId : TaskId                       -- "task-id"
  madeAt : MadeAt
  machine : Option Name                 -- false (null within a planner) where none
  device : Option Name                  -- false where the call was a model call
  llmClient : Option Name               -- "llm-client"; false where a device call
  pool : Option Name                    -- false where none served it
  tokens : Option Quantity              -- false for an unreported call
  label : Option String                 -- null where none

--@@ DD-J5
/-- "entry":"cycle": a machine's checkpoint. -/
structure CycleEntry where
  stamp : Stamp
  taskId : TaskId
  madeAt : MadeAt
  machine : Option Name                 -- null only within a planner, where none
  revision : Nat                        -- the revision it ran under
  number : Ordinal                      -- from 1 at each start-over and rework attempt
  delta : Json                          -- the machine's state delta
  label : Option String
  result : Option Result                -- key present only where the cycle produced one
  first : Option FirstWork              -- present only on the task's first work entry

--@@ DD-J6
/-- What a result entry reports: one result, or a workcell's list of them. -/
inductive Reported where
  | one (r : Result)
  | several (rs : List Result)

/-- "entry":"result" -/
structure ResultEntry where
  stamp : Stamp
  taskId : Option TaskId                -- null where no task made it
  madeAt : MadeAt
  inst : Option Name                    -- "instance": the word its definition gave it
  revision : Nat
  result : Reported
  inputs : List Input                   -- always written; [] where it read nothing
  label : Option String

--@@ DD-J7
/-- "entry":"fault": what a machine raised instead of reporting a result. -/
structure FaultEntry where
  stamp : Stamp
  taskId : TaskId
  madeAt : MadeAt
  machine : Option Name
  revision : Nat
  raised : String                       -- the machine fault's message
  label : Option String
  first : Option FirstWork

--@@ DD-J8
/-- "entry":"halt": a machine stopped at a checkpoint without a result. -/
structure HaltEntry where
  stamp : Stamp
  taskId : TaskId
  madeAt : MadeAt
  machine : Option Name
  revision : Nat
  number : Ordinal                      -- the cycle it halted at
  label : Option String
  first : Option FirstWork

--@@ DD-J9
/-- "reported": the failure the machine that failed reported. -/
structure ReportedFailure where
  address : TaskAddress
  machine : Option Name
  result : Result
  inputs : List Input

/-- Where a fail entry was made. -/
inductive FailedAt where
  /-- "workcell": the outermost workcell's word; "address": the task address where
      the failure began; "machine" and "label" present. -/
  | plan (workcell : Name) (address : TaskAddress) (machine : Option Name) (label : Option String)
  /-- No "workcell", "machine" or "label" key. -/
  | planner (address : Address) (planner : Name) (plannerAddress : TaskAddress)

/-- "entry":"fail" -/
structure FailEntry where
  stamp : Stamp
  at_ : FailedAt
  taskId : Option TaskId                -- null where no machine failed
  revision : Nat
  failure : Result                      -- "result": the failure
  inputs : List Input                   -- the task ids of the tasks whose parts it read
  reported : Option ReportedFailure     -- null where no machine failed
  /-- A task id, a reported failure and, outside a planner, a machine come together. -/
  oneFailingMachine : taskId.isSome = reported.isSome
  machineWithIt : ∀ w a m l, at_ = .plan w a m l → m.isSome = reported.isSome

--@@ DD-J10
/-- "entry":"breach" -/
structure BreachEntry where
  stamp : Stamp
  workcell : Name                       -- the interlock's workcell as the production plan wrote it
  meter : Name                          -- "tokens" or "revisions"
  reading : Quantity                    -- the meter's reading at the workcell
  unreported : Nat                      -- the unreported calls counted there

--@@ DD-J11
/-- "entry":"hold" -/
structure HoldEntry where
  stamp : Stamp
  workcell : Name                       -- the word of the process plan's outermost workcell

--@@ DD-J12
/-- "entry":"edge": exactly these two keys. -/
structure EdgeEntry where
  fromTask : TaskId                     -- "from": the task that starts
  toTask : TaskId                       -- "to": a task its routing put it after

--@@ DD-J13
/-- "entry":"assess": a consultation ended with no revise. -/
structure AssessEntry where
  stamp : Stamp
  address : Address                     -- the workcell the planner is addressed to
  planner : Name
  revision : Nat

--@@ DD-J14
/-- One module a revise carried. -/
structure CarriedModule where
  path : String
  source : String

/-- "entry":"refused-revise" -/
structure RefusedReviseEntry where
  stamp : Stamp
  address : Address
  planner : Name
  revision : Nat                        -- the active revision it was checked against
  refusal : String                      -- every failure found, one to a line
  modules : List CarriedModule
  reason : Json                         -- the revision reason as it arrived; null where none

--@@ DD-J15
/-- "entry":"guardian-message" -/
structure GuardianMessageEntry where
  stamp : Stamp
  identifier : String                   -- a UUID v4
  address : TaskAddress                 -- the task it reaches, with every mark that exists
  machine : Name
  text : String
  revision : Nat                        -- the active revision
  taskId : Option TaskId                -- key present only where it was addressed by task id

--@@ DD-J16
/-- "entry":"guardian-message-delivered" -/
structure GuardianMessageDeliveredEntry where
  stamp : Stamp
  identifier : String
  address : TaskAddress
  number : Ordinal                      -- the cycle that held it
  revision : Option Nat

--@@ DD-J17
inductive NotDeliveredReason where
  | revised | reachedNothing | workcellComplete   -- "revised", "reached-nothing", "workcell-complete"

/-- "entry":"guardian-message-not-delivered" -/
structure GuardianMessageNotDeliveredEntry where
  stamp : Stamp
  identifier : String
  reason : NotDeliveredReason
  revision : Option Nat

--@@ DD-J18
/-- An entry of a job log: one of sixteen kinds, named by its "entry" key. -/
inductive Entry where
  | release (e : ReleaseEntry)
  | revision (e : RevisionEntry)
  | cost (e : CostEntry)
  | cycle (e : CycleEntry)
  | result (e : ResultEntry)
  | fault (e : FaultEntry)
  | halt (e : HaltEntry)
  | fail (e : FailEntry)
  | breach (e : BreachEntry)
  | hold (e : HoldEntry)
  | edge (e : EdgeEntry)
  | assess (e : AssessEntry)
  | refusedRevise (e : RefusedReviseEntry)
  | guardianMessage (e : GuardianMessageEntry)
  | guardianMessageDelivered (e : GuardianMessageDeliveredEntry)
  | guardianMessageNotDelivered (e : GuardianMessageNotDeliveredEntry)

/-- The topic Stone publishes an entry on as it journals it, where it does. -/
def Entry.topic : Entry → Option String
  | .cost _ => some "stone-cost"
  | .cycle _ => some "stone-cycle"
  | .result _ => some "stone-result"
  | .fault _ => some "stone-fault"
  | .revision _ => some "stone-revision"
  | .assess _ => some "stone-assess"
  | .refusedRevise _ => some "stone-refused-revise"
  | .guardianMessage _ => some "stone-guardian-message"
  | .guardianMessageDelivered _ => some "stone-guardian-message-delivered"
  | .guardianMessageNotDelivered _ => some "stone-guardian-message-not-delivered"
  | _ => none

/-- A work entry (UL-20261121-rsjq). -/
def Entry.isWork : Entry → Bool
  | .cycle _ | .fault _ | .halt _ | .result _ => true
  | _ => false
