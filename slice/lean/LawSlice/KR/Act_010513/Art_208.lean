/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=208 block_sha256=8bf6c9d5d26d01e615817bdada99c89ec5700f68e38a77a99ded187fa3a26bb6
@source law_id=010817 mst=292487 ef_yd=20261209 article=235 block_sha256=cfdea15fdcfe67b3387adb323fc05ee078fa1dc03ca2c544b623c3dcf8f88d94
투자유한회사 사원의 균등한 권리(제1항), 지분증권 기재사항과 법인이사의 기명날인 또는 서명(제2항, 시행령 제235조), 제196조 준용(제3항).
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_208

open LawSlice

structure MemberRightsFacts where
  memberOfInvestmentLlc : Bool
  rightsEqualAccordingToNumberOfEquitySecuritiesForReturnOfContributionAmountAndProfitDistributionEtc : Bool

def memberEqualRightsSatisfied (f : MemberRightsFacts) : Bool :=
  !f.memberOfInvestmentLlc ||
  f.rightsEqualAccordingToNumberOfEquitySecuritiesForReturnOfContributionAmountAndProfitDistributionEtc

example : memberEqualRightsSatisfied ⟨true, true⟩ = true := by decide
example : memberEqualRightsSatisfied ⟨false, false⟩ = true := by decide
example : memberEqualRightsSatisfied ⟨true, false⟩ = false := by decide

structure Decree235EquitySecurityStatementFacts where
  symbolAndNumberStated : Bool
  timeOfDistributionOfProfitsEtcStated : Bool
  nonRedeemableEquitySecurity : Bool
  redemptionConditionsOfEquitySecurityStated : Bool
  statementThatRedemptionCannotBeRequestedStated : Bool
  durationOfExistenceFixed : Bool
  thatDurationOfExistenceStated : Bool
  nameOfInvestmentDealerOrInvestmentBrokerThatSoldThatEquitySecurityStated : Bool

def decree235RedemptionConditionStated (d : Decree235EquitySecurityStatementFacts) : Bool :=
  (d.nonRedeemableEquitySecurity || d.redemptionConditionsOfEquitySecurityStated) &&
  (!d.nonRedeemableEquitySecurity || d.statementThatRedemptionCannotBeRequestedStated)

example : decree235RedemptionConditionStated ⟨true, true, false, true, false, false, false, true⟩ = true := by decide
example : decree235RedemptionConditionStated ⟨true, true, true, false, true, false, false, true⟩ = true := by decide
example : decree235RedemptionConditionStated ⟨true, true, true, true, false, false, false, true⟩ = false := by decide
example : decree235RedemptionConditionStated ⟨true, true, false, false, true, false, false, true⟩ = false := by decide

def decree235DurationStated (d : Decree235EquitySecurityStatementFacts) : Bool :=
  !d.durationOfExistenceFixed || d.thatDurationOfExistenceStated

example : decree235DurationStated ⟨true, true, false, true, false, true, true, true⟩ = true := by decide
example : decree235DurationStated ⟨true, true, false, true, false, false, false, true⟩ = true := by decide
example : decree235DurationStated ⟨true, true, false, true, false, true, false, true⟩ = false := by decide

def decree235MattersStated (d : Decree235EquitySecurityStatementFacts) : Bool :=
  d.symbolAndNumberStated && d.timeOfDistributionOfProfitsEtcStated &&
  decree235RedemptionConditionStated d && decree235DurationStated d &&
  d.nameOfInvestmentDealerOrInvestmentBrokerThatSoldThatEquitySecurityStated

example : decree235MattersStated ⟨true, true, false, true, false, false, false, true⟩ = true := by decide
example : decree235MattersStated ⟨false, true, false, true, false, false, false, true⟩ = false := by decide
example : decree235MattersStated ⟨true, true, false, true, false, false, false, false⟩ = false := by decide
example : decree235MattersStated ⟨true, true, false, true, false, true, false, true⟩ = false := by decide

structure EquitySecurityStatementFacts where
  equitySecurityOfInvestmentLlc : Bool
  tradeNameOfCompanyStated : Bool
  dateOfEstablishmentOfCompanyStated : Bool
  issueDateOfEquitySecurityStated : Bool
  memberIsCorporation : Bool
  nameOfInvestmentLlcMemberStated : Bool
  tradeNameOfCorporateInvestmentLlcMemberStated : Bool
  corporateDirectorUnderArticle209Para1AffixedNameAndSealOrSigned : Bool

def memberNameItemStated (f : EquitySecurityStatementFacts) : Bool :=
  (f.memberIsCorporation || f.nameOfInvestmentLlcMemberStated) &&
  (!f.memberIsCorporation || f.tradeNameOfCorporateInvestmentLlcMemberStated)

example : memberNameItemStated ⟨true, true, true, true, false, true, false, true⟩ = true := by decide
example : memberNameItemStated ⟨true, true, true, true, true, false, true, true⟩ = true := by decide
example : memberNameItemStated ⟨true, true, true, true, true, true, false, true⟩ = false := by decide
example : memberNameItemStated ⟨true, true, true, true, false, false, true, true⟩ = false := by decide

def equitySecurityStatementAndSignatureSatisfied (f : EquitySecurityStatementFacts) (d : Decree235EquitySecurityStatementFacts) : Bool :=
  !f.equitySecurityOfInvestmentLlc ||
  (f.tradeNameOfCompanyStated && f.dateOfEstablishmentOfCompanyStated &&
   f.issueDateOfEquitySecurityStated && memberNameItemStated f &&
   decree235MattersStated d &&
   f.corporateDirectorUnderArticle209Para1AffixedNameAndSealOrSigned)

example : equitySecurityStatementAndSignatureSatisfied ⟨true, true, true, true, false, true, false, true⟩ ⟨true, true, false, true, false, false, false, true⟩ = true := by decide
example : equitySecurityStatementAndSignatureSatisfied ⟨false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false⟩ = true := by decide
example : equitySecurityStatementAndSignatureSatisfied ⟨true, true, true, true, false, true, false, false⟩ ⟨true, true, false, true, false, false, false, true⟩ = false := by decide
example : equitySecurityStatementAndSignatureSatisfied ⟨true, false, true, true, false, true, false, true⟩ ⟨true, true, false, true, false, false, false, true⟩ = false := by decide
example : equitySecurityStatementAndSignatureSatisfied ⟨true, true, true, true, false, true, false, true⟩ ⟨true, true, false, true, false, true, false, true⟩ = false := by decide

structure IncorporatedArticle196Facts where
  equitySecurityOfInvestmentLlc : Bool
  article196ExceptPara2SatisfiedForEquitySecuritiesOfInvestmentLlcWithSubstitutedTerms : Bool

def incorporatedArticle196Satisfied (f : IncorporatedArticle196Facts) : Bool :=
  !f.equitySecurityOfInvestmentLlc ||
  f.article196ExceptPara2SatisfiedForEquitySecuritiesOfInvestmentLlcWithSubstitutedTerms

example : incorporatedArticle196Satisfied ⟨true, true⟩ = true := by decide
example : incorporatedArticle196Satisfied ⟨false, false⟩ = true := by decide
example : incorporatedArticle196Satisfied ⟨true, false⟩ = false := by decide

end KR.Act_010513.Art_208
