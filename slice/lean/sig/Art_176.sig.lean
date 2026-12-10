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

-- nodes: KR:act:010513:20261209#176-1-1
def concertedSale (f : ConcertedTradeFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#176-1-2
def concertedPurchase (f : ConcertedTradeFacts) : Bool :=
  BODY

structure WashTradeFacts where
  tradeOfRelevantInstrument : Bool
  fictitiousTrade : Bool
  intendedTransferOfRights : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#176-1-3
def washTrade (f : WashTradeFacts) : Bool :=
  BODY

structure ParagraphOneConduct where
  concert : ConcertedTradeFacts
  wash : WashTradeFacts
  ownAct : Bool
  entrustedAct : Bool
  acceptedEntrustment : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#176-1-4
def entrustedManipulativeTrade (f : ParagraphOneConduct) : Bool :=
  BODY

structure ParagraphOneFacts where
  listedSecurityOrExchangeDerivative : Bool
  concerningTrade : Bool
  purposeMisleadActiveTrading : Bool
  purposeCauseOtherWrongJudgment : Bool
  conduct : ParagraphOneConduct
  deriving Inhabited

-- nodes: KR:act:010513:20261209#176-1 KR:act:010513:20261209#176-1-1 KR:act:010513:20261209#176-1-2 KR:act:010513:20261209#176-1-3 KR:act:010513:20261209#176-1-4
def paragraphOneRequirements (f : ParagraphOneFacts) : Bool :=
  BODY

structure PriceOriginFacts where
  listedSecurity : Bool
  listedUnderFscNotice : Bool
  firstPriceFormedInSecuritiesMarket : Bool
  priceFormedInSecuritiesMarket : Bool
  priceFormedInDerivativesMarket : Bool
  priceFormedByMtfIntermediatingListedShares : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#202-0
def decree202Price (f : PriceOriginFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#176-2-1 KR:decree:010817:20261209#202-0
def article176MarketPrice (f : PriceOriginFacts) : Bool :=
  BODY

structure InducementTradeFacts where
  tradeOfRelevantInstrument : Bool
  entrustedSuchTrade : Bool
  acceptedSuchTrade : Bool
  misleadsAsActiveTrading : Bool
  changesPrice : Bool
  priceOrigin : PriceOriginFacts
  deriving Inhabited

-- nodes: KR:act:010513:20261209#176-2-1
def inducementTrade (f : InducementTradeFacts) : Bool :=
  BODY

structure ManipulationRumorFacts where
  spreadsStatement : Bool
  statementAboutRelevantInstrumentPriceChanges : Bool
  attributesChangeToOwnOrOtherMarketManipulation : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#176-2-2
def manipulationRumor (f : ManipulationRumorFacts) : Bool :=
  BODY

structure MisrepresentationFacts where
  inTradingRelevantInstrument : Bool
  materialFact : Bool
  falseRepresentation : Bool
  misleadingRepresentation : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#176-2-3
def materialMisrepresentation (f : MisrepresentationFacts) : Bool :=
  BODY

structure ParagraphTwoFacts where
  listedSecurityOrExchangeDerivative : Bool
  purposeInduceTrading : Bool
  trade : InducementTradeFacts
  rumor : ManipulationRumorFacts
  representation : MisrepresentationFacts
  deriving Inhabited

-- nodes: KR:act:010513:20261209#176-2 KR:act:010513:20261209#176-2-1 KR:act:010513:20261209#176-2-2 KR:act:010513:20261209#176-2-3
def paragraphTwoRequirements (f : ParagraphTwoFacts) : Bool :=
  BODY

structure DealerFacts where
  investmentDealer : Bool
  underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity : Bool
  filedUnderArticle119ParagraphOne : Bool
  filingStatesStabilization : Bool
  filingStatesMarketMaking : Bool
  underwritingContractStatesStabilization : Bool
  underwritingContractStatesMarketMaking : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#203-0-1
def decree203FilingDealer (f : DealerFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#203-0-2
def decree203ContractDealer (f : DealerFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#203-0 KR:decree:010817:20261209#203-0-1 KR:decree:010817:20261209#203-0-2
def decree203Dealer (f : DealerFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#176-3-1 KR:decree:010817:20261209#203-0
def article176Dealer (f : DealerFacts) : Bool :=
  BODY

structure OperationDocuments where
  prospectusStatesOperationAllowed : Bool
  prospectusNamesMarket : Bool
  contractStatesOperationAllowed : Bool
  contractNamesMarket : Bool
  venueNamedInProspectus : Bool
  venueNamedInContract : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#204-1 KR:decree:010817:20261209#204-1-1 KR:decree:010817:20261209#204-1-2 KR:decree:010817:20261209#205-3
def operationDisclosure (dealer : DealerFacts) (d : OperationDocuments) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#204-2 KR:decree:010817:20261209#205-3
def operationVenue (dealer : DealerFacts) (d : OperationDocuments) : Bool :=
  BODY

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

-- nodes: KR:decree:010817:20261209#204-3 KR:decree:010817:20261209#204-3-1 KR:decree:010817:20261209#204-3-2 KR:decree:010817:20261209#204-3-3 KR:decree:010817:20261209#204-3-4 KR:decree:010817:20261209#204-3-5 KR:decree:010817:20261209#204-3-6 KR:decree:010817:20261209#204-3-7
def stabilizationNoticeContents (n : StabilizationNoticeFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#204-3
def stabilizationNoticeRequired (dealer : DealerFacts) (n : StabilizationNoticeFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#204-3
def stabilizationNoticeCompliance (dealer : DealerFacts) (n : StabilizationNoticeFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#204-4-1-1
def averagePriceWindowDays : Nat :=
  20

-- nodes: KR:decree:010817:20261209#204-4-1-1
def firstStabilizationPriceAllowed (purchasePrice precedingPrice averagePriceTwentyDays : Int) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#204-4-1-2
def sameOpeningDayLaterPriceAllowed (purchasePrice dealerOpeningPrice : Int) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#204-4-2
def laterDayStabilizationPriceAllowed (purchasePrice lowestApplicableOpeningPrice precedingMarketTradePrice : Int) : Bool :=
  BODY

structure StabilizationPriceFacts where
  purchaseOfStabilizationSecurity : Bool
  onOpeningDay : Bool
  firstStabilization : Bool
  withinFirstPriceCap : Bool
  withinOwnOpeningPriceCap : Bool
  withinLaterDayPriceCap : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#204-4-1 KR:decree:010817:20261209#204-4-1-1 KR:decree:010817:20261209#204-4-1-2
def openingDayPriceAllowed (f : StabilizationPriceFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#204-4 KR:decree:010817:20261209#204-4-1 KR:decree:010817:20261209#204-4-2
def stabilizationPurchaseAllowed (dealer : DealerFacts) (f : StabilizationPriceFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#204-5 KR:decree:010817:20261209#204-6-2
def nextDay (day : Int) : Int :=
  day + 1

-- nodes: KR:decree:010817:20261209#204-5 KR:decree:010817:20261209#205-3
def reportByNextDay (tradeDay submittedDay : Int) : Bool :=
  BODY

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

-- nodes: KR:decree:010817:20261209#204-5-1 KR:decree:010817:20261209#204-5-2 KR:decree:010817:20261209#204-5-3 KR:decree:010817:20261209#205-3
def operationReportContents (r : OperationReportFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#204-5 KR:decree:010817:20261209#205-3
def operationReportRequired (dealer : DealerFacts) (r : OperationReportFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#204-5 KR:decree:010817:20261209#205-3
def operationReportCompliance (dealer : DealerFacts) (r : OperationReportFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#204-6 KR:decree:010817:20261209#205-3
def recordRetentionYears : Nat :=
  3

-- nodes: KR:decree:010817:20261209#204-6-1 KR:decree:010817:20261209#205-3
def noticeRecordStartDay (receiptDay : Int) : Int :=
  receiptDay

-- nodes: KR:decree:010817:20261209#204-6-2 KR:decree:010817:20261209#205-3
def reportRecordStartDay (operationEndDay : Int) : Int :=
  nextDay operationEndDay

structure PublicRecordFacts where
  authorityIsFscOrExchange : Bool
  recordIsOperationNoticeOrReport : Bool
  keptForThreeYearsFromApplicableStart : Bool
  disclosedUsingInternetHomepageEtc : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#204-6 KR:decree:010817:20261209#205-3
def publicRecordCompliance (f : PublicRecordFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#204-7
def stabilizationStartDay (subscriptionEndDay priceFixationDay : Int) (priceFixedBetweenSpecifiedDays : Bool) : Int :=
  if priceFixedBetweenSpecifiedDays then nextDay priceFixationDay else subscriptionEndDay - 20

-- nodes: KR:decree:010817:20261209#204-7
def decree204Period (tradeDay subscriptionEndDay priceFixationDay : Int) (priceFixedBetweenSpecifiedDays : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#176-3-1
def actStabilizationStartWithinThirtyDays (startDay subscriptionEndDay : Int) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#176-3-1 KR:decree:010817:20261209#204-7
def stabilizationTiming (tradeDay subscriptionEndDay priceFixationDay : Int) (priceFixedBetweenSpecifiedDays : Bool) : Bool :=
  BODY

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

-- nodes: KR:decree:010817:20261209#205-1 KR:decree:010817:20261209#205-1-1 KR:decree:010817:20261209#205-1-2 KR:decree:010817:20261209#205-1-3 KR:decree:010817:20261209#205-1-4 KR:decree:010817:20261209#205-1-5 KR:decree:010817:20261209#205-1-6
def marketMakingNoticeContents (n : MarketMakingNoticeFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#205-1
def marketMakingAdvanceNotice (dealer : DealerFacts) (n : MarketMakingNoticeFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#205-2
def marketMakingReferencePrice (offeringOrSalePrice adjustedPrice : Int) (exRights exDividend exInterest : Bool) : Int :=
  if exRights || exDividend || exInterest then adjustedPrice else offeringOrSalePrice

-- nodes: KR:decree:010817:20261209#205-2
def marketMakingPriceAllowed (buy sell : Bool) (tradePrice offeringOrSalePrice adjustedPrice : Int) (exRights exDividend exInterest : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#205-4
def marketMakingMinimumMonths : Nat :=
  1

-- nodes: KR:act:010513:20261209#176-3-2 KR:decree:010817:20261209#205-4
def marketMakingMaximumMonths : Nat :=
  6

-- nodes: KR:decree:010817:20261209#205-4
def decree205Period (listingDay oneMonthAfterListing sixMonthsAfterListing contractEndDay tradeDay : Int) (endSpecifiedByUnderwritingContract : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#176-3-2 KR:decree:010817:20261209#205-4
def marketMakingTiming (listingDay oneMonthAfterListing sixMonthsAfterListing contractEndDay tradeDay : Int) (endSpecifiedByUnderwritingContract : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#206-0-3-1
def holdsOverThirtyPercent (held total : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#206-0-3-2
def holdsOverTenPercent (held total : Nat) : Bool :=
  BODY

structure CompanyRelationFacts where
  ownsOverThirtyPercent : Bool
  ownsOverTenPercent : Bool
  relationUnderArticle2Item5 : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#206-0-3-1 KR:decree:010817:20261209#206-0-3-2
def decree206OwnershipRelation (f : CompanyRelationFacts) : Bool :=
  BODY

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

-- nodes: KR:decree:010817:20261209#206-0-2
def decree206SellingOwner (f : CommissionerFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#206-0-3 KR:decree:010817:20261209#206-0-3-1 KR:decree:010817:20261209#206-0-3-2
def decree206RelatedCompany (f : CommissionerFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#206-0-4
def decree206DesignatedCommissioner (f : CommissionerFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#206-0 KR:decree:010817:20261209#206-0-1 KR:decree:010817:20261209#206-0-2 KR:decree:010817:20261209#206-0-3 KR:decree:010817:20261209#206-0-3-1 KR:decree:010817:20261209#206-0-3-2 KR:decree:010817:20261209#206-0-4
def decree206Commissioner (f : CommissionerFacts) : Bool :=
  BODY

structure StabilizationTradeFacts where
  dealer : DealerFacts
  documents : OperationDocuments
  prices : StabilizationPriceFacts
  withinStabilizationTiming : Bool
  tradeToStabilizeSecurityPrice : Bool
  purposeFacilitateOfferingOrSale : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#176-3-1 KR:decree:010817:20261209#204-1 KR:decree:010817:20261209#204-2 KR:decree:010817:20261209#204-4
def stabilizationTradeMethod (f : StabilizationTradeFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#176-3-1
def stabilizationException (f : StabilizationTradeFacts) : Bool :=
  BODY

structure MarketMakingTradeFacts where
  dealer : DealerFacts
  documents : OperationDocuments
  notice : MarketMakingNoticeFacts
  withinMarketMakingTiming : Bool
  tradeToCreateSupplyAndDemandOfOfferedOrSoldSecurity : Bool
  withinMarketMakingPriceRule : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#176-3-2 KR:decree:010817:20261209#205-1 KR:decree:010817:20261209#205-2 KR:decree:010817:20261209#205-3
def marketMakingTradeMethod (f : MarketMakingTradeFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#176-3-2
def marketMakingException (f : MarketMakingTradeFacts) : Bool :=
  BODY

structure CommissionFacts where
  dealer : DealerFacts
  commissioner : CommissionerFacts
  commissionerUnderwriterOfOfferedOrSoldSecurity : Bool
  commissionStabilizationToDealer : Bool
  dealerAcceptsStabilizationCommission : Bool
  commissionMarketMakingToDealer : Bool
  dealerAcceptsMarketMakingCommission : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#176-3-3
def stabilizationCommissionException (f : CommissionFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#176-3-4
def stabilizationAcceptanceException (f : CommissionFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#176-3-5
def marketMakingCommissionException (f : CommissionFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#176-3-6
def marketMakingAcceptanceException (f : CommissionFacts) : Bool :=
  BODY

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

-- nodes: KR:act:010513:20261209#176-3 KR:act:010513:20261209#176-3-1 KR:act:010513:20261209#176-3-2 KR:act:010513:20261209#176-3-3 KR:act:010513:20261209#176-3-4 KR:act:010513:20261209#176-3-5 KR:act:010513:20261209#176-3-6
def paragraphThreeException (f : ParagraphThreeFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#176-3
def paragraphThreeRequirements (f : ParagraphThreeFacts) : Bool :=
  BODY

structure CrossMarketScopeFacts where
  securityListedOnExchange : Bool
  derivativeListedOnExchange : Bool
  underlyingOfSecurityListedOnExchange : Bool
  underlyingOfDerivativeListedOnExchange : Bool
  exchangeDeterminedDerivativeItemUnderArticle377ParagraphOneItemSix : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#206_2-0
def decree206TwoComparableCase (f : CrossMarketScopeFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#176-4 KR:decree:010817:20261209#206_2-0
def paragraphFourScope (f : CrossMarketScopeFacts) : Bool :=
  BODY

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

-- nodes: KR:decree:010817:20261209#207-0-1 KR:decree:010817:20261209#207-0-1-1 KR:decree:010817:20261209#207-0-1-2 KR:decree:010817:20261209#207-0-1-3 KR:decree:010817:20261209#207-0-1-4
def linkedFromConvertibleOrWarrantBond (f : LinkedSecurityFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#207-0-2 KR:decree:010817:20261209#207-0-2-1 KR:decree:010817:20261209#207-0-2-2 KR:decree:010817:20261209#207-0-2-3 KR:decree:010817:20261209#207-0-2-4
def linkedFromExchangeableBond (f : LinkedSecurityFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#207-0-3 KR:decree:010817:20261209#207-0-3-1 KR:decree:010817:20261209#207-0-3-2 KR:decree:010817:20261209#207-0-3-3 KR:decree:010817:20261209#207-0-3-4 KR:decree:010817:20261209#207-0-3-5
def linkedFromEquity (f : LinkedSecurityFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#207-0-4 KR:decree:010817:20261209#207-0-4-1 KR:decree:010817:20261209#207-0-4-2 KR:decree:010817:20261209#207-0-4-3 KR:decree:010817:20261209#207-0-4-4
def linkedFromDerivativeLinkedSecurity (f : LinkedSecurityFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#207-0-5 KR:decree:010817:20261209#207-0-5-1 KR:decree:010817:20261209#207-0-5-2 KR:decree:010817:20261209#207-0-5-3 KR:decree:010817:20261209#207-0-5-4
def linkedFromDepositaryReceipt (f : LinkedSecurityFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#207-0 KR:decree:010817:20261209#207-0-1 KR:decree:010817:20261209#207-0-1-1 KR:decree:010817:20261209#207-0-1-2 KR:decree:010817:20261209#207-0-1-3 KR:decree:010817:20261209#207-0-1-4 KR:decree:010817:20261209#207-0-2 KR:decree:010817:20261209#207-0-2-1 KR:decree:010817:20261209#207-0-2-2 KR:decree:010817:20261209#207-0-2-3 KR:decree:010817:20261209#207-0-2-4 KR:decree:010817:20261209#207-0-3 KR:decree:010817:20261209#207-0-3-1 KR:decree:010817:20261209#207-0-3-2 KR:decree:010817:20261209#207-0-3-3 KR:decree:010817:20261209#207-0-3-4 KR:decree:010817:20261209#207-0-3-5 KR:decree:010817:20261209#207-0-4 KR:decree:010817:20261209#207-0-4-1 KR:decree:010817:20261209#207-0-4-2 KR:decree:010817:20261209#207-0-4-3 KR:decree:010817:20261209#207-0-4-4 KR:decree:010817:20261209#207-0-5 KR:decree:010817:20261209#207-0-5-1 KR:decree:010817:20261209#207-0-5-2 KR:decree:010817:20261209#207-0-5-3 KR:decree:010817:20261209#207-0-5-4
def decree207LinkedSecurity (f : LinkedSecurityFacts) : Bool :=
  BODY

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

-- nodes: KR:act:010513:20261209#176-4-1
def derivativeToUnderlyingAct (f : CrossMarketActFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#176-4-2
def underlyingToDerivativeAct (f : CrossMarketActFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#176-4-3 KR:decree:010817:20261209#207-0
def linkedSecurityAct (f : CrossMarketActFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#176-4-4
def underlyingToSecurityAct (f : CrossMarketActFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#176-4-5
def relatedDerivativeAct (f : CrossMarketActFacts) : Bool :=
  BODY

structure ParagraphFourFacts where
  scope : CrossMarketScopeFacts
  relatedToTradeOrOtherTransactionOfSecurityOrDerivative : Bool
  conduct : CrossMarketActFacts
  deriving Inhabited

-- nodes: KR:act:010513:20261209#176-4 KR:act:010513:20261209#176-4-1 KR:act:010513:20261209#176-4-2 KR:act:010513:20261209#176-4-3 KR:act:010513:20261209#176-4-4 KR:act:010513:20261209#176-4-5
def paragraphFourRequirements (f : ParagraphFourFacts) : Bool :=
  BODY

end KR.Act_010513.Art_176
