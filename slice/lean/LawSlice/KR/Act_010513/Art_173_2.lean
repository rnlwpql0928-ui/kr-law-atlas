/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=173_2 block_sha256=56d06aefad599c23f5381f742bd0f57749ef6f752b124372dc466c7a6edaa3bb
@source law_id=010817 mst=292487 ef_yd=20261209 article=200_2 block_sha256=9df15acfdbb564389c00bf9516705038c7fcd878931faac54518d396a4607068
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_173_2

def designatedUnderlying (stockIndex noticeCriteriaAndMethodSatisfied : Bool) : Bool :=
  stockIndex && noticeCriteriaAndMethodSatisfied

example : designatedUnderlying true true = true := by decide
example : designatedUnderlying true false = false := by decide
example : designatedUnderlying false true = false := by decide

def excludedReportDay (art153Day : Bool) : Bool :=
  art153Day

example : excludedReportDay true = true := by decide
example : excludedReportDay false = false := by decide

def reportableDayCount (days : List Bool) : Nat :=
  (days.filter (fun day => !(excludedReportDay day))).length

example : reportableDayCount [false, true, false] = 2 := by decide

def withinFiveDays (countedDays : Nat) : Bool :=
  decide (countedDays ≤ 5)

example : withinFiveDays 5 = true := by decide
example : withinFiveDays 6 = false := by decide

def reportTimely (days : List Bool) : Bool :=
  withinFiveDays (reportableDayCount days)

example : reportTimely [false, false, false, true, false, false] = true := by decide
example : reportTimely [false, false, false, false, false, false] = false := by decide

structure DerivativeFacts where
  tradedOnDerivativesMarket : Bool
  generalCommodityArt4 : Bool
  stockIndex : Bool
  indexNoticeCriteriaAndMethodSatisfied : Bool

def coveredDerivative (f : DerivativeFacts) : Bool :=
  f.tradedOnDerivativesMarket &&
  (f.generalCommodityArt4 || designatedUnderlying f.stockIndex f.indexNoticeCriteriaAndMethodSatisfied)

example : coveredDerivative ⟨true, true, false, false⟩ = true := by decide
example : coveredDerivative ⟨true, false, true, true⟩ = true := by decide
example : coveredDerivative ⟨false, true, true, true⟩ = false := by decide
example : coveredDerivative ⟨true, false, true, false⟩ = false := by decide

def atOrAboveNoticeQuantity (quantity noticeThreshold : Nat) : Bool :=
  decide (noticeThreshold ≤ quantity)

example : atOrAboveNoticeQuantity 12 12 = true := by decide
example : atOrAboveNoticeQuantity 11 12 = false := by decide

structure HoldingFacts where
  coveredProduct : Bool
  sameProduct : Bool
  ownAccountRegardlessOfName : Bool

def initialReportRequired (f : HoldingFacts) (becameHolderAtThreshold : Bool) : Bool :=
  f.coveredProduct && f.sameProduct && f.ownAccountRegardlessOfName && becameHolderAtThreshold

example : initialReportRequired ⟨true, true, true⟩ true = true := by decide
example : initialReportRequired ⟨true, true, true⟩ false = false := by decide
example : initialReportRequired ⟨true, true, false⟩ true = false := by decide
example : initialReportRequired ⟨true, false, true⟩ true = false := by decide

def becameHolderAtNoticeQuantity (beforeQuantity afterQuantity noticeThreshold : Nat) : Bool :=
  !atOrAboveNoticeQuantity beforeQuantity noticeThreshold &&
  atOrAboveNoticeQuantity afterQuantity noticeThreshold

example : becameHolderAtNoticeQuantity 9 10 10 = true := by decide
example : becameHolderAtNoticeQuantity 9 9 10 = false := by decide
example : becameHolderAtNoticeQuantity 10 11 10 = false := by decide

def initialReportRequiredFromQuantities (f : DerivativeFacts) (sameProduct ownAccount : Bool) (beforeQuantity afterQuantity noticeThreshold : Nat) : Bool :=
  initialReportRequired ⟨coveredDerivative f, sameProduct, ownAccount⟩
    (becameHolderAtNoticeQuantity beforeQuantity afterQuantity noticeThreshold)

example : initialReportRequiredFromQuantities ⟨true, true, false, false⟩ true true 9 10 10 = true := by decide
example : initialReportRequiredFromQuantities ⟨true, true, false, false⟩ true true 9 9 10 = false := by decide

structure HoldingChangeFacts where
  subjectToLargeHoldingReport : Bool
  coveredProduct : Bool
  sameProduct : Bool
  ownAccountRegardlessOfName : Bool
  holdingQuantityChanged : Bool

def changeReportRequired (f : HoldingChangeFacts) (changeAtOrAboveThreshold : Bool) : Bool :=
  f.subjectToLargeHoldingReport && f.coveredProduct && f.sameProduct &&
  f.ownAccountRegardlessOfName && f.holdingQuantityChanged && changeAtOrAboveThreshold

example : changeReportRequired ⟨true, true, true, true, true⟩ true = true := by decide
example : changeReportRequired ⟨true, true, true, true, true⟩ false = false := by decide
example : changeReportRequired ⟨false, true, true, true, true⟩ true = false := by decide
example : changeReportRequired ⟨true, true, true, true, false⟩ true = false := by decide

def changeReportRequiredFromQuantity (f : HoldingChangeFacts) (changeQuantity noticeChangeThreshold : Nat) : Bool :=
  changeReportRequired f (atOrAboveNoticeQuantity changeQuantity noticeChangeThreshold)

example : changeReportRequiredFromQuantity ⟨true, true, true, true, true⟩ 10 10 = true := by decide
example : changeReportRequiredFromQuantity ⟨true, true, true, true, true⟩ 9 10 = false := by decide

structure HoldingReportFields where
  largeHolderAndEntrustedFirmInfo : Bool
  productAndIssue : Bool
  holdingTimePriceQuantity : Bool
  additionalNoticeMatters : Bool

def holdingReportFieldsComplete (f : HoldingReportFields) : Bool :=
  f.largeHolderAndEntrustedFirmInfo && f.productAndIssue &&
  f.holdingTimePriceQuantity && f.additionalNoticeMatters

example : holdingReportFieldsComplete ⟨true, true, true, true⟩ = true := by decide
example : holdingReportFieldsComplete ⟨false, true, true, true⟩ = false := by decide
example : holdingReportFieldsComplete ⟨true, false, true, true⟩ = false := by decide
example : holdingReportFieldsComplete ⟨true, true, false, true⟩ = false := by decide
example : holdingReportFieldsComplete ⟨true, true, true, false⟩ = false := by decide

def proxyReportPermitted (reportingPartyIsClient financialInvestmentBusiness : Bool) : Bool :=
  reportingPartyIsClient && financialInvestmentBusiness

example : proxyReportPermitted true true = true := by decide
example : proxyReportPermitted false true = false := by decide
example : proxyReportPermitted true false = false := by decide

def triggerByDayBeforeReport (newTriggerDay reportDay : Nat) : Bool :=
  decide (newTriggerDay < reportDay)

example : triggerByDayBeforeReport 11 12 = true := by decide
example : triggerByDayBeforeReport 12 12 = false := by decide

structure CombinedReportFacts where
  originalReportBeingMade : Bool
  newChangeReportRequired : Bool
  newTriggerByDayBeforeReport : Bool

def combinedReportRequired (f : CombinedReportFacts) : Bool :=
  f.originalReportBeingMade && f.newChangeReportRequired && f.newTriggerByDayBeforeReport

example : combinedReportRequired ⟨true, true, true⟩ = true := by decide
example : combinedReportRequired ⟨true, true, false⟩ = false := by decide
example : combinedReportRequired ⟨true, false, true⟩ = false := by decide
example : combinedReportRequired ⟨false, true, true⟩ = false := by decide

def combinedReportRequiredFromDates (originalReportBeingMade newChangeReportRequired : Bool) (newTriggerDay reportDay : Nat) : Bool :=
  combinedReportRequired ⟨originalReportBeingMade, newChangeReportRequired, triggerByDayBeforeReport newTriggerDay reportDay⟩

example : combinedReportRequiredFromDates true true 11 12 = true := by decide
example : combinedReportRequiredFromDates true true 12 12 = false := by decide
example : combinedReportRequiredFromDates true false 11 12 = false := by decide

def combinedReportSatisfied (f : CombinedReportFacts) (reportedTogether : Bool) : Bool :=
  !combinedReportRequired f || reportedTogether

example : combinedReportSatisfied ⟨true, true, true⟩ true = true := by decide
example : combinedReportSatisfied ⟨true, false, true⟩ false = true := by decide
example : combinedReportSatisfied ⟨true, true, true⟩ false = false := by decide

structure ReportDeliveryFacts where
  sentToFinancialServicesCommission : Bool
  sentToExchange : Bool
  noticeMethodSatisfied : Bool
  reportedByObligatedParty : Bool
  obligatedPartyIsClient : Bool
  reportedOnBehalfByInvestmentBusiness : Bool

def reportDeliverySatisfied (f : ReportDeliveryFacts) : Bool :=
  f.sentToFinancialServicesCommission && f.sentToExchange && f.noticeMethodSatisfied &&
  (f.reportedByObligatedParty || proxyReportPermitted f.obligatedPartyIsClient f.reportedOnBehalfByInvestmentBusiness)

example : reportDeliverySatisfied ⟨true, true, true, true, false, false⟩ = true := by decide
example : reportDeliverySatisfied ⟨true, true, true, false, true, true⟩ = true := by decide
example : reportDeliverySatisfied ⟨true, false, true, true, false, false⟩ = false := by decide
example : reportDeliverySatisfied ⟨true, true, true, false, false, true⟩ = false := by decide
example : reportDeliverySatisfied ⟨true, true, false, true, false, false⟩ = false := by decide

def initialSubmissionComplete (delivery : ReportDeliveryFacts) (fields : HoldingReportFields) (holdingSituation : Bool) (combined : CombinedReportFacts) (reportedTogether : Bool) : Bool :=
  reportDeliverySatisfied delivery && holdingSituation && holdingReportFieldsComplete fields &&
  combinedReportSatisfied combined reportedTogether

example : initialSubmissionComplete ⟨true, true, true, true, false, false⟩ ⟨true, true, true, true⟩ true ⟨true, false, false⟩ false = true := by decide
example : initialSubmissionComplete ⟨true, true, true, true, false, false⟩ ⟨true, true, true, true⟩ true ⟨true, true, true⟩ false = false := by decide
example : initialSubmissionComplete ⟨true, true, true, true, false, false⟩ ⟨true, true, true, false⟩ true ⟨true, false, false⟩ false = false := by decide

def changeSubmissionComplete (delivery : ReportDeliveryFacts) (changeDetails : Bool) (combined : CombinedReportFacts) (reportedTogether : Bool) : Bool :=
  reportDeliverySatisfied delivery && changeDetails && combinedReportSatisfied combined reportedTogether

example : changeSubmissionComplete ⟨true, true, true, true, false, false⟩ true ⟨true, true, true⟩ true = true := by decide
example : changeSubmissionComplete ⟨true, true, true, true, false, false⟩ true ⟨true, true, true⟩ false = false := by decide
example : changeSubmissionComplete ⟨true, true, true, true, false, false⟩ false ⟨true, false, false⟩ false = false := by decide

structure PolicyRoleFacts where
  draftsPolicy : Bool
  establishesPolicy : Bool
  executesPolicy : Bool
  policyMayInfluenceExchangeTradedDerivativePrice : Bool

def policyRole (f : PolicyRoleFacts) : Bool :=
  (f.draftsPolicy || f.establishesPolicy || f.executesPolicy) && f.policyMayInfluenceExchangeTradedDerivativePrice

example : policyRole ⟨true, false, false, true⟩ = true := by decide
example : policyRole ⟨false, true, false, true⟩ = true := by decide
example : policyRole ⟨false, false, true, true⟩ = true := by decide
example : policyRole ⟨true, true, true, false⟩ = false := by decide
example : policyRole ⟨false, false, false, true⟩ = false := by decide

structure InformationRoleFacts where
  createsInformation : Bool
  managesInformation : Bool
  informationMayInfluenceExchangeTradedDerivativePrice : Bool

def informationRole (f : InformationRoleFacts) : Bool :=
  (f.createsInformation || f.managesInformation) && f.informationMayInfluenceExchangeTradedDerivativePrice

example : informationRole ⟨true, false, true⟩ = true := by decide
example : informationRole ⟨false, true, true⟩ = true := by decide
example : informationRole ⟨true, true, false⟩ = false := by decide
example : informationRole ⟨false, false, true⟩ = false := by decide

structure UnderlyingWorkFacts where
  brokerageRelatedWork : Bool
  distributionRelatedWork : Bool
  inspectionRelatedWork : Bool

def underlyingWorkRole (f : UnderlyingWorkFacts) : Bool :=
  f.brokerageRelatedWork || f.distributionRelatedWork || f.inspectionRelatedWork

example : underlyingWorkRole ⟨true, false, false⟩ = true := by decide
example : underlyingWorkRole ⟨false, true, false⟩ = true := by decide
example : underlyingWorkRole ⟨false, false, true⟩ = true := by decide
example : underlyingWorkRole ⟨false, false, false⟩ = false := by decide

structure InformationSourceFacts where
  policyRole : Bool
  informationRole : Bool
  underlyingWorkRole : Bool
  learnedInformationThroughWork : Bool
  informationMayInfluenceDerivativeMarketPrice : Bool

def coveredInformationSource (f : InformationSourceFacts) : Bool :=
  (f.policyRole || f.informationRole || f.underlyingWorkRole) &&
  f.learnedInformationThroughWork && f.informationMayInfluenceDerivativeMarketPrice

example : coveredInformationSource ⟨true, false, false, true, true⟩ = true := by decide
example : coveredInformationSource ⟨false, true, false, true, true⟩ = true := by decide
example : coveredInformationSource ⟨false, false, true, true, true⟩ = true := by decide
example : coveredInformationSource ⟨true, false, false, false, true⟩ = false := by decide
example : coveredInformationSource ⟨true, false, false, true, false⟩ = false := by decide
example : coveredInformationSource ⟨false, false, false, true, true⟩ = false := by decide

def coveredInformationRecipient (origin : InformationSourceFacts) (receivedFromOrigin : Bool) : Bool :=
  coveredInformationSource origin && receivedFromOrigin

example : coveredInformationRecipient ⟨true, false, false, true, true⟩ true = true := by decide
example : coveredInformationRecipient ⟨true, false, false, false, true⟩ true = false := by decide
example : coveredInformationRecipient ⟨true, false, false, true, true⟩ false = false := by decide

structure InformationConductFacts where
  coveredSource : Bool
  recipientFromCoveredSource : Bool
  disclosedInformation : Bool
  usedInCoveredDerivativeTrading : Bool
  usedInUnderlyingTrading : Bool
  causedAnotherToUseThatInformationInCoveredDerivativeOrItsUnderlyingTrading : Bool

def informationUseProhibitionElements (f : InformationConductFacts) : Bool :=
  (f.coveredSource || f.recipientFromCoveredSource) &&
  (f.disclosedInformation || f.usedInCoveredDerivativeTrading ||
   f.usedInUnderlyingTrading || f.causedAnotherToUseThatInformationInCoveredDerivativeOrItsUnderlyingTrading)

example : informationUseProhibitionElements ⟨true, false, true, false, false, false⟩ = true := by decide
example : informationUseProhibitionElements ⟨false, true, false, true, false, false⟩ = true := by decide
example : informationUseProhibitionElements ⟨true, false, false, false, true, false⟩ = true := by decide
example : informationUseProhibitionElements ⟨false, true, false, false, false, true⟩ = true := by decide
example : informationUseProhibitionElements ⟨false, false, true, true, true, true⟩ = false := by decide
example : informationUseProhibitionElements ⟨true, true, false, false, false, false⟩ = false := by decide

end KR.Act_010513.Art_173_2
