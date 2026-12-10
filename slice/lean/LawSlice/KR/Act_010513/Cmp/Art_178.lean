import LawSlice.KR.Act_010513.Art_178
import LawSlice.KR.Act_010513.Alt.Art_178

namespace KR.Act_010513.Art_178.Cmp

-- All Boolean fields are independent; bit i is the i-th field in signature order.
private def bitAt (mask index : Nat) : Bool :=
  mask / (2 ^ index) % 2 == 1

private def allBool : List Bool := [true, false]

private def decodeTradeFacts (mask : Nat) : TradeFacts :=
  { financialInvestmentProductSaleOrPurchase := bitAt mask 0
    , otherFinancialInvestmentProductTransaction := bitAt mask 1
    , securityPublicOffering := bitAt mask 2
    , securityPrivatePlacement := bitAt mask 3
    , securitySaleOffering := bitAt mask 4 }

private def allTradeFacts : List TradeFacts :=
  (List.range (2 ^ 5)).map decodeTradeFacts

private def showTradeFacts (x : TradeFacts) : String :=
  String.intercalate ", " [s!"financialInvestmentProductSaleOrPurchase={x.financialInvestmentProductSaleOrPurchase}",
    s!"otherFinancialInvestmentProductTransaction={x.otherFinancialInvestmentProductTransaction}",
    s!"securityPublicOffering={x.securityPublicOffering}",
    s!"securityPrivatePlacement={x.securityPrivatePlacement}",
    s!"securitySaleOffering={x.securitySaleOffering}"]

private def decodeFraudulentMeansFacts (mask : Nat) : FraudulentMeansFacts :=
  { usesFraudulentMeans := bitAt mask 0
    , usesFraudulentPlan := bitAt mask 1
    , usesFraudulentDevice := bitAt mask 2 }

private def allFraudulentMeansFacts : List FraudulentMeansFacts :=
  (List.range (2 ^ 3)).map decodeFraudulentMeansFacts

private def showFraudulentMeansFacts (x : FraudulentMeansFacts) : String :=
  String.intercalate ", " [s!"usesFraudulentMeans={x.usesFraudulentMeans}",
    s!"usesFraudulentPlan={x.usesFraudulentPlan}",
    s!"usesFraudulentDevice={x.usesFraudulentDevice}"]

private def decodeMisstatementFacts (mask : Nat) : MisstatementFacts :=
  { falseStatementOrMarkingOnMaterialMatter := bitAt mask 0
    , omittedMaterialStatementOrMarkingNeededToAvoidMisleadingAnother := bitAt mask 1
    , usesDocumentOrOtherStatementOrMarking := bitAt mask 2
    , purposeOfMonetaryGain := bitAt mask 3
    , purposeOfOtherPropertyGain := bitAt mask 4 }

private def allMisstatementFacts : List MisstatementFacts :=
  (List.range (2 ^ 5)).map decodeMisstatementFacts

private def showMisstatementFacts (x : MisstatementFacts) : String :=
  String.intercalate ", " [s!"falseStatementOrMarkingOnMaterialMatter={x.falseStatementOrMarkingOnMaterialMatter}",
    s!"omittedMaterialStatementOrMarkingNeededToAvoidMisleadingAnother={x.omittedMaterialStatementOrMarkingNeededToAvoidMisleadingAnother}",
    s!"usesDocumentOrOtherStatementOrMarking={x.usesDocumentOrOtherStatementOrMarking}",
    s!"purposeOfMonetaryGain={x.purposeOfMonetaryGain}",
    s!"purposeOfOtherPropertyGain={x.purposeOfOtherPropertyGain}"]

private def decodeFalseQuoteFacts (mask : Nat) : FalseQuoteFacts :=
  { purposeToInduceCoveredTrade := bitAt mask 0
    , usesFalseMarketQuote := bitAt mask 1 }

private def allFalseQuoteFacts : List FalseQuoteFacts :=
  (List.range (2 ^ 2)).map decodeFalseQuoteFacts

private def showFalseQuoteFacts (x : FalseQuoteFacts) : String :=
  String.intercalate ", " [s!"purposeToInduceCoveredTrade={x.purposeToInduceCoveredTrade}",
    s!"usesFalseMarketQuote={x.usesFalseMarketQuote}"]

private def decodeParagraphTwoFacts (mask : Nat) : ParagraphTwoFacts :=
  { purposeToMakeCoveredTrade := bitAt mask 0
    , purposeToChangeMarketQuoteOfFinancialInvestmentProduct := bitAt mask 1
    , spreadsRumor := bitAt mask 2
    , usesDeceptiveScheme := bitAt mask 3
    , usesViolence := bitAt mask 4
    , makesThreat := bitAt mask 5 }

private def allParagraphTwoFacts : List ParagraphTwoFacts :=
  (List.range (2 ^ 6)).map decodeParagraphTwoFacts

private def showParagraphTwoFacts (x : ParagraphTwoFacts) : String :=
  String.intercalate ", " [s!"purposeToMakeCoveredTrade={x.purposeToMakeCoveredTrade}",
    s!"purposeToChangeMarketQuoteOfFinancialInvestmentProduct={x.purposeToChangeMarketQuoteOfFinancialInvestmentProduct}",
    s!"spreadsRumor={x.spreadsRumor}",
    s!"usesDeceptiveScheme={x.usesDeceptiveScheme}",
    s!"usesViolence={x.usesViolence}",
    s!"makesThreat={x.makesThreat}"]

private structure Result where
  inputs : Nat
  diff : Nat
  examples : List String

private def report (name : String) (exhaustive : Bool) (r : Result) : IO Unit := do
  IO.println s!"CMP {name} inputs={r.inputs} diff={r.diff} exhaustive={exhaustive}"
  for exampleLine in r.examples do
    IO.println s!"DIFF {name} {exampleLine}"

private def result_coveredTrade : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allTradeFacts do
    let a := KR.Act_010513.Art_178.coveredTrade f
    let b := KR.Act_010513.Art_178.Alt.coveredTrade f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showTradeFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "coveredTrade" true result_coveredTrade

private def result_item1Conduct : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allFraudulentMeansFacts do
    let a := KR.Act_010513.Art_178.item1Conduct f
    let b := KR.Act_010513.Art_178.Alt.item1Conduct f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showFraudulentMeansFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "item1Conduct" true result_item1Conduct

private def result_item2Conduct : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allMisstatementFacts do
    let a := KR.Act_010513.Art_178.item2Conduct f
    let b := KR.Act_010513.Art_178.Alt.item2Conduct f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showMisstatementFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "item2Conduct" true result_item2Conduct

private def result_item3Conduct : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allFalseQuoteFacts do
    let a := KR.Act_010513.Art_178.item3Conduct f
    let b := KR.Act_010513.Art_178.Alt.item3Conduct f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showFalseQuoteFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "item3Conduct" true result_item3Conduct

private def result_paragraphOneRequirements : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for trade in allTradeFacts do
    for relatedToTrade in allBool do
      for one in allFraudulentMeansFacts do
        for two in allMisstatementFacts do
          for three in allFalseQuoteFacts do
            let a := KR.Act_010513.Art_178.paragraphOneRequirements trade relatedToTrade one two three
            let b := KR.Act_010513.Art_178.Alt.paragraphOneRequirements trade relatedToTrade one two three
            inputs := inputs + 1
            if a != b then
              diff := diff + 1
              if examples.length < 5 then
                examples := s!"A={a} B={b} input=trade=({showTradeFacts trade}) relatedToTrade={relatedToTrade} one=({showFraudulentMeansFacts one}) two=({showMisstatementFacts two}) three=({showFalseQuoteFacts three})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "paragraphOneRequirements" true result_paragraphOneRequirements

private def result_paragraphTwoRequirements : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allParagraphTwoFacts do
    let a := KR.Act_010513.Art_178.paragraphTwoRequirements f
    let b := KR.Act_010513.Art_178.Alt.paragraphTwoRequirements f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showParagraphTwoFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "paragraphTwoRequirements" true result_paragraphTwoRequirements

private def reportTotal (rs : List Result) : IO Unit :=
  IO.println s!"CMP_TOTAL functions={rs.length} compared={rs.length} skipped=0 with_diff={(rs.filter fun r => r.diff != 0).length}"

#eval reportTotal [result_coveredTrade,
  result_item1Conduct,
  result_item2Conduct,
  result_item3Conduct,
  result_paragraphOneRequirements,
  result_paragraphTwoRequirements]

end KR.Act_010513.Art_178.Cmp

