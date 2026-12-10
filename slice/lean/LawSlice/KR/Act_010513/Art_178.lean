/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=178 block_sha256=04995b430d7f43b34b9c09b634b3032cd18dbceabc2067b11863db10c117cfda
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_178

structure TradeFacts where
  financialInvestmentProductSaleOrPurchase : Bool
  otherFinancialInvestmentProductTransaction : Bool
  securityPublicOffering : Bool
  securityPrivatePlacement : Bool
  securitySaleOffering : Bool
  deriving Inhabited

def coveredTrade (f : TradeFacts) : Bool :=
  f.financialInvestmentProductSaleOrPurchase ||
    f.otherFinancialInvestmentProductTransaction ||
    f.securityPublicOffering ||
    f.securityPrivatePlacement ||
    f.securitySaleOffering

example : coveredTrade { (default : TradeFacts) with financialInvestmentProductSaleOrPurchase := true } = true := by decide
example : coveredTrade { (default : TradeFacts) with otherFinancialInvestmentProductTransaction := true } = true := by decide
example : coveredTrade { (default : TradeFacts) with securityPublicOffering := true } = true := by decide
example : coveredTrade { (default : TradeFacts) with securityPrivatePlacement := true } = true := by decide
example : coveredTrade { (default : TradeFacts) with securitySaleOffering := true } = true := by decide
example : coveredTrade (default : TradeFacts) = false := by decide

structure FraudulentMeansFacts where
  usesFraudulentMeans : Bool
  usesFraudulentPlan : Bool
  usesFraudulentDevice : Bool
  deriving Inhabited

def item1Conduct (f : FraudulentMeansFacts) : Bool :=
  f.usesFraudulentMeans || f.usesFraudulentPlan || f.usesFraudulentDevice

example : item1Conduct { (default : FraudulentMeansFacts) with usesFraudulentMeans := true } = true := by decide
example : item1Conduct { (default : FraudulentMeansFacts) with usesFraudulentPlan := true } = true := by decide
example : item1Conduct { (default : FraudulentMeansFacts) with usesFraudulentDevice := true } = true := by decide
example : item1Conduct (default : FraudulentMeansFacts) = false := by decide

structure MisstatementFacts where
  falseStatementOrMarkingOnMaterialMatter : Bool
  omittedMaterialStatementOrMarkingNeededToAvoidMisleadingAnother : Bool
  usesDocumentOrOtherStatementOrMarking : Bool
  purposeOfMonetaryGain : Bool
  purposeOfOtherPropertyGain : Bool
  deriving Inhabited

def item2Conduct (f : MisstatementFacts) : Bool :=
  (f.falseStatementOrMarkingOnMaterialMatter || f.omittedMaterialStatementOrMarkingNeededToAvoidMisleadingAnother) &&
    f.usesDocumentOrOtherStatementOrMarking && (f.purposeOfMonetaryGain || f.purposeOfOtherPropertyGain)

example : item2Conduct { (default : MisstatementFacts) with falseStatementOrMarkingOnMaterialMatter := true, usesDocumentOrOtherStatementOrMarking := true, purposeOfMonetaryGain := true } = true := by decide
example : item2Conduct { (default : MisstatementFacts) with omittedMaterialStatementOrMarkingNeededToAvoidMisleadingAnother := true, usesDocumentOrOtherStatementOrMarking := true, purposeOfOtherPropertyGain := true } = true := by decide
example : item2Conduct { (default : MisstatementFacts) with falseStatementOrMarkingOnMaterialMatter := true, purposeOfMonetaryGain := true } = false := by decide
example : item2Conduct { (default : MisstatementFacts) with usesDocumentOrOtherStatementOrMarking := true, purposeOfMonetaryGain := true } = false := by decide
example : item2Conduct { (default : MisstatementFacts) with falseStatementOrMarkingOnMaterialMatter := true, usesDocumentOrOtherStatementOrMarking := true } = false := by decide

structure FalseQuoteFacts where
  purposeToInduceCoveredTrade : Bool
  usesFalseMarketQuote : Bool
  deriving Inhabited

def item3Conduct (f : FalseQuoteFacts) : Bool :=
  f.purposeToInduceCoveredTrade && f.usesFalseMarketQuote

example : item3Conduct { (default : FalseQuoteFacts) with purposeToInduceCoveredTrade := true, usesFalseMarketQuote := true } = true := by decide
example : item3Conduct { (default : FalseQuoteFacts) with purposeToInduceCoveredTrade := true } = false := by decide
example : item3Conduct { (default : FalseQuoteFacts) with usesFalseMarketQuote := true } = false := by decide

def paragraphOneRequirements (trade : TradeFacts) (relatedToTrade : Bool) (one : FraudulentMeansFacts) (two : MisstatementFacts) (three : FalseQuoteFacts) : Bool :=
  coveredTrade trade && relatedToTrade && (item1Conduct one || item2Conduct two || item3Conduct three)

example : paragraphOneRequirements { (default : TradeFacts) with securityPrivatePlacement := true } true { (default : FraudulentMeansFacts) with usesFraudulentMeans := true } (default : MisstatementFacts) (default : FalseQuoteFacts) = true := by decide
example : paragraphOneRequirements { (default : TradeFacts) with securityPrivatePlacement := true } true (default : FraudulentMeansFacts) { (default : MisstatementFacts) with falseStatementOrMarkingOnMaterialMatter := true, usesDocumentOrOtherStatementOrMarking := true, purposeOfMonetaryGain := true } (default : FalseQuoteFacts) = true := by decide
example : paragraphOneRequirements { (default : TradeFacts) with securityPrivatePlacement := true } true (default : FraudulentMeansFacts) (default : MisstatementFacts) { (default : FalseQuoteFacts) with purposeToInduceCoveredTrade := true, usesFalseMarketQuote := true } = true := by decide
example : paragraphOneRequirements { (default : TradeFacts) with securityPrivatePlacement := true } false { (default : FraudulentMeansFacts) with usesFraudulentMeans := true } (default : MisstatementFacts) (default : FalseQuoteFacts) = false := by decide
example : paragraphOneRequirements (default : TradeFacts) true { (default : FraudulentMeansFacts) with usesFraudulentMeans := true } (default : MisstatementFacts) (default : FalseQuoteFacts) = false := by decide
example : paragraphOneRequirements { (default : TradeFacts) with securityPrivatePlacement := true } true (default : FraudulentMeansFacts) (default : MisstatementFacts) (default : FalseQuoteFacts) = false := by decide

structure ParagraphTwoFacts where
  purposeToMakeCoveredTrade : Bool
  purposeToChangeMarketQuoteOfFinancialInvestmentProduct : Bool
  spreadsRumor : Bool
  usesDeceptiveScheme : Bool
  usesViolence : Bool
  makesThreat : Bool
  deriving Inhabited

def paragraphTwoRequirements (f : ParagraphTwoFacts) : Bool :=
  (f.purposeToMakeCoveredTrade || f.purposeToChangeMarketQuoteOfFinancialInvestmentProduct) &&
    (f.spreadsRumor || f.usesDeceptiveScheme || f.usesViolence || f.makesThreat)

example : paragraphTwoRequirements { (default : ParagraphTwoFacts) with purposeToMakeCoveredTrade := true, spreadsRumor := true } = true := by decide
example : paragraphTwoRequirements { (default : ParagraphTwoFacts) with purposeToChangeMarketQuoteOfFinancialInvestmentProduct := true, usesDeceptiveScheme := true } = true := by decide
example : paragraphTwoRequirements { (default : ParagraphTwoFacts) with purposeToMakeCoveredTrade := true, usesViolence := true } = true := by decide
example : paragraphTwoRequirements { (default : ParagraphTwoFacts) with purposeToChangeMarketQuoteOfFinancialInvestmentProduct := true, makesThreat := true } = true := by decide
example : paragraphTwoRequirements { (default : ParagraphTwoFacts) with purposeToMakeCoveredTrade := true } = false := by decide
example : paragraphTwoRequirements { (default : ParagraphTwoFacts) with spreadsRumor := true } = false := by decide

end KR.Act_010513.Art_178
