-- DD-B5, part 1 of 2: the number. DD-B2's ProductionPlan holds max reworks, so it comes first.

/-- How many times the workcell it is addressed to may be started again at one operation:
    a whole number from 0. 1.5 is none. -/
abbrev MaxRework := { n : Nat // n ≥ 0 }
