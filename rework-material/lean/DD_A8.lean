opaque JobTree : Type   -- external
-- WellFormedRevise is DD-A4's.

/-- The five stages of the check, in their order (§24). -/
inductive Stage where
  | theReviseItself                           -- DD-A4
  | againstTheJobsTree                        -- the job's tree at the active revision
  | loadingTheRevisedPlan
  | processPlanValidator
  | againstRevisionProductionPlanAndJournal   -- and DD-A6
  deriving DecidableEq

def Stage.order : Stage → Nat
  | .theReviseItself => 1
  | .againstTheJobsTree => 2
  | .loadingTheRevisedPlan => 3
  | .processPlanValidator => 4
  | .againstRevisionProductionPlanAndJournal => 5

structure Failure where
  stage   : Stage
  message : String
  oneLine : message.contains '\n' = false   -- one message to a line (§38)

structure ReviseRefusal where
  failures     : List Failure
  someFailure  : failures ≠ []
  inStageOrder : failures.Pairwise (fun a b => a.stage.order ≤ b.stage.order)   -- §38

/-- The refusal's text: one message to a line. -/
def ReviseRefusal.text (r : ReviseRefusal) : String :=
  "\n".intercalate (r.failures.map (·.message))

inductive CheckedRevise (tree : JobTree) where
  | accepted (revise : WellFormedRevise tree)
  | refused (refusal : ReviseRefusal)
