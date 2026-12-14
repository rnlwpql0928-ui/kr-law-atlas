/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=217 block_sha256=3dbf108e8c2d34cbeb19c347c237e708a3fd00fe5ac9f6d30b90a03d2b92d2ab
투자합자회사에 대한 「상법」과의 관계(제1항·제2항 미연결), 유한책임사원 책임한도(제3항), 이익 배당 차등 허용(제4항), 손실 배분 차등 금지(제5항).
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_217

open LawSlice

structure LimitedPartnerLiabilityFacts where
  limitedPartnerOfInvestmentLimitedPartnership : Bool
  liabilityForInvestmentLimitedPartnershipDebtsLimitedToPaidContributionAmount : Bool

def limitedPartnerLiabilityLimitSatisfied (f : LimitedPartnerLiabilityFacts) : Bool :=
  !f.limitedPartnerOfInvestmentLimitedPartnership ||
  f.liabilityForInvestmentLimitedPartnershipDebtsLimitedToPaidContributionAmount

example : limitedPartnerLiabilityLimitSatisfied ⟨true, true⟩ = true := by decide
example : limitedPartnerLiabilityLimitSatisfied ⟨false, false⟩ = true := by decide
example : limitedPartnerLiabilityLimitSatisfied ⟨true, false⟩ = false := by decide

structure DifferentiatedProfitDistributionFacts where
  investmentLimitedPartnership : Bool
  asPrescribedInArticlesOfIncorporation : Bool
  distributesProfits : Bool
  differentiatesProfitDistributionRateOrOrderEtcBetweenGeneralAndLimitedPartners : Bool

def differentiatedProfitDistributionPermitted (f : DifferentiatedProfitDistributionFacts) : Bool :=
  f.investmentLimitedPartnership &&
  f.asPrescribedInArticlesOfIncorporation &&
  f.distributesProfits &&
  f.differentiatesProfitDistributionRateOrOrderEtcBetweenGeneralAndLimitedPartners

example : differentiatedProfitDistributionPermitted ⟨true, true, true, true⟩ = true := by decide
example : differentiatedProfitDistributionPermitted ⟨true, false, true, true⟩ = false := by decide
example : differentiatedProfitDistributionPermitted ⟨false, true, true, true⟩ = false := by decide

structure LossAllocationFacts where
  investmentLimitedPartnership : Bool
  allocatesLosses : Bool
  differentiatesLossAllocationRateOrOrderEtcBetweenGeneralAndLimitedPartners : Bool

def lossAllocationNonDifferentiationSatisfied (f : LossAllocationFacts) : Bool :=
  !(f.investmentLimitedPartnership && f.allocatesLosses) ||
  !f.differentiatesLossAllocationRateOrOrderEtcBetweenGeneralAndLimitedPartners

example : lossAllocationNonDifferentiationSatisfied ⟨true, true, false⟩ = true := by decide
example : lossAllocationNonDifferentiationSatisfied ⟨true, true, true⟩ = false := by decide
example : lossAllocationNonDifferentiationSatisfied ⟨true, false, true⟩ = true := by decide
example : lossAllocationNonDifferentiationSatisfied ⟨false, true, true⟩ = true := by decide

end KR.Act_010513.Art_217
