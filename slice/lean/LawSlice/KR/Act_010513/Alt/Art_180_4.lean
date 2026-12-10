-- 나 쪽(Gemini 4 Neon. AIS 요청 한도로 1묶음은 웹 제미나이로 받음)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 3묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_180_4

namespace KR.Act_010513.Art_180_4.Alt

open LawSlice
open KR.Act_010513.Art_180_4

def sharePeriod (f : SharePeriodFacts) : Bool :=
  f.afterEarliestDisclosureDay && f.noLaterThanOfferingOrSalePriceDecisionDay

def sharePeriodByDays (earliestDisclosureDay priceDecisionDay eventDay : Int) : Bool :=
  decide (earliestDisclosureDay < eventDay) && decide (eventDay ≤ priceDecisionDay)

def bondPeriod (f : BondPeriodFacts) : Bool :=
  f.afterEarliestDisclosureDay &&
  f.noLaterThanConversionOrExercisePriceDecisionDay &&
  f.priceDecisionDayBeforeIssuanceDay

def bondPeriodByDays (earliestDisclosureDay priceDecisionDay issuanceDay eventDay : Int) : Bool :=
  decide (earliestDisclosureDay < eventDay) &&
  decide (eventDay ≤ priceDecisionDay) &&
  decide (priceDecisionDay < issuanceDay)

def purchaseExceedsShortOrders (purchaseQuantity totalShortOrderQuantity : Nat) : Bool :=
  decide (purchaseQuantity > totalShortOrderQuantity)

def purchaseException (contractDateInApplicablePeriod : Bool) (f : PurchaseFacts) : Bool :=
  contractDateInApplicablePeriod &&
  f.purchaseExceedsAllShortOrders &&
  f.boughtByPriceCompetition &&
  (if f.onMultilateralTradingCompany then f.withinMultilateralRegularHoursUnderRules
   else f.withinExchangeRegularHoursUnderRules)

def decreeException (purchaseContractDateInApplicablePeriod : Bool) (p : PurchaseFacts) (n : NoticeExceptionFacts) : Bool :=
  purchaseException purchaseContractDateInApplicablePeriod p ||
  (n.fscLiquidityNoticeSatisfied && n.liquiditySupplyForRelevantShares && n.shortSoldOrEntrustedShortOrder) ||
  (n.analogousToItemOneOrTwo && n.fscNoticeReasonForSmoothTrading)

def shareAcquisitionRestricted (f : ShareAcquisitionFacts) (shortPeriod purchasePeriod : SharePeriodFacts) (p : PurchaseFacts) (n : NoticeExceptionFacts) : Bool :=
  f.listedShareOfferingOrSalePlanDisclosed &&
  f.beforeOfferingOrSalePriceDecision &&
  sharePeriod shortPeriod &&
  f.sameIssueInSecuritiesMarket &&
  (f.shortSold || f.entrustedShortOrder) &&
  f.acquisitionUnderThatOfferingOrSale &&
  !(f.fairOfferingOrSalePriceFormationNotImpaired && decreeException (sharePeriod purchasePeriod) p n)

def bondAcquisitionRestricted (f : BondAcquisitionFacts) (shortPeriod purchasePeriod : BondPeriodFacts) (p : PurchaseFacts) (n : NoticeExceptionFacts) : Bool :=
  f.listedCorporationConvertibleOrWarrantBondIssuePlanDisclosed &&
  f.beforeConversionOrExercisePriceDecision &&
  bondPeriod shortPeriod &&
  f.issuerSharesInSecuritiesMarket &&
  (f.shortSold || f.entrustedShortOrder) &&
  f.acquisitionOfConvertibleOrWarrantBondUnderThatIssue &&
  !(f.fairConversionOrExercisePriceFormationNotImpaired && decreeException (bondPeriod purchasePeriod) p n)

end KR.Act_010513.Art_180_4.Alt
