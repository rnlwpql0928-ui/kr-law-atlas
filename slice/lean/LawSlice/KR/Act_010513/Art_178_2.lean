/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=178_2 block_sha256=d6425ee3ba03cdcc2bb5ca9735da07d62b327f0601e47d642e5f9c40df05e791
@source law_id=010817 mst=292487 ef_yd=20261209 article=207_2 block_sha256=86589966d1a98fb83998f39d083a3032a211ababcbbc94cec5d767f45290620f
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_178_2

structure ProductFacts where
  listedSecurity : Bool
  securityIssuedByPlannedListingEntityEtcUnderArticle174Para1 : Bool
  exchangeTradedDerivative : Bool
  derivativeUnderlyingListedSecurityOrSecurityIssuedByPlannedListingEntityEtc : Bool
  derivativeUnderlyingExchangeTradedDerivative : Bool
  deriving Inhabited

def designatedProduct (f : ProductFacts) : Bool :=
  f.listedSecurity ||
    f.securityIssuedByPlannedListingEntityEtcUnderArticle174Para1 ||
    f.exchangeTradedDerivative ||
    f.derivativeUnderlyingListedSecurityOrSecurityIssuedByPlannedListingEntityEtc ||
    f.derivativeUnderlyingExchangeTradedDerivative

example : designatedProduct { (default : ProductFacts) with listedSecurity := true } = true := by decide
example : designatedProduct { (default : ProductFacts) with securityIssuedByPlannedListingEntityEtcUnderArticle174Para1 := true } = true := by decide
example : designatedProduct { (default : ProductFacts) with exchangeTradedDerivative := true } = true := by decide
example : designatedProduct { (default : ProductFacts) with derivativeUnderlyingListedSecurityOrSecurityIssuedByPlannedListingEntityEtc := true } = true := by decide
example : designatedProduct { (default : ProductFacts) with derivativeUnderlyingExchangeTradedDerivative := true } = true := by decide
example : designatedProduct (default : ProductFacts) = false := by decide

def paragraphTwoProduct (f : ProductFacts) : Bool :=
  f.listedSecurity || f.exchangeTradedDerivative

example : paragraphTwoProduct { (default : ProductFacts) with listedSecurity := true } = true := by decide
example : paragraphTwoProduct { (default : ProductFacts) with exchangeTradedDerivative := true } = true := by decide
example : paragraphTwoProduct { (default : ProductFacts) with securityIssuedByPlannedListingEntityEtcUnderArticle174Para1 := true } = false := by decide
example : paragraphTwoProduct { (default : ProductFacts) with derivativeUnderlyingListedSecurityOrSecurityIssuedByPlannedListingEntityEtc := true } = false := by decide
example : paragraphTwoProduct { (default : ProductFacts) with derivativeUnderlyingExchangeTradedDerivative := true } = false := by decide
example : paragraphTwoProduct (default : ProductFacts) = false := by decide

structure InformationFacts where
  possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct : Bool
  possibleMaterialEffectOnTermsOfDesignatedProductTrade : Bool
  factUnknownToInvestors : Bool
  beforeDisclosureAccessibleToUnspecifiedMany : Bool
  deriving Inhabited

def informationMateriality (f : InformationFacts) : Bool :=
  f.possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct || f.possibleMaterialEffectOnTermsOfDesignatedProductTrade

example : informationMateriality { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true } = true := by decide
example : informationMateriality { (default : InformationFacts) with possibleMaterialEffectOnTermsOfDesignatedProductTrade := true } = true := by decide
example : informationMateriality (default : InformationFacts) = false := by decide

def informationNonpublic (f : InformationFacts) : Bool :=
  f.factUnknownToInvestors && f.beforeDisclosureAccessibleToUnspecifiedMany

example : informationNonpublic { (default : InformationFacts) with factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = true := by decide
example : informationNonpublic { (default : InformationFacts) with factUnknownToInvestors := true } = false := by decide
example : informationNonpublic { (default : InformationFacts) with beforeDisclosureAccessibleToUnspecifiedMany := true } = false := by decide

def eligibleInformation (f : InformationFacts) : Bool :=
  informationMateriality f && informationNonpublic f

example : eligibleInformation { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = true := by decide
example : eligibleInformation { (default : InformationFacts) with possibleMaterialEffectOnTermsOfDesignatedProductTrade := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = true := by decide
example : eligibleInformation { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true } = false := by decide
example : eligibleInformation { (default : InformationFacts) with factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = false := by decide
example : eligibleInformation { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = false := by decide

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

def actorItemA (f : ActorFacts) : Bool :=
  f.fromPersonUnderAnyItemOfArticle174 && (f.isUndisclosedMaterialInformation || f.isUndisclosedInformation) && f.knowsThatOriginAndNature &&
    (f.received || f.acquiredIndirectly)

example : actorItemA { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } = true := by decide
example : actorItemA { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedInformation := true, knowsThatOriginAndNature := true, acquiredIndirectly := true } = true := by decide
example : actorItemA { (default : ActorFacts) with isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } = false := by decide
example : actorItemA { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, knowsThatOriginAndNature := true, received := true } = false := by decide
example : actorItemA { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, received := true } = false := by decide
example : actorItemA { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true } = false := by decide

def actorItemB (f : ActorFacts) (info : InformationFacts) : Bool :=
  eligibleInformation info && f.relatedToOwnDuties && (f.producedInformation || f.learnedInformation)

example : actorItemB { (default : ActorFacts) with relatedToOwnDuties := true, producedInformation := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = true := by decide
example : actorItemB { (default : ActorFacts) with relatedToOwnDuties := true, learnedInformation := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = true := by decide
example : actorItemB { (default : ActorFacts) with producedInformation := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = false := by decide
example : actorItemB { (default : ActorFacts) with relatedToOwnDuties := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = false := by decide
example : actorItemB { (default : ActorFacts) with relatedToOwnDuties := true, producedInformation := true } (default : InformationFacts) = false := by decide

def actorItemC (f : ActorFacts) (info : InformationFacts) : Bool :=
  eligibleInformation info &&
    (f.learnedByHacking || f.learnedByTheft || f.learnedByDeception || f.learnedByThreat || f.learnedByOtherImproperMeans)

example : actorItemC { (default : ActorFacts) with learnedByHacking := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = true := by decide
example : actorItemC { (default : ActorFacts) with learnedByTheft := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = true := by decide
example : actorItemC { (default : ActorFacts) with learnedByDeception := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = true := by decide
example : actorItemC { (default : ActorFacts) with learnedByThreat := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = true := by decide
example : actorItemC { (default : ActorFacts) with learnedByOtherImproperMeans := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = true := by decide
example : actorItemC (default : ActorFacts) { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = false := by decide
example : actorItemC { (default : ActorFacts) with learnedByHacking := true } (default : InformationFacts) = false := by decide

def actorItemD (f : ActorFacts) (info : InformationFacts) : Bool :=
  eligibleInformation info && (f.fromPersonUnderItemB || f.fromPersonUnderItemC) && f.knowsThatOriginAndNature &&
    (f.received || f.acquiredIndirectly)

example : actorItemD { (default : ActorFacts) with fromPersonUnderItemB := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = true := by decide
example : actorItemD { (default : ActorFacts) with fromPersonUnderItemC := true, knowsThatOriginAndNature := true, acquiredIndirectly := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = true := by decide
example : actorItemD { (default : ActorFacts) with fromPersonUnderItemB := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = false := by decide
example : actorItemD { (default : ActorFacts) with knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = false := by decide
example : actorItemD { (default : ActorFacts) with fromPersonUnderItemB := true, knowsThatOriginAndNature := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = false := by decide
example : actorItemD { (default : ActorFacts) with fromPersonUnderItemB := true, knowsThatOriginAndNature := true, received := true } (default : InformationFacts) = false := by decide

def eligibleActor (f : ActorFacts) (info : InformationFacts) : Bool :=
  actorItemA f || actorItemB f info || actorItemC f info || actorItemD f info

example : eligibleActor { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = true := by decide
example : eligibleActor { (default : ActorFacts) with relatedToOwnDuties := true, producedInformation := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = true := by decide
example : eligibleActor { (default : ActorFacts) with learnedByHacking := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = true := by decide
example : eligibleActor { (default : ActorFacts) with fromPersonUnderItemB := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = true := by decide
example : eligibleActor (default : ActorFacts) { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } = false := by decide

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

def priorActItemA (f : PriorActFacts) : Bool :=
  f.concludedContractForDesignatedProduct

example : priorActItemA { (default : PriorActFacts) with concludedContractForDesignatedProduct := true } = true := by decide
example : priorActItemA (default : PriorActFacts) = false := by decide

def priorActItemB (f : PriorActFacts) : Bool :=
  (f.submittedApplicationForDesignatedProductTrade || f.submittedOrderForDesignatedProductTrade) && (f.submittedToInvestmentDealer || f.submittedToInvestmentBroker)

example : priorActItemB { (default : PriorActFacts) with submittedApplicationForDesignatedProductTrade := true, submittedToInvestmentDealer := true } = true := by decide
example : priorActItemB { (default : PriorActFacts) with submittedOrderForDesignatedProductTrade := true, submittedToInvestmentBroker := true } = true := by decide
example : priorActItemB { (default : PriorActFacts) with submittedApplicationForDesignatedProductTrade := true, submittedToInvestmentBroker := true } = true := by decide
example : priorActItemB { (default : PriorActFacts) with submittedOrderForDesignatedProductTrade := true, submittedToInvestmentDealer := true } = true := by decide
example : priorActItemB { (default : PriorActFacts) with submittedApplicationForDesignatedProductTrade := true } = false := by decide
example : priorActItemB { (default : PriorActFacts) with submittedToInvestmentDealer := true } = false := by decide

def qualifyingPriorAct (f : PriorActFacts) : Bool :=
  priorActItemA f || priorActItemB f || f.actAnalogousToItemAOrBAndDesignatedByFscNotice

example : qualifyingPriorAct { (default : PriorActFacts) with concludedContractForDesignatedProduct := true } = true := by decide
example : qualifyingPriorAct { (default : PriorActFacts) with submittedOrderForDesignatedProductTrade := true, submittedToInvestmentDealer := true } = true := by decide
example : qualifyingPriorAct { (default : PriorActFacts) with actAnalogousToItemAOrBAndDesignatedByFscNotice := true } = true := by decide
example : qualifyingPriorAct { (default : PriorActFacts) with submittedOrderForDesignatedProductTrade := true } = false := by decide
example : qualifyingPriorAct (default : PriorActFacts) = false := by decide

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

def decreeCaseOne (product : ProductFacts) (actor : ActorFacts) (prior : PriorActFacts) (f : DecreeFacts) : Bool :=
  actorItemA actor && designatedProduct product && f.madeTradeOfDesignatedProduct &&
    prior.actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation && qualifyingPriorAct prior &&
    (prior.tradeToExerciseRightsArisingFromPriorAct || prior.tradeToFulfillObligationsArisingFromPriorAct)

example : decreeCaseOne { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation := true, tradeToExerciseRightsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } = true := by decide
example : decreeCaseOne { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : PriorActFacts) with submittedOrderForDesignatedProductTrade := true, submittedToInvestmentDealer := true, actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation := true, tradeToFulfillObligationsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } = true := by decide
example : decreeCaseOne { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : PriorActFacts) with actAnalogousToItemAOrBAndDesignatedByFscNotice := true, actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation := true, tradeToExerciseRightsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } = true := by decide
example : decreeCaseOne { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with relatedToOwnDuties := true, producedInformation := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation := true, tradeToExerciseRightsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } = false := by decide
example : decreeCaseOne (default : ProductFacts) { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation := true, tradeToExerciseRightsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } = false := by decide
example : decreeCaseOne { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation := true, tradeToExerciseRightsArisingFromPriorAct := true } (default : DecreeFacts) = false := by decide
example : decreeCaseOne { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, tradeToExerciseRightsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } = false := by decide
example : decreeCaseOne { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : PriorActFacts) with actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation := true, tradeToExerciseRightsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } = false := by decide
example : decreeCaseOne { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } = false := by decide

def decreeCaseTwo (product : ProductFacts) (actor : ActorFacts) (info : InformationFacts) (prior : PriorActFacts) (f : DecreeFacts) : Bool :=
  (actorItemB actor info || actorItemC actor info || actorItemD actor info) &&
    designatedProduct product && f.madeTradeOfDesignatedProduct && prior.actBeforeProducingOrLearningItem2Information && qualifyingPriorAct prior &&
    (prior.tradeToExerciseRightsArisingFromPriorAct || prior.tradeToFulfillObligationsArisingFromPriorAct)

example : decreeCaseTwo { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with relatedToOwnDuties := true, producedInformation := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, actBeforeProducingOrLearningItem2Information := true, tradeToExerciseRightsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } = true := by decide
example : decreeCaseTwo { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with learnedByHacking := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } { (default : PriorActFacts) with submittedOrderForDesignatedProductTrade := true, submittedToInvestmentBroker := true, actBeforeProducingOrLearningItem2Information := true, tradeToFulfillObligationsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } = true := by decide
example : decreeCaseTwo { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderItemB := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } { (default : PriorActFacts) with actAnalogousToItemAOrBAndDesignatedByFscNotice := true, actBeforeProducingOrLearningItem2Information := true, tradeToExerciseRightsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } = true := by decide
example : decreeCaseTwo { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, actBeforeProducingOrLearningItem2Information := true, tradeToExerciseRightsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } = false := by decide
example : decreeCaseTwo (default : ProductFacts) { (default : ActorFacts) with relatedToOwnDuties := true, producedInformation := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, actBeforeProducingOrLearningItem2Information := true, tradeToExerciseRightsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } = false := by decide
example : decreeCaseTwo { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with relatedToOwnDuties := true, producedInformation := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, actBeforeProducingOrLearningItem2Information := true, tradeToExerciseRightsArisingFromPriorAct := true } (default : DecreeFacts) = false := by decide
example : decreeCaseTwo { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with relatedToOwnDuties := true, producedInformation := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation := true, tradeToExerciseRightsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } = false := by decide
example : decreeCaseTwo { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with relatedToOwnDuties := true, producedInformation := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } { (default : PriorActFacts) with actBeforeProducingOrLearningItem2Information := true, tradeToExerciseRightsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } = false := by decide
example : decreeCaseTwo { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with relatedToOwnDuties := true, producedInformation := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, actBeforeProducingOrLearningItem2Information := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } = false := by decide

def decreeCaseThree (product : ProductFacts) (f : DecreeFacts) : Bool :=
  designatedProduct product && f.madeTradeOfDesignatedProduct &&
    (f.pursuantToLawOrRegulation || f.pursuantToGovernmentCorrectionOrder || f.pursuantToGovernmentStopOrder || f.pursuantToSimilarGovernmentOrder) && f.unavoidableTrade

example : decreeCaseThree { (default : ProductFacts) with listedSecurity := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true, pursuantToLawOrRegulation := true, unavoidableTrade := true } = true := by decide
example : decreeCaseThree { (default : ProductFacts) with listedSecurity := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true, pursuantToGovernmentCorrectionOrder := true, unavoidableTrade := true } = true := by decide
example : decreeCaseThree { (default : ProductFacts) with listedSecurity := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true, pursuantToGovernmentStopOrder := true, unavoidableTrade := true } = true := by decide
example : decreeCaseThree { (default : ProductFacts) with listedSecurity := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true, pursuantToSimilarGovernmentOrder := true, unavoidableTrade := true } = true := by decide
example : decreeCaseThree { (default : ProductFacts) with listedSecurity := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true, pursuantToLawOrRegulation := true } = false := by decide
example : decreeCaseThree { (default : ProductFacts) with listedSecurity := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true, unavoidableTrade := true } = false := by decide
example : decreeCaseThree { (default : ProductFacts) with listedSecurity := true } { (default : DecreeFacts) with pursuantToLawOrRegulation := true, unavoidableTrade := true } = false := by decide
example : decreeCaseThree (default : ProductFacts) { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true, pursuantToLawOrRegulation := true, unavoidableTrade := true } = false := by decide

def decreeException (product : ProductFacts) (actor : ActorFacts) (info : InformationFacts) (prior : PriorActFacts) (f : DecreeFacts) : Bool :=
  decreeCaseOne product actor prior f || decreeCaseTwo product actor info prior f ||
    decreeCaseThree product f || (f.noRiskToInvestorProtection && f.noRiskToSoundTradingOrder && f.otherCaseDesignatedByFscNotice)

example : decreeException { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation := true, tradeToExerciseRightsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } = true := by decide
example : decreeException { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with relatedToOwnDuties := true, producedInformation := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, actBeforeProducingOrLearningItem2Information := true, tradeToExerciseRightsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } = true := by decide
example : decreeException { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true, pursuantToLawOrRegulation := true, unavoidableTrade := true } = true := by decide
example : decreeException { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) { (default : DecreeFacts) with noRiskToInvestorProtection := true, noRiskToSoundTradingOrder := true, otherCaseDesignatedByFscNotice := true } = true := by decide
example : decreeException { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) { (default : DecreeFacts) with noRiskToInvestorProtection := true, noRiskToSoundTradingOrder := true } = false := by decide
example : decreeException { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) { (default : DecreeFacts) with noRiskToInvestorProtection := true, otherCaseDesignatedByFscNotice := true } = false := by decide
example : decreeException { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) { (default : DecreeFacts) with noRiskToSoundTradingOrder := true, otherCaseDesignatedByFscNotice := true } = false := by decide
example : decreeException { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) (default : DecreeFacts) = false := by decide

structure ParagraphOneFacts where
  usesInformationInTradeOfDesignatedProduct : Bool
  causesAnotherToUseInformationInTradeOfDesignatedProduct : Bool
  noRiskToSoundMarketOrder : Bool
  conductFallsUnderArticle173_2Para2 : Bool
  conductFallsUnderArticle174 : Bool
  conductFallsUnderArticle178 : Bool
  deriving Inhabited

def paragraphOneExcluded (product : ProductFacts) (actor : ActorFacts) (info : InformationFacts) (prior : PriorActFacts) (decree : DecreeFacts) (f : ParagraphOneFacts) : Bool :=
  (decree.noRiskToInvestorProtection && f.noRiskToSoundMarketOrder && decreeException product actor info prior decree) ||
    f.conductFallsUnderArticle173_2Para2 || f.conductFallsUnderArticle174 || f.conductFallsUnderArticle178

example : paragraphOneExcluded { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation := true, tradeToExerciseRightsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true, noRiskToInvestorProtection := true } { (default : ParagraphOneFacts) with noRiskToSoundMarketOrder := true } = true := by decide
example : paragraphOneExcluded { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) { (default : DecreeFacts) with noRiskToInvestorProtection := true, noRiskToSoundTradingOrder := true, otherCaseDesignatedByFscNotice := true } { (default : ParagraphOneFacts) with noRiskToSoundMarketOrder := true } = true := by decide
example : paragraphOneExcluded { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) (default : DecreeFacts) { (default : ParagraphOneFacts) with conductFallsUnderArticle173_2Para2 := true } = true := by decide
example : paragraphOneExcluded { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) (default : DecreeFacts) { (default : ParagraphOneFacts) with conductFallsUnderArticle174 := true } = true := by decide
example : paragraphOneExcluded { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) (default : DecreeFacts) { (default : ParagraphOneFacts) with conductFallsUnderArticle178 := true } = true := by decide
example : paragraphOneExcluded { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation := true, tradeToExerciseRightsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true } { (default : ParagraphOneFacts) with noRiskToSoundMarketOrder := true } = false := by decide
example : paragraphOneExcluded { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation := true, tradeToExerciseRightsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true, noRiskToInvestorProtection := true } (default : ParagraphOneFacts) = false := by decide
example : paragraphOneExcluded { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) { (default : DecreeFacts) with noRiskToInvestorProtection := true } { (default : ParagraphOneFacts) with noRiskToSoundMarketOrder := true } = false := by decide
example : paragraphOneExcluded { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) (default : DecreeFacts) (default : ParagraphOneFacts) = false := by decide

def paragraphOneRequirements (product : ProductFacts) (actor : ActorFacts) (info : InformationFacts) (prior : PriorActFacts) (decree : DecreeFacts) (f : ParagraphOneFacts) : Bool :=
  designatedProduct product && eligibleActor actor info && eligibleInformation info &&
    (f.usesInformationInTradeOfDesignatedProduct || f.causesAnotherToUseInformationInTradeOfDesignatedProduct) && !(paragraphOneExcluded product actor info prior decree f)

example : paragraphOneRequirements { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) (default : DecreeFacts) { (default : ParagraphOneFacts) with usesInformationInTradeOfDesignatedProduct := true } = true := by decide
example : paragraphOneRequirements { (default : ProductFacts) with derivativeUnderlyingListedSecurityOrSecurityIssuedByPlannedListingEntityEtc := true } { (default : ActorFacts) with fromPersonUnderItemB := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) (default : DecreeFacts) { (default : ParagraphOneFacts) with causesAnotherToUseInformationInTradeOfDesignatedProduct := true } = true := by decide
example : paragraphOneRequirements (default : ProductFacts) { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) (default : DecreeFacts) { (default : ParagraphOneFacts) with usesInformationInTradeOfDesignatedProduct := true } = false := by decide
example : paragraphOneRequirements { (default : ProductFacts) with listedSecurity := true } (default : ActorFacts) { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) (default : DecreeFacts) { (default : ParagraphOneFacts) with usesInformationInTradeOfDesignatedProduct := true } = false := by decide
example : paragraphOneRequirements { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } (default : InformationFacts) (default : PriorActFacts) (default : DecreeFacts) { (default : ParagraphOneFacts) with usesInformationInTradeOfDesignatedProduct := true } = false := by decide
example : paragraphOneRequirements { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) (default : DecreeFacts) (default : ParagraphOneFacts) = false := by decide
example : paragraphOneRequirements { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) (default : DecreeFacts) { (default : ParagraphOneFacts) with usesInformationInTradeOfDesignatedProduct := true, conductFallsUnderArticle173_2Para2 := true } = false := by decide
example : paragraphOneRequirements { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) (default : DecreeFacts) { (default : ParagraphOneFacts) with usesInformationInTradeOfDesignatedProduct := true, conductFallsUnderArticle174 := true } = false := by decide
example : paragraphOneRequirements { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) (default : DecreeFacts) { (default : ParagraphOneFacts) with usesInformationInTradeOfDesignatedProduct := true, conductFallsUnderArticle178 := true } = false := by decide
example : paragraphOneRequirements { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, actBeforeLearningUndisclosedMaterialInformationOrArticle174Para2Or3UndisclosedInformation := true, tradeToExerciseRightsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true, noRiskToInvestorProtection := true } { (default : ParagraphOneFacts) with usesInformationInTradeOfDesignatedProduct := true, noRiskToSoundMarketOrder := true } = false := by decide
example : paragraphOneRequirements { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with relatedToOwnDuties := true, producedInformation := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } { (default : PriorActFacts) with concludedContractForDesignatedProduct := true, actBeforeProducingOrLearningItem2Information := true, tradeToFulfillObligationsArisingFromPriorAct := true } { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true, noRiskToInvestorProtection := true } { (default : ParagraphOneFacts) with usesInformationInTradeOfDesignatedProduct := true, noRiskToSoundMarketOrder := true } = false := by decide
example : paragraphOneRequirements { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) { (default : DecreeFacts) with madeTradeOfDesignatedProduct := true, pursuantToLawOrRegulation := true, unavoidableTrade := true, noRiskToInvestorProtection := true } { (default : ParagraphOneFacts) with usesInformationInTradeOfDesignatedProduct := true, noRiskToSoundMarketOrder := true } = false := by decide
example : paragraphOneRequirements { (default : ProductFacts) with listedSecurity := true } { (default : ActorFacts) with fromPersonUnderAnyItemOfArticle174 := true, isUndisclosedMaterialInformation := true, knowsThatOriginAndNature := true, received := true } { (default : InformationFacts) with possibleMaterialEffectOnDecisionWhetherToTradeDesignatedProduct := true, factUnknownToInvestors := true, beforeDisclosureAccessibleToUnspecifiedMany := true } (default : PriorActFacts) { (default : DecreeFacts) with noRiskToInvestorProtection := true, noRiskToSoundTradingOrder := true, otherCaseDesignatedByFscNotice := true } { (default : ParagraphOneFacts) with usesInformationInTradeOfDesignatedProduct := true, noRiskToSoundMarketOrder := true } = false := by decide

structure OrderConductFacts where
  bulkSubmittedOrders : Bool
  ordersHadLowExecutionLikelihood : Bool
  submittedOrder : Bool
  repeatedlyCorrectedOrCancelledThatOrder : Bool
  therebyUndulyAffectedMarketQuote : Bool
  therebyRiskOfUndulyAffectingMarketQuote : Bool
  deriving Inhabited

def paragraphTwoItemOne (f : OrderConductFacts) : Bool :=
  ((f.bulkSubmittedOrders && f.ordersHadLowExecutionLikelihood) || (f.submittedOrder && f.repeatedlyCorrectedOrCancelledThatOrder)) &&
    (f.therebyUndulyAffectedMarketQuote || f.therebyRiskOfUndulyAffectingMarketQuote)

example : paragraphTwoItemOne { (default : OrderConductFacts) with bulkSubmittedOrders := true, ordersHadLowExecutionLikelihood := true, therebyUndulyAffectedMarketQuote := true } = true := by decide
example : paragraphTwoItemOne { (default : OrderConductFacts) with submittedOrder := true, repeatedlyCorrectedOrCancelledThatOrder := true, therebyRiskOfUndulyAffectingMarketQuote := true } = true := by decide
example : paragraphTwoItemOne { (default : OrderConductFacts) with bulkSubmittedOrders := true, ordersHadLowExecutionLikelihood := true, therebyRiskOfUndulyAffectingMarketQuote := true } = true := by decide
example : paragraphTwoItemOne { (default : OrderConductFacts) with submittedOrder := true, repeatedlyCorrectedOrCancelledThatOrder := true, therebyUndulyAffectedMarketQuote := true } = true := by decide
example : paragraphTwoItemOne { (default : OrderConductFacts) with bulkSubmittedOrders := true, therebyUndulyAffectedMarketQuote := true } = false := by decide
example : paragraphTwoItemOne { (default : OrderConductFacts) with ordersHadLowExecutionLikelihood := true, therebyUndulyAffectedMarketQuote := true } = false := by decide
example : paragraphTwoItemOne { (default : OrderConductFacts) with repeatedlyCorrectedOrCancelledThatOrder := true, therebyRiskOfUndulyAffectingMarketQuote := true } = false := by decide
example : paragraphTwoItemOne { (default : OrderConductFacts) with submittedOrder := true, therebyRiskOfUndulyAffectingMarketQuote := true } = false := by decide
example : paragraphTwoItemOne { (default : OrderConductFacts) with bulkSubmittedOrders := true, ordersHadLowExecutionLikelihood := true } = false := by decide

structure FictitiousTradeFacts where
  purposeToTransferRights : Bool
  madeFictitiousTrade : Bool
  therebyUndulyAffectedMarketQuote : Bool
  therebyRiskOfUndulyAffectingMarketQuote : Bool
  deriving Inhabited

def paragraphTwoItemTwo (f : FictitiousTradeFacts) : Bool :=
  !f.purposeToTransferRights && f.madeFictitiousTrade && (f.therebyUndulyAffectedMarketQuote || f.therebyRiskOfUndulyAffectingMarketQuote)

example : paragraphTwoItemTwo { (default : FictitiousTradeFacts) with madeFictitiousTrade := true, therebyUndulyAffectedMarketQuote := true } = true := by decide
example : paragraphTwoItemTwo { (default : FictitiousTradeFacts) with madeFictitiousTrade := true, therebyRiskOfUndulyAffectingMarketQuote := true } = true := by decide
example : paragraphTwoItemTwo { (default : FictitiousTradeFacts) with purposeToTransferRights := true, madeFictitiousTrade := true, therebyUndulyAffectedMarketQuote := true } = false := by decide
example : paragraphTwoItemTwo { (default : FictitiousTradeFacts) with therebyUndulyAffectedMarketQuote := true } = false := by decide
example : paragraphTwoItemTwo { (default : FictitiousTradeFacts) with madeFictitiousTrade := true } = false := by decide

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

def paragraphTwoItemThree (f : ConcertedTradeFacts) : Bool :=
  (f.purposeToTransferProfitOrLoss || f.purposeToAvoidTax) && f.agreedInAdvanceWithOtherToBuySameListedSecurityOrExchangeTradedDerivative && f.agreedSameTimeAsOwnTrade &&
    (f.agreedSamePriceAsOwnTrade || f.agreedSameContractedFigureAsOwnTrade) && f.madeOwnTradeAfterAgreement && (f.therebyUndulyAffectedMarketQuote || f.therebyRiskOfUndulyAffectingMarketQuote)

example : paragraphTwoItemThree { (default : ConcertedTradeFacts) with purposeToTransferProfitOrLoss := true, agreedInAdvanceWithOtherToBuySameListedSecurityOrExchangeTradedDerivative := true, agreedSameTimeAsOwnTrade := true, agreedSamePriceAsOwnTrade := true, madeOwnTradeAfterAgreement := true, therebyUndulyAffectedMarketQuote := true } = true := by decide
example : paragraphTwoItemThree { (default : ConcertedTradeFacts) with purposeToAvoidTax := true, agreedInAdvanceWithOtherToBuySameListedSecurityOrExchangeTradedDerivative := true, agreedSameTimeAsOwnTrade := true, agreedSameContractedFigureAsOwnTrade := true, madeOwnTradeAfterAgreement := true, therebyRiskOfUndulyAffectingMarketQuote := true } = true := by decide
example : paragraphTwoItemThree { (default : ConcertedTradeFacts) with agreedInAdvanceWithOtherToBuySameListedSecurityOrExchangeTradedDerivative := true, agreedSameTimeAsOwnTrade := true, agreedSamePriceAsOwnTrade := true, madeOwnTradeAfterAgreement := true, therebyUndulyAffectedMarketQuote := true } = false := by decide
example : paragraphTwoItemThree { (default : ConcertedTradeFacts) with purposeToTransferProfitOrLoss := true, agreedSameTimeAsOwnTrade := true, agreedSamePriceAsOwnTrade := true, madeOwnTradeAfterAgreement := true, therebyUndulyAffectedMarketQuote := true } = false := by decide
example : paragraphTwoItemThree { (default : ConcertedTradeFacts) with purposeToTransferProfitOrLoss := true, agreedInAdvanceWithOtherToBuySameListedSecurityOrExchangeTradedDerivative := true, agreedSamePriceAsOwnTrade := true, madeOwnTradeAfterAgreement := true, therebyUndulyAffectedMarketQuote := true } = false := by decide
example : paragraphTwoItemThree { (default : ConcertedTradeFacts) with purposeToTransferProfitOrLoss := true, agreedInAdvanceWithOtherToBuySameListedSecurityOrExchangeTradedDerivative := true, agreedSameTimeAsOwnTrade := true, madeOwnTradeAfterAgreement := true, therebyUndulyAffectedMarketQuote := true } = false := by decide
example : paragraphTwoItemThree { (default : ConcertedTradeFacts) with purposeToTransferProfitOrLoss := true, agreedInAdvanceWithOtherToBuySameListedSecurityOrExchangeTradedDerivative := true, agreedSameTimeAsOwnTrade := true, agreedSamePriceAsOwnTrade := true, therebyUndulyAffectedMarketQuote := true } = false := by decide
example : paragraphTwoItemThree { (default : ConcertedTradeFacts) with purposeToTransferProfitOrLoss := true, agreedInAdvanceWithOtherToBuySameListedSecurityOrExchangeTradedDerivative := true, agreedSameTimeAsOwnTrade := true, agreedSamePriceAsOwnTrade := true, madeOwnTradeAfterAgreement := true } = false := by decide

structure RumorConductFacts where
  spreadRumor : Bool
  devisedFalseScheme : Bool
  similarConduct : Bool
  therebyCausedWrongJudgmentOfOthersAboutSupplyDemandOrPrice : Bool
  therebyCausedMisunderstandingOfOthersAboutSupplyDemandOrPrice : Bool
  therebyRiskOfDistortingPrice : Bool
  deriving Inhabited

def paragraphTwoItemFour (f : RumorConductFacts) : Bool :=
  (f.spreadRumor || f.devisedFalseScheme || f.similarConduct) &&
    (f.therebyCausedWrongJudgmentOfOthersAboutSupplyDemandOrPrice || f.therebyCausedMisunderstandingOfOthersAboutSupplyDemandOrPrice || f.therebyRiskOfDistortingPrice)

example : paragraphTwoItemFour { (default : RumorConductFacts) with spreadRumor := true, therebyCausedWrongJudgmentOfOthersAboutSupplyDemandOrPrice := true } = true := by decide
example : paragraphTwoItemFour { (default : RumorConductFacts) with devisedFalseScheme := true, therebyCausedMisunderstandingOfOthersAboutSupplyDemandOrPrice := true } = true := by decide
example : paragraphTwoItemFour { (default : RumorConductFacts) with similarConduct := true, therebyRiskOfDistortingPrice := true } = true := by decide
example : paragraphTwoItemFour { (default : RumorConductFacts) with spreadRumor := true, therebyRiskOfDistortingPrice := true } = true := by decide
example : paragraphTwoItemFour { (default : RumorConductFacts) with spreadRumor := true } = false := by decide
example : paragraphTwoItemFour { (default : RumorConductFacts) with therebyRiskOfDistortingPrice := true } = false := by decide

structure ParagraphTwoFacts where
  relatedToTradeOfListedSecurityOrExchangeTradedDerivative : Bool
  conductFallsUnderArticle176 : Bool
  conductFallsUnderArticle178 : Bool
  deriving Inhabited

def paragraphTwoRequirements (product : ProductFacts) (f : ParagraphTwoFacts) (one : OrderConductFacts) (two : FictitiousTradeFacts) (three : ConcertedTradeFacts) (four : RumorConductFacts) : Bool :=
  paragraphTwoProduct product && f.relatedToTradeOfListedSecurityOrExchangeTradedDerivative && !(f.conductFallsUnderArticle176 || f.conductFallsUnderArticle178) &&
    (paragraphTwoItemOne one || paragraphTwoItemTwo two || paragraphTwoItemThree three || paragraphTwoItemFour four)

example : paragraphTwoRequirements { (default : ProductFacts) with listedSecurity := true } { (default : ParagraphTwoFacts) with relatedToTradeOfListedSecurityOrExchangeTradedDerivative := true } { (default : OrderConductFacts) with bulkSubmittedOrders := true, ordersHadLowExecutionLikelihood := true, therebyUndulyAffectedMarketQuote := true } (default : FictitiousTradeFacts) (default : ConcertedTradeFacts) (default : RumorConductFacts) = true := by decide
example : paragraphTwoRequirements { (default : ProductFacts) with exchangeTradedDerivative := true } { (default : ParagraphTwoFacts) with relatedToTradeOfListedSecurityOrExchangeTradedDerivative := true } (default : OrderConductFacts) { (default : FictitiousTradeFacts) with madeFictitiousTrade := true, therebyUndulyAffectedMarketQuote := true } (default : ConcertedTradeFacts) (default : RumorConductFacts) = true := by decide
example : paragraphTwoRequirements { (default : ProductFacts) with listedSecurity := true } { (default : ParagraphTwoFacts) with relatedToTradeOfListedSecurityOrExchangeTradedDerivative := true } (default : OrderConductFacts) (default : FictitiousTradeFacts) { (default : ConcertedTradeFacts) with purposeToTransferProfitOrLoss := true, agreedInAdvanceWithOtherToBuySameListedSecurityOrExchangeTradedDerivative := true, agreedSameTimeAsOwnTrade := true, agreedSamePriceAsOwnTrade := true, madeOwnTradeAfterAgreement := true, therebyUndulyAffectedMarketQuote := true } (default : RumorConductFacts) = true := by decide
example : paragraphTwoRequirements { (default : ProductFacts) with listedSecurity := true } { (default : ParagraphTwoFacts) with relatedToTradeOfListedSecurityOrExchangeTradedDerivative := true } (default : OrderConductFacts) (default : FictitiousTradeFacts) (default : ConcertedTradeFacts) { (default : RumorConductFacts) with spreadRumor := true, therebyCausedWrongJudgmentOfOthersAboutSupplyDemandOrPrice := true } = true := by decide
example : paragraphTwoRequirements { (default : ProductFacts) with securityIssuedByPlannedListingEntityEtcUnderArticle174Para1 := true } { (default : ParagraphTwoFacts) with relatedToTradeOfListedSecurityOrExchangeTradedDerivative := true } { (default : OrderConductFacts) with bulkSubmittedOrders := true, ordersHadLowExecutionLikelihood := true, therebyUndulyAffectedMarketQuote := true } (default : FictitiousTradeFacts) (default : ConcertedTradeFacts) (default : RumorConductFacts) = false := by decide
example : paragraphTwoRequirements { (default : ProductFacts) with derivativeUnderlyingListedSecurityOrSecurityIssuedByPlannedListingEntityEtc := true } { (default : ParagraphTwoFacts) with relatedToTradeOfListedSecurityOrExchangeTradedDerivative := true } { (default : OrderConductFacts) with bulkSubmittedOrders := true, ordersHadLowExecutionLikelihood := true, therebyUndulyAffectedMarketQuote := true } (default : FictitiousTradeFacts) (default : ConcertedTradeFacts) (default : RumorConductFacts) = false := by decide
example : paragraphTwoRequirements { (default : ProductFacts) with listedSecurity := true } (default : ParagraphTwoFacts) { (default : OrderConductFacts) with bulkSubmittedOrders := true, ordersHadLowExecutionLikelihood := true, therebyUndulyAffectedMarketQuote := true } (default : FictitiousTradeFacts) (default : ConcertedTradeFacts) (default : RumorConductFacts) = false := by decide
example : paragraphTwoRequirements { (default : ProductFacts) with listedSecurity := true } { (default : ParagraphTwoFacts) with relatedToTradeOfListedSecurityOrExchangeTradedDerivative := true, conductFallsUnderArticle176 := true } { (default : OrderConductFacts) with bulkSubmittedOrders := true, ordersHadLowExecutionLikelihood := true, therebyUndulyAffectedMarketQuote := true } (default : FictitiousTradeFacts) (default : ConcertedTradeFacts) (default : RumorConductFacts) = false := by decide
example : paragraphTwoRequirements { (default : ProductFacts) with listedSecurity := true } { (default : ParagraphTwoFacts) with relatedToTradeOfListedSecurityOrExchangeTradedDerivative := true, conductFallsUnderArticle178 := true } { (default : OrderConductFacts) with bulkSubmittedOrders := true, ordersHadLowExecutionLikelihood := true, therebyUndulyAffectedMarketQuote := true } (default : FictitiousTradeFacts) (default : ConcertedTradeFacts) (default : RumorConductFacts) = false := by decide
example : paragraphTwoRequirements { (default : ProductFacts) with listedSecurity := true } { (default : ParagraphTwoFacts) with relatedToTradeOfListedSecurityOrExchangeTradedDerivative := true } (default : OrderConductFacts) (default : FictitiousTradeFacts) (default : ConcertedTradeFacts) (default : RumorConductFacts) = false := by decide

end KR.Act_010513.Art_178_2
