-- 나 쪽(Gemini 4 Neon, AIS)이 뼈대와 원문만 보고 따로 쓴 본문. 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_175

namespace KR.Act_010513.Art_175.Alt

open LawSlice
open KR.Act_010513.Art_175

def compensationRequirements (f : CompensationFacts) : Bool :=
  f.actorViolatedArticle174 &&
  f.claimantTradedRelevantSpecificSecurities &&
  f.claimantSufferedLoss &&
  f.lossRelatedToTrade

def knowledgeTwoYearsElapsed (completedYearsSinceKnowledge : Nat) : Bool :=
  decide (2 ≤ completedYearsSinceKnowledge)

def actFiveYearsElapsed (completedYearsSinceAct : Nat) : Bool :=
  decide (5 ≤ completedYearsSinceAct)

def knowledgeLimitation (f : LimitationFacts) : Bool :=
  f.twoYearsSinceKnowledgeElapsed && f.notExercisedWithinKnowledgePeriod

def actLimitation (f : LimitationFacts) : Bool :=
  f.fiveYearsSinceActElapsed && f.notExercisedWithinActPeriod

def limitationExpired (f : LimitationFacts) : Bool :=
  f.claimUnderParagraphOne && (knowledgeLimitation f || actLimitation f)

end KR.Act_010513.Art_175.Alt
