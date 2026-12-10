-- 나 쪽(Gemini 4 Neon, AIS)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 2묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_178

namespace KR.Act_010513.Art_178.Alt

open LawSlice
open KR.Act_010513.Art_178

def coveredTrade (f : TradeFacts) : Bool :=
  f.financialInvestmentProductSaleOrPurchase ||
  f.otherFinancialInvestmentProductTransaction ||
  f.securityPublicOffering ||
  f.securityPrivatePlacement ||
  f.securitySaleOffering

def item1Conduct (f : FraudulentMeansFacts) : Bool :=
  f.usesFraudulentMeans || f.usesFraudulentPlan || f.usesFraudulentDevice

def item2Conduct (f : MisstatementFacts) : Bool :=
  (f.falseStatementOrMarkingOnMaterialMatter ||
    f.omittedMaterialStatementOrMarkingNeededToAvoidMisleadingAnother) &&
  f.usesDocumentOrOtherStatementOrMarking &&
  (f.purposeOfMonetaryGain || f.purposeOfOtherPropertyGain)

def item3Conduct (f : FalseQuoteFacts) : Bool :=
  f.purposeToInduceCoveredTrade && f.usesFalseMarketQuote

def paragraphOneRequirements (trade : TradeFacts) (relatedToTrade : Bool) (one : FraudulentMeansFacts) (two : MisstatementFacts) (three : FalseQuoteFacts) : Bool :=
  coveredTrade trade && relatedToTrade &&
    (item1Conduct one || item2Conduct two || item3Conduct three)

def paragraphTwoRequirements (f : ParagraphTwoFacts) : Bool :=
  (f.purposeToMakeCoveredTrade || f.purposeToChangeMarketQuoteOfFinancialInvestmentProduct) &&
    (f.spreadsRumor || f.usesDeceptiveScheme || f.usesViolence || f.makesThreat)

end KR.Act_010513.Art_178.Alt
