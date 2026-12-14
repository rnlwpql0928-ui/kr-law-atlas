/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=217_4 block_sha256=6f6f7e60d49279d67377240ad77194b44397b0c5427c18a7e8d8480003cd866d
투자유한책임회사의 업무집행자(제1항)와 제198조 준용(제2항).
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_217_4

open LawSlice

def requiredNumberOfExecutiveOfficers : Nat := 1

example : requiredNumberOfExecutiveOfficers = 1 := by decide

def executiveOfficerCountMet (numberOfExecutiveOfficers : Nat) : Bool :=
  decide (numberOfExecutiveOfficers = requiredNumberOfExecutiveOfficers)

example : executiveOfficerCountMet 1 = true := by decide
example : executiveOfficerCountMet 2 = false := by decide
example : executiveOfficerCountMet 0 = false := by decide

structure ExecutiveOfficerFacts where
  investmentLimitedLiabilityCompany : Bool
  oneExecutiveOfficerPlacedFromMemberOrNonMember : Bool
  executiveOfficerIsCollectiveInvestmentBusinessEntity : Bool

def executiveOfficerPlacementSatisfied (f : ExecutiveOfficerFacts) : Bool :=
  !f.investmentLimitedLiabilityCompany ||
  (f.oneExecutiveOfficerPlacedFromMemberOrNonMember && f.executiveOfficerIsCollectiveInvestmentBusinessEntity)

example : executiveOfficerPlacementSatisfied ⟨true, true, true⟩ = true := by decide
example : executiveOfficerPlacementSatisfied ⟨false, false, false⟩ = true := by decide
example : executiveOfficerPlacementSatisfied ⟨true, false, true⟩ = false := by decide
example : executiveOfficerPlacementSatisfied ⟨true, true, false⟩ = false := by decide

structure IncorporatedArticle198Facts where
  executiveOfficerOfInvestmentLimitedLiabilityCompany : Bool
  article198Paras1And4And5SatisfiedForExecutiveOfficerOfInvestmentLimitedLiabilityCompanyWithSubstitutedTerms : Bool

def incorporatedArticle198Satisfied (f : IncorporatedArticle198Facts) : Bool :=
  !f.executiveOfficerOfInvestmentLimitedLiabilityCompany ||
  f.article198Paras1And4And5SatisfiedForExecutiveOfficerOfInvestmentLimitedLiabilityCompanyWithSubstitutedTerms

example : incorporatedArticle198Satisfied ⟨true, true⟩ = true := by decide
example : incorporatedArticle198Satisfied ⟨false, false⟩ = true := by decide
example : incorporatedArticle198Satisfied ⟨true, false⟩ = false := by decide

end KR.Act_010513.Art_217_4
