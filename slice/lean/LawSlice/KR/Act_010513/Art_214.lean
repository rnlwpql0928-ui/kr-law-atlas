/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=214 block_sha256=04480ad7f0533db099de3892f62b42ffc8a962acd227e4cd066eae0dfc8a0ae9
투자합자회사의 업무집행사원 제한 및 자격(제1항)과 제198조 준용(제2항).
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_214

open LawSlice

def maxManagingPartnerCount : Nat := 1

example : maxManagingPartnerCount = 1 := by decide

def noExtraGeneralPartnerCountMet (numberOfGeneralPartnersOtherThanOneManagingPartner : Nat) : Bool :=
  decide (numberOfGeneralPartnersOtherThanOneManagingPartner = 0)

example : noExtraGeneralPartnerCountMet 0 = true := by decide
example : noExtraGeneralPartnerCountMet 1 = false := by decide

structure ManagingPartnerFacts where
  investmentLimitedPartnership : Bool
  noGeneralPartnerOtherThanOneManagingPartner : Bool
  managingPartnerIsCollectiveInvestmentBusinessEntity : Bool

def managingPartnerRequirementSatisfied (f : ManagingPartnerFacts) : Bool :=
  !f.investmentLimitedPartnership ||
  (f.noGeneralPartnerOtherThanOneManagingPartner && f.managingPartnerIsCollectiveInvestmentBusinessEntity)

example : managingPartnerRequirementSatisfied ⟨true, true, true⟩ = true := by decide
example : managingPartnerRequirementSatisfied ⟨false, false, false⟩ = true := by decide
example : managingPartnerRequirementSatisfied ⟨true, false, true⟩ = false := by decide
example : managingPartnerRequirementSatisfied ⟨true, true, false⟩ = false := by decide

structure IncorporatedArticle198Facts where
  managingPartnerOfInvestmentLimitedPartnership : Bool
  article198Paras1And4And5SatisfiedForManagingPartnerOfInvestmentLimitedPartnershipWithSubstitutedTerms : Bool

def incorporatedArticle198Satisfied (f : IncorporatedArticle198Facts) : Bool :=
  !f.managingPartnerOfInvestmentLimitedPartnership ||
  f.article198Paras1And4And5SatisfiedForManagingPartnerOfInvestmentLimitedPartnershipWithSubstitutedTerms

example : incorporatedArticle198Satisfied ⟨true, true⟩ = true := by decide
example : incorporatedArticle198Satisfied ⟨false, false⟩ = true := by decide
example : incorporatedArticle198Satisfied ⟨true, false⟩ = false := by decide

end KR.Act_010513.Art_214
