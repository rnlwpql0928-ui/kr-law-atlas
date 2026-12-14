import LawSlice.KR.Act_010513.Art_204
import LawSlice.KR.Act_010513.Alt.Art_204

namespace KR.Act_010513.Art_204.Cmp

-- Compare BODY declarations from the signature on identical inputs.
-- All finite products up to 65536; otherwise both bases and all 1/2-bit flips.
-- Numeric samples: zero and neighbors of numbers in the attached SCOPE nodes.
-- shareCapitalBalanceBelowFiftyEok also samples 4999999999, 5000000000, 5000000001 (50 eok in won).
-- List arguments: the empty list, every one-element list and every two-element list.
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

def fromBitsMergerMethodFacts (row : List Bool) : MergerMethodFacts :=
  ⟨row[0]!, row[1]!⟩

def allMergerMethodFacts : List MergerMethodFacts :=
  (allBits 2).map fromBitsMergerMethodFacts

def renderMergerMethodFacts (x : MergerMethodFacts) : String :=
  String.intercalate ", " [s!"mergingEntityIsInvestmentCompany={x.mergingEntityIsInvestmentCompany}",
    s!"mergesByAbsorbingAnotherInvestmentCompanyWithSameCorporateDirectorAsThatInvestmentCompany={x.mergesByAbsorbingAnotherInvestmentCompanyWithSameCorporateDirectorAsThatInvestmentCompany}"]

def fromBitsMergingInvestmentCompanyFacts (row : List Bool) : MergingInvestmentCompanyFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allMergingInvestmentCompanyFacts : List MergingInvestmentCompanyFacts :=
  (allBits 4).map fromBitsMergingInvestmentCompanyFacts

def renderMergingInvestmentCompanyFacts (x : MergingInvestmentCompanyFacts) : String :=
  String.intercalate ", " [s!"nonPrivateInvestmentCompany={x.nonPrivateInvestmentCompany}",
    s!"canAdditionallyRaiseInvestmentWhileExisting={x.canAdditionallyRaiseInvestmentWhileExisting}",
    s!"shareCapitalBalanceBelowFiftyEokOnDayOneYearAfterIncorporation={x.shareCapitalBalanceBelowFiftyEokOnDayOneYearAfterIncorporation}",
    s!"shareCapitalBalanceContinuouslyBelowFiftyEokForOneMonthAfterOneYearFromIncorporation={x.shareCapitalBalanceContinuouslyBelowFiftyEokForOneMonthAfterOneYearFromIncorporation}"]

def sampleMergingInvestmentCompanyFactsList : List (List MergingInvestmentCompanyFacts) :=
  [] :: (allMergingInvestmentCompanyFacts.map (fun c => [c]) ++
    allMergingInvestmentCompanyFacts.flatMap (fun c1 => allMergingInvestmentCompanyFacts.map (fun c2 => [c1, c2])))

def renderMergingInvestmentCompanyFactsList (cs : List MergingInvestmentCompanyFacts) : String :=
  "[" ++ String.intercalate "; " (cs.map (fun c => "{" ++ renderMergingInvestmentCompanyFacts c ++ "}")) ++ "]"

def fromBitsSmallMergerExemptionFacts (row : List Bool) : SmallMergerExemptionFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!⟩

def allSmallMergerExemptionFacts : List SmallMergerExemptionFacts :=
  (allBits 5).map fromBitsSmallMergerExemptionFacts

def renderSmallMergerExemptionFacts (x : SmallMergerExemptionFacts) : String :=
  String.intercalate ", " [s!"investmentCompanyIntendsToMergeUnderAct204Paragraph1={x.investmentCompanyIntendsToMergeUnderAct204Paragraph1}",
    s!"sameCollectiveInvestmentVehicleTypeUnderAct229AmongThoseInvestmentCompanies={x.sameCollectiveInvestmentVehicleTypeUnderAct229AmongThoseInvestmentCompanies}",
    s!"similarInvestmentTargetAssetsEtcUnderCollectiveInvestmentRulesAmongThoseInvestmentCompanies={x.similarInvestmentTargetAssetsEtcUnderCollectiveInvestmentRulesAmongThoseInvestmentCompanies}",
    s!"obtainedFscConfirmationBeforeMergerOnMergerRatioAppropriateness={x.obtainedFscConfirmationBeforeMergerOnMergerRatioAppropriateness}",
    s!"obtainedFscConfirmationBeforeMergerOnOtherFscNotifiedMatters={x.obtainedFscConfirmationBeforeMergerOnOtherFscNotifiedMatters}"]

def fromBitsMergerResolutionFacts (row : List Bool) : MergerResolutionFacts :=
  ⟨row[0]!, row[1]!⟩

def allMergerResolutionFacts : List MergerResolutionFacts :=
  (allBits 2).map fromBitsMergerResolutionFacts

def renderMergerResolutionFacts (x : MergerResolutionFacts) : String :=
  String.intercalate ", " [s!"investmentCompanyIntendsToMergeUnderParagraph1={x.investmentCompanyIntendsToMergeUnderParagraph1}",
    s!"obtainedShareholdersMeetingResolutionUnderArticle201Paragraph2Proviso={x.obtainedShareholdersMeetingResolutionUnderArticle201Paragraph2Proviso}"]

def cmp_mergerMethodPermitted : Report :=
  compareRows (α := MergerMethodFacts) "mergerMethodPermitted"
    (allMergerMethodFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_204.mergerMethodPermitted f, KR.Act_010513.Art_204.Alt.mergerMethodPermitted f))
    (fun f => String.intercalate ", " [("f={" ++ renderMergerMethodFacts f ++ "}")]) true

#eval emitReport cmp_mergerMethodPermitted

def cmp_shareCapitalBalanceBelowFiftyEok : Report :=
  compareRows (α := Nat) "shareCapitalBalanceBelowFiftyEok"
    (([0, 1, 2, 49, 50, 51, 4999999999, 5000000000, 5000000001] : List Nat).map (fun shareCapitalBalanceWonOfNonPrivateInvestmentCompanyAbleToRaiseAdditionalInvestmentWhileExistingAtFirstAnniversaryOrDuringFollowingMonth => shareCapitalBalanceWonOfNonPrivateInvestmentCompanyAbleToRaiseAdditionalInvestmentWhileExistingAtFirstAnniversaryOrDuringFollowingMonth))
    (fun shareCapitalBalanceWonOfNonPrivateInvestmentCompanyAbleToRaiseAdditionalInvestmentWhileExistingAtFirstAnniversaryOrDuringFollowingMonth => (KR.Act_010513.Art_204.shareCapitalBalanceBelowFiftyEok shareCapitalBalanceWonOfNonPrivateInvestmentCompanyAbleToRaiseAdditionalInvestmentWhileExistingAtFirstAnniversaryOrDuringFollowingMonth, KR.Act_010513.Art_204.Alt.shareCapitalBalanceBelowFiftyEok shareCapitalBalanceWonOfNonPrivateInvestmentCompanyAbleToRaiseAdditionalInvestmentWhileExistingAtFirstAnniversaryOrDuringFollowingMonth))
    (fun shareCapitalBalanceWonOfNonPrivateInvestmentCompanyAbleToRaiseAdditionalInvestmentWhileExistingAtFirstAnniversaryOrDuringFollowingMonth => String.intercalate ", " [s!"shareCapitalBalanceWonOfNonPrivateInvestmentCompanyAbleToRaiseAdditionalInvestmentWhileExistingAtFirstAnniversaryOrDuringFollowingMonth={shareCapitalBalanceWonOfNonPrivateInvestmentCompanyAbleToRaiseAdditionalInvestmentWhileExistingAtFirstAnniversaryOrDuringFollowingMonth}"]) false

#eval emitReport cmp_shareCapitalBalanceBelowFiftyEok

def cmp_decree233_2SubitemA : Report :=
  compareRows (α := MergingInvestmentCompanyFacts) "decree233_2SubitemA"
    (allMergingInvestmentCompanyFacts.map (fun c => c))
    (fun c => (KR.Act_010513.Art_204.decree233_2SubitemA c, KR.Act_010513.Art_204.Alt.decree233_2SubitemA c))
    (fun c => String.intercalate ", " [("c={" ++ renderMergingInvestmentCompanyFacts c ++ "}")]) true

#eval emitReport cmp_decree233_2SubitemA

def cmp_decree233_2SubitemB : Report :=
  compareRows (α := MergingInvestmentCompanyFacts) "decree233_2SubitemB"
    (allMergingInvestmentCompanyFacts.map (fun c => c))
    (fun c => (KR.Act_010513.Art_204.decree233_2SubitemB c, KR.Act_010513.Art_204.Alt.decree233_2SubitemB c))
    (fun c => String.intercalate ", " [("c={" ++ renderMergingInvestmentCompanyFacts c ++ "}")]) true

#eval emitReport cmp_decree233_2SubitemB

def cmp_decree233_2Item1Company : Report :=
  compareRows (α := MergingInvestmentCompanyFacts) "decree233_2Item1Company"
    (allMergingInvestmentCompanyFacts.map (fun c => c))
    (fun c => (KR.Act_010513.Art_204.decree233_2Item1Company c, KR.Act_010513.Art_204.Alt.decree233_2Item1Company c))
    (fun c => String.intercalate ", " [("c={" ++ renderMergingInvestmentCompanyFacts c ++ "}")]) true

#eval emitReport cmp_decree233_2Item1Company

def cmp_decree233_2ExemptionGround : Report :=
  compareRows (α := List MergingInvestmentCompanyFacts × SmallMergerExemptionFacts) "decree233_2ExemptionGround"
    (sampleMergingInvestmentCompanyFactsList.flatMap (fun mergingCompanies => allSmallMergerExemptionFacts.map (fun f => (mergingCompanies, f))))
    (fun (mergingCompanies, f) => (KR.Act_010513.Art_204.decree233_2ExemptionGround mergingCompanies f, KR.Act_010513.Art_204.Alt.decree233_2ExemptionGround mergingCompanies f))
    (fun (mergingCompanies, f) => String.intercalate ", " [("mergingCompanies=" ++ renderMergingInvestmentCompanyFactsList mergingCompanies), ("f={" ++ renderSmallMergerExemptionFacts f ++ "}")]) false

#eval emitReport cmp_decree233_2ExemptionGround

def cmp_decree233_2ConfirmationSatisfied : Report :=
  compareRows (α := List MergingInvestmentCompanyFacts × SmallMergerExemptionFacts) "decree233_2ConfirmationSatisfied"
    (sampleMergingInvestmentCompanyFactsList.flatMap (fun mergingCompanies => allSmallMergerExemptionFacts.map (fun f => (mergingCompanies, f))))
    (fun (mergingCompanies, f) => (KR.Act_010513.Art_204.decree233_2ConfirmationSatisfied mergingCompanies f, KR.Act_010513.Art_204.Alt.decree233_2ConfirmationSatisfied mergingCompanies f))
    (fun (mergingCompanies, f) => String.intercalate ", " [("mergingCompanies=" ++ renderMergingInvestmentCompanyFactsList mergingCompanies), ("f={" ++ renderSmallMergerExemptionFacts f ++ "}")]) false

#eval emitReport cmp_decree233_2ConfirmationSatisfied

def cmp_decree233_2ExemptionRequirements : Report :=
  compareRows (α := List MergingInvestmentCompanyFacts × SmallMergerExemptionFacts) "decree233_2ExemptionRequirements"
    (sampleMergingInvestmentCompanyFactsList.flatMap (fun mergingCompanies => allSmallMergerExemptionFacts.map (fun f => (mergingCompanies, f))))
    (fun (mergingCompanies, f) => (KR.Act_010513.Art_204.decree233_2ExemptionRequirements mergingCompanies f, KR.Act_010513.Art_204.Alt.decree233_2ExemptionRequirements mergingCompanies f))
    (fun (mergingCompanies, f) => String.intercalate ", " [("mergingCompanies=" ++ renderMergingInvestmentCompanyFactsList mergingCompanies), ("f={" ++ renderSmallMergerExemptionFacts f ++ "}")]) false

#eval emitReport cmp_decree233_2ExemptionRequirements

def cmp_mergerShareholderResolutionDutySatisfied : Report :=
  compareRows (α := MergerResolutionFacts × List MergingInvestmentCompanyFacts × SmallMergerExemptionFacts) "mergerShareholderResolutionDutySatisfied"
    (allMergerResolutionFacts.flatMap (fun f => sampleMergingInvestmentCompanyFactsList.flatMap (fun mergingCompanies => allSmallMergerExemptionFacts.map (fun e => (f, mergingCompanies, e)))))
    (fun (f, mergingCompanies, e) => (KR.Act_010513.Art_204.mergerShareholderResolutionDutySatisfied f mergingCompanies e, KR.Act_010513.Art_204.Alt.mergerShareholderResolutionDutySatisfied f mergingCompanies e))
    (fun (f, mergingCompanies, e) => String.intercalate ", " [("f={" ++ renderMergerResolutionFacts f ++ "}"), ("mergingCompanies=" ++ renderMergingInvestmentCompanyFactsList mergingCompanies), ("e={" ++ renderSmallMergerExemptionFacts e ++ "}")]) false

#eval emitReport cmp_mergerShareholderResolutionDutySatisfied

#eval emitTotal [cmp_mergerMethodPermitted,
  cmp_shareCapitalBalanceBelowFiftyEok,
  cmp_decree233_2SubitemA,
  cmp_decree233_2SubitemB,
  cmp_decree233_2Item1Company,
  cmp_decree233_2ExemptionGround,
  cmp_decree233_2ConfirmationSatisfied,
  cmp_decree233_2ExemptionRequirements,
  cmp_mergerShareholderResolutionDutySatisfied]

end KR.Act_010513.Art_204.Cmp
