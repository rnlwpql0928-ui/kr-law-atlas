import LawSlice.KR.Act_010513.Art_179
import LawSlice.KR.Act_010513.Alt.Art_179

namespace KR.Act_010513.Art_179.Cmp

-- All Boolean fields are independent; bit i is the i-th field in signature order.
private def bitAt (mask index : Nat) : Bool :=
  mask / (2 ^ index) % 2 == 1

private def decodeCompensationFacts (mask : Nat) : CompensationFacts :=
  { actorViolatedArticle178 := bitAt mask 0
    , financialInvestmentProductSaleOrPurchase := bitAt mask 1
    , otherFinancialInvestmentProductTransaction := bitAt mask 2
    , securityPublicOffering := bitAt mask 3
    , securityPrivatePlacement := bitAt mask 4
    , securitySaleOffering := bitAt mask 5
    , transactionCausedByViolation := bitAt mask 6
    , lossRelatedToThatTransaction := bitAt mask 7 }

private def allCompensationFacts : List CompensationFacts :=
  (List.range (2 ^ 8)).map decodeCompensationFacts

private def showCompensationFacts (x : CompensationFacts) : String :=
  String.intercalate ", " [s!"actorViolatedArticle178={x.actorViolatedArticle178}",
    s!"financialInvestmentProductSaleOrPurchase={x.financialInvestmentProductSaleOrPurchase}",
    s!"otherFinancialInvestmentProductTransaction={x.otherFinancialInvestmentProductTransaction}",
    s!"securityPublicOffering={x.securityPublicOffering}",
    s!"securityPrivatePlacement={x.securityPrivatePlacement}",
    s!"securitySaleOffering={x.securitySaleOffering}",
    s!"transactionCausedByViolation={x.transactionCausedByViolation}",
    s!"lossRelatedToThatTransaction={x.lossRelatedToThatTransaction}"]

private def decodeLimitationFacts (mask : Nat) : LimitationFacts :=
  { claimUnderParagraphOne := bitAt mask 0
    , twoYearsSinceKnowledgeElapsed := bitAt mask 1
    , notExercisedWithinKnowledgePeriod := bitAt mask 2
    , fiveYearsSinceActElapsed := bitAt mask 3
    , notExercisedWithinActPeriod := bitAt mask 4 }

private def allLimitationFacts : List LimitationFacts :=
  (List.range (2 ^ 5)).map decodeLimitationFacts

private def showLimitationFacts (x : LimitationFacts) : String :=
  String.intercalate ", " [s!"claimUnderParagraphOne={x.claimUnderParagraphOne}",
    s!"twoYearsSinceKnowledgeElapsed={x.twoYearsSinceKnowledgeElapsed}",
    s!"notExercisedWithinKnowledgePeriod={x.notExercisedWithinKnowledgePeriod}",
    s!"fiveYearsSinceActElapsed={x.fiveYearsSinceActElapsed}",
    s!"notExercisedWithinActPeriod={x.notExercisedWithinActPeriod}"]

-- Node 179-2: include 0 and the neighbors of each number in the text,
-- including article references and the amendment date; deduplicated.
private def sampledNat : List Nat :=
  [0, 1, 2, 3, 4, 5, 6, 26, 27, 28, 177, 178, 179, 2017, 2018, 2019]

private structure Result where
  inputs : Nat
  diff : Nat
  examples : List String

private def report (name : String) (exhaustive : Bool) (r : Result) : IO Unit := do
  IO.println s!"CMP {name} inputs={r.inputs} diff={r.diff} exhaustive={exhaustive}"
  for exampleLine in r.examples do
    IO.println s!"DIFF {name} {exampleLine}"

private def result_compensationRequirements : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allCompensationFacts do
    let a := KR.Act_010513.Art_179.compensationRequirements f
    let b := KR.Act_010513.Art_179.Alt.compensationRequirements f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showCompensationFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "compensationRequirements" true result_compensationRequirements

private def result_knowledgeTwoYearsElapsed : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for completedYearsSinceKnowledge in sampledNat do
    let a := KR.Act_010513.Art_179.knowledgeTwoYearsElapsed completedYearsSinceKnowledge
    let b := KR.Act_010513.Art_179.Alt.knowledgeTwoYearsElapsed completedYearsSinceKnowledge
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=completedYearsSinceKnowledge={completedYearsSinceKnowledge}" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "knowledgeTwoYearsElapsed" false result_knowledgeTwoYearsElapsed

private def result_actFiveYearsElapsed : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for completedYearsSinceAct in sampledNat do
    let a := KR.Act_010513.Art_179.actFiveYearsElapsed completedYearsSinceAct
    let b := KR.Act_010513.Art_179.Alt.actFiveYearsElapsed completedYearsSinceAct
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=completedYearsSinceAct={completedYearsSinceAct}" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "actFiveYearsElapsed" false result_actFiveYearsElapsed

private def result_knowledgeLimitation : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allLimitationFacts do
    let a := KR.Act_010513.Art_179.knowledgeLimitation f
    let b := KR.Act_010513.Art_179.Alt.knowledgeLimitation f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showLimitationFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "knowledgeLimitation" true result_knowledgeLimitation

private def result_actLimitation : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allLimitationFacts do
    let a := KR.Act_010513.Art_179.actLimitation f
    let b := KR.Act_010513.Art_179.Alt.actLimitation f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showLimitationFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "actLimitation" true result_actLimitation

private def result_limitationExpired : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allLimitationFacts do
    let a := KR.Act_010513.Art_179.limitationExpired f
    let b := KR.Act_010513.Art_179.Alt.limitationExpired f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showLimitationFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "limitationExpired" true result_limitationExpired

private def reportTotal (rs : List Result) : IO Unit :=
  IO.println s!"CMP_TOTAL functions={rs.length} compared={rs.length} skipped=0 with_diff={(rs.filter fun r => r.diff != 0).length}"

#eval reportTotal [result_compensationRequirements,
  result_knowledgeTwoYearsElapsed,
  result_actFiveYearsElapsed,
  result_knowledgeLimitation,
  result_actLimitation,
  result_limitationExpired]

end KR.Act_010513.Art_179.Cmp

