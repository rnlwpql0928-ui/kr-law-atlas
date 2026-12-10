-- 나 쪽(Gemini 4 Neon, AIS)이 뼈대와 원문만 보고 따로 쓴 본문. 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_173_2

namespace KR.Act_010513.Art_173_2.Alt

open LawSlice
open KR.Act_010513.Art_173_2

def designatedUnderlying (stockIndex noticeCriteriaAndMethodSatisfied : Bool) : Bool :=
  stockIndex && noticeCriteriaAndMethodSatisfied

def excludedReportDay (art153Day : Bool) : Bool :=
  art153Day

def withinFiveDays (countedDays : Nat) : Bool :=
  decide (countedDays ≤ 5)

def reportTimely (days : List Bool) : Bool :=
  withinFiveDays (reportableDayCount days)

def coveredDerivative (f : DerivativeFacts) : Bool :=
  f.tradedOnDerivativesMarket &&
    (f.generalCommodityArt4 ||
      designatedUnderlying f.stockIndex f.indexNoticeCriteriaAndMethodSatisfied)

def atOrAboveNoticeQuantity (quantity noticeThreshold : Nat) : Bool :=
  decide (noticeThreshold ≤ quantity)

def initialReportRequired (f : HoldingFacts) (becameHolderAtThreshold : Bool) : Bool :=
  f.coveredProduct &&
    f.sameProduct &&
    f.ownAccountRegardlessOfName &&
    becameHolderAtThreshold

def becameHolderAtNoticeQuantity (beforeQuantity afterQuantity noticeThreshold : Nat) : Bool :=
  !(atOrAboveNoticeQuantity beforeQuantity noticeThreshold) &&
    atOrAboveNoticeQuantity afterQuantity noticeThreshold

def initialReportRequiredFromQuantities (f : DerivativeFacts) (sameProduct ownAccount : Bool) (beforeQuantity afterQuantity noticeThreshold : Nat) : Bool :=
  initialReportRequired
    { coveredProduct := coveredDerivative f,
      sameProduct := sameProduct,
      ownAccountRegardlessOfName := ownAccount }
    (becameHolderAtNoticeQuantity beforeQuantity afterQuantity noticeThreshold)

def changeReportRequired (f : HoldingChangeFacts) (changeAtOrAboveThreshold : Bool) : Bool :=
  f.subjectToLargeHoldingReport &&
    f.coveredProduct &&
    f.sameProduct &&
    f.ownAccountRegardlessOfName &&
    f.holdingQuantityChanged &&
    changeAtOrAboveThreshold

def changeReportRequiredFromQuantity (f : HoldingChangeFacts) (changeQuantity noticeChangeThreshold : Nat) : Bool :=
  changeReportRequired f (atOrAboveNoticeQuantity changeQuantity noticeChangeThreshold)

def holdingReportFieldsComplete (f : HoldingReportFields) : Bool :=
  f.largeHolderAndEntrustedFirmInfo &&
    f.productAndIssue &&
    f.holdingTimePriceQuantity &&
    f.additionalNoticeMatters

def proxyReportPermitted (reportingPartyIsClient financialInvestmentBusiness : Bool) : Bool :=
  reportingPartyIsClient && financialInvestmentBusiness

def triggerByDayBeforeReport (newTriggerDay reportDay : Nat) : Bool :=
  decide (newTriggerDay < reportDay)

def combinedReportRequired (f : CombinedReportFacts) : Bool :=
  f.originalReportBeingMade &&
    f.newChangeReportRequired &&
    f.newTriggerByDayBeforeReport

def combinedReportRequiredFromDates (originalReportBeingMade newChangeReportRequired : Bool) (newTriggerDay reportDay : Nat) : Bool :=
  combinedReportRequired
    { originalReportBeingMade := originalReportBeingMade,
      newChangeReportRequired := newChangeReportRequired,
      newTriggerByDayBeforeReport := triggerByDayBeforeReport newTriggerDay reportDay }

def combinedReportSatisfied (f : CombinedReportFacts) (reportedTogether : Bool) : Bool :=
  !(combinedReportRequired f) || reportedTogether

def reportDeliverySatisfied (f : ReportDeliveryFacts) : Bool :=
  f.sentToFinancialServicesCommission &&
    f.sentToExchange &&
    f.noticeMethodSatisfied &&
    (f.reportedByObligatedParty ||
      proxyReportPermitted f.obligatedPartyIsClient f.reportedOnBehalfByInvestmentBusiness)

def initialSubmissionComplete (delivery : ReportDeliveryFacts) (fields : HoldingReportFields) (holdingSituation : Bool) (combined : CombinedReportFacts) (reportedTogether : Bool) : Bool :=
  reportDeliverySatisfied delivery &&
    holdingSituation &&
    holdingReportFieldsComplete fields &&
    combinedReportSatisfied combined reportedTogether

def changeSubmissionComplete (delivery : ReportDeliveryFacts) (changeDetails : Bool) (combined : CombinedReportFacts) (reportedTogether : Bool) : Bool :=
  reportDeliverySatisfied delivery &&
    changeDetails &&
    combinedReportSatisfied combined reportedTogether

def policyRole (f : PolicyRoleFacts) : Bool :=
  f.policyMayInfluenceExchangeTradedDerivativePrice &&
    (f.draftsPolicy || f.establishesPolicy || f.executesPolicy)

def informationRole (f : InformationRoleFacts) : Bool :=
  f.informationMayInfluenceExchangeTradedDerivativePrice &&
    (f.createsInformation || f.managesInformation)

def underlyingWorkRole (f : UnderlyingWorkFacts) : Bool :=
  f.brokerageRelatedWork || f.distributionRelatedWork || f.inspectionRelatedWork

def coveredInformationSource (f : InformationSourceFacts) : Bool :=
  (f.policyRole || f.informationRole || f.underlyingWorkRole) &&
    f.learnedInformationThroughWork &&
    f.informationMayInfluenceDerivativeMarketPrice

def coveredInformationRecipient (origin : InformationSourceFacts) (receivedFromOrigin : Bool) : Bool :=
  coveredInformationSource origin && receivedFromOrigin

def informationUseProhibitionElements (f : InformationConductFacts) : Bool :=
  (f.coveredSource || f.recipientFromCoveredSource) &&
    (f.disclosedInformation ||
      f.usedInCoveredDerivativeTrading ||
      f.usedInUnderlyingTrading ||
      f.causedAnotherToUseThatInformationInCoveredDerivativeOrItsUnderlyingTrading)

end KR.Act_010513.Art_173_2.Alt
