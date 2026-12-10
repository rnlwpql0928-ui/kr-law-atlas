/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=177 block_sha256=ed298a5d11c3877145fe87295ddf97cd58bb7ca36b91006ab328032a139c993f
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_177

structure CompensationFacts where
  actorViolatedArticle176 : Bool
  violationIsAnyArticle176Para4Item : Bool
  item1TradedOrEntrustedRelevantSecurityOrDerivativeAtViolationPrice : Bool
  item1LossFromTradeOrEntrustment : Bool
  item2PriceOfOtherSecurityOrDerivativeOrTheirUnderlyingAffectedByViolation : Bool
  item2TradedOrEntrustedThatAsset : Bool
  item2LossFromTradeOrEntrustment : Bool
  item3RightsExerciseOrConditionFulfillmentDeterminedByPriceOrValueAtSpecificTime : Bool
  item3MoneyEtcSettledByPriceOrValueAtSpecificTime : Bool
  item3HeldThatSecurityOrDerivative : Bool
  item3DeterminedOrSettledByPriceOrValueFormedByViolation : Bool
  item3LossFromThatDeterminationOrSettlement : Bool
  deriving Inhabited

def item1Loss (f : CompensationFacts) : Bool :=
  f.item1TradedOrEntrustedRelevantSecurityOrDerivativeAtViolationPrice && f.item1LossFromTradeOrEntrustment

example : item1Loss { (default : CompensationFacts) with item1TradedOrEntrustedRelevantSecurityOrDerivativeAtViolationPrice := true, item1LossFromTradeOrEntrustment := true } = true := by decide
example : item1Loss { (default : CompensationFacts) with item1TradedOrEntrustedRelevantSecurityOrDerivativeAtViolationPrice := true } = false := by decide
example : item1Loss { (default : CompensationFacts) with item1LossFromTradeOrEntrustment := true } = false := by decide

def item2Loss (f : CompensationFacts) : Bool :=
  !(item1Loss f) && f.violationIsAnyArticle176Para4Item &&
    f.item2PriceOfOtherSecurityOrDerivativeOrTheirUnderlyingAffectedByViolation && f.item2TradedOrEntrustedThatAsset &&
    f.item2LossFromTradeOrEntrustment

example : item2Loss { (default : CompensationFacts) with violationIsAnyArticle176Para4Item := true, item2PriceOfOtherSecurityOrDerivativeOrTheirUnderlyingAffectedByViolation := true, item2TradedOrEntrustedThatAsset := true, item2LossFromTradeOrEntrustment := true } = true := by decide
example : item2Loss { (default : CompensationFacts) with item2PriceOfOtherSecurityOrDerivativeOrTheirUnderlyingAffectedByViolation := true, item2TradedOrEntrustedThatAsset := true, item2LossFromTradeOrEntrustment := true } = false := by decide
example : item2Loss { (default : CompensationFacts) with violationIsAnyArticle176Para4Item := true, item2TradedOrEntrustedThatAsset := true, item2LossFromTradeOrEntrustment := true } = false := by decide
example : item2Loss { (default : CompensationFacts) with violationIsAnyArticle176Para4Item := true, item2PriceOfOtherSecurityOrDerivativeOrTheirUnderlyingAffectedByViolation := true, item2LossFromTradeOrEntrustment := true } = false := by decide
example : item2Loss { (default : CompensationFacts) with violationIsAnyArticle176Para4Item := true, item2PriceOfOtherSecurityOrDerivativeOrTheirUnderlyingAffectedByViolation := true, item2TradedOrEntrustedThatAsset := true } = false := by decide
example : item2Loss { (default : CompensationFacts) with item1TradedOrEntrustedRelevantSecurityOrDerivativeAtViolationPrice := true, item1LossFromTradeOrEntrustment := true, violationIsAnyArticle176Para4Item := true, item2PriceOfOtherSecurityOrDerivativeOrTheirUnderlyingAffectedByViolation := true, item2TradedOrEntrustedThatAsset := true, item2LossFromTradeOrEntrustment := true } = false := by decide

def item3Loss (f : CompensationFacts) : Bool :=
  !(item1Loss f) && !(item2Loss f) && f.violationIsAnyArticle176Para4Item &&
    (f.item3RightsExerciseOrConditionFulfillmentDeterminedByPriceOrValueAtSpecificTime ||
      f.item3MoneyEtcSettledByPriceOrValueAtSpecificTime) &&
    f.item3HeldThatSecurityOrDerivative && f.item3DeterminedOrSettledByPriceOrValueFormedByViolation &&
    f.item3LossFromThatDeterminationOrSettlement

example : item3Loss { (default : CompensationFacts) with violationIsAnyArticle176Para4Item := true, item3RightsExerciseOrConditionFulfillmentDeterminedByPriceOrValueAtSpecificTime := true, item3HeldThatSecurityOrDerivative := true, item3DeterminedOrSettledByPriceOrValueFormedByViolation := true, item3LossFromThatDeterminationOrSettlement := true } = true := by decide
example : item3Loss { (default : CompensationFacts) with violationIsAnyArticle176Para4Item := true, item3MoneyEtcSettledByPriceOrValueAtSpecificTime := true, item3HeldThatSecurityOrDerivative := true, item3DeterminedOrSettledByPriceOrValueFormedByViolation := true, item3LossFromThatDeterminationOrSettlement := true } = true := by decide
example : item3Loss { (default : CompensationFacts) with item3RightsExerciseOrConditionFulfillmentDeterminedByPriceOrValueAtSpecificTime := true, item3HeldThatSecurityOrDerivative := true, item3DeterminedOrSettledByPriceOrValueFormedByViolation := true, item3LossFromThatDeterminationOrSettlement := true } = false := by decide
example : item3Loss { (default : CompensationFacts) with violationIsAnyArticle176Para4Item := true, item3HeldThatSecurityOrDerivative := true, item3DeterminedOrSettledByPriceOrValueFormedByViolation := true, item3LossFromThatDeterminationOrSettlement := true } = false := by decide
example : item3Loss { (default : CompensationFacts) with violationIsAnyArticle176Para4Item := true, item3RightsExerciseOrConditionFulfillmentDeterminedByPriceOrValueAtSpecificTime := true, item3DeterminedOrSettledByPriceOrValueFormedByViolation := true, item3LossFromThatDeterminationOrSettlement := true } = false := by decide
example : item3Loss { (default : CompensationFacts) with violationIsAnyArticle176Para4Item := true, item3RightsExerciseOrConditionFulfillmentDeterminedByPriceOrValueAtSpecificTime := true, item3HeldThatSecurityOrDerivative := true, item3LossFromThatDeterminationOrSettlement := true } = false := by decide
example : item3Loss { (default : CompensationFacts) with violationIsAnyArticle176Para4Item := true, item3RightsExerciseOrConditionFulfillmentDeterminedByPriceOrValueAtSpecificTime := true, item3HeldThatSecurityOrDerivative := true, item3DeterminedOrSettledByPriceOrValueFormedByViolation := true } = false := by decide
example : item3Loss { (default : CompensationFacts) with item1TradedOrEntrustedRelevantSecurityOrDerivativeAtViolationPrice := true, item1LossFromTradeOrEntrustment := true, violationIsAnyArticle176Para4Item := true, item3RightsExerciseOrConditionFulfillmentDeterminedByPriceOrValueAtSpecificTime := true, item3HeldThatSecurityOrDerivative := true, item3DeterminedOrSettledByPriceOrValueFormedByViolation := true, item3LossFromThatDeterminationOrSettlement := true } = false := by decide
example : item3Loss { (default : CompensationFacts) with violationIsAnyArticle176Para4Item := true, item2PriceOfOtherSecurityOrDerivativeOrTheirUnderlyingAffectedByViolation := true, item2TradedOrEntrustedThatAsset := true, item2LossFromTradeOrEntrustment := true, item3RightsExerciseOrConditionFulfillmentDeterminedByPriceOrValueAtSpecificTime := true, item3HeldThatSecurityOrDerivative := true, item3DeterminedOrSettledByPriceOrValueFormedByViolation := true, item3LossFromThatDeterminationOrSettlement := true } = false := by decide

def compensationRequirements (f : CompensationFacts) : Bool :=
  f.actorViolatedArticle176 && (item1Loss f || item2Loss f || item3Loss f)

example : compensationRequirements { (default : CompensationFacts) with actorViolatedArticle176 := true, item1TradedOrEntrustedRelevantSecurityOrDerivativeAtViolationPrice := true, item1LossFromTradeOrEntrustment := true } = true := by decide
example : compensationRequirements { (default : CompensationFacts) with actorViolatedArticle176 := true, violationIsAnyArticle176Para4Item := true, item2PriceOfOtherSecurityOrDerivativeOrTheirUnderlyingAffectedByViolation := true, item2TradedOrEntrustedThatAsset := true, item2LossFromTradeOrEntrustment := true } = true := by decide
example : compensationRequirements { (default : CompensationFacts) with actorViolatedArticle176 := true, violationIsAnyArticle176Para4Item := true, item3MoneyEtcSettledByPriceOrValueAtSpecificTime := true, item3HeldThatSecurityOrDerivative := true, item3DeterminedOrSettledByPriceOrValueFormedByViolation := true, item3LossFromThatDeterminationOrSettlement := true } = true := by decide
example : compensationRequirements { (default : CompensationFacts) with item1TradedOrEntrustedRelevantSecurityOrDerivativeAtViolationPrice := true, item1LossFromTradeOrEntrustment := true } = false := by decide
example : compensationRequirements { (default : CompensationFacts) with actorViolatedArticle176 := true } = false := by decide
example : compensationRequirements { (default : CompensationFacts) with actorViolatedArticle176 := true, item2PriceOfOtherSecurityOrDerivativeOrTheirUnderlyingAffectedByViolation := true, item2TradedOrEntrustedThatAsset := true, item2LossFromTradeOrEntrustment := true } = false := by decide

def knowledgeTwoYearsElapsed (completedYearsSinceKnowledge : Nat) : Bool :=
  decide (2 ≤ completedYearsSinceKnowledge)

example : knowledgeTwoYearsElapsed 2 = true := by decide
example : knowledgeTwoYearsElapsed 1 = false := by decide

def actFiveYearsElapsed (completedYearsSinceAct : Nat) : Bool :=
  decide (5 ≤ completedYearsSinceAct)

example : actFiveYearsElapsed 5 = true := by decide
example : actFiveYearsElapsed 4 = false := by decide

structure LimitationFacts where
  claimUnderParagraphOne : Bool
  twoYearsSinceKnowledgeElapsed : Bool
  notExercisedWithinKnowledgePeriod : Bool
  fiveYearsSinceActElapsed : Bool
  notExercisedWithinActPeriod : Bool
  deriving Inhabited

def knowledgeLimitation (f : LimitationFacts) : Bool :=
  f.twoYearsSinceKnowledgeElapsed && f.notExercisedWithinKnowledgePeriod

example : knowledgeLimitation { (default : LimitationFacts) with twoYearsSinceKnowledgeElapsed := true, notExercisedWithinKnowledgePeriod := true } = true := by decide
example : knowledgeLimitation { (default : LimitationFacts) with twoYearsSinceKnowledgeElapsed := true } = false := by decide
example : knowledgeLimitation { (default : LimitationFacts) with notExercisedWithinKnowledgePeriod := true } = false := by decide

def actLimitation (f : LimitationFacts) : Bool :=
  f.fiveYearsSinceActElapsed && f.notExercisedWithinActPeriod

example : actLimitation { (default : LimitationFacts) with fiveYearsSinceActElapsed := true, notExercisedWithinActPeriod := true } = true := by decide
example : actLimitation { (default : LimitationFacts) with fiveYearsSinceActElapsed := true } = false := by decide
example : actLimitation { (default : LimitationFacts) with notExercisedWithinActPeriod := true } = false := by decide

def limitationExpired (f : LimitationFacts) : Bool :=
  f.claimUnderParagraphOne && (knowledgeLimitation f || actLimitation f)

example : limitationExpired { (default : LimitationFacts) with claimUnderParagraphOne := true, twoYearsSinceKnowledgeElapsed := true, notExercisedWithinKnowledgePeriod := true } = true := by decide
example : limitationExpired { (default : LimitationFacts) with claimUnderParagraphOne := true, fiveYearsSinceActElapsed := true, notExercisedWithinActPeriod := true } = true := by decide
example : limitationExpired { (default : LimitationFacts) with claimUnderParagraphOne := true, twoYearsSinceKnowledgeElapsed := true, fiveYearsSinceActElapsed := true } = false := by decide
example : limitationExpired { (default : LimitationFacts) with claimUnderParagraphOne := true, notExercisedWithinKnowledgePeriod := true, notExercisedWithinActPeriod := true } = false := by decide
example : limitationExpired { (default : LimitationFacts) with claimUnderParagraphOne := true, twoYearsSinceKnowledgeElapsed := true, notExercisedWithinActPeriod := true } = false := by decide
example : limitationExpired { (default : LimitationFacts) with twoYearsSinceKnowledgeElapsed := true, notExercisedWithinKnowledgePeriod := true, fiveYearsSinceActElapsed := true, notExercisedWithinActPeriod := true } = false := by decide

end KR.Act_010513.Art_177
