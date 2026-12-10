/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=180_4 block_sha256=82b01ee92712869be645a55742e3d5cccb7420c60b27acd6ce4fb36e090aac13
@source law_id=010817 mst=292487 ef_yd=20261209 article=208_4 block_sha256=c34634b59848e98c9b9a05ed0289917984530cce4af85de097f970e83a28cc39
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_180_4

structure SharePeriodFacts where
  afterEarliestDisclosureDay : Bool
  noLaterThanOfferingOrSalePriceDecisionDay : Bool

def sharePeriod (f : SharePeriodFacts) : Bool :=
  f.afterEarliestDisclosureDay && f.noLaterThanOfferingOrSalePriceDecisionDay

example : sharePeriod ⟨true, true⟩ = true := by decide
example : sharePeriod ⟨false, true⟩ = false := by decide
example : sharePeriod ⟨true, false⟩ = false := by decide

def sharePeriodByDays (earliestDisclosureDay priceDecisionDay eventDay : Int) : Bool :=
  sharePeriod ⟨decide (earliestDisclosureDay < eventDay), decide (eventDay <= priceDecisionDay)⟩

example : sharePeriodByDays 10 14 14 = true := by decide
example : sharePeriodByDays 10 14 10 = false := by decide
example : sharePeriodByDays 10 14 15 = false := by decide

structure BondPeriodFacts where
  afterEarliestDisclosureDay : Bool
  noLaterThanConversionOrExercisePriceDecisionDay : Bool
  priceDecisionDayBeforeIssuanceDay : Bool

def bondPeriod (f : BondPeriodFacts) : Bool :=
  f.afterEarliestDisclosureDay && f.noLaterThanConversionOrExercisePriceDecisionDay &&
    f.priceDecisionDayBeforeIssuanceDay

example : bondPeriod ⟨true, true, true⟩ = true := by decide
example : bondPeriod ⟨true, true, false⟩ = false := by decide
example : bondPeriod ⟨false, true, true⟩ = false := by decide
example : bondPeriod ⟨true, false, true⟩ = false := by decide

def bondPeriodByDays (earliestDisclosureDay priceDecisionDay issuanceDay eventDay : Int) : Bool :=
  bondPeriod ⟨decide (earliestDisclosureDay < eventDay), decide (eventDay <= priceDecisionDay),
    decide (priceDecisionDay < issuanceDay)⟩

example : bondPeriodByDays 10 14 15 14 = true := by decide
example : bondPeriodByDays 10 14 14 13 = false := by decide
example : bondPeriodByDays 10 14 15 10 = false := by decide

def purchaseExceedsShortOrders (purchaseQuantity totalShortOrderQuantity : Nat) : Bool :=
  decide (totalShortOrderQuantity < purchaseQuantity)

example : purchaseExceedsShortOrders 11 10 = true := by decide
example : purchaseExceedsShortOrders 10 10 = false := by decide
example : purchaseExceedsShortOrders 9 10 = false := by decide

structure PurchaseFacts where
  purchaseExceedsAllShortOrders : Bool
  boughtByPriceCompetition : Bool
  onMultilateralTradingCompany : Bool
  withinExchangeRegularHoursUnderRules : Bool
  withinMultilateralRegularHoursUnderRules : Bool

def purchaseException (contractDateInApplicablePeriod : Bool) (f : PurchaseFacts) : Bool :=
  contractDateInApplicablePeriod && f.purchaseExceedsAllShortOrders && f.boughtByPriceCompetition &&
    (if f.onMultilateralTradingCompany then f.withinMultilateralRegularHoursUnderRules
     else f.withinExchangeRegularHoursUnderRules)

example : purchaseException true ⟨true, true, false, true, false⟩ = true := by decide
example : purchaseException true ⟨true, true, true, true, false⟩ = false := by decide
example : purchaseException true ⟨true, true, true, false, true⟩ = true := by decide
example : purchaseException false ⟨true, true, false, true, false⟩ = false := by decide
example : purchaseException true ⟨false, true, false, true, false⟩ = false := by decide
example : purchaseException true ⟨true, false, false, true, false⟩ = false := by decide

structure NoticeExceptionFacts where
  liquiditySupplyForRelevantShares : Bool
  shortSoldOrEntrustedShortOrder : Bool
  fscLiquidityNoticeSatisfied : Bool
  analogousToItemOneOrTwo : Bool
  fscNoticeReasonForSmoothTrading : Bool

def decreeException (purchaseContractDateInApplicablePeriod : Bool) (p : PurchaseFacts) (n : NoticeExceptionFacts) : Bool :=
  purchaseException purchaseContractDateInApplicablePeriod p ||
    (n.liquiditySupplyForRelevantShares && n.shortSoldOrEntrustedShortOrder && n.fscLiquidityNoticeSatisfied) ||
    (n.analogousToItemOneOrTwo && n.fscNoticeReasonForSmoothTrading)

example : decreeException true ⟨true, true, false, true, false⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : decreeException false ⟨true, true, false, true, false⟩ ⟨false, false, false, false, false⟩ = false := by decide
example : decreeException false ⟨false, false, false, false, false⟩ ⟨true, true, true, false, false⟩ = true := by decide
example : decreeException false ⟨false, false, false, false, false⟩ ⟨false, false, false, true, true⟩ = true := by decide
example : decreeException false ⟨false, false, false, false, false⟩ ⟨true, true, false, true, false⟩ = false := by decide

structure ShareAcquisitionFacts where
  listedShareOfferingOrSalePlanDisclosed : Bool
  beforeOfferingOrSalePriceDecision : Bool
  sameIssueInSecuritiesMarket : Bool
  shortSold : Bool
  entrustedShortOrder : Bool
  acquisitionUnderThatOfferingOrSale : Bool
  fairOfferingOrSalePriceFormationNotImpaired : Bool

def shareAcquisitionRestricted (f : ShareAcquisitionFacts) (shortPeriod purchasePeriod : SharePeriodFacts) (p : PurchaseFacts) (n : NoticeExceptionFacts) : Bool :=
  f.listedShareOfferingOrSalePlanDisclosed && f.beforeOfferingOrSalePriceDecision &&
    sharePeriod shortPeriod && f.sameIssueInSecuritiesMarket && (f.shortSold || f.entrustedShortOrder) &&
    f.acquisitionUnderThatOfferingOrSale &&
    !(f.fairOfferingOrSalePriceFormationNotImpaired && decreeException (sharePeriod purchasePeriod) p n)

example : shareAcquisitionRestricted ⟨true, true, true, true, false, true, false⟩ ⟨true, true⟩ ⟨true, true⟩ ⟨true, true, false, true, false⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : shareAcquisitionRestricted ⟨true, true, true, false, true, true, true⟩ ⟨true, true⟩ ⟨true, true⟩ ⟨true, true, false, true, false⟩ ⟨false, false, false, false, false⟩ = false := by decide
example : shareAcquisitionRestricted ⟨true, false, true, true, false, true, false⟩ ⟨true, true⟩ ⟨true, true⟩ ⟨false, false, false, false, false⟩ ⟨false, false, false, false, false⟩ = false := by decide
example : shareAcquisitionRestricted ⟨true, true, true, false, true, true, true⟩ ⟨true, true⟩ ⟨false, true⟩ ⟨true, true, false, true, false⟩ ⟨false, false, false, false, false⟩ = true := by decide

structure BondAcquisitionFacts where
  listedCorporationConvertibleOrWarrantBondIssuePlanDisclosed : Bool
  beforeConversionOrExercisePriceDecision : Bool
  issuerSharesInSecuritiesMarket : Bool
  shortSold : Bool
  entrustedShortOrder : Bool
  acquisitionOfConvertibleOrWarrantBondUnderThatIssue : Bool
  fairConversionOrExercisePriceFormationNotImpaired : Bool

def bondAcquisitionRestricted (f : BondAcquisitionFacts) (shortPeriod purchasePeriod : BondPeriodFacts) (p : PurchaseFacts) (n : NoticeExceptionFacts) : Bool :=
  f.listedCorporationConvertibleOrWarrantBondIssuePlanDisclosed && f.beforeConversionOrExercisePriceDecision &&
    bondPeriod shortPeriod && f.issuerSharesInSecuritiesMarket && (f.shortSold || f.entrustedShortOrder) &&
    f.acquisitionOfConvertibleOrWarrantBondUnderThatIssue &&
    !(f.fairConversionOrExercisePriceFormationNotImpaired && decreeException (bondPeriod purchasePeriod) p n)

example : bondAcquisitionRestricted ⟨true, true, true, false, true, true, false⟩ ⟨true, true, true⟩ ⟨true, true, true⟩ ⟨true, true, false, true, false⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : bondAcquisitionRestricted ⟨true, true, true, true, false, true, true⟩ ⟨true, true, true⟩ ⟨true, true, true⟩ ⟨true, true, false, true, false⟩ ⟨false, false, false, false, false⟩ = false := by decide
example : bondAcquisitionRestricted ⟨true, true, true, true, false, true, false⟩ ⟨true, true, false⟩ ⟨true, true, true⟩ ⟨false, false, false, false, false⟩ ⟨false, false, false, false, false⟩ = false := by decide

end KR.Act_010513.Art_180_4
