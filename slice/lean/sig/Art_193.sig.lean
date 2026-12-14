import LawSlice.Basic

namespace KR.Act_010513.Art_193

structure MergerMethodFacts where
  managerEstablishedInvestmentTrust : Bool
  mergesInvestmentTrustByAbsorbingAnotherInvestmentTrustManagedByThatManager : Bool

-- nodes: KR:act:010513:20261209#193-1
def mergerMethodPermitted (f : MergerMethodFacts) : Bool :=
  BODY

structure DecreeMergerTerms where
  distributesProfitsDueToInvestmentTrustMerger : Bool
  includesProfitDistributionLimit : Bool
  changesInvestmentTrustContractPeriodOrAccountingPeriodDueToMerger : Bool
  includesThosePeriodChanges : Bool
  changesRemunerationOrRedemptionFeesEtc : Bool
  includesThoseRemunerationOrFeeChanges : Bool
  includesValuationOfInvestmentTrustPropertyForCalculatingBeneficiarySecurityMergerPrice : Bool
  issuesBeneficiarySecuritiesDueToMerger : Bool
  includesTreatmentOfFractionBelowOneUnit : Bool

-- nodes: KR:decree:010817:20261209#226-1 KR:decree:010817:20261209#226-1-1 KR:decree:010817:20261209#226-1-2 KR:decree:010817:20261209#226-1-3 KR:decree:010817:20261209#226-1-4 KR:decree:010817:20261209#226-1-5
def decreeMergerTermsSatisfied (f : DecreeMergerTerms) : Bool :=
  BODY

structure ActMergerTerms where
  includesIncreasedTrustPrincipalValueAndBeneficiarySecurityUnitsOfSurvivingTrustDueToMerger : Bool
  includesAllocationOfBeneficiarySecuritiesIssuedToBeneficiariesOfExtinguishedTrustDueToMerger : Bool
  paysCashToBeneficiariesOfExtinguishedTrustDueToMerger : Bool
  includesDetailsOfThatCashPayment : Bool
  includesMeetingDateOfEachMergingInvestmentTrustBeneficiaryMeeting : Bool
  includesMergerDate : Bool
  changesTrustContractOfSurvivingTrustDueToMerger : Bool
  includesThoseTrustContractChanges : Bool

-- nodes: KR:act:010513:20261209#193-2-1 KR:act:010513:20261209#193-2-2 KR:act:010513:20261209#193-2-3 KR:act:010513:20261209#193-2-5 KR:act:010513:20261209#193-2-6 KR:act:010513:20261209#193-2-7 KR:decree:010817:20261209#225_2-2-1 KR:decree:010817:20261209#226-1
def mergerTermsExcludingMeetingDateSatisfied (f : ActMergerTerms) (d : DecreeMergerTerms) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#193-2 KR:act:010513:20261209#193-2-1 KR:act:010513:20261209#193-2-2 KR:act:010513:20261209#193-2-3 KR:act:010513:20261209#193-2-4 KR:act:010513:20261209#193-2-5 KR:act:010513:20261209#193-2-6 KR:act:010513:20261209#193-2-7 KR:decree:010817:20261209#226-1
def mergerPlanTermsSatisfied (f : ActMergerTerms) (d : DecreeMergerTerms) : Bool :=
  BODY

structure SmallMergerFacts where
  managerEstablishedInvestmentTrust : Bool
  atLeastOneMergingInvestmentTrustMeets223Item3Or4 : Bool
  sameFundTypeUnderAct229BetweenMergingInvestmentTrusts : Bool
  similarInvestmentTargetAssetsEtcUnderFundRulesBetweenMergingInvestmentTrusts : Bool
  atLeastOneMergingInvestmentTrustMeetsNeither223Item3Nor4 : Bool
  obtainedFscConfirmationBeforeMergerOnMergerRatioAdequacy : Bool
  obtainedFscConfirmationBeforeMergerOnOtherFscNotifiedMatters : Bool

-- nodes: KR:decree:010817:20261209#225_2-1 KR:decree:010817:20261209#225_2-1-1 KR:decree:010817:20261209#225_2-1-2 KR:decree:010817:20261209#225_2-1-3
def decreeSmallMergerExemptionGround (f : SmallMergerFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#225_2-1
def decreeSmallMergerConfirmationSatisfied (f : SmallMergerFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#193-2 KR:decree:010817:20261209#225_2-1
def smallMergerExemptionRequirements (f : SmallMergerFacts) : Bool :=
  BODY

structure MergerPlanProcedureFacts where
  managerEstablishedInvestmentTrust : Bool
  intendsToMergeInvestmentTrustUnderParagraph1 : Bool
  preparedMergerPlanStatingRequiredMatters : Bool
  obtainedResolutionOfEachMergingInvestmentTrustBeneficiaryMeeting : Bool

-- nodes: KR:act:010513:20261209#193-2 KR:decree:010817:20261209#225_2-1
def mergerPlanAndMeetingDutySatisfied (f : MergerPlanProcedureFacts) (a : ActMergerTerms) (d : DecreeMergerTerms) (s : SmallMergerFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#193-4
def documentRetentionPeriodSatisfied (calendarWeeksBeforeBeneficiaryMeetingDate : Nat) (calendarMonthsAfterMerger : Nat) : Bool :=
  BODY

structure MergerDocumentFacts where
  managerEstablishedInvestmentTrust : Bool
  keptThroughoutTwoWeeksBeforeBeneficiaryMeetingUntilSixMonthsAfterMerger : Bool
  keptAtHeadOfficeAndOfficesOfInvestmentTraderOrBroker : Bool
  keptFinalSettlementDocumentsOfEachMergingInvestmentTrust : Bool
  keptWrittenAllocationDetailsAndReasonsOfBeneficiaryCertificatesIssuedToBeneficiariesOfExtinguishedTrustDueToMerger : Bool
  keptMergerPlan : Bool

-- nodes: KR:act:010513:20261209#193-4 KR:act:010513:20261209#193-4-1 KR:act:010513:20261209#193-4-2 KR:act:010513:20261209#193-4-3
def mergerDocumentKeepingDutySatisfied (f : MergerDocumentFacts) : Bool :=
  BODY

structure MergerDocumentAccessFacts where
  beneficiaryOfThatInvestmentTrust : Bool
  creditorOfThatInvestmentTrust : Bool
  duringBusinessHours : Bool
  requestsInspectionOfThoseDocuments : Bool
  requestsCopyOrExtractOfThoseDocuments : Bool

-- nodes: KR:act:010513:20261209#193-4
def mergerDocumentInspectionPermitted (f : MergerDocumentAccessFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#193-4
def mergerDocumentCopyOrExtractRequestPermitted (f : MergerDocumentAccessFacts) : Bool :=
  BODY

structure MergerReportFacts where
  managerEstablishedInvestmentTrust : Bool
  mergedInvestmentTrustUnderParagraph1 : Bool
  reportedThatMergerToFscWithoutDelay : Bool
  beneficiarySecuritiesOfMergingInvestmentTrustListedOnSecuritiesMarket : Bool
  reportedThatMergerAlsoToExchange : Bool

-- nodes: KR:act:010513:20261209#193-5
def mergerReportDutySatisfied (f : MergerReportFacts) : Bool :=
  BODY

structure MergerEffectFacts where
  managerOfSurvivingInvestmentTrustReportedToFscUnderParagraph5 : Bool

-- nodes: KR:act:010513:20261209#193-6
def mergerEffective (f : MergerEffectFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#193-6
def extinguishedInvestmentTrustDeemedTerminated (f : MergerEffectFacts) : Bool :=
  BODY

structure MergerSuccessionFacts where
  investmentTrustSurvivesAfterMerger : Bool
  rightsAndDutiesBelongToInvestmentTrustExtinguishedDueToMerger : Bool

-- nodes: KR:act:010513:20261209#193-7
def mergerSuccessionApplies (f : MergerSuccessionFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#225_2-2
def writtenNoticeAtLeastTwentyDaysBeforeMerger (daysBeforeMergerDate : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#225_2-2
def publicationTwentyDaysBeforeMerger (daysBeforeMergerDate : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#225_2-2
def ownsAtMostOneHundredthOfIssuedUnits (beneficiaryOwnedUnits totalIssuedBeneficiarySecurityUnits : Nat) : Bool :=
  BODY

structure SpecialMergerNoticeFacts where
  managerMergesInvestmentTrustUnder193_2Proviso : Bool
  gaveWrittenNoticeToBeneficiaryAtLeastTwentyDaysBeforeMerger : Bool
  beneficiaryOwnsAtMostOneHundredthOfTotalIssuedBeneficiarySecurityUnits : Bool
  publishedRequiredMattersUnderAct89_2MethodsTwentyDaysBeforeMerger : Bool
  includesBeneficiarySecurityPurchaseClaimRightUnderAct191_1_2 : Bool
  managerNotifiesBeneficiaryUnderDecree225_2_2 : Bool
  entrustedThatNotificationWorkToElectronicRegistrationInstitution : Bool

-- nodes: KR:decree:010817:20261209#225_2-2-1 KR:decree:010817:20261209#225_2-2-2 KR:act:010513:20261209#193-2-7 KR:decree:010817:20261209#226-1
def decreeSpecialMergerNoticeContentsSatisfied (f : SpecialMergerNoticeFacts) (a : ActMergerTerms) (d : DecreeMergerTerms) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#225_2-2 KR:decree:010817:20261209#225_2-2-1 KR:decree:010817:20261209#225_2-2-2
def decreeSpecialMergerNoticeDutySatisfied (f : SpecialMergerNoticeFacts) (a : ActMergerTerms) (d : DecreeMergerTerms) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#225_2-3
def decreeSpecialMergerNoticeEntrustmentSatisfied (f : SpecialMergerNoticeFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#193-2 KR:decree:010817:20261209#225_2-2 KR:decree:010817:20261209#225_2-3
def specialMergerNoticeProcedureSatisfied (f : SpecialMergerNoticeFacts) (a : ActMergerTerms) (d : DecreeMergerTerms) : Bool :=
  BODY

structure MergerValuationFacts where
  totalAssetsOnBalanceSheetOfDayBeforeInvestmentTrustMerger : Int
  totalLiabilitiesOnBalanceSheetOfDayBeforeInvestmentTrustMerger : Int
  basisUsedToCalculateBeneficiarySecurityMergerPrice : Int

-- nodes: KR:decree:010817:20261209#226-2
def decreeMergerPriceBasis (f : MergerValuationFacts) : Int :=
  f.totalAssetsOnBalanceSheetOfDayBeforeInvestmentTrustMerger - f.totalLiabilitiesOnBalanceSheetOfDayBeforeInvestmentTrustMerger

-- nodes: KR:act:010513:20261209#193-8 KR:decree:010817:20261209#226-2
def mergerPriceBasisSatisfied (f : MergerValuationFacts) : Bool :=
  BODY

structure MeetingSummonsFacts where
  beneficiaryMeetingSummonsStatesMainContentsOfMergerPlan : Bool

-- nodes: KR:decree:010817:20261209#226-3
def decreeMeetingSummonsSatisfied (f : MeetingSummonsFacts) : Bool :=
  BODY

structure MergerApprovalNoticeFacts where
  managerObtainedBeneficiaryMeetingApprovalOfAct193_2Items1Through6AndDecree226_1Items : Bool
  notifiedBeneficiariesOfApprovedContentsWithoutDelay : Bool
  managerNotifiesBeneficiariesUnderDecree226_4 : Bool
  entrustedThatNotificationWorkToElectronicRegistrationInstitution : Bool

-- nodes: KR:decree:010817:20261209#226-4
def decreeApprovalNoticeSatisfied (f : MergerApprovalNoticeFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#226-5
def decreeApprovalNoticeEntrustmentSatisfied (f : MergerApprovalNoticeFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#193-8 KR:decree:010817:20261209#226-4 KR:decree:010817:20261209#226-5
def mergerApprovalNoticeProcedureSatisfied (f : MergerApprovalNoticeFacts) : Bool :=
  BODY

end KR.Act_010513.Art_193
