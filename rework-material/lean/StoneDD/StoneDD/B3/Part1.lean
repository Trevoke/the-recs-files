-- DD-B3, part 1 of 2: the word and the address. DD-B2's ProductionPlan holds addresses, so they come first.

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
