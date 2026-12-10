import LawSlice.Basic

namespace KR.Act_010513.Art_173_2

-- nodes: KR:decree:010817:20261209#200_2-1
def designatedUnderlying (stockIndex noticeCriteriaAndMethodSatisfied : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#200_2-2
def excludedReportDay (art153Day : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#173_2-1 KR:decree:010817:20261209#200_2-2
def reportableDayCount (days : List Bool) : Nat :=
  (days.filter (fun day => !(excludedReportDay day))).length

-- nodes: KR:act:010513:20261209#173_2-1
def withinFiveDays (countedDays : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#173_2-1 KR:decree:010817:20261209#200_2-2
def reportTimely (days : List Bool) : Bool :=
  BODY

structure DerivativeFacts where
  tradedOnDerivativesMarket : Bool
  generalCommodityArt4 : Bool
  stockIndex : Bool
  indexNoticeCriteriaAndMethodSatisfied : Bool

-- nodes: KR:act:010513:20261209#173_2-1 KR:decree:010817:20261209#200_2-1
def coveredDerivative (f : DerivativeFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#173_2-1
def atOrAboveNoticeQuantity (quantity noticeThreshold : Nat) : Bool :=
  BODY

structure HoldingFacts where
  coveredProduct : Bool
  sameProduct : Bool
  ownAccountRegardlessOfName : Bool

-- nodes: KR:act:010513:20261209#173_2-1
def initialReportRequired (f : HoldingFacts) (becameHolderAtThreshold : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#173_2-1
def becameHolderAtNoticeQuantity (beforeQuantity afterQuantity noticeThreshold : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#173_2-1 KR:decree:010817:20261209#200_2-1
def initialReportRequiredFromQuantities (f : DerivativeFacts) (sameProduct ownAccount : Bool) (beforeQuantity afterQuantity noticeThreshold : Nat) : Bool :=
  BODY

structure HoldingChangeFacts where
  subjectToLargeHoldingReport : Bool
  coveredProduct : Bool
  sameProduct : Bool
  ownAccountRegardlessOfName : Bool
  holdingQuantityChanged : Bool

-- nodes: KR:act:010513:20261209#173_2-1
def changeReportRequired (f : HoldingChangeFacts) (changeAtOrAboveThreshold : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#173_2-1
def changeReportRequiredFromQuantity (f : HoldingChangeFacts) (changeQuantity noticeChangeThreshold : Nat) : Bool :=
  BODY

structure HoldingReportFields where
  largeHolderAndEntrustedFirmInfo : Bool
  productAndIssue : Bool
  holdingTimePriceQuantity : Bool
  additionalNoticeMatters : Bool

-- nodes: KR:decree:010817:20261209#200_2-3 KR:decree:010817:20261209#200_2-3-1 KR:decree:010817:20261209#200_2-3-2 KR:decree:010817:20261209#200_2-3-3 KR:decree:010817:20261209#200_2-3-4
def holdingReportFieldsComplete (f : HoldingReportFields) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#200_2-4
def proxyReportPermitted (reportingPartyIsClient financialInvestmentBusiness : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#200_2-4
def triggerByDayBeforeReport (newTriggerDay reportDay : Nat) : Bool :=
  BODY

structure CombinedReportFacts where
  originalReportBeingMade : Bool
  newChangeReportRequired : Bool
  newTriggerByDayBeforeReport : Bool

-- nodes: KR:decree:010817:20261209#200_2-4
def combinedReportRequired (f : CombinedReportFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#200_2-4
def combinedReportRequiredFromDates (originalReportBeingMade newChangeReportRequired : Bool) (newTriggerDay reportDay : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#200_2-4
def combinedReportSatisfied (f : CombinedReportFacts) (reportedTogether : Bool) : Bool :=
  BODY

structure ReportDeliveryFacts where
  sentToFinancialServicesCommission : Bool
  sentToExchange : Bool
  noticeMethodSatisfied : Bool
  reportedByObligatedParty : Bool
  obligatedPartyIsClient : Bool
  reportedOnBehalfByInvestmentBusiness : Bool

-- nodes: KR:act:010513:20261209#173_2-1 KR:decree:010817:20261209#200_2-4 KR:decree:010817:20261209#200_2-5
def reportDeliverySatisfied (f : ReportDeliveryFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#173_2-1 KR:decree:010817:20261209#200_2-3 KR:decree:010817:20261209#200_2-4
def initialSubmissionComplete (delivery : ReportDeliveryFacts) (fields : HoldingReportFields) (holdingSituation : Bool) (combined : CombinedReportFacts) (reportedTogether : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#173_2-1 KR:decree:010817:20261209#200_2-4
def changeSubmissionComplete (delivery : ReportDeliveryFacts) (changeDetails : Bool) (combined : CombinedReportFacts) (reportedTogether : Bool) : Bool :=
  BODY

structure PolicyRoleFacts where
  draftsPolicy : Bool
  establishesPolicy : Bool
  executesPolicy : Bool
  policyMayInfluenceExchangeTradedDerivativePrice : Bool

-- nodes: KR:act:010513:20261209#173_2-2-1
def policyRole (f : PolicyRoleFacts) : Bool :=
  BODY

structure InformationRoleFacts where
  createsInformation : Bool
  managesInformation : Bool
  informationMayInfluenceExchangeTradedDerivativePrice : Bool

-- nodes: KR:act:010513:20261209#173_2-2-2
def informationRole (f : InformationRoleFacts) : Bool :=
  BODY

structure UnderlyingWorkFacts where
  brokerageRelatedWork : Bool
  distributionRelatedWork : Bool
  inspectionRelatedWork : Bool

-- nodes: KR:act:010513:20261209#173_2-2-3
def underlyingWorkRole (f : UnderlyingWorkFacts) : Bool :=
  BODY

structure InformationSourceFacts where
  policyRole : Bool
  informationRole : Bool
  underlyingWorkRole : Bool
  learnedInformationThroughWork : Bool
  informationMayInfluenceDerivativeMarketPrice : Bool

-- nodes: KR:act:010513:20261209#173_2-2 KR:act:010513:20261209#173_2-2-1 KR:act:010513:20261209#173_2-2-2 KR:act:010513:20261209#173_2-2-3
def coveredInformationSource (f : InformationSourceFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#173_2-2
def coveredInformationRecipient (origin : InformationSourceFacts) (receivedFromOrigin : Bool) : Bool :=
  BODY

structure InformationConductFacts where
  coveredSource : Bool
  recipientFromCoveredSource : Bool
  disclosedInformation : Bool
  usedInCoveredDerivativeTrading : Bool
  usedInUnderlyingTrading : Bool
  causedAnotherToUseThatInformationInCoveredDerivativeOrItsUnderlyingTrading : Bool

-- nodes: KR:act:010513:20261209#173_2-2
def informationUseProhibitionElements (f : InformationConductFacts) : Bool :=
  BODY

end KR.Act_010513.Art_173_2
