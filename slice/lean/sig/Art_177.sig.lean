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

-- nodes: KR:act:010513:20261209#177-1-1
def item1Loss (f : CompensationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#177-1-2
def item2Loss (f : CompensationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#177-1-3
def item3Loss (f : CompensationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#177-1
def compensationRequirements (f : CompensationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#177-2
def knowledgeTwoYearsElapsed (completedYearsSinceKnowledge : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#177-2
def actFiveYearsElapsed (completedYearsSinceAct : Nat) : Bool :=
  BODY

structure LimitationFacts where
  claimUnderParagraphOne : Bool
  twoYearsSinceKnowledgeElapsed : Bool
  notExercisedWithinKnowledgePeriod : Bool
  fiveYearsSinceActElapsed : Bool
  notExercisedWithinActPeriod : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#177-2
def knowledgeLimitation (f : LimitationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#177-2
def actLimitation (f : LimitationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#177-2
def limitationExpired (f : LimitationFacts) : Bool :=
  BODY

end KR.Act_010513.Art_177
