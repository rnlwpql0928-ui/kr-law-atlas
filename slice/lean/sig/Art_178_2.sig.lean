import LawSlice.Basic

namespace KR.Act_010513.Art_178_2

structure ProductFacts where
  listedSecurity : Bool
  securityIssuedByPlannedListingEntityEtcUnderArticle174Para1 : Bool
  exchangeTradedDerivative : Bool
  derivativeUnderlyingListedSecurityOrSecurityIssuedByPlannedListingEntityEtc : Bool
  derivativeUnderlyingExchangeTradedDerivative : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#178_2-1
def designatedProduct (f : ProductFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#178_2-2
def paragraphTwoProduct (f : ProductFacts) : Bool :=
  BODY

structure InformationFacts where
  possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct : Bool
  possibleMaterialEffectOnTermsOfDesignatedProductTrade : Bool
  factUnknownToInvestors : Bool
  beforeDisclosureAccessibleToUnspecifiedMany : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#178_2-1-2-1
def informationMateriality (f : InformationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#178_2-1-2-2
def informationNonpublic (f : InformationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#178_2-1-2 KR:act:010513:20261209#178_2-1-2-1 KR:act:010513:20261209#178_2-1-2-2
def eligibleInformation (f : InformationFacts) : Bool :=
  BODY

structure ActorFacts where
  fromPersonUnderAnyItemOfArticle174 : Bool
  isUndisclosedMaterialInformation : Bool
  isUndisclosedInformation : Bool
  knowsThatOriginAndNature : Bool
  received : Bool
  acquiredIndirectly : Bool
  relatedToOwnDuties : Bool
  producedInformation : Bool
  learnedInformation : Bool
  learnedByHacking : Bool
  learnedByTheft : Bool
  learnedByDeception : Bool
  learnedByThreat : Bool
  learnedByOtherImproperMeans : Bool
  fromPersonUnderItemB : Bool
  fromPersonUnderItemC : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#178_2-1-1-1
def actorItemA (f : ActorFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#178_2-1-1-2 KR:act:010513:20261209#178_2-1-2
def actorItemB (f : ActorFacts) (info : InformationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#178_2-1-1-3 KR:act:010513:20261209#178_2-1-2
def actorItemC (f : ActorFacts) (info : InformationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#178_2-1-1-4 KR:act:010513:20261209#178_2-1-2
def actorItemD (f : ActorFacts) (info : InformationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#178_2-1-1 KR:act:010513:20261209#178_2-1-1-1 KR:act:010513:20261209#178_2-1-1-2 KR:act:010513:20261209#178_2-1-1-3 KR:act:010513:20261209#178_2-1-1-4
def eligibleActor (f : ActorFacts) (info : InformationFacts) : Bool :=
  BODY

structure PriorActFacts where
  concludedContractForDesignatedProduct : Bool
  submittedApplicationForDesignatedProductTrade : Bool
  submittedOrderForDesignatedProductTrade : Bool
  submittedToInvestmentDealer : Bool
  submittedToInvestmentBroker : Bool
  actAnalogousToItemAOrBAndDesignatedByFscNotice : Bool
  actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation : Bool
  actBeforeProducingOrLearningItem2Information : Bool
  tradeToExerciseRightsArisingFromPriorAct : Bool
  tradeToFulfillObligationsArisingFromPriorAct : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#207_2-0-1-1
def priorActItemA (f : PriorActFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#207_2-0-1-2
def priorActItemB (f : PriorActFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#207_2-0-1 KR:decree:010817:20261209#207_2-0-1-1 KR:decree:010817:20261209#207_2-0-1-2 KR:decree:010817:20261209#207_2-0-1-3 KR:decree:010817:20261209#207_2-0-2
def qualifyingPriorAct (f : PriorActFacts) : Bool :=
  BODY

structure DecreeFacts where
  madeTradeOfDesignatedProduct : Bool
  pursuantToLawOrRegulation : Bool
  pursuantToGovernmentCorrectionOrder : Bool
  pursuantToGovernmentStopOrder : Bool
  pursuantToSimilarGovernmentOrder : Bool
  unavoidableTrade : Bool
  noRiskToInvestorProtection : Bool
  noRiskToSoundTradingOrder : Bool
  otherCaseDesignatedByFscNotice : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#207_2-0-1 KR:decree:010817:20261209#207_2-0-1-1 KR:decree:010817:20261209#207_2-0-1-2 KR:decree:010817:20261209#207_2-0-1-3
def decreeCaseOne (product : ProductFacts) (actor : ActorFacts) (prior : PriorActFacts) (f : DecreeFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#207_2-0-2 KR:decree:010817:20261209#207_2-0-1-1 KR:decree:010817:20261209#207_2-0-1-2 KR:decree:010817:20261209#207_2-0-1-3 KR:act:010513:20261209#178_2-1-1-2 KR:act:010513:20261209#178_2-1-1-3 KR:act:010513:20261209#178_2-1-1-4
def decreeCaseTwo (product : ProductFacts) (actor : ActorFacts) (info : InformationFacts) (prior : PriorActFacts) (f : DecreeFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#207_2-0-3
def decreeCaseThree (product : ProductFacts) (f : DecreeFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#207_2-0 KR:decree:010817:20261209#207_2-0-1 KR:decree:010817:20261209#207_2-0-2 KR:decree:010817:20261209#207_2-0-3 KR:decree:010817:20261209#207_2-0-4
def decreeException (product : ProductFacts) (actor : ActorFacts) (info : InformationFacts) (prior : PriorActFacts) (f : DecreeFacts) : Bool :=
  BODY

structure ParagraphOneFacts where
  usesInformationInTradeOfDesignatedProduct : Bool
  causesAnotherToUseInformationInTradeOfDesignatedProduct : Bool
  noRiskToSoundMarketOrder : Bool
  conductFallsUnderArticle173_2Para2 : Bool
  conductFallsUnderArticle174 : Bool
  conductFallsUnderArticle178 : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#178_2-1 KR:decree:010817:20261209#207_2-0
def paragraphOneExcluded (product : ProductFacts) (actor : ActorFacts) (info : InformationFacts) (prior : PriorActFacts) (decree : DecreeFacts) (f : ParagraphOneFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#178_2-1 KR:act:010513:20261209#178_2-1-1 KR:act:010513:20261209#178_2-1-2 KR:decree:010817:20261209#207_2-0
def paragraphOneRequirements (product : ProductFacts) (actor : ActorFacts) (info : InformationFacts) (prior : PriorActFacts) (decree : DecreeFacts) (f : ParagraphOneFacts) : Bool :=
  BODY

structure OrderConductFacts where
  bulkSubmittedOrders : Bool
  ordersHadLowExecutionLikelihood : Bool
  submittedOrder : Bool
  repeatedlyCorrectedOrCancelledThatOrder : Bool
  therebyUndulyAffectedMarketQuote : Bool
  therebyRiskOfUndulyAffectingMarketQuote : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#178_2-2-1
def paragraphTwoItemOne (f : OrderConductFacts) : Bool :=
  BODY

structure FictitiousTradeFacts where
  purposeToTransferRights : Bool
  madeFictitiousTrade : Bool
  therebyUndulyAffectedMarketQuote : Bool
  therebyRiskOfUndulyAffectingMarketQuote : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#178_2-2-2
def paragraphTwoItemTwo (f : FictitiousTradeFacts) : Bool :=
  BODY

structure ConcertedTradeFacts where
  purposeToTransferProfitOrLoss : Bool
  purposeToAvoidTax : Bool
  agreedInAdvanceWithOtherToBuySameListedSecurityOrExchangeTradedDerivative : Bool
  agreedSameTimeAsOwnTrade : Bool
  agreedSamePriceAsOwnTrade : Bool
  agreedSameContractedFigureAsOwnTrade : Bool
  madeOwnTradeAfterAgreement : Bool
  therebyUndulyAffectedMarketQuote : Bool
  therebyRiskOfUndulyAffectingMarketQuote : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#178_2-2-3
def paragraphTwoItemThree (f : ConcertedTradeFacts) : Bool :=
  BODY

structure RumorConductFacts where
  spreadRumor : Bool
  devisedFalseScheme : Bool
  similarConduct : Bool
  therebyCausedWrongJudgmentOfOthersAboutSupplyDemandOrPrice : Bool
  therebyCausedMisunderstandingOfOthersAboutSupplyDemandOrPrice : Bool
  therebyRiskOfDistortingPrice : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#178_2-2-4
def paragraphTwoItemFour (f : RumorConductFacts) : Bool :=
  BODY

structure ParagraphTwoFacts where
  relatedToTradeOfListedSecurityOrExchangeTradedDerivative : Bool
  conductFallsUnderArticle176 : Bool
  conductFallsUnderArticle178 : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#178_2-2 KR:act:010513:20261209#178_2-2-1 KR:act:010513:20261209#178_2-2-2 KR:act:010513:20261209#178_2-2-3 KR:act:010513:20261209#178_2-2-4
def paragraphTwoRequirements (product : ProductFacts) (f : ParagraphTwoFacts) (one : OrderConductFacts) (two : FictitiousTradeFacts) (three : ConcertedTradeFacts) (four : RumorConductFacts) : Bool :=
  BODY

end KR.Act_010513.Art_178_2
