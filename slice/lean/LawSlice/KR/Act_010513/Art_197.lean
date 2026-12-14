/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=197 block_sha256=f272e82993f22c5bf99455805f25a3ea8cbb2ee5ab357a40f43fcc3fc7ea7ec6
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_197

inductive InvestmentCompanyDirectorKind where
  | corporateDirector
  | supervisoryDirector
  deriving DecidableEq, Repr

structure DirectorClassificationFacts where
  isDirectorOfInvestmentCompany : Bool
  directorIsCollectiveInvestmentBusinessEntity : Bool

def isCorporateDirector (f : DirectorClassificationFacts) : Bool :=
  f.isDirectorOfInvestmentCompany && f.directorIsCollectiveInvestmentBusinessEntity

example : isCorporateDirector ⟨true, true⟩ = true := by decide
example : isCorporateDirector ⟨true, false⟩ = false := by decide

def corporateDirectorCountRequirement (appointedCorporateDirectorCount : Nat) : Bool :=
  appointedCorporateDirectorCount == 1

example : corporateDirectorCountRequirement 1 = true := by decide
example : corporateDirectorCountRequirement 2 = false := by decide

def supervisoryDirectorCountRequirement (appointedSupervisoryDirectorCount : Nat) : Bool :=
  appointedSupervisoryDirectorCount >= 2

example : supervisoryDirectorCountRequirement 2 = true := by decide
example : supervisoryDirectorCountRequirement 1 = false := by decide

structure DirectorAppointmentFacts where
  isInvestmentCompany : Bool
  appointedOneCorporateDirector : Bool
  appointedTwoOrMoreSupervisoryDirectors : Bool

def directorAppointmentDutySatisfied (f : DirectorAppointmentFacts) : Bool :=
  !f.isInvestmentCompany || (f.appointedOneCorporateDirector && f.appointedTwoOrMoreSupervisoryDirectors)

example : directorAppointmentDutySatisfied ⟨true, true, true⟩ = true := by decide
example : directorAppointmentDutySatisfied ⟨true, true, false⟩ = false := by decide

end KR.Act_010513.Art_197
