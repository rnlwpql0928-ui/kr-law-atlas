import LawSlice.KR.Act_010513.Art_176
import LawSlice.KR.Act_010513.Alt.Art_176

namespace KR.Act_010513.Art_176.Cmp

set_option maxHeartbeats 0
set_option maxRecDepth 4096

-- The signature's BODY declarations, in signature order.
-- All Boolean leaves (including nested structures and separate arguments) share
-- one product. For >16 leaves use both uniform bases and every 1- and 2-leaf flip.
-- Numeric domains: 0 and n-1/n/n+1 for numerals in the function's SCOPE node text.
-- Circled numeral labels are normalized; Nat values below zero are excluded.
-- For large Boolean inputs, allBool gives the value of every unlisted Bool leaf.

private def boolValues : List Bool := [true, false]

private def product {alpha : Type} : List (List alpha) -> List (List alpha)
  | [] => [[]]
  | d :: ds =>
    let tails := product ds
    d.flatMap fun v => tails.map fun t => v :: t

private def flipSets (n : Nat) : List (List Nat) :=
  let indices := List.range n
  [[]] ++ indices.map (fun i => [i]) ++
    indices.flatMap (fun i => (indices.filter (fun j => i < j)).map (fun j => [i, j]))

private def boolInputs (n : Nat) : List (Array Bool) :=
  if n <= 16 then
    (product (List.replicate n boolValues)).map List.toArray
  else
    let flips := flipSets n
    boolValues.flatMap fun base =>
      flips.map fun flipped =>
        ((List.range n).map fun i => if flipped.contains i then !base else base).toArray

private def renderInput (boolNames numNames : List String)
    (bits : Array Bool) (nums : Array Int) : String :=
  let fields := boolNames.zip bits.toList
  let base := decide ((fields.filter fun p => p.2).length * 2 >= fields.length)
  let boolText :=
    if boolNames.length > 16 then
      (s!"allBool={base}") :: ((fields.filter fun p => p.2 != base).map fun p => s!"{p.1}={p.2}")
    else
      fields.map fun p => s!"{p.1}={p.2}"
  let numText := (numNames.zip nums.toList).map fun p => s!"{p.1}={p.2}"
  String.intercalate ", " (boolText ++ numText)

private structure Report where
  name : String
  inputs : Nat
  diff : Nat
  exhaustive : Bool
  witnesses : Array String

private def compareBodies (name : String) (boolNames numNames : List String)
    (domains : List (List Int)) (evalBoth : Array Bool -> Array Int -> Bool × Bool) : Report := Id.run do
  let n := boolNames.length
  let allBools := boolInputs n
  let allNums := (product domains).map List.toArray
  let mut count := 0
  let mut diff := 0
  let mut witnesses : Array String := #[]
  for bits in allBools do
    for nums in allNums do
      count := count + 1
      let (a, b) := evalBoth bits nums
      if a != b then
        diff := diff + 1
        if witnesses.size < 5 then
          witnesses := witnesses.push s!"DIFF {name} A={a} B={b} input={renderInput boolNames numNames bits nums}"
  return {
    name := name
    inputs := count
    diff := diff
    exhaustive := domains.isEmpty && decide (n <= 16)
    witnesses := witnesses
  }

private def printReport (r : Report) : IO Unit := do
  IO.println s!"CMP {r.name} inputs={r.inputs} diff={r.diff} exhaustive={r.exhaustive}"
  for w in r.witnesses do
    IO.println w

private def decodeConcertedTradeFacts (bits : Array Bool) (offset : Nat) : ConcertedTradeFacts :=
  {
    priorAgreementWithCounterparty := bits[offset + 0]!
    sameTime := bits[offset + 1]!
    samePrice := bits[offset + 2]!
    sameAgreedFigure := bits[offset + 3]!
    sameSecurityOrExchangeDerivative := bits[offset + 4]!
    ownSaleOtherPurchase := bits[offset + 5]!
    ownPurchaseOtherSale := bits[offset + 6]!
  }

private def decodeWashTradeFacts (bits : Array Bool) (offset : Nat) : WashTradeFacts :=
  {
    tradeOfRelevantInstrument := bits[offset + 0]!
    fictitiousTrade := bits[offset + 1]!
    intendedTransferOfRights := bits[offset + 2]!
  }

private def decodeParagraphOneConduct (bits : Array Bool) (offset : Nat) : ParagraphOneConduct :=
  {
    concert := decodeConcertedTradeFacts bits (offset + 0)
    wash := decodeWashTradeFacts bits (offset + 7)
    ownAct := bits[offset + 10]!
    entrustedAct := bits[offset + 11]!
    acceptedEntrustment := bits[offset + 12]!
  }

private def decodeParagraphOneFacts (bits : Array Bool) (offset : Nat) : ParagraphOneFacts :=
  {
    listedSecurityOrExchangeDerivative := bits[offset + 0]!
    concerningTrade := bits[offset + 1]!
    purposeMisleadActiveTrading := bits[offset + 2]!
    purposeCauseOtherWrongJudgment := bits[offset + 3]!
    conduct := decodeParagraphOneConduct bits (offset + 4)
  }

private def decodePriceOriginFacts (bits : Array Bool) (offset : Nat) : PriceOriginFacts :=
  {
    listedSecurity := bits[offset + 0]!
    listedUnderFscNotice := bits[offset + 1]!
    firstPriceFormedInSecuritiesMarket := bits[offset + 2]!
    priceFormedInSecuritiesMarket := bits[offset + 3]!
    priceFormedInDerivativesMarket := bits[offset + 4]!
    priceFormedByMtfIntermediatingListedShares := bits[offset + 5]!
  }

private def decodeInducementTradeFacts (bits : Array Bool) (offset : Nat) : InducementTradeFacts :=
  {
    tradeOfRelevantInstrument := bits[offset + 0]!
    entrustedSuchTrade := bits[offset + 1]!
    acceptedSuchTrade := bits[offset + 2]!
    misleadsAsActiveTrading := bits[offset + 3]!
    changesPrice := bits[offset + 4]!
    priceOrigin := decodePriceOriginFacts bits (offset + 5)
  }

private def decodeManipulationRumorFacts (bits : Array Bool) (offset : Nat) : ManipulationRumorFacts :=
  {
    spreadsStatement := bits[offset + 0]!
    statementAboutRelevantInstrumentPriceChanges := bits[offset + 1]!
    attributesChangeToOwnOrOtherMarketManipulation := bits[offset + 2]!
  }

private def decodeMisrepresentationFacts (bits : Array Bool) (offset : Nat) : MisrepresentationFacts :=
  {
    inTradingRelevantInstrument := bits[offset + 0]!
    materialFact := bits[offset + 1]!
    falseRepresentation := bits[offset + 2]!
    misleadingRepresentation := bits[offset + 3]!
  }

private def decodeParagraphTwoFacts (bits : Array Bool) (offset : Nat) : ParagraphTwoFacts :=
  {
    listedSecurityOrExchangeDerivative := bits[offset + 0]!
    purposeInduceTrading := bits[offset + 1]!
    trade := decodeInducementTradeFacts bits (offset + 2)
    rumor := decodeManipulationRumorFacts bits (offset + 13)
    representation := decodeMisrepresentationFacts bits (offset + 16)
  }

private def decodeDealerFacts (bits : Array Bool) (offset : Nat) : DealerFacts :=
  {
    investmentDealer := bits[offset + 0]!
    underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity := bits[offset + 1]!
    filedUnderArticle119ParagraphOne := bits[offset + 2]!
    filingStatesStabilization := bits[offset + 3]!
    filingStatesMarketMaking := bits[offset + 4]!
    underwritingContractStatesStabilization := bits[offset + 5]!
    underwritingContractStatesMarketMaking := bits[offset + 6]!
  }

private def decodeOperationDocuments (bits : Array Bool) (offset : Nat) : OperationDocuments :=
  {
    prospectusStatesOperationAllowed := bits[offset + 0]!
    prospectusNamesMarket := bits[offset + 1]!
    contractStatesOperationAllowed := bits[offset + 2]!
    contractNamesMarket := bits[offset + 3]!
    venueNamedInProspectus := bits[offset + 4]!
    venueNamedInContract := bits[offset + 5]!
  }

private def decodeStabilizationNoticeFacts (bits : Array Bool) (offset : Nat) : StabilizationNoticeFacts :=
  {
    firstStabilizationDuringPeriod := bits[offset + 0]!
    dealerName := bits[offset + 1]!
    jointWithAnotherDealer := bits[offset + 2]!
    otherDealerName := bits[offset + 3]!
    securityNameAndTradePrice := bits[offset + 4]!
    openingDayAndTime := bits[offset + 5]!
    stabilizationPeriod := bits[offset + 6]!
    offeringOrSalePriceAndTotalAmount := bits[offset + 7]!
    marketName := bits[offset + 8]!
    submittedToFsc := bits[offset + 9]!
    submittedToExchange := bits[offset + 10]!
    withoutDelay := bits[offset + 11]!
  }

private def decodeStabilizationPriceFacts (bits : Array Bool) (offset : Nat) : StabilizationPriceFacts :=
  {
    purchaseOfStabilizationSecurity := bits[offset + 0]!
    onOpeningDay := bits[offset + 1]!
    firstStabilization := bits[offset + 2]!
    withinFirstPriceCap := bits[offset + 3]!
    withinOwnOpeningPriceCap := bits[offset + 4]!
    withinLaterDayPriceCap := bits[offset + 5]!
  }

private def decodeOperationReportFacts (bits : Array Bool) (offset : Nat) : OperationReportFacts :=
  {
    tradeInOperationSecurityAtVenueDuringOpeningThroughEnd := bits[offset + 0]!
    securityName := bits[offset + 1]!
    tradeDetails := bits[offset + 2]!
    dealerName := bits[offset + 3]!
    preparedReport := bits[offset + 4]!
    submittedToFsc := bits[offset + 5]!
    submittedToExchange := bits[offset + 6]!
    byNextDay := bits[offset + 7]!
  }

private def decodePublicRecordFacts (bits : Array Bool) (offset : Nat) : PublicRecordFacts :=
  {
    authorityIsFscOrExchange := bits[offset + 0]!
    recordIsOperationNoticeOrReport := bits[offset + 1]!
    keptForThreeYearsFromApplicableStart := bits[offset + 2]!
    disclosedUsingInternetHomepageEtc := bits[offset + 3]!
  }

private def decodeMarketMakingNoticeFacts (bits : Array Bool) (offset : Nat) : MarketMakingNoticeFacts :=
  {
    dealerName := bits[offset + 0]!
    jointWithAnotherDealer := bits[offset + 1]!
    otherDealerName := bits[offset + 2]!
    securityName := bits[offset + 3]!
    openingDayAndTime := bits[offset + 4]!
    marketMakingPeriod := bits[offset + 5]!
    marketName := bits[offset + 6]!
    submittedInAdvanceToFsc := bits[offset + 7]!
    submittedInAdvanceToExchange := bits[offset + 8]!
  }

private def decodeCompanyRelationFacts (bits : Array Bool) (offset : Nat) : CompanyRelationFacts :=
  {
    ownsOverThirtyPercent := bits[offset + 0]!
    ownsOverTenPercent := bits[offset + 1]!
    relationUnderArticle2Item5 := bits[offset + 2]!
  }

private def decodeCommissionerFacts (bits : Array Bool) (offset : Nat) : CommissionerFacts :=
  {
    directorOfIssuerOfOfferedOrSoldSecurity := bits[offset + 0]!
    securityBeingSold := bits[offset + 1]!
    ownerOfSecurityBeingSold := bits[offset + 2]!
    transferredUnderUnderwritingContract := bits[offset + 3]!
    transferorUnderUnderwritingContract := bits[offset + 4]!
    companyOrDirectorOfCompany := bits[offset + 5]!
    issuerToCompany := decodeCompanyRelationFacts bits (offset + 6)
    companyToIssuer := decodeCompanyRelationFacts bits (offset + 9)
    designatedByIssuerOrOwnerOfOfferedOrSoldSecurity := bits[offset + 12]!
    designatedForStabilizationCommission := bits[offset + 13]!
    notifiedFscInAdvance := bits[offset + 14]!
    notifiedExchangeInAdvance := bits[offset + 15]!
  }

private def decodeStabilizationTradeFacts (bits : Array Bool) (offset : Nat) : StabilizationTradeFacts :=
  {
    dealer := decodeDealerFacts bits (offset + 0)
    documents := decodeOperationDocuments bits (offset + 7)
    prices := decodeStabilizationPriceFacts bits (offset + 13)
    withinStabilizationTiming := bits[offset + 19]!
    tradeToStabilizeSecurityPrice := bits[offset + 20]!
    purposeFacilitateOfferingOrSale := bits[offset + 21]!
  }

private def decodeMarketMakingTradeFacts (bits : Array Bool) (offset : Nat) : MarketMakingTradeFacts :=
  {
    dealer := decodeDealerFacts bits (offset + 0)
    documents := decodeOperationDocuments bits (offset + 7)
    notice := decodeMarketMakingNoticeFacts bits (offset + 13)
    withinMarketMakingTiming := bits[offset + 22]!
    tradeToCreateSupplyAndDemandOfOfferedOrSoldSecurity := bits[offset + 23]!
    withinMarketMakingPriceRule := bits[offset + 24]!
  }

private def decodeCommissionFacts (bits : Array Bool) (offset : Nat) : CommissionFacts :=
  {
    dealer := decodeDealerFacts bits (offset + 0)
    commissioner := decodeCommissionerFacts bits (offset + 7)
    commissionerUnderwriterOfOfferedOrSoldSecurity := bits[offset + 23]!
    commissionStabilizationToDealer := bits[offset + 24]!
    dealerAcceptsStabilizationCommission := bits[offset + 25]!
    commissionMarketMakingToDealer := bits[offset + 26]!
    dealerAcceptsMarketMakingCommission := bits[offset + 27]!
  }

private def decodeParagraphThreeFacts (bits : Array Bool) (offset : Nat) : ParagraphThreeFacts :=
  {
    listedSecurityOrExchangeDerivative := bits[offset + 0]!
    purposeFixPrice := bits[offset + 1]!
    purposeStabilizePrice := bits[offset + 2]!
    seriesOfTrades := bits[offset + 3]!
    entrustSeriesOfTrades := bits[offset + 4]!
    acceptEntrustmentOfSeries := bits[offset + 5]!
    stabilization := decodeStabilizationTradeFacts bits (offset + 6)
    marketMaking := decodeMarketMakingTradeFacts bits (offset + 28)
    commission := decodeCommissionFacts bits (offset + 53)
  }

private def decodeCrossMarketScopeFacts (bits : Array Bool) (offset : Nat) : CrossMarketScopeFacts :=
  {
    securityListedOnExchange := bits[offset + 0]!
    derivativeListedOnExchange := bits[offset + 1]!
    underlyingOfSecurityListedOnExchange := bits[offset + 2]!
    underlyingOfDerivativeListedOnExchange := bits[offset + 3]!
    exchangeDeterminedDerivativeItemUnderArticle377ParagraphOneItemSix := bits[offset + 4]!
  }

private def decodeLinkedSecurityFacts (bits : Array Bool) (offset : Nat) : LinkedSecurityFacts :=
  {
    purposeUnjustBenefitForSelf := bits[offset + 0]!
    purposeUnjustBenefitForThirdParty := bits[offset + 1]!
    baseConvertibleOrWarrantBondTrade := bits[offset + 2]!
    baseExchangeableBondTrade := bits[offset + 3]!
    baseEquityTrade := bits[offset + 4]!
    baseDerivativeLinkedSecurityTrade := bits[offset + 5]!
    baseDepositaryReceiptTrade := bits[offset + 6]!
    linkedToBaseConvertibleOrWarrantBond := bits[offset + 7]!
    exchangeTargetOfBaseExchangeableBond := bits[offset + 8]!
    linkedToBaseEquity := bits[offset + 9]!
    underlyingOfBaseDerivativeLinkedSecurity := bits[offset + 10]!
    basisOfBaseDepositaryReceipt := bits[offset + 11]!
    targetConvertibleOrWarrantBond := bits[offset + 12]!
    targetExchangeableBond := bits[offset + 13]!
    targetEquity := bits[offset + 14]!
    targetDerivativeLinkedSecurity := bits[offset + 15]!
    targetDepositaryReceipt := bits[offset + 16]!
    targetExchangeableForBaseConvertibleOrWarrantBond := bits[offset + 17]!
    targetDerivativeLinkedUnderlyingIsBaseConvertibleOrWarrantBond := bits[offset + 18]!
    targetDepositaryRelatedToBaseConvertibleOrWarrantBond := bits[offset + 19]!
    targetExchangeableForBaseEquity := bits[offset + 20]!
    targetDerivativeLinkedUnderlyingIsBaseEquity := bits[offset + 21]!
    targetDepositaryRelatedToBaseEquity := bits[offset + 22]!
    targetOtherEquityThanBase := bits[offset + 23]!
    targetExchangeableForConvertibleOrWarrantBondOrEquityOrDepositary := bits[offset + 24]!
    targetExchangeableForConvertibleOrWarrantBondOrEquityOrDerivativeLinked := bits[offset + 25]!
  }

private def decodeCrossMarketActFacts (bits : Array Bool) (offset : Nat) : CrossMarketActFacts :=
  {
    purposeUnjustBenefitForSelf := bits[offset + 0]!
    purposeUnjustBenefitForThirdParty := bits[offset + 1]!
    derivativeTradeOrOtherTransaction := bits[offset + 2]!
    derivativeUnderlyingTradeOrOtherTransaction := bits[offset + 3]!
    securityTradeOrOtherTransaction := bits[offset + 4]!
    securityUnderlyingTradeOrOtherTransaction := bits[offset + 5]!
    changedOrFixedPriceOfDerivativeUnderlying := bits[offset + 6]!
    changedOrFixedPriceOfDerivative := bits[offset + 7]!
    changedOrFixedPriceOfLinkedSecurity := bits[offset + 8]!
    changedOrFixedPriceOfLinkedSecurityUnderlying := bits[offset + 9]!
    changedOrFixedPriceOfSecurity := bits[offset + 10]!
    changedOrFixedPriceOfOtherDerivative := bits[offset + 11]!
    otherDerivativeHasSameUnderlying := bits[offset + 12]!
    otherDerivativeHasSimilarUnderlying := bits[offset + 13]!
    linked := decodeLinkedSecurityFacts bits (offset + 14)
  }

private def decodeParagraphFourFacts (bits : Array Bool) (offset : Nat) : ParagraphFourFacts :=
  {
    scope := decodeCrossMarketScopeFacts bits (offset + 0)
    relatedToTradeOrOtherTransactionOfSecurityOrDerivative := bits[offset + 5]!
    conduct := decodeCrossMarketActFacts bits (offset + 6)
  }

private def report_concertedSale : Report :=
  compareBodies "concertedSale"
    ["f.priorAgreementWithCounterparty", "f.sameTime", "f.samePrice", "f.sameAgreedFigure", "f.sameSecurityOrExchangeDerivative", "f.ownSaleOtherPurchase", "f.ownPurchaseOtherSale"]
    [] [] fun bits _nums =>
    let f := decodeConcertedTradeFacts bits 0
    (KR.Act_010513.Art_176.concertedSale f, KR.Act_010513.Art_176.Alt.concertedSale f)

#eval printReport report_concertedSale

private def report_concertedPurchase : Report :=
  compareBodies "concertedPurchase"
    ["f.priorAgreementWithCounterparty", "f.sameTime", "f.samePrice", "f.sameAgreedFigure", "f.sameSecurityOrExchangeDerivative", "f.ownSaleOtherPurchase", "f.ownPurchaseOtherSale"]
    [] [] fun bits _nums =>
    let f := decodeConcertedTradeFacts bits 0
    (KR.Act_010513.Art_176.concertedPurchase f, KR.Act_010513.Art_176.Alt.concertedPurchase f)

#eval printReport report_concertedPurchase

private def report_washTrade : Report :=
  compareBodies "washTrade"
    ["f.tradeOfRelevantInstrument", "f.fictitiousTrade", "f.intendedTransferOfRights"]
    [] [] fun bits _nums =>
    let f := decodeWashTradeFacts bits 0
    (KR.Act_010513.Art_176.washTrade f, KR.Act_010513.Art_176.Alt.washTrade f)

#eval printReport report_washTrade

private def report_entrustedManipulativeTrade : Report :=
  compareBodies "entrustedManipulativeTrade"
    ["f.concert.priorAgreementWithCounterparty", "f.concert.sameTime", "f.concert.samePrice", "f.concert.sameAgreedFigure", "f.concert.sameSecurityOrExchangeDerivative", "f.concert.ownSaleOtherPurchase", "f.concert.ownPurchaseOtherSale", "f.wash.tradeOfRelevantInstrument", "f.wash.fictitiousTrade", "f.wash.intendedTransferOfRights", "f.ownAct", "f.entrustedAct", "f.acceptedEntrustment"]
    [] [] fun bits _nums =>
    let f := decodeParagraphOneConduct bits 0
    (KR.Act_010513.Art_176.entrustedManipulativeTrade f, KR.Act_010513.Art_176.Alt.entrustedManipulativeTrade f)

#eval printReport report_entrustedManipulativeTrade

private def report_paragraphOneRequirements : Report :=
  compareBodies "paragraphOneRequirements"
    ["f.listedSecurityOrExchangeDerivative", "f.concerningTrade", "f.purposeMisleadActiveTrading", "f.purposeCauseOtherWrongJudgment", "f.conduct.concert.priorAgreementWithCounterparty", "f.conduct.concert.sameTime", "f.conduct.concert.samePrice", "f.conduct.concert.sameAgreedFigure", "f.conduct.concert.sameSecurityOrExchangeDerivative", "f.conduct.concert.ownSaleOtherPurchase", "f.conduct.concert.ownPurchaseOtherSale", "f.conduct.wash.tradeOfRelevantInstrument", "f.conduct.wash.fictitiousTrade", "f.conduct.wash.intendedTransferOfRights", "f.conduct.ownAct", "f.conduct.entrustedAct", "f.conduct.acceptedEntrustment"]
    [] [] fun bits _nums =>
    let f := decodeParagraphOneFacts bits 0
    (KR.Act_010513.Art_176.paragraphOneRequirements f, KR.Act_010513.Art_176.Alt.paragraphOneRequirements f)

#eval printReport report_paragraphOneRequirements

private def report_decree202Price : Report :=
  compareBodies "decree202Price"
    ["f.listedSecurity", "f.listedUnderFscNotice", "f.firstPriceFormedInSecuritiesMarket", "f.priceFormedInSecuritiesMarket", "f.priceFormedInDerivativesMarket", "f.priceFormedByMtfIntermediatingListedShares"]
    [] [] fun bits _nums =>
    let f := decodePriceOriginFacts bits 0
    (KR.Act_010513.Art_176.decree202Price f, KR.Act_010513.Art_176.Alt.decree202Price f)

#eval printReport report_decree202Price

private def report_article176MarketPrice : Report :=
  compareBodies "article176MarketPrice"
    ["f.listedSecurity", "f.listedUnderFscNotice", "f.firstPriceFormedInSecuritiesMarket", "f.priceFormedInSecuritiesMarket", "f.priceFormedInDerivativesMarket", "f.priceFormedByMtfIntermediatingListedShares"]
    [] [] fun bits _nums =>
    let f := decodePriceOriginFacts bits 0
    (KR.Act_010513.Art_176.article176MarketPrice f, KR.Act_010513.Art_176.Alt.article176MarketPrice f)

#eval printReport report_article176MarketPrice

private def report_inducementTrade : Report :=
  compareBodies "inducementTrade"
    ["f.tradeOfRelevantInstrument", "f.entrustedSuchTrade", "f.acceptedSuchTrade", "f.misleadsAsActiveTrading", "f.changesPrice", "f.priceOrigin.listedSecurity", "f.priceOrigin.listedUnderFscNotice", "f.priceOrigin.firstPriceFormedInSecuritiesMarket", "f.priceOrigin.priceFormedInSecuritiesMarket", "f.priceOrigin.priceFormedInDerivativesMarket", "f.priceOrigin.priceFormedByMtfIntermediatingListedShares"]
    [] [] fun bits _nums =>
    let f := decodeInducementTradeFacts bits 0
    (KR.Act_010513.Art_176.inducementTrade f, KR.Act_010513.Art_176.Alt.inducementTrade f)

#eval printReport report_inducementTrade

private def report_manipulationRumor : Report :=
  compareBodies "manipulationRumor"
    ["f.spreadsStatement", "f.statementAboutRelevantInstrumentPriceChanges", "f.attributesChangeToOwnOrOtherMarketManipulation"]
    [] [] fun bits _nums =>
    let f := decodeManipulationRumorFacts bits 0
    (KR.Act_010513.Art_176.manipulationRumor f, KR.Act_010513.Art_176.Alt.manipulationRumor f)

#eval printReport report_manipulationRumor

private def report_materialMisrepresentation : Report :=
  compareBodies "materialMisrepresentation"
    ["f.inTradingRelevantInstrument", "f.materialFact", "f.falseRepresentation", "f.misleadingRepresentation"]
    [] [] fun bits _nums =>
    let f := decodeMisrepresentationFacts bits 0
    (KR.Act_010513.Art_176.materialMisrepresentation f, KR.Act_010513.Art_176.Alt.materialMisrepresentation f)

#eval printReport report_materialMisrepresentation

private def report_paragraphTwoRequirements : Report :=
  compareBodies "paragraphTwoRequirements"
    ["f.listedSecurityOrExchangeDerivative", "f.purposeInduceTrading", "f.trade.tradeOfRelevantInstrument", "f.trade.entrustedSuchTrade", "f.trade.acceptedSuchTrade", "f.trade.misleadsAsActiveTrading", "f.trade.changesPrice", "f.trade.priceOrigin.listedSecurity", "f.trade.priceOrigin.listedUnderFscNotice", "f.trade.priceOrigin.firstPriceFormedInSecuritiesMarket", "f.trade.priceOrigin.priceFormedInSecuritiesMarket", "f.trade.priceOrigin.priceFormedInDerivativesMarket", "f.trade.priceOrigin.priceFormedByMtfIntermediatingListedShares", "f.rumor.spreadsStatement", "f.rumor.statementAboutRelevantInstrumentPriceChanges", "f.rumor.attributesChangeToOwnOrOtherMarketManipulation", "f.representation.inTradingRelevantInstrument", "f.representation.materialFact", "f.representation.falseRepresentation", "f.representation.misleadingRepresentation"]
    [] [] fun bits _nums =>
    let f := decodeParagraphTwoFacts bits 0
    (KR.Act_010513.Art_176.paragraphTwoRequirements f, KR.Act_010513.Art_176.Alt.paragraphTwoRequirements f)

#eval printReport report_paragraphTwoRequirements

private def report_decree203FilingDealer : Report :=
  compareBodies "decree203FilingDealer"
    ["f.investmentDealer", "f.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "f.filedUnderArticle119ParagraphOne", "f.filingStatesStabilization", "f.filingStatesMarketMaking", "f.underwritingContractStatesStabilization", "f.underwritingContractStatesMarketMaking"]
    [] [] fun bits _nums =>
    let f := decodeDealerFacts bits 0
    (KR.Act_010513.Art_176.decree203FilingDealer f, KR.Act_010513.Art_176.Alt.decree203FilingDealer f)

#eval printReport report_decree203FilingDealer

private def report_decree203ContractDealer : Report :=
  compareBodies "decree203ContractDealer"
    ["f.investmentDealer", "f.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "f.filedUnderArticle119ParagraphOne", "f.filingStatesStabilization", "f.filingStatesMarketMaking", "f.underwritingContractStatesStabilization", "f.underwritingContractStatesMarketMaking"]
    [] [] fun bits _nums =>
    let f := decodeDealerFacts bits 0
    (KR.Act_010513.Art_176.decree203ContractDealer f, KR.Act_010513.Art_176.Alt.decree203ContractDealer f)

#eval printReport report_decree203ContractDealer

private def report_decree203Dealer : Report :=
  compareBodies "decree203Dealer"
    ["f.investmentDealer", "f.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "f.filedUnderArticle119ParagraphOne", "f.filingStatesStabilization", "f.filingStatesMarketMaking", "f.underwritingContractStatesStabilization", "f.underwritingContractStatesMarketMaking"]
    [] [] fun bits _nums =>
    let f := decodeDealerFacts bits 0
    (KR.Act_010513.Art_176.decree203Dealer f, KR.Act_010513.Art_176.Alt.decree203Dealer f)

#eval printReport report_decree203Dealer

private def report_article176Dealer : Report :=
  compareBodies "article176Dealer"
    ["f.investmentDealer", "f.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "f.filedUnderArticle119ParagraphOne", "f.filingStatesStabilization", "f.filingStatesMarketMaking", "f.underwritingContractStatesStabilization", "f.underwritingContractStatesMarketMaking"]
    [] [] fun bits _nums =>
    let f := decodeDealerFacts bits 0
    (KR.Act_010513.Art_176.article176Dealer f, KR.Act_010513.Art_176.Alt.article176Dealer f)

#eval printReport report_article176Dealer

private def report_operationDisclosure : Report :=
  compareBodies "operationDisclosure"
    ["dealer.investmentDealer", "dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "dealer.filedUnderArticle119ParagraphOne", "dealer.filingStatesStabilization", "dealer.filingStatesMarketMaking", "dealer.underwritingContractStatesStabilization", "dealer.underwritingContractStatesMarketMaking", "d.prospectusStatesOperationAllowed", "d.prospectusNamesMarket", "d.contractStatesOperationAllowed", "d.contractNamesMarket", "d.venueNamedInProspectus", "d.venueNamedInContract"]
    [] [] fun bits _nums =>
    let dealer := decodeDealerFacts bits 0
    let d := decodeOperationDocuments bits 7
    (KR.Act_010513.Art_176.operationDisclosure dealer d, KR.Act_010513.Art_176.Alt.operationDisclosure dealer d)

#eval printReport report_operationDisclosure

private def report_operationVenue : Report :=
  compareBodies "operationVenue"
    ["dealer.investmentDealer", "dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "dealer.filedUnderArticle119ParagraphOne", "dealer.filingStatesStabilization", "dealer.filingStatesMarketMaking", "dealer.underwritingContractStatesStabilization", "dealer.underwritingContractStatesMarketMaking", "d.prospectusStatesOperationAllowed", "d.prospectusNamesMarket", "d.contractStatesOperationAllowed", "d.contractNamesMarket", "d.venueNamedInProspectus", "d.venueNamedInContract"]
    [] [] fun bits _nums =>
    let dealer := decodeDealerFacts bits 0
    let d := decodeOperationDocuments bits 7
    (KR.Act_010513.Art_176.operationVenue dealer d, KR.Act_010513.Art_176.Alt.operationVenue dealer d)

#eval printReport report_operationVenue

private def report_stabilizationNoticeContents : Report :=
  compareBodies "stabilizationNoticeContents"
    ["n.firstStabilizationDuringPeriod", "n.dealerName", "n.jointWithAnotherDealer", "n.otherDealerName", "n.securityNameAndTradePrice", "n.openingDayAndTime", "n.stabilizationPeriod", "n.offeringOrSalePriceAndTotalAmount", "n.marketName", "n.submittedToFsc", "n.submittedToExchange", "n.withoutDelay"]
    [] [] fun bits _nums =>
    let n := decodeStabilizationNoticeFacts bits 0
    (KR.Act_010513.Art_176.stabilizationNoticeContents n, KR.Act_010513.Art_176.Alt.stabilizationNoticeContents n)

#eval printReport report_stabilizationNoticeContents

private def report_stabilizationNoticeRequired : Report :=
  compareBodies "stabilizationNoticeRequired"
    ["dealer.investmentDealer", "dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "dealer.filedUnderArticle119ParagraphOne", "dealer.filingStatesStabilization", "dealer.filingStatesMarketMaking", "dealer.underwritingContractStatesStabilization", "dealer.underwritingContractStatesMarketMaking", "n.firstStabilizationDuringPeriod", "n.dealerName", "n.jointWithAnotherDealer", "n.otherDealerName", "n.securityNameAndTradePrice", "n.openingDayAndTime", "n.stabilizationPeriod", "n.offeringOrSalePriceAndTotalAmount", "n.marketName", "n.submittedToFsc", "n.submittedToExchange", "n.withoutDelay"]
    [] [] fun bits _nums =>
    let dealer := decodeDealerFacts bits 0
    let n := decodeStabilizationNoticeFacts bits 7
    (KR.Act_010513.Art_176.stabilizationNoticeRequired dealer n, KR.Act_010513.Art_176.Alt.stabilizationNoticeRequired dealer n)

#eval printReport report_stabilizationNoticeRequired

private def report_stabilizationNoticeCompliance : Report :=
  compareBodies "stabilizationNoticeCompliance"
    ["dealer.investmentDealer", "dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "dealer.filedUnderArticle119ParagraphOne", "dealer.filingStatesStabilization", "dealer.filingStatesMarketMaking", "dealer.underwritingContractStatesStabilization", "dealer.underwritingContractStatesMarketMaking", "n.firstStabilizationDuringPeriod", "n.dealerName", "n.jointWithAnotherDealer", "n.otherDealerName", "n.securityNameAndTradePrice", "n.openingDayAndTime", "n.stabilizationPeriod", "n.offeringOrSalePriceAndTotalAmount", "n.marketName", "n.submittedToFsc", "n.submittedToExchange", "n.withoutDelay"]
    [] [] fun bits _nums =>
    let dealer := decodeDealerFacts bits 0
    let n := decodeStabilizationNoticeFacts bits 7
    (KR.Act_010513.Art_176.stabilizationNoticeCompliance dealer n, KR.Act_010513.Art_176.Alt.stabilizationNoticeCompliance dealer n)

#eval printReport report_stabilizationNoticeCompliance

private def report_firstStabilizationPriceAllowed : Report :=
  compareBodies "firstStabilizationPriceAllowed"
    []
    ["purchasePrice", "precedingPrice", "averagePriceTwentyDays"] [[0, 19, 20, 21], [0, 19, 20, 21], [0, 19, 20, 21]] fun _bits nums =>
    let purchasePrice := nums[0]!
    let precedingPrice := nums[1]!
    let averagePriceTwentyDays := nums[2]!
    (KR.Act_010513.Art_176.firstStabilizationPriceAllowed purchasePrice precedingPrice averagePriceTwentyDays, KR.Act_010513.Art_176.Alt.firstStabilizationPriceAllowed purchasePrice precedingPrice averagePriceTwentyDays)

#eval printReport report_firstStabilizationPriceAllowed

private def report_sameOpeningDayLaterPriceAllowed : Report :=
  compareBodies "sameOpeningDayLaterPriceAllowed"
    []
    ["purchasePrice", "dealerOpeningPrice"] [[0], [0]] fun _bits nums =>
    let purchasePrice := nums[0]!
    let dealerOpeningPrice := nums[1]!
    (KR.Act_010513.Art_176.sameOpeningDayLaterPriceAllowed purchasePrice dealerOpeningPrice, KR.Act_010513.Art_176.Alt.sameOpeningDayLaterPriceAllowed purchasePrice dealerOpeningPrice)

#eval printReport report_sameOpeningDayLaterPriceAllowed

private def report_laterDayStabilizationPriceAllowed : Report :=
  compareBodies "laterDayStabilizationPriceAllowed"
    []
    ["purchasePrice", "lowestApplicableOpeningPrice", "precedingMarketTradePrice"] [[0, 1, 2, 3], [0, 1, 2, 3], [0, 1, 2, 3]] fun _bits nums =>
    let purchasePrice := nums[0]!
    let lowestApplicableOpeningPrice := nums[1]!
    let precedingMarketTradePrice := nums[2]!
    (KR.Act_010513.Art_176.laterDayStabilizationPriceAllowed purchasePrice lowestApplicableOpeningPrice precedingMarketTradePrice, KR.Act_010513.Art_176.Alt.laterDayStabilizationPriceAllowed purchasePrice lowestApplicableOpeningPrice precedingMarketTradePrice)

#eval printReport report_laterDayStabilizationPriceAllowed

private def report_openingDayPriceAllowed : Report :=
  compareBodies "openingDayPriceAllowed"
    ["f.purchaseOfStabilizationSecurity", "f.onOpeningDay", "f.firstStabilization", "f.withinFirstPriceCap", "f.withinOwnOpeningPriceCap", "f.withinLaterDayPriceCap"]
    [] [] fun bits _nums =>
    let f := decodeStabilizationPriceFacts bits 0
    (KR.Act_010513.Art_176.openingDayPriceAllowed f, KR.Act_010513.Art_176.Alt.openingDayPriceAllowed f)

#eval printReport report_openingDayPriceAllowed

private def report_stabilizationPurchaseAllowed : Report :=
  compareBodies "stabilizationPurchaseAllowed"
    ["dealer.investmentDealer", "dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "dealer.filedUnderArticle119ParagraphOne", "dealer.filingStatesStabilization", "dealer.filingStatesMarketMaking", "dealer.underwritingContractStatesStabilization", "dealer.underwritingContractStatesMarketMaking", "f.purchaseOfStabilizationSecurity", "f.onOpeningDay", "f.firstStabilization", "f.withinFirstPriceCap", "f.withinOwnOpeningPriceCap", "f.withinLaterDayPriceCap"]
    [] [] fun bits _nums =>
    let dealer := decodeDealerFacts bits 0
    let f := decodeStabilizationPriceFacts bits 7
    (KR.Act_010513.Art_176.stabilizationPurchaseAllowed dealer f, KR.Act_010513.Art_176.Alt.stabilizationPurchaseAllowed dealer f)

#eval printReport report_stabilizationPurchaseAllowed

private def report_reportByNextDay : Report :=
  compareBodies "reportByNextDay"
    []
    ["tradeDay", "submittedDay"] [[0, 1, 2, 3, 4, 5, 6, 7, 202, 203, 204, 205], [0, 1, 2, 3, 4, 5, 6, 7, 202, 203, 204, 205]] fun _bits nums =>
    let tradeDay := nums[0]!
    let submittedDay := nums[1]!
    (KR.Act_010513.Art_176.reportByNextDay tradeDay submittedDay, KR.Act_010513.Art_176.Alt.reportByNextDay tradeDay submittedDay)

#eval printReport report_reportByNextDay

private def report_operationReportContents : Report :=
  compareBodies "operationReportContents"
    ["r.tradeInOperationSecurityAtVenueDuringOpeningThroughEnd", "r.securityName", "r.tradeDetails", "r.dealerName", "r.preparedReport", "r.submittedToFsc", "r.submittedToExchange", "r.byNextDay"]
    [] [] fun bits _nums =>
    let r := decodeOperationReportFacts bits 0
    (KR.Act_010513.Art_176.operationReportContents r, KR.Act_010513.Art_176.Alt.operationReportContents r)

#eval printReport report_operationReportContents

private def report_operationReportRequired : Report :=
  compareBodies "operationReportRequired"
    ["dealer.investmentDealer", "dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "dealer.filedUnderArticle119ParagraphOne", "dealer.filingStatesStabilization", "dealer.filingStatesMarketMaking", "dealer.underwritingContractStatesStabilization", "dealer.underwritingContractStatesMarketMaking", "r.tradeInOperationSecurityAtVenueDuringOpeningThroughEnd", "r.securityName", "r.tradeDetails", "r.dealerName", "r.preparedReport", "r.submittedToFsc", "r.submittedToExchange", "r.byNextDay"]
    [] [] fun bits _nums =>
    let dealer := decodeDealerFacts bits 0
    let r := decodeOperationReportFacts bits 7
    (KR.Act_010513.Art_176.operationReportRequired dealer r, KR.Act_010513.Art_176.Alt.operationReportRequired dealer r)

#eval printReport report_operationReportRequired

private def report_operationReportCompliance : Report :=
  compareBodies "operationReportCompliance"
    ["dealer.investmentDealer", "dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "dealer.filedUnderArticle119ParagraphOne", "dealer.filingStatesStabilization", "dealer.filingStatesMarketMaking", "dealer.underwritingContractStatesStabilization", "dealer.underwritingContractStatesMarketMaking", "r.tradeInOperationSecurityAtVenueDuringOpeningThroughEnd", "r.securityName", "r.tradeDetails", "r.dealerName", "r.preparedReport", "r.submittedToFsc", "r.submittedToExchange", "r.byNextDay"]
    [] [] fun bits _nums =>
    let dealer := decodeDealerFacts bits 0
    let r := decodeOperationReportFacts bits 7
    (KR.Act_010513.Art_176.operationReportCompliance dealer r, KR.Act_010513.Art_176.Alt.operationReportCompliance dealer r)

#eval printReport report_operationReportCompliance

private def report_publicRecordCompliance : Report :=
  compareBodies "publicRecordCompliance"
    ["f.authorityIsFscOrExchange", "f.recordIsOperationNoticeOrReport", "f.keptForThreeYearsFromApplicableStart", "f.disclosedUsingInternetHomepageEtc"]
    [] [] fun bits _nums =>
    let f := decodePublicRecordFacts bits 0
    (KR.Act_010513.Art_176.publicRecordCompliance f, KR.Act_010513.Art_176.Alt.publicRecordCompliance f)

#eval printReport report_publicRecordCompliance

private def report_decree204Period : Report :=
  compareBodies "decree204Period"
    ["priceFixedBetweenSpecifiedDays"]
    ["tradeDay", "subscriptionEndDay", "priceFixationDay"] [[0, 1, 2, 3, 4, 6, 7, 8, 19, 20, 21, 175, 176, 177], [0, 1, 2, 3, 4, 6, 7, 8, 19, 20, 21, 175, 176, 177], [0, 1, 2, 3, 4, 6, 7, 8, 19, 20, 21, 175, 176, 177]] fun bits nums =>
    let tradeDay := nums[0]!
    let subscriptionEndDay := nums[1]!
    let priceFixationDay := nums[2]!
    let priceFixedBetweenSpecifiedDays := bits[0]!
    (KR.Act_010513.Art_176.decree204Period tradeDay subscriptionEndDay priceFixationDay priceFixedBetweenSpecifiedDays, KR.Act_010513.Art_176.Alt.decree204Period tradeDay subscriptionEndDay priceFixationDay priceFixedBetweenSpecifiedDays)

#eval printReport report_decree204Period

private def report_actStabilizationStartWithinThirtyDays : Report :=
  compareBodies "actStabilizationStartWithinThirtyDays"
    []
    ["startDay", "subscriptionEndDay"] [[0, 1, 2, 29, 30, 31], [0, 1, 2, 29, 30, 31]] fun _bits nums =>
    let startDay := nums[0]!
    let subscriptionEndDay := nums[1]!
    (KR.Act_010513.Art_176.actStabilizationStartWithinThirtyDays startDay subscriptionEndDay, KR.Act_010513.Art_176.Alt.actStabilizationStartWithinThirtyDays startDay subscriptionEndDay)

#eval printReport report_actStabilizationStartWithinThirtyDays

private def report_stabilizationTiming : Report :=
  compareBodies "stabilizationTiming"
    ["priceFixedBetweenSpecifiedDays"]
    ["tradeDay", "subscriptionEndDay", "priceFixationDay"] [[0, 1, 2, 3, 4, 6, 7, 8, 19, 20, 21, 29, 30, 31, 175, 176, 177], [0, 1, 2, 3, 4, 6, 7, 8, 19, 20, 21, 29, 30, 31, 175, 176, 177], [0, 1, 2, 3, 4, 6, 7, 8, 19, 20, 21, 29, 30, 31, 175, 176, 177]] fun bits nums =>
    let tradeDay := nums[0]!
    let subscriptionEndDay := nums[1]!
    let priceFixationDay := nums[2]!
    let priceFixedBetweenSpecifiedDays := bits[0]!
    (KR.Act_010513.Art_176.stabilizationTiming tradeDay subscriptionEndDay priceFixationDay priceFixedBetweenSpecifiedDays, KR.Act_010513.Art_176.Alt.stabilizationTiming tradeDay subscriptionEndDay priceFixationDay priceFixedBetweenSpecifiedDays)

#eval printReport report_stabilizationTiming

private def report_marketMakingNoticeContents : Report :=
  compareBodies "marketMakingNoticeContents"
    ["n.dealerName", "n.jointWithAnotherDealer", "n.otherDealerName", "n.securityName", "n.openingDayAndTime", "n.marketMakingPeriod", "n.marketName", "n.submittedInAdvanceToFsc", "n.submittedInAdvanceToExchange"]
    [] [] fun bits _nums =>
    let n := decodeMarketMakingNoticeFacts bits 0
    (KR.Act_010513.Art_176.marketMakingNoticeContents n, KR.Act_010513.Art_176.Alt.marketMakingNoticeContents n)

#eval printReport report_marketMakingNoticeContents

private def report_marketMakingAdvanceNotice : Report :=
  compareBodies "marketMakingAdvanceNotice"
    ["dealer.investmentDealer", "dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "dealer.filedUnderArticle119ParagraphOne", "dealer.filingStatesStabilization", "dealer.filingStatesMarketMaking", "dealer.underwritingContractStatesStabilization", "dealer.underwritingContractStatesMarketMaking", "n.dealerName", "n.jointWithAnotherDealer", "n.otherDealerName", "n.securityName", "n.openingDayAndTime", "n.marketMakingPeriod", "n.marketName", "n.submittedInAdvanceToFsc", "n.submittedInAdvanceToExchange"]
    [] [] fun bits _nums =>
    let dealer := decodeDealerFacts bits 0
    let n := decodeMarketMakingNoticeFacts bits 7
    (KR.Act_010513.Art_176.marketMakingAdvanceNotice dealer n, KR.Act_010513.Art_176.Alt.marketMakingAdvanceNotice dealer n)

#eval printReport report_marketMakingAdvanceNotice

private def report_marketMakingPriceAllowed : Report :=
  compareBodies "marketMakingPriceAllowed"
    ["buy", "sell", "exRights", "exDividend", "exInterest"]
    ["tradePrice", "offeringOrSalePrice", "adjustedPrice"] [[0, 1, 2, 3, 202, 203, 204], [0, 1, 2, 3, 202, 203, 204], [0, 1, 2, 3, 202, 203, 204]] fun bits nums =>
    let buy := bits[0]!
    let sell := bits[1]!
    let tradePrice := nums[0]!
    let offeringOrSalePrice := nums[1]!
    let adjustedPrice := nums[2]!
    let exRights := bits[2]!
    let exDividend := bits[3]!
    let exInterest := bits[4]!
    (KR.Act_010513.Art_176.marketMakingPriceAllowed buy sell tradePrice offeringOrSalePrice adjustedPrice exRights exDividend exInterest, KR.Act_010513.Art_176.Alt.marketMakingPriceAllowed buy sell tradePrice offeringOrSalePrice adjustedPrice exRights exDividend exInterest)

#eval printReport report_marketMakingPriceAllowed

private def report_decree205Period : Report :=
  compareBodies "decree205Period"
    ["endSpecifiedByUnderwritingContract"]
    ["listingDay", "oneMonthAfterListing", "sixMonthsAfterListing", "contractEndDay", "tradeDay"] [[0, 1, 2, 3, 4, 5, 6, 7, 175, 176, 177], [0, 1, 2, 3, 4, 5, 6, 7, 175, 176, 177], [0, 1, 2, 3, 4, 5, 6, 7, 175, 176, 177], [0, 1, 2, 3, 4, 5, 6, 7, 175, 176, 177], [0, 1, 2, 3, 4, 5, 6, 7, 175, 176, 177]] fun bits nums =>
    let listingDay := nums[0]!
    let oneMonthAfterListing := nums[1]!
    let sixMonthsAfterListing := nums[2]!
    let contractEndDay := nums[3]!
    let tradeDay := nums[4]!
    let endSpecifiedByUnderwritingContract := bits[0]!
    (KR.Act_010513.Art_176.decree205Period listingDay oneMonthAfterListing sixMonthsAfterListing contractEndDay tradeDay endSpecifiedByUnderwritingContract, KR.Act_010513.Art_176.Alt.decree205Period listingDay oneMonthAfterListing sixMonthsAfterListing contractEndDay tradeDay endSpecifiedByUnderwritingContract)

#eval printReport report_decree205Period

private def report_marketMakingTiming : Report :=
  compareBodies "marketMakingTiming"
    ["endSpecifiedByUnderwritingContract"]
    ["listingDay", "oneMonthAfterListing", "sixMonthsAfterListing", "contractEndDay", "tradeDay"] [[0, 1, 2, 3, 4, 5, 6, 7, 175, 176, 177], [0, 1, 2, 3, 4, 5, 6, 7, 175, 176, 177], [0, 1, 2, 3, 4, 5, 6, 7, 175, 176, 177], [0, 1, 2, 3, 4, 5, 6, 7, 175, 176, 177], [0, 1, 2, 3, 4, 5, 6, 7, 175, 176, 177]] fun bits nums =>
    let listingDay := nums[0]!
    let oneMonthAfterListing := nums[1]!
    let sixMonthsAfterListing := nums[2]!
    let contractEndDay := nums[3]!
    let tradeDay := nums[4]!
    let endSpecifiedByUnderwritingContract := bits[0]!
    (KR.Act_010513.Art_176.marketMakingTiming listingDay oneMonthAfterListing sixMonthsAfterListing contractEndDay tradeDay endSpecifiedByUnderwritingContract, KR.Act_010513.Art_176.Alt.marketMakingTiming listingDay oneMonthAfterListing sixMonthsAfterListing contractEndDay tradeDay endSpecifiedByUnderwritingContract)

#eval printReport report_marketMakingTiming

private def report_holdsOverThirtyPercent : Report :=
  compareBodies "holdsOverThirtyPercent"
    []
    ["held", "total"] [[0, 29, 30, 31, 99, 100, 101], [0, 29, 30, 31, 99, 100, 101]] fun _bits nums =>
    let held := (nums[0]!).toNat
    let total := (nums[1]!).toNat
    (KR.Act_010513.Art_176.holdsOverThirtyPercent held total, KR.Act_010513.Art_176.Alt.holdsOverThirtyPercent held total)

#eval printReport report_holdsOverThirtyPercent

private def report_holdsOverTenPercent : Report :=
  compareBodies "holdsOverTenPercent"
    []
    ["held", "total"] [[0, 1, 2, 3, 4, 5, 6, 9, 10, 11, 99, 100, 101], [0, 1, 2, 3, 4, 5, 6, 9, 10, 11, 99, 100, 101]] fun _bits nums =>
    let held := (nums[0]!).toNat
    let total := (nums[1]!).toNat
    (KR.Act_010513.Art_176.holdsOverTenPercent held total, KR.Act_010513.Art_176.Alt.holdsOverTenPercent held total)

#eval printReport report_holdsOverTenPercent

private def report_decree206OwnershipRelation : Report :=
  compareBodies "decree206OwnershipRelation"
    ["f.ownsOverThirtyPercent", "f.ownsOverTenPercent", "f.relationUnderArticle2Item5"]
    [] [] fun bits _nums =>
    let f := decodeCompanyRelationFacts bits 0
    (KR.Act_010513.Art_176.decree206OwnershipRelation f, KR.Act_010513.Art_176.Alt.decree206OwnershipRelation f)

#eval printReport report_decree206OwnershipRelation

private def report_decree206SellingOwner : Report :=
  compareBodies "decree206SellingOwner"
    ["f.directorOfIssuerOfOfferedOrSoldSecurity", "f.securityBeingSold", "f.ownerOfSecurityBeingSold", "f.transferredUnderUnderwritingContract", "f.transferorUnderUnderwritingContract", "f.companyOrDirectorOfCompany", "f.issuerToCompany.ownsOverThirtyPercent", "f.issuerToCompany.ownsOverTenPercent", "f.issuerToCompany.relationUnderArticle2Item5", "f.companyToIssuer.ownsOverThirtyPercent", "f.companyToIssuer.ownsOverTenPercent", "f.companyToIssuer.relationUnderArticle2Item5", "f.designatedByIssuerOrOwnerOfOfferedOrSoldSecurity", "f.designatedForStabilizationCommission", "f.notifiedFscInAdvance", "f.notifiedExchangeInAdvance"]
    [] [] fun bits _nums =>
    let f := decodeCommissionerFacts bits 0
    (KR.Act_010513.Art_176.decree206SellingOwner f, KR.Act_010513.Art_176.Alt.decree206SellingOwner f)

#eval printReport report_decree206SellingOwner

private def report_decree206RelatedCompany : Report :=
  compareBodies "decree206RelatedCompany"
    ["f.directorOfIssuerOfOfferedOrSoldSecurity", "f.securityBeingSold", "f.ownerOfSecurityBeingSold", "f.transferredUnderUnderwritingContract", "f.transferorUnderUnderwritingContract", "f.companyOrDirectorOfCompany", "f.issuerToCompany.ownsOverThirtyPercent", "f.issuerToCompany.ownsOverTenPercent", "f.issuerToCompany.relationUnderArticle2Item5", "f.companyToIssuer.ownsOverThirtyPercent", "f.companyToIssuer.ownsOverTenPercent", "f.companyToIssuer.relationUnderArticle2Item5", "f.designatedByIssuerOrOwnerOfOfferedOrSoldSecurity", "f.designatedForStabilizationCommission", "f.notifiedFscInAdvance", "f.notifiedExchangeInAdvance"]
    [] [] fun bits _nums =>
    let f := decodeCommissionerFacts bits 0
    (KR.Act_010513.Art_176.decree206RelatedCompany f, KR.Act_010513.Art_176.Alt.decree206RelatedCompany f)

#eval printReport report_decree206RelatedCompany

private def report_decree206DesignatedCommissioner : Report :=
  compareBodies "decree206DesignatedCommissioner"
    ["f.directorOfIssuerOfOfferedOrSoldSecurity", "f.securityBeingSold", "f.ownerOfSecurityBeingSold", "f.transferredUnderUnderwritingContract", "f.transferorUnderUnderwritingContract", "f.companyOrDirectorOfCompany", "f.issuerToCompany.ownsOverThirtyPercent", "f.issuerToCompany.ownsOverTenPercent", "f.issuerToCompany.relationUnderArticle2Item5", "f.companyToIssuer.ownsOverThirtyPercent", "f.companyToIssuer.ownsOverTenPercent", "f.companyToIssuer.relationUnderArticle2Item5", "f.designatedByIssuerOrOwnerOfOfferedOrSoldSecurity", "f.designatedForStabilizationCommission", "f.notifiedFscInAdvance", "f.notifiedExchangeInAdvance"]
    [] [] fun bits _nums =>
    let f := decodeCommissionerFacts bits 0
    (KR.Act_010513.Art_176.decree206DesignatedCommissioner f, KR.Act_010513.Art_176.Alt.decree206DesignatedCommissioner f)

#eval printReport report_decree206DesignatedCommissioner

private def report_decree206Commissioner : Report :=
  compareBodies "decree206Commissioner"
    ["f.directorOfIssuerOfOfferedOrSoldSecurity", "f.securityBeingSold", "f.ownerOfSecurityBeingSold", "f.transferredUnderUnderwritingContract", "f.transferorUnderUnderwritingContract", "f.companyOrDirectorOfCompany", "f.issuerToCompany.ownsOverThirtyPercent", "f.issuerToCompany.ownsOverTenPercent", "f.issuerToCompany.relationUnderArticle2Item5", "f.companyToIssuer.ownsOverThirtyPercent", "f.companyToIssuer.ownsOverTenPercent", "f.companyToIssuer.relationUnderArticle2Item5", "f.designatedByIssuerOrOwnerOfOfferedOrSoldSecurity", "f.designatedForStabilizationCommission", "f.notifiedFscInAdvance", "f.notifiedExchangeInAdvance"]
    [] [] fun bits _nums =>
    let f := decodeCommissionerFacts bits 0
    (KR.Act_010513.Art_176.decree206Commissioner f, KR.Act_010513.Art_176.Alt.decree206Commissioner f)

#eval printReport report_decree206Commissioner

private def report_stabilizationTradeMethod : Report :=
  compareBodies "stabilizationTradeMethod"
    ["f.dealer.investmentDealer", "f.dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "f.dealer.filedUnderArticle119ParagraphOne", "f.dealer.filingStatesStabilization", "f.dealer.filingStatesMarketMaking", "f.dealer.underwritingContractStatesStabilization", "f.dealer.underwritingContractStatesMarketMaking", "f.documents.prospectusStatesOperationAllowed", "f.documents.prospectusNamesMarket", "f.documents.contractStatesOperationAllowed", "f.documents.contractNamesMarket", "f.documents.venueNamedInProspectus", "f.documents.venueNamedInContract", "f.prices.purchaseOfStabilizationSecurity", "f.prices.onOpeningDay", "f.prices.firstStabilization", "f.prices.withinFirstPriceCap", "f.prices.withinOwnOpeningPriceCap", "f.prices.withinLaterDayPriceCap", "f.withinStabilizationTiming", "f.tradeToStabilizeSecurityPrice", "f.purposeFacilitateOfferingOrSale"]
    [] [] fun bits _nums =>
    let f := decodeStabilizationTradeFacts bits 0
    (KR.Act_010513.Art_176.stabilizationTradeMethod f, KR.Act_010513.Art_176.Alt.stabilizationTradeMethod f)

#eval printReport report_stabilizationTradeMethod

private def report_stabilizationException : Report :=
  compareBodies "stabilizationException"
    ["f.dealer.investmentDealer", "f.dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "f.dealer.filedUnderArticle119ParagraphOne", "f.dealer.filingStatesStabilization", "f.dealer.filingStatesMarketMaking", "f.dealer.underwritingContractStatesStabilization", "f.dealer.underwritingContractStatesMarketMaking", "f.documents.prospectusStatesOperationAllowed", "f.documents.prospectusNamesMarket", "f.documents.contractStatesOperationAllowed", "f.documents.contractNamesMarket", "f.documents.venueNamedInProspectus", "f.documents.venueNamedInContract", "f.prices.purchaseOfStabilizationSecurity", "f.prices.onOpeningDay", "f.prices.firstStabilization", "f.prices.withinFirstPriceCap", "f.prices.withinOwnOpeningPriceCap", "f.prices.withinLaterDayPriceCap", "f.withinStabilizationTiming", "f.tradeToStabilizeSecurityPrice", "f.purposeFacilitateOfferingOrSale"]
    [] [] fun bits _nums =>
    let f := decodeStabilizationTradeFacts bits 0
    (KR.Act_010513.Art_176.stabilizationException f, KR.Act_010513.Art_176.Alt.stabilizationException f)

#eval printReport report_stabilizationException

private def report_marketMakingTradeMethod : Report :=
  compareBodies "marketMakingTradeMethod"
    ["f.dealer.investmentDealer", "f.dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "f.dealer.filedUnderArticle119ParagraphOne", "f.dealer.filingStatesStabilization", "f.dealer.filingStatesMarketMaking", "f.dealer.underwritingContractStatesStabilization", "f.dealer.underwritingContractStatesMarketMaking", "f.documents.prospectusStatesOperationAllowed", "f.documents.prospectusNamesMarket", "f.documents.contractStatesOperationAllowed", "f.documents.contractNamesMarket", "f.documents.venueNamedInProspectus", "f.documents.venueNamedInContract", "f.notice.dealerName", "f.notice.jointWithAnotherDealer", "f.notice.otherDealerName", "f.notice.securityName", "f.notice.openingDayAndTime", "f.notice.marketMakingPeriod", "f.notice.marketName", "f.notice.submittedInAdvanceToFsc", "f.notice.submittedInAdvanceToExchange", "f.withinMarketMakingTiming", "f.tradeToCreateSupplyAndDemandOfOfferedOrSoldSecurity", "f.withinMarketMakingPriceRule"]
    [] [] fun bits _nums =>
    let f := decodeMarketMakingTradeFacts bits 0
    (KR.Act_010513.Art_176.marketMakingTradeMethod f, KR.Act_010513.Art_176.Alt.marketMakingTradeMethod f)

#eval printReport report_marketMakingTradeMethod

private def report_marketMakingException : Report :=
  compareBodies "marketMakingException"
    ["f.dealer.investmentDealer", "f.dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "f.dealer.filedUnderArticle119ParagraphOne", "f.dealer.filingStatesStabilization", "f.dealer.filingStatesMarketMaking", "f.dealer.underwritingContractStatesStabilization", "f.dealer.underwritingContractStatesMarketMaking", "f.documents.prospectusStatesOperationAllowed", "f.documents.prospectusNamesMarket", "f.documents.contractStatesOperationAllowed", "f.documents.contractNamesMarket", "f.documents.venueNamedInProspectus", "f.documents.venueNamedInContract", "f.notice.dealerName", "f.notice.jointWithAnotherDealer", "f.notice.otherDealerName", "f.notice.securityName", "f.notice.openingDayAndTime", "f.notice.marketMakingPeriod", "f.notice.marketName", "f.notice.submittedInAdvanceToFsc", "f.notice.submittedInAdvanceToExchange", "f.withinMarketMakingTiming", "f.tradeToCreateSupplyAndDemandOfOfferedOrSoldSecurity", "f.withinMarketMakingPriceRule"]
    [] [] fun bits _nums =>
    let f := decodeMarketMakingTradeFacts bits 0
    (KR.Act_010513.Art_176.marketMakingException f, KR.Act_010513.Art_176.Alt.marketMakingException f)

#eval printReport report_marketMakingException

private def report_stabilizationCommissionException : Report :=
  compareBodies "stabilizationCommissionException"
    ["f.dealer.investmentDealer", "f.dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "f.dealer.filedUnderArticle119ParagraphOne", "f.dealer.filingStatesStabilization", "f.dealer.filingStatesMarketMaking", "f.dealer.underwritingContractStatesStabilization", "f.dealer.underwritingContractStatesMarketMaking", "f.commissioner.directorOfIssuerOfOfferedOrSoldSecurity", "f.commissioner.securityBeingSold", "f.commissioner.ownerOfSecurityBeingSold", "f.commissioner.transferredUnderUnderwritingContract", "f.commissioner.transferorUnderUnderwritingContract", "f.commissioner.companyOrDirectorOfCompany", "f.commissioner.issuerToCompany.ownsOverThirtyPercent", "f.commissioner.issuerToCompany.ownsOverTenPercent", "f.commissioner.issuerToCompany.relationUnderArticle2Item5", "f.commissioner.companyToIssuer.ownsOverThirtyPercent", "f.commissioner.companyToIssuer.ownsOverTenPercent", "f.commissioner.companyToIssuer.relationUnderArticle2Item5", "f.commissioner.designatedByIssuerOrOwnerOfOfferedOrSoldSecurity", "f.commissioner.designatedForStabilizationCommission", "f.commissioner.notifiedFscInAdvance", "f.commissioner.notifiedExchangeInAdvance", "f.commissionerUnderwriterOfOfferedOrSoldSecurity", "f.commissionStabilizationToDealer", "f.dealerAcceptsStabilizationCommission", "f.commissionMarketMakingToDealer", "f.dealerAcceptsMarketMakingCommission"]
    [] [] fun bits _nums =>
    let f := decodeCommissionFacts bits 0
    (KR.Act_010513.Art_176.stabilizationCommissionException f, KR.Act_010513.Art_176.Alt.stabilizationCommissionException f)

#eval printReport report_stabilizationCommissionException

private def report_stabilizationAcceptanceException : Report :=
  compareBodies "stabilizationAcceptanceException"
    ["f.dealer.investmentDealer", "f.dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "f.dealer.filedUnderArticle119ParagraphOne", "f.dealer.filingStatesStabilization", "f.dealer.filingStatesMarketMaking", "f.dealer.underwritingContractStatesStabilization", "f.dealer.underwritingContractStatesMarketMaking", "f.commissioner.directorOfIssuerOfOfferedOrSoldSecurity", "f.commissioner.securityBeingSold", "f.commissioner.ownerOfSecurityBeingSold", "f.commissioner.transferredUnderUnderwritingContract", "f.commissioner.transferorUnderUnderwritingContract", "f.commissioner.companyOrDirectorOfCompany", "f.commissioner.issuerToCompany.ownsOverThirtyPercent", "f.commissioner.issuerToCompany.ownsOverTenPercent", "f.commissioner.issuerToCompany.relationUnderArticle2Item5", "f.commissioner.companyToIssuer.ownsOverThirtyPercent", "f.commissioner.companyToIssuer.ownsOverTenPercent", "f.commissioner.companyToIssuer.relationUnderArticle2Item5", "f.commissioner.designatedByIssuerOrOwnerOfOfferedOrSoldSecurity", "f.commissioner.designatedForStabilizationCommission", "f.commissioner.notifiedFscInAdvance", "f.commissioner.notifiedExchangeInAdvance", "f.commissionerUnderwriterOfOfferedOrSoldSecurity", "f.commissionStabilizationToDealer", "f.dealerAcceptsStabilizationCommission", "f.commissionMarketMakingToDealer", "f.dealerAcceptsMarketMakingCommission"]
    [] [] fun bits _nums =>
    let f := decodeCommissionFacts bits 0
    (KR.Act_010513.Art_176.stabilizationAcceptanceException f, KR.Act_010513.Art_176.Alt.stabilizationAcceptanceException f)

#eval printReport report_stabilizationAcceptanceException

private def report_marketMakingCommissionException : Report :=
  compareBodies "marketMakingCommissionException"
    ["f.dealer.investmentDealer", "f.dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "f.dealer.filedUnderArticle119ParagraphOne", "f.dealer.filingStatesStabilization", "f.dealer.filingStatesMarketMaking", "f.dealer.underwritingContractStatesStabilization", "f.dealer.underwritingContractStatesMarketMaking", "f.commissioner.directorOfIssuerOfOfferedOrSoldSecurity", "f.commissioner.securityBeingSold", "f.commissioner.ownerOfSecurityBeingSold", "f.commissioner.transferredUnderUnderwritingContract", "f.commissioner.transferorUnderUnderwritingContract", "f.commissioner.companyOrDirectorOfCompany", "f.commissioner.issuerToCompany.ownsOverThirtyPercent", "f.commissioner.issuerToCompany.ownsOverTenPercent", "f.commissioner.issuerToCompany.relationUnderArticle2Item5", "f.commissioner.companyToIssuer.ownsOverThirtyPercent", "f.commissioner.companyToIssuer.ownsOverTenPercent", "f.commissioner.companyToIssuer.relationUnderArticle2Item5", "f.commissioner.designatedByIssuerOrOwnerOfOfferedOrSoldSecurity", "f.commissioner.designatedForStabilizationCommission", "f.commissioner.notifiedFscInAdvance", "f.commissioner.notifiedExchangeInAdvance", "f.commissionerUnderwriterOfOfferedOrSoldSecurity", "f.commissionStabilizationToDealer", "f.dealerAcceptsStabilizationCommission", "f.commissionMarketMakingToDealer", "f.dealerAcceptsMarketMakingCommission"]
    [] [] fun bits _nums =>
    let f := decodeCommissionFacts bits 0
    (KR.Act_010513.Art_176.marketMakingCommissionException f, KR.Act_010513.Art_176.Alt.marketMakingCommissionException f)

#eval printReport report_marketMakingCommissionException

private def report_marketMakingAcceptanceException : Report :=
  compareBodies "marketMakingAcceptanceException"
    ["f.dealer.investmentDealer", "f.dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "f.dealer.filedUnderArticle119ParagraphOne", "f.dealer.filingStatesStabilization", "f.dealer.filingStatesMarketMaking", "f.dealer.underwritingContractStatesStabilization", "f.dealer.underwritingContractStatesMarketMaking", "f.commissioner.directorOfIssuerOfOfferedOrSoldSecurity", "f.commissioner.securityBeingSold", "f.commissioner.ownerOfSecurityBeingSold", "f.commissioner.transferredUnderUnderwritingContract", "f.commissioner.transferorUnderUnderwritingContract", "f.commissioner.companyOrDirectorOfCompany", "f.commissioner.issuerToCompany.ownsOverThirtyPercent", "f.commissioner.issuerToCompany.ownsOverTenPercent", "f.commissioner.issuerToCompany.relationUnderArticle2Item5", "f.commissioner.companyToIssuer.ownsOverThirtyPercent", "f.commissioner.companyToIssuer.ownsOverTenPercent", "f.commissioner.companyToIssuer.relationUnderArticle2Item5", "f.commissioner.designatedByIssuerOrOwnerOfOfferedOrSoldSecurity", "f.commissioner.designatedForStabilizationCommission", "f.commissioner.notifiedFscInAdvance", "f.commissioner.notifiedExchangeInAdvance", "f.commissionerUnderwriterOfOfferedOrSoldSecurity", "f.commissionStabilizationToDealer", "f.dealerAcceptsStabilizationCommission", "f.commissionMarketMakingToDealer", "f.dealerAcceptsMarketMakingCommission"]
    [] [] fun bits _nums =>
    let f := decodeCommissionFacts bits 0
    (KR.Act_010513.Art_176.marketMakingAcceptanceException f, KR.Act_010513.Art_176.Alt.marketMakingAcceptanceException f)

#eval printReport report_marketMakingAcceptanceException

private def report_paragraphThreeException : Report :=
  compareBodies "paragraphThreeException"
    ["f.listedSecurityOrExchangeDerivative", "f.purposeFixPrice", "f.purposeStabilizePrice", "f.seriesOfTrades", "f.entrustSeriesOfTrades", "f.acceptEntrustmentOfSeries", "f.stabilization.dealer.investmentDealer", "f.stabilization.dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "f.stabilization.dealer.filedUnderArticle119ParagraphOne", "f.stabilization.dealer.filingStatesStabilization", "f.stabilization.dealer.filingStatesMarketMaking", "f.stabilization.dealer.underwritingContractStatesStabilization", "f.stabilization.dealer.underwritingContractStatesMarketMaking", "f.stabilization.documents.prospectusStatesOperationAllowed", "f.stabilization.documents.prospectusNamesMarket", "f.stabilization.documents.contractStatesOperationAllowed", "f.stabilization.documents.contractNamesMarket", "f.stabilization.documents.venueNamedInProspectus", "f.stabilization.documents.venueNamedInContract", "f.stabilization.prices.purchaseOfStabilizationSecurity", "f.stabilization.prices.onOpeningDay", "f.stabilization.prices.firstStabilization", "f.stabilization.prices.withinFirstPriceCap", "f.stabilization.prices.withinOwnOpeningPriceCap", "f.stabilization.prices.withinLaterDayPriceCap", "f.stabilization.withinStabilizationTiming", "f.stabilization.tradeToStabilizeSecurityPrice", "f.stabilization.purposeFacilitateOfferingOrSale", "f.marketMaking.dealer.investmentDealer", "f.marketMaking.dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "f.marketMaking.dealer.filedUnderArticle119ParagraphOne", "f.marketMaking.dealer.filingStatesStabilization", "f.marketMaking.dealer.filingStatesMarketMaking", "f.marketMaking.dealer.underwritingContractStatesStabilization", "f.marketMaking.dealer.underwritingContractStatesMarketMaking", "f.marketMaking.documents.prospectusStatesOperationAllowed", "f.marketMaking.documents.prospectusNamesMarket", "f.marketMaking.documents.contractStatesOperationAllowed", "f.marketMaking.documents.contractNamesMarket", "f.marketMaking.documents.venueNamedInProspectus", "f.marketMaking.documents.venueNamedInContract", "f.marketMaking.notice.dealerName", "f.marketMaking.notice.jointWithAnotherDealer", "f.marketMaking.notice.otherDealerName", "f.marketMaking.notice.securityName", "f.marketMaking.notice.openingDayAndTime", "f.marketMaking.notice.marketMakingPeriod", "f.marketMaking.notice.marketName", "f.marketMaking.notice.submittedInAdvanceToFsc", "f.marketMaking.notice.submittedInAdvanceToExchange", "f.marketMaking.withinMarketMakingTiming", "f.marketMaking.tradeToCreateSupplyAndDemandOfOfferedOrSoldSecurity", "f.marketMaking.withinMarketMakingPriceRule", "f.commission.dealer.investmentDealer", "f.commission.dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "f.commission.dealer.filedUnderArticle119ParagraphOne", "f.commission.dealer.filingStatesStabilization", "f.commission.dealer.filingStatesMarketMaking", "f.commission.dealer.underwritingContractStatesStabilization", "f.commission.dealer.underwritingContractStatesMarketMaking", "f.commission.commissioner.directorOfIssuerOfOfferedOrSoldSecurity", "f.commission.commissioner.securityBeingSold", "f.commission.commissioner.ownerOfSecurityBeingSold", "f.commission.commissioner.transferredUnderUnderwritingContract", "f.commission.commissioner.transferorUnderUnderwritingContract", "f.commission.commissioner.companyOrDirectorOfCompany", "f.commission.commissioner.issuerToCompany.ownsOverThirtyPercent", "f.commission.commissioner.issuerToCompany.ownsOverTenPercent", "f.commission.commissioner.issuerToCompany.relationUnderArticle2Item5", "f.commission.commissioner.companyToIssuer.ownsOverThirtyPercent", "f.commission.commissioner.companyToIssuer.ownsOverTenPercent", "f.commission.commissioner.companyToIssuer.relationUnderArticle2Item5", "f.commission.commissioner.designatedByIssuerOrOwnerOfOfferedOrSoldSecurity", "f.commission.commissioner.designatedForStabilizationCommission", "f.commission.commissioner.notifiedFscInAdvance", "f.commission.commissioner.notifiedExchangeInAdvance", "f.commission.commissionerUnderwriterOfOfferedOrSoldSecurity", "f.commission.commissionStabilizationToDealer", "f.commission.dealerAcceptsStabilizationCommission", "f.commission.commissionMarketMakingToDealer", "f.commission.dealerAcceptsMarketMakingCommission"]
    [] [] fun bits _nums =>
    let f := decodeParagraphThreeFacts bits 0
    (KR.Act_010513.Art_176.paragraphThreeException f, KR.Act_010513.Art_176.Alt.paragraphThreeException f)

#eval printReport report_paragraphThreeException

private def report_paragraphThreeRequirements : Report :=
  compareBodies "paragraphThreeRequirements"
    ["f.listedSecurityOrExchangeDerivative", "f.purposeFixPrice", "f.purposeStabilizePrice", "f.seriesOfTrades", "f.entrustSeriesOfTrades", "f.acceptEntrustmentOfSeries", "f.stabilization.dealer.investmentDealer", "f.stabilization.dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "f.stabilization.dealer.filedUnderArticle119ParagraphOne", "f.stabilization.dealer.filingStatesStabilization", "f.stabilization.dealer.filingStatesMarketMaking", "f.stabilization.dealer.underwritingContractStatesStabilization", "f.stabilization.dealer.underwritingContractStatesMarketMaking", "f.stabilization.documents.prospectusStatesOperationAllowed", "f.stabilization.documents.prospectusNamesMarket", "f.stabilization.documents.contractStatesOperationAllowed", "f.stabilization.documents.contractNamesMarket", "f.stabilization.documents.venueNamedInProspectus", "f.stabilization.documents.venueNamedInContract", "f.stabilization.prices.purchaseOfStabilizationSecurity", "f.stabilization.prices.onOpeningDay", "f.stabilization.prices.firstStabilization", "f.stabilization.prices.withinFirstPriceCap", "f.stabilization.prices.withinOwnOpeningPriceCap", "f.stabilization.prices.withinLaterDayPriceCap", "f.stabilization.withinStabilizationTiming", "f.stabilization.tradeToStabilizeSecurityPrice", "f.stabilization.purposeFacilitateOfferingOrSale", "f.marketMaking.dealer.investmentDealer", "f.marketMaking.dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "f.marketMaking.dealer.filedUnderArticle119ParagraphOne", "f.marketMaking.dealer.filingStatesStabilization", "f.marketMaking.dealer.filingStatesMarketMaking", "f.marketMaking.dealer.underwritingContractStatesStabilization", "f.marketMaking.dealer.underwritingContractStatesMarketMaking", "f.marketMaking.documents.prospectusStatesOperationAllowed", "f.marketMaking.documents.prospectusNamesMarket", "f.marketMaking.documents.contractStatesOperationAllowed", "f.marketMaking.documents.contractNamesMarket", "f.marketMaking.documents.venueNamedInProspectus", "f.marketMaking.documents.venueNamedInContract", "f.marketMaking.notice.dealerName", "f.marketMaking.notice.jointWithAnotherDealer", "f.marketMaking.notice.otherDealerName", "f.marketMaking.notice.securityName", "f.marketMaking.notice.openingDayAndTime", "f.marketMaking.notice.marketMakingPeriod", "f.marketMaking.notice.marketName", "f.marketMaking.notice.submittedInAdvanceToFsc", "f.marketMaking.notice.submittedInAdvanceToExchange", "f.marketMaking.withinMarketMakingTiming", "f.marketMaking.tradeToCreateSupplyAndDemandOfOfferedOrSoldSecurity", "f.marketMaking.withinMarketMakingPriceRule", "f.commission.dealer.investmentDealer", "f.commission.dealer.underwritingContractWithIssuerOrOwnerOfOfferedOrSoldSecurity", "f.commission.dealer.filedUnderArticle119ParagraphOne", "f.commission.dealer.filingStatesStabilization", "f.commission.dealer.filingStatesMarketMaking", "f.commission.dealer.underwritingContractStatesStabilization", "f.commission.dealer.underwritingContractStatesMarketMaking", "f.commission.commissioner.directorOfIssuerOfOfferedOrSoldSecurity", "f.commission.commissioner.securityBeingSold", "f.commission.commissioner.ownerOfSecurityBeingSold", "f.commission.commissioner.transferredUnderUnderwritingContract", "f.commission.commissioner.transferorUnderUnderwritingContract", "f.commission.commissioner.companyOrDirectorOfCompany", "f.commission.commissioner.issuerToCompany.ownsOverThirtyPercent", "f.commission.commissioner.issuerToCompany.ownsOverTenPercent", "f.commission.commissioner.issuerToCompany.relationUnderArticle2Item5", "f.commission.commissioner.companyToIssuer.ownsOverThirtyPercent", "f.commission.commissioner.companyToIssuer.ownsOverTenPercent", "f.commission.commissioner.companyToIssuer.relationUnderArticle2Item5", "f.commission.commissioner.designatedByIssuerOrOwnerOfOfferedOrSoldSecurity", "f.commission.commissioner.designatedForStabilizationCommission", "f.commission.commissioner.notifiedFscInAdvance", "f.commission.commissioner.notifiedExchangeInAdvance", "f.commission.commissionerUnderwriterOfOfferedOrSoldSecurity", "f.commission.commissionStabilizationToDealer", "f.commission.dealerAcceptsStabilizationCommission", "f.commission.commissionMarketMakingToDealer", "f.commission.dealerAcceptsMarketMakingCommission"]
    [] [] fun bits _nums =>
    let f := decodeParagraphThreeFacts bits 0
    (KR.Act_010513.Art_176.paragraphThreeRequirements f, KR.Act_010513.Art_176.Alt.paragraphThreeRequirements f)

#eval printReport report_paragraphThreeRequirements

private def report_decree206TwoComparableCase : Report :=
  compareBodies "decree206TwoComparableCase"
    ["f.securityListedOnExchange", "f.derivativeListedOnExchange", "f.underlyingOfSecurityListedOnExchange", "f.underlyingOfDerivativeListedOnExchange", "f.exchangeDeterminedDerivativeItemUnderArticle377ParagraphOneItemSix"]
    [] [] fun bits _nums =>
    let f := decodeCrossMarketScopeFacts bits 0
    (KR.Act_010513.Art_176.decree206TwoComparableCase f, KR.Act_010513.Art_176.Alt.decree206TwoComparableCase f)

#eval printReport report_decree206TwoComparableCase

private def report_paragraphFourScope : Report :=
  compareBodies "paragraphFourScope"
    ["f.securityListedOnExchange", "f.derivativeListedOnExchange", "f.underlyingOfSecurityListedOnExchange", "f.underlyingOfDerivativeListedOnExchange", "f.exchangeDeterminedDerivativeItemUnderArticle377ParagraphOneItemSix"]
    [] [] fun bits _nums =>
    let f := decodeCrossMarketScopeFacts bits 0
    (KR.Act_010513.Art_176.paragraphFourScope f, KR.Act_010513.Art_176.Alt.paragraphFourScope f)

#eval printReport report_paragraphFourScope

private def report_linkedFromConvertibleOrWarrantBond : Report :=
  compareBodies "linkedFromConvertibleOrWarrantBond"
    ["f.purposeUnjustBenefitForSelf", "f.purposeUnjustBenefitForThirdParty", "f.baseConvertibleOrWarrantBondTrade", "f.baseExchangeableBondTrade", "f.baseEquityTrade", "f.baseDerivativeLinkedSecurityTrade", "f.baseDepositaryReceiptTrade", "f.linkedToBaseConvertibleOrWarrantBond", "f.exchangeTargetOfBaseExchangeableBond", "f.linkedToBaseEquity", "f.underlyingOfBaseDerivativeLinkedSecurity", "f.basisOfBaseDepositaryReceipt", "f.targetConvertibleOrWarrantBond", "f.targetExchangeableBond", "f.targetEquity", "f.targetDerivativeLinkedSecurity", "f.targetDepositaryReceipt", "f.targetExchangeableForBaseConvertibleOrWarrantBond", "f.targetDerivativeLinkedUnderlyingIsBaseConvertibleOrWarrantBond", "f.targetDepositaryRelatedToBaseConvertibleOrWarrantBond", "f.targetExchangeableForBaseEquity", "f.targetDerivativeLinkedUnderlyingIsBaseEquity", "f.targetDepositaryRelatedToBaseEquity", "f.targetOtherEquityThanBase", "f.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDepositary", "f.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDerivativeLinked"]
    [] [] fun bits _nums =>
    let f := decodeLinkedSecurityFacts bits 0
    (KR.Act_010513.Art_176.linkedFromConvertibleOrWarrantBond f, KR.Act_010513.Art_176.Alt.linkedFromConvertibleOrWarrantBond f)

#eval printReport report_linkedFromConvertibleOrWarrantBond

private def report_linkedFromExchangeableBond : Report :=
  compareBodies "linkedFromExchangeableBond"
    ["f.purposeUnjustBenefitForSelf", "f.purposeUnjustBenefitForThirdParty", "f.baseConvertibleOrWarrantBondTrade", "f.baseExchangeableBondTrade", "f.baseEquityTrade", "f.baseDerivativeLinkedSecurityTrade", "f.baseDepositaryReceiptTrade", "f.linkedToBaseConvertibleOrWarrantBond", "f.exchangeTargetOfBaseExchangeableBond", "f.linkedToBaseEquity", "f.underlyingOfBaseDerivativeLinkedSecurity", "f.basisOfBaseDepositaryReceipt", "f.targetConvertibleOrWarrantBond", "f.targetExchangeableBond", "f.targetEquity", "f.targetDerivativeLinkedSecurity", "f.targetDepositaryReceipt", "f.targetExchangeableForBaseConvertibleOrWarrantBond", "f.targetDerivativeLinkedUnderlyingIsBaseConvertibleOrWarrantBond", "f.targetDepositaryRelatedToBaseConvertibleOrWarrantBond", "f.targetExchangeableForBaseEquity", "f.targetDerivativeLinkedUnderlyingIsBaseEquity", "f.targetDepositaryRelatedToBaseEquity", "f.targetOtherEquityThanBase", "f.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDepositary", "f.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDerivativeLinked"]
    [] [] fun bits _nums =>
    let f := decodeLinkedSecurityFacts bits 0
    (KR.Act_010513.Art_176.linkedFromExchangeableBond f, KR.Act_010513.Art_176.Alt.linkedFromExchangeableBond f)

#eval printReport report_linkedFromExchangeableBond

private def report_linkedFromEquity : Report :=
  compareBodies "linkedFromEquity"
    ["f.purposeUnjustBenefitForSelf", "f.purposeUnjustBenefitForThirdParty", "f.baseConvertibleOrWarrantBondTrade", "f.baseExchangeableBondTrade", "f.baseEquityTrade", "f.baseDerivativeLinkedSecurityTrade", "f.baseDepositaryReceiptTrade", "f.linkedToBaseConvertibleOrWarrantBond", "f.exchangeTargetOfBaseExchangeableBond", "f.linkedToBaseEquity", "f.underlyingOfBaseDerivativeLinkedSecurity", "f.basisOfBaseDepositaryReceipt", "f.targetConvertibleOrWarrantBond", "f.targetExchangeableBond", "f.targetEquity", "f.targetDerivativeLinkedSecurity", "f.targetDepositaryReceipt", "f.targetExchangeableForBaseConvertibleOrWarrantBond", "f.targetDerivativeLinkedUnderlyingIsBaseConvertibleOrWarrantBond", "f.targetDepositaryRelatedToBaseConvertibleOrWarrantBond", "f.targetExchangeableForBaseEquity", "f.targetDerivativeLinkedUnderlyingIsBaseEquity", "f.targetDepositaryRelatedToBaseEquity", "f.targetOtherEquityThanBase", "f.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDepositary", "f.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDerivativeLinked"]
    [] [] fun bits _nums =>
    let f := decodeLinkedSecurityFacts bits 0
    (KR.Act_010513.Art_176.linkedFromEquity f, KR.Act_010513.Art_176.Alt.linkedFromEquity f)

#eval printReport report_linkedFromEquity

private def report_linkedFromDerivativeLinkedSecurity : Report :=
  compareBodies "linkedFromDerivativeLinkedSecurity"
    ["f.purposeUnjustBenefitForSelf", "f.purposeUnjustBenefitForThirdParty", "f.baseConvertibleOrWarrantBondTrade", "f.baseExchangeableBondTrade", "f.baseEquityTrade", "f.baseDerivativeLinkedSecurityTrade", "f.baseDepositaryReceiptTrade", "f.linkedToBaseConvertibleOrWarrantBond", "f.exchangeTargetOfBaseExchangeableBond", "f.linkedToBaseEquity", "f.underlyingOfBaseDerivativeLinkedSecurity", "f.basisOfBaseDepositaryReceipt", "f.targetConvertibleOrWarrantBond", "f.targetExchangeableBond", "f.targetEquity", "f.targetDerivativeLinkedSecurity", "f.targetDepositaryReceipt", "f.targetExchangeableForBaseConvertibleOrWarrantBond", "f.targetDerivativeLinkedUnderlyingIsBaseConvertibleOrWarrantBond", "f.targetDepositaryRelatedToBaseConvertibleOrWarrantBond", "f.targetExchangeableForBaseEquity", "f.targetDerivativeLinkedUnderlyingIsBaseEquity", "f.targetDepositaryRelatedToBaseEquity", "f.targetOtherEquityThanBase", "f.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDepositary", "f.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDerivativeLinked"]
    [] [] fun bits _nums =>
    let f := decodeLinkedSecurityFacts bits 0
    (KR.Act_010513.Art_176.linkedFromDerivativeLinkedSecurity f, KR.Act_010513.Art_176.Alt.linkedFromDerivativeLinkedSecurity f)

#eval printReport report_linkedFromDerivativeLinkedSecurity

private def report_linkedFromDepositaryReceipt : Report :=
  compareBodies "linkedFromDepositaryReceipt"
    ["f.purposeUnjustBenefitForSelf", "f.purposeUnjustBenefitForThirdParty", "f.baseConvertibleOrWarrantBondTrade", "f.baseExchangeableBondTrade", "f.baseEquityTrade", "f.baseDerivativeLinkedSecurityTrade", "f.baseDepositaryReceiptTrade", "f.linkedToBaseConvertibleOrWarrantBond", "f.exchangeTargetOfBaseExchangeableBond", "f.linkedToBaseEquity", "f.underlyingOfBaseDerivativeLinkedSecurity", "f.basisOfBaseDepositaryReceipt", "f.targetConvertibleOrWarrantBond", "f.targetExchangeableBond", "f.targetEquity", "f.targetDerivativeLinkedSecurity", "f.targetDepositaryReceipt", "f.targetExchangeableForBaseConvertibleOrWarrantBond", "f.targetDerivativeLinkedUnderlyingIsBaseConvertibleOrWarrantBond", "f.targetDepositaryRelatedToBaseConvertibleOrWarrantBond", "f.targetExchangeableForBaseEquity", "f.targetDerivativeLinkedUnderlyingIsBaseEquity", "f.targetDepositaryRelatedToBaseEquity", "f.targetOtherEquityThanBase", "f.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDepositary", "f.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDerivativeLinked"]
    [] [] fun bits _nums =>
    let f := decodeLinkedSecurityFacts bits 0
    (KR.Act_010513.Art_176.linkedFromDepositaryReceipt f, KR.Act_010513.Art_176.Alt.linkedFromDepositaryReceipt f)

#eval printReport report_linkedFromDepositaryReceipt

private def report_decree207LinkedSecurity : Report :=
  compareBodies "decree207LinkedSecurity"
    ["f.purposeUnjustBenefitForSelf", "f.purposeUnjustBenefitForThirdParty", "f.baseConvertibleOrWarrantBondTrade", "f.baseExchangeableBondTrade", "f.baseEquityTrade", "f.baseDerivativeLinkedSecurityTrade", "f.baseDepositaryReceiptTrade", "f.linkedToBaseConvertibleOrWarrantBond", "f.exchangeTargetOfBaseExchangeableBond", "f.linkedToBaseEquity", "f.underlyingOfBaseDerivativeLinkedSecurity", "f.basisOfBaseDepositaryReceipt", "f.targetConvertibleOrWarrantBond", "f.targetExchangeableBond", "f.targetEquity", "f.targetDerivativeLinkedSecurity", "f.targetDepositaryReceipt", "f.targetExchangeableForBaseConvertibleOrWarrantBond", "f.targetDerivativeLinkedUnderlyingIsBaseConvertibleOrWarrantBond", "f.targetDepositaryRelatedToBaseConvertibleOrWarrantBond", "f.targetExchangeableForBaseEquity", "f.targetDerivativeLinkedUnderlyingIsBaseEquity", "f.targetDepositaryRelatedToBaseEquity", "f.targetOtherEquityThanBase", "f.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDepositary", "f.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDerivativeLinked"]
    [] [] fun bits _nums =>
    let f := decodeLinkedSecurityFacts bits 0
    (KR.Act_010513.Art_176.decree207LinkedSecurity f, KR.Act_010513.Art_176.Alt.decree207LinkedSecurity f)

#eval printReport report_decree207LinkedSecurity

private def report_derivativeToUnderlyingAct : Report :=
  compareBodies "derivativeToUnderlyingAct"
    ["f.purposeUnjustBenefitForSelf", "f.purposeUnjustBenefitForThirdParty", "f.derivativeTradeOrOtherTransaction", "f.derivativeUnderlyingTradeOrOtherTransaction", "f.securityTradeOrOtherTransaction", "f.securityUnderlyingTradeOrOtherTransaction", "f.changedOrFixedPriceOfDerivativeUnderlying", "f.changedOrFixedPriceOfDerivative", "f.changedOrFixedPriceOfLinkedSecurity", "f.changedOrFixedPriceOfLinkedSecurityUnderlying", "f.changedOrFixedPriceOfSecurity", "f.changedOrFixedPriceOfOtherDerivative", "f.otherDerivativeHasSameUnderlying", "f.otherDerivativeHasSimilarUnderlying", "f.linked.purposeUnjustBenefitForSelf", "f.linked.purposeUnjustBenefitForThirdParty", "f.linked.baseConvertibleOrWarrantBondTrade", "f.linked.baseExchangeableBondTrade", "f.linked.baseEquityTrade", "f.linked.baseDerivativeLinkedSecurityTrade", "f.linked.baseDepositaryReceiptTrade", "f.linked.linkedToBaseConvertibleOrWarrantBond", "f.linked.exchangeTargetOfBaseExchangeableBond", "f.linked.linkedToBaseEquity", "f.linked.underlyingOfBaseDerivativeLinkedSecurity", "f.linked.basisOfBaseDepositaryReceipt", "f.linked.targetConvertibleOrWarrantBond", "f.linked.targetExchangeableBond", "f.linked.targetEquity", "f.linked.targetDerivativeLinkedSecurity", "f.linked.targetDepositaryReceipt", "f.linked.targetExchangeableForBaseConvertibleOrWarrantBond", "f.linked.targetDerivativeLinkedUnderlyingIsBaseConvertibleOrWarrantBond", "f.linked.targetDepositaryRelatedToBaseConvertibleOrWarrantBond", "f.linked.targetExchangeableForBaseEquity", "f.linked.targetDerivativeLinkedUnderlyingIsBaseEquity", "f.linked.targetDepositaryRelatedToBaseEquity", "f.linked.targetOtherEquityThanBase", "f.linked.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDepositary", "f.linked.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDerivativeLinked"]
    [] [] fun bits _nums =>
    let f := decodeCrossMarketActFacts bits 0
    (KR.Act_010513.Art_176.derivativeToUnderlyingAct f, KR.Act_010513.Art_176.Alt.derivativeToUnderlyingAct f)

#eval printReport report_derivativeToUnderlyingAct

private def report_underlyingToDerivativeAct : Report :=
  compareBodies "underlyingToDerivativeAct"
    ["f.purposeUnjustBenefitForSelf", "f.purposeUnjustBenefitForThirdParty", "f.derivativeTradeOrOtherTransaction", "f.derivativeUnderlyingTradeOrOtherTransaction", "f.securityTradeOrOtherTransaction", "f.securityUnderlyingTradeOrOtherTransaction", "f.changedOrFixedPriceOfDerivativeUnderlying", "f.changedOrFixedPriceOfDerivative", "f.changedOrFixedPriceOfLinkedSecurity", "f.changedOrFixedPriceOfLinkedSecurityUnderlying", "f.changedOrFixedPriceOfSecurity", "f.changedOrFixedPriceOfOtherDerivative", "f.otherDerivativeHasSameUnderlying", "f.otherDerivativeHasSimilarUnderlying", "f.linked.purposeUnjustBenefitForSelf", "f.linked.purposeUnjustBenefitForThirdParty", "f.linked.baseConvertibleOrWarrantBondTrade", "f.linked.baseExchangeableBondTrade", "f.linked.baseEquityTrade", "f.linked.baseDerivativeLinkedSecurityTrade", "f.linked.baseDepositaryReceiptTrade", "f.linked.linkedToBaseConvertibleOrWarrantBond", "f.linked.exchangeTargetOfBaseExchangeableBond", "f.linked.linkedToBaseEquity", "f.linked.underlyingOfBaseDerivativeLinkedSecurity", "f.linked.basisOfBaseDepositaryReceipt", "f.linked.targetConvertibleOrWarrantBond", "f.linked.targetExchangeableBond", "f.linked.targetEquity", "f.linked.targetDerivativeLinkedSecurity", "f.linked.targetDepositaryReceipt", "f.linked.targetExchangeableForBaseConvertibleOrWarrantBond", "f.linked.targetDerivativeLinkedUnderlyingIsBaseConvertibleOrWarrantBond", "f.linked.targetDepositaryRelatedToBaseConvertibleOrWarrantBond", "f.linked.targetExchangeableForBaseEquity", "f.linked.targetDerivativeLinkedUnderlyingIsBaseEquity", "f.linked.targetDepositaryRelatedToBaseEquity", "f.linked.targetOtherEquityThanBase", "f.linked.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDepositary", "f.linked.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDerivativeLinked"]
    [] [] fun bits _nums =>
    let f := decodeCrossMarketActFacts bits 0
    (KR.Act_010513.Art_176.underlyingToDerivativeAct f, KR.Act_010513.Art_176.Alt.underlyingToDerivativeAct f)

#eval printReport report_underlyingToDerivativeAct

private def report_linkedSecurityAct : Report :=
  compareBodies "linkedSecurityAct"
    ["f.purposeUnjustBenefitForSelf", "f.purposeUnjustBenefitForThirdParty", "f.derivativeTradeOrOtherTransaction", "f.derivativeUnderlyingTradeOrOtherTransaction", "f.securityTradeOrOtherTransaction", "f.securityUnderlyingTradeOrOtherTransaction", "f.changedOrFixedPriceOfDerivativeUnderlying", "f.changedOrFixedPriceOfDerivative", "f.changedOrFixedPriceOfLinkedSecurity", "f.changedOrFixedPriceOfLinkedSecurityUnderlying", "f.changedOrFixedPriceOfSecurity", "f.changedOrFixedPriceOfOtherDerivative", "f.otherDerivativeHasSameUnderlying", "f.otherDerivativeHasSimilarUnderlying", "f.linked.purposeUnjustBenefitForSelf", "f.linked.purposeUnjustBenefitForThirdParty", "f.linked.baseConvertibleOrWarrantBondTrade", "f.linked.baseExchangeableBondTrade", "f.linked.baseEquityTrade", "f.linked.baseDerivativeLinkedSecurityTrade", "f.linked.baseDepositaryReceiptTrade", "f.linked.linkedToBaseConvertibleOrWarrantBond", "f.linked.exchangeTargetOfBaseExchangeableBond", "f.linked.linkedToBaseEquity", "f.linked.underlyingOfBaseDerivativeLinkedSecurity", "f.linked.basisOfBaseDepositaryReceipt", "f.linked.targetConvertibleOrWarrantBond", "f.linked.targetExchangeableBond", "f.linked.targetEquity", "f.linked.targetDerivativeLinkedSecurity", "f.linked.targetDepositaryReceipt", "f.linked.targetExchangeableForBaseConvertibleOrWarrantBond", "f.linked.targetDerivativeLinkedUnderlyingIsBaseConvertibleOrWarrantBond", "f.linked.targetDepositaryRelatedToBaseConvertibleOrWarrantBond", "f.linked.targetExchangeableForBaseEquity", "f.linked.targetDerivativeLinkedUnderlyingIsBaseEquity", "f.linked.targetDepositaryRelatedToBaseEquity", "f.linked.targetOtherEquityThanBase", "f.linked.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDepositary", "f.linked.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDerivativeLinked"]
    [] [] fun bits _nums =>
    let f := decodeCrossMarketActFacts bits 0
    (KR.Act_010513.Art_176.linkedSecurityAct f, KR.Act_010513.Art_176.Alt.linkedSecurityAct f)

#eval printReport report_linkedSecurityAct

private def report_underlyingToSecurityAct : Report :=
  compareBodies "underlyingToSecurityAct"
    ["f.purposeUnjustBenefitForSelf", "f.purposeUnjustBenefitForThirdParty", "f.derivativeTradeOrOtherTransaction", "f.derivativeUnderlyingTradeOrOtherTransaction", "f.securityTradeOrOtherTransaction", "f.securityUnderlyingTradeOrOtherTransaction", "f.changedOrFixedPriceOfDerivativeUnderlying", "f.changedOrFixedPriceOfDerivative", "f.changedOrFixedPriceOfLinkedSecurity", "f.changedOrFixedPriceOfLinkedSecurityUnderlying", "f.changedOrFixedPriceOfSecurity", "f.changedOrFixedPriceOfOtherDerivative", "f.otherDerivativeHasSameUnderlying", "f.otherDerivativeHasSimilarUnderlying", "f.linked.purposeUnjustBenefitForSelf", "f.linked.purposeUnjustBenefitForThirdParty", "f.linked.baseConvertibleOrWarrantBondTrade", "f.linked.baseExchangeableBondTrade", "f.linked.baseEquityTrade", "f.linked.baseDerivativeLinkedSecurityTrade", "f.linked.baseDepositaryReceiptTrade", "f.linked.linkedToBaseConvertibleOrWarrantBond", "f.linked.exchangeTargetOfBaseExchangeableBond", "f.linked.linkedToBaseEquity", "f.linked.underlyingOfBaseDerivativeLinkedSecurity", "f.linked.basisOfBaseDepositaryReceipt", "f.linked.targetConvertibleOrWarrantBond", "f.linked.targetExchangeableBond", "f.linked.targetEquity", "f.linked.targetDerivativeLinkedSecurity", "f.linked.targetDepositaryReceipt", "f.linked.targetExchangeableForBaseConvertibleOrWarrantBond", "f.linked.targetDerivativeLinkedUnderlyingIsBaseConvertibleOrWarrantBond", "f.linked.targetDepositaryRelatedToBaseConvertibleOrWarrantBond", "f.linked.targetExchangeableForBaseEquity", "f.linked.targetDerivativeLinkedUnderlyingIsBaseEquity", "f.linked.targetDepositaryRelatedToBaseEquity", "f.linked.targetOtherEquityThanBase", "f.linked.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDepositary", "f.linked.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDerivativeLinked"]
    [] [] fun bits _nums =>
    let f := decodeCrossMarketActFacts bits 0
    (KR.Act_010513.Art_176.underlyingToSecurityAct f, KR.Act_010513.Art_176.Alt.underlyingToSecurityAct f)

#eval printReport report_underlyingToSecurityAct

private def report_relatedDerivativeAct : Report :=
  compareBodies "relatedDerivativeAct"
    ["f.purposeUnjustBenefitForSelf", "f.purposeUnjustBenefitForThirdParty", "f.derivativeTradeOrOtherTransaction", "f.derivativeUnderlyingTradeOrOtherTransaction", "f.securityTradeOrOtherTransaction", "f.securityUnderlyingTradeOrOtherTransaction", "f.changedOrFixedPriceOfDerivativeUnderlying", "f.changedOrFixedPriceOfDerivative", "f.changedOrFixedPriceOfLinkedSecurity", "f.changedOrFixedPriceOfLinkedSecurityUnderlying", "f.changedOrFixedPriceOfSecurity", "f.changedOrFixedPriceOfOtherDerivative", "f.otherDerivativeHasSameUnderlying", "f.otherDerivativeHasSimilarUnderlying", "f.linked.purposeUnjustBenefitForSelf", "f.linked.purposeUnjustBenefitForThirdParty", "f.linked.baseConvertibleOrWarrantBondTrade", "f.linked.baseExchangeableBondTrade", "f.linked.baseEquityTrade", "f.linked.baseDerivativeLinkedSecurityTrade", "f.linked.baseDepositaryReceiptTrade", "f.linked.linkedToBaseConvertibleOrWarrantBond", "f.linked.exchangeTargetOfBaseExchangeableBond", "f.linked.linkedToBaseEquity", "f.linked.underlyingOfBaseDerivativeLinkedSecurity", "f.linked.basisOfBaseDepositaryReceipt", "f.linked.targetConvertibleOrWarrantBond", "f.linked.targetExchangeableBond", "f.linked.targetEquity", "f.linked.targetDerivativeLinkedSecurity", "f.linked.targetDepositaryReceipt", "f.linked.targetExchangeableForBaseConvertibleOrWarrantBond", "f.linked.targetDerivativeLinkedUnderlyingIsBaseConvertibleOrWarrantBond", "f.linked.targetDepositaryRelatedToBaseConvertibleOrWarrantBond", "f.linked.targetExchangeableForBaseEquity", "f.linked.targetDerivativeLinkedUnderlyingIsBaseEquity", "f.linked.targetDepositaryRelatedToBaseEquity", "f.linked.targetOtherEquityThanBase", "f.linked.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDepositary", "f.linked.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDerivativeLinked"]
    [] [] fun bits _nums =>
    let f := decodeCrossMarketActFacts bits 0
    (KR.Act_010513.Art_176.relatedDerivativeAct f, KR.Act_010513.Art_176.Alt.relatedDerivativeAct f)

#eval printReport report_relatedDerivativeAct

private def report_paragraphFourRequirements : Report :=
  compareBodies "paragraphFourRequirements"
    ["f.scope.securityListedOnExchange", "f.scope.derivativeListedOnExchange", "f.scope.underlyingOfSecurityListedOnExchange", "f.scope.underlyingOfDerivativeListedOnExchange", "f.scope.exchangeDeterminedDerivativeItemUnderArticle377ParagraphOneItemSix", "f.relatedToTradeOrOtherTransactionOfSecurityOrDerivative", "f.conduct.purposeUnjustBenefitForSelf", "f.conduct.purposeUnjustBenefitForThirdParty", "f.conduct.derivativeTradeOrOtherTransaction", "f.conduct.derivativeUnderlyingTradeOrOtherTransaction", "f.conduct.securityTradeOrOtherTransaction", "f.conduct.securityUnderlyingTradeOrOtherTransaction", "f.conduct.changedOrFixedPriceOfDerivativeUnderlying", "f.conduct.changedOrFixedPriceOfDerivative", "f.conduct.changedOrFixedPriceOfLinkedSecurity", "f.conduct.changedOrFixedPriceOfLinkedSecurityUnderlying", "f.conduct.changedOrFixedPriceOfSecurity", "f.conduct.changedOrFixedPriceOfOtherDerivative", "f.conduct.otherDerivativeHasSameUnderlying", "f.conduct.otherDerivativeHasSimilarUnderlying", "f.conduct.linked.purposeUnjustBenefitForSelf", "f.conduct.linked.purposeUnjustBenefitForThirdParty", "f.conduct.linked.baseConvertibleOrWarrantBondTrade", "f.conduct.linked.baseExchangeableBondTrade", "f.conduct.linked.baseEquityTrade", "f.conduct.linked.baseDerivativeLinkedSecurityTrade", "f.conduct.linked.baseDepositaryReceiptTrade", "f.conduct.linked.linkedToBaseConvertibleOrWarrantBond", "f.conduct.linked.exchangeTargetOfBaseExchangeableBond", "f.conduct.linked.linkedToBaseEquity", "f.conduct.linked.underlyingOfBaseDerivativeLinkedSecurity", "f.conduct.linked.basisOfBaseDepositaryReceipt", "f.conduct.linked.targetConvertibleOrWarrantBond", "f.conduct.linked.targetExchangeableBond", "f.conduct.linked.targetEquity", "f.conduct.linked.targetDerivativeLinkedSecurity", "f.conduct.linked.targetDepositaryReceipt", "f.conduct.linked.targetExchangeableForBaseConvertibleOrWarrantBond", "f.conduct.linked.targetDerivativeLinkedUnderlyingIsBaseConvertibleOrWarrantBond", "f.conduct.linked.targetDepositaryRelatedToBaseConvertibleOrWarrantBond", "f.conduct.linked.targetExchangeableForBaseEquity", "f.conduct.linked.targetDerivativeLinkedUnderlyingIsBaseEquity", "f.conduct.linked.targetDepositaryRelatedToBaseEquity", "f.conduct.linked.targetOtherEquityThanBase", "f.conduct.linked.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDepositary", "f.conduct.linked.targetExchangeableForConvertibleOrWarrantBondOrEquityOrDerivativeLinked"]
    [] [] fun bits _nums =>
    let f := decodeParagraphFourFacts bits 0
    (KR.Act_010513.Art_176.paragraphFourRequirements f, KR.Act_010513.Art_176.Alt.paragraphFourRequirements f)

#eval printReport report_paragraphFourRequirements

#eval do
  let reports : List Report := [
    report_concertedSale,
    report_concertedPurchase,
    report_washTrade,
    report_entrustedManipulativeTrade,
    report_paragraphOneRequirements,
    report_decree202Price,
    report_article176MarketPrice,
    report_inducementTrade,
    report_manipulationRumor,
    report_materialMisrepresentation,
    report_paragraphTwoRequirements,
    report_decree203FilingDealer,
    report_decree203ContractDealer,
    report_decree203Dealer,
    report_article176Dealer,
    report_operationDisclosure,
    report_operationVenue,
    report_stabilizationNoticeContents,
    report_stabilizationNoticeRequired,
    report_stabilizationNoticeCompliance,
    report_firstStabilizationPriceAllowed,
    report_sameOpeningDayLaterPriceAllowed,
    report_laterDayStabilizationPriceAllowed,
    report_openingDayPriceAllowed,
    report_stabilizationPurchaseAllowed,
    report_reportByNextDay,
    report_operationReportContents,
    report_operationReportRequired,
    report_operationReportCompliance,
    report_publicRecordCompliance,
    report_decree204Period,
    report_actStabilizationStartWithinThirtyDays,
    report_stabilizationTiming,
    report_marketMakingNoticeContents,
    report_marketMakingAdvanceNotice,
    report_marketMakingPriceAllowed,
    report_decree205Period,
    report_marketMakingTiming,
    report_holdsOverThirtyPercent,
    report_holdsOverTenPercent,
    report_decree206OwnershipRelation,
    report_decree206SellingOwner,
    report_decree206RelatedCompany,
    report_decree206DesignatedCommissioner,
    report_decree206Commissioner,
    report_stabilizationTradeMethod,
    report_stabilizationException,
    report_marketMakingTradeMethod,
    report_marketMakingException,
    report_stabilizationCommissionException,
    report_stabilizationAcceptanceException,
    report_marketMakingCommissionException,
    report_marketMakingAcceptanceException,
    report_paragraphThreeException,
    report_paragraphThreeRequirements,
    report_decree206TwoComparableCase,
    report_paragraphFourScope,
    report_linkedFromConvertibleOrWarrantBond,
    report_linkedFromExchangeableBond,
    report_linkedFromEquity,
    report_linkedFromDerivativeLinkedSecurity,
    report_linkedFromDepositaryReceipt,
    report_decree207LinkedSecurity,
    report_derivativeToUnderlyingAct,
    report_underlyingToDerivativeAct,
    report_linkedSecurityAct,
    report_underlyingToSecurityAct,
    report_relatedDerivativeAct,
    report_paragraphFourRequirements
  ]
  IO.println s!"CMP_TOTAL functions=69 compared={reports.length} skipped=0 with_diff={(reports.filter fun (r : Report) => r.diff != 0).length}"

end KR.Act_010513.Art_176.Cmp
