import StoneDD.B1

-- DD-B6

structure JobId where
  text : String                     -- "walk-1", "triage-1"
deriving DecidableEq

/-- #:revise-plan #t with #:revision-reason (external: F-20261113-n3x9) -/
structure Revising where
  revisionReason : String

structure Release where
  facilityModule : System.FilePath  -- "walk-facility.rkt"
  facility       : Name             -- 'walk-shop
  productionPlan : Name             -- 'walking
  jobId          : JobId            -- "walk-1"
  revising       : Option Revising

axiom WrittenWithDefineFacility : Facility → Prop   -- external: the facility was written with define-facility

/-- What the module binds the name to, if anything. -/
opaque bindingOf (m : System.FilePath) (n : Name) : Option Defined

structure Release.Valid (r : Release) : Prop where
  /-- the module defines the name, and it is bound to a facility -/
  definesAFacility   : ∃ f, bindingOf r.facilityModule r.facility = some (.facility f)
  /-- that facility was written with define-facility -/
  writtenWithDefineFacility :
    ∀ f, bindingOf r.facilityModule r.facility = some (.facility f) → WrittenWithDefineFacility f
  /-- and it holds the production plan the release names -/
  holdsProductionPlan :
    ∀ f, bindingOf r.facilityModule r.facility = some (.facility f) →
      r.productionPlan ∈ f.productionPlans.map (·.name)

opaque Journal : Type                                 -- external
opaque Journal.holdsRevisionEntry : Journal → Bool    -- external: the job's journal holds a revision entry

/-- What a release does with its job (BR-B25). -/
inductive ReleaseKind where
  | begins | resumes

def Journal.releaseKind (j : Journal) : ReleaseKind :=
  if j.holdsRevisionEntry then .resumes else .begins
