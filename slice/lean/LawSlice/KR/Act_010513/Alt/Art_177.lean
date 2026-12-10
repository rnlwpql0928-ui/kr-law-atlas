-- 나 쪽(Gemini 4 Neon, AIS)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 3묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_177

namespace KR.Act_010513.Art_177.Alt

open LawSlice
open KR.Act_010513.Art_177

def item1Loss (f : CompensationFacts) : Bool :=
  f.item1TradedOrEntrustedRelevantSecurityOrDerivativeAtViolationPrice &&
    f.item1LossFromTradeOrEntrustment

def item2Loss (f : CompensationFacts) : Bool :=
  f.violationIsAnyArticle176Para4Item &&
    f.item2PriceOfOtherSecurityOrDerivativeOrTheirUnderlyingAffectedByViolation &&
    f.item2TradedOrEntrustedThatAsset &&
    f.item2LossFromTradeOrEntrustment

def item3Loss (f : CompensationFacts) : Bool :=
  f.violationIsAnyArticle176Para4Item &&
    (f.item3RightsExerciseOrConditionFulfillmentDeterminedByPriceOrValueAtSpecificTime ||
      f.item3MoneyEtcSettledByPriceOrValueAtSpecificTime) &&
    f.item3HeldThatSecurityOrDerivative &&
    f.item3DeterminedOrSettledByPriceOrValueFormedByViolation &&
    f.item3LossFromThatDeterminationOrSettlement

def compensationRequirements (f : CompensationFacts) : Bool :=
  f.actorViolatedArticle176 &&
    (item1Loss f || (f.violationIsAnyArticle176Para4Item && (item2Loss f || item3Loss f)))

-- nodes: KR:act:010513:20261209#177-2

def knowledgeTwoYearsElapsed (completedYearsSinceKnowledge : Nat) : Bool :=
  decide (2 ≤ completedYearsSinceKnowledge)

-- nodes: KR:act:010513:20261209#177-2

def actFiveYearsElapsed (completedYearsSinceAct : Nat) : Bool :=
  decide (5 ≤ completedYearsSinceAct)

def knowledgeLimitation (f : LimitationFacts) : Bool :=
  f.twoYearsSinceKnowledgeElapsed && f.notExercisedWithinKnowledgePeriod

def actLimitation (f : LimitationFacts) : Bool :=
  f.fiveYearsSinceActElapsed && f.notExercisedWithinActPeriod

def limitationExpired (f : LimitationFacts) : Bool :=
  f.claimUnderParagraphOne && (knowledgeLimitation f || actLimitation f)

end KR.Act_010513.Art_177.Alt
