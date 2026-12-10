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

-- nodes: KR:decree:010817:20261209#200_3-1 KR:decree:010817:20261209#200_3-1-1 KR:decree:010817:20261209#200_3-1-2 KR:decree:010817:20261209#200_3-1-3 KR:decree:010817:20261209#200_3-1-4 KR:decree:010817:20261209#200_3-1-5 KR:decree:010817:20261209#200_3-1-6
def decreeExcludedPerson (f : ExcludedPersonFacts) : Bool :=
  BODY

structure RelatedTransferFacts where
  specificSecurityTransferUnderShareAcquisitionOrTransferContract : Bool
  relatedToLargestShareholderChangeShareTransferContract : Bool
  specialRelatedPartyOfLargestShareholderChangeShareTransferContractTransferorAndItsTransferee : Bool

-- nodes: KR:decree:010817:20261209#200_3-2-6 KR:decree:010817:20261209#200_3-2-6-1 KR:decree:010817:20261209#200_3-2-6-2
def decreeRelatedTransfer (f : RelatedTransferFacts) : Bool :=
  BODY

structure ReorganizationFacts where
  specificSecurityAcquisitionTransferOrDisposal : Bool
  merger : Bool
  splitOrSplitMerger : Bool
  comprehensiveShareExchangeOrTransfer : Bool
  underDecree171Para2 : Bool

-- nodes: KR:decree:010817:20261209#200_3-2-8 KR:decree:010817:20261209#200_3-2-8-1 KR:decree:010817:20261209#200_3-2-8-2 KR:decree:010817:20261209#200_3-2-8-3 KR:decree:010817:20261209#200_3-2-8-4
def decreeReorganizationTrade (f : ReorganizationFacts) : Bool :=
  BODY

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

-- nodes: KR:decree:010817:20261209#200_3-2 KR:decree:010817:20261209#200_3-2-1 KR:decree:010817:20261209#200_3-2-2 KR:decree:010817:20261209#200_3-2-3 KR:decree:010817:20261209#200_3-2-4 KR:decree:010817:20261209#200_3-2-5 KR:decree:010817:20261209#200_3-2-6 KR:decree:010817:20261209#200_3-2-7 KR:decree:010817:20261209#200_3-2-8 KR:decree:010817:20261209#200_3-2-9 KR:decree:010817:20261209#200_3-2-10
def decreeExcludedTrade (majorShareholder : Bool) (f : ExcludedTradeFacts) (related : RelatedTransferFacts) (reorg : ReorganizationFacts) : Bool :=
  BODY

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

-- nodes: KR:decree:010817:20261209#200_3-3-4
def decreeTradePeriodWithinLimit (periodDays : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#200_3-3 KR:decree:010817:20261209#200_3-3-1 KR:decree:010817:20261209#200_3-3-2 KR:decree:010817:20261209#200_3-3-3 KR:decree:010817:20261209#200_3-3-4 KR:decree:010817:20261209#200_3-3-5 KR:decree:010817:20261209#200_3-3-6 KR:decree:010817:20261209#200_3-3-7
def decreePlanFieldsComplete (f : PlanFields) : Bool :=
  BODY

abbrev decreeReportLeadDays : Nat := 30

-- nodes: KR:decree:010817:20261209#200_3-4
def decreeReportTimely (daysBeforeStart : Int) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#200_3-5-1
def decreeQuantityBelowThreshold (combinedQuantity totalQuantity : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#200_3-5-2
def decreeAmountBelowThreshold (combinedAmountWon : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#200_3-5 KR:decree:010817:20261209#200_3-5-1 KR:decree:010817:20261209#200_3-5-2
def decreeSmallScale (combinedPlanAndPriorSixMonthsFromPlanStartQuantityBelowOnePercentOfTotalSpecificSecurities combinedPlanAndPriorSixMonthsFromPlanStartAmountBelowFiveBillionWon : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#200_3-6
def decreeDeviationWithinLimit (referenceTradeAmount differenceAmount : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#200_3-6
def decreeDeviationPermitted (reportedPlan withinAmountLimit : Bool) : Bool :=
  BODY

structure WithdrawalReasons where
  death : Bool
  rehabilitationOpened : Bool
  bankruptcyOpened : Bool
  jointManagementOpened : Bool
  mainCreditorBankManagementOpened : Bool
  specificSecurityPriceMovedFromLastClosingPriceBeforePlanReportDateAtLeastSfcNotifiedRange : Bool
  recognizedDifficultyForTradePlanReporterToComplyWithPlan : Bool
  noticeDesignatedDifficulty : Bool

-- nodes: KR:decree:010817:20261209#200_3-7-2 KR:decree:010817:20261209#200_3-7-3 KR:decree:010817:20261209#200_3-7-4 KR:decree:010817:20261209#200_3-7-5 KR:decree:010817:20261209#200_3-8
def decreeDetailedWithdrawalReason (f : WithdrawalReasons) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#200_3-7 KR:decree:010817:20261209#200_3-7-1 KR:decree:010817:20261209#200_3-7-2 KR:decree:010817:20261209#200_3-7-3 KR:decree:010817:20261209#200_3-7-4 KR:decree:010817:20261209#200_3-7-5
def decreeWithdrawalReason (f : WithdrawalReasons) : Bool :=
  BODY

abbrev withdrawalReasonBusinessDays : Nat := 5

abbrev withdrawalStartLeadBusinessDays : Nat := 3

-- nodes: KR:decree:010817:20261209#200_3-8
def withdrawalLongLead (businessDaysUntilStart : Int) : Bool :=
  BODY

structure WithdrawalTimingFacts where
  atLeastFiveBusinessDaysFromReasonToTradePeriodStart : Bool
  byNextBusinessDayAfterReason : Bool
  byFifthBusinessDayFromReason : Bool
  byThirdBusinessDayBeforeStart : Bool

-- nodes: KR:decree:010817:20261209#200_3-8
def decreeWithdrawalDeadlineMet (f : WithdrawalTimingFacts) : Bool :=
  BODY

structure WithdrawalReportFacts where
  submittedToSfc : Bool
  submittedToExchange : Bool
  planPresent : Bool
  reasonPresent : Bool
  noticeFieldsComplete : Bool

-- nodes: KR:decree:010817:20261209#200_3-8 KR:decree:010817:20261209#200_3-8-1 KR:decree:010817:20261209#200_3-8-2 KR:decree:010817:20261209#200_3-8-3
def decreeWithdrawalReportComplete (f : WithdrawalReportFacts) (timing : WithdrawalTimingFacts) : Bool :=
  BODY

abbrev lookbackMonths : Nat := 6

-- nodes: KR:act:010513:20261209#173_3-1
def statutoryDelegationLeadWithinRange (leadDays : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#173_3-1 KR:decree:010817:20261209#200_3-4
def reportDeadlineMet (daysBeforeStart : Int) : Bool :=
  BODY

structure ReportTriggerFacts where
  stockListedCorporation : Bool
  officer : Bool
  majorShareholder : Bool
  intendsSpecificSecurityTrade : Bool
  combinedPlanAndPriorSixMonthsFromPlanStartQuantityBelowOnePercentOfTotalSpecificSecurities : Bool
  combinedPlanAndPriorSixMonthsFromPlanStartAmountBelowFiveBillionWon : Bool

-- nodes: KR:act:010513:20261209#173_3-1 KR:decree:010817:20261209#200_3-1 KR:decree:010817:20261209#200_3-2 KR:decree:010817:20261209#200_3-5
def reportRequired (f : ReportTriggerFacts) (person : ExcludedPersonFacts) (trade : ExcludedTradeFacts) (related : RelatedTransferFacts) (reorg : ReorganizationFacts) : Bool :=
  BODY

structure ReportSubmissionFacts where
  reportedToSfc : Bool
  reportedToExchange : Bool
  deadlineMet : Bool

-- nodes: KR:act:010513:20261209#173_3-1 KR:decree:010817:20261209#200_3-3 KR:decree:010817:20261209#200_3-4
def reportSubmissionComplete (f : ReportSubmissionFacts) (plan : PlanFields) : Bool :=
  BODY

structure NewPlanFacts where
  reportedUnderFirstParagraph : Bool
  withinReportThroughTradeEnd : Bool
  newPlanReport : Bool

-- nodes: KR:act:010513:20261209#173_3-2
def newPlanReportProhibited (f : NewPlanFacts) : Bool :=
  BODY

structure PlanExecutionFacts where
  reportedPlan : Bool
  followsPlan : Bool
  necessaryReflectingMarketConditionsAtTradeTime : Bool
  withinDecreeAmountLimit : Bool

-- nodes: KR:act:010513:20261209#173_3-3 KR:decree:010817:20261209#200_3-6
def planExecutionPermitted (f : PlanExecutionFacts) : Bool :=
  BODY

structure WithdrawalFacts where
  reportedPlan : Bool
  reportedToSfcBeforeWithdrawal : Bool
  reportedToExchangeBeforeWithdrawal : Bool

-- nodes: KR:act:010513:20261209#173_3-4 KR:decree:010817:20261209#200_3-7 KR:decree:010817:20261209#200_3-8
def withdrawalPermitted (f : WithdrawalFacts) (reasons : WithdrawalReasons) (report : WithdrawalReportFacts) (timing : WithdrawalTimingFacts) : Bool :=
  BODY

abbrev retentionYears : Nat := 3

structure DisclosureFacts where
  reportedUnderFirstParagraph : Bool
  sfcKeptThroughoutRequiredPeriod : Bool
  exchangeKeptThroughoutRequiredPeriod : Bool
  sfcPublishedViaWebsiteOrOther : Bool
  exchangePublishedViaWebsiteOrOther : Bool

-- nodes: KR:act:010513:20261209#173_3-5
def retentionAndDisclosureSatisfied (f : DisclosureFacts) : Bool :=
  BODY

end KR.Act_010513.Art_173_3
