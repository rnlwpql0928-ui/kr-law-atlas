import LawSlice.Basic

namespace KR.Act_010513.Art_197

inductive InvestmentCompanyDirectorKind where
  | corporateDirector
  | supervisoryDirector
  deriving DecidableEq, Repr

structure DirectorClassificationFacts where
  isDirectorOfInvestmentCompany : Bool
  directorIsCollectiveInvestmentBusinessEntity : Bool

-- nodes: KR:act:010513:20261209#197-1
def isCorporateDirector (f : DirectorClassificationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#197-2
def corporateDirectorCountRequirement (appointedCorporateDirectorCount : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#197-2
def supervisoryDirectorCountRequirement (appointedSupervisoryDirectorCount : Nat) : Bool :=
  BODY

structure DirectorAppointmentFacts where
  isInvestmentCompany : Bool
  appointedOneCorporateDirector : Bool
  appointedTwoOrMoreSupervisoryDirectors : Bool

-- nodes: KR:act:010513:20261209#197-2
def directorAppointmentDutySatisfied (f : DirectorAppointmentFacts) : Bool :=
  BODY

end KR.Act_010513.Art_197
