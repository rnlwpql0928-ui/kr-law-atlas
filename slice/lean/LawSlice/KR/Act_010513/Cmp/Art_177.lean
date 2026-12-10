import LawSlice.KR.Act_010513.Art_177
import LawSlice.KR.Act_010513.Alt.Art_177

namespace KR.Act_010513.Art_177.Cmp

private def boolValues : List Bool := [true, false]

private def compensationInputs : List CompensationFacts :=
  boolValues.flatMap fun b1 =>
  boolValues.flatMap fun b2 =>
  boolValues.flatMap fun b3 =>
  boolValues.flatMap fun b4 =>
  boolValues.flatMap fun b5 =>
  boolValues.flatMap fun b6 =>
  boolValues.flatMap fun b7 =>
  boolValues.flatMap fun b8 =>
  boolValues.flatMap fun b9 =>
  boolValues.flatMap fun b10 =>
  boolValues.flatMap fun b11 =>
  boolValues.map fun b12 =>
  {
    actorViolatedArticle176 := b1
    violationIsAnyArticle176Para4Item := b2
    item1TradedOrEntrustedRelevantSecurityOrDerivativeAtViolationPrice := b3
    item1LossFromTradeOrEntrustment := b4
    item2PriceOfOtherSecurityOrDerivativeOrTheirUnderlyingAffectedByViolation := b5
    item2TradedOrEntrustedThatAsset := b6
    item2LossFromTradeOrEntrustment := b7
    item3RightsExerciseOrConditionFulfillmentDeterminedByPriceOrValueAtSpecificTime := b8
    item3MoneyEtcSettledByPriceOrValueAtSpecificTime := b9
    item3HeldThatSecurityOrDerivative := b10
    item3DeterminedOrSettledByPriceOrValueFormedByViolation := b11
    item3LossFromThatDeterminationOrSettlement := b12
  }

private def limitationInputs : List LimitationFacts :=
  boolValues.flatMap fun b1 =>
  boolValues.flatMap fun b2 =>
  boolValues.flatMap fun b3 =>
  boolValues.flatMap fun b4 =>
  boolValues.map fun b5 =>
  {
    claimUnderParagraphOne := b1
    twoYearsSinceKnowledgeElapsed := b2
    notExercisedWithinKnowledgePeriod := b3
    fiveYearsSinceActElapsed := b4
    notExercisedWithinActPeriod := b5
  }

-- SCOPE_Art_177.tsv, node 177-2: 1, 176, 2, 5, 2018, 3, 27.
-- Include cross-reference and amendment-date numbers as well as durations.
-- Union of 0 and each literal's predecessor, value and successor.
private def natInputs : List Nat :=
  [0, 1, 2, 3, 4, 5, 6, 26, 27, 28, 175, 176, 177, 2017, 2018, 2019]

private def showCompensation (f : CompensationFacts) : String :=
  String.intercalate ", " [
    s!"actorViolatedArticle176={f.actorViolatedArticle176}",
    s!"violationIsAnyArticle176Para4Item={f.violationIsAnyArticle176Para4Item}",
    s!"item1TradedOrEntrustedRelevantSecurityOrDerivativeAtViolationPrice={f.item1TradedOrEntrustedRelevantSecurityOrDerivativeAtViolationPrice}",
    s!"item1LossFromTradeOrEntrustment={f.item1LossFromTradeOrEntrustment}",
    s!"item2PriceOfOtherSecurityOrDerivativeOrTheirUnderlyingAffectedByViolation={f.item2PriceOfOtherSecurityOrDerivativeOrTheirUnderlyingAffectedByViolation}",
    s!"item2TradedOrEntrustedThatAsset={f.item2TradedOrEntrustedThatAsset}",
    s!"item2LossFromTradeOrEntrustment={f.item2LossFromTradeOrEntrustment}",
    s!"item3RightsExerciseOrConditionFulfillmentDeterminedByPriceOrValueAtSpecificTime={f.item3RightsExerciseOrConditionFulfillmentDeterminedByPriceOrValueAtSpecificTime}",
    s!"item3MoneyEtcSettledByPriceOrValueAtSpecificTime={f.item3MoneyEtcSettledByPriceOrValueAtSpecificTime}",
    s!"item3HeldThatSecurityOrDerivative={f.item3HeldThatSecurityOrDerivative}",
    s!"item3DeterminedOrSettledByPriceOrValueFormedByViolation={f.item3DeterminedOrSettledByPriceOrValueFormedByViolation}",
    s!"item3LossFromThatDeterminationOrSettlement={f.item3LossFromThatDeterminationOrSettlement}"
  ]

private def showLimitation (f : LimitationFacts) : String :=
  String.intercalate ", " [
    s!"claimUnderParagraphOne={f.claimUnderParagraphOne}",
    s!"twoYearsSinceKnowledgeElapsed={f.twoYearsSinceKnowledgeElapsed}",
    s!"notExercisedWithinKnowledgePeriod={f.notExercisedWithinKnowledgePeriod}",
    s!"fiveYearsSinceActElapsed={f.fiveYearsSinceActElapsed}",
    s!"notExercisedWithinActPeriod={f.notExercisedWithinActPeriod}"
  ]

private structure Comparison where
  name : String
  inputs : Nat
  diff : Nat
  exhaustive : Bool
  examples : List String

private def compareInputs {α : Type} (name : String) (inputs : List α)
    (a b : α → Bool) (showInput : α → String) (exhaustive : Bool) : Comparison :=
  let diffs := inputs.filter (fun x => a x != b x)
  { name := name
    inputs := inputs.length
    diff := diffs.length
    exhaustive := exhaustive
    examples := (diffs.take 5).map (fun x =>
      s!"DIFF {name} A={a x} B={b x} input={showInput x}") }

private def report (c : Comparison) : IO Unit := do
  IO.println s!"CMP {c.name} inputs={c.inputs} diff={c.diff} exhaustive={c.exhaustive}"
  for exampleLine in c.examples do
    IO.println exampleLine

private def cmp_item1Loss : Comparison :=
  compareInputs "item1Loss" compensationInputs
    KR.Act_010513.Art_177.item1Loss KR.Act_010513.Art_177.Alt.item1Loss
    showCompensation true

#eval report cmp_item1Loss

private def cmp_item2Loss : Comparison :=
  compareInputs "item2Loss" compensationInputs
    KR.Act_010513.Art_177.item2Loss KR.Act_010513.Art_177.Alt.item2Loss
    showCompensation true

#eval report cmp_item2Loss

private def cmp_item3Loss : Comparison :=
  compareInputs "item3Loss" compensationInputs
    KR.Act_010513.Art_177.item3Loss KR.Act_010513.Art_177.Alt.item3Loss
    showCompensation true

#eval report cmp_item3Loss

private def cmp_compensationRequirements : Comparison :=
  compareInputs "compensationRequirements" compensationInputs
    KR.Act_010513.Art_177.compensationRequirements KR.Act_010513.Art_177.Alt.compensationRequirements
    showCompensation true

#eval report cmp_compensationRequirements

private def cmp_knowledgeTwoYearsElapsed : Comparison :=
  compareInputs "knowledgeTwoYearsElapsed" natInputs
    KR.Act_010513.Art_177.knowledgeTwoYearsElapsed KR.Act_010513.Art_177.Alt.knowledgeTwoYearsElapsed
    (fun n => s!"completedYearsSinceKnowledge={n}") false

#eval report cmp_knowledgeTwoYearsElapsed

private def cmp_actFiveYearsElapsed : Comparison :=
  compareInputs "actFiveYearsElapsed" natInputs
    KR.Act_010513.Art_177.actFiveYearsElapsed KR.Act_010513.Art_177.Alt.actFiveYearsElapsed
    (fun n => s!"completedYearsSinceAct={n}") false

#eval report cmp_actFiveYearsElapsed

private def cmp_knowledgeLimitation : Comparison :=
  compareInputs "knowledgeLimitation" limitationInputs
    KR.Act_010513.Art_177.knowledgeLimitation KR.Act_010513.Art_177.Alt.knowledgeLimitation
    showLimitation true

#eval report cmp_knowledgeLimitation

private def cmp_actLimitation : Comparison :=
  compareInputs "actLimitation" limitationInputs
    KR.Act_010513.Art_177.actLimitation KR.Act_010513.Art_177.Alt.actLimitation
    showLimitation true

#eval report cmp_actLimitation

private def cmp_limitationExpired : Comparison :=
  compareInputs "limitationExpired" limitationInputs
    KR.Act_010513.Art_177.limitationExpired KR.Act_010513.Art_177.Alt.limitationExpired
    showLimitation true

#eval report cmp_limitationExpired

private def comparisons : List Comparison :=
  [cmp_item1Loss,
    cmp_item2Loss,
    cmp_item3Loss,
    cmp_compensationRequirements,
    cmp_knowledgeTwoYearsElapsed,
    cmp_actFiveYearsElapsed,
    cmp_knowledgeLimitation,
    cmp_actLimitation,
    cmp_limitationExpired]

#eval IO.println s!"CMP_TOTAL functions={comparisons.length} compared={comparisons.length} skipped=0 with_diff={(comparisons.filter (fun c => c.diff != 0)).length}"

end KR.Act_010513.Art_177.Cmp
