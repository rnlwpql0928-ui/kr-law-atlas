/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=217_3 block_sha256=9d49eae44e616cf0e6f8fbded1b28e3fd373961697e9f5aedbb14619225751c3
투자유한책임회사 사원의 균등한 권리(제1항), 지분증권 기재사항과 업무집행자의 기명날인 또는 서명(제2항, 시행령 제236조의2제3항은 Art_217_2에서 계산), 제196조 준용(제3항).
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_217_3

open LawSlice

structure MemberRightsFacts where
  memberOfInvestmentLimitedLiabilityCompany : Bool
  rightsEqualAccordingToNumberOfEquitySecuritiesForReturnOfContributionAmountAndProfitDistributionEtc : Bool

def memberEqualRightsSatisfied (f : MemberRightsFacts) : Bool :=
  !f.memberOfInvestmentLimitedLiabilityCompany ||
  f.rightsEqualAccordingToNumberOfEquitySecuritiesForReturnOfContributionAmountAndProfitDistributionEtc

example : memberEqualRightsSatisfied ⟨true, true⟩ = true := by decide
example : memberEqualRightsSatisfied ⟨false, false⟩ = true := by decide
example : memberEqualRightsSatisfied ⟨true, false⟩ = false := by decide

structure EquitySecurityStatementFacts where
  equitySecurityOfInvestmentLimitedLiabilityCompany : Bool
  tradeNameOfCompanyStated : Bool
  dateOfEstablishmentOfCompanyStated : Bool
  issueDateOfEquitySecurityStated : Bool
  memberIsCorporation : Bool
  nameOfInvestmentLimitedLiabilityCompanyMemberStated : Bool
  tradeNameOfCorporateInvestmentLimitedLiabilityCompanyMemberStated : Bool
  decree236_2Para3MattersForMemberProtectionStated : Bool
  executiveOfficerUnderArt217_4Para1AffixedNameAndSealOrSigned : Bool

def memberNameItemStated (f : EquitySecurityStatementFacts) : Bool :=
  (f.memberIsCorporation || f.nameOfInvestmentLimitedLiabilityCompanyMemberStated) &&
  (!f.memberIsCorporation || f.tradeNameOfCorporateInvestmentLimitedLiabilityCompanyMemberStated)

example : memberNameItemStated ⟨true, true, true, true, false, true, false, true, true⟩ = true := by decide
example : memberNameItemStated ⟨true, true, true, true, true, false, true, true, true⟩ = true := by decide
example : memberNameItemStated ⟨true, true, true, true, true, true, false, true, true⟩ = false := by decide
example : memberNameItemStated ⟨true, true, true, true, false, false, true, true, true⟩ = false := by decide

def equitySecurityStatementAndSignatureSatisfied (f : EquitySecurityStatementFacts) : Bool :=
  !f.equitySecurityOfInvestmentLimitedLiabilityCompany ||
  (f.tradeNameOfCompanyStated && f.dateOfEstablishmentOfCompanyStated &&
   f.issueDateOfEquitySecurityStated && memberNameItemStated f &&
   f.decree236_2Para3MattersForMemberProtectionStated &&
   f.executiveOfficerUnderArt217_4Para1AffixedNameAndSealOrSigned)

example : equitySecurityStatementAndSignatureSatisfied ⟨true, true, true, true, false, true, false, true, true⟩ = true := by decide
example : equitySecurityStatementAndSignatureSatisfied ⟨false, false, false, false, false, false, false, false, false⟩ = true := by decide
example : equitySecurityStatementAndSignatureSatisfied ⟨true, true, true, true, false, true, false, true, false⟩ = false := by decide
example : equitySecurityStatementAndSignatureSatisfied ⟨true, true, true, true, false, true, false, false, true⟩ = false := by decide

structure IncorporatedArticle196Facts where
  equitySecurityOfInvestmentLimitedLiabilityCompany : Bool
  article196ExceptPara2SatisfiedForEquitySecuritiesOfInvestmentLimitedLiabilityCompanyWithSubstitutedTerms : Bool

def incorporatedArticle196Satisfied (f : IncorporatedArticle196Facts) : Bool :=
  !f.equitySecurityOfInvestmentLimitedLiabilityCompany ||
  f.article196ExceptPara2SatisfiedForEquitySecuritiesOfInvestmentLimitedLiabilityCompanyWithSubstitutedTerms

example : incorporatedArticle196Satisfied ⟨true, true⟩ = true := by decide
example : incorporatedArticle196Satisfied ⟨false, false⟩ = true := by decide
example : incorporatedArticle196Satisfied ⟨true, false⟩ = false := by decide

end KR.Act_010513.Art_217_3
