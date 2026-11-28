import StoneDD.External
import StoneDD.B1.Part1
import StoneDD.B3.Part1
import StoneDD.B7.Part1

-- DD-B8

inductive RevisionAuthor where
  /-- revision 0, and the revision a release makes -/
  | release
  /-- an accepted revise: the resident planner, and the workcell it is addressed to -/
  | residentPlanner (planner : Word) (addressedTo : Address)

opaque Tree : Type           -- external: the tree a revision wrote
opaque RevisionDiff : Type   -- external: F-20261125-rh36
axiom RevisionDiff.EveryInstanceNewWorkAddedByTheRevision : RevisionDiff → Prop   -- external: it lists every instance as new work added by the revision

structure RevisionEntry where
  tree            : Tree                      -- the tree the revision wrote
  planModule      : System.FilePath           -- the process plan's module
  planBinding     : Name                      -- and binding
  revisionNumber  : RevisionNumber            -- the job's new revision number
  author          : RevisionAuthor
  revisionReason  : String
  modulesReplaced : List System.FilePath      -- plan.rkt
  revisionDiff    : RevisionDiff              -- external: F-20261125-rh36
  /-- its matching: from the address of each instance of the revised plan matched to a task
      the journal holds, to the task ids of the tasks matched to it, a task the revision
      moved among them -/
  tasksMatchedToInstances : List (Address × List TaskId)
  /-- an address appears once, and only with a task matched to it -/
  matchingKeysOnce  : (tasksMatchedToInstances.map (·.1)).Nodup
  matchingNonEmpty  : ∀ m ∈ tasksMatchedToInstances, m.2 ≠ []
  /-- revision 0, appended when a release that begins a job validates -/
  revisionZero :
    revisionNumber = 0 →
      author = .release ∧
      revisionReason = "initial release" ∧
      modulesReplaced = [] ∧
      tasksMatchedToInstances = [] ∧
      revisionDiff.EveryInstanceNewWorkAddedByTheRevision
