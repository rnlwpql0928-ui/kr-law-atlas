-- 나 쪽(Gemini 4 Neon, 웹 high)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 7묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_193

namespace KR.Act_010513.Art_193.Alt

open LawSlice
open KR.Act_010513.Art_193

def mergerMethodPermitted (f : MergerMethodFacts) : Bool :=
  f.managerEstablishedInvestmentTrust &&
  f.mergesInvestmentTrustByAbsorbingAnotherInvestmentTrustManagedByThatManager

def decreeMergerTermsSatisfied (f : DecreeMergerTerms) : Bool :=
  (!f.distributesProfitsDueToInvestmentTrustMerger || f.includesProfitDistributionLimit) &&
  (!f.changesInvestmentTrustContractPeriodOrAccountingPeriodDueToMerger || f.includesThosePeriodChanges) &&
  (!f.changesRemunerationOrRedemptionFeesEtc || f.includesThoseRemunerationOrFeeChanges) &&
  f.includesValuationOfInvestmentTrustPropertyForCalculatingBeneficiarySecurityMergerPrice &&
  (!f.issuesBeneficiarySecuritiesDueToMerger || f.includesTreatmentOfFractionBelowOneUnit)

def mergerTermsExcludingMeetingDateSatisfied (f : ActMergerTerms) (d : DecreeMergerTerms) : Bool :=
  f.includesIncreasedTrustPrincipalValueAndBeneficiarySecurityUnitsOfSurvivingTrustDueToMerger &&
  f.includesAllocationOfBeneficiarySecuritiesIssuedToBeneficiariesOfExtinguishedTrustDueToMerger &&
  (!f.paysCashToBeneficiariesOfExtinguishedTrustDueToMerger || f.includesDetailsOfThatCashPayment) &&
  f.includesMergerDate &&
  (!f.changesTrustContractOfSurvivingTrustDueToMerger || f.includesThoseTrustContractChanges) &&
  Alt.decreeMergerTermsSatisfied d

def mergerPlanTermsSatisfied (f : ActMergerTerms) (d : DecreeMergerTerms) : Bool :=
  Alt.mergerTermsExcludingMeetingDateSatisfied f d &&
  f.includesMeetingDateOfEachMergingInvestmentTrustBeneficiaryMeeting

def decreeSmallMergerExemptionGround (f : SmallMergerFacts) : Bool :=
  f.atLeastOneMergingInvestmentTrustMeets223Item3Or4 &&
  f.sameFundTypeUnderAct229BetweenMergingInvestmentTrusts &&
  f.similarInvestmentTargetAssetsEtcUnderFundRulesBetweenMergingInvestmentTrusts

def decreeSmallMergerConfirmationSatisfied (f : SmallMergerFacts) : Bool :=
  if f.atLeastOneMergingInvestmentTrustMeetsNeither223Item3Nor4 then
    f.obtainedFscConfirmationBeforeMergerOnMergerRatioAdequacy &&
    f.obtainedFscConfirmationBeforeMergerOnOtherFscNotifiedMatters
  else
    true

def smallMergerExemptionRequirements (f : SmallMergerFacts) : Bool :=
  f.managerEstablishedInvestmentTrust &&
  decreeSmallMergerExemptionGround f &&
  decreeSmallMergerConfirmationSatisfied f

def mergerPlanAndMeetingDutySatisfied (f : MergerPlanProcedureFacts) (a : ActMergerTerms) (d : DecreeMergerTerms) (s : SmallMergerFacts) : Bool :=
  if f.managerEstablishedInvestmentTrust && f.intendsToMergeInvestmentTrustUnderParagraph1 then
    if smallMergerExemptionRequirements s then
      true
    else
      f.preparedMergerPlanStatingRequiredMatters &&
      mergerPlanTermsSatisfied a d &&
      f.obtainedResolutionOfEachMergingInvestmentTrustBeneficiaryMeeting
  else
    true

def documentRetentionPeriodSatisfied (calendarWeeksBeforeBeneficiaryMeetingDate : Nat) (calendarMonthsAfterMerger : Nat) : Bool :=
  decide (2 ≤ calendarWeeksBeforeBeneficiaryMeetingDate) &&
  decide (6 ≤ calendarMonthsAfterMerger)

def mergerDocumentKeepingDutySatisfied (f : MergerDocumentFacts) : Bool :=
  if f.managerEstablishedInvestmentTrust then
    f.keptThroughoutTwoWeeksBeforeBeneficiaryMeetingUntilSixMonthsAfterMerger &&
    f.keptAtHeadOfficeAndOfficesOfInvestmentTraderOrBroker &&
    f.keptFinalSettlementDocumentsOfEachMergingInvestmentTrust &&
    f.keptWrittenAllocationDetailsAndReasonsOfBeneficiaryCertificatesIssuedToBeneficiariesOfExtinguishedTrustDueToMerger &&
    f.keptMergerPlan
  else
    true

def mergerDocumentInspectionPermitted (f : MergerDocumentAccessFacts) : Bool :=
  (f.beneficiaryOfThatInvestmentTrust || f.creditorOfThatInvestmentTrust) &&
  f.duringBusinessHours &&
  f.requestsInspectionOfThoseDocuments

def mergerDocumentCopyOrExtractRequestPermitted (f : MergerDocumentAccessFacts) : Bool :=
  (f.beneficiaryOfThatInvestmentTrust || f.creditorOfThatInvestmentTrust) &&
  f.duringBusinessHours &&
  f.requestsCopyOrExtractOfThoseDocuments

def mergerReportDutySatisfied (f : MergerReportFacts) : Bool :=
  if f.managerEstablishedInvestmentTrust && f.mergedInvestmentTrustUnderParagraph1 then
    f.reportedThatMergerToFscWithoutDelay &&
      (if f.beneficiarySecuritiesOfMergingInvestmentTrustListedOnSecuritiesMarket then
        f.reportedThatMergerAlsoToExchange
      else
        true)
  else
    true

def mergerEffective (f : MergerEffectFacts) : Bool :=
  f.managerOfSurvivingInvestmentTrustReportedToFscUnderParagraph5

def extinguishedInvestmentTrustDeemedTerminated (f : MergerEffectFacts) : Bool :=
  f.managerOfSurvivingInvestmentTrustReportedToFscUnderParagraph5

def mergerSuccessionApplies (f : MergerSuccessionFacts) : Bool :=
  f.investmentTrustSurvivesAfterMerger &&
    f.rightsAndDutiesBelongToInvestmentTrustExtinguishedDueToMerger

def writtenNoticeAtLeastTwentyDaysBeforeMerger (daysBeforeMergerDate : Nat) : Bool :=
  decide (20 ≤ daysBeforeMergerDate)

def publicationTwentyDaysBeforeMerger (daysBeforeMergerDate : Nat) : Bool :=
  decide (20 ≤ daysBeforeMergerDate)

def ownsAtMostOneHundredthOfIssuedUnits (beneficiaryOwnedUnits totalIssuedBeneficiarySecurityUnits : Nat) : Bool :=
  decide (beneficiaryOwnedUnits * 100 ≤ totalIssuedBeneficiarySecurityUnits)

def decreeSpecialMergerNoticeContentsSatisfied (f : SpecialMergerNoticeFacts) (a : ActMergerTerms) (d : DecreeMergerTerms) : Bool :=
  mergerTermsExcludingMeetingDateSatisfied a d &&
  f.includesBeneficiarySecurityPurchaseClaimRightUnderAct191_1_2

def decreeSpecialMergerNoticeDutySatisfied (f : SpecialMergerNoticeFacts) (a : ActMergerTerms) (d : DecreeMergerTerms) : Bool :=
  if f.managerMergesInvestmentTrustUnder193_2Proviso then
    decreeSpecialMergerNoticeContentsSatisfied f a d &&
      (f.gaveWrittenNoticeToBeneficiaryAtLeastTwentyDaysBeforeMerger ||
        (f.beneficiaryOwnsAtMostOneHundredthOfTotalIssuedBeneficiarySecurityUnits &&
          f.publishedRequiredMattersUnderAct89_2MethodsTwentyDaysBeforeMerger))
  else
    true

def decreeSpecialMergerNoticeEntrustmentSatisfied (f : SpecialMergerNoticeFacts) : Bool :=
  if f.managerNotifiesBeneficiaryUnderDecree225_2_2 then
    f.entrustedThatNotificationWorkToElectronicRegistrationInstitution
  else
    true

def specialMergerNoticeProcedureSatisfied (f : SpecialMergerNoticeFacts) (a : ActMergerTerms) (d : DecreeMergerTerms) : Bool :=
  decreeSpecialMergerNoticeDutySatisfied f a d &&
    decreeSpecialMergerNoticeEntrustmentSatisfied f

def mergerPriceBasisSatisfied (f : MergerValuationFacts) : Bool :=
  decide (f.basisUsedToCalculateBeneficiarySecurityMergerPrice = decreeMergerPriceBasis f)

def decreeMeetingSummonsSatisfied (f : MeetingSummonsFacts) : Bool :=
  f.beneficiaryMeetingSummonsStatesMainContentsOfMergerPlan

def decreeApprovalNoticeSatisfied (f : MergerApprovalNoticeFacts) : Bool :=
  if f.managerObtainedBeneficiaryMeetingApprovalOfAct193_2Items1Through6AndDecree226_1Items then
    f.notifiedBeneficiariesOfApprovedContentsWithoutDelay
  else
    true

def decreeApprovalNoticeEntrustmentSatisfied (f : MergerApprovalNoticeFacts) : Bool :=
  if f.managerNotifiesBeneficiariesUnderDecree226_4 then
    f.entrustedThatNotificationWorkToElectronicRegistrationInstitution
  else
    true

def mergerApprovalNoticeProcedureSatisfied (f : MergerApprovalNoticeFacts) : Bool :=
  Alt.decreeApprovalNoticeSatisfied f &&
  Alt.decreeApprovalNoticeEntrustmentSatisfied f

end KR.Act_010513.Art_193.Alt
