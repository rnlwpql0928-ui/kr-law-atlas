/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=193 block_sha256=be42b7c9a8f35c8efaabe1db5157b641300ef71ef589a935fc7a0ce09bba3a8c
@source law_id=010817 mst=292487 ef_yd=20261209 article=225_2 block_sha256=4102a6f1d421f54f1ef8a14e3909923de32820dfa300f6e9d16b5325360f1bb1
@source law_id=010817 mst=292487 ef_yd=20261209 article=226 block_sha256=aabd8d2754789f443fb092b231f246c3c658306c7b6514af7909e36fb78ff5ef
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_193

structure MergerMethodFacts where
  managerEstablishedInvestmentTrust : Bool
  mergesInvestmentTrustByAbsorbingAnotherInvestmentTrustManagedByThatManager : Bool

def mergerMethodPermitted (f : MergerMethodFacts) : Bool :=
  f.managerEstablishedInvestmentTrust && f.mergesInvestmentTrustByAbsorbingAnotherInvestmentTrustManagedByThatManager

example : mergerMethodPermitted ⟨true, true⟩ = true := by decide
example : mergerMethodPermitted ⟨true, false⟩ = false := by decide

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

def decreeMergerTermsSatisfied (f : DecreeMergerTerms) : Bool :=
  (!f.distributesProfitsDueToInvestmentTrustMerger || f.includesProfitDistributionLimit) && (!f.changesInvestmentTrustContractPeriodOrAccountingPeriodDueToMerger || f.includesThosePeriodChanges) && (!f.changesRemunerationOrRedemptionFeesEtc || f.includesThoseRemunerationOrFeeChanges) && f.includesValuationOfInvestmentTrustPropertyForCalculatingBeneficiarySecurityMergerPrice && (!f.issuesBeneficiarySecuritiesDueToMerger || f.includesTreatmentOfFractionBelowOneUnit)

example : decreeMergerTermsSatisfied ⟨true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : decreeMergerTermsSatisfied ⟨true, true, true, true, true, true, true, true, false⟩ = false := by decide

structure ActMergerTerms where
  includesIncreasedTrustPrincipalValueAndBeneficiarySecurityUnitsOfSurvivingTrustDueToMerger : Bool
  includesAllocationOfBeneficiarySecuritiesIssuedToBeneficiariesOfExtinguishedTrustDueToMerger : Bool
  paysCashToBeneficiariesOfExtinguishedTrustDueToMerger : Bool
  includesDetailsOfThatCashPayment : Bool
  includesMeetingDateOfEachMergingInvestmentTrustBeneficiaryMeeting : Bool
  includesMergerDate : Bool
  changesTrustContractOfSurvivingTrustDueToMerger : Bool
  includesThoseTrustContractChanges : Bool

def mergerTermsExcludingMeetingDateSatisfied (f : ActMergerTerms) (d : DecreeMergerTerms) : Bool :=
  f.includesIncreasedTrustPrincipalValueAndBeneficiarySecurityUnitsOfSurvivingTrustDueToMerger && f.includesAllocationOfBeneficiarySecuritiesIssuedToBeneficiariesOfExtinguishedTrustDueToMerger && (!f.paysCashToBeneficiariesOfExtinguishedTrustDueToMerger || f.includesDetailsOfThatCashPayment) && f.includesMergerDate && (!f.changesTrustContractOfSurvivingTrustDueToMerger || f.includesThoseTrustContractChanges) && decreeMergerTermsSatisfied d

example : mergerTermsExcludingMeetingDateSatisfied ⟨true, true, false, false, false, true, false, false⟩ ⟨false, false, false, false, false, false, true, false, false⟩ = true := by decide
example : mergerTermsExcludingMeetingDateSatisfied ⟨false, true, false, false, false, true, false, false⟩ ⟨false, false, false, false, false, false, true, false, false⟩ = false := by decide

def mergerPlanTermsSatisfied (f : ActMergerTerms) (d : DecreeMergerTerms) : Bool :=
  mergerTermsExcludingMeetingDateSatisfied f d && f.includesMeetingDateOfEachMergingInvestmentTrustBeneficiaryMeeting

example : mergerPlanTermsSatisfied ⟨true, true, false, false, true, true, false, false⟩ ⟨false, false, false, false, false, false, true, false, false⟩ = true := by decide
example : mergerPlanTermsSatisfied ⟨true, true, false, false, false, true, false, false⟩ ⟨false, false, false, false, false, false, true, false, false⟩ = false := by decide

structure SmallMergerFacts where
  managerEstablishedInvestmentTrust : Bool
  atLeastOneMergingInvestmentTrustMeets223Item3Or4 : Bool
  sameFundTypeUnderAct229BetweenMergingInvestmentTrusts : Bool
  similarInvestmentTargetAssetsEtcUnderFundRulesBetweenMergingInvestmentTrusts : Bool
  atLeastOneMergingInvestmentTrustMeetsNeither223Item3Nor4 : Bool
  obtainedFscConfirmationBeforeMergerOnMergerRatioAdequacy : Bool
  obtainedFscConfirmationBeforeMergerOnOtherFscNotifiedMatters : Bool

def decreeSmallMergerExemptionGround (f : SmallMergerFacts) : Bool :=
  f.atLeastOneMergingInvestmentTrustMeets223Item3Or4 && f.sameFundTypeUnderAct229BetweenMergingInvestmentTrusts && f.similarInvestmentTargetAssetsEtcUnderFundRulesBetweenMergingInvestmentTrusts

example : decreeSmallMergerExemptionGround ⟨false, true, true, true, true, false, false⟩ = true := by decide
example : decreeSmallMergerExemptionGround ⟨true, true, true, false, false, true, true⟩ = false := by decide

def decreeSmallMergerConfirmationSatisfied (f : SmallMergerFacts) : Bool :=
  !(f.managerEstablishedInvestmentTrust && decreeSmallMergerExemptionGround f && f.atLeastOneMergingInvestmentTrustMeetsNeither223Item3Nor4) || (f.obtainedFscConfirmationBeforeMergerOnMergerRatioAdequacy && f.obtainedFscConfirmationBeforeMergerOnOtherFscNotifiedMatters)

example : decreeSmallMergerConfirmationSatisfied ⟨true, true, true, true, true, true, true⟩ = true := by decide
example : decreeSmallMergerConfirmationSatisfied ⟨true, true, true, true, true, true, false⟩ = false := by decide
example : decreeSmallMergerConfirmationSatisfied ⟨true, false, true, true, true, false, false⟩ = true := by decide
example : decreeSmallMergerConfirmationSatisfied ⟨false, true, true, true, true, false, false⟩ = true := by decide

def smallMergerExemptionRequirements (f : SmallMergerFacts) : Bool :=
  f.managerEstablishedInvestmentTrust && decreeSmallMergerExemptionGround f && decreeSmallMergerConfirmationSatisfied f

example : smallMergerExemptionRequirements ⟨true, true, true, true, true, true, true⟩ = true := by decide
example : smallMergerExemptionRequirements ⟨true, true, true, true, true, true, false⟩ = false := by decide
example : smallMergerExemptionRequirements ⟨false, true, true, true, false, false, false⟩ = false := by decide

structure MergerPlanProcedureFacts where
  managerEstablishedInvestmentTrust : Bool
  intendsToMergeInvestmentTrustUnderParagraph1 : Bool
  preparedMergerPlanStatingRequiredMatters : Bool
  obtainedResolutionOfEachMergingInvestmentTrustBeneficiaryMeeting : Bool

def mergerPlanAndMeetingDutySatisfied (f : MergerPlanProcedureFacts) (a : ActMergerTerms) (d : DecreeMergerTerms) (s : SmallMergerFacts) : Bool :=
  !(f.managerEstablishedInvestmentTrust && f.intendsToMergeInvestmentTrustUnderParagraph1) || (f.preparedMergerPlanStatingRequiredMatters && mergerPlanTermsSatisfied a d && f.obtainedResolutionOfEachMergingInvestmentTrustBeneficiaryMeeting) || smallMergerExemptionRequirements s

example : mergerPlanAndMeetingDutySatisfied ⟨true, true, false, false⟩ ⟨false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false⟩ ⟨true, true, true, true, false, false, false⟩ = true := by decide
example : mergerPlanAndMeetingDutySatisfied ⟨true, true, false, false⟩ ⟨false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false⟩ ⟨true, true, false, true, false, false, false⟩ = false := by decide

def documentRetentionPeriodSatisfied (calendarWeeksBeforeBeneficiaryMeetingDate : Nat) (calendarMonthsAfterMerger : Nat) : Bool :=
  calendarWeeksBeforeBeneficiaryMeetingDate >= 2 && calendarMonthsAfterMerger >= 6

example : documentRetentionPeriodSatisfied 2 6 = true := by decide
example : documentRetentionPeriodSatisfied 1 6 = false := by decide

structure MergerDocumentFacts where
  managerEstablishedInvestmentTrust : Bool
  keptThroughoutTwoWeeksBeforeBeneficiaryMeetingUntilSixMonthsAfterMerger : Bool
  keptAtHeadOfficeAndOfficesOfInvestmentTraderOrBroker : Bool
  keptFinalSettlementDocumentsOfEachMergingInvestmentTrust : Bool
  keptWrittenAllocationDetailsAndReasonsOfBeneficiaryCertificatesIssuedToBeneficiariesOfExtinguishedTrustDueToMerger : Bool
  keptMergerPlan : Bool

def mergerDocumentKeepingDutySatisfied (f : MergerDocumentFacts) : Bool :=
  !f.managerEstablishedInvestmentTrust || (f.keptThroughoutTwoWeeksBeforeBeneficiaryMeetingUntilSixMonthsAfterMerger && f.keptAtHeadOfficeAndOfficesOfInvestmentTraderOrBroker && f.keptFinalSettlementDocumentsOfEachMergingInvestmentTrust && f.keptWrittenAllocationDetailsAndReasonsOfBeneficiaryCertificatesIssuedToBeneficiariesOfExtinguishedTrustDueToMerger && f.keptMergerPlan)

example : mergerDocumentKeepingDutySatisfied ⟨true, true, true, true, true, true⟩ = true := by decide
example : mergerDocumentKeepingDutySatisfied ⟨true, true, true, true, false, true⟩ = false := by decide

structure MergerDocumentAccessFacts where
  beneficiaryOfThatInvestmentTrust : Bool
  creditorOfThatInvestmentTrust : Bool
  duringBusinessHours : Bool
  requestsInspectionOfThoseDocuments : Bool
  requestsCopyOrExtractOfThoseDocuments : Bool

def mergerDocumentInspectionPermitted (f : MergerDocumentAccessFacts) : Bool :=
  (f.beneficiaryOfThatInvestmentTrust || f.creditorOfThatInvestmentTrust) && f.duringBusinessHours && f.requestsInspectionOfThoseDocuments

example : mergerDocumentInspectionPermitted ⟨false, true, true, true, false⟩ = true := by decide
example : mergerDocumentInspectionPermitted ⟨false, true, false, true, false⟩ = false := by decide

def mergerDocumentCopyOrExtractRequestPermitted (f : MergerDocumentAccessFacts) : Bool :=
  (f.beneficiaryOfThatInvestmentTrust || f.creditorOfThatInvestmentTrust) && f.duringBusinessHours && f.requestsCopyOrExtractOfThoseDocuments

example : mergerDocumentCopyOrExtractRequestPermitted ⟨true, false, true, false, true⟩ = true := by decide
example : mergerDocumentCopyOrExtractRequestPermitted ⟨true, false, false, false, true⟩ = false := by decide
example : mergerDocumentCopyOrExtractRequestPermitted ⟨false, false, true, false, true⟩ = false := by decide

structure MergerReportFacts where
  managerEstablishedInvestmentTrust : Bool
  mergedInvestmentTrustUnderParagraph1 : Bool
  reportedThatMergerToFscWithoutDelay : Bool
  beneficiarySecuritiesOfMergingInvestmentTrustListedOnSecuritiesMarket : Bool
  reportedThatMergerAlsoToExchange : Bool

def mergerReportDutySatisfied (f : MergerReportFacts) : Bool :=
  !(f.managerEstablishedInvestmentTrust && f.mergedInvestmentTrustUnderParagraph1) || (f.reportedThatMergerToFscWithoutDelay && (!f.beneficiarySecuritiesOfMergingInvestmentTrustListedOnSecuritiesMarket || f.reportedThatMergerAlsoToExchange))

example : mergerReportDutySatisfied ⟨true, true, true, true, true⟩ = true := by decide
example : mergerReportDutySatisfied ⟨true, true, true, true, false⟩ = false := by decide

structure MergerEffectFacts where
  managerOfSurvivingInvestmentTrustReportedToFscUnderParagraph5 : Bool

def mergerEffective (f : MergerEffectFacts) : Bool :=
  f.managerOfSurvivingInvestmentTrustReportedToFscUnderParagraph5

example : mergerEffective ⟨true⟩ = true := by decide
example : mergerEffective ⟨false⟩ = false := by decide

def extinguishedInvestmentTrustDeemedTerminated (f : MergerEffectFacts) : Bool :=
  mergerEffective f

example : extinguishedInvestmentTrustDeemedTerminated ⟨true⟩ = true := by decide
example : extinguishedInvestmentTrustDeemedTerminated ⟨false⟩ = false := by decide

structure MergerSuccessionFacts where
  investmentTrustSurvivesAfterMerger : Bool
  rightsAndDutiesBelongToInvestmentTrustExtinguishedDueToMerger : Bool

def mergerSuccessionApplies (f : MergerSuccessionFacts) : Bool :=
  f.investmentTrustSurvivesAfterMerger && f.rightsAndDutiesBelongToInvestmentTrustExtinguishedDueToMerger

example : mergerSuccessionApplies ⟨true, true⟩ = true := by decide
example : mergerSuccessionApplies ⟨true, false⟩ = false := by decide

def writtenNoticeAtLeastTwentyDaysBeforeMerger (daysBeforeMergerDate : Nat) : Bool :=
  daysBeforeMergerDate >= 20

example : writtenNoticeAtLeastTwentyDaysBeforeMerger 20 = true := by decide
example : writtenNoticeAtLeastTwentyDaysBeforeMerger 19 = false := by decide

def publicationTwentyDaysBeforeMerger (daysBeforeMergerDate : Nat) : Bool :=
  decide (20 ≤ daysBeforeMergerDate)

example : publicationTwentyDaysBeforeMerger 20 = true := by decide
example : publicationTwentyDaysBeforeMerger 19 = false := by decide
example : publicationTwentyDaysBeforeMerger 25 = true := by decide

def ownsAtMostOneHundredthOfIssuedUnits (beneficiaryOwnedUnits totalIssuedBeneficiarySecurityUnits : Nat) : Bool :=
  beneficiaryOwnedUnits * 100 <= totalIssuedBeneficiarySecurityUnits

example : ownsAtMostOneHundredthOfIssuedUnits 1 100 = true := by decide
example : ownsAtMostOneHundredthOfIssuedUnits 2 100 = false := by decide

structure SpecialMergerNoticeFacts where
  managerMergesInvestmentTrustUnder193_2Proviso : Bool
  gaveWrittenNoticeToBeneficiaryAtLeastTwentyDaysBeforeMerger : Bool
  beneficiaryOwnsAtMostOneHundredthOfTotalIssuedBeneficiarySecurityUnits : Bool
  publishedRequiredMattersUnderAct89_2MethodsTwentyDaysBeforeMerger : Bool
  includesBeneficiarySecurityPurchaseClaimRightUnderAct191_1_2 : Bool
  managerNotifiesBeneficiaryUnderDecree225_2_2 : Bool
  entrustedThatNotificationWorkToElectronicRegistrationInstitution : Bool

def decreeSpecialMergerNoticeContentsSatisfied (f : SpecialMergerNoticeFacts) (a : ActMergerTerms) (d : DecreeMergerTerms) : Bool :=
  mergerTermsExcludingMeetingDateSatisfied a d && f.includesBeneficiarySecurityPurchaseClaimRightUnderAct191_1_2

example : decreeSpecialMergerNoticeContentsSatisfied ⟨true, true, false, false, true, true, true⟩ ⟨true, true, false, false, false, true, false, false⟩ ⟨false, false, false, false, false, false, true, false, false⟩ = true := by decide
example : decreeSpecialMergerNoticeContentsSatisfied ⟨true, true, false, false, false, true, true⟩ ⟨true, true, false, false, false, true, false, false⟩ ⟨false, false, false, false, false, false, true, false, false⟩ = false := by decide

def decreeSpecialMergerNoticeDutySatisfied (f : SpecialMergerNoticeFacts) (a : ActMergerTerms) (d : DecreeMergerTerms) : Bool :=
  !f.managerMergesInvestmentTrustUnder193_2Proviso || (decreeSpecialMergerNoticeContentsSatisfied f a d && (f.gaveWrittenNoticeToBeneficiaryAtLeastTwentyDaysBeforeMerger || (f.beneficiaryOwnsAtMostOneHundredthOfTotalIssuedBeneficiarySecurityUnits && f.publishedRequiredMattersUnderAct89_2MethodsTwentyDaysBeforeMerger)))

example : decreeSpecialMergerNoticeDutySatisfied ⟨true, false, true, true, true, false, false⟩ ⟨true, true, false, false, false, true, false, false⟩ ⟨false, false, false, false, false, false, true, false, false⟩ = true := by decide
example : decreeSpecialMergerNoticeDutySatisfied ⟨true, false, false, true, true, false, false⟩ ⟨true, true, false, false, false, true, false, false⟩ ⟨false, false, false, false, false, false, true, false, false⟩ = false := by decide

def decreeSpecialMergerNoticeEntrustmentSatisfied (f : SpecialMergerNoticeFacts) : Bool :=
  !f.managerNotifiesBeneficiaryUnderDecree225_2_2 || f.entrustedThatNotificationWorkToElectronicRegistrationInstitution

example : decreeSpecialMergerNoticeEntrustmentSatisfied ⟨true, true, false, false, true, true, true⟩ = true := by decide
example : decreeSpecialMergerNoticeEntrustmentSatisfied ⟨true, true, false, false, true, true, false⟩ = false := by decide

def specialMergerNoticeProcedureSatisfied (f : SpecialMergerNoticeFacts) (a : ActMergerTerms) (d : DecreeMergerTerms) : Bool :=
  decreeSpecialMergerNoticeDutySatisfied f a d && decreeSpecialMergerNoticeEntrustmentSatisfied f

example : specialMergerNoticeProcedureSatisfied ⟨true, true, false, false, true, true, true⟩ ⟨true, true, false, false, false, true, false, false⟩ ⟨false, false, false, false, false, false, true, false, false⟩ = true := by decide
example : specialMergerNoticeProcedureSatisfied ⟨true, true, false, false, true, true, false⟩ ⟨true, true, false, false, false, true, false, false⟩ ⟨false, false, false, false, false, false, true, false, false⟩ = false := by decide

structure MergerValuationFacts where
  totalAssetsOnBalanceSheetOfDayBeforeInvestmentTrustMerger : Int
  totalLiabilitiesOnBalanceSheetOfDayBeforeInvestmentTrustMerger : Int
  basisUsedToCalculateBeneficiarySecurityMergerPrice : Int

def decreeMergerPriceBasis (f : MergerValuationFacts) : Int :=
  f.totalAssetsOnBalanceSheetOfDayBeforeInvestmentTrustMerger - f.totalLiabilitiesOnBalanceSheetOfDayBeforeInvestmentTrustMerger

def mergerPriceBasisSatisfied (f : MergerValuationFacts) : Bool :=
  f.basisUsedToCalculateBeneficiarySecurityMergerPrice == decreeMergerPriceBasis f

example : mergerPriceBasisSatisfied ⟨100, 40, 60⟩ = true := by decide
example : mergerPriceBasisSatisfied ⟨100, 40, 59⟩ = false := by decide

structure MeetingSummonsFacts where
  beneficiaryMeetingSummonsStatesMainContentsOfMergerPlan : Bool

def decreeMeetingSummonsSatisfied (f : MeetingSummonsFacts) : Bool :=
  f.beneficiaryMeetingSummonsStatesMainContentsOfMergerPlan

example : decreeMeetingSummonsSatisfied ⟨true⟩ = true := by decide
example : decreeMeetingSummonsSatisfied ⟨false⟩ = false := by decide

structure MergerApprovalNoticeFacts where
  managerObtainedBeneficiaryMeetingApprovalOfAct193_2Items1Through6AndDecree226_1Items : Bool
  notifiedBeneficiariesOfApprovedContentsWithoutDelay : Bool
  managerNotifiesBeneficiariesUnderDecree226_4 : Bool
  entrustedThatNotificationWorkToElectronicRegistrationInstitution : Bool

def decreeApprovalNoticeSatisfied (f : MergerApprovalNoticeFacts) : Bool :=
  !f.managerObtainedBeneficiaryMeetingApprovalOfAct193_2Items1Through6AndDecree226_1Items || f.notifiedBeneficiariesOfApprovedContentsWithoutDelay

example : decreeApprovalNoticeSatisfied ⟨true, true, true, true⟩ = true := by decide
example : decreeApprovalNoticeSatisfied ⟨true, false, false, false⟩ = false := by decide

def decreeApprovalNoticeEntrustmentSatisfied (f : MergerApprovalNoticeFacts) : Bool :=
  !f.managerNotifiesBeneficiariesUnderDecree226_4 || f.entrustedThatNotificationWorkToElectronicRegistrationInstitution

example : decreeApprovalNoticeEntrustmentSatisfied ⟨true, true, true, true⟩ = true := by decide
example : decreeApprovalNoticeEntrustmentSatisfied ⟨true, true, true, false⟩ = false := by decide

def mergerApprovalNoticeProcedureSatisfied (f : MergerApprovalNoticeFacts) : Bool :=
  decreeApprovalNoticeSatisfied f && decreeApprovalNoticeEntrustmentSatisfied f

example : mergerApprovalNoticeProcedureSatisfied ⟨true, true, true, true⟩ = true := by decide
example : mergerApprovalNoticeProcedureSatisfied ⟨true, true, true, false⟩ = false := by decide

end KR.Act_010513.Art_193
