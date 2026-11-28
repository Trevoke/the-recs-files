import StoneDD.B7.Part1
import StoneDD.C5

-- DD-B7, part 2 of 2: where the release entry stands among the entries its release appends.

/-- It is the first entry its release appends. -/
def ReleaseEntryFirst (appendedByRelease : List Entry) : Prop :=
  ∃ e rest, appendedByRelease = Entry.release e :: rest
