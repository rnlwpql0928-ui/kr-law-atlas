import LawSlice.Basic

namespace KR.Act_010513.Art_191

-- nodes: KR:act:010513:20261209#191-1-1
def resolutionClaimWithinTwentyDays (daysSinceBeneficiaryMeetingResolution : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#222-1
def specialMergerOppositionWithinTwentyDays (daysSinceManagerNoticeUnder225_2_2 : Nat) : Bool :=
  BODY

structure ResolutionClaimFacts where
  opposesBeneficiaryMeetingResolutionOnTrustContractChangeUnder188_2ChapeauLatterSentenceOrMergerUnder193_2 : Bool
  gaveWrittenNoticeOfOppositionToRelevantManagerBeforeBeneficiaryMeeting : Bool
  claimsPurchaseOfBeneficiaryCertificatesWithinTwentyDaysOfBeneficiaryMeetingResolution : Bool

-- nodes: KR:act:010513:20261209#191-1-1
def resolutionOppositionGround (f : ResolutionClaimFacts) : Bool :=
  BODY

structure SpecialMergerOppositionFacts where
  opposesMergerUnder193_2Proviso : Bool
  gaveWrittenMergerOppositionNoticeToThatManager : Bool
  noticeWithinTwentyDaysOfManagerNoticeUnder225_2_2 : Bool

-- nodes: KR:decree:010817:20261209#222-1
def decreeOppositionMethod (f : SpecialMergerOppositionFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#191-1-2 KR:decree:010817:20261209#222-1
def specialMergerOppositionGround (f : SpecialMergerOppositionFacts) : Bool :=
  BODY

structure PurchaseClaimFacts where
  investmentTrustBeneficiary : Bool
  writtenClaimToManagerSpecifyingNumberOfBeneficiarySecurities : Bool
  claimsPurchaseOfOwnBeneficiarySecurities : Bool

-- nodes: KR:act:010513:20261209#191-1 KR:act:010513:20261209#191-1-1 KR:act:010513:20261209#191-1-2
def purchaseClaimRequirements (f : PurchaseClaimFacts) (r : ResolutionClaimFacts) (s : SpecialMergerOppositionFacts) : Bool :=
  BODY

structure PurchaseFeeFacts where
  managerEstablishedInvestmentTrust : Bool
  claimUnderParagraph1 : Bool
  chargedRelevantBeneficiaryFeeOrOtherCostForBeneficiarySecuritiesPurchase : Bool

-- nodes: KR:act:010513:20261209#191-2
def purchaseFeeDutySatisfied (f : PurchaseFeeFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#191-3
def purchaseWithinFifteenDays (daysSincePurchaseClaimPeriodExpired : Nat) : Bool :=
  BODY

structure PurchaseMethodFacts where
  deemedRedemptionClaimOnPurchaseClaimPeriodEndDate : Bool
  purchaseAccordingToTrustContract : Bool

-- nodes: KR:decree:010817:20261209#222-2
def decreePurchaseMethod (f : PurchaseMethodFacts) : Bool :=
  BODY

structure PurchaseDutyFacts where
  managerEstablishedInvestmentTrust : Bool
  claimUnderParagraph1 : Bool
  purchasedThoseBeneficiarySecuritiesWithThatInvestmentTrustProperty : Bool
  purchaseWithinFifteenDaysOfClaimPeriodExpiry : Bool
  unableToPurchaseDueToInsufficientPurchaseFunds : Bool
  obtainedFscApprovalToPostponePurchase : Bool

-- nodes: KR:act:010513:20261209#191-3
def purchasePostponementPermitted (f : PurchaseDutyFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#191-3 KR:decree:010817:20261209#222-2
def purchaseDutySatisfied (f : PurchaseDutyFacts) (m : PurchaseMethodFacts) : Bool :=
  BODY

structure CancellationFacts where
  managerEstablishedInvestmentTrust : Bool
  purchasedBeneficiarySecuritiesUnderParagraph3MainText : Bool
  cancelledThoseSecuritiesWithoutDelay : Bool

-- nodes: KR:act:010513:20261209#191-4
def cancellationDutySatisfied (f : CancellationFacts) : Bool :=
  BODY

end KR.Act_010513.Art_191
