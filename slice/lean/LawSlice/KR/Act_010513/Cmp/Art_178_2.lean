import LawSlice.KR.Act_010513.Art_178_2
import LawSlice.KR.Act_010513.Alt.Art_178_2

namespace KR.Act_010513.Art_178_2.Cmp

-- All Boolean fields are independent; bit i is the i-th field in signature order.
private def bitAt (mask index : Nat) : Bool :=
  mask / (2 ^ index) % 2 == 1

private def decodeProductFacts (mask : Nat) : ProductFacts :=
  { listedSecurity := bitAt mask 0
    , securityIssuedByPlannedListingEntityEtcUnderArticle174Para1 := bitAt mask 1
    , exchangeTradedDerivative := bitAt mask 2
    , derivativeUnderlyingListedSecurityOrSecurityIssuedByPlannedListingEntityEtc := bitAt mask 3
    , derivativeUnderlyingExchangeTradedDerivative := bitAt mask 4 }

private def allProductFacts : List ProductFacts :=
  (List.range (2 ^ 5)).map decodeProductFacts

private def showProductFacts (x : ProductFacts) : String :=
  String.intercalate ", " [s!"listedSecurity={x.listedSecurity}",
    s!"securityIssuedByPlannedListingEntityEtcUnderArticle174Para1={x.securityIssuedByPlannedListingEntityEtcUnderArticle174Para1}",
    s!"exchangeTradedDerivative={x.exchangeTradedDerivative}",
    s!"derivativeUnderlyingListedSecurityOrSecurityIssuedByPlannedListingEntityEtc={x.derivativeUnderlyingListedSecurityOrSecurityIssuedByPlannedListingEntityEtc}",
    s!"derivativeUnderlyingExchangeTradedDerivative={x.derivativeUnderlyingExchangeTradedDerivative}"]

private def decodeInformationFacts (mask : Nat) : InformationFacts :=
  { possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := bitAt mask 0
    , possibleMaterialEffectOnTermsOfDesignatedProductTrade := bitAt mask 1
    , factUnknownToInvestors := bitAt mask 2
    , beforeDisclosureAccessibleToUnspecifiedMany := bitAt mask 3 }

private def allInformationFacts : List InformationFacts :=
  (List.range (2 ^ 4)).map decodeInformationFacts

private def showInformationFacts (x : InformationFacts) : String :=
  String.intercalate ", " [s!"possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct={x.possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct}",
    s!"possibleMaterialEffectOnTermsOfDesignatedProductTrade={x.possibleMaterialEffectOnTermsOfDesignatedProductTrade}",
    s!"factUnknownToInvestors={x.factUnknownToInvestors}",
    s!"beforeDisclosureAccessibleToUnspecifiedMany={x.beforeDisclosureAccessibleToUnspecifiedMany}"]

private def decodeActorFacts (mask : Nat) : ActorFacts :=
  { fromPersonUnderAnyItemOfArticle174 := bitAt mask 0
    , isUndisclosedMaterialInformation := bitAt mask 1
    , isUndisclosedInformation := bitAt mask 2
    , knowsThatOriginAndNature := bitAt mask 3
    , received := bitAt mask 4
    , acquiredIndirectly := bitAt mask 5
    , relatedToOwnDuties := bitAt mask 6
    , producedInformation := bitAt mask 7
    , learnedInformation := bitAt mask 8
    , learnedByHacking := bitAt mask 9
    , learnedByTheft := bitAt mask 10
    , learnedByDeception := bitAt mask 11
    , learnedByThreat := bitAt mask 12
    , learnedByOtherImproperMeans := bitAt mask 13
    , fromPersonUnderItemB := bitAt mask 14
    , fromPersonUnderItemC := bitAt mask 15 }

private def allActorFacts : List ActorFacts :=
  (List.range (2 ^ 16)).map decodeActorFacts

private def showActorFacts (x : ActorFacts) : String :=
  String.intercalate ", " [s!"fromPersonUnderAnyItemOfArticle174={x.fromPersonUnderAnyItemOfArticle174}",
    s!"isUndisclosedMaterialInformation={x.isUndisclosedMaterialInformation}",
    s!"isUndisclosedInformation={x.isUndisclosedInformation}",
    s!"knowsThatOriginAndNature={x.knowsThatOriginAndNature}",
    s!"received={x.received}",
    s!"acquiredIndirectly={x.acquiredIndirectly}",
    s!"relatedToOwnDuties={x.relatedToOwnDuties}",
    s!"producedInformation={x.producedInformation}",
    s!"learnedInformation={x.learnedInformation}",
    s!"learnedByHacking={x.learnedByHacking}",
    s!"learnedByTheft={x.learnedByTheft}",
    s!"learnedByDeception={x.learnedByDeception}",
    s!"learnedByThreat={x.learnedByThreat}",
    s!"learnedByOtherImproperMeans={x.learnedByOtherImproperMeans}",
    s!"fromPersonUnderItemB={x.fromPersonUnderItemB}",
    s!"fromPersonUnderItemC={x.fromPersonUnderItemC}"]

private def decodePriorActFacts (mask : Nat) : PriorActFacts :=
  { concludedContractForDesignatedProduct := bitAt mask 0
    , submittedApplicationForDesignatedProductTrade := bitAt mask 1
    , submittedOrderForDesignatedProductTrade := bitAt mask 2
    , submittedToInvestmentDealer := bitAt mask 3
    , submittedToInvestmentBroker := bitAt mask 4
    , actAnalogousToItemAOrBAndDesignatedByFscNotice := bitAt mask 5
    , actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation := bitAt mask 6
    , actBeforeProducingOrLearningItem2Information := bitAt mask 7
    , tradeToExerciseRightsArisingFromPriorAct := bitAt mask 8
    , tradeToFulfillObligationsArisingFromPriorAct := bitAt mask 9 }

private def allPriorActFacts : List PriorActFacts :=
  (List.range (2 ^ 10)).map decodePriorActFacts

private def showPriorActFacts (x : PriorActFacts) : String :=
  String.intercalate ", " [s!"concludedContractForDesignatedProduct={x.concludedContractForDesignatedProduct}",
    s!"submittedApplicationForDesignatedProductTrade={x.submittedApplicationForDesignatedProductTrade}",
    s!"submittedOrderForDesignatedProductTrade={x.submittedOrderForDesignatedProductTrade}",
    s!"submittedToInvestmentDealer={x.submittedToInvestmentDealer}",
    s!"submittedToInvestmentBroker={x.submittedToInvestmentBroker}",
    s!"actAnalogousToItemAOrBAndDesignatedByFscNotice={x.actAnalogousToItemAOrBAndDesignatedByFscNotice}",
    s!"actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation={x.actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation}",
    s!"actBeforeProducingOrLearningItem2Information={x.actBeforeProducingOrLearningItem2Information}",
    s!"tradeToExerciseRightsArisingFromPriorAct={x.tradeToExerciseRightsArisingFromPriorAct}",
    s!"tradeToFulfillObligationsArisingFromPriorAct={x.tradeToFulfillObligationsArisingFromPriorAct}"]

private def decodeDecreeFacts (mask : Nat) : DecreeFacts :=
  { madeTradeOfDesignatedProduct := bitAt mask 0
    , pursuantToLawOrRegulation := bitAt mask 1
    , pursuantToGovernmentCorrectionOrder := bitAt mask 2
    , pursuantToGovernmentStopOrder := bitAt mask 3
    , pursuantToSimilarGovernmentOrder := bitAt mask 4
    , unavoidableTrade := bitAt mask 5
    , noRiskToInvestorProtection := bitAt mask 6
    , noRiskToSoundTradingOrder := bitAt mask 7
    , otherCaseDesignatedByFscNotice := bitAt mask 8 }

private def allDecreeFacts : List DecreeFacts :=
  (List.range (2 ^ 9)).map decodeDecreeFacts

private def showDecreeFacts (x : DecreeFacts) : String :=
  String.intercalate ", " [s!"madeTradeOfDesignatedProduct={x.madeTradeOfDesignatedProduct}",
    s!"pursuantToLawOrRegulation={x.pursuantToLawOrRegulation}",
    s!"pursuantToGovernmentCorrectionOrder={x.pursuantToGovernmentCorrectionOrder}",
    s!"pursuantToGovernmentStopOrder={x.pursuantToGovernmentStopOrder}",
    s!"pursuantToSimilarGovernmentOrder={x.pursuantToSimilarGovernmentOrder}",
    s!"unavoidableTrade={x.unavoidableTrade}",
    s!"noRiskToInvestorProtection={x.noRiskToInvestorProtection}",
    s!"noRiskToSoundTradingOrder={x.noRiskToSoundTradingOrder}",
    s!"otherCaseDesignatedByFscNotice={x.otherCaseDesignatedByFscNotice}"]

private def decodeParagraphOneFacts (mask : Nat) : ParagraphOneFacts :=
  { usesInformationInTradeOfDesignatedProduct := bitAt mask 0
    , causesAnotherToUseInformationInTradeOfDesignatedProduct := bitAt mask 1
    , noRiskToSoundMarketOrder := bitAt mask 2
    , conductFallsUnderArticle173_2Para2 := bitAt mask 3
    , conductFallsUnderArticle174 := bitAt mask 4
    , conductFallsUnderArticle178 := bitAt mask 5 }

private def allParagraphOneFacts : List ParagraphOneFacts :=
  (List.range (2 ^ 6)).map decodeParagraphOneFacts

private def showParagraphOneFacts (x : ParagraphOneFacts) : String :=
  String.intercalate ", " [s!"usesInformationInTradeOfDesignatedProduct={x.usesInformationInTradeOfDesignatedProduct}",
    s!"causesAnotherToUseInformationInTradeOfDesignatedProduct={x.causesAnotherToUseInformationInTradeOfDesignatedProduct}",
    s!"noRiskToSoundMarketOrder={x.noRiskToSoundMarketOrder}",
    s!"conductFallsUnderArticle173_2Para2={x.conductFallsUnderArticle173_2Para2}",
    s!"conductFallsUnderArticle174={x.conductFallsUnderArticle174}",
    s!"conductFallsUnderArticle178={x.conductFallsUnderArticle178}"]

private def decodeOrderConductFacts (mask : Nat) : OrderConductFacts :=
  { bulkSubmittedOrders := bitAt mask 0
    , ordersHadLowExecutionLikelihood := bitAt mask 1
    , submittedOrder := bitAt mask 2
    , repeatedlyCorrectedOrCancelledThatOrder := bitAt mask 3
    , therebyUndulyAffectedMarketQuote := bitAt mask 4
    , therebyRiskOfUndulyAffectingMarketQuote := bitAt mask 5 }

private def allOrderConductFacts : List OrderConductFacts :=
  (List.range (2 ^ 6)).map decodeOrderConductFacts

private def showOrderConductFacts (x : OrderConductFacts) : String :=
  String.intercalate ", " [s!"bulkSubmittedOrders={x.bulkSubmittedOrders}",
    s!"ordersHadLowExecutionLikelihood={x.ordersHadLowExecutionLikelihood}",
    s!"submittedOrder={x.submittedOrder}",
    s!"repeatedlyCorrectedOrCancelledThatOrder={x.repeatedlyCorrectedOrCancelledThatOrder}",
    s!"therebyUndulyAffectedMarketQuote={x.therebyUndulyAffectedMarketQuote}",
    s!"therebyRiskOfUndulyAffectingMarketQuote={x.therebyRiskOfUndulyAffectingMarketQuote}"]

private def decodeFictitiousTradeFacts (mask : Nat) : FictitiousTradeFacts :=
  { purposeToTransferRights := bitAt mask 0
    , madeFictitiousTrade := bitAt mask 1
    , therebyUndulyAffectedMarketQuote := bitAt mask 2
    , therebyRiskOfUndulyAffectingMarketQuote := bitAt mask 3 }

private def allFictitiousTradeFacts : List FictitiousTradeFacts :=
  (List.range (2 ^ 4)).map decodeFictitiousTradeFacts

private def showFictitiousTradeFacts (x : FictitiousTradeFacts) : String :=
  String.intercalate ", " [s!"purposeToTransferRights={x.purposeToTransferRights}",
    s!"madeFictitiousTrade={x.madeFictitiousTrade}",
    s!"therebyUndulyAffectedMarketQuote={x.therebyUndulyAffectedMarketQuote}",
    s!"therebyRiskOfUndulyAffectingMarketQuote={x.therebyRiskOfUndulyAffectingMarketQuote}"]

private def decodeConcertedTradeFacts (mask : Nat) : ConcertedTradeFacts :=
  { purposeToTransferProfitOrLoss := bitAt mask 0
    , purposeToAvoidTax := bitAt mask 1
    , agreedInAdvanceWithOtherToBuySameListedSecurityOrExchangeTradedDerivative := bitAt mask 2
    , agreedSameTimeAsOwnTrade := bitAt mask 3
    , agreedSamePriceAsOwnTrade := bitAt mask 4
    , agreedSameContractedFigureAsOwnTrade := bitAt mask 5
    , madeOwnTradeAfterAgreement := bitAt mask 6
    , therebyUndulyAffectedMarketQuote := bitAt mask 7
    , therebyRiskOfUndulyAffectingMarketQuote := bitAt mask 8 }

private def allConcertedTradeFacts : List ConcertedTradeFacts :=
  (List.range (2 ^ 9)).map decodeConcertedTradeFacts

private def showConcertedTradeFacts (x : ConcertedTradeFacts) : String :=
  String.intercalate ", " [s!"purposeToTransferProfitOrLoss={x.purposeToTransferProfitOrLoss}",
    s!"purposeToAvoidTax={x.purposeToAvoidTax}",
    s!"agreedInAdvanceWithOtherToBuySameListedSecurityOrExchangeTradedDerivative={x.agreedInAdvanceWithOtherToBuySameListedSecurityOrExchangeTradedDerivative}",
    s!"agreedSameTimeAsOwnTrade={x.agreedSameTimeAsOwnTrade}",
    s!"agreedSamePriceAsOwnTrade={x.agreedSamePriceAsOwnTrade}",
    s!"agreedSameContractedFigureAsOwnTrade={x.agreedSameContractedFigureAsOwnTrade}",
    s!"madeOwnTradeAfterAgreement={x.madeOwnTradeAfterAgreement}",
    s!"therebyUndulyAffectedMarketQuote={x.therebyUndulyAffectedMarketQuote}",
    s!"therebyRiskOfUndulyAffectingMarketQuote={x.therebyRiskOfUndulyAffectingMarketQuote}"]

private def decodeRumorConductFacts (mask : Nat) : RumorConductFacts :=
  { spreadRumor := bitAt mask 0
    , devisedFalseScheme := bitAt mask 1
    , similarConduct := bitAt mask 2
    , therebyCausedWrongJudgmentOfOthersAboutSupplyDemandOrPrice := bitAt mask 3
    , therebyCausedMisunderstandingOfOthersAboutSupplyDemandOrPrice := bitAt mask 4
    , therebyRiskOfDistortingPrice := bitAt mask 5 }

private def allRumorConductFacts : List RumorConductFacts :=
  (List.range (2 ^ 6)).map decodeRumorConductFacts

private def showRumorConductFacts (x : RumorConductFacts) : String :=
  String.intercalate ", " [s!"spreadRumor={x.spreadRumor}",
    s!"devisedFalseScheme={x.devisedFalseScheme}",
    s!"similarConduct={x.similarConduct}",
    s!"therebyCausedWrongJudgmentOfOthersAboutSupplyDemandOrPrice={x.therebyCausedWrongJudgmentOfOthersAboutSupplyDemandOrPrice}",
    s!"therebyCausedMisunderstandingOfOthersAboutSupplyDemandOrPrice={x.therebyCausedMisunderstandingOfOthersAboutSupplyDemandOrPrice}",
    s!"therebyRiskOfDistortingPrice={x.therebyRiskOfDistortingPrice}"]

private def decodeParagraphTwoFacts (mask : Nat) : ParagraphTwoFacts :=
  { relatedToTradeOfListedSecurityOrExchangeTradedDerivative := bitAt mask 0
    , conductFallsUnderArticle176 := bitAt mask 1
    , conductFallsUnderArticle178 := bitAt mask 2 }

private def allParagraphTwoFacts : List ParagraphTwoFacts :=
  (List.range (2 ^ 3)).map decodeParagraphTwoFacts

private def showParagraphTwoFacts (x : ParagraphTwoFacts) : String :=
  String.intercalate ", " [s!"relatedToTradeOfListedSecurityOrExchangeTradedDerivative={x.relatedToTradeOfListedSecurityOrExchangeTradedDerivative}",
    s!"conductFallsUnderArticle176={x.conductFallsUnderArticle176}",
    s!"conductFallsUnderArticle178={x.conductFallsUnderArticle178}"]

-- Both uniform baselines, with every single flip and every pair of distinct flips.
-- A pair can span separate structure arguments.
private def sampleMasks (n : Nat) : List Nat :=
  let singles := (List.range n).map fun i => 2 ^ i
  let pairs := (List.range n).flatMap fun i =>
    ((List.range n).filter fun j => decide (i < j)).map fun j => 2 ^ i + 2 ^ j
  let flips := [0] ++ singles ++ pairs
  let full := 2 ^ n - 1
  flips ++ flips.map (fun m => full - m)

private structure Result where
  inputs : Nat
  diff : Nat
  examples : List String

private def report (name : String) (exhaustive : Bool) (r : Result) : IO Unit := do
  IO.println s!"CMP {name} inputs={r.inputs} diff={r.diff} exhaustive={exhaustive}"
  for exampleLine in r.examples do
    IO.println s!"DIFF {name} {exampleLine}"

private def result_designatedProduct : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allProductFacts do
    let a := KR.Act_010513.Art_178_2.designatedProduct f
    let b := KR.Act_010513.Art_178_2.Alt.designatedProduct f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showProductFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "designatedProduct" true result_designatedProduct

private def result_paragraphTwoProduct : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allProductFacts do
    let a := KR.Act_010513.Art_178_2.paragraphTwoProduct f
    let b := KR.Act_010513.Art_178_2.Alt.paragraphTwoProduct f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showProductFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "paragraphTwoProduct" true result_paragraphTwoProduct

private def result_informationMateriality : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allInformationFacts do
    let a := KR.Act_010513.Art_178_2.informationMateriality f
    let b := KR.Act_010513.Art_178_2.Alt.informationMateriality f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showInformationFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "informationMateriality" true result_informationMateriality

private def result_informationNonpublic : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allInformationFacts do
    let a := KR.Act_010513.Art_178_2.informationNonpublic f
    let b := KR.Act_010513.Art_178_2.Alt.informationNonpublic f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showInformationFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "informationNonpublic" true result_informationNonpublic

private def result_eligibleInformation : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allInformationFacts do
    let a := KR.Act_010513.Art_178_2.eligibleInformation f
    let b := KR.Act_010513.Art_178_2.Alt.eligibleInformation f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showInformationFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "eligibleInformation" true result_eligibleInformation

private def result_actorItemA : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allActorFacts do
    let a := KR.Act_010513.Art_178_2.actorItemA f
    let b := KR.Act_010513.Art_178_2.Alt.actorItemA f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showActorFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "actorItemA" true result_actorItemA

private def result_actorItemB : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for mask in sampleMasks 20 do
    let f := decodeActorFacts mask
    let info := decodeInformationFacts (mask / (2 ^ 16))
    let a := KR.Act_010513.Art_178_2.actorItemB f info
    let b := KR.Act_010513.Art_178_2.Alt.actorItemB f info
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showActorFacts f}) info=({showInformationFacts info})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "actorItemB" false result_actorItemB

private def result_actorItemC : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for mask in sampleMasks 20 do
    let f := decodeActorFacts mask
    let info := decodeInformationFacts (mask / (2 ^ 16))
    let a := KR.Act_010513.Art_178_2.actorItemC f info
    let b := KR.Act_010513.Art_178_2.Alt.actorItemC f info
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showActorFacts f}) info=({showInformationFacts info})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "actorItemC" false result_actorItemC

private def result_actorItemD : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for mask in sampleMasks 20 do
    let f := decodeActorFacts mask
    let info := decodeInformationFacts (mask / (2 ^ 16))
    let a := KR.Act_010513.Art_178_2.actorItemD f info
    let b := KR.Act_010513.Art_178_2.Alt.actorItemD f info
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showActorFacts f}) info=({showInformationFacts info})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "actorItemD" false result_actorItemD

private def result_eligibleActor : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for mask in sampleMasks 20 do
    let f := decodeActorFacts mask
    let info := decodeInformationFacts (mask / (2 ^ 16))
    let a := KR.Act_010513.Art_178_2.eligibleActor f info
    let b := KR.Act_010513.Art_178_2.Alt.eligibleActor f info
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showActorFacts f}) info=({showInformationFacts info})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "eligibleActor" false result_eligibleActor

private def result_priorActItemA : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allPriorActFacts do
    let a := KR.Act_010513.Art_178_2.priorActItemA f
    let b := KR.Act_010513.Art_178_2.Alt.priorActItemA f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showPriorActFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "priorActItemA" true result_priorActItemA

private def result_priorActItemB : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allPriorActFacts do
    let a := KR.Act_010513.Art_178_2.priorActItemB f
    let b := KR.Act_010513.Art_178_2.Alt.priorActItemB f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showPriorActFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "priorActItemB" true result_priorActItemB

private def result_qualifyingPriorAct : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allPriorActFacts do
    let a := KR.Act_010513.Art_178_2.qualifyingPriorAct f
    let b := KR.Act_010513.Art_178_2.Alt.qualifyingPriorAct f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showPriorActFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "qualifyingPriorAct" true result_qualifyingPriorAct

private def result_decreeCaseOne : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for mask in sampleMasks 40 do
    let product := decodeProductFacts mask
    let actor := decodeActorFacts (mask / (2 ^ 5))
    let prior := decodePriorActFacts (mask / (2 ^ 21))
    let f := decodeDecreeFacts (mask / (2 ^ 31))
    let a := KR.Act_010513.Art_178_2.decreeCaseOne product actor prior f
    let b := KR.Act_010513.Art_178_2.Alt.decreeCaseOne product actor prior f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=product=({showProductFacts product}) actor=({showActorFacts actor}) prior=({showPriorActFacts prior}) f=({showDecreeFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "decreeCaseOne" false result_decreeCaseOne

private def result_decreeCaseTwo : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for mask in sampleMasks 44 do
    let product := decodeProductFacts mask
    let actor := decodeActorFacts (mask / (2 ^ 5))
    let info := decodeInformationFacts (mask / (2 ^ 21))
    let prior := decodePriorActFacts (mask / (2 ^ 25))
    let f := decodeDecreeFacts (mask / (2 ^ 35))
    let a := KR.Act_010513.Art_178_2.decreeCaseTwo product actor info prior f
    let b := KR.Act_010513.Art_178_2.Alt.decreeCaseTwo product actor info prior f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=product=({showProductFacts product}) actor=({showActorFacts actor}) info=({showInformationFacts info}) prior=({showPriorActFacts prior}) f=({showDecreeFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "decreeCaseTwo" false result_decreeCaseTwo

private def result_decreeCaseThree : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for product in allProductFacts do
    for f in allDecreeFacts do
      let a := KR.Act_010513.Art_178_2.decreeCaseThree product f
      let b := KR.Act_010513.Art_178_2.Alt.decreeCaseThree product f
      inputs := inputs + 1
      if a != b then
        diff := diff + 1
        if examples.length < 5 then
          examples := s!"A={a} B={b} input=product=({showProductFacts product}) f=({showDecreeFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "decreeCaseThree" true result_decreeCaseThree

private def result_decreeException : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for mask in sampleMasks 44 do
    let product := decodeProductFacts mask
    let actor := decodeActorFacts (mask / (2 ^ 5))
    let info := decodeInformationFacts (mask / (2 ^ 21))
    let prior := decodePriorActFacts (mask / (2 ^ 25))
    let f := decodeDecreeFacts (mask / (2 ^ 35))
    let a := KR.Act_010513.Art_178_2.decreeException product actor info prior f
    let b := KR.Act_010513.Art_178_2.Alt.decreeException product actor info prior f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=product=({showProductFacts product}) actor=({showActorFacts actor}) info=({showInformationFacts info}) prior=({showPriorActFacts prior}) f=({showDecreeFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "decreeException" false result_decreeException

private def result_paragraphOneExcluded : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for mask in sampleMasks 50 do
    let product := decodeProductFacts mask
    let actor := decodeActorFacts (mask / (2 ^ 5))
    let info := decodeInformationFacts (mask / (2 ^ 21))
    let prior := decodePriorActFacts (mask / (2 ^ 25))
    let decree := decodeDecreeFacts (mask / (2 ^ 35))
    let f := decodeParagraphOneFacts (mask / (2 ^ 44))
    let a := KR.Act_010513.Art_178_2.paragraphOneExcluded product actor info prior decree f
    let b := KR.Act_010513.Art_178_2.Alt.paragraphOneExcluded product actor info prior decree f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=product=({showProductFacts product}) actor=({showActorFacts actor}) info=({showInformationFacts info}) prior=({showPriorActFacts prior}) decree=({showDecreeFacts decree}) f=({showParagraphOneFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "paragraphOneExcluded" false result_paragraphOneExcluded

private def result_paragraphOneRequirements : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for mask in sampleMasks 50 do
    let product := decodeProductFacts mask
    let actor := decodeActorFacts (mask / (2 ^ 5))
    let info := decodeInformationFacts (mask / (2 ^ 21))
    let prior := decodePriorActFacts (mask / (2 ^ 25))
    let decree := decodeDecreeFacts (mask / (2 ^ 35))
    let f := decodeParagraphOneFacts (mask / (2 ^ 44))
    let a := KR.Act_010513.Art_178_2.paragraphOneRequirements product actor info prior decree f
    let b := KR.Act_010513.Art_178_2.Alt.paragraphOneRequirements product actor info prior decree f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=product=({showProductFacts product}) actor=({showActorFacts actor}) info=({showInformationFacts info}) prior=({showPriorActFacts prior}) decree=({showDecreeFacts decree}) f=({showParagraphOneFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "paragraphOneRequirements" false result_paragraphOneRequirements

private def result_paragraphTwoItemOne : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allOrderConductFacts do
    let a := KR.Act_010513.Art_178_2.paragraphTwoItemOne f
    let b := KR.Act_010513.Art_178_2.Alt.paragraphTwoItemOne f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showOrderConductFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "paragraphTwoItemOne" true result_paragraphTwoItemOne

private def result_paragraphTwoItemTwo : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allFictitiousTradeFacts do
    let a := KR.Act_010513.Art_178_2.paragraphTwoItemTwo f
    let b := KR.Act_010513.Art_178_2.Alt.paragraphTwoItemTwo f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showFictitiousTradeFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "paragraphTwoItemTwo" true result_paragraphTwoItemTwo

private def result_paragraphTwoItemThree : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allConcertedTradeFacts do
    let a := KR.Act_010513.Art_178_2.paragraphTwoItemThree f
    let b := KR.Act_010513.Art_178_2.Alt.paragraphTwoItemThree f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showConcertedTradeFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "paragraphTwoItemThree" true result_paragraphTwoItemThree

private def result_paragraphTwoItemFour : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allRumorConductFacts do
    let a := KR.Act_010513.Art_178_2.paragraphTwoItemFour f
    let b := KR.Act_010513.Art_178_2.Alt.paragraphTwoItemFour f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showRumorConductFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "paragraphTwoItemFour" true result_paragraphTwoItemFour

private def result_paragraphTwoRequirements : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for mask in sampleMasks 33 do
    let product := decodeProductFacts mask
    let f := decodeParagraphTwoFacts (mask / (2 ^ 5))
    let one := decodeOrderConductFacts (mask / (2 ^ 8))
    let two := decodeFictitiousTradeFacts (mask / (2 ^ 14))
    let three := decodeConcertedTradeFacts (mask / (2 ^ 18))
    let four := decodeRumorConductFacts (mask / (2 ^ 27))
    let a := KR.Act_010513.Art_178_2.paragraphTwoRequirements product f one two three four
    let b := KR.Act_010513.Art_178_2.Alt.paragraphTwoRequirements product f one two three four
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=product=({showProductFacts product}) f=({showParagraphTwoFacts f}) one=({showOrderConductFacts one}) two=({showFictitiousTradeFacts two}) three=({showConcertedTradeFacts three}) four=({showRumorConductFacts four})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "paragraphTwoRequirements" false result_paragraphTwoRequirements

private def reportTotal (rs : List Result) : IO Unit :=
  IO.println s!"CMP_TOTAL functions={rs.length} compared={rs.length} skipped=0 with_diff={(rs.filter fun r => r.diff != 0).length}"

#eval reportTotal [result_designatedProduct,
  result_paragraphTwoProduct,
  result_informationMateriality,
  result_informationNonpublic,
  result_eligibleInformation,
  result_actorItemA,
  result_actorItemB,
  result_actorItemC,
  result_actorItemD,
  result_eligibleActor,
  result_priorActItemA,
  result_priorActItemB,
  result_qualifyingPriorAct,
  result_decreeCaseOne,
  result_decreeCaseTwo,
  result_decreeCaseThree,
  result_decreeException,
  result_paragraphOneExcluded,
  result_paragraphOneRequirements,
  result_paragraphTwoItemOne,
  result_paragraphTwoItemTwo,
  result_paragraphTwoItemThree,
  result_paragraphTwoItemFour,
  result_paragraphTwoRequirements]

end KR.Act_010513.Art_178_2.Cmp

