import LawSlice.KR.Act_010513.Art_208
import LawSlice.KR.Act_010513.Alt.Art_208

namespace KR.Act_010513.Art_208.Cmp

-- Compare BODY declarations from the signature on identical inputs.
-- All finite products up to 65536; otherwise both bases and all 1/2-bit flips.
-- Numeric samples: zero and neighbors of numbers in the attached SCOPE nodes.
def allBits : Nat → List (List Bool)
  | 0 => [[]]
  | n+1 => [true, false].flatMap (fun b => (allBits n).map (fun bs => b :: bs))

def sampleBits (n : Nat) : List (List Bool) :=
  let indices := List.range n
  let singles := indices.map (fun i => [i])
  let pairs := indices.flatMap (fun i =>
    (indices.filter (fun j => decide (i < j))).map (fun j => [i, j]))
  [true, false].flatMap (fun base =>
    ([] :: (singles ++ pairs)).map (fun flips =>
      indices.map (fun i => if flips.contains i then !base else base)))

structure Report where
  name : String
  inputs : Nat
  different : Nat
  isExhaustive : Bool
  examples : List String

def compareRows (name : String) (rows : List α) (evaluate : α → Bool × Bool)
    (render : α → String) (isExhaustive : Bool) : Report := Id.run do
  let mut diff := 0
  let mut examples : List String := []
  for x in rows do
    let (a, b) := evaluate x
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := examples ++ [s!"DIFF {name} A={a} B={b} input={render x}"]
  return ⟨name, rows.length, diff, isExhaustive, examples⟩

def emitReport (r : Report) : IO Unit := do
  IO.println s!"CMP {r.name} inputs={r.inputs} diff={r.different} exhaustive={r.isExhaustive}"
  for line in r.examples do
    IO.println line

def emitTotal (rs : List Report) : IO Unit :=
  IO.println s!"CMP_TOTAL functions={rs.length} compared={rs.length} skipped=0 with_diff={(rs.filter (fun r => r.different != 0)).length}"

def fromBitsMemberRightsFacts (row : List Bool) : MemberRightsFacts :=
  ⟨row[0]!, row[1]!⟩

def allMemberRightsFacts : List MemberRightsFacts :=
  (allBits 2).map fromBitsMemberRightsFacts

def renderMemberRightsFacts (x : MemberRightsFacts) : String :=
  String.intercalate ", " [s!"memberOfInvestmentLlc={x.memberOfInvestmentLlc}",
    s!"rightsEqualAccordingToNumberOfEquitySecuritiesForReturnOfContributionAmountAndProfitDistributionEtc={x.rightsEqualAccordingToNumberOfEquitySecuritiesForReturnOfContributionAmountAndProfitDistributionEtc}"]

def fromBitsDecree235EquitySecurityStatementFacts (row : List Bool) : Decree235EquitySecurityStatementFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!, row[7]!⟩

def allDecree235EquitySecurityStatementFacts : List Decree235EquitySecurityStatementFacts :=
  (allBits 8).map fromBitsDecree235EquitySecurityStatementFacts

def renderDecree235EquitySecurityStatementFacts (x : Decree235EquitySecurityStatementFacts) : String :=
  String.intercalate ", " [s!"symbolAndNumberStated={x.symbolAndNumberStated}",
    s!"timeOfDistributionOfProfitsEtcStated={x.timeOfDistributionOfProfitsEtcStated}",
    s!"nonRedeemableEquitySecurity={x.nonRedeemableEquitySecurity}",
    s!"redemptionConditionsOfEquitySecurityStated={x.redemptionConditionsOfEquitySecurityStated}",
    s!"statementThatRedemptionCannotBeRequestedStated={x.statementThatRedemptionCannotBeRequestedStated}",
    s!"durationOfExistenceFixed={x.durationOfExistenceFixed}",
    s!"thatDurationOfExistenceStated={x.thatDurationOfExistenceStated}",
    s!"nameOfInvestmentDealerOrInvestmentBrokerThatSoldThatEquitySecurityStated={x.nameOfInvestmentDealerOrInvestmentBrokerThatSoldThatEquitySecurityStated}"]

def fromBitsEquitySecurityStatementFacts (row : List Bool) : EquitySecurityStatementFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!, row[7]!⟩

def allEquitySecurityStatementFacts : List EquitySecurityStatementFacts :=
  (allBits 8).map fromBitsEquitySecurityStatementFacts

def renderEquitySecurityStatementFacts (x : EquitySecurityStatementFacts) : String :=
  String.intercalate ", " [s!"equitySecurityOfInvestmentLlc={x.equitySecurityOfInvestmentLlc}",
    s!"tradeNameOfCompanyStated={x.tradeNameOfCompanyStated}",
    s!"dateOfEstablishmentOfCompanyStated={x.dateOfEstablishmentOfCompanyStated}",
    s!"issueDateOfEquitySecurityStated={x.issueDateOfEquitySecurityStated}",
    s!"memberIsCorporation={x.memberIsCorporation}",
    s!"nameOfInvestmentLlcMemberStated={x.nameOfInvestmentLlcMemberStated}",
    s!"tradeNameOfCorporateInvestmentLlcMemberStated={x.tradeNameOfCorporateInvestmentLlcMemberStated}",
    s!"corporateDirectorUnderArticle209Para1AffixedNameAndSealOrSigned={x.corporateDirectorUnderArticle209Para1AffixedNameAndSealOrSigned}"]

def fromBitsIncorporatedArticle196Facts (row : List Bool) : IncorporatedArticle196Facts :=
  ⟨row[0]!, row[1]!⟩

def allIncorporatedArticle196Facts : List IncorporatedArticle196Facts :=
  (allBits 2).map fromBitsIncorporatedArticle196Facts

def renderIncorporatedArticle196Facts (x : IncorporatedArticle196Facts) : String :=
  String.intercalate ", " [s!"equitySecurityOfInvestmentLlc={x.equitySecurityOfInvestmentLlc}",
    s!"article196ExceptPara2SatisfiedForEquitySecuritiesOfInvestmentLlcWithSubstitutedTerms={x.article196ExceptPara2SatisfiedForEquitySecuritiesOfInvestmentLlcWithSubstitutedTerms}"]

def cmp_memberEqualRightsSatisfied : Report :=
  compareRows (α := MemberRightsFacts) "memberEqualRightsSatisfied"
    (allMemberRightsFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_208.memberEqualRightsSatisfied f, KR.Act_010513.Art_208.Alt.memberEqualRightsSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderMemberRightsFacts f ++ "}")]) true

#eval emitReport cmp_memberEqualRightsSatisfied

def cmp_decree235RedemptionConditionStated : Report :=
  compareRows (α := Decree235EquitySecurityStatementFacts) "decree235RedemptionConditionStated"
    (allDecree235EquitySecurityStatementFacts.map (fun d => d))
    (fun d => (KR.Act_010513.Art_208.decree235RedemptionConditionStated d, KR.Act_010513.Art_208.Alt.decree235RedemptionConditionStated d))
    (fun d => String.intercalate ", " [("d={" ++ renderDecree235EquitySecurityStatementFacts d ++ "}")]) true

#eval emitReport cmp_decree235RedemptionConditionStated

def cmp_decree235DurationStated : Report :=
  compareRows (α := Decree235EquitySecurityStatementFacts) "decree235DurationStated"
    (allDecree235EquitySecurityStatementFacts.map (fun d => d))
    (fun d => (KR.Act_010513.Art_208.decree235DurationStated d, KR.Act_010513.Art_208.Alt.decree235DurationStated d))
    (fun d => String.intercalate ", " [("d={" ++ renderDecree235EquitySecurityStatementFacts d ++ "}")]) true

#eval emitReport cmp_decree235DurationStated

def cmp_decree235MattersStated : Report :=
  compareRows (α := Decree235EquitySecurityStatementFacts) "decree235MattersStated"
    (allDecree235EquitySecurityStatementFacts.map (fun d => d))
    (fun d => (KR.Act_010513.Art_208.decree235MattersStated d, KR.Act_010513.Art_208.Alt.decree235MattersStated d))
    (fun d => String.intercalate ", " [("d={" ++ renderDecree235EquitySecurityStatementFacts d ++ "}")]) true

#eval emitReport cmp_decree235MattersStated

def cmp_memberNameItemStated : Report :=
  compareRows (α := EquitySecurityStatementFacts) "memberNameItemStated"
    (allEquitySecurityStatementFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_208.memberNameItemStated f, KR.Act_010513.Art_208.Alt.memberNameItemStated f))
    (fun f => String.intercalate ", " [("f={" ++ renderEquitySecurityStatementFacts f ++ "}")]) true

#eval emitReport cmp_memberNameItemStated

def cmp_equitySecurityStatementAndSignatureSatisfied : Report :=
  compareRows (α := EquitySecurityStatementFacts × Decree235EquitySecurityStatementFacts) "equitySecurityStatementAndSignatureSatisfied"
    (allEquitySecurityStatementFacts.flatMap (fun f => allDecree235EquitySecurityStatementFacts.map (fun d => (f, d))))
    (fun (f, d) => (KR.Act_010513.Art_208.equitySecurityStatementAndSignatureSatisfied f d, KR.Act_010513.Art_208.Alt.equitySecurityStatementAndSignatureSatisfied f d))
    (fun (f, d) => String.intercalate ", " [("f={" ++ renderEquitySecurityStatementFacts f ++ "}"), ("d={" ++ renderDecree235EquitySecurityStatementFacts d ++ "}")]) true

#eval emitReport cmp_equitySecurityStatementAndSignatureSatisfied

def cmp_incorporatedArticle196Satisfied : Report :=
  compareRows (α := IncorporatedArticle196Facts) "incorporatedArticle196Satisfied"
    (allIncorporatedArticle196Facts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_208.incorporatedArticle196Satisfied f, KR.Act_010513.Art_208.Alt.incorporatedArticle196Satisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderIncorporatedArticle196Facts f ++ "}")]) true

#eval emitReport cmp_incorporatedArticle196Satisfied

#eval emitTotal [cmp_memberEqualRightsSatisfied,
  cmp_decree235RedemptionConditionStated,
  cmp_decree235DurationStated,
  cmp_decree235MattersStated,
  cmp_memberNameItemStated,
  cmp_equitySecurityStatementAndSignatureSatisfied,
  cmp_incorporatedArticle196Satisfied]

end KR.Act_010513.Art_208.Cmp
