import LawSlice.KR.Act_010513.Art_173
import LawSlice.KR.Act_010513.Alt.Art_173

namespace KR.Act_010513.Art_173.Cmp

set_option maxRecDepth 4096
set_option maxHeartbeats 0

-- Indices for every field, including fields inside structures.
-- Bool: 0 = true, 1 = false. Nat/List: index into the sample list.
private def allRows : List Nat -> List (List Nat)
  | [] => [[]]
  | n :: ns =>
    let tail := allRows ns
    (List.range n).flatMap fun i => tail.map (i :: ·)

-- Every row obtained by changing at most k distinct fields.
private def nearRows : List Nat -> List Nat -> Nat -> List (List Nat)
  | [], _, _ => [[]]
  | n :: ns, b :: bs, k =>
    let same := (nearRows ns bs k).map (b :: ·)
    if k == 0 then same
    else
      let tail := nearRows ns bs (k - 1)
      same ++ ((List.range n).filter (· != b)).flatMap (fun i => tail.map (i :: ·))
  | _, _, _ => []

private def distance : List Nat -> List Nat -> Nat
  | a :: restA, b :: restB => (if a == b then 0 else 1) + distance restA restB
  | _, _ => 0

private def selectRows (sizes high low : List Nat) : List (List Nat) :=
  if sizes.foldl (· * ·) 1 <= 65536 then allRows sizes
  else nearRows sizes high 2 ++
    (nearRows sizes low 2).filter (fun row => distance row high > 2)

-- All Bool lists of length 0, 1, 2; additionally the 5-day boundary.
-- Index 1 is a six-day, all-false list for the sparse mixed-input cases.
private def dayLists : List (List Bool) :=
  [[], [false, false, false, false, false, false],
   [true], [false], [true, true], [true, false], [false, true], [false, false],
   [false, false, false, false], [false, false, false, false, false]]

private structure CmpResult where
  inputs : Nat
  diffs : Nat
  samples : Array String

private def compareRows (name : String) (rows : List (List Nat))
    (evaluate : List Nat -> Bool × Bool × (Unit -> String)) : CmpResult := Id.run do
  let mut count := 0
  let mut diffs := 0
  let mut samples : Array String := #[]
  for row in rows do
    count := count + 1
    let (a, b, describe) := evaluate row
    if a != b then
      diffs := diffs + 1
      if samples.size < 5 then
        samples := samples.push s!"DIFF {name} A={a} B={b} input={describe ()}"
  return { inputs := count, diffs := diffs, samples := samples }

private def emit (name : String) (exhaustive : Bool) (r : CmpResult) : IO Unit := do
  IO.println s!"CMP {name} inputs={r.inputs} diff={r.diffs} exhaustive={exhaustive}"
  for sample in r.samples do IO.println sample


-- nodes: KR:decree:010817:20261209#200-1
private def result_excludedReportDay : CmpResult :=
  compareRows "excludedReportDay" (selectRows [2] [0] [1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let v0 : Bool := c0
    let a := KR.Act_010513.Art_173.excludedReportDay v0
    let b := KR.Act_010513.Art_173.Alt.excludedReportDay v0
    (a, b, fun _ => String.intercalate ", " [
      "art153Day=" ++ toString c0])

#eval emit "excludedReportDay" true result_excludedReportDay

-- nodes: KR:act:010513:20261209#173-1
private def result_withinFiveDays : CmpResult :=
  let numbers : List Nat := [0, 4, 5, 6, 27, 28, 29, 2012, 2013, 2014]
  compareRows "withinFiveDays" (selectRows [10] [0] [1]) fun row =>
    let c0 := numbers.getD (row.getD 0 0) 0
    let v0 : Nat := c0
    let a := KR.Act_010513.Art_173.withinFiveDays v0
    let b := KR.Act_010513.Art_173.Alt.withinFiveDays v0
    (a, b, fun _ => String.intercalate ", " [
      "countedDays=" ++ toString c0])

#eval emit "withinFiveDays" false result_withinFiveDays

-- nodes: KR:act:010513:20261209#173-1 KR:decree:010817:20261209#200-1
private def result_regularReportTimely : CmpResult :=
  compareRows "regularReportTimely" (selectRows [10] [1] [1]) fun row =>
    let c0 := dayLists.getD (row.getD 0 0) []
    let v0 : List Bool := c0
    let a := KR.Act_010513.Art_173.regularReportTimely v0
    let b := KR.Act_010513.Art_173.Alt.regularReportTimely v0
    (a, b, fun _ => String.intercalate ", " [
      "days=" ++ reprStr c0])

#eval emit "regularReportTimely" false result_regularReportTimely

-- nodes: KR:decree:010817:20261209#200-2 KR:decree:010817:20261209#200-2-1 KR:decree:010817:20261209#200-2-2 KR:decree:010817:20261209#200-2-3
private def result_ownershipReportFieldsComplete : CmpResult :=
  compareRows "ownershipReportFieldsComplete" (selectRows [2, 2, 2] [0, 0, 0] [1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let v0 : OwnershipReportFields := { reporter := c0, listedIssuer := c1, holdingsAndChangesByType := c2 }
    let a := KR.Act_010513.Art_173.ownershipReportFieldsComplete v0
    let b := KR.Act_010513.Art_173.Alt.ownershipReportFieldsComplete v0
    (a, b, fun _ => String.intercalate ", " [
      "f.reporter=" ++ toString c0,
      "f.listedIssuer=" ++ toString c1,
      "f.holdingsAndChangesByType=" ++ toString c2])

#eval emit "ownershipReportFieldsComplete" true result_ownershipReportFieldsComplete

-- nodes: KR:decree:010817:20261209#200-5
private def result_minorOwnershipChange : CmpResult :=
  let numbers : List Nat := [0, 1, 2, 7, 8, 9, 26, 27, 28, 172, 173, 174, 999, 1000, 1001, 2012, 2013, 2014, 9999999, 10000000, 10000001]
  compareRows "minorOwnershipChange" (selectRows [21, 21, 21, 21] [0, 0, 0, 0] [1, 1, 1, 1]) fun row =>
    let c0 := numbers.getD (row.getD 0 0) 0
    let c1 := numbers.getD (row.getD 1 0) 0
    let c2 := numbers.getD (row.getD 2 0) 0
    let c3 := numbers.getD (row.getD 3 0) 0
    let v0 : ChangeAmounts := { specificSecuritiesChangeQuantityCalculatedUnderNotice := c0, amountWon := c1, cumulativeSpecificSecuritiesChangeQuantityCalculatedUnderNoticeSinceLastReport := c2, cumulativeAmountWonSinceLastReport := c3 }
    let a := KR.Act_010513.Art_173.minorOwnershipChange v0
    let b := KR.Act_010513.Art_173.Alt.minorOwnershipChange v0
    (a, b, fun _ => String.intercalate ", " [
      "a.specificSecuritiesChangeQuantityCalculatedUnderNotice=" ++ toString c0,
      "a.amountWon=" ++ toString c1,
      "a.cumulativeSpecificSecuritiesChangeQuantityCalculatedUnderNoticeSinceLastReport=" ++ toString c2,
      "a.cumulativeAmountWonSinceLastReport=" ++ toString c3])

#eval emit "minorOwnershipChange" false result_minorOwnershipChange

-- nodes: KR:decree:010817:20261209#200-6 KR:decree:010817:20261209#200-6-1 KR:decree:010817:20261209#200-6-2 KR:decree:010817:20261209#200-6-3 KR:decree:010817:20261209#200-6-4
private def result_unavoidableReason : CmpResult :=
  compareRows "unavoidableReason" (selectRows [2, 2, 2, 2] [0, 0, 0, 0] [1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let v0 : UnavoidableFacts := { stockDividend := c0, reserveCapitalization := c1, stockSplitOrConsolidation := c2, capitalReduction := c3 }
    let a := KR.Act_010513.Art_173.unavoidableReason v0
    let b := KR.Act_010513.Art_173.Alt.unavoidableReason v0
    (a, b, fun _ => String.intercalate ", " [
      "f.stockDividend=" ++ toString c0,
      "f.reserveCapitalization=" ++ toString c1,
      "f.stockSplitOrConsolidation=" ++ toString c2,
      "f.capitalReduction=" ++ toString c3])

#eval emit "unavoidableReason" true result_unavoidableReason

-- nodes: KR:decree:010817:20261209#200-7 KR:decree:010817:20261209#200-7-1 KR:decree:010817:20261209#200-7-2
private def result_designatedInvestor : CmpResult :=
  compareRows "designatedInvestor" (selectRows [2, 2, 2] [0, 0, 0] [1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let v0 : DesignatedInvestorFacts := { art10Para1Item1Or2 := c0, art10Para3Item1Through14Except5And13 := c1, controlInfluencePurposeArt154 := c2 }
    let a := KR.Act_010513.Art_173.designatedInvestor v0
    let b := KR.Act_010513.Art_173.Alt.designatedInvestor v0
    (a, b, fun _ => String.intercalate ", " [
      "f.art10Para1Item1Or2=" ++ toString c0,
      "f.art10Para3Item1Through14Except5And13=" ++ toString c1,
      "f.controlInfluencePurposeArt154=" ++ toString c2])

#eval emit "designatedInvestor" true result_designatedInvestor

-- nodes: KR:decree:010817:20261209#200-8 KR:decree:010817:20261209#200-9-1 KR:decree:010817:20261209#200-9-2
private def result_withinFollowingMonthTenth : CmpResult :=
  let numbers : List Nat := [0, 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 26, 27, 28, 172, 173, 174, 2012, 2013, 2014]
  compareRows "withinFollowingMonthTenth" (selectRows [20, 20, 20] [0, 0, 0] [1, 1, 1]) fun row =>
    let c0 := numbers.getD (row.getD 0 0) 0
    let c1 := numbers.getD (row.getD 1 0) 0
    let c2 := numbers.getD (row.getD 2 0) 0
    let v0 : Nat := c0
    let v1 : Nat := c1
    let v2 : Nat := c2
    let a := KR.Act_010513.Art_173.withinFollowingMonthTenth v0 v1 v2
    let b := KR.Act_010513.Art_173.Alt.withinFollowingMonthTenth v0 v1 v2
    (a, b, fun _ => String.intercalate ", " [
      "referenceMonth=" ++ toString c0,
      "reportMonth=" ++ toString c1,
      "reportDay=" ++ toString c2])

#eval emit "withinFollowingMonthTenth" false result_withinFollowingMonthTenth

-- nodes: KR:decree:010817:20261209#200-8 KR:decree:010817:20261209#200-6 KR:act:010513:20261209#173-1
private def result_unavoidableExtensionEligible : CmpResult :=
  compareRows "unavoidableExtensionEligible" (selectRows [2, 2, 2, 2, 2, 2] [0, 0, 0, 0, 0, 0] [1, 1, 1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let c4 := (row.getD 4 0) == 0
    let c5 := (row.getD 5 0) == 0
    let v0 : Bool := c0
    let v1 : Bool := c1
    let v2 : UnavoidableFacts := { stockDividend := c2, reserveCapitalization := c3, stockSplitOrConsolidation := c4, capitalReduction := c5 }
    let a := KR.Act_010513.Art_173.unavoidableExtensionEligible v0 v1 v2
    let b := KR.Act_010513.Art_173.Alt.unavoidableExtensionEligible v0 v1 v2
    (a, b, fun _ => String.intercalate ", " [
      "listedOfficerOrMajor=" ++ toString c0,
      "changed=" ++ toString c1,
      "f.stockDividend=" ++ toString c2,
      "f.reserveCapitalization=" ++ toString c3,
      "f.stockSplitOrConsolidation=" ++ toString c4,
      "f.capitalReduction=" ++ toString c5])

#eval emit "unavoidableExtensionEligible" true result_unavoidableExtensionEligible

-- nodes: KR:decree:010817:20261209#200-8
private def result_unavoidableExtensionTimely : CmpResult :=
  let numbers : List Nat := [0, 1, 2, 5, 6, 7, 8, 9, 10, 11, 26, 27, 28, 172, 173, 174, 2012, 2013, 2014]
  compareRows "unavoidableExtensionTimely" (selectRows [19, 19, 19] [0, 0, 0] [1, 1, 1]) fun row =>
    let c0 := numbers.getD (row.getD 0 0) 0
    let c1 := numbers.getD (row.getD 1 0) 0
    let c2 := numbers.getD (row.getD 2 0) 0
    let v0 : Nat := c0
    let v1 : Nat := c1
    let v2 : Nat := c2
    let a := KR.Act_010513.Art_173.unavoidableExtensionTimely v0 v1 v2
    let b := KR.Act_010513.Art_173.Alt.unavoidableExtensionTimely v0 v1 v2
    (a, b, fun _ => String.intercalate ", " [
      "changeMonth=" ++ toString c0,
      "reportMonth=" ++ toString c1,
      "reportDay=" ++ toString c2])

#eval emit "unavoidableExtensionTimely" false result_unavoidableExtensionTimely

-- nodes: KR:decree:010817:20261209#200-9 KR:decree:010817:20261209#200-7 KR:act:010513:20261209#173-1
private def result_professionalExtensionEligible : CmpResult :=
  compareRows "professionalExtensionEligible" (selectRows [2, 2, 2, 2, 2] [0, 0, 0, 0, 0] [1, 1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let c4 := (row.getD 4 0) == 0
    let v0 : Bool := c0
    let v1 : Bool := c1
    let v2 : DesignatedInvestorFacts := { art10Para1Item1Or2 := c2, art10Para3Item1Through14Except5And13 := c3, controlInfluencePurposeArt154 := c4 }
    let a := KR.Act_010513.Art_173.professionalExtensionEligible v0 v1 v2
    let b := KR.Act_010513.Art_173.Alt.professionalExtensionEligible v0 v1 v2
    (a, b, fun _ => String.intercalate ", " [
      "professionalInvestor=" ++ toString c0,
      "changed=" ++ toString c1,
      "f.art10Para1Item1Or2=" ++ toString c2,
      "f.art10Para3Item1Through14Except5And13=" ++ toString c3,
      "f.controlInfluencePurposeArt154=" ++ toString c4])

#eval emit "professionalExtensionEligible" true result_professionalExtensionEligible

-- nodes: KR:decree:010817:20261209#200-9 KR:decree:010817:20261209#200-9-1 KR:decree:010817:20261209#200-9-2
private def result_professionalExtensionTimely : CmpResult :=
  let numbers : List Nat := [0, 1, 2, 3, 6, 7, 8, 9, 10, 11, 26, 27, 28, 29, 30, 172, 173, 174, 2012, 2013, 2014, 2019, 2020, 2021]
  compareRows "professionalExtensionTimely" (selectRows [2, 24, 24, 24, 24] [0, 0, 0, 0, 0] [1, 1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := numbers.getD (row.getD 1 0) 0
    let c2 := numbers.getD (row.getD 2 0) 0
    let c3 := numbers.getD (row.getD 3 0) 0
    let c4 := numbers.getD (row.getD 4 0) 0
    let v0 : Bool := c0
    let v1 : Nat := c1
    let v2 : Nat := c2
    let v3 : Nat := c3
    let v4 : Nat := c4
    let a := KR.Act_010513.Art_173.professionalExtensionTimely v0 v1 v2 v3 v4
    let b := KR.Act_010513.Art_173.Alt.professionalExtensionTimely v0 v1 v2 v3 v4
    (a, b, fun _ => String.intercalate ", " [
      "simpleInvestment=" ++ toString c0,
      "changeMonth=" ++ toString c1,
      "quarterLastMonth=" ++ toString c2,
      "reportMonth=" ++ toString c3,
      "reportDay=" ++ toString c4])

#eval emit "professionalExtensionTimely" false result_professionalExtensionTimely

-- nodes: KR:act:010513:20261209#173-1 KR:decree:010817:20261209#200-2
private def result_reportingSubject : CmpResult :=
  compareRows "reportingSubject" (selectRows [2, 2, 2, 2] [0, 0, 0, 0] [1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let v0 : ReportingSubject := { listedIssuer := c0, officer := c1, commercialActArt401TwoPara1ItemPerson := c2, majorShareholder := c3 }
    let a := KR.Act_010513.Art_173.reportingSubject v0
    let b := KR.Act_010513.Art_173.Alt.reportingSubject v0
    (a, b, fun _ => String.intercalate ", " [
      "f.listedIssuer=" ++ toString c0,
      "f.officer=" ++ toString c1,
      "f.commercialActArt401TwoPara1ItemPerson=" ++ toString c2,
      "f.majorShareholder=" ++ toString c3])

#eval emit "reportingSubject" true result_reportingSubject

-- nodes: KR:act:010513:20261209#173-1 KR:decree:010817:20261209#200-3
private def result_initialReportingRequired : CmpResult :=
  compareRows "initialReportingRequired" (selectRows [2, 2] [0, 0] [1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let v0 : InitialReportFacts := { subject := c0, becameOfficerOrMajor := c1 }
    let a := KR.Act_010513.Art_173.initialReportingRequired v0
    let b := KR.Act_010513.Art_173.Alt.initialReportingRequired v0
    (a, b, fun _ => String.intercalate ", " [
      "f.subject=" ++ toString c0,
      "f.becameOfficerOrMajor=" ++ toString c1])

#eval emit "initialReportingRequired" true result_initialReportingRequired

-- nodes: KR:act:010513:20261209#173-1 KR:decree:010817:20261209#200-5
private def result_changeReportingRequired : CmpResult :=
  compareRows "changeReportingRequired" (selectRows [2, 2, 2] [0, 0, 0] [1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let v0 : OwnershipChangeFacts := { subject := c0, specificSecuritiesOwnAccountChanged := c1 }
    let v1 : Bool := c2
    let a := KR.Act_010513.Art_173.changeReportingRequired v0 v1
    let b := KR.Act_010513.Art_173.Alt.changeReportingRequired v0 v1
    (a, b, fun _ => String.intercalate ", " [
      "f.subject=" ++ toString c0,
      "f.specificSecuritiesOwnAccountChanged=" ++ toString c1,
      "minorChange=" ++ toString c2])

#eval emit "changeReportingRequired" true result_changeReportingRequired

-- nodes: KR:act:010513:20261209#173-1 KR:decree:010817:20261209#200-5
private def result_changeReportingRequiredFromAmounts : CmpResult :=
  let numbers : List Nat := [0, 1, 2, 4, 5, 6, 7, 8, 9, 26, 27, 28, 29, 172, 173, 174, 999, 1000, 1001, 2012, 2013, 2014, 9999999, 10000000, 10000001]
  compareRows "changeReportingRequiredFromAmounts" (selectRows [2, 2, 25, 25, 25, 25] [0, 0, 0, 0, 0, 0] [1, 1, 1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := numbers.getD (row.getD 2 0) 0
    let c3 := numbers.getD (row.getD 3 0) 0
    let c4 := numbers.getD (row.getD 4 0) 0
    let c5 := numbers.getD (row.getD 5 0) 0
    let v0 : OwnershipChangeFacts := { subject := c0, specificSecuritiesOwnAccountChanged := c1 }
    let v1 : ChangeAmounts := { specificSecuritiesChangeQuantityCalculatedUnderNotice := c2, amountWon := c3, cumulativeSpecificSecuritiesChangeQuantityCalculatedUnderNoticeSinceLastReport := c4, cumulativeAmountWonSinceLastReport := c5 }
    let a := KR.Act_010513.Art_173.changeReportingRequiredFromAmounts v0 v1
    let b := KR.Act_010513.Art_173.Alt.changeReportingRequiredFromAmounts v0 v1
    (a, b, fun _ => String.intercalate ", " [
      "f.subject=" ++ toString c0,
      "f.specificSecuritiesOwnAccountChanged=" ++ toString c1,
      "a.specificSecuritiesChangeQuantityCalculatedUnderNotice=" ++ toString c2,
      "a.amountWon=" ++ toString c3,
      "a.cumulativeSpecificSecuritiesChangeQuantityCalculatedUnderNoticeSinceLastReport=" ++ toString c4,
      "a.cumulativeAmountWonSinceLastReport=" ++ toString c5])

#eval emit "changeReportingRequiredFromAmounts" false result_changeReportingRequiredFromAmounts

-- nodes: KR:act:010513:20261209#173-1 KR:decree:010817:20261209#200-8 KR:decree:010817:20261209#200-9
private def result_changeReportTimely : CmpResult :=
  compareRows "changeReportTimely" (selectRows [2, 2, 2, 2, 2] [0, 0, 0, 0, 0] [1, 1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let c4 := (row.getD 4 0) == 0
    let v0 : ChangeTimingFacts := { regularTimely := c0, unavoidableEligible := c1, unavoidableTimely := c2, professionalEligible := c3, professionalTimely := c4 }
    let a := KR.Act_010513.Art_173.changeReportTimely v0
    let b := KR.Act_010513.Art_173.Alt.changeReportTimely v0
    (a, b, fun _ => String.intercalate ", " [
      "f.regularTimely=" ++ toString c0,
      "f.unavoidableEligible=" ++ toString c1,
      "f.unavoidableTimely=" ++ toString c2,
      "f.professionalEligible=" ++ toString c3,
      "f.professionalTimely=" ++ toString c4])

#eval emit "changeReportTimely" true result_changeReportTimely

-- nodes: KR:act:010513:20261209#173-1 KR:decree:010817:20261209#200-1 KR:decree:010817:20261209#200-6 KR:decree:010817:20261209#200-7 KR:decree:010817:20261209#200-8 KR:decree:010817:20261209#200-9 KR:decree:010817:20261209#200-9-1 KR:decree:010817:20261209#200-9-2
private def result_changeReportTimelyFromRules : CmpResult :=
  let numbers : List Nat := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 26, 27, 28, 29, 30, 152, 153, 154, 155, 172, 173, 174, 2012, 2013, 2014, 2015, 2016, 2017, 2019, 2020, 2021]
  compareRows "changeReportTimelyFromRules" (selectRows [2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 10, 33, 33, 33, 33] [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0] [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let c4 := (row.getD 4 0) == 0
    let c5 := (row.getD 5 0) == 0
    let c6 := (row.getD 6 0) == 0
    let c7 := (row.getD 7 0) == 0
    let c8 := (row.getD 8 0) == 0
    let c9 := (row.getD 9 0) == 0
    let c10 := (row.getD 10 0) == 0
    let c11 := dayLists.getD (row.getD 11 0) []
    let c12 := numbers.getD (row.getD 12 0) 0
    let c13 := numbers.getD (row.getD 13 0) 0
    let c14 := numbers.getD (row.getD 14 0) 0
    let c15 := numbers.getD (row.getD 15 0) 0
    let v0 : Bool := c0
    let v1 : Bool := c1
    let v2 : Bool := c2
    let v3 : Bool := c3
    let v4 : UnavoidableFacts := { stockDividend := c4, reserveCapitalization := c5, stockSplitOrConsolidation := c6, capitalReduction := c7 }
    let v5 : DesignatedInvestorFacts := { art10Para1Item1Or2 := c8, art10Para3Item1Through14Except5And13 := c9, controlInfluencePurposeArt154 := c10 }
    let v6 : List Bool := c11
    let v7 : Nat := c12
    let v8 : Nat := c13
    let v9 : Nat := c14
    let v10 : Nat := c15
    let a := KR.Act_010513.Art_173.changeReportTimelyFromRules v0 v1 v2 v3 v4 v5 v6 v7 v8 v9 v10
    let b := KR.Act_010513.Art_173.Alt.changeReportTimelyFromRules v0 v1 v2 v3 v4 v5 v6 v7 v8 v9 v10
    (a, b, fun _ => String.intercalate ", " [
      "subject=" ++ toString c0,
      "changed=" ++ toString c1,
      "professionalInvestor=" ++ toString c2,
      "simpleInvestment=" ++ toString c3,
      "unavoidable.stockDividend=" ++ toString c4,
      "unavoidable.reserveCapitalization=" ++ toString c5,
      "unavoidable.stockSplitOrConsolidation=" ++ toString c6,
      "unavoidable.capitalReduction=" ++ toString c7,
      "investor.art10Para1Item1Or2=" ++ toString c8,
      "investor.art10Para3Item1Through14Except5And13=" ++ toString c9,
      "investor.controlInfluencePurposeArt154=" ++ toString c10,
      "days=" ++ reprStr c11,
      "changeMonth=" ++ toString c12,
      "quarterLastMonth=" ++ toString c13,
      "reportMonth=" ++ toString c14,
      "reportDay=" ++ toString c15])

#eval emit "changeReportTimelyFromRules" false result_changeReportTimelyFromRules

-- nodes: KR:act:010513:20261209#173-1 KR:decree:010817:20261209#200-2 KR:decree:010817:20261209#200-10
private def result_reportSubmissionComplete : CmpResult :=
  compareRows "reportSubmissionComplete" (selectRows [2, 2, 2, 2, 2, 2, 2] [0, 0, 0, 0, 0, 0, 0] [1, 1, 1, 1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let c4 := (row.getD 4 0) == 0
    let c5 := (row.getD 5 0) == 0
    let c6 := (row.getD 6 0) == 0
    let v0 : ReportSubmissionFacts := { sentToSecuritiesFuturesCommission := c0, sentToExchange := c1, includesOwnAccountSpecificSecuritiesSituationOrChange := c2, noticeMethodSatisfied := c3 }
    let v1 : OwnershipReportFields := { reporter := c4, listedIssuer := c5, holdingsAndChangesByType := c6 }
    let a := KR.Act_010513.Art_173.reportSubmissionComplete v0 v1
    let b := KR.Act_010513.Art_173.Alt.reportSubmissionComplete v0 v1
    (a, b, fun _ => String.intercalate ", " [
      "f.sentToSecuritiesFuturesCommission=" ++ toString c0,
      "f.sentToExchange=" ++ toString c1,
      "f.includesOwnAccountSpecificSecuritiesSituationOrChange=" ++ toString c2,
      "f.noticeMethodSatisfied=" ++ toString c3,
      "fields.reporter=" ++ toString c4,
      "fields.listedIssuer=" ++ toString c5,
      "fields.holdingsAndChangesByType=" ++ toString c6])

#eval emit "reportSubmissionComplete" true result_reportSubmissionComplete

-- nodes: KR:act:010513:20261209#173-2
private def result_retentionDurationSatisfied : CmpResult :=
  let numbers : List Nat := [0, 1, 2, 3, 4, 2008, 2009, 2010]
  compareRows "retentionDurationSatisfied" (selectRows [8] [0] [1]) fun row =>
    let c0 := numbers.getD (row.getD 0 0) 0
    let v0 : Nat := c0
    let a := KR.Act_010513.Art_173.retentionDurationSatisfied v0
    let b := KR.Act_010513.Art_173.Alt.retentionDurationSatisfied v0
    (a, b, fun _ => String.intercalate ", " [
      "retainedFullYears=" ++ toString c0])

#eval emit "retentionDurationSatisfied" false result_retentionDurationSatisfied

-- nodes: KR:act:010513:20261209#173-2
private def result_registryRequirementsSatisfied : CmpResult :=
  compareRows "registryRequirementsSatisfied" (selectRows [2, 2, 2, 2] [0, 0, 0, 0] [1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let v0 : RegistryFacts := { commissionRetainedForRequiredPeriod := c0, exchangeRetainedForRequiredPeriod := c1, commissionDisclosedViaWebsiteOrSimilar := c2, exchangeDisclosedViaWebsiteOrSimilar := c3 }
    let a := KR.Act_010513.Art_173.registryRequirementsSatisfied v0
    let b := KR.Act_010513.Art_173.Alt.registryRequirementsSatisfied v0
    (a, b, fun _ => String.intercalate ", " [
      "f.commissionRetainedForRequiredPeriod=" ++ toString c0,
      "f.exchangeRetainedForRequiredPeriod=" ++ toString c1,
      "f.commissionDisclosedViaWebsiteOrSimilar=" ++ toString c2,
      "f.exchangeDisclosedViaWebsiteOrSimilar=" ++ toString c3])

#eval emit "registryRequirementsSatisfied" true result_registryRequirementsSatisfied

#eval do
  let results : List CmpResult := [
    result_excludedReportDay,
    result_withinFiveDays,
    result_regularReportTimely,
    result_ownershipReportFieldsComplete,
    result_minorOwnershipChange,
    result_unavoidableReason,
    result_designatedInvestor,
    result_withinFollowingMonthTenth,
    result_unavoidableExtensionEligible,
    result_unavoidableExtensionTimely,
    result_professionalExtensionEligible,
    result_professionalExtensionTimely,
    result_reportingSubject,
    result_initialReportingRequired,
    result_changeReportingRequired,
    result_changeReportingRequiredFromAmounts,
    result_changeReportTimely,
    result_changeReportTimelyFromRules,
    result_reportSubmissionComplete,
    result_retentionDurationSatisfied,
    result_registryRequirementsSatisfied]
  let withDiff := (results.filter (fun (r : CmpResult) => r.diffs != 0)).length
  IO.println s!"CMP_TOTAL functions={results.length} compared={results.length} skipped=0 with_diff={withDiff}"

end KR.Act_010513.Art_173.Cmp
