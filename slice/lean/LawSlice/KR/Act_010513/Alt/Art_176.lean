-- 나 쪽(Gemini 4 Neon. AIS가 잘린 묶음만 웹 제미나이로 받음)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 18묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_176

namespace KR.Act_010513.Art_176.Alt

open LawSlice
open KR.Act_010513.Art_176

def concertedSale (f : ConcertedTradeFacts) : Bool :=
  f.priorAgreementWithCounterparty &&
  f.sameTime &&
  (f.samePrice || f.sameAgreedFigure) &&
  f.sameSecurityOrExchangeDerivative &&
  f.ownSaleOtherPurchase

-- nodes: KR:act:010513:20261209#176-1-2

def concertedPurchase (f : ConcertedTradeFacts) : Bool :=
  f.priorAgreementWithCounterparty &&
  f.sameTime &&
  (f.samePrice || f.sameAgreedFigure) &&
  f.sameSecurityOrExchangeDerivative &&
  f.ownPurchaseOtherSale

-- nodes: KR:act:010513:20261209#176-1-3

def washTrade (f : WashTradeFacts) : Bool :=
  f.tradeOfRelevantInstrument &&
  f.fictitiousTrade &&
  !f.intendedTransferOfRights

-- nodes: KR:act:010513:20261209#176-1-4

def entrustedManipulativeTrade (f : ParagraphOneConduct) : Bool :=
  (concertedSale f.concert || concertedPurchase f.concert || washTrade f.wash) &&
  (f.entrustedAct || f.acceptedEntrustment)

def paragraphOneRequirements (f : ParagraphOneFacts) : Bool :=
  f.listedSecurityOrExchangeDerivative &&
    f.concerningTrade &&
    (f.purposeMisleadActiveTrading || f.purposeCauseOtherWrongJudgment) &&
    ((f.conduct.ownAct &&
        (concertedSale f.conduct.concert ||
          concertedPurchase f.conduct.concert ||
          washTrade f.conduct.wash)) ||
      entrustedManipulativeTrade f.conduct)

def decree202Price (f : PriceOriginFacts) : Bool :=
  (f.listedSecurity || f.listedUnderFscNotice) &&
    f.firstPriceFormedInSecuritiesMarket

def article176MarketPrice (f : PriceOriginFacts) : Bool :=
  f.priceFormedInSecuritiesMarket ||
    f.priceFormedInDerivativesMarket ||
    f.priceFormedByMtfIntermediatingListedShares ||
    decree202Price f

def inducementTrade (f : InducementTradeFacts) : Bool :=
  (f.tradeOfRelevantInstrument || f.entrustedSuchTrade || f.acceptedSuchTrade) &&
    (f.misleadsAsActiveTrading || (f.changesPrice && article176MarketPrice f.priceOrigin))

def manipulationRumor (f : ManipulationRumorFacts) : Bool :=
  f.spreadsStatement &&
  f.statementAboutRelevantInstrumentPriceChanges &&
  f.attributesChangeToOwnOrOtherMarketManipulation

def materialMisrepresentation (f : MisrepresentationFacts) : Bool :=
  f.inTradingRelevantInstrument &&
  f.materialFact &&
  (f.falseRepresentation || f.misleadingRepresentation)

def paragraphTwoRequirements (f : ParagraphTwoFacts) : Bool :=
  f.listedSecurityOrExchangeDerivative &&
  f.purposeInduceTrading &&
  (inducementTrade f.trade ||
   manipulationRumor f.rumor ||
   materialMisrepresentation f.representation)

def decree203FilingDealer (f : DealerFacts) : Bool :=
  f.investmentDealer &&
  f.filedUnderArticle119ParagraphOne &&
  (f.filingStatesStabilization || f.filingStatesMarketMaking)

def decree203ContractDealer (f : DealerFacts) : Bool :=
  f.investmentDealer &&
    !f.filedUnderArticle119ParagraphOne &&
    (f.underwritingContractStatesStabilization || f.underwritingContractStatesMarketMaking)

def decree203Dealer (f : DealerFacts) : Bool :=
  decree203FilingDealer f || decree203ContractDealer f

def article176Dealer (f : DealerFacts) : Bool :=
  f.investmentDealer &&
    f.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity &&
    decree203Dealer f

def operationDisclosure (dealer : DealerFacts) (d : OperationDocuments) : Bool :=
  decree203Dealer dealer &&
    (if decree203ContractDealer dealer then
      d.contractStatesOperationAllowed && d.contractNamesMarket
    else
      d.prospectusStatesOperationAllowed && d.prospectusNamesMarket)

def operationVenue (dealer : DealerFacts) (d : OperationDocuments) : Bool :=
  decree203Dealer dealer && (d.venueNamedInProspectus || d.venueNamedInContract)

def stabilizationNoticeContents (n : StabilizationNoticeFacts) : Bool :=
  n.dealerName &&
    (!n.jointWithAnotherDealer || n.otherDealerName) &&
    n.securityNameAndTradePrice &&
    n.openingDayAndTime &&
    n.stabilizationPeriod &&
    n.offeringOrSalePriceAndTotalAmount &&
    n.marketName

def stabilizationNoticeRequired (dealer : DealerFacts) (n : StabilizationNoticeFacts) : Bool :=
  decree203Dealer dealer && n.firstStabilizationDuringPeriod

def stabilizationNoticeCompliance (dealer : DealerFacts) (n : StabilizationNoticeFacts) : Bool :=
  if stabilizationNoticeRequired dealer n then
    stabilizationNoticeContents n && n.submittedToFsc && n.submittedToExchange && n.withoutDelay
  else
    true

def firstStabilizationPriceAllowed (purchasePrice precedingPrice averagePriceTwentyDays : Int) : Bool :=
  decide (purchasePrice ≤ precedingPrice) && decide (purchasePrice ≤ averagePriceTwentyDays)

def sameOpeningDayLaterPriceAllowed (purchasePrice dealerOpeningPrice : Int) : Bool :=
  decide (purchasePrice ≤ dealerOpeningPrice)

def laterDayStabilizationPriceAllowed (purchasePrice lowestApplicableOpeningPrice precedingMarketTradePrice : Int) : Bool :=
  decide (purchasePrice ≤ lowestApplicableOpeningPrice) &&
    decide (purchasePrice ≤ precedingMarketTradePrice)

def openingDayPriceAllowed (f : StabilizationPriceFacts) : Bool :=
  if f.firstStabilization then
    f.withinFirstPriceCap
  else
    f.withinOwnOpeningPriceCap

def stabilizationPurchaseAllowed (dealer : DealerFacts) (f : StabilizationPriceFacts) : Bool :=
  decree203Dealer dealer &&
    (!f.purchaseOfStabilizationSecurity ||
      (if f.onOpeningDay then openingDayPriceAllowed f else f.withinLaterDayPriceCap))

def reportByNextDay (tradeDay submittedDay : Int) : Bool :=
  decide (submittedDay ≤ nextDay tradeDay)

def operationReportContents (r : OperationReportFacts) : Bool :=
  r.securityName && r.tradeDetails && r.dealerName

def operationReportRequired (dealer : DealerFacts) (r : OperationReportFacts) : Bool :=
  decree203Dealer dealer && r.tradeInOperationSecurityAtVenueDuringOpeningThroughEnd

def operationReportCompliance (dealer : DealerFacts) (r : OperationReportFacts) : Bool :=
  if operationReportRequired dealer r then
    operationReportContents r &&
      r.preparedReport &&
      r.submittedToFsc &&
      r.submittedToExchange &&
      r.byNextDay
  else
    true

def publicRecordCompliance (f : PublicRecordFacts) : Bool :=
  if f.authorityIsFscOrExchange && f.recordIsOperationNoticeOrReport then
    f.keptForThreeYearsFromApplicableStart &&
      f.disclosedUsingInternetHomepageEtc
  else
    true

def decree204Period (tradeDay subscriptionEndDay priceFixationDay : Int) (priceFixedBetweenSpecifiedDays : Bool) : Bool :=
  let startDay := stabilizationStartDay subscriptionEndDay priceFixationDay priceFixedBetweenSpecifiedDays
  decide (startDay ≤ tradeDay) && decide (tradeDay ≤ subscriptionEndDay)

def actStabilizationStartWithinThirtyDays (startDay subscriptionEndDay : Int) : Bool :=
  decide (subscriptionEndDay - 30 ≤ startDay) && decide (startDay ≤ subscriptionEndDay)

def stabilizationTiming (tradeDay subscriptionEndDay priceFixationDay : Int) (priceFixedBetweenSpecifiedDays : Bool) : Bool :=
  let startDay := stabilizationStartDay subscriptionEndDay priceFixationDay priceFixedBetweenSpecifiedDays
  actStabilizationStartWithinThirtyDays startDay subscriptionEndDay &&
  decree204Period tradeDay subscriptionEndDay priceFixationDay priceFixedBetweenSpecifiedDays

def marketMakingNoticeContents (n : MarketMakingNoticeFacts) : Bool :=
  n.dealerName &&
  (!n.jointWithAnotherDealer || n.otherDealerName) &&
  n.securityName &&
  n.openingDayAndTime &&
  n.marketMakingPeriod &&
  n.marketName

def marketMakingAdvanceNotice (dealer : DealerFacts) (n : MarketMakingNoticeFacts) : Bool :=
  decree203Dealer dealer &&
  marketMakingNoticeContents n &&
  n.submittedInAdvanceToFsc &&
  n.submittedInAdvanceToExchange

def marketMakingPriceAllowed (buy sell : Bool) (tradePrice offeringOrSalePrice adjustedPrice : Int) (exRights exDividend exInterest : Bool) : Bool :=
  let refPrice := marketMakingReferencePrice offeringOrSalePrice adjustedPrice exRights exDividend exInterest
  (!buy || decide (tradePrice ≤ refPrice)) &&
  (!sell || decide (refPrice ≤ tradePrice))

def decree205Period (listingDay oneMonthAfterListing sixMonthsAfterListing contractEndDay tradeDay : Int) (endSpecifiedByUnderwritingContract : Bool) : Bool :=
  endSpecifiedByUnderwritingContract &&
    decide (oneMonthAfterListing ≤ contractEndDay) &&
    decide (contractEndDay ≤ sixMonthsAfterListing) &&
    decide (listingDay ≤ tradeDay) &&
    decide (tradeDay ≤ contractEndDay)

def marketMakingTiming (listingDay oneMonthAfterListing sixMonthsAfterListing contractEndDay tradeDay : Int) (endSpecifiedByUnderwritingContract : Bool) : Bool :=
  decide (listingDay ≤ tradeDay) &&
    decide (tradeDay ≤ sixMonthsAfterListing) &&
    decree205Period listingDay oneMonthAfterListing sixMonthsAfterListing contractEndDay tradeDay endSpecifiedByUnderwritingContract

def holdsOverThirtyPercent (held total : Nat) : Bool :=
  decide (0 < total) && decide (total * 30 < held * 100)

def holdsOverTenPercent (held total : Nat) : Bool :=
  decide (0 < total) && decide (total * 10 < held * 100)

def decree206OwnershipRelation (f : CompanyRelationFacts) : Bool :=
  f.ownsOverThirtyPercent || (f.ownsOverTenPercent && f.relationUnderArticle2Item5)

def decree206SellingOwner (f : CommissionerFacts) : Bool :=
  f.securityBeingSold &&
    (if f.transferredUnderUnderwritingContract then
      f.transferorUnderUnderwritingContract
    else
      f.ownerOfSecurityBeingSold)

def decree206RelatedCompany (f : CommissionerFacts) : Bool :=
  f.companyOrDirectorOfCompany &&
    (decree206OwnershipRelation f.issuerToCompany ||
      decree206OwnershipRelation f.companyToIssuer)

def decree206DesignatedCommissioner (f : CommissionerFacts) : Bool :=
  f.designatedByIssuerOrOwnerOfOfferedOrSoldSecurity &&
    f.designatedForStabilizationCommission &&
    f.notifiedFscInAdvance &&
    f.notifiedExchangeInAdvance

def decree206Commissioner (f : CommissionerFacts) : Bool :=
  f.directorOfIssuerOfOfferedOrSoldSecurity ||
  decree206SellingOwner f ||
  decree206RelatedCompany f ||
  decree206DesignatedCommissioner f

def stabilizationTradeMethod (f : StabilizationTradeFacts) : Bool :=
  operationDisclosure f.dealer f.documents &&
  operationVenue f.dealer f.documents &&
  stabilizationPurchaseAllowed f.dealer f.prices

def stabilizationException (f : StabilizationTradeFacts) : Bool :=
  article176Dealer f.dealer &&
  stabilizationTradeMethod f &&
  f.withinStabilizationTiming &&
  f.tradeToStabilizeSecurityPrice &&
  f.purposeFacilitateOfferingOrSale

def marketMakingTradeMethod (f : MarketMakingTradeFacts) : Bool :=
  marketMakingAdvanceNotice f.dealer f.notice &&
  f.withinMarketMakingPriceRule &&
  operationDisclosure f.dealer f.documents &&
  operationVenue f.dealer f.documents

def marketMakingException (f : MarketMakingTradeFacts) : Bool :=
  article176Dealer f.dealer &&
  marketMakingTradeMethod f &&
  f.withinMarketMakingTiming &&
  f.tradeToCreateSupplyAndDemandOfOfferedOrSoldSecurity

def stabilizationCommissionException (f : CommissionFacts) : Bool :=
  decree206Commissioner f.commissioner &&
  article176Dealer f.dealer &&
  f.commissionStabilizationToDealer

def stabilizationAcceptanceException (f : CommissionFacts) : Bool :=
  article176Dealer f.dealer &&
  decree206Commissioner f.commissioner &&
  f.commissionStabilizationToDealer &&
  f.dealerAcceptsStabilizationCommission

def marketMakingCommissionException (f : CommissionFacts) : Bool :=
  f.commissionerUnderwriterOfOfferedOrSoldSecurity &&
  article176Dealer f.dealer &&
  f.commissionMarketMakingToDealer

def marketMakingAcceptanceException (f : CommissionFacts) : Bool :=
  article176Dealer f.dealer &&
  f.commissionerUnderwriterOfOfferedOrSoldSecurity &&
  f.dealerAcceptsMarketMakingCommission

def paragraphThreeException (f : ParagraphThreeFacts) : Bool :=
  stabilizationException f.stabilization ||
  marketMakingException f.marketMaking ||
  stabilizationCommissionException f.commission ||
  stabilizationAcceptanceException f.commission ||
  marketMakingCommissionException f.commission ||
  marketMakingAcceptanceException f.commission

def paragraphThreeRequirements (f : ParagraphThreeFacts) : Bool :=
  f.listedSecurityOrExchangeDerivative &&
  (f.purposeFixPrice || f.purposeStabilizePrice) &&
  (f.seriesOfTrades || f.entrustSeriesOfTrades || f.acceptEntrustmentOfSeries) &&
  !paragraphThreeException f

def decree206TwoComparableCase (f : CrossMarketScopeFacts) : Bool :=
  f.exchangeDeterminedDerivativeItemUnderArticle377ParagraphOneItemSix

def paragraphFourScope (f : CrossMarketScopeFacts) : Bool :=
  f.securityListedOnExchange ||
  f.derivativeListedOnExchange ||
  f.underlyingOfSecurityListedOnExchange ||
  f.underlyingOfDerivativeListedOnExchange ||
  decree206TwoComparableCase f

def linkedFromConvertibleOrWarrantBond (f : LinkedSecurityFacts) : Bool :=
  f.baseConvertibleOrWarrantBondTrade &&
  (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) &&
  f.linkedToBaseConvertibleOrWarrantBond &&
  ((f.targetExchangeableBond && f.targetExchangeableForBaseConvertibleOrWarrantBond) ||
    f.targetEquity ||
    (f.targetDerivativeLinkedSecurity && f.targetDerivativeLinkedUnderlyingIsBaseConvertibleOrWarrantBond) ||
    (f.targetDepositaryReceipt && f.targetDepositaryRelatedToBaseConvertibleOrWarrantBond))

def linkedFromExchangeableBond (f : LinkedSecurityFacts) : Bool :=
  f.baseExchangeableBondTrade &&
  (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) &&
  f.exchangeTargetOfBaseExchangeableBond &&
  (f.targetConvertibleOrWarrantBond ||
    f.targetEquity ||
    f.targetDerivativeLinkedSecurity ||
    f.targetDepositaryReceipt)

def linkedFromEquity (f : LinkedSecurityFacts) : Bool :=
  f.baseEquityTrade &&
  (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) &&
  f.linkedToBaseEquity &&
  (f.targetConvertibleOrWarrantBond ||
    (f.targetExchangeableBond && f.targetExchangeableForBaseEquity) ||
    (f.targetDerivativeLinkedSecurity && f.targetDerivativeLinkedUnderlyingIsBaseEquity) ||
    (f.targetDepositaryReceipt && f.targetDepositaryRelatedToBaseEquity) ||
    (f.targetEquity && f.targetOtherEquityThanBase))

def linkedFromDerivativeLinkedSecurity (f : LinkedSecurityFacts) : Bool :=
  f.baseDerivativeLinkedSecurityTrade &&
  (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) &&
  f.underlyingOfBaseDerivativeLinkedSecurity &&
  (f.targetConvertibleOrWarrantBond ||
   (f.targetExchangeableBond && f.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDepositary) ||
   f.targetEquity ||
   f.targetDepositaryReceipt)

def linkedFromDepositaryReceipt (f : LinkedSecurityFacts) : Bool :=
  f.baseDepositaryReceiptTrade &&
  (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) &&
  f.basisOfBaseDepositaryReceipt &&
  (f.targetConvertibleOrWarrantBond ||
   (f.targetExchangeableBond && f.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDerivativeLinked) ||
   f.targetEquity ||
   f.targetDerivativeLinkedSecurity)

def decree207LinkedSecurity (f : LinkedSecurityFacts) : Bool :=
  linkedFromConvertibleOrWarrantBond f ||
  linkedFromExchangeableBond f ||
  linkedFromEquity f ||
  linkedFromDerivativeLinkedSecurity f ||
  linkedFromDepositaryReceipt f

def derivativeToUnderlyingAct (f : CrossMarketActFacts) : Bool :=
  f.derivativeTradeOrOtherTransaction &&
  (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) &&
  f.changedOrFixedPriceOfDerivativeUnderlying

def underlyingToDerivativeAct (f : CrossMarketActFacts) : Bool :=
  f.derivativeUnderlyingTradeOrOtherTransaction &&
    (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) &&
    f.changedOrFixedPriceOfDerivative

def linkedSecurityAct (f : CrossMarketActFacts) : Bool :=
  f.securityTradeOrOtherTransaction &&
    (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) &&
    decree207LinkedSecurity f.linked &&
    (f.changedOrFixedPriceOfLinkedSecurity || f.changedOrFixedPriceOfLinkedSecurityUnderlying)

def underlyingToSecurityAct (f : CrossMarketActFacts) : Bool :=
  f.securityUnderlyingTradeOrOtherTransaction &&
    (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) &&
    f.changedOrFixedPriceOfSecurity

def relatedDerivativeAct (f : CrossMarketActFacts) : Bool :=
  f.derivativeTradeOrOtherTransaction &&
    (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) &&
    (f.otherDerivativeHasSameUnderlying || f.otherDerivativeHasSimilarUnderlying) &&
    f.changedOrFixedPriceOfOtherDerivative

def paragraphFourRequirements (f : ParagraphFourFacts) : Bool :=
  paragraphFourScope f.scope &&
  f.relatedToTradeOrOtherTransactionOfSecurityOrDerivative &&
  (derivativeToUnderlyingAct f.conduct ||
    underlyingToDerivativeAct f.conduct ||
    linkedSecurityAct f.conduct ||
    underlyingToSecurityAct f.conduct ||
    relatedDerivativeAct f.conduct)

end KR.Act_010513.Art_176.Alt
