/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=173_3 block_sha256=d02ddd12e1664a28f956b90f1b73fcea2dc9d9568ede5c2a81b3c61da0abb518
@source law_id=010817 mst=292487 ef_yd=20261209 article=200_3 block_sha256=e2ff3f0cb0c9a9cecc419b1ce99eb326282b9d887b823a5d689aa91c492ed89e
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_173_3

structure ExcludedPersonFacts where
  underDecree10Para1Items1Through3 : Bool
  underDecree10Para3Items1Through14 : Bool
  moneyEtcPoolingManagementAndDistributionOperatorUnderAct6Para5Item1 : Bool
  poolingVehicle : Bool
  individualInvestmentAssociation : Bool
  investmentPurposeCompany : Bool
  smeAgency : Bool
  foreignPerson : Bool
  equivalentToListedPersons : Bool

def decreeExcludedPerson (f : ExcludedPersonFacts) : Bool :=
  f.underDecree10Para1Items1Through3 || f.underDecree10Para3Items1Through14 ||
  f.moneyEtcPoolingManagementAndDistributionOperatorUnderAct6Para5Item1 || (f.poolingVehicle && !f.individualInvestmentAssociation) ||
  f.investmentPurposeCompany || f.smeAgency || (f.foreignPerson && f.equivalentToListedPersons)

example : decreeExcludedPerson ⟨true, false, false, false, false, false, false, false, false⟩ = true := by decide
example : decreeExcludedPerson ⟨false, true, false, false, false, false, false, false, false⟩ = true := by decide
example : decreeExcludedPerson ⟨false, false, true, false, false, false, false, false, false⟩ = true := by decide
example : decreeExcludedPerson ⟨false, false, false, true, false, false, false, false, false⟩ = true := by decide
example : decreeExcludedPerson ⟨false, false, false, true, true, false, false, false, false⟩ = false := by decide
example : decreeExcludedPerson ⟨false, false, false, false, false, true, false, false, false⟩ = true := by decide
example : decreeExcludedPerson ⟨false, false, false, false, false, false, true, false, false⟩ = true := by decide
example : decreeExcludedPerson ⟨false, false, false, false, false, false, false, true, true⟩ = true := by decide
example : decreeExcludedPerson ⟨false, false, false, false, false, false, false, true, false⟩ = false := by decide
example : decreeExcludedPerson ⟨false, false, false, false, false, false, false, false, true⟩ = false := by decide
example : decreeExcludedPerson ⟨false, false, false, false, false, false, false, false, false⟩ = false := by decide

structure RelatedTransferFacts where
  specificSecurityTransferUnderShareAcquisitionOrTransferContract : Bool
  relatedToLargestShareholderChangeShareTransferContract : Bool
  specialRelatedPartyOfLargestShareholderChangeShareTransferContractTransferorAndItsTransferee : Bool

def decreeRelatedTransfer (f : RelatedTransferFacts) : Bool :=
  f.specificSecurityTransferUnderShareAcquisitionOrTransferContract && f.relatedToLargestShareholderChangeShareTransferContract &&
  f.specialRelatedPartyOfLargestShareholderChangeShareTransferContractTransferorAndItsTransferee

example : decreeRelatedTransfer ⟨true, true, true⟩ = true := by decide
example : decreeRelatedTransfer ⟨true, true, false⟩ = false := by decide
example : decreeRelatedTransfer ⟨true, false, true⟩ = false := by decide
example : decreeRelatedTransfer ⟨false, true, true⟩ = false := by decide

structure ReorganizationFacts where
  specificSecurityAcquisitionTransferOrDisposal : Bool
  merger : Bool
  splitOrSplitMerger : Bool
  comprehensiveShareExchangeOrTransfer : Bool
  underDecree171Para2 : Bool

def decreeReorganizationTrade (f : ReorganizationFacts) : Bool :=
  f.specificSecurityAcquisitionTransferOrDisposal &&
  (f.merger || f.splitOrSplitMerger || f.comprehensiveShareExchangeOrTransfer || f.underDecree171Para2)

example : decreeReorganizationTrade ⟨true, true, false, false, false⟩ = true := by decide
example : decreeReorganizationTrade ⟨true, false, true, false, false⟩ = true := by decide
example : decreeReorganizationTrade ⟨true, false, false, true, false⟩ = true := by decide
example : decreeReorganizationTrade ⟨true, false, false, false, true⟩ = true := by decide
example : decreeReorganizationTrade ⟨false, true, false, false, false⟩ = false := by decide
example : decreeReorganizationTrade ⟨true, false, false, false, false⟩ = false := by decide

structure ExcludedTradeFacts where
  underDecree198Items1Through12 : Bool
  acquisitionByInheritance : Bool
  acquisitionByStockDividend : Bool
  acquisitionOfNewIssue : Bool
  acquisitionByTenderOffer : Bool
  specificSecurityTransferUnderLargestShareholderChangeShareTransferContract : Bool
  specificSecurityDisposalByCreditorSecurityInterestEnforcement : Bool
  saleToFundAuthorizedInheritanceTaxInstallments : Bool
  noRiskOfUndisclosedMaterialInfoUse : Bool
  noticeDesignatedTradeReason : Bool

def decreeExcludedTrade (majorShareholder : Bool) (f : ExcludedTradeFacts) (related : RelatedTransferFacts) (reorg : ReorganizationFacts) : Bool :=
  f.underDecree198Items1Through12 || f.acquisitionByInheritance || f.acquisitionByStockDividend ||
  f.acquisitionOfNewIssue || f.acquisitionByTenderOffer || f.specificSecurityTransferUnderLargestShareholderChangeShareTransferContract ||
  decreeRelatedTransfer related || f.specificSecurityDisposalByCreditorSecurityInterestEnforcement ||
  decreeReorganizationTrade reorg ||
  (majorShareholder && f.saleToFundAuthorizedInheritanceTaxInstallments) ||
  (f.noRiskOfUndisclosedMaterialInfoUse && f.noticeDesignatedTradeReason)

example : decreeExcludedTrade false ⟨true, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : decreeExcludedTrade false ⟨false, true, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : decreeExcludedTrade false ⟨false, false, true, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : decreeExcludedTrade false ⟨false, false, false, true, false, false, false, false, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : decreeExcludedTrade false ⟨false, false, false, false, true, false, false, false, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : decreeExcludedTrade false ⟨false, false, false, false, false, true, false, false, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : decreeExcludedTrade false ⟨false, false, false, false, false, false, true, false, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : decreeExcludedTrade true ⟨false, false, false, false, false, false, false, true, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : decreeExcludedTrade false ⟨false, false, false, false, false, false, false, false, true, true⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : decreeExcludedTrade false ⟨false, false, false, false, false, false, false, false, false, false⟩ ⟨true, true, true⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : decreeExcludedTrade false ⟨false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ ⟨true, true, false, false, false⟩ = true := by decide
example : decreeExcludedTrade false ⟨false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = false := by decide
example : decreeExcludedTrade false ⟨false, false, false, false, false, false, false, true, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = false := by decide
example : decreeExcludedTrade false ⟨false, false, false, false, false, false, false, false, false, true⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = false := by decide
example : decreeExcludedTrade false ⟨false, false, false, false, false, false, false, false, true, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = false := by decide

structure PlanFields where
  purposePresent : Bool
  pricePresent : Bool
  quantityPresent : Bool
  periodPresent : Bool
  periodWithinLimit : Bool
  securityTypePresent : Bool
  securityIssuePresent : Bool
  reporterDetailsPresent : Bool
  noticeFieldsComplete : Bool

def decreeTradePeriodWithinLimit (periodDays : Nat) : Bool :=
  decide (periodDays ≤ 30)

example : decreeTradePeriodWithinLimit 30 = true := by decide
example : decreeTradePeriodWithinLimit 31 = false := by decide

def decreePlanFieldsComplete (f : PlanFields) : Bool :=
  f.purposePresent && f.pricePresent && f.quantityPresent && f.periodPresent &&
  f.periodWithinLimit && f.securityTypePresent && f.securityIssuePresent &&
  f.reporterDetailsPresent && f.noticeFieldsComplete

example : decreePlanFieldsComplete ⟨true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : decreePlanFieldsComplete ⟨true, true, true, true, false, true, true, true, true⟩ = false := by decide
example : decreePlanFieldsComplete ⟨true, true, true, true, true, true, true, true, false⟩ = false := by decide
example : decreePlanFieldsComplete ⟨true, true, true, true, true, true, false, true, true⟩ = false := by decide

abbrev decreeReportLeadDays : Nat := 30

def decreeReportTimely (daysBeforeStart : Int) : Bool :=
  decide (Int.ofNat decreeReportLeadDays ≤ daysBeforeStart)

example : decreeReportTimely 30 = true := by decide
example : decreeReportTimely 29 = false := by decide
example : decreeReportTimely 91 = true := by decide

def decreeQuantityBelowThreshold (combinedQuantity totalQuantity : Nat) : Bool :=
  decide (combinedQuantity * 100 < totalQuantity)

example : decreeQuantityBelowThreshold 99 10000 = true := by decide
example : decreeQuantityBelowThreshold 100 10000 = false := by decide
example : decreeQuantityBelowThreshold 101 10000 = false := by decide

def decreeAmountBelowThreshold (combinedAmountWon : Nat) : Bool :=
  decide (combinedAmountWon < 5000000000)

example : decreeAmountBelowThreshold 4999999999 = true := by decide
example : decreeAmountBelowThreshold 5000000000 = false := by decide
example : decreeAmountBelowThreshold 5000000001 = false := by decide

def decreeSmallScale (combinedPlanAndPriorSixMonthsFromPlanStartQuantityBelowOnePercentOfTotalSpecificSecurities combinedPlanAndPriorSixMonthsFromPlanStartAmountBelowFiveBillionWon : Bool) : Bool :=
  combinedPlanAndPriorSixMonthsFromPlanStartQuantityBelowOnePercentOfTotalSpecificSecurities && combinedPlanAndPriorSixMonthsFromPlanStartAmountBelowFiveBillionWon

example : decreeSmallScale true true = true := by decide
example : decreeSmallScale true false = false := by decide
example : decreeSmallScale false true = false := by decide
example : decreeSmallScale false false = false := by decide

def decreeDeviationWithinLimit (referenceTradeAmount differenceAmount : Nat) : Bool :=
  decide (differenceAmount * 100 ≤ referenceTradeAmount * 30)

example : decreeDeviationWithinLimit 100 30 = true := by decide
example : decreeDeviationWithinLimit 100 31 = false := by decide
example : decreeDeviationWithinLimit 100 29 = true := by decide

def decreeDeviationPermitted (reportedPlan withinAmountLimit : Bool) : Bool :=
  reportedPlan && withinAmountLimit

example : decreeDeviationPermitted true true = true := by decide
example : decreeDeviationPermitted true false = false := by decide
example : decreeDeviationPermitted false true = false := by decide

structure WithdrawalReasons where
  death : Bool
  rehabilitationOpened : Bool
  bankruptcyOpened : Bool
  jointManagementOpened : Bool
  mainCreditorBankManagementOpened : Bool
  specificSecurityPriceMovedFromLastClosingPriceBeforePlanReportDateAtLeastSfcNotifiedRange : Bool
  recognizedDifficultyForTradePlanReporterToComplyWithPlan : Bool
  noticeDesignatedDifficulty : Bool

def decreeDetailedWithdrawalReason (f : WithdrawalReasons) : Bool :=
  f.rehabilitationOpened || f.bankruptcyOpened || f.jointManagementOpened ||
  f.mainCreditorBankManagementOpened || f.specificSecurityPriceMovedFromLastClosingPriceBeforePlanReportDateAtLeastSfcNotifiedRange ||
  (f.recognizedDifficultyForTradePlanReporterToComplyWithPlan && f.noticeDesignatedDifficulty)

example : decreeDetailedWithdrawalReason ⟨false, true, false, false, false, false, false, false⟩ = true := by decide
example : decreeDetailedWithdrawalReason ⟨false, false, true, false, false, false, false, false⟩ = true := by decide
example : decreeDetailedWithdrawalReason ⟨false, false, false, true, false, false, false, false⟩ = true := by decide
example : decreeDetailedWithdrawalReason ⟨false, false, false, false, true, false, false, false⟩ = true := by decide
example : decreeDetailedWithdrawalReason ⟨false, false, false, false, false, true, false, false⟩ = true := by decide
example : decreeDetailedWithdrawalReason ⟨false, false, false, false, false, false, true, true⟩ = true := by decide
example : decreeDetailedWithdrawalReason ⟨true, false, false, false, false, false, false, false⟩ = false := by decide
example : decreeDetailedWithdrawalReason ⟨false, false, false, false, false, false, true, false⟩ = false := by decide
example : decreeDetailedWithdrawalReason ⟨false, false, false, false, false, false, false, true⟩ = false := by decide
example : decreeDetailedWithdrawalReason ⟨false, false, false, false, false, false, false, false⟩ = false := by decide

def decreeWithdrawalReason (f : WithdrawalReasons) : Bool :=
  f.death || decreeDetailedWithdrawalReason f

example : decreeWithdrawalReason ⟨true, false, false, false, false, false, false, false⟩ = true := by decide
example : decreeWithdrawalReason ⟨false, false, true, false, false, false, false, false⟩ = true := by decide
example : decreeWithdrawalReason ⟨false, false, false, false, false, false, false, false⟩ = false := by decide

abbrev withdrawalReasonBusinessDays : Nat := 5

abbrev withdrawalStartLeadBusinessDays : Nat := 3

def withdrawalLongLead (businessDaysUntilStart : Int) : Bool :=
  decide (Int.ofNat withdrawalReasonBusinessDays ≤ businessDaysUntilStart)

example : withdrawalLongLead 5 = true := by decide
example : withdrawalLongLead 4 = false := by decide
example : withdrawalLongLead (-1) = false := by decide

structure WithdrawalTimingFacts where
  atLeastFiveBusinessDaysFromReasonToTradePeriodStart : Bool
  byNextBusinessDayAfterReason : Bool
  byFifthBusinessDayFromReason : Bool
  byThirdBusinessDayBeforeStart : Bool

def decreeWithdrawalDeadlineMet (f : WithdrawalTimingFacts) : Bool :=
  if f.atLeastFiveBusinessDaysFromReasonToTradePeriodStart then f.byFifthBusinessDayFromReason && f.byThirdBusinessDayBeforeStart
  else f.byNextBusinessDayAfterReason

example : decreeWithdrawalDeadlineMet ⟨false, true, false, false⟩ = true := by decide
example : decreeWithdrawalDeadlineMet ⟨false, false, false, false⟩ = false := by decide
example : decreeWithdrawalDeadlineMet ⟨true, false, true, true⟩ = true := by decide
example : decreeWithdrawalDeadlineMet ⟨true, true, true, false⟩ = false := by decide
example : decreeWithdrawalDeadlineMet ⟨true, true, false, true⟩ = false := by decide

structure WithdrawalReportFacts where
  submittedToSfc : Bool
  submittedToExchange : Bool
  planPresent : Bool
  reasonPresent : Bool
  noticeFieldsComplete : Bool

def decreeWithdrawalReportComplete (f : WithdrawalReportFacts) (timing : WithdrawalTimingFacts) : Bool :=
  f.submittedToSfc && f.submittedToExchange && f.planPresent && f.reasonPresent &&
  f.noticeFieldsComplete && decreeWithdrawalDeadlineMet timing

example : decreeWithdrawalReportComplete ⟨true, true, true, true, true⟩ ⟨false, true, false, false⟩ = true := by decide
example : decreeWithdrawalReportComplete ⟨true, false, true, true, true⟩ ⟨false, true, false, false⟩ = false := by decide
example : decreeWithdrawalReportComplete ⟨true, true, true, true, true⟩ ⟨false, false, false, false⟩ = false := by decide

abbrev lookbackMonths : Nat := 6

def statutoryDelegationLeadWithinRange (leadDays : Nat) : Bool :=
  decide (30 ≤ leadDays ∧ leadDays ≤ 90)

example : statutoryDelegationLeadWithinRange 30 = true := by decide
example : statutoryDelegationLeadWithinRange 90 = true := by decide
example : statutoryDelegationLeadWithinRange 29 = false := by decide
example : statutoryDelegationLeadWithinRange 91 = false := by decide

def reportDeadlineMet (daysBeforeStart : Int) : Bool :=
  statutoryDelegationLeadWithinRange decreeReportLeadDays && decreeReportTimely daysBeforeStart

example : reportDeadlineMet 30 = true := by decide
example : reportDeadlineMet 29 = false := by decide
example : reportDeadlineMet 91 = true := by decide

structure ReportTriggerFacts where
  stockListedCorporation : Bool
  officer : Bool
  majorShareholder : Bool
  intendsSpecificSecurityTrade : Bool
  combinedPlanAndPriorSixMonthsFromPlanStartQuantityBelowOnePercentOfTotalSpecificSecurities : Bool
  combinedPlanAndPriorSixMonthsFromPlanStartAmountBelowFiveBillionWon : Bool

def reportRequired (f : ReportTriggerFacts) (person : ExcludedPersonFacts) (trade : ExcludedTradeFacts) (related : RelatedTransferFacts) (reorg : ReorganizationFacts) : Bool :=
  f.stockListedCorporation && (f.officer || f.majorShareholder) && f.intendsSpecificSecurityTrade &&
  !decreeExcludedPerson person && !decreeExcludedTrade f.majorShareholder trade related reorg &&
  !decreeSmallScale f.combinedPlanAndPriorSixMonthsFromPlanStartQuantityBelowOnePercentOfTotalSpecificSecurities f.combinedPlanAndPriorSixMonthsFromPlanStartAmountBelowFiveBillionWon

example : reportRequired ⟨true, true, false, true, false, false⟩ ⟨false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : reportRequired ⟨true, false, true, true, true, false⟩ ⟨false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : reportRequired ⟨true, true, false, true, true, true⟩ ⟨false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = false := by decide
example : reportRequired ⟨true, true, false, true, false, false⟩ ⟨true, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = false := by decide
example : reportRequired ⟨true, true, false, true, false, false⟩ ⟨false, false, false, false, false, false, false, false, false⟩ ⟨false, true, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = false := by decide
example : reportRequired ⟨false, true, false, true, false, false⟩ ⟨false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = false := by decide
example : reportRequired ⟨true, false, false, true, false, false⟩ ⟨false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = false := by decide
example : reportRequired ⟨true, false, true, true, false, false⟩ ⟨false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, true, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = false := by decide
example : reportRequired ⟨true, true, false, true, false, false⟩ ⟨false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, true, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false⟩ = true := by decide

structure ReportSubmissionFacts where
  reportedToSfc : Bool
  reportedToExchange : Bool
  deadlineMet : Bool

def reportSubmissionComplete (f : ReportSubmissionFacts) (plan : PlanFields) : Bool :=
  f.reportedToSfc && f.reportedToExchange && f.deadlineMet && decreePlanFieldsComplete plan

example : reportSubmissionComplete ⟨true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : reportSubmissionComplete ⟨true, false, true⟩ ⟨true, true, true, true, true, true, true, true, true⟩ = false := by decide
example : reportSubmissionComplete ⟨true, true, false⟩ ⟨true, true, true, true, true, true, true, true, true⟩ = false := by decide
example : reportSubmissionComplete ⟨true, true, true⟩ ⟨false, false, false, false, false, false, false, false, false⟩ = false := by decide

structure NewPlanFacts where
  reportedUnderFirstParagraph : Bool
  withinReportThroughTradeEnd : Bool
  newPlanReport : Bool

def newPlanReportProhibited (f : NewPlanFacts) : Bool :=
  f.reportedUnderFirstParagraph && f.withinReportThroughTradeEnd && f.newPlanReport

example : newPlanReportProhibited ⟨true, true, true⟩ = true := by decide
example : newPlanReportProhibited ⟨true, false, true⟩ = false := by decide
example : newPlanReportProhibited ⟨false, true, true⟩ = false := by decide

structure PlanExecutionFacts where
  reportedPlan : Bool
  followsPlan : Bool
  necessaryReflectingMarketConditionsAtTradeTime : Bool
  withinDecreeAmountLimit : Bool

def planExecutionPermitted (f : PlanExecutionFacts) : Bool :=
  f.reportedPlan && (f.followsPlan ||
    (f.necessaryReflectingMarketConditionsAtTradeTime &&
      decreeDeviationPermitted f.reportedPlan f.withinDecreeAmountLimit))

example : planExecutionPermitted ⟨true, true, false, false⟩ = true := by decide
example : planExecutionPermitted ⟨true, false, true, true⟩ = true := by decide
example : planExecutionPermitted ⟨true, false, false, true⟩ = false := by decide
example : planExecutionPermitted ⟨true, false, true, false⟩ = false := by decide
example : planExecutionPermitted ⟨false, true, false, false⟩ = false := by decide

structure WithdrawalFacts where
  reportedPlan : Bool
  reportedToSfcBeforeWithdrawal : Bool
  reportedToExchangeBeforeWithdrawal : Bool

def withdrawalPermitted (f : WithdrawalFacts) (reasons : WithdrawalReasons) (report : WithdrawalReportFacts) (timing : WithdrawalTimingFacts) : Bool :=
  f.reportedPlan && decreeWithdrawalReason reasons &&
  f.reportedToSfcBeforeWithdrawal && f.reportedToExchangeBeforeWithdrawal &&
  (!decreeDetailedWithdrawalReason reasons || decreeWithdrawalReportComplete report timing)

example : withdrawalPermitted ⟨true, true, true⟩ ⟨false, false, true, false, false, false, false, false⟩ ⟨true, true, true, true, true⟩ ⟨false, true, false, false⟩ = true := by decide
example : withdrawalPermitted ⟨true, true, true⟩ ⟨true, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false⟩ ⟨false, false, false, false⟩ = true := by decide
example : withdrawalPermitted ⟨true, true, true⟩ ⟨false, false, true, false, false, false, false, false⟩ ⟨true, true, true, true, true⟩ ⟨false, false, false, false⟩ = false := by decide
example : withdrawalPermitted ⟨true, true, false⟩ ⟨true, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false⟩ ⟨false, false, false, false⟩ = false := by decide
example : withdrawalPermitted ⟨true, true, true⟩ ⟨false, false, false, false, false, false, false, false⟩ ⟨true, true, true, true, true⟩ ⟨false, true, false, false⟩ = false := by decide

abbrev retentionYears : Nat := 3

structure DisclosureFacts where
  reportedUnderFirstParagraph : Bool
  sfcKeptThroughoutRequiredPeriod : Bool
  exchangeKeptThroughoutRequiredPeriod : Bool
  sfcPublishedViaWebsiteOrOther : Bool
  exchangePublishedViaWebsiteOrOther : Bool

def retentionAndDisclosureSatisfied (f : DisclosureFacts) : Bool :=
  !f.reportedUnderFirstParagraph ||
  (f.sfcKeptThroughoutRequiredPeriod && f.exchangeKeptThroughoutRequiredPeriod &&
    f.sfcPublishedViaWebsiteOrOther && f.exchangePublishedViaWebsiteOrOther)

example : retentionAndDisclosureSatisfied ⟨true, true, true, true, true⟩ = true := by decide
example : retentionAndDisclosureSatisfied ⟨true, true, true, true, false⟩ = false := by decide
example : retentionAndDisclosureSatisfied ⟨true, true, false, true, true⟩ = false := by decide
example : retentionAndDisclosureSatisfied ⟨false, false, false, false, false⟩ = true := by decide

end KR.Act_010513.Art_173_3
