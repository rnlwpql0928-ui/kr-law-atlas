import LawSlice.KR.Act_010513.Art_175
import LawSlice.KR.Act_010513.Alt.Art_175

namespace KR.Act_010513.Art_175.Cmp

open KR.Act_010513.Art_175

-- Cartesian Bool enumeration, with radius-two samples around both constant assignments.
private def allBits : Nat → List (Array Bool)
  | 0 => [#[]]
  | n + 1 => (allBits n).flatMap fun bs => [bs.push true, bs.push false]

private def nearBits (width : Nat) : List (Array Bool) :=
  [true, false].flatMap fun base =>
    let make := fun (flips : List Nat) =>
      (List.range width).toArray.map fun i => if flips.contains i then !base else base
    [make []] ++
      (List.range width).map (fun i => make [i]) ++
      (List.range width).flatMap (fun i =>
        ((List.range width).filter (fun j => decide (i < j))).map (fun j => make [i, j]))

private structure Comparison where
  name : String
  exhaustive : Bool
  inputs : Nat
  diff : Nat
  examples : List String

private def compareInputs {Input : Type} (name : String) (exhaustive : Bool)
    (inputs : List Input) (test : Input → Bool × Bool) (render : Input → String) : Comparison := Id.run do
  let mut diff := 0
  let mut examples : List String := []
  for input in inputs do
    let (a, b) := test input
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := examples ++ [s!"DIFF {name} A={a} B={b} input={render input}"]
  return { name := name, exhaustive := exhaustive, inputs := inputs.length, diff := diff, examples := examples }

private def emit (r : Comparison) : IO Unit := do
  IO.println s!"CMP {r.name} inputs={r.inputs} diff={r.diff} exhaustive={r.exhaustive}"
  for exampleLine in r.examples do
    IO.println exampleLine

private def emitTotal (rs : List Comparison) (skipped : Nat) : IO Unit :=
  IO.println s!"CMP_TOTAL functions={rs.length + skipped} compared={rs.length} skipped={skipped} with_diff={(rs.filter (fun r => r.diff != 0)).length}"

private def makeCompensationFacts (bits : Array Bool) (offset : Nat) : CompensationFacts :=
  {
    actorViolatedArticle174 := bits[offset + 0]!
    claimantTradedRelevantSpecificSecurities := bits[offset + 1]!
    claimantSufferedLoss := bits[offset + 2]!
    lossRelatedToTrade := bits[offset + 3]!
  }

private def renderCompensationFacts (f : CompensationFacts) : String :=
  "{" ++ String.intercalate ", " [
    "actorViolatedArticle174=" ++ (toString f.actorViolatedArticle174),
    "claimantTradedRelevantSpecificSecurities=" ++ (toString f.claimantTradedRelevantSpecificSecurities),
    "claimantSufferedLoss=" ++ (toString f.claimantSufferedLoss),
    "lossRelatedToTrade=" ++ (toString f.lossRelatedToTrade)
  ] ++ "}"

private def makeLimitationFacts (bits : Array Bool) (offset : Nat) : LimitationFacts :=
  {
    claimUnderParagraphOne := bits[offset + 0]!
    twoYearsSinceKnowledgeElapsed := bits[offset + 1]!
    notExercisedWithinKnowledgePeriod := bits[offset + 2]!
    fiveYearsSinceActElapsed := bits[offset + 3]!
    notExercisedWithinActPeriod := bits[offset + 4]!
  }

private def renderLimitationFacts (f : LimitationFacts) : String :=
  "{" ++ String.intercalate ", " [
    "claimUnderParagraphOne=" ++ (toString f.claimUnderParagraphOne),
    "twoYearsSinceKnowledgeElapsed=" ++ (toString f.twoYearsSinceKnowledgeElapsed),
    "notExercisedWithinKnowledgePeriod=" ++ (toString f.notExercisedWithinKnowledgePeriod),
    "fiveYearsSinceActElapsed=" ++ (toString f.fiveYearsSinceActElapsed),
    "notExercisedWithinActPeriod=" ++ (toString f.notExercisedWithinActPeriod)
  ] ++ "}"

private def inputs_compensationRequirements : List (CompensationFacts) :=
  (allBits 4).map fun bits => makeCompensationFacts bits (0)

private def cmp_compensationRequirements : Comparison :=
  compareInputs "compensationRequirements" true inputs_compensationRequirements
    (fun f => (compensationRequirements f, Alt.compensationRequirements f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderCompensationFacts f)])

#eval emit cmp_compensationRequirements

-- Numeric samples include every printed number in the bound nodes (also citations and amendment dates).
private def inputs_knowledgeTwoYearsElapsed : List (Nat) :=
  [0, 1, 2, 3, 4, 5, 6, 26, 27, 28, 173, 174, 175, 2017, 2018, 2019]

private def cmp_knowledgeTwoYearsElapsed : Comparison :=
  compareInputs "knowledgeTwoYearsElapsed" false inputs_knowledgeTwoYearsElapsed
    (fun completedYearsSinceKnowledge => (knowledgeTwoYearsElapsed completedYearsSinceKnowledge, Alt.knowledgeTwoYearsElapsed completedYearsSinceKnowledge))
    (fun completedYearsSinceKnowledge => String.intercalate ", " [
        "completedYearsSinceKnowledge=" ++ (toString completedYearsSinceKnowledge)])

#eval emit cmp_knowledgeTwoYearsElapsed

-- Numeric samples include every printed number in the bound nodes (also citations and amendment dates).
private def inputs_actFiveYearsElapsed : List (Nat) :=
  [0, 1, 2, 3, 4, 5, 6, 26, 27, 28, 173, 174, 175, 2017, 2018, 2019]

private def cmp_actFiveYearsElapsed : Comparison :=
  compareInputs "actFiveYearsElapsed" false inputs_actFiveYearsElapsed
    (fun completedYearsSinceAct => (actFiveYearsElapsed completedYearsSinceAct, Alt.actFiveYearsElapsed completedYearsSinceAct))
    (fun completedYearsSinceAct => String.intercalate ", " [
        "completedYearsSinceAct=" ++ (toString completedYearsSinceAct)])

#eval emit cmp_actFiveYearsElapsed

private def inputs_knowledgeLimitation : List (LimitationFacts) :=
  (allBits 5).map fun bits => makeLimitationFacts bits (0)

private def cmp_knowledgeLimitation : Comparison :=
  compareInputs "knowledgeLimitation" true inputs_knowledgeLimitation
    (fun f => (knowledgeLimitation f, Alt.knowledgeLimitation f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderLimitationFacts f)])

#eval emit cmp_knowledgeLimitation

private def inputs_actLimitation : List (LimitationFacts) :=
  (allBits 5).map fun bits => makeLimitationFacts bits (0)

private def cmp_actLimitation : Comparison :=
  compareInputs "actLimitation" true inputs_actLimitation
    (fun f => (actLimitation f, Alt.actLimitation f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderLimitationFacts f)])

#eval emit cmp_actLimitation

private def inputs_limitationExpired : List (LimitationFacts) :=
  (allBits 5).map fun bits => makeLimitationFacts bits (0)

private def cmp_limitationExpired : Comparison :=
  compareInputs "limitationExpired" true inputs_limitationExpired
    (fun f => (limitationExpired f, Alt.limitationExpired f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderLimitationFacts f)])

#eval emit cmp_limitationExpired

#eval emitTotal [
  cmp_compensationRequirements,
  cmp_knowledgeTwoYearsElapsed,
  cmp_actFiveYearsElapsed,
  cmp_knowledgeLimitation,
  cmp_actLimitation,
  cmp_limitationExpired
] 0

end KR.Act_010513.Art_175.Cmp
