-- 나 쪽(Gemini 4 Neon. AIS 요청 한도로 1묶음은 웹 제미나이로 받음)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 2묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_179

namespace KR.Act_010513.Art_179.Alt

open LawSlice
open KR.Act_010513.Art_179

def compensationRequirements (f : CompensationFacts) : Bool :=
  f.actorViolatedArticle178 &&
  (f.financialInvestmentProductSaleOrPurchase ||
    f.otherFinancialInvestmentProductTransaction ||
    f.securityPublicOffering ||
    f.securityPrivatePlacement ||
    f.securitySaleOffering) &&
  f.transactionCausedByViolation &&
  f.lossRelatedToThatTransaction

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

end KR.Act_010513.Art_179.Alt
