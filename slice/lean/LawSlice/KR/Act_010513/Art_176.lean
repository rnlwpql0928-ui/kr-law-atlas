/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=176 block_sha256=478a5fa7413572dcbd3fa69096eddb999bd8d59af5d74c57ff847c1fcfe79566
@source law_id=010817 mst=292487 ef_yd=20261209 article=202 block_sha256=9a7515a03ec0c4a0b10b2992f6e11d4917e2a7a510ccc38e62bd363b48695c09
@source law_id=010817 mst=292487 ef_yd=20261209 article=203 block_sha256=9247d60c9defda63e654123290e92eb461954c478206abbbf5bbeb7f54a96652
@source law_id=010817 mst=292487 ef_yd=20261209 article=204 block_sha256=d10ab1ec490a1906bb6f78487b4c422c63eeafe004095cdeb6752d865ae33f3e
@source law_id=010817 mst=292487 ef_yd=20261209 article=205 block_sha256=e33037427a4a38c362c6e04193fce66a808f8dd0530e8500bcbcfcaa179ad0dc
@source law_id=010817 mst=292487 ef_yd=20261209 article=206 block_sha256=03e55fafe5585061be1cd34bdbbc549409ed8ec5c81fa94cc5439d0be31581e9
@source law_id=010817 mst=292487 ef_yd=20261209 article=206_2 block_sha256=ee4056d28dae2dca8482a1fdea793d6d16fac693a0b1ffd6dea9b36859ac50a7
@source law_id=010817 mst=292487 ef_yd=20261209 article=207 block_sha256=7fbe64d0f1f76a6e381d2798e58293f2e3f7a6f48b5c8fe20a4501804313c10d
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_176

structure ConcertedTradeFacts where
  priorAgreementWithCounterparty : Bool
  sameTime : Bool
  samePrice : Bool
  sameAgreedFigure : Bool
  sameSecurityOrExchangeDerivative : Bool
  ownSaleOtherPurchase : Bool
  ownPurchaseOtherSale : Bool
  deriving Inhabited

def concertedSale (f : ConcertedTradeFacts) : Bool :=
  f.priorAgreementWithCounterparty && f.sameTime && (f.samePrice || f.sameAgreedFigure) &&
    f.sameSecurityOrExchangeDerivative && f.ownSaleOtherPurchase

example : concertedSale { (default : ConcertedTradeFacts) with priorAgreementWithCounterparty := true, sameTime := true, samePrice := true, sameSecurityOrExchangeDerivative := true, ownSaleOtherPurchase := true } = true := by decide
example : concertedSale { (default : ConcertedTradeFacts) with priorAgreementWithCounterparty := true, sameTime := true, sameAgreedFigure := true, sameSecurityOrExchangeDerivative := true, ownSaleOtherPurchase := true } = true := by decide
example : concertedSale { (default : ConcertedTradeFacts) with sameTime := true, samePrice := true, sameSecurityOrExchangeDerivative := true, ownSaleOtherPurchase := true } = false := by decide

def concertedPurchase (f : ConcertedTradeFacts) : Bool :=
  f.priorAgreementWithCounterparty && f.sameTime && (f.samePrice || f.sameAgreedFigure) &&
    f.sameSecurityOrExchangeDerivative && f.ownPurchaseOtherSale

example : concertedPurchase { (default : ConcertedTradeFacts) with priorAgreementWithCounterparty := true, sameTime := true, sameAgreedFigure := true, sameSecurityOrExchangeDerivative := true, ownPurchaseOtherSale := true } = true := by decide
example : concertedPurchase { (default : ConcertedTradeFacts) with priorAgreementWithCounterparty := true, sameTime := true, samePrice := true, sameSecurityOrExchangeDerivative := true, ownSaleOtherPurchase := true } = false := by decide

structure WashTradeFacts where
  tradeOfRelevantInstrument : Bool
  fictitiousTrade : Bool
  intendedTransferOfRights : Bool
  deriving Inhabited

def washTrade (f : WashTradeFacts) : Bool :=
  f.tradeOfRelevantInstrument && f.fictitiousTrade && !f.intendedTransferOfRights

example : washTrade { (default : WashTradeFacts) with tradeOfRelevantInstrument := true, fictitiousTrade := true } = true := by decide
example : washTrade { (default : WashTradeFacts) with tradeOfRelevantInstrument := true, fictitiousTrade := true, intendedTransferOfRights := true } = false := by decide

structure ParagraphOneConduct where
  concert : ConcertedTradeFacts
  wash : WashTradeFacts
  ownAct : Bool
  entrustedAct : Bool
  acceptedEntrustment : Bool
  deriving Inhabited

def entrustedManipulativeTrade (f : ParagraphOneConduct) : Bool :=
  (f.entrustedAct || f.acceptedEntrustment) &&
    (concertedSale f.concert || concertedPurchase f.concert || washTrade f.wash)

example : entrustedManipulativeTrade { (default : ParagraphOneConduct) with wash := { (default : WashTradeFacts) with tradeOfRelevantInstrument := true, fictitiousTrade := true }, entrustedAct := true } = true := by decide
example : entrustedManipulativeTrade { (default : ParagraphOneConduct) with wash := { (default : WashTradeFacts) with tradeOfRelevantInstrument := true, fictitiousTrade := true }, acceptedEntrustment := true } = true := by decide
example : entrustedManipulativeTrade { (default : ParagraphOneConduct) with wash := { (default : WashTradeFacts) with tradeOfRelevantInstrument := true, fictitiousTrade := true }, ownAct := true } = false := by decide
example : entrustedManipulativeTrade { (default : ParagraphOneConduct) with entrustedAct := true } = false := by decide

structure ParagraphOneFacts where
  listedSecurityOrExchangeDerivative : Bool
  concerningTrade : Bool
  purposeMisleadActiveTrading : Bool
  purposeCauseOtherWrongJudgment : Bool
  conduct : ParagraphOneConduct
  deriving Inhabited

def paragraphOneRequirements (f : ParagraphOneFacts) : Bool :=
  f.listedSecurityOrExchangeDerivative && f.concerningTrade &&
    (f.purposeMisleadActiveTrading || f.purposeCauseOtherWrongJudgment) &&
    ((f.conduct.ownAct && (concertedSale f.conduct.concert || concertedPurchase f.conduct.concert ||
        washTrade f.conduct.wash)) || entrustedManipulativeTrade f.conduct)

example : paragraphOneRequirements { (default : ParagraphOneFacts) with listedSecurityOrExchangeDerivative := true, concerningTrade := true, purposeCauseOtherWrongJudgment := true, conduct := { (default : ParagraphOneConduct) with ownAct := true, wash := { (default : WashTradeFacts) with tradeOfRelevantInstrument := true, fictitiousTrade := true } } } = true := by decide
example : paragraphOneRequirements { (default : ParagraphOneFacts) with listedSecurityOrExchangeDerivative := true, concerningTrade := true, purposeMisleadActiveTrading := true, conduct := { (default : ParagraphOneConduct) with acceptedEntrustment := true, wash := { (default : WashTradeFacts) with tradeOfRelevantInstrument := true, fictitiousTrade := true } } } = true := by decide
example : paragraphOneRequirements { (default : ParagraphOneFacts) with listedSecurityOrExchangeDerivative := true, concerningTrade := true, conduct := { (default : ParagraphOneConduct) with ownAct := true, wash := { (default : WashTradeFacts) with tradeOfRelevantInstrument := true, fictitiousTrade := true } } } = false := by decide

structure PriceOriginFacts where
  listedSecurity : Bool
  listedUnderFscNotice : Bool
  firstPriceFormedInSecuritiesMarket : Bool
  priceFormedInSecuritiesMarket : Bool
  priceFormedInDerivativesMarket : Bool
  priceFormedByMtfIntermediatingListedShares : Bool
  deriving Inhabited

def decree202Price (f : PriceOriginFacts) : Bool :=
  (f.listedSecurity || f.listedUnderFscNotice) && f.firstPriceFormedInSecuritiesMarket

example : decree202Price { (default : PriceOriginFacts) with listedSecurity := true, firstPriceFormedInSecuritiesMarket := true } = true := by decide
example : decree202Price { (default : PriceOriginFacts) with listedUnderFscNotice := true, firstPriceFormedInSecuritiesMarket := true } = true := by decide
example : decree202Price { (default : PriceOriginFacts) with listedSecurity := true } = false := by decide

def article176MarketPrice (f : PriceOriginFacts) : Bool :=
  f.priceFormedInSecuritiesMarket || f.priceFormedInDerivativesMarket ||
    f.priceFormedByMtfIntermediatingListedShares || decree202Price f

example : article176MarketPrice { (default : PriceOriginFacts) with priceFormedByMtfIntermediatingListedShares := true } = true := by decide
example : article176MarketPrice { (default : PriceOriginFacts) with listedUnderFscNotice := true, firstPriceFormedInSecuritiesMarket := true } = true := by decide
example : article176MarketPrice (default : PriceOriginFacts) = false := by decide

structure InducementTradeFacts where
  tradeOfRelevantInstrument : Bool
  entrustedSuchTrade : Bool
  acceptedSuchTrade : Bool
  misleadsAsActiveTrading : Bool
  changesPrice : Bool
  priceOrigin : PriceOriginFacts
  deriving Inhabited

def inducementTrade (f : InducementTradeFacts) : Bool :=
  (f.tradeOfRelevantInstrument || f.entrustedSuchTrade || f.acceptedSuchTrade) &&
    (f.misleadsAsActiveTrading || (f.changesPrice && article176MarketPrice f.priceOrigin))

example : inducementTrade { (default : InducementTradeFacts) with tradeOfRelevantInstrument := true, misleadsAsActiveTrading := true } = true := by decide
example : inducementTrade { (default : InducementTradeFacts) with entrustedSuchTrade := true, changesPrice := true, priceOrigin := { (default : PriceOriginFacts) with priceFormedInDerivativesMarket := true } } = true := by decide
example : inducementTrade { (default : InducementTradeFacts) with tradeOfRelevantInstrument := true, changesPrice := true } = false := by decide

structure ManipulationRumorFacts where
  spreadsStatement : Bool
  statementAboutRelevantInstrumentPriceChanges : Bool
  attributesChangeToOwnOrOtherMarketManipulation : Bool
  deriving Inhabited

def manipulationRumor (f : ManipulationRumorFacts) : Bool :=
  f.spreadsStatement && f.statementAboutRelevantInstrumentPriceChanges &&
    f.attributesChangeToOwnOrOtherMarketManipulation

example : manipulationRumor { (default : ManipulationRumorFacts) with spreadsStatement := true, statementAboutRelevantInstrumentPriceChanges := true, attributesChangeToOwnOrOtherMarketManipulation := true } = true := by decide
example : manipulationRumor { (default : ManipulationRumorFacts) with spreadsStatement := true, statementAboutRelevantInstrumentPriceChanges := true } = false := by decide

structure MisrepresentationFacts where
  inTradingRelevantInstrument : Bool
  materialFact : Bool
  falseRepresentation : Bool
  misleadingRepresentation : Bool
  deriving Inhabited

def materialMisrepresentation (f : MisrepresentationFacts) : Bool :=
  f.inTradingRelevantInstrument && f.materialFact &&
    (f.falseRepresentation || f.misleadingRepresentation)

example : materialMisrepresentation { (default : MisrepresentationFacts) with inTradingRelevantInstrument := true, materialFact := true, falseRepresentation := true } = true := by decide
example : materialMisrepresentation { (default : MisrepresentationFacts) with inTradingRelevantInstrument := true, materialFact := true, misleadingRepresentation := true } = true := by decide
example : materialMisrepresentation { (default : MisrepresentationFacts) with inTradingRelevantInstrument := true, falseRepresentation := true } = false := by decide

structure ParagraphTwoFacts where
  listedSecurityOrExchangeDerivative : Bool
  purposeInduceTrading : Bool
  trade : InducementTradeFacts
  rumor : ManipulationRumorFacts
  representation : MisrepresentationFacts
  deriving Inhabited

def paragraphTwoRequirements (f : ParagraphTwoFacts) : Bool :=
  f.listedSecurityOrExchangeDerivative && f.purposeInduceTrading &&
    (inducementTrade f.trade || manipulationRumor f.rumor || materialMisrepresentation f.representation)

example : paragraphTwoRequirements { (default : ParagraphTwoFacts) with listedSecurityOrExchangeDerivative := true, purposeInduceTrading := true, trade := { (default : InducementTradeFacts) with tradeOfRelevantInstrument := true, misleadsAsActiveTrading := true } } = true := by decide
example : paragraphTwoRequirements { (default : ParagraphTwoFacts) with listedSecurityOrExchangeDerivative := true, trade := { (default : InducementTradeFacts) with tradeOfRelevantInstrument := true, misleadsAsActiveTrading := true } } = false := by decide

structure DealerFacts where
  investmentDealer : Bool
  underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity : Bool
  filedUnderArticle119ParagraphOne : Bool
  filingStatesStabilization : Bool
  filingStatesMarketMaking : Bool
  underwritingContractStatesStabilization : Bool
  underwritingContractStatesMarketMaking : Bool
  deriving Inhabited

def decree203FilingDealer (f : DealerFacts) : Bool :=
  f.investmentDealer && f.filedUnderArticle119ParagraphOne &&
    (f.filingStatesStabilization || f.filingStatesMarketMaking)

example : decree203FilingDealer { (default : DealerFacts) with investmentDealer := true, filedUnderArticle119ParagraphOne := true, filingStatesMarketMaking := true } = true := by decide
example : decree203FilingDealer { (default : DealerFacts) with investmentDealer := true, filedUnderArticle119ParagraphOne := true } = false := by decide

def decree203ContractDealer (f : DealerFacts) : Bool :=
  f.investmentDealer && !f.filedUnderArticle119ParagraphOne &&
    (f.underwritingContractStatesStabilization || f.underwritingContractStatesMarketMaking)

example : decree203ContractDealer { (default : DealerFacts) with investmentDealer := true, underwritingContractStatesStabilization := true } = true := by decide
example : decree203ContractDealer { (default : DealerFacts) with investmentDealer := true, filedUnderArticle119ParagraphOne := true, underwritingContractStatesStabilization := true } = false := by decide

def decree203Dealer (f : DealerFacts) : Bool :=
  decree203FilingDealer f || decree203ContractDealer f

example : decree203Dealer { (default : DealerFacts) with investmentDealer := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } = true := by decide
example : decree203Dealer { (default : DealerFacts) with investmentDealer := true, underwritingContractStatesMarketMaking := true } = true := by decide
example : decree203Dealer { (default : DealerFacts) with investmentDealer := true } = false := by decide

def article176Dealer (f : DealerFacts) : Bool :=
  f.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity && decree203Dealer f

example : article176Dealer { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } = true := by decide
example : article176Dealer { (default : DealerFacts) with investmentDealer := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } = false := by decide

structure OperationDocuments where
  prospectusStatesOperationAllowed : Bool
  prospectusNamesMarket : Bool
  contractStatesOperationAllowed : Bool
  contractNamesMarket : Bool
  venueNamedInProspectus : Bool
  venueNamedInContract : Bool
  deriving Inhabited

def operationDisclosure (dealer : DealerFacts) (d : OperationDocuments) : Bool :=
  decree203Dealer dealer &&
    (if dealer.filedUnderArticle119ParagraphOne then
      d.prospectusStatesOperationAllowed && d.prospectusNamesMarket
    else d.contractStatesOperationAllowed && d.contractNamesMarket)

example : operationDisclosure { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } { (default : OperationDocuments) with prospectusStatesOperationAllowed := true, prospectusNamesMarket := true } = true := by decide
example : operationDisclosure { (default : DealerFacts) with investmentDealer := true, underwritingContractStatesMarketMaking := true } { (default : OperationDocuments) with contractStatesOperationAllowed := true, contractNamesMarket := true } = true := by decide
example : operationDisclosure { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } { (default : OperationDocuments) with contractStatesOperationAllowed := true, contractNamesMarket := true } = false := by decide
example : operationDisclosure { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } { (default : OperationDocuments) with prospectusStatesOperationAllowed := true } = false := by decide

def operationVenue (dealer : DealerFacts) (d : OperationDocuments) : Bool :=
  decree203Dealer dealer && (d.venueNamedInProspectus || d.venueNamedInContract)

example : operationVenue { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } { (default : OperationDocuments) with venueNamedInProspectus := true } = true := by decide
example : operationVenue { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } { (default : OperationDocuments) with venueNamedInContract := true } = true := by decide
example : operationVenue { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } (default : OperationDocuments) = false := by decide

structure StabilizationNoticeFacts where
  firstStabilizationDuringPeriod : Bool
  dealerName : Bool
  jointWithAnotherDealer : Bool
  otherDealerName : Bool
  securityNameAndTradePrice : Bool
  openingDayAndTime : Bool
  stabilizationPeriod : Bool
  offeringOrSalePriceAndTotalAmount : Bool
  marketName : Bool
  submittedToFsc : Bool
  submittedToExchange : Bool
  withoutDelay : Bool
  deriving Inhabited

def stabilizationNoticeContents (n : StabilizationNoticeFacts) : Bool :=
  n.dealerName && (!n.jointWithAnotherDealer || n.otherDealerName) &&
    n.securityNameAndTradePrice && n.openingDayAndTime && n.stabilizationPeriod &&
    n.offeringOrSalePriceAndTotalAmount && n.marketName

example : stabilizationNoticeContents { (default : StabilizationNoticeFacts) with firstStabilizationDuringPeriod := true, dealerName := true, securityNameAndTradePrice := true, openingDayAndTime := true, stabilizationPeriod := true, offeringOrSalePriceAndTotalAmount := true, marketName := true, submittedToFsc := true, submittedToExchange := true, withoutDelay := true } = true := by decide
example : stabilizationNoticeContents { (default : StabilizationNoticeFacts) with dealerName := true, jointWithAnotherDealer := true, securityNameAndTradePrice := true, openingDayAndTime := true, stabilizationPeriod := true, offeringOrSalePriceAndTotalAmount := true, marketName := true } = false := by decide
example : stabilizationNoticeContents { (default : StabilizationNoticeFacts) with dealerName := true, jointWithAnotherDealer := true, otherDealerName := true, securityNameAndTradePrice := true, openingDayAndTime := true, stabilizationPeriod := true, offeringOrSalePriceAndTotalAmount := true, marketName := true } = true := by decide

def stabilizationNoticeRequired (dealer : DealerFacts) (n : StabilizationNoticeFacts) : Bool :=
  decree203Dealer dealer && n.firstStabilizationDuringPeriod

example : stabilizationNoticeRequired { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } { (default : StabilizationNoticeFacts) with firstStabilizationDuringPeriod := true, dealerName := true, securityNameAndTradePrice := true, openingDayAndTime := true, stabilizationPeriod := true, offeringOrSalePriceAndTotalAmount := true, marketName := true, submittedToFsc := true, submittedToExchange := true, withoutDelay := true } = true := by decide
example : stabilizationNoticeRequired { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } (default : StabilizationNoticeFacts) = false := by decide

def stabilizationNoticeCompliance (dealer : DealerFacts) (n : StabilizationNoticeFacts) : Bool :=
  !stabilizationNoticeRequired dealer n ||
    (stabilizationNoticeContents n && n.submittedToFsc && n.submittedToExchange && n.withoutDelay)

example : stabilizationNoticeCompliance { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } { (default : StabilizationNoticeFacts) with firstStabilizationDuringPeriod := true, dealerName := true, securityNameAndTradePrice := true, openingDayAndTime := true, stabilizationPeriod := true, offeringOrSalePriceAndTotalAmount := true, marketName := true, submittedToFsc := true, submittedToExchange := true, withoutDelay := true } = true := by decide
example : stabilizationNoticeCompliance { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } { (default : StabilizationNoticeFacts) with firstStabilizationDuringPeriod := true } = false := by decide
example : stabilizationNoticeCompliance { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } (default : StabilizationNoticeFacts) = true := by decide

def averagePriceWindowDays : Nat :=
  20

example : averagePriceWindowDays = 20 := by decide

def firstStabilizationPriceAllowed (purchasePrice precedingPrice averagePriceTwentyDays : Int) : Bool :=
  decide (purchasePrice ≤ min precedingPrice averagePriceTwentyDays)

example : firstStabilizationPriceAllowed 90 100 90 = true := by decide
example : firstStabilizationPriceAllowed 91 100 90 = false := by decide
example : firstStabilizationPriceAllowed 91 90 100 = false := by decide

def sameOpeningDayLaterPriceAllowed (purchasePrice dealerOpeningPrice : Int) : Bool :=
  decide (purchasePrice ≤ dealerOpeningPrice)

example : sameOpeningDayLaterPriceAllowed 100 100 = true := by decide
example : sameOpeningDayLaterPriceAllowed 101 100 = false := by decide

def laterDayStabilizationPriceAllowed (purchasePrice lowestApplicableOpeningPrice precedingMarketTradePrice : Int) : Bool :=
  decide (purchasePrice ≤ min lowestApplicableOpeningPrice precedingMarketTradePrice)

example : laterDayStabilizationPriceAllowed 95 95 100 = true := by decide
example : laterDayStabilizationPriceAllowed 96 95 100 = false := by decide
example : laterDayStabilizationPriceAllowed 96 100 95 = false := by decide

structure StabilizationPriceFacts where
  purchaseOfStabilizationSecurity : Bool
  onOpeningDay : Bool
  firstStabilization : Bool
  withinFirstPriceCap : Bool
  withinOwnOpeningPriceCap : Bool
  withinLaterDayPriceCap : Bool
  deriving Inhabited

def openingDayPriceAllowed (f : StabilizationPriceFacts) : Bool :=
  if f.firstStabilization then f.withinFirstPriceCap else f.withinOwnOpeningPriceCap

example : openingDayPriceAllowed { (default : StabilizationPriceFacts) with firstStabilization := true, withinFirstPriceCap := true } = true := by decide
example : openingDayPriceAllowed { (default : StabilizationPriceFacts) with withinOwnOpeningPriceCap := true } = true := by decide
example : openingDayPriceAllowed { (default : StabilizationPriceFacts) with firstStabilization := true, withinOwnOpeningPriceCap := true } = false := by decide

def stabilizationPurchaseAllowed (dealer : DealerFacts) (f : StabilizationPriceFacts) : Bool :=
  !decree203Dealer dealer || !f.purchaseOfStabilizationSecurity ||
    (if f.onOpeningDay then openingDayPriceAllowed f else f.withinLaterDayPriceCap)

example : stabilizationPurchaseAllowed { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } { (default : StabilizationPriceFacts) with purchaseOfStabilizationSecurity := true, onOpeningDay := true, firstStabilization := true, withinFirstPriceCap := true } = true := by decide
example : stabilizationPurchaseAllowed { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } { (default : StabilizationPriceFacts) with purchaseOfStabilizationSecurity := true, withinLaterDayPriceCap := true } = true := by decide
example : stabilizationPurchaseAllowed { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } { (default : StabilizationPriceFacts) with purchaseOfStabilizationSecurity := true, onOpeningDay := true, firstStabilization := true, withinOwnOpeningPriceCap := true } = false := by decide

def nextDay (day : Int) : Int :=
  day + 1

example : nextDay 10 = 11 := by decide

def reportByNextDay (tradeDay submittedDay : Int) : Bool :=
  decide (submittedDay ≤ nextDay tradeDay)

example : reportByNextDay 10 11 = true := by decide
example : reportByNextDay 10 12 = false := by decide

structure OperationReportFacts where
  tradeInOperationSecurityAtVenueDuringOpeningThroughEnd : Bool
  securityName : Bool
  tradeDetails : Bool
  dealerName : Bool
  preparedReport : Bool
  submittedToFsc : Bool
  submittedToExchange : Bool
  byNextDay : Bool
  deriving Inhabited

def operationReportContents (r : OperationReportFacts) : Bool :=
  r.securityName && r.tradeDetails && r.dealerName

example : operationReportContents { (default : OperationReportFacts) with securityName := true, tradeDetails := true, dealerName := true } = true := by decide
example : operationReportContents { (default : OperationReportFacts) with securityName := true, dealerName := true } = false := by decide

def operationReportRequired (dealer : DealerFacts) (r : OperationReportFacts) : Bool :=
  decree203Dealer dealer && r.tradeInOperationSecurityAtVenueDuringOpeningThroughEnd

example : operationReportRequired { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } { (default : OperationReportFacts) with tradeInOperationSecurityAtVenueDuringOpeningThroughEnd := true } = true := by decide
example : operationReportRequired { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } (default : OperationReportFacts) = false := by decide

def operationReportCompliance (dealer : DealerFacts) (r : OperationReportFacts) : Bool :=
  !operationReportRequired dealer r ||
    (operationReportContents r && r.preparedReport && r.submittedToFsc && r.submittedToExchange && r.byNextDay)

example : operationReportCompliance { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } { (default : OperationReportFacts) with tradeInOperationSecurityAtVenueDuringOpeningThroughEnd := true, securityName := true, tradeDetails := true, dealerName := true, preparedReport := true, submittedToFsc := true, submittedToExchange := true, byNextDay := true } = true := by decide
example : operationReportCompliance { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } { (default : OperationReportFacts) with tradeInOperationSecurityAtVenueDuringOpeningThroughEnd := true, securityName := true, tradeDetails := true, dealerName := true, preparedReport := true, submittedToFsc := true, submittedToExchange := true } = false := by decide

def recordRetentionYears : Nat :=
  3

example : recordRetentionYears = 3 := by decide

def noticeRecordStartDay (receiptDay : Int) : Int :=
  receiptDay

example : noticeRecordStartDay 10 = 10 := by decide

def reportRecordStartDay (operationEndDay : Int) : Int :=
  nextDay operationEndDay

example : reportRecordStartDay 10 = 11 := by decide

structure PublicRecordFacts where
  authorityIsFscOrExchange : Bool
  recordIsOperationNoticeOrReport : Bool
  keptForThreeYearsFromApplicableStart : Bool
  disclosedUsingInternetHomepageEtc : Bool
  deriving Inhabited

def publicRecordCompliance (f : PublicRecordFacts) : Bool :=
  !(f.authorityIsFscOrExchange && f.recordIsOperationNoticeOrReport) ||
    (f.keptForThreeYearsFromApplicableStart && f.disclosedUsingInternetHomepageEtc)

example : publicRecordCompliance { (default : PublicRecordFacts) with authorityIsFscOrExchange := true, recordIsOperationNoticeOrReport := true, keptForThreeYearsFromApplicableStart := true, disclosedUsingInternetHomepageEtc := true } = true := by decide
example : publicRecordCompliance { (default : PublicRecordFacts) with authorityIsFscOrExchange := true, recordIsOperationNoticeOrReport := true, keptForThreeYearsFromApplicableStart := true } = false := by decide

def stabilizationStartDay (subscriptionEndDay priceFixationDay : Int) (priceFixedBetweenSpecifiedDays : Bool) : Int :=
  if priceFixedBetweenSpecifiedDays then nextDay priceFixationDay else subscriptionEndDay - 20

example : stabilizationStartDay 100 90 false = 80 := by decide
example : stabilizationStartDay 100 90 true = 91 := by decide

def decree204Period (tradeDay subscriptionEndDay priceFixationDay : Int) (priceFixedBetweenSpecifiedDays : Bool) : Bool :=
  decide (stabilizationStartDay subscriptionEndDay priceFixationDay priceFixedBetweenSpecifiedDays ≤ tradeDay ∧
    tradeDay ≤ subscriptionEndDay)

example : decree204Period 80 100 90 false = true := by decide
example : decree204Period 79 100 90 false = false := by decide
example : decree204Period 91 100 90 true = true := by decide
example : decree204Period 90 100 90 true = false := by decide
example : decree204Period 101 100 90 true = false := by decide

def actStabilizationStartWithinThirtyDays (startDay subscriptionEndDay : Int) : Bool :=
  decide (subscriptionEndDay - 30 ≤ startDay ∧ startDay ≤ subscriptionEndDay)

example : actStabilizationStartWithinThirtyDays 70 100 = true := by decide
example : actStabilizationStartWithinThirtyDays 69 100 = false := by decide

def stabilizationTiming (tradeDay subscriptionEndDay priceFixationDay : Int) (priceFixedBetweenSpecifiedDays : Bool) : Bool :=
  actStabilizationStartWithinThirtyDays
    (stabilizationStartDay subscriptionEndDay priceFixationDay priceFixedBetweenSpecifiedDays) subscriptionEndDay &&
    decree204Period tradeDay subscriptionEndDay priceFixationDay priceFixedBetweenSpecifiedDays

example : stabilizationTiming 80 100 90 false = true := by decide
example : stabilizationTiming 90 100 90 true = false := by decide

structure MarketMakingNoticeFacts where
  dealerName : Bool
  jointWithAnotherDealer : Bool
  otherDealerName : Bool
  securityName : Bool
  openingDayAndTime : Bool
  marketMakingPeriod : Bool
  marketName : Bool
  submittedInAdvanceToFsc : Bool
  submittedInAdvanceToExchange : Bool
  deriving Inhabited

def marketMakingNoticeContents (n : MarketMakingNoticeFacts) : Bool :=
  n.dealerName && (!n.jointWithAnotherDealer || n.otherDealerName) &&
    n.securityName && n.openingDayAndTime && n.marketMakingPeriod && n.marketName

example : marketMakingNoticeContents { (default : MarketMakingNoticeFacts) with dealerName := true, securityName := true, openingDayAndTime := true, marketMakingPeriod := true, marketName := true, submittedInAdvanceToFsc := true, submittedInAdvanceToExchange := true } = true := by decide
example : marketMakingNoticeContents { (default : MarketMakingNoticeFacts) with dealerName := true, jointWithAnotherDealer := true, securityName := true, openingDayAndTime := true, marketMakingPeriod := true, marketName := true } = false := by decide
example : marketMakingNoticeContents { (default : MarketMakingNoticeFacts) with dealerName := true, jointWithAnotherDealer := true, otherDealerName := true, securityName := true, openingDayAndTime := true, marketMakingPeriod := true, marketName := true } = true := by decide

def marketMakingAdvanceNotice (dealer : DealerFacts) (n : MarketMakingNoticeFacts) : Bool :=
  decree203Dealer dealer && marketMakingNoticeContents n &&
    n.submittedInAdvanceToFsc && n.submittedInAdvanceToExchange

example : marketMakingAdvanceNotice { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } { (default : MarketMakingNoticeFacts) with dealerName := true, securityName := true, openingDayAndTime := true, marketMakingPeriod := true, marketName := true, submittedInAdvanceToFsc := true, submittedInAdvanceToExchange := true } = true := by decide
example : marketMakingAdvanceNotice { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true } { (default : MarketMakingNoticeFacts) with dealerName := true, securityName := true, openingDayAndTime := true, marketMakingPeriod := true, marketName := true, submittedInAdvanceToFsc := true } = false := by decide

def marketMakingReferencePrice (offeringOrSalePrice adjustedPrice : Int) (exRights exDividend exInterest : Bool) : Int :=
  if exRights || exDividend || exInterest then adjustedPrice else offeringOrSalePrice

example : marketMakingReferencePrice 100 90 false false false = 100 := by decide
example : marketMakingReferencePrice 100 90 false true false = 90 := by decide

def marketMakingPriceAllowed (buy sell : Bool) (tradePrice offeringOrSalePrice adjustedPrice : Int) (exRights exDividend exInterest : Bool) : Bool :=
  let limit := marketMakingReferencePrice offeringOrSalePrice adjustedPrice exRights exDividend exInterest
  (!buy || decide (tradePrice ≤ limit)) && (!sell || decide (limit ≤ tradePrice))

example : marketMakingPriceAllowed true false 100 100 90 false false false = true := by decide
example : marketMakingPriceAllowed true false 101 100 90 false false false = false := by decide
example : marketMakingPriceAllowed false true 89 100 90 true false false = false := by decide
example : marketMakingPriceAllowed false true 90 100 90 false false true = true := by decide
example : marketMakingPriceAllowed true false 95 100 90 false true false = false := by decide

def marketMakingMinimumMonths : Nat :=
  1

example : marketMakingMinimumMonths = 1 := by decide

def marketMakingMaximumMonths : Nat :=
  6

example : marketMakingMaximumMonths = 6 := by decide

def decree205Period (listingDay oneMonthAfterListing sixMonthsAfterListing contractEndDay tradeDay : Int) (endSpecifiedByUnderwritingContract : Bool) : Bool :=
  endSpecifiedByUnderwritingContract &&
    decide (oneMonthAfterListing ≤ contractEndDay ∧ contractEndDay ≤ sixMonthsAfterListing ∧
      listingDay ≤ tradeDay ∧ tradeDay ≤ contractEndDay)

example : decree205Period 0 31 181 31 0 true = true := by decide
example : decree205Period 0 31 181 181 181 true = true := by decide
example : decree205Period 0 31 181 30 15 true = false := by decide
example : decree205Period 0 31 181 182 15 true = false := by decide
example : decree205Period 0 31 181 31 32 true = false := by decide
example : decree205Period 0 31 181 31 1 false = false := by decide

def marketMakingTiming (listingDay oneMonthAfterListing sixMonthsAfterListing contractEndDay tradeDay : Int) (endSpecifiedByUnderwritingContract : Bool) : Bool :=
  decree205Period listingDay oneMonthAfterListing sixMonthsAfterListing contractEndDay tradeDay
    endSpecifiedByUnderwritingContract

example : marketMakingTiming 0 31 181 181 181 true = true := by decide
example : marketMakingTiming 0 31 181 182 10 true = false := by decide

def holdsOverThirtyPercent (held total : Nat) : Bool :=
  decide (0 < total ∧ 30 * total < 100 * held)

example : holdsOverThirtyPercent 31 100 = true := by decide
example : holdsOverThirtyPercent 30 100 = false := by decide
example : holdsOverThirtyPercent 1 0 = false := by decide

def holdsOverTenPercent (held total : Nat) : Bool :=
  decide (0 < total ∧ 10 * total < 100 * held)

example : holdsOverTenPercent 11 100 = true := by decide
example : holdsOverTenPercent 10 100 = false := by decide
example : holdsOverTenPercent 1 0 = false := by decide

structure CompanyRelationFacts where
  ownsOverThirtyPercent : Bool
  ownsOverTenPercent : Bool
  relationUnderArticle2Item5 : Bool
  deriving Inhabited

def decree206OwnershipRelation (f : CompanyRelationFacts) : Bool :=
  f.ownsOverThirtyPercent || (f.ownsOverTenPercent && f.relationUnderArticle2Item5)

example : decree206OwnershipRelation { (default : CompanyRelationFacts) with ownsOverThirtyPercent := true } = true := by decide
example : decree206OwnershipRelation { (default : CompanyRelationFacts) with ownsOverTenPercent := true, relationUnderArticle2Item5 := true } = true := by decide
example : decree206OwnershipRelation { (default : CompanyRelationFacts) with ownsOverTenPercent := true } = false := by decide

structure CommissionerFacts where
  directorOfIssuerOfOfferedOrSoldSecurity : Bool
  securityBeingSold : Bool
  ownerOfSecurityBeingSold : Bool
  transferredUnderUnderwritingContract : Bool
  transferorUnderUnderwritingContract : Bool
  companyOrDirectorOfCompany : Bool
  issuerToCompany : CompanyRelationFacts
  companyToIssuer : CompanyRelationFacts
  designatedByIssuerOrOwnerOfOfferedOrSoldSecurity : Bool
  designatedForStabilizationCommission : Bool
  notifiedFscInAdvance : Bool
  notifiedExchangeInAdvance : Bool
  deriving Inhabited

def decree206SellingOwner (f : CommissionerFacts) : Bool :=
  f.securityBeingSold &&
    (if f.transferredUnderUnderwritingContract then f.transferorUnderUnderwritingContract else f.ownerOfSecurityBeingSold)

example : decree206SellingOwner { (default : CommissionerFacts) with securityBeingSold := true, ownerOfSecurityBeingSold := true } = true := by decide
example : decree206SellingOwner { (default : CommissionerFacts) with securityBeingSold := true, transferredUnderUnderwritingContract := true, transferorUnderUnderwritingContract := true } = true := by decide
example : decree206SellingOwner { (default : CommissionerFacts) with securityBeingSold := true, transferredUnderUnderwritingContract := true, ownerOfSecurityBeingSold := true } = false := by decide

def decree206RelatedCompany (f : CommissionerFacts) : Bool :=
  f.companyOrDirectorOfCompany &&
    (decree206OwnershipRelation f.issuerToCompany || decree206OwnershipRelation f.companyToIssuer)

example : decree206RelatedCompany { (default : CommissionerFacts) with companyOrDirectorOfCompany := true, issuerToCompany := { (default : CompanyRelationFacts) with ownsOverThirtyPercent := true } } = true := by decide
example : decree206RelatedCompany { (default : CommissionerFacts) with companyOrDirectorOfCompany := true, companyToIssuer := { (default : CompanyRelationFacts) with ownsOverTenPercent := true, relationUnderArticle2Item5 := true } } = true := by decide
example : decree206RelatedCompany { (default : CommissionerFacts) with companyOrDirectorOfCompany := true, issuerToCompany := { (default : CompanyRelationFacts) with ownsOverTenPercent := true }, companyToIssuer := { (default : CompanyRelationFacts) with relationUnderArticle2Item5 := true } } = false := by decide

def decree206DesignatedCommissioner (f : CommissionerFacts) : Bool :=
  f.designatedByIssuerOrOwnerOfOfferedOrSoldSecurity && f.designatedForStabilizationCommission &&
    f.notifiedFscInAdvance && f.notifiedExchangeInAdvance

example : decree206DesignatedCommissioner { (default : CommissionerFacts) with designatedByIssuerOrOwnerOfOfferedOrSoldSecurity := true, designatedForStabilizationCommission := true, notifiedFscInAdvance := true, notifiedExchangeInAdvance := true } = true := by decide
example : decree206DesignatedCommissioner { (default : CommissionerFacts) with designatedByIssuerOrOwnerOfOfferedOrSoldSecurity := true, designatedForStabilizationCommission := true, notifiedFscInAdvance := true } = false := by decide

def decree206Commissioner (f : CommissionerFacts) : Bool :=
  f.directorOfIssuerOfOfferedOrSoldSecurity || decree206SellingOwner f ||
    decree206RelatedCompany f || decree206DesignatedCommissioner f

example : decree206Commissioner { (default : CommissionerFacts) with directorOfIssuerOfOfferedOrSoldSecurity := true } = true := by decide
example : decree206Commissioner { (default : CommissionerFacts) with securityBeingSold := true, ownerOfSecurityBeingSold := true } = true := by decide
example : decree206Commissioner (default : CommissionerFacts) = false := by decide

structure StabilizationTradeFacts where
  dealer : DealerFacts
  documents : OperationDocuments
  prices : StabilizationPriceFacts
  withinStabilizationTiming : Bool
  tradeToStabilizeSecurityPrice : Bool
  purposeFacilitateOfferingOrSale : Bool
  deriving Inhabited

def stabilizationTradeMethod (f : StabilizationTradeFacts) : Bool :=
  operationDisclosure f.dealer f.documents && operationVenue f.dealer f.documents &&
    stabilizationPurchaseAllowed f.dealer f.prices

example : stabilizationTradeMethod { (default : StabilizationTradeFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, documents := { (default : OperationDocuments) with prospectusStatesOperationAllowed := true, prospectusNamesMarket := true, venueNamedInProspectus := true }, prices := { (default : StabilizationPriceFacts) with purchaseOfStabilizationSecurity := true, onOpeningDay := true, firstStabilization := true, withinFirstPriceCap := true }, withinStabilizationTiming := true, tradeToStabilizeSecurityPrice := true, purposeFacilitateOfferingOrSale := true } = true := by decide
example : stabilizationTradeMethod { (default : StabilizationTradeFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, documents := { (default : OperationDocuments) with prospectusStatesOperationAllowed := true, prospectusNamesMarket := true, venueNamedInProspectus := true }, prices := { (default : StabilizationPriceFacts) with purchaseOfStabilizationSecurity := true, onOpeningDay := true, firstStabilization := true } } = false := by decide

def stabilizationException (f : StabilizationTradeFacts) : Bool :=
  article176Dealer f.dealer && stabilizationTradeMethod f && f.withinStabilizationTiming &&
    f.tradeToStabilizeSecurityPrice && f.purposeFacilitateOfferingOrSale

example : stabilizationException { (default : StabilizationTradeFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, documents := { (default : OperationDocuments) with prospectusStatesOperationAllowed := true, prospectusNamesMarket := true, venueNamedInProspectus := true }, prices := { (default : StabilizationPriceFacts) with purchaseOfStabilizationSecurity := true, onOpeningDay := true, firstStabilization := true, withinFirstPriceCap := true }, withinStabilizationTiming := true, tradeToStabilizeSecurityPrice := true, purposeFacilitateOfferingOrSale := true } = true := by decide
example : stabilizationException { (default : StabilizationTradeFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, documents := { (default : OperationDocuments) with prospectusStatesOperationAllowed := true, prospectusNamesMarket := true, venueNamedInProspectus := true }, prices := { (default : StabilizationPriceFacts) with purchaseOfStabilizationSecurity := true, onOpeningDay := true, firstStabilization := true, withinFirstPriceCap := true }, tradeToStabilizeSecurityPrice := true, purposeFacilitateOfferingOrSale := true } = false := by decide

structure MarketMakingTradeFacts where
  dealer : DealerFacts
  documents : OperationDocuments
  notice : MarketMakingNoticeFacts
  withinMarketMakingTiming : Bool
  tradeToCreateSupplyAndDemandOfOfferedOrSoldSecurity : Bool
  withinMarketMakingPriceRule : Bool
  deriving Inhabited

def marketMakingTradeMethod (f : MarketMakingTradeFacts) : Bool :=
  marketMakingAdvanceNotice f.dealer f.notice && operationDisclosure f.dealer f.documents &&
    operationVenue f.dealer f.documents && f.withinMarketMakingPriceRule

example : marketMakingTradeMethod { (default : MarketMakingTradeFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, documents := { (default : OperationDocuments) with prospectusStatesOperationAllowed := true, prospectusNamesMarket := true, venueNamedInProspectus := true }, notice := { (default : MarketMakingNoticeFacts) with dealerName := true, securityName := true, openingDayAndTime := true, marketMakingPeriod := true, marketName := true, submittedInAdvanceToFsc := true, submittedInAdvanceToExchange := true }, withinMarketMakingTiming := true, tradeToCreateSupplyAndDemandOfOfferedOrSoldSecurity := true, withinMarketMakingPriceRule := true } = true := by decide
example : marketMakingTradeMethod { (default : MarketMakingTradeFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, documents := { (default : OperationDocuments) with prospectusStatesOperationAllowed := true, prospectusNamesMarket := true, venueNamedInProspectus := true }, notice := { (default : MarketMakingNoticeFacts) with dealerName := true, securityName := true, openingDayAndTime := true, marketMakingPeriod := true, marketName := true, submittedInAdvanceToFsc := true, submittedInAdvanceToExchange := true } } = false := by decide

def marketMakingException (f : MarketMakingTradeFacts) : Bool :=
  article176Dealer f.dealer && marketMakingTradeMethod f && f.withinMarketMakingTiming &&
    f.tradeToCreateSupplyAndDemandOfOfferedOrSoldSecurity

example : marketMakingException { (default : MarketMakingTradeFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, documents := { (default : OperationDocuments) with prospectusStatesOperationAllowed := true, prospectusNamesMarket := true, venueNamedInProspectus := true }, notice := { (default : MarketMakingNoticeFacts) with dealerName := true, securityName := true, openingDayAndTime := true, marketMakingPeriod := true, marketName := true, submittedInAdvanceToFsc := true, submittedInAdvanceToExchange := true }, withinMarketMakingTiming := true, tradeToCreateSupplyAndDemandOfOfferedOrSoldSecurity := true, withinMarketMakingPriceRule := true } = true := by decide
example : marketMakingException { (default : MarketMakingTradeFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, documents := { (default : OperationDocuments) with prospectusStatesOperationAllowed := true, prospectusNamesMarket := true, venueNamedInProspectus := true }, notice := { (default : MarketMakingNoticeFacts) with dealerName := true, securityName := true, openingDayAndTime := true, marketMakingPeriod := true, marketName := true, submittedInAdvanceToFsc := true, submittedInAdvanceToExchange := true }, withinMarketMakingPriceRule := true, tradeToCreateSupplyAndDemandOfOfferedOrSoldSecurity := true } = false := by decide

structure CommissionFacts where
  dealer : DealerFacts
  commissioner : CommissionerFacts
  commissionerUnderwriterOfOfferedOrSoldSecurity : Bool
  commissionStabilizationToDealer : Bool
  dealerAcceptsStabilizationCommission : Bool
  commissionMarketMakingToDealer : Bool
  dealerAcceptsMarketMakingCommission : Bool
  deriving Inhabited

def stabilizationCommissionException (f : CommissionFacts) : Bool :=
  decree206Commissioner f.commissioner && article176Dealer f.dealer && f.commissionStabilizationToDealer

example : stabilizationCommissionException { (default : CommissionFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, commissioner := { (default : CommissionerFacts) with directorOfIssuerOfOfferedOrSoldSecurity := true }, commissionStabilizationToDealer := true } = true := by decide
example : stabilizationCommissionException { (default : CommissionFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, commissionStabilizationToDealer := true } = false := by decide

def stabilizationAcceptanceException (f : CommissionFacts) : Bool :=
  decree206Commissioner f.commissioner && article176Dealer f.dealer && f.dealerAcceptsStabilizationCommission

example : stabilizationAcceptanceException { (default : CommissionFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, commissioner := { (default : CommissionerFacts) with directorOfIssuerOfOfferedOrSoldSecurity := true }, dealerAcceptsStabilizationCommission := true } = true := by decide
example : stabilizationAcceptanceException { (default : CommissionFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, dealerAcceptsStabilizationCommission := true } = false := by decide

def marketMakingCommissionException (f : CommissionFacts) : Bool :=
  f.commissionerUnderwriterOfOfferedOrSoldSecurity && article176Dealer f.dealer && f.commissionMarketMakingToDealer

example : marketMakingCommissionException { (default : CommissionFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, commissionerUnderwriterOfOfferedOrSoldSecurity := true, commissionMarketMakingToDealer := true } = true := by decide
example : marketMakingCommissionException { (default : CommissionFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, commissionMarketMakingToDealer := true } = false := by decide

def marketMakingAcceptanceException (f : CommissionFacts) : Bool :=
  f.commissionerUnderwriterOfOfferedOrSoldSecurity && article176Dealer f.dealer && f.dealerAcceptsMarketMakingCommission

example : marketMakingAcceptanceException { (default : CommissionFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, commissionerUnderwriterOfOfferedOrSoldSecurity := true, dealerAcceptsMarketMakingCommission := true } = true := by decide
example : marketMakingAcceptanceException { (default : CommissionFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, dealerAcceptsMarketMakingCommission := true } = false := by decide

structure ParagraphThreeFacts where
  listedSecurityOrExchangeDerivative : Bool
  purposeFixPrice : Bool
  purposeStabilizePrice : Bool
  seriesOfTrades : Bool
  entrustSeriesOfTrades : Bool
  acceptEntrustmentOfSeries : Bool
  stabilization : StabilizationTradeFacts
  marketMaking : MarketMakingTradeFacts
  commission : CommissionFacts
  deriving Inhabited

def paragraphThreeException (f : ParagraphThreeFacts) : Bool :=
  stabilizationException f.stabilization || marketMakingException f.marketMaking ||
    stabilizationCommissionException f.commission || stabilizationAcceptanceException f.commission ||
    marketMakingCommissionException f.commission || marketMakingAcceptanceException f.commission

example : paragraphThreeException { (default : ParagraphThreeFacts) with stabilization := { (default : StabilizationTradeFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, documents := { (default : OperationDocuments) with prospectusStatesOperationAllowed := true, prospectusNamesMarket := true, venueNamedInProspectus := true }, prices := { (default : StabilizationPriceFacts) with purchaseOfStabilizationSecurity := true, onOpeningDay := true, firstStabilization := true, withinFirstPriceCap := true }, withinStabilizationTiming := true, tradeToStabilizeSecurityPrice := true, purposeFacilitateOfferingOrSale := true } } = true := by decide
example : paragraphThreeException { (default : ParagraphThreeFacts) with marketMaking := { (default : MarketMakingTradeFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, documents := { (default : OperationDocuments) with prospectusStatesOperationAllowed := true, prospectusNamesMarket := true, venueNamedInProspectus := true }, notice := { (default : MarketMakingNoticeFacts) with dealerName := true, securityName := true, openingDayAndTime := true, marketMakingPeriod := true, marketName := true, submittedInAdvanceToFsc := true, submittedInAdvanceToExchange := true }, withinMarketMakingTiming := true, tradeToCreateSupplyAndDemandOfOfferedOrSoldSecurity := true, withinMarketMakingPriceRule := true } } = true := by decide
example : paragraphThreeException (default : ParagraphThreeFacts) = false := by decide

def paragraphThreeRequirements (f : ParagraphThreeFacts) : Bool :=
  f.listedSecurityOrExchangeDerivative && (f.purposeFixPrice || f.purposeStabilizePrice) &&
    (f.seriesOfTrades || f.entrustSeriesOfTrades || f.acceptEntrustmentOfSeries) && !paragraphThreeException f

example : paragraphThreeRequirements { (default : ParagraphThreeFacts) with listedSecurityOrExchangeDerivative := true, purposeFixPrice := true, seriesOfTrades := true } = true := by decide
example : paragraphThreeRequirements { (default : ParagraphThreeFacts) with listedSecurityOrExchangeDerivative := true, purposeStabilizePrice := true, seriesOfTrades := true, stabilization := { (default : StabilizationTradeFacts) with dealer := { (default : DealerFacts) with investmentDealer := true, underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := true, filedUnderArticle119ParagraphOne := true, filingStatesStabilization := true }, documents := { (default : OperationDocuments) with prospectusStatesOperationAllowed := true, prospectusNamesMarket := true, venueNamedInProspectus := true }, prices := { (default : StabilizationPriceFacts) with purchaseOfStabilizationSecurity := true, onOpeningDay := true, firstStabilization := true, withinFirstPriceCap := true }, withinStabilizationTiming := true, tradeToStabilizeSecurityPrice := true, purposeFacilitateOfferingOrSale := true } } = false := by decide
example : paragraphThreeRequirements { (default : ParagraphThreeFacts) with listedSecurityOrExchangeDerivative := true, seriesOfTrades := true } = false := by decide

structure CrossMarketScopeFacts where
  securityListedOnExchange : Bool
  derivativeListedOnExchange : Bool
  underlyingOfSecurityListedOnExchange : Bool
  underlyingOfDerivativeListedOnExchange : Bool
  exchangeDeterminedDerivativeItemUnderArticle377ParagraphOneItemSix : Bool
  deriving Inhabited

def decree206TwoComparableCase (f : CrossMarketScopeFacts) : Bool :=
  f.exchangeDeterminedDerivativeItemUnderArticle377ParagraphOneItemSix

example : decree206TwoComparableCase { (default : CrossMarketScopeFacts) with exchangeDeterminedDerivativeItemUnderArticle377ParagraphOneItemSix := true } = true := by decide
example : decree206TwoComparableCase (default : CrossMarketScopeFacts) = false := by decide

def paragraphFourScope (f : CrossMarketScopeFacts) : Bool :=
  f.securityListedOnExchange || f.derivativeListedOnExchange || f.underlyingOfSecurityListedOnExchange ||
    f.underlyingOfDerivativeListedOnExchange || decree206TwoComparableCase f

example : paragraphFourScope { (default : CrossMarketScopeFacts) with underlyingOfDerivativeListedOnExchange := true } = true := by decide
example : paragraphFourScope { (default : CrossMarketScopeFacts) with exchangeDeterminedDerivativeItemUnderArticle377ParagraphOneItemSix := true } = true := by decide
example : paragraphFourScope (default : CrossMarketScopeFacts) = false := by decide

structure LinkedSecurityFacts where
  purposeUnjustBenefitForSelf : Bool
  purposeUnjustBenefitForThirdParty : Bool
  baseConvertibleOrWarrantBondTrade : Bool
  baseExchangeableBondTrade : Bool
  baseEquityTrade : Bool
  baseDerivativeLinkedSecurityTrade : Bool
  baseDepositaryReceiptTrade : Bool
  linkedToBaseConvertibleOrWarrantBond : Bool
  exchangeTargetOfBaseExchangeableBond : Bool
  linkedToBaseEquity : Bool
  underlyingOfBaseDerivativeLinkedSecurity : Bool
  basisOfBaseDepositaryReceipt : Bool
  targetConvertibleOrWarrantBond : Bool
  targetExchangeableBond : Bool
  targetEquity : Bool
  targetDerivativeLinkedSecurity : Bool
  targetDepositaryReceipt : Bool
  targetExchangeableForBaseConvertibleOrWarrantBond : Bool
  targetDerivativeLinkedUnderlyingIsBaseConvertibleOrWarrantBond : Bool
  targetDepositaryRelatedToBaseConvertibleOrWarrantBond : Bool
  targetExchangeableForBaseEquity : Bool
  targetDerivativeLinkedUnderlyingIsBaseEquity : Bool
  targetDepositaryRelatedToBaseEquity : Bool
  targetOtherEquityThanBase : Bool
  targetExchangeableForConvertibleOrWarrantBondOrEquityOrDepositary : Bool
  targetExchangeableForConvertibleOrWarrantBondOrEquityOrDerivativeLinked : Bool
  deriving Inhabited

def linkedFromConvertibleOrWarrantBond (f : LinkedSecurityFacts) : Bool :=
  (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) &&
    f.baseConvertibleOrWarrantBondTrade && f.linkedToBaseConvertibleOrWarrantBond &&
    ((f.targetExchangeableBond && f.targetExchangeableForBaseConvertibleOrWarrantBond) || f.targetEquity ||
      (f.targetDerivativeLinkedSecurity && f.targetDerivativeLinkedUnderlyingIsBaseConvertibleOrWarrantBond) ||
      (f.targetDepositaryReceipt && f.targetDepositaryRelatedToBaseConvertibleOrWarrantBond))

example : linkedFromConvertibleOrWarrantBond { (default : LinkedSecurityFacts) with purposeUnjustBenefitForSelf := true, baseConvertibleOrWarrantBondTrade := true, linkedToBaseConvertibleOrWarrantBond := true, targetEquity := true } = true := by decide
example : linkedFromConvertibleOrWarrantBond { (default : LinkedSecurityFacts) with purposeUnjustBenefitForThirdParty := true, baseConvertibleOrWarrantBondTrade := true, linkedToBaseConvertibleOrWarrantBond := true, targetExchangeableBond := true, targetExchangeableForBaseConvertibleOrWarrantBond := true } = true := by decide
example : linkedFromConvertibleOrWarrantBond { (default : LinkedSecurityFacts) with purposeUnjustBenefitForSelf := true, baseConvertibleOrWarrantBondTrade := true, linkedToBaseConvertibleOrWarrantBond := true, targetDerivativeLinkedSecurity := true } = false := by decide

def linkedFromExchangeableBond (f : LinkedSecurityFacts) : Bool :=
  (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) && f.baseExchangeableBondTrade &&
    f.exchangeTargetOfBaseExchangeableBond &&
    (f.targetConvertibleOrWarrantBond || f.targetEquity || f.targetDerivativeLinkedSecurity || f.targetDepositaryReceipt)

example : linkedFromExchangeableBond { (default : LinkedSecurityFacts) with purposeUnjustBenefitForSelf := true, baseExchangeableBondTrade := true, exchangeTargetOfBaseExchangeableBond := true, targetEquity := true } = true := by decide
example : linkedFromExchangeableBond { (default : LinkedSecurityFacts) with purposeUnjustBenefitForSelf := true, baseExchangeableBondTrade := true, targetEquity := true } = false := by decide

def linkedFromEquity (f : LinkedSecurityFacts) : Bool :=
  (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) && f.baseEquityTrade && f.linkedToBaseEquity &&
    (f.targetConvertibleOrWarrantBond || (f.targetExchangeableBond && f.targetExchangeableForBaseEquity) ||
      (f.targetDerivativeLinkedSecurity && f.targetDerivativeLinkedUnderlyingIsBaseEquity) ||
      (f.targetDepositaryReceipt && f.targetDepositaryRelatedToBaseEquity) || (f.targetEquity && f.targetOtherEquityThanBase))

example : linkedFromEquity { (default : LinkedSecurityFacts) with purposeUnjustBenefitForSelf := true, baseEquityTrade := true, linkedToBaseEquity := true, targetEquity := true, targetOtherEquityThanBase := true } = true := by decide
example : linkedFromEquity { (default : LinkedSecurityFacts) with purposeUnjustBenefitForThirdParty := true, baseEquityTrade := true, linkedToBaseEquity := true, targetDepositaryReceipt := true, targetDepositaryRelatedToBaseEquity := true } = true := by decide
example : linkedFromEquity { (default : LinkedSecurityFacts) with purposeUnjustBenefitForSelf := true, baseEquityTrade := true, linkedToBaseEquity := true, targetEquity := true } = false := by decide

def linkedFromDerivativeLinkedSecurity (f : LinkedSecurityFacts) : Bool :=
  (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) && f.baseDerivativeLinkedSecurityTrade &&
    f.underlyingOfBaseDerivativeLinkedSecurity &&
    (f.targetConvertibleOrWarrantBond ||
      (f.targetExchangeableBond && f.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDepositary) ||
      f.targetEquity || f.targetDepositaryReceipt)

example : linkedFromDerivativeLinkedSecurity { (default : LinkedSecurityFacts) with purposeUnjustBenefitForSelf := true, baseDerivativeLinkedSecurityTrade := true, underlyingOfBaseDerivativeLinkedSecurity := true, targetExchangeableBond := true, targetExchangeableForConvertibleOrWarrantBondOrEquityOrDepositary := true } = true := by decide
example : linkedFromDerivativeLinkedSecurity { (default : LinkedSecurityFacts) with purposeUnjustBenefitForSelf := true, baseDerivativeLinkedSecurityTrade := true, underlyingOfBaseDerivativeLinkedSecurity := true, targetExchangeableBond := true, targetExchangeableForConvertibleOrWarrantBondOrEquityOrDerivativeLinked := true } = false := by decide

def linkedFromDepositaryReceipt (f : LinkedSecurityFacts) : Bool :=
  (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) && f.baseDepositaryReceiptTrade &&
    f.basisOfBaseDepositaryReceipt &&
    (f.targetConvertibleOrWarrantBond ||
      (f.targetExchangeableBond && f.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDerivativeLinked) ||
      f.targetEquity || f.targetDerivativeLinkedSecurity)

example : linkedFromDepositaryReceipt { (default : LinkedSecurityFacts) with purposeUnjustBenefitForSelf := true, baseDepositaryReceiptTrade := true, basisOfBaseDepositaryReceipt := true, targetExchangeableBond := true, targetExchangeableForConvertibleOrWarrantBondOrEquityOrDerivativeLinked := true } = true := by decide
example : linkedFromDepositaryReceipt { (default : LinkedSecurityFacts) with purposeUnjustBenefitForSelf := true, baseDepositaryReceiptTrade := true, basisOfBaseDepositaryReceipt := true, targetExchangeableBond := true, targetExchangeableForConvertibleOrWarrantBondOrEquityOrDepositary := true } = false := by decide

def decree207LinkedSecurity (f : LinkedSecurityFacts) : Bool :=
  linkedFromConvertibleOrWarrantBond f || linkedFromExchangeableBond f || linkedFromEquity f ||
    linkedFromDerivativeLinkedSecurity f || linkedFromDepositaryReceipt f

example : decree207LinkedSecurity { (default : LinkedSecurityFacts) with purposeUnjustBenefitForSelf := true, baseConvertibleOrWarrantBondTrade := true, linkedToBaseConvertibleOrWarrantBond := true, targetEquity := true } = true := by decide
example : decree207LinkedSecurity { (default : LinkedSecurityFacts) with purposeUnjustBenefitForThirdParty := true, baseDepositaryReceiptTrade := true, basisOfBaseDepositaryReceipt := true, targetDerivativeLinkedSecurity := true } = true := by decide
example : decree207LinkedSecurity (default : LinkedSecurityFacts) = false := by decide

structure CrossMarketActFacts where
  purposeUnjustBenefitForSelf : Bool
  purposeUnjustBenefitForThirdParty : Bool
  derivativeTradeOrOtherTransaction : Bool
  derivativeUnderlyingTradeOrOtherTransaction : Bool
  securityTradeOrOtherTransaction : Bool
  securityUnderlyingTradeOrOtherTransaction : Bool
  changedOrFixedPriceOfDerivativeUnderlying : Bool
  changedOrFixedPriceOfDerivative : Bool
  changedOrFixedPriceOfLinkedSecurity : Bool
  changedOrFixedPriceOfLinkedSecurityUnderlying : Bool
  changedOrFixedPriceOfSecurity : Bool
  changedOrFixedPriceOfOtherDerivative : Bool
  otherDerivativeHasSameUnderlying : Bool
  otherDerivativeHasSimilarUnderlying : Bool
  linked : LinkedSecurityFacts
  deriving Inhabited

def derivativeToUnderlyingAct (f : CrossMarketActFacts) : Bool :=
  (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) &&
    f.derivativeTradeOrOtherTransaction && f.changedOrFixedPriceOfDerivativeUnderlying

example : derivativeToUnderlyingAct { (default : CrossMarketActFacts) with purposeUnjustBenefitForSelf := true, derivativeTradeOrOtherTransaction := true, changedOrFixedPriceOfDerivativeUnderlying := true } = true := by decide
example : derivativeToUnderlyingAct { (default : CrossMarketActFacts) with purposeUnjustBenefitForSelf := true, derivativeTradeOrOtherTransaction := true, changedOrFixedPriceOfDerivative := true } = false := by decide

def underlyingToDerivativeAct (f : CrossMarketActFacts) : Bool :=
  (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) &&
    f.derivativeUnderlyingTradeOrOtherTransaction && f.changedOrFixedPriceOfDerivative

example : underlyingToDerivativeAct { (default : CrossMarketActFacts) with purposeUnjustBenefitForThirdParty := true, derivativeUnderlyingTradeOrOtherTransaction := true, changedOrFixedPriceOfDerivative := true } = true := by decide
example : underlyingToDerivativeAct { (default : CrossMarketActFacts) with derivativeUnderlyingTradeOrOtherTransaction := true, changedOrFixedPriceOfDerivative := true } = false := by decide

def linkedSecurityAct (f : CrossMarketActFacts) : Bool :=
  (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) && f.securityTradeOrOtherTransaction &&
    decree207LinkedSecurity { f.linked with purposeUnjustBenefitForSelf := f.purposeUnjustBenefitForSelf, purposeUnjustBenefitForThirdParty := f.purposeUnjustBenefitForThirdParty } &&
    (f.changedOrFixedPriceOfLinkedSecurity || f.changedOrFixedPriceOfLinkedSecurityUnderlying)

example : linkedSecurityAct { (default : CrossMarketActFacts) with purposeUnjustBenefitForSelf := true, securityTradeOrOtherTransaction := true, linked := { (default : LinkedSecurityFacts) with purposeUnjustBenefitForSelf := true, baseConvertibleOrWarrantBondTrade := true, linkedToBaseConvertibleOrWarrantBond := true, targetEquity := true }, changedOrFixedPriceOfLinkedSecurityUnderlying := true } = true := by decide
example : linkedSecurityAct { (default : CrossMarketActFacts) with purposeUnjustBenefitForSelf := true, securityTradeOrOtherTransaction := true, changedOrFixedPriceOfLinkedSecurity := true } = false := by decide
example : linkedSecurityAct { (default : CrossMarketActFacts) with securityTradeOrOtherTransaction := true, linked := { (default : LinkedSecurityFacts) with purposeUnjustBenefitForSelf := true, baseConvertibleOrWarrantBondTrade := true, linkedToBaseConvertibleOrWarrantBond := true, targetEquity := true }, changedOrFixedPriceOfLinkedSecurity := true } = false := by decide

def underlyingToSecurityAct (f : CrossMarketActFacts) : Bool :=
  (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) &&
    f.securityUnderlyingTradeOrOtherTransaction && f.changedOrFixedPriceOfSecurity

example : underlyingToSecurityAct { (default : CrossMarketActFacts) with purposeUnjustBenefitForSelf := true, securityUnderlyingTradeOrOtherTransaction := true, changedOrFixedPriceOfSecurity := true } = true := by decide
example : underlyingToSecurityAct { (default : CrossMarketActFacts) with purposeUnjustBenefitForSelf := true, securityTradeOrOtherTransaction := true, changedOrFixedPriceOfSecurity := true } = false := by decide

def relatedDerivativeAct (f : CrossMarketActFacts) : Bool :=
  (f.purposeUnjustBenefitForSelf || f.purposeUnjustBenefitForThirdParty) && f.derivativeTradeOrOtherTransaction &&
    (f.otherDerivativeHasSameUnderlying || f.otherDerivativeHasSimilarUnderlying) && f.changedOrFixedPriceOfOtherDerivative

example : relatedDerivativeAct { (default : CrossMarketActFacts) with purposeUnjustBenefitForSelf := true, derivativeTradeOrOtherTransaction := true, otherDerivativeHasSameUnderlying := true, changedOrFixedPriceOfOtherDerivative := true } = true := by decide
example : relatedDerivativeAct { (default : CrossMarketActFacts) with purposeUnjustBenefitForThirdParty := true, derivativeTradeOrOtherTransaction := true, otherDerivativeHasSimilarUnderlying := true, changedOrFixedPriceOfOtherDerivative := true } = true := by decide
example : relatedDerivativeAct { (default : CrossMarketActFacts) with purposeUnjustBenefitForSelf := true, derivativeTradeOrOtherTransaction := true, changedOrFixedPriceOfOtherDerivative := true } = false := by decide

structure ParagraphFourFacts where
  scope : CrossMarketScopeFacts
  relatedToTradeOrOtherTransactionOfSecurityOrDerivative : Bool
  conduct : CrossMarketActFacts
  deriving Inhabited

def paragraphFourRequirements (f : ParagraphFourFacts) : Bool :=
  paragraphFourScope f.scope && f.relatedToTradeOrOtherTransactionOfSecurityOrDerivative &&
    (derivativeToUnderlyingAct f.conduct || underlyingToDerivativeAct f.conduct || linkedSecurityAct f.conduct ||
      underlyingToSecurityAct f.conduct || relatedDerivativeAct f.conduct)

example : paragraphFourRequirements { (default : ParagraphFourFacts) with scope := { (default : CrossMarketScopeFacts) with derivativeListedOnExchange := true }, relatedToTradeOrOtherTransactionOfSecurityOrDerivative := true, conduct := { (default : CrossMarketActFacts) with purposeUnjustBenefitForSelf := true, derivativeTradeOrOtherTransaction := true, changedOrFixedPriceOfDerivativeUnderlying := true } } = true := by decide
example : paragraphFourRequirements { (default : ParagraphFourFacts) with relatedToTradeOrOtherTransactionOfSecurityOrDerivative := true, conduct := { (default : CrossMarketActFacts) with purposeUnjustBenefitForSelf := true, derivativeTradeOrOtherTransaction := true, changedOrFixedPriceOfDerivativeUnderlying := true } } = false := by decide

end KR.Act_010513.Art_176
