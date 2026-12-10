/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=179 block_sha256=5d6a91cce2ca6174866a2a2e77ed62107aca600e6218c895c2dd3fd17994e640
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_179

structure CompensationFacts where
  actorViolatedArticle178 : Bool
  financialInvestmentProductSaleOrPurchase : Bool
  otherFinancialInvestmentProductTransaction : Bool
  securityPublicOffering : Bool
  securityPrivatePlacement : Bool
  securitySaleOffering : Bool
  transactionCausedByViolation : Bool
  lossRelatedToThatTransaction : Bool
  deriving Inhabited

def compensationRequirements (f : CompensationFacts) : Bool :=
  f.actorViolatedArticle178 &&
    (f.financialInvestmentProductSaleOrPurchase ||
     f.otherFinancialInvestmentProductTransaction ||
     f.securityPublicOffering ||
     f.securityPrivatePlacement ||
     f.securitySaleOffering) &&
    f.transactionCausedByViolation && f.lossRelatedToThatTransaction

example : compensationRequirements { (default : CompensationFacts) with actorViolatedArticle178 := true, transactionCausedByViolation := true, lossRelatedToThatTransaction := true, financialInvestmentProductSaleOrPurchase := true } = true := by decide
example : compensationRequirements { (default : CompensationFacts) with actorViolatedArticle178 := true, transactionCausedByViolation := true, lossRelatedToThatTransaction := true, otherFinancialInvestmentProductTransaction := true } = true := by decide
example : compensationRequirements { (default : CompensationFacts) with actorViolatedArticle178 := true, transactionCausedByViolation := true, lossRelatedToThatTransaction := true, securityPublicOffering := true } = true := by decide
example : compensationRequirements { (default : CompensationFacts) with actorViolatedArticle178 := true, transactionCausedByViolation := true, lossRelatedToThatTransaction := true, securityPrivatePlacement := true } = true := by decide
example : compensationRequirements { (default : CompensationFacts) with actorViolatedArticle178 := true, transactionCausedByViolation := true, lossRelatedToThatTransaction := true, securitySaleOffering := true } = true := by decide
example : compensationRequirements { (default : CompensationFacts) with actorViolatedArticle178 := true, transactionCausedByViolation := true, lossRelatedToThatTransaction := true } = false := by decide
example : compensationRequirements { (default : CompensationFacts) with transactionCausedByViolation := true, lossRelatedToThatTransaction := true, financialInvestmentProductSaleOrPurchase := true } = false := by decide
example : compensationRequirements { (default : CompensationFacts) with actorViolatedArticle178 := true, lossRelatedToThatTransaction := true, financialInvestmentProductSaleOrPurchase := true } = false := by decide
example : compensationRequirements { (default : CompensationFacts) with actorViolatedArticle178 := true, transactionCausedByViolation := true, financialInvestmentProductSaleOrPurchase := true } = false := by decide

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
example : limitationExpired { (default : LimitationFacts) with claimUnderParagraphOne := true, twoYearsSinceKnowledgeElapsed := true, notExercisedWithinActPeriod := true } = false := by decide
example : limitationExpired { (default : LimitationFacts) with twoYearsSinceKnowledgeElapsed := true, notExercisedWithinKnowledgePeriod := true } = false := by decide

end KR.Act_010513.Art_179
