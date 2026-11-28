/-- One word of an address. It holds no dot; an element, pass or attempt in brackets
    (triage.screen-work[143]) is no word. -/
structure Word where
  text       : String
  nonEmpty   : text ≠ ""
  noDot      : '.' ∉ text.toList
  noBracket  : '[' ∉ text.toList ∧ ']' ∉ text.toList
deriving DecidableEq

/-- Outermost first; written joined by dots: triage.screen-work.cited -/
structure Address where
  words    : List Word
  nonEmpty : words ≠ []

def Address.first (a : Address) : Word := a.words.head a.nonEmpty

/-- Whole: from the word of the process plan's outermost workcell down,
    or from the word the production plan gives a resident planner down. -/
def ProductionPlan.Whole (p : ProductionPlan) (a : Address) : Prop :=
  a.first = p.processPlan.outermostWord ∨ a.first ∈ p.plannerWords

/-- What an address may reach. (Which instance, and which tasks: BR-B4 to BR-B7.) -/
inductive Reached where
  | workcellOfPlan    (i : Instance)             -- a workcell the process plan writes, a workstation,
                                                 -- a structured LLM machine or an LLM inspector
  | planner           (w : Word)                 -- the resident planner addressed under that word
  | workcellInPlanner (w : Word) (i : Instance)  -- an instance within that planner's workcell
  | nothing                                      -- a machine's word, a word Stone writes, or no instance at all

/-- Read off the process plan and the resident planners the production plan addresses. -/
opaque ProductionPlan.reach (p : ProductionPlan) (a : Address) : Reached

def ProductionPlan.Reaches (p : ProductionPlan) (a : Address) : Prop :=
  p.Whole a ∧ p.reach a ≠ .nothing

def ProductionPlan.ReachesWorkcellOfPlan (p : ProductionPlan) (a : Address) : Prop :=
  p.Whole a ∧ ∃ i, p.reach a = .workcellOfPlan i

/-- An address a production plan may write. -/
def WorkcellAddress (p : ProductionPlan) := { a : Address // p.Reaches a }