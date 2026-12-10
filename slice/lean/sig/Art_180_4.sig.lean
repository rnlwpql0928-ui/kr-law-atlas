import LawSlice.Basic

namespace KR.Act_010513.Art_180_4

structure SharePeriodFacts where
  afterEarliestDisclosureDay : Bool
  noLaterThanOfferingOrSalePriceDecisionDay : Bool

-- nodes: KR:decree:010817:20261209#208_4-1
def sharePeriod (f : SharePeriodFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_4-1
def sharePeriodByDays (earliestDisclosureDay priceDecisionDay eventDay : Int) : Bool :=
  BODY

structure BondPeriodFacts where
  afterEarliestDisclosureDay : Bool
  noLaterThanConversionOrExercisePriceDecisionDay : Bool
  priceDecisionDayBeforeIssuanceDay : Bool

-- nodes: KR:decree:010817:20261209#208_4-3
def bondPeriod (f : BondPeriodFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_4-3
def bondPeriodByDays (earliestDisclosureDay priceDecisionDay issuanceDay eventDay : Int) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_4-2-1
def purchaseExceedsShortOrders (purchaseQuantity totalShortOrderQuantity : Nat) : Bool :=
  BODY

structure PurchaseFacts where
  purchaseExceedsAllShortOrders : Bool
  boughtByPriceCompetition : Bool
  onMultilateralTradingCompany : Bool
  withinExchangeRegularHoursUnderRules : Bool
  withinMultilateralRegularHoursUnderRules : Bool

-- nodes: KR:decree:010817:20261209#208_4-2-1
def purchaseException (contractDateInApplicablePeriod : Bool) (f : PurchaseFacts) : Bool :=
  BODY

structure NoticeExceptionFacts where
  liquiditySupplyForRelevantShares : Bool
  shortSoldOrEntrustedShortOrder : Bool
  fscLiquidityNoticeSatisfied : Bool
  analogousToItemOneOrTwo : Bool
  fscNoticeReasonForSmoothTrading : Bool

-- nodes: KR:decree:010817:20261209#208_4-2 KR:decree:010817:20261209#208_4-2-1 KR:decree:010817:20261209#208_4-2-2 KR:decree:010817:20261209#208_4-2-3
def decreeException (purchaseContractDateInApplicablePeriod : Bool) (p : PurchaseFacts) (n : NoticeExceptionFacts) : Bool :=
  BODY

structure ShareAcquisitionFacts where
  listedShareOfferingOrSalePlanDisclosed : Bool
  beforeOfferingOrSalePriceDecision : Bool
  sameIssueInSecuritiesMarket : Bool
  shortSold : Bool
  entrustedShortOrder : Bool
  acquisitionUnderThatOfferingOrSale : Bool
  fairOfferingOrSalePriceFormationNotImpaired : Bool

-- nodes: KR:act:010513:20261209#180_4-1 KR:decree:010817:20261209#208_4-1 KR:decree:010817:20261209#208_4-2
def shareAcquisitionRestricted (f : ShareAcquisitionFacts) (shortPeriod purchasePeriod : SharePeriodFacts) (p : PurchaseFacts) (n : NoticeExceptionFacts) : Bool :=
  BODY

structure BondAcquisitionFacts where
  listedCorporationConvertibleOrWarrantBondIssuePlanDisclosed : Bool
  beforeConversionOrExercisePriceDecision : Bool
  issuerSharesInSecuritiesMarket : Bool
  shortSold : Bool
  entrustedShortOrder : Bool
  acquisitionOfConvertibleOrWarrantBondUnderThatIssue : Bool
  fairConversionOrExercisePriceFormationNotImpaired : Bool

-- nodes: KR:act:010513:20261209#180_4-2 KR:decree:010817:20261209#208_4-3 KR:decree:010817:20261209#208_4-2
def bondAcquisitionRestricted (f : BondAcquisitionFacts) (shortPeriod purchasePeriod : BondPeriodFacts) (p : PurchaseFacts) (n : NoticeExceptionFacts) : Bool :=
  BODY

end KR.Act_010513.Art_180_4
