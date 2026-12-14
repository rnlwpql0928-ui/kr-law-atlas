/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=191 block_sha256=49a2962b416a5a74bbb47b5608943d649710b81cd189d8e59f4506fcee72120b
@source law_id=010817 mst=292487 ef_yd=20261209 article=222 block_sha256=c9ec1b68a632293f1f3c237e0e93afed2911a0fc460ae8f27738e14c2f0f3fcb
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_191

def resolutionClaimWithinTwentyDays (daysSinceBeneficiaryMeetingResolution : Nat) : Bool :=
  daysSinceBeneficiaryMeetingResolution <= 20

example : resolutionClaimWithinTwentyDays 20 = true := by decide
example : resolutionClaimWithinTwentyDays 21 = false := by decide

def specialMergerOppositionWithinTwentyDays (daysSinceManagerNoticeUnder225_2_2 : Nat) : Bool :=
  daysSinceManagerNoticeUnder225_2_2 <= 20

example : specialMergerOppositionWithinTwentyDays 20 = true := by decide
example : specialMergerOppositionWithinTwentyDays 21 = false := by decide

structure ResolutionClaimFacts where
  opposesBeneficiaryMeetingResolutionOnTrustContractChangeUnder188_2ChapeauLatterSentenceOrMergerUnder193_2 : Bool
  gaveWrittenNoticeOfOppositionToRelevantManagerBeforeBeneficiaryMeeting : Bool
  claimsPurchaseOfBeneficiaryCertificatesWithinTwentyDaysOfBeneficiaryMeetingResolution : Bool

def resolutionOppositionGround (f : ResolutionClaimFacts) : Bool :=
  f.opposesBeneficiaryMeetingResolutionOnTrustContractChangeUnder188_2ChapeauLatterSentenceOrMergerUnder193_2 && f.gaveWrittenNoticeOfOppositionToRelevantManagerBeforeBeneficiaryMeeting && f.claimsPurchaseOfBeneficiaryCertificatesWithinTwentyDaysOfBeneficiaryMeetingResolution

example : resolutionOppositionGround ⟨true, true, true⟩ = true := by decide
example : resolutionOppositionGround ⟨true, false, true⟩ = false := by decide

structure SpecialMergerOppositionFacts where
  opposesMergerUnder193_2Proviso : Bool
  gaveWrittenMergerOppositionNoticeToThatManager : Bool
  noticeWithinTwentyDaysOfManagerNoticeUnder225_2_2 : Bool

def decreeOppositionMethod (f : SpecialMergerOppositionFacts) : Bool :=
  f.gaveWrittenMergerOppositionNoticeToThatManager && f.noticeWithinTwentyDaysOfManagerNoticeUnder225_2_2

example : decreeOppositionMethod ⟨true, true, true⟩ = true := by decide
example : decreeOppositionMethod ⟨true, true, false⟩ = false := by decide

def specialMergerOppositionGround (f : SpecialMergerOppositionFacts) : Bool :=
  f.opposesMergerUnder193_2Proviso && decreeOppositionMethod f

example : specialMergerOppositionGround ⟨true, true, true⟩ = true := by decide
example : specialMergerOppositionGround ⟨false, true, true⟩ = false := by decide

structure PurchaseClaimFacts where
  investmentTrustBeneficiary : Bool
  writtenClaimToManagerSpecifyingNumberOfBeneficiarySecurities : Bool
  claimsPurchaseOfOwnBeneficiarySecurities : Bool

def purchaseClaimRequirements (f : PurchaseClaimFacts) (r : ResolutionClaimFacts) (s : SpecialMergerOppositionFacts) : Bool :=
  f.investmentTrustBeneficiary && f.writtenClaimToManagerSpecifyingNumberOfBeneficiarySecurities && f.claimsPurchaseOfOwnBeneficiarySecurities && (resolutionOppositionGround r || specialMergerOppositionGround s)

example : purchaseClaimRequirements ⟨true, true, true⟩ ⟨true, true, true⟩ ⟨false, false, false⟩ = true := by decide
example : purchaseClaimRequirements ⟨true, false, true⟩ ⟨true, true, true⟩ ⟨true, true, true⟩ = false := by decide

structure PurchaseFeeFacts where
  managerEstablishedInvestmentTrust : Bool
  claimUnderParagraph1 : Bool
  chargedRelevantBeneficiaryFeeOrOtherCostForBeneficiarySecuritiesPurchase : Bool

def purchaseFeeDutySatisfied (f : PurchaseFeeFacts) : Bool :=
  !(f.managerEstablishedInvestmentTrust && f.claimUnderParagraph1) || !f.chargedRelevantBeneficiaryFeeOrOtherCostForBeneficiarySecuritiesPurchase

example : purchaseFeeDutySatisfied ⟨true, true, false⟩ = true := by decide
example : purchaseFeeDutySatisfied ⟨true, true, true⟩ = false := by decide

def purchaseWithinFifteenDays (daysSincePurchaseClaimPeriodExpired : Nat) : Bool :=
  daysSincePurchaseClaimPeriodExpired <= 15

example : purchaseWithinFifteenDays 15 = true := by decide
example : purchaseWithinFifteenDays 16 = false := by decide

structure PurchaseMethodFacts where
  deemedRedemptionClaimOnPurchaseClaimPeriodEndDate : Bool
  purchaseAccordingToTrustContract : Bool

def decreePurchaseMethod (f : PurchaseMethodFacts) : Bool :=
  f.deemedRedemptionClaimOnPurchaseClaimPeriodEndDate && f.purchaseAccordingToTrustContract

example : decreePurchaseMethod ⟨true, true⟩ = true := by decide
example : decreePurchaseMethod ⟨true, false⟩ = false := by decide

structure PurchaseDutyFacts where
  managerEstablishedInvestmentTrust : Bool
  claimUnderParagraph1 : Bool
  purchasedThoseBeneficiarySecuritiesWithThatInvestmentTrustProperty : Bool
  purchaseWithinFifteenDaysOfClaimPeriodExpiry : Bool
  unableToPurchaseDueToInsufficientPurchaseFunds : Bool
  obtainedFscApprovalToPostponePurchase : Bool

def purchasePostponementPermitted (f : PurchaseDutyFacts) : Bool :=
  f.managerEstablishedInvestmentTrust && f.claimUnderParagraph1 && f.unableToPurchaseDueToInsufficientPurchaseFunds && f.obtainedFscApprovalToPostponePurchase

example : purchasePostponementPermitted ⟨true, true, false, false, true, true⟩ = true := by decide
example : purchasePostponementPermitted ⟨true, true, false, false, true, false⟩ = false := by decide

def purchaseDutySatisfied (f : PurchaseDutyFacts) (m : PurchaseMethodFacts) : Bool :=
  !(f.managerEstablishedInvestmentTrust && f.claimUnderParagraph1) || (f.purchasedThoseBeneficiarySecuritiesWithThatInvestmentTrustProperty && f.purchaseWithinFifteenDaysOfClaimPeriodExpiry && decreePurchaseMethod m) || purchasePostponementPermitted f

example : purchaseDutySatisfied ⟨true, true, true, true, false, false⟩ ⟨true, true⟩ = true := by decide
example : purchaseDutySatisfied ⟨true, true, true, false, false, false⟩ ⟨true, true⟩ = false := by decide

structure CancellationFacts where
  managerEstablishedInvestmentTrust : Bool
  purchasedBeneficiarySecuritiesUnderParagraph3MainText : Bool
  cancelledThoseSecuritiesWithoutDelay : Bool

def cancellationDutySatisfied (f : CancellationFacts) : Bool :=
  !(f.managerEstablishedInvestmentTrust && f.purchasedBeneficiarySecuritiesUnderParagraph3MainText) || f.cancelledThoseSecuritiesWithoutDelay

example : cancellationDutySatisfied ⟨true, true, true⟩ = true := by decide
example : cancellationDutySatisfied ⟨true, true, false⟩ = false := by decide

end KR.Act_010513.Art_191
