import LawSlice.Basic

namespace KR.Act_010513.Art_175

structure CompensationFacts where
  actorViolatedArticle174 : Bool
  claimantTradedRelevantSpecificSecurities : Bool
  claimantSufferedLoss : Bool
  lossRelatedToTrade : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#175-1
def compensationRequirements (f : CompensationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#175-2
def knowledgeTwoYearsElapsed (completedYearsSinceKnowledge : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#175-2
def actFiveYearsElapsed (completedYearsSinceAct : Nat) : Bool :=
  BODY

structure LimitationFacts where
  claimUnderParagraphOne : Bool
  twoYearsSinceKnowledgeElapsed : Bool
  notExercisedWithinKnowledgePeriod : Bool
  fiveYearsSinceActElapsed : Bool
  notExercisedWithinActPeriod : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#175-2
def knowledgeLimitation (f : LimitationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#175-2
def actLimitation (f : LimitationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#175-2
def limitationExpired (f : LimitationFacts) : Bool :=
  BODY

end KR.Act_010513.Art_175
