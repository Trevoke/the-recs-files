opaque JobId : Type            -- external
opaque UTCTime : Type          -- external
opaque PlanSourceTree : Type   -- external: one complete tree of the process plan's source text
opaque Entry : Type            -- DD-C5
axiom Entry.read : String → Option Entry   -- external: the entry a line holds, where it is
                                           -- one JSON object Stone wrote as an entry
axiom JobId.written : JobId → String       -- external
axiom UTCTime.stamp : UTCTime → String     -- external: YYYYMMDD "T" HHMMSS "Z"

/-- One line of a job log. -/
inductive Line where
  | valid (entry : Entry)
  | invalid (text : String) (notAnEntry : Entry.read text = none)   -- an invalid entry

def Line.isValid : Line → Bool
  | .valid _ => true
  | .invalid _ _ => false

/-- A job log: entries one to a line; only the last line may be an invalid entry (§7). -/
structure JobLog where
  lines : List Line
  onlyLastMayBeInvalid : ∀ l ∈ lines.dropLast, l.isValid = true

structure JobDirectory where
  jobId     : JobId
  openedAt  : UTCTime                -- when the release that began the job opened its journal
  jobLog    : JobLog                 -- log.jsonl
  revisions : List PlanSourceTree    -- one tree per revision, revision 0 first
  revisionZeroIncluded : revisions ≠ []   -- §8

/-- The directory's name: <job id> "-" <openedAt> (§1). -/
noncomputable def JobDirectory.name (d : JobDirectory) : String :=
  s!"{d.jobId.written}-{d.openedAt.stamp}"

/-- The journals directory [candidate]: at most one directory names a job (§2). -/
structure JournalsDirectory where
  directories : List JobDirectory
  oneDirectoryToAJob : (directories.map (·.jobId)).Nodup

-- At most one release holds a job's journal open at a time: a property of the
-- open journal over time, not of the directory.
