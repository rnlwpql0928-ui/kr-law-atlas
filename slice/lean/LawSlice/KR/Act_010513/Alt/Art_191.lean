-- 나 쪽(Gemini 4 Neon, 웹 high)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 3묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_191

namespace KR.Act_010513.Art_191.Alt

open LawSlice
open KR.Act_010513.Art_191

def resolutionClaimWithinTwentyDays (daysSinceBeneficiaryMeetingResolution : Nat) : Bool :=
  decide (daysSinceBeneficiaryMeetingResolution ≤ 20)

def specialMergerOppositionWithinTwentyDays (daysSinceManagerNoticeUnder225_2_2 : Nat) : Bool :=
  decide (daysSinceManagerNoticeUnder225_2_2 ≤ 20)

def resolutionOppositionGround (f : ResolutionClaimFacts) : Bool :=
  f.opposesBeneficiaryMeetingResolutionOnTrustContractChangeUnder188_2ChapeauLatterSentenceOrMergerUnder193_2 &&
  f.gaveWrittenNoticeOfOppositionToRelevantManagerBeforeBeneficiaryMeeting &&
  f.claimsPurchaseOfBeneficiaryCertificatesWithinTwentyDaysOfBeneficiaryMeetingResolution

def decreeOppositionMethod (f : SpecialMergerOppositionFacts) : Bool :=
  f.noticeWithinTwentyDaysOfManagerNoticeUnder225_2_2 &&
  f.gaveWrittenMergerOppositionNoticeToThatManager

def specialMergerOppositionGround (f : SpecialMergerOppositionFacts) : Bool :=
  f.opposesMergerUnder193_2Proviso && decreeOppositionMethod f

def purchaseClaimRequirements (f : PurchaseClaimFacts) (r : ResolutionClaimFacts) (s : SpecialMergerOppositionFacts) : Bool :=
  f.investmentTrustBeneficiary &&
  (resolutionOppositionGround r || specialMergerOppositionGround s) &&
  f.writtenClaimToManagerSpecifyingNumberOfBeneficiarySecurities &&
  f.claimsPurchaseOfOwnBeneficiarySecurities

def purchaseFeeDutySatisfied (f : PurchaseFeeFacts) : Bool :=
  if f.managerEstablishedInvestmentTrust && f.claimUnderParagraph1 then
    !f.chargedRelevantBeneficiaryFeeOrOtherCostForBeneficiarySecuritiesPurchase
  else
    true

def purchaseWithinFifteenDays (daysSincePurchaseClaimPeriodExpired : Nat) : Bool :=
  decide (daysSincePurchaseClaimPeriodExpired ≤ 15)

def decreePurchaseMethod (f : PurchaseMethodFacts) : Bool :=
  f.deemedRedemptionClaimOnPurchaseClaimPeriodEndDate &&
  f.purchaseAccordingToTrustContract

def purchasePostponementPermitted (f : PurchaseDutyFacts) : Bool :=
  f.managerEstablishedInvestmentTrust &&
  f.claimUnderParagraph1 &&
  f.unableToPurchaseDueToInsufficientPurchaseFunds &&
  f.obtainedFscApprovalToPostponePurchase

def purchaseDutySatisfied (f : PurchaseDutyFacts) (m : PurchaseMethodFacts) : Bool :=
  if f.managerEstablishedInvestmentTrust && f.claimUnderParagraph1 then
    (f.purchasedThoseBeneficiarySecuritiesWithThatInvestmentTrustProperty &&
     f.purchaseWithinFifteenDaysOfClaimPeriodExpiry &&
     decreePurchaseMethod m) ||
    purchasePostponementPermitted f
  else
    true

def cancellationDutySatisfied (f : CancellationFacts) : Bool :=
  if f.managerEstablishedInvestmentTrust && f.purchasedBeneficiarySecuritiesUnderParagraph3MainText then
    f.cancelledThoseSecuritiesWithoutDelay
  else
    true

end KR.Act_010513.Art_191.Alt
