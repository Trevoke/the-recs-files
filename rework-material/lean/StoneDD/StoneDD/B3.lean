import StoneDD.External
import StoneDD.B3.Part1
import StoneDD.B2.Part1

-- DD-B3, part 2 of 2: what a production plan's address must be and may reach.

axiom ProcessPlan.outermostWord : ProcessPlan → Word        -- external: the word of the process plan's outermost workcell; left abstract
axiom ProductionPlan.plannerWords : ProductionPlan → List Word   -- external: the words the production plan gives its resident planners; left abstract

/-- Whole: from the word of the process plan's outermost workcell down,
    or from the word the production plan gives a resident planner down. -/
def ProductionPlan.Whole (p : ProductionPlan) (a : Address) : Prop :=
  a.first = p.processPlan.outermostWord ∨ a.first ∈ p.plannerWords

opaque Instance : Type   -- external

/-- What an address may reach. (Which instance, and which tasks: BR-B4 to BR-B7.) -/
inductive Reached where
  | workcellOfPlan    (i : Instance)             -- a workcell the process plan writes, a workstation,
                                                 -- a structured LLM machine or an LLM inspector
  | planner           (w : Word)                 -- the resident planner addressed under that word
  | workcellInPlanner (w : Word) (i : Instance)  -- an instance within that planner's workcell
  | nothing                                      -- a machine's word, a word Stone writes, or no instance at all

instance : Inhabited Reached := ⟨.nothing⟩

/-- Read off the process plan and the resident planners the production plan addresses. -/
opaque ProductionPlan.reach (p : ProductionPlan) (a : Address) : Reached

def ProductionPlan.Reaches (p : ProductionPlan) (a : Address) : Prop :=
  p.Whole a ∧ p.reach a ≠ .nothing

def ProductionPlan.ReachesWorkcellOfPlan (p : ProductionPlan) (a : Address) : Prop :=
  p.Whole a ∧ ∃ i, p.reach a = .workcellOfPlan i

/-- An address a production plan may write. -/
def WorkcellAddress (p : ProductionPlan) := { a : Address // p.Reaches a }
