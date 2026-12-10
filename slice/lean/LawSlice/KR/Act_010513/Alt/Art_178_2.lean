-- 나 쪽(Gemini 4 Neon, AIS)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 6묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_178_2

namespace KR.Act_010513.Art_178_2.Alt

open LawSlice
open KR.Act_010513.Art_178_2

def designatedProduct (f : ProductFacts) : Bool :=
  f.listedSecurity ||
  f.securityIssuedByPlannedListingEntityEtcUnderArticle174Para1 ||
  f.exchangeTradedDerivative ||
  f.derivativeUnderlyingListedSecurityOrSecurityIssuedByPlannedListingEntityEtc ||
  f.derivativeUnderlyingExchangeTradedDerivative

def paragraphTwoProduct (f : ProductFacts) : Bool :=
  f.listedSecurity || f.exchangeTradedDerivative

def informationMateriality (f : InformationFacts) : Bool :=
  f.possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct ||
  f.possibleMaterialEffectOnTermsOfDesignatedProductTrade

def informationNonpublic (f : InformationFacts) : Bool :=
  f.factUnknownToInvestors && f.beforeDisclosureAccessibleToUnspecifiedMany

def eligibleInformation (f : InformationFacts) : Bool :=
  informationMateriality f && informationNonpublic f

def actorItemA (f : ActorFacts) : Bool :=
  f.fromPersonUnderAnyItemOfArticle174 &&
    (f.isUndisclosedMaterialInformation || f.isUndisclosedInformation) &&
    f.knowsThatOriginAndNature &&
    (f.received || f.acquiredIndirectly)

def actorItemB (f : ActorFacts) (info : InformationFacts) : Bool :=
  f.relatedToOwnDuties &&
    eligibleInformation info &&
    (f.producedInformation || f.learnedInformation)

def actorItemC (f : ActorFacts) (info : InformationFacts) : Bool :=
  eligibleInformation info &&
    (f.learnedByHacking ||
      f.learnedByTheft ||
      f.learnedByDeception ||
      f.learnedByThreat ||
      f.learnedByOtherImproperMeans)

def actorItemD (f : ActorFacts) (info : InformationFacts) : Bool :=
  (f.fromPersonUnderItemB || f.fromPersonUnderItemC) &&
    eligibleInformation info &&
    f.knowsThatOriginAndNature &&
    (f.received || f.acquiredIndirectly)

def eligibleActor (f : ActorFacts) (info : InformationFacts) : Bool :=
  actorItemA f || actorItemB f info || actorItemC f info || actorItemD f info

def priorActItemA (f : PriorActFacts) : Bool :=
  f.concludedContractForDesignatedProduct

def priorActItemB (f : PriorActFacts) : Bool :=
  (f.submittedToInvestmentDealer || f.submittedToInvestmentBroker) &&
    (f.submittedApplicationForDesignatedProductTrade || f.submittedOrderForDesignatedProductTrade)

def qualifyingPriorAct (f : PriorActFacts) : Bool :=
  priorActItemA f ||
  priorActItemB f ||
  f.actAnalogousToItemAOrBAndDesignatedByFscNotice

def decreeCaseOne (product : ProductFacts) (actor : ActorFacts) (prior : PriorActFacts) (f : DecreeFacts) : Bool :=
  designatedProduct product &&
  actorItemA actor &&
  prior.actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation &&
  qualifyingPriorAct prior &&
  (prior.tradeToExerciseRightsArisingFromPriorAct || prior.tradeToFulfillObligationsArisingFromPriorAct) &&
  f.madeTradeOfDesignatedProduct

def decreeCaseTwo (product : ProductFacts) (actor : ActorFacts) (info : InformationFacts) (prior : PriorActFacts) (f : DecreeFacts) : Bool :=
  designatedProduct product &&
  (actorItemB actor info || actorItemC actor info || actorItemD actor info) &&
  eligibleInformation info &&
  prior.actBeforeProducingOrLearningItem2Information &&
  qualifyingPriorAct prior &&
  (prior.tradeToExerciseRightsArisingFromPriorAct || prior.tradeToFulfillObligationsArisingFromPriorAct) &&
  f.madeTradeOfDesignatedProduct

def decreeCaseThree (product : ProductFacts) (f : DecreeFacts) : Bool :=
  designatedProduct product &&
  (f.pursuantToLawOrRegulation ||
    f.pursuantToGovernmentCorrectionOrder ||
    f.pursuantToGovernmentStopOrder ||
    f.pursuantToSimilarGovernmentOrder) &&
  f.unavoidableTrade &&
  f.madeTradeOfDesignatedProduct

def decreeException (product : ProductFacts) (actor : ActorFacts) (info : InformationFacts) (prior : PriorActFacts) (f : DecreeFacts) : Bool :=
  decreeCaseOne product actor prior f ||
  decreeCaseTwo product actor info prior f ||
  decreeCaseThree product f ||
  (f.noRiskToInvestorProtection && f.noRiskToSoundTradingOrder && f.otherCaseDesignatedByFscNotice)

def paragraphOneExcluded (product : ProductFacts) (actor : ActorFacts) (info : InformationFacts) (prior : PriorActFacts) (decree : DecreeFacts) (f : ParagraphOneFacts) : Bool :=
  (decree.noRiskToInvestorProtection && f.noRiskToSoundMarketOrder &&
    decreeException product actor info prior decree) ||
  f.conductFallsUnderArticle173_2Para2 ||
  f.conductFallsUnderArticle174 ||
  f.conductFallsUnderArticle178

def paragraphOneRequirements (product : ProductFacts) (actor : ActorFacts) (info : InformationFacts) (prior : PriorActFacts) (decree : DecreeFacts) (f : ParagraphOneFacts) : Bool :=
  eligibleActor actor info &&
  eligibleInformation info &&
  designatedProduct product &&
  (f.usesInformationInTradeOfDesignatedProduct ||
    f.causesAnotherToUseInformationInTradeOfDesignatedProduct) &&
  !(paragraphOneExcluded product actor info prior decree f)

def paragraphTwoItemOne (f : OrderConductFacts) : Bool :=
  ((f.bulkSubmittedOrders && f.ordersHadLowExecutionLikelihood) ||
    (f.submittedOrder && f.repeatedlyCorrectedOrCancelledThatOrder)) &&
  (f.therebyUndulyAffectedMarketQuote || f.therebyRiskOfUndulyAffectingMarketQuote)

def paragraphTwoItemTwo (f : FictitiousTradeFacts) : Bool :=
  !f.purposeToTransferRights &&
  f.madeFictitiousTrade &&
  (f.therebyUndulyAffectedMarketQuote || f.therebyRiskOfUndulyAffectingMarketQuote)

def paragraphTwoItemThree (f : ConcertedTradeFacts) : Bool :=
  (f.purposeToTransferProfitOrLoss || f.purposeToAvoidTax) &&
  f.agreedInAdvanceWithOtherToBuySameListedSecurityOrExchangeTradedDerivative &&
  f.agreedSameTimeAsOwnTrade &&
  (f.agreedSamePriceAsOwnTrade || f.agreedSameContractedFigureAsOwnTrade) &&
  f.madeOwnTradeAfterAgreement &&
  (f.therebyUndulyAffectedMarketQuote || f.therebyRiskOfUndulyAffectingMarketQuote)

def paragraphTwoItemFour (f : RumorConductFacts) : Bool :=
  (f.spreadRumor || f.devisedFalseScheme || f.similarConduct) &&
  (f.therebyCausedWrongJudgmentOfOthersAboutSupplyDemandOrPrice ||
    f.therebyCausedMisunderstandingOfOthersAboutSupplyDemandOrPrice ||
    f.therebyRiskOfDistortingPrice)

def paragraphTwoRequirements (product : ProductFacts) (f : ParagraphTwoFacts) (one : OrderConductFacts) (two : FictitiousTradeFacts) (three : ConcertedTradeFacts) (four : RumorConductFacts) : Bool :=
  paragraphTwoProduct product &&
  f.relatedToTradeOfListedSecurityOrExchangeTradedDerivative &&
  (paragraphTwoItemOne one ||
    paragraphTwoItemTwo two ||
    paragraphTwoItemThree three ||
    paragraphTwoItemFour four) &&
  !(f.conductFallsUnderArticle176 || f.conductFallsUnderArticle178)

end KR.Act_010513.Art_178_2.Alt
