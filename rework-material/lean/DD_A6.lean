-- one entry of a production plan's #:resident-planners, as far as these
-- features constrain it; Address and the entry's written form are external

opaque Word : Type          -- external
opaque Address : Type       -- external
opaque ProcessPlan : Type   -- external
-- ResidentPlanner and FormsAbove are DD-A1's.

/-- What an address reaches in a process plan. -/
inductive Reached where
  | workstation
  | routedWorkcell         -- a workcell whose routing the process plan writes
  | structuredLlmMachine
  | llmInspector

axiom ProcessPlan.reaches : ProcessPlan → Address → Option Reached      -- external
axiom ProcessPlan.withinCombinator : ProcessPlan → Address → Prop       -- external: within a map, filter, reduce or loop
axiom ProcessPlan.fillsARole : ProcessPlan → Address → Prop             -- external: fills another workstation's role

/-- An address a resident planner may be addressed to, in one process plan. -/
structure PlannerAddressee (plan : ProcessPlan) (a : Address) : Prop where
  workstationOrRoutedWorkcell :
    plan.reaches a = some Reached.workstation ∨ plan.reaches a = some Reached.routedWorkcell   -- fhqm §5, 04jd §15
  outsideEveryCombinator : ¬ plan.withinCombinator a                                           -- fhqm §4
  fillsNoRole : ¬ plan.fillsARole a                                                            -- 04jd §14

structure ResidentPlannerAddressing (above : FormsAbove) (plan : ProcessPlan) where
  addressedTo : Address
  planner     : ResidentPlanner above
  under       : Word                                -- the word it is addressed under (#:as, or its own)
  addressee   : PlannerAddressee plan addressedTo

/-- fhqm §70: the addressing must go on holding under a revised plan. -/
def ResidentPlannerAddressing.holdsUnder {above : FormsAbove} {plan : ProcessPlan}
    (r : ResidentPlannerAddressing above plan) (revised : ProcessPlan) : Prop :=
  PlannerAddressee revised r.addressedTo
