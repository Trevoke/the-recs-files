-- DD-A3

-- the part of the success of the planner's workcell

namespace A3
structure Module where
  path   : String   -- a path within the job's tree
  source : String   -- the source text that replaces the module there
end A3

structure ProposedRevision where
  modules : List A3.Module    -- as produced; DD-A4 says which Stone accepts
  reason  : Option String   -- what prompted the revise; none where it is missing
                            -- or not text: "a revise with no reason" (§20)

inductive PlannerAnswer where
  | ok                                              -- decision "ok", proposed_revision null
  | revise (proposedRevision : ProposedRevision)    -- decision "revise"
