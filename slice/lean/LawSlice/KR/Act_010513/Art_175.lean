/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=175 block_sha256=8aa7381581c4e58cb6500d60c264f7ad5224951d41aa20d0bd218f916c15e1a8
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_175

structure CompensationFacts where
  actorViolatedArticle174 : Bool
  claimantTradedRelevantSpecificSecurities : Bool
  claimantSufferedLoss : Bool
  lossRelatedToTrade : Bool
  deriving Inhabited

def compensationRequirements (f : CompensationFacts) : Bool :=
  f.actorViolatedArticle174 && f.claimantTradedRelevantSpecificSecurities &&
    f.claimantSufferedLoss && f.lossRelatedToTrade

example : compensationRequirements { (default : CompensationFacts) with actorViolatedArticle174 := true, claimantTradedRelevantSpecificSecurities := true, claimantSufferedLoss := true, lossRelatedToTrade := true } = true := by decide
example : compensationRequirements { (default : CompensationFacts) with actorViolatedArticle174 := true, claimantTradedRelevantSpecificSecurities := true, claimantSufferedLoss := true } = false := by decide
example : compensationRequirements { (default : CompensationFacts) with claimantTradedRelevantSpecificSecurities := true, claimantSufferedLoss := true, lossRelatedToTrade := true } = false := by decide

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

def actLimitation (f : LimitationFacts) : Bool :=
  f.fiveYearsSinceActElapsed && f.notExercisedWithinActPeriod

example : actLimitation { (default : LimitationFacts) with fiveYearsSinceActElapsed := true, notExercisedWithinActPeriod := true } = true := by decide
example : actLimitation { (default : LimitationFacts) with notExercisedWithinActPeriod := true } = false := by decide

def limitationExpired (f : LimitationFacts) : Bool :=
  f.claimUnderParagraphOne && (knowledgeLimitation f || actLimitation f)

example : limitationExpired { (default : LimitationFacts) with claimUnderParagraphOne := true, twoYearsSinceKnowledgeElapsed := true, notExercisedWithinKnowledgePeriod := true } = true := by decide
example : limitationExpired { (default : LimitationFacts) with claimUnderParagraphOne := true, twoYearsSinceKnowledgeElapsed := true, fiveYearsSinceActElapsed := true } = false := by decide
example : limitationExpired { (default : LimitationFacts) with claimUnderParagraphOne := true, fiveYearsSinceActElapsed := true, notExercisedWithinActPeriod := true } = true := by decide
example : limitationExpired { (default : LimitationFacts) with twoYearsSinceKnowledgeElapsed := true, notExercisedWithinKnowledgePeriod := true } = false := by decide
example : limitationExpired { (default : LimitationFacts) with claimUnderParagraphOne := true, notExercisedWithinKnowledgePeriod := true, notExercisedWithinActPeriod := true } = false := by decide

end KR.Act_010513.Art_175
