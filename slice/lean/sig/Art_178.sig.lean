import LawSlice.Basic

namespace KR.Act_010513.Art_178

structure TradeFacts where
  financialInvestmentProductSaleOrPurchase : Bool
  otherFinancialInvestmentProductTransaction : Bool
  securityPublicOffering : Bool
  securityPrivatePlacement : Bool
  securitySaleOffering : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#178-1 KR:act:010513:20261209#178-1-3 KR:act:010513:20261209#178-2
def coveredTrade (f : TradeFacts) : Bool :=
  BODY

structure FraudulentMeansFacts where
  usesFraudulentMeans : Bool
  usesFraudulentPlan : Bool
  usesFraudulentDevice : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#178-1-1
def item1Conduct (f : FraudulentMeansFacts) : Bool :=
  BODY

structure MisstatementFacts where
  falseStatementOrMarkingOnMaterialMatter : Bool
  omittedMaterialStatementOrMarkingNeededToAvoidMisleadingAnother : Bool
  usesDocumentOrOtherStatementOrMarking : Bool
  purposeOfMonetaryGain : Bool
  purposeOfOtherPropertyGain : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#178-1-2
def item2Conduct (f : MisstatementFacts) : Bool :=
  BODY

structure FalseQuoteFacts where
  purposeToInduceCoveredTrade : Bool
  usesFalseMarketQuote : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#178-1-3
def item3Conduct (f : FalseQuoteFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#178-1 KR:act:010513:20261209#178-1-1 KR:act:010513:20261209#178-1-2 KR:act:010513:20261209#178-1-3
def paragraphOneRequirements (trade : TradeFacts) (relatedToTrade : Bool) (one : FraudulentMeansFacts) (two : MisstatementFacts) (three : FalseQuoteFacts) : Bool :=
  BODY

structure ParagraphTwoFacts where
  purposeToMakeCoveredTrade : Bool
  purposeToChangeMarketQuoteOfFinancialInvestmentProduct : Bool
  spreadsRumor : Bool
  usesDeceptiveScheme : Bool
  usesViolence : Bool
  makesThreat : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#178-2
def paragraphTwoRequirements (f : ParagraphTwoFacts) : Bool :=
  BODY

end KR.Act_010513.Art_178
