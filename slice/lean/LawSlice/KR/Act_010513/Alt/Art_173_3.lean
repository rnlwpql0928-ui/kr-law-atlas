-- 나 쪽(Gemini 4 Neon, AIS. 마지막 함수 retentionAndDisclosureSatisfied만 AIS 답이 잘려 웹 제미나이로 받음)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 8묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_173_3

namespace KR.Act_010513.Art_173_3.Alt

open LawSlice
open KR.Act_010513.Art_173_3

def decreeExcludedPerson (f : ExcludedPersonFacts) : Bool :=
  f.underDecree10Para1Items1Through3 ||
  f.underDecree10Para3Items1Through14 ||
  ((f.moneyEtcPoolingManagementAndDistributionOperatorUnderAct6Para5Item1 || f.poolingVehicle) && !f.individualInvestmentAssociation) ||
  f.investmentPurposeCompany ||
  f.smeAgency ||
  (f.foreignPerson && f.equivalentToListedPersons)

def decreeRelatedTransfer (f : RelatedTransferFacts) : Bool :=
  f.specificSecurityTransferUnderShareAcquisitionOrTransferContract &&
  f.relatedToLargestShareholderChangeShareTransferContract &&
  f.specialRelatedPartyOfLargestShareholderChangeShareTransferContractTransferorAndItsTransferee

def decreeReorganizationTrade (f : ReorganizationFacts) : Bool :=
  f.specificSecurityAcquisitionTransferOrDisposal &&
  (f.merger ||
   f.splitOrSplitMerger ||
   f.comprehensiveShareExchangeOrTransfer ||
   f.underDecree171Para2)

def decreeExcludedTrade (majorShareholder : Bool) (f : ExcludedTradeFacts) (related : RelatedTransferFacts) (reorg : ReorganizationFacts) : Bool :=
  f.underDecree198Items1Through12 ||
  f.acquisitionByInheritance ||
  f.acquisitionByStockDividend ||
  f.acquisitionOfNewIssue ||
  f.acquisitionByTenderOffer ||
  f.specificSecurityTransferUnderLargestShareholderChangeShareTransferContract ||
  decreeRelatedTransfer related ||
  f.specificSecurityDisposalByCreditorSecurityInterestEnforcement ||
  decreeReorganizationTrade reorg ||
  (majorShareholder && f.saleToFundAuthorizedInheritanceTaxInstallments) ||
  (f.noRiskOfUndisclosedMaterialInfoUse && f.noticeDesignatedTradeReason)

def decreeTradePeriodWithinLimit (periodDays : Nat) : Bool :=
  decide (periodDays ≤ 30)

def decreePlanFieldsComplete (f : PlanFields) : Bool :=
  f.purposePresent &&
  f.pricePresent &&
  f.quantityPresent &&
  f.periodPresent &&
  f.periodWithinLimit &&
  f.securityTypePresent &&
  f.securityIssuePresent &&
  f.reporterDetailsPresent &&
  f.noticeFieldsComplete

def decreeReportTimely (daysBeforeStart : Int) : Bool :=
  decide (Int.ofNat decreeReportLeadDays ≤ daysBeforeStart)

def decreeQuantityBelowThreshold (combinedQuantity totalQuantity : Nat) : Bool :=
  decide (combinedQuantity * 100 < totalQuantity)

def decreeAmountBelowThreshold (combinedAmountWon : Nat) : Bool :=
  decide (combinedAmountWon < 5000000000)

def decreeSmallScale (combinedPlanAndPriorSixMonthsFromPlanStartQuantityBelowOnePercentOfTotalSpecificSecurities combinedPlanAndPriorSixMonthsFromPlanStartAmountBelowFiveBillionWon : Bool) : Bool :=
  combinedPlanAndPriorSixMonthsFromPlanStartQuantityBelowOnePercentOfTotalSpecificSecurities && combinedPlanAndPriorSixMonthsFromPlanStartAmountBelowFiveBillionWon

def decreeDeviationWithinLimit (referenceTradeAmount differenceAmount : Nat) : Bool :=
  decide (differenceAmount * 100 ≤ referenceTradeAmount * 30)

def decreeDeviationPermitted (reportedPlan withinAmountLimit : Bool) : Bool :=
  reportedPlan && withinAmountLimit

def decreeDetailedWithdrawalReason (f : WithdrawalReasons) : Bool :=
  f.rehabilitationOpened ||
  f.bankruptcyOpened ||
  f.jointManagementOpened ||
  f.mainCreditorBankManagementOpened ||
  f.specificSecurityPriceMovedFromLastClosingPriceBeforePlanReportDateAtLeastSfcNotifiedRange ||
  (f.recognizedDifficultyForTradePlanReporterToComplyWithPlan && f.noticeDesignatedDifficulty)

def decreeWithdrawalReason (f : WithdrawalReasons) : Bool :=
  f.death ||
  (f.rehabilitationOpened || f.bankruptcyOpened) ||
  (f.jointManagementOpened || f.mainCreditorBankManagementOpened) ||
  f.specificSecurityPriceMovedFromLastClosingPriceBeforePlanReportDateAtLeastSfcNotifiedRange ||
  (f.recognizedDifficultyForTradePlanReporterToComplyWithPlan && f.noticeDesignatedDifficulty)

def withdrawalLongLead (businessDaysUntilStart : Int) : Bool :=
  decide (Int.ofNat withdrawalReasonBusinessDays ≤ businessDaysUntilStart)

def decreeWithdrawalDeadlineMet (f : WithdrawalTimingFacts) : Bool :=
  if f.atLeastFiveBusinessDaysFromReasonToTradePeriodStart then
    f.byFifthBusinessDayFromReason && f.byThirdBusinessDayBeforeStart
  else
    f.byNextBusinessDayAfterReason

def decreeWithdrawalReportComplete (f : WithdrawalReportFacts) (timing : WithdrawalTimingFacts) : Bool :=
  decreeWithdrawalDeadlineMet timing &&
  f.submittedToSfc &&
  f.submittedToExchange &&
  f.planPresent &&
  f.reasonPresent &&
  f.noticeFieldsComplete

def statutoryDelegationLeadWithinRange (leadDays : Nat) : Bool :=
  decide (30 ≤ leadDays) && decide (leadDays ≤ 90)

def reportDeadlineMet (daysBeforeStart : Int) : Bool :=
  statutoryDelegationLeadWithinRange decreeReportLeadDays &&
  decreeReportTimely daysBeforeStart

def reportRequired (f : ReportTriggerFacts) (person : ExcludedPersonFacts) (trade : ExcludedTradeFacts) (related : RelatedTransferFacts) (reorg : ReorganizationFacts) : Bool :=
  f.stockListedCorporation &&
  (f.officer || f.majorShareholder) &&
  !(decreeExcludedPerson person) &&
  f.intendsSpecificSecurityTrade &&
  !(decreeExcludedTrade f.majorShareholder trade related reorg) &&
  !(decreeSmallScale f.combinedPlanAndPriorSixMonthsFromPlanStartQuantityBelowOnePercentOfTotalSpecificSecurities f.combinedPlanAndPriorSixMonthsFromPlanStartAmountBelowFiveBillionWon)

def reportSubmissionComplete (f : ReportSubmissionFacts) (plan : PlanFields) : Bool :=
  f.reportedToSfc && f.reportedToExchange && f.deadlineMet && decreePlanFieldsComplete plan

def newPlanReportProhibited (f : NewPlanFacts) : Bool :=
  f.reportedUnderFirstParagraph && f.withinReportThroughTradeEnd && f.newPlanReport

def planExecutionPermitted (f : PlanExecutionFacts) : Bool :=
  f.reportedPlan &&
    (f.followsPlan ||
      (f.necessaryReflectingMarketConditionsAtTradeTime &&
        decreeDeviationPermitted f.reportedPlan f.withinDecreeAmountLimit))

def withdrawalPermitted (f : WithdrawalFacts) (reasons : WithdrawalReasons) (report : WithdrawalReportFacts) (timing : WithdrawalTimingFacts) : Bool :=
  f.reportedPlan &&
    f.reportedToSfcBeforeWithdrawal &&
    f.reportedToExchangeBeforeWithdrawal &&
    (reasons.death ||
      (decreeDetailedWithdrawalReason reasons && decreeWithdrawalReportComplete report timing))

def retentionAndDisclosureSatisfied (f : DisclosureFacts) : Bool :=
  f.reportedUnderFirstParagraph &&
  f.sfcKeptThroughoutRequiredPeriod &&
  f.exchangeKeptThroughoutRequiredPeriod &&
  f.sfcPublishedViaWebsiteOrOther &&
  f.exchangePublishedViaWebsiteOrOther

end KR.Act_010513.Art_173_3.Alt
