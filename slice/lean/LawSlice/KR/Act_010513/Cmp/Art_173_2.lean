import LawSlice.KR.Act_010513.Art_173_2
import LawSlice.KR.Act_010513.Alt.Art_173_2

namespace KR.Act_010513.Art_173_2.Cmp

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


-- nodes: KR:decree:010817:20261209#200_2-1
private def result_designatedUnderlying : CmpResult :=
  compareRows "designatedUnderlying" (selectRows [2, 2] [0, 0] [1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let v0 : Bool := c0
    let v1 : Bool := c1
    let a := KR.Act_010513.Art_173_2.designatedUnderlying v0 v1
    let b := KR.Act_010513.Art_173_2.Alt.designatedUnderlying v0 v1
    (a, b, fun _ => String.intercalate ", " [
      "stockIndex=" ++ toString c0,
      "noticeCriteriaAndMethodSatisfied=" ++ toString c1])

#eval emit "designatedUnderlying" true result_designatedUnderlying

-- nodes: KR:decree:010817:20261209#200_2-2
private def result_excludedReportDay : CmpResult :=
  compareRows "excludedReportDay" (selectRows [2] [0] [1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let v0 : Bool := c0
    let a := KR.Act_010513.Art_173_2.excludedReportDay v0
    let b := KR.Act_010513.Art_173_2.Alt.excludedReportDay v0
    (a, b, fun _ => String.intercalate ", " [
      "art153Day=" ++ toString c0])

#eval emit "excludedReportDay" true result_excludedReportDay

-- nodes: KR:act:010513:20261209#173_2-1
private def result_withinFiveDays : CmpResult :=
  let numbers : List Nat := [0, 2, 3, 4, 5, 6, 9, 10, 11, 27, 28, 29, 2012, 2013, 2014]
  compareRows "withinFiveDays" (selectRows [15] [0] [1]) fun row =>
    let c0 := numbers.getD (row.getD 0 0) 0
    let v0 : Nat := c0
    let a := KR.Act_010513.Art_173_2.withinFiveDays v0
    let b := KR.Act_010513.Art_173_2.Alt.withinFiveDays v0
    (a, b, fun _ => String.intercalate ", " [
      "countedDays=" ++ toString c0])

#eval emit "withinFiveDays" false result_withinFiveDays

-- nodes: KR:act:010513:20261209#173_2-1 KR:decree:010817:20261209#200_2-2
private def result_reportTimely : CmpResult :=
  compareRows "reportTimely" (selectRows [10] [1] [1]) fun row =>
    let c0 := dayLists.getD (row.getD 0 0) []
    let v0 : List Bool := c0
    let a := KR.Act_010513.Art_173_2.reportTimely v0
    let b := KR.Act_010513.Art_173_2.Alt.reportTimely v0
    (a, b, fun _ => String.intercalate ", " [
      "days=" ++ reprStr c0])

#eval emit "reportTimely" false result_reportTimely

-- nodes: KR:act:010513:20261209#173_2-1 KR:decree:010817:20261209#200_2-1
private def result_coveredDerivative : CmpResult :=
  compareRows "coveredDerivative" (selectRows [2, 2, 2, 2] [0, 0, 0, 0] [1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let v0 : DerivativeFacts := { tradedOnDerivativesMarket := c0, generalCommodityArt4 := c1, stockIndex := c2, indexNoticeCriteriaAndMethodSatisfied := c3 }
    let a := KR.Act_010513.Art_173_2.coveredDerivative v0
    let b := KR.Act_010513.Art_173_2.Alt.coveredDerivative v0
    (a, b, fun _ => String.intercalate ", " [
      "f.tradedOnDerivativesMarket=" ++ toString c0,
      "f.generalCommodityArt4=" ++ toString c1,
      "f.stockIndex=" ++ toString c2,
      "f.indexNoticeCriteriaAndMethodSatisfied=" ++ toString c3])

#eval emit "coveredDerivative" true result_coveredDerivative

-- nodes: KR:act:010513:20261209#173_2-1
private def result_atOrAboveNoticeQuantity : CmpResult :=
  let numbers : List Nat := [0, 2, 3, 4, 5, 6, 9, 10, 11, 27, 28, 29, 2012, 2013, 2014]
  compareRows "atOrAboveNoticeQuantity" (selectRows [15, 15] [0, 0] [1, 1]) fun row =>
    let c0 := numbers.getD (row.getD 0 0) 0
    let c1 := numbers.getD (row.getD 1 0) 0
    let v0 : Nat := c0
    let v1 : Nat := c1
    let a := KR.Act_010513.Art_173_2.atOrAboveNoticeQuantity v0 v1
    let b := KR.Act_010513.Art_173_2.Alt.atOrAboveNoticeQuantity v0 v1
    (a, b, fun _ => String.intercalate ", " [
      "quantity=" ++ toString c0,
      "noticeThreshold=" ++ toString c1])

#eval emit "atOrAboveNoticeQuantity" false result_atOrAboveNoticeQuantity

-- nodes: KR:act:010513:20261209#173_2-1
private def result_initialReportRequired : CmpResult :=
  compareRows "initialReportRequired" (selectRows [2, 2, 2, 2] [0, 0, 0, 0] [1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let v0 : HoldingFacts := { coveredProduct := c0, sameProduct := c1, ownAccountRegardlessOfName := c2 }
    let v1 : Bool := c3
    let a := KR.Act_010513.Art_173_2.initialReportRequired v0 v1
    let b := KR.Act_010513.Art_173_2.Alt.initialReportRequired v0 v1
    (a, b, fun _ => String.intercalate ", " [
      "f.coveredProduct=" ++ toString c0,
      "f.sameProduct=" ++ toString c1,
      "f.ownAccountRegardlessOfName=" ++ toString c2,
      "becameHolderAtThreshold=" ++ toString c3])

#eval emit "initialReportRequired" true result_initialReportRequired

-- nodes: KR:act:010513:20261209#173_2-1
private def result_becameHolderAtNoticeQuantity : CmpResult :=
  let numbers : List Nat := [0, 2, 3, 4, 5, 6, 9, 10, 11, 27, 28, 29, 2012, 2013, 2014]
  compareRows "becameHolderAtNoticeQuantity" (selectRows [15, 15, 15] [0, 0, 0] [1, 1, 1]) fun row =>
    let c0 := numbers.getD (row.getD 0 0) 0
    let c1 := numbers.getD (row.getD 1 0) 0
    let c2 := numbers.getD (row.getD 2 0) 0
    let v0 : Nat := c0
    let v1 : Nat := c1
    let v2 : Nat := c2
    let a := KR.Act_010513.Art_173_2.becameHolderAtNoticeQuantity v0 v1 v2
    let b := KR.Act_010513.Art_173_2.Alt.becameHolderAtNoticeQuantity v0 v1 v2
    (a, b, fun _ => String.intercalate ", " [
      "beforeQuantity=" ++ toString c0,
      "afterQuantity=" ++ toString c1,
      "noticeThreshold=" ++ toString c2])

#eval emit "becameHolderAtNoticeQuantity" false result_becameHolderAtNoticeQuantity

-- nodes: KR:act:010513:20261209#173_2-1 KR:decree:010817:20261209#200_2-1
private def result_initialReportRequiredFromQuantities : CmpResult :=
  let numbers : List Nat := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 26, 27, 28, 29, 172, 173, 174, 2012, 2013, 2014]
  compareRows "initialReportRequiredFromQuantities" (selectRows [2, 2, 2, 2, 2, 2, 22, 22, 22] [0, 0, 0, 0, 0, 0, 0, 0, 0] [1, 1, 1, 1, 1, 1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let c4 := (row.getD 4 0) == 0
    let c5 := (row.getD 5 0) == 0
    let c6 := numbers.getD (row.getD 6 0) 0
    let c7 := numbers.getD (row.getD 7 0) 0
    let c8 := numbers.getD (row.getD 8 0) 0
    let v0 : DerivativeFacts := { tradedOnDerivativesMarket := c0, generalCommodityArt4 := c1, stockIndex := c2, indexNoticeCriteriaAndMethodSatisfied := c3 }
    let v1 : Bool := c4
    let v2 : Bool := c5
    let v3 : Nat := c6
    let v4 : Nat := c7
    let v5 : Nat := c8
    let a := KR.Act_010513.Art_173_2.initialReportRequiredFromQuantities v0 v1 v2 v3 v4 v5
    let b := KR.Act_010513.Art_173_2.Alt.initialReportRequiredFromQuantities v0 v1 v2 v3 v4 v5
    (a, b, fun _ => String.intercalate ", " [
      "f.tradedOnDerivativesMarket=" ++ toString c0,
      "f.generalCommodityArt4=" ++ toString c1,
      "f.stockIndex=" ++ toString c2,
      "f.indexNoticeCriteriaAndMethodSatisfied=" ++ toString c3,
      "sameProduct=" ++ toString c4,
      "ownAccount=" ++ toString c5,
      "beforeQuantity=" ++ toString c6,
      "afterQuantity=" ++ toString c7,
      "noticeThreshold=" ++ toString c8])

#eval emit "initialReportRequiredFromQuantities" false result_initialReportRequiredFromQuantities

-- nodes: KR:act:010513:20261209#173_2-1
private def result_changeReportRequired : CmpResult :=
  compareRows "changeReportRequired" (selectRows [2, 2, 2, 2, 2, 2] [0, 0, 0, 0, 0, 0] [1, 1, 1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let c4 := (row.getD 4 0) == 0
    let c5 := (row.getD 5 0) == 0
    let v0 : HoldingChangeFacts := { subjectToLargeHoldingReport := c0, coveredProduct := c1, sameProduct := c2, ownAccountRegardlessOfName := c3, holdingQuantityChanged := c4 }
    let v1 : Bool := c5
    let a := KR.Act_010513.Art_173_2.changeReportRequired v0 v1
    let b := KR.Act_010513.Art_173_2.Alt.changeReportRequired v0 v1
    (a, b, fun _ => String.intercalate ", " [
      "f.subjectToLargeHoldingReport=" ++ toString c0,
      "f.coveredProduct=" ++ toString c1,
      "f.sameProduct=" ++ toString c2,
      "f.ownAccountRegardlessOfName=" ++ toString c3,
      "f.holdingQuantityChanged=" ++ toString c4,
      "changeAtOrAboveThreshold=" ++ toString c5])

#eval emit "changeReportRequired" true result_changeReportRequired

-- nodes: KR:act:010513:20261209#173_2-1
private def result_changeReportRequiredFromQuantity : CmpResult :=
  let numbers : List Nat := [0, 2, 3, 4, 5, 6, 9, 10, 11, 27, 28, 29, 2012, 2013, 2014]
  compareRows "changeReportRequiredFromQuantity" (selectRows [2, 2, 2, 2, 2, 15, 15] [0, 0, 0, 0, 0, 0, 0] [1, 1, 1, 1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let c4 := (row.getD 4 0) == 0
    let c5 := numbers.getD (row.getD 5 0) 0
    let c6 := numbers.getD (row.getD 6 0) 0
    let v0 : HoldingChangeFacts := { subjectToLargeHoldingReport := c0, coveredProduct := c1, sameProduct := c2, ownAccountRegardlessOfName := c3, holdingQuantityChanged := c4 }
    let v1 : Nat := c5
    let v2 : Nat := c6
    let a := KR.Act_010513.Art_173_2.changeReportRequiredFromQuantity v0 v1 v2
    let b := KR.Act_010513.Art_173_2.Alt.changeReportRequiredFromQuantity v0 v1 v2
    (a, b, fun _ => String.intercalate ", " [
      "f.subjectToLargeHoldingReport=" ++ toString c0,
      "f.coveredProduct=" ++ toString c1,
      "f.sameProduct=" ++ toString c2,
      "f.ownAccountRegardlessOfName=" ++ toString c3,
      "f.holdingQuantityChanged=" ++ toString c4,
      "changeQuantity=" ++ toString c5,
      "noticeChangeThreshold=" ++ toString c6])

#eval emit "changeReportRequiredFromQuantity" false result_changeReportRequiredFromQuantity

-- nodes: KR:decree:010817:20261209#200_2-3 KR:decree:010817:20261209#200_2-3-1 KR:decree:010817:20261209#200_2-3-2 KR:decree:010817:20261209#200_2-3-3 KR:decree:010817:20261209#200_2-3-4
private def result_holdingReportFieldsComplete : CmpResult :=
  compareRows "holdingReportFieldsComplete" (selectRows [2, 2, 2, 2] [0, 0, 0, 0] [1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let v0 : HoldingReportFields := { largeHolderAndEntrustedFirmInfo := c0, productAndIssue := c1, holdingTimePriceQuantity := c2, additionalNoticeMatters := c3 }
    let a := KR.Act_010513.Art_173_2.holdingReportFieldsComplete v0
    let b := KR.Act_010513.Art_173_2.Alt.holdingReportFieldsComplete v0
    (a, b, fun _ => String.intercalate ", " [
      "f.largeHolderAndEntrustedFirmInfo=" ++ toString c0,
      "f.productAndIssue=" ++ toString c1,
      "f.holdingTimePriceQuantity=" ++ toString c2,
      "f.additionalNoticeMatters=" ++ toString c3])

#eval emit "holdingReportFieldsComplete" true result_holdingReportFieldsComplete

-- nodes: KR:decree:010817:20261209#200_2-4
private def result_proxyReportPermitted : CmpResult :=
  compareRows "proxyReportPermitted" (selectRows [2, 2] [0, 0] [1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let v0 : Bool := c0
    let v1 : Bool := c1
    let a := KR.Act_010513.Art_173_2.proxyReportPermitted v0 v1
    let b := KR.Act_010513.Art_173_2.Alt.proxyReportPermitted v0 v1
    (a, b, fun _ => String.intercalate ", " [
      "reportingPartyIsClient=" ++ toString c0,
      "financialInvestmentBusiness=" ++ toString c1])

#eval emit "proxyReportPermitted" true result_proxyReportPermitted

-- nodes: KR:decree:010817:20261209#200_2-4
private def result_triggerByDayBeforeReport : CmpResult :=
  let numbers : List Nat := [0, 1, 2, 3, 7, 8, 9, 26, 27, 28, 172, 173, 174, 2012, 2013, 2014]
  compareRows "triggerByDayBeforeReport" (selectRows [16, 16] [0, 0] [1, 1]) fun row =>
    let c0 := numbers.getD (row.getD 0 0) 0
    let c1 := numbers.getD (row.getD 1 0) 0
    let v0 : Nat := c0
    let v1 : Nat := c1
    let a := KR.Act_010513.Art_173_2.triggerByDayBeforeReport v0 v1
    let b := KR.Act_010513.Art_173_2.Alt.triggerByDayBeforeReport v0 v1
    (a, b, fun _ => String.intercalate ", " [
      "newTriggerDay=" ++ toString c0,
      "reportDay=" ++ toString c1])

#eval emit "triggerByDayBeforeReport" false result_triggerByDayBeforeReport

-- nodes: KR:decree:010817:20261209#200_2-4
private def result_combinedReportRequired : CmpResult :=
  compareRows "combinedReportRequired" (selectRows [2, 2, 2] [0, 0, 0] [1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let v0 : CombinedReportFacts := { originalReportBeingMade := c0, newChangeReportRequired := c1, newTriggerByDayBeforeReport := c2 }
    let a := KR.Act_010513.Art_173_2.combinedReportRequired v0
    let b := KR.Act_010513.Art_173_2.Alt.combinedReportRequired v0
    (a, b, fun _ => String.intercalate ", " [
      "f.originalReportBeingMade=" ++ toString c0,
      "f.newChangeReportRequired=" ++ toString c1,
      "f.newTriggerByDayBeforeReport=" ++ toString c2])

#eval emit "combinedReportRequired" true result_combinedReportRequired

-- nodes: KR:decree:010817:20261209#200_2-4
private def result_combinedReportRequiredFromDates : CmpResult :=
  let numbers : List Nat := [0, 1, 2, 3, 7, 8, 9, 26, 27, 28, 172, 173, 174, 2012, 2013, 2014]
  compareRows "combinedReportRequiredFromDates" (selectRows [2, 2, 16, 16] [0, 0, 0, 0] [1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := numbers.getD (row.getD 2 0) 0
    let c3 := numbers.getD (row.getD 3 0) 0
    let v0 : Bool := c0
    let v1 : Bool := c1
    let v2 : Nat := c2
    let v3 : Nat := c3
    let a := KR.Act_010513.Art_173_2.combinedReportRequiredFromDates v0 v1 v2 v3
    let b := KR.Act_010513.Art_173_2.Alt.combinedReportRequiredFromDates v0 v1 v2 v3
    (a, b, fun _ => String.intercalate ", " [
      "originalReportBeingMade=" ++ toString c0,
      "newChangeReportRequired=" ++ toString c1,
      "newTriggerDay=" ++ toString c2,
      "reportDay=" ++ toString c3])

#eval emit "combinedReportRequiredFromDates" false result_combinedReportRequiredFromDates

-- nodes: KR:decree:010817:20261209#200_2-4
private def result_combinedReportSatisfied : CmpResult :=
  compareRows "combinedReportSatisfied" (selectRows [2, 2, 2, 2] [0, 0, 0, 0] [1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let v0 : CombinedReportFacts := { originalReportBeingMade := c0, newChangeReportRequired := c1, newTriggerByDayBeforeReport := c2 }
    let v1 : Bool := c3
    let a := KR.Act_010513.Art_173_2.combinedReportSatisfied v0 v1
    let b := KR.Act_010513.Art_173_2.Alt.combinedReportSatisfied v0 v1
    (a, b, fun _ => String.intercalate ", " [
      "f.originalReportBeingMade=" ++ toString c0,
      "f.newChangeReportRequired=" ++ toString c1,
      "f.newTriggerByDayBeforeReport=" ++ toString c2,
      "reportedTogether=" ++ toString c3])

#eval emit "combinedReportSatisfied" true result_combinedReportSatisfied

-- nodes: KR:act:010513:20261209#173_2-1 KR:decree:010817:20261209#200_2-4 KR:decree:010817:20261209#200_2-5
private def result_reportDeliverySatisfied : CmpResult :=
  compareRows "reportDeliverySatisfied" (selectRows [2, 2, 2, 2, 2, 2] [0, 0, 0, 0, 0, 0] [1, 1, 1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let c4 := (row.getD 4 0) == 0
    let c5 := (row.getD 5 0) == 0
    let v0 : ReportDeliveryFacts := { sentToFinancialServicesCommission := c0, sentToExchange := c1, noticeMethodSatisfied := c2, reportedByObligatedParty := c3, obligatedPartyIsClient := c4, reportedOnBehalfByInvestmentBusiness := c5 }
    let a := KR.Act_010513.Art_173_2.reportDeliverySatisfied v0
    let b := KR.Act_010513.Art_173_2.Alt.reportDeliverySatisfied v0
    (a, b, fun _ => String.intercalate ", " [
      "f.sentToFinancialServicesCommission=" ++ toString c0,
      "f.sentToExchange=" ++ toString c1,
      "f.noticeMethodSatisfied=" ++ toString c2,
      "f.reportedByObligatedParty=" ++ toString c3,
      "f.obligatedPartyIsClient=" ++ toString c4,
      "f.reportedOnBehalfByInvestmentBusiness=" ++ toString c5])

#eval emit "reportDeliverySatisfied" true result_reportDeliverySatisfied

-- nodes: KR:act:010513:20261209#173_2-1 KR:decree:010817:20261209#200_2-3 KR:decree:010817:20261209#200_2-4
private def result_initialSubmissionComplete : CmpResult :=
  compareRows "initialSubmissionComplete" (selectRows [2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2] [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]) fun row =>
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
    let c11 := (row.getD 11 0) == 0
    let c12 := (row.getD 12 0) == 0
    let c13 := (row.getD 13 0) == 0
    let c14 := (row.getD 14 0) == 0
    let v0 : ReportDeliveryFacts := { sentToFinancialServicesCommission := c0, sentToExchange := c1, noticeMethodSatisfied := c2, reportedByObligatedParty := c3, obligatedPartyIsClient := c4, reportedOnBehalfByInvestmentBusiness := c5 }
    let v1 : HoldingReportFields := { largeHolderAndEntrustedFirmInfo := c6, productAndIssue := c7, holdingTimePriceQuantity := c8, additionalNoticeMatters := c9 }
    let v2 : Bool := c10
    let v3 : CombinedReportFacts := { originalReportBeingMade := c11, newChangeReportRequired := c12, newTriggerByDayBeforeReport := c13 }
    let v4 : Bool := c14
    let a := KR.Act_010513.Art_173_2.initialSubmissionComplete v0 v1 v2 v3 v4
    let b := KR.Act_010513.Art_173_2.Alt.initialSubmissionComplete v0 v1 v2 v3 v4
    (a, b, fun _ => String.intercalate ", " [
      "delivery.sentToFinancialServicesCommission=" ++ toString c0,
      "delivery.sentToExchange=" ++ toString c1,
      "delivery.noticeMethodSatisfied=" ++ toString c2,
      "delivery.reportedByObligatedParty=" ++ toString c3,
      "delivery.obligatedPartyIsClient=" ++ toString c4,
      "delivery.reportedOnBehalfByInvestmentBusiness=" ++ toString c5,
      "fields.largeHolderAndEntrustedFirmInfo=" ++ toString c6,
      "fields.productAndIssue=" ++ toString c7,
      "fields.holdingTimePriceQuantity=" ++ toString c8,
      "fields.additionalNoticeMatters=" ++ toString c9,
      "holdingSituation=" ++ toString c10,
      "combined.originalReportBeingMade=" ++ toString c11,
      "combined.newChangeReportRequired=" ++ toString c12,
      "combined.newTriggerByDayBeforeReport=" ++ toString c13,
      "reportedTogether=" ++ toString c14])

#eval emit "initialSubmissionComplete" true result_initialSubmissionComplete

-- nodes: KR:act:010513:20261209#173_2-1 KR:decree:010817:20261209#200_2-4
private def result_changeSubmissionComplete : CmpResult :=
  compareRows "changeSubmissionComplete" (selectRows [2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2] [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]) fun row =>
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
    let v0 : ReportDeliveryFacts := { sentToFinancialServicesCommission := c0, sentToExchange := c1, noticeMethodSatisfied := c2, reportedByObligatedParty := c3, obligatedPartyIsClient := c4, reportedOnBehalfByInvestmentBusiness := c5 }
    let v1 : Bool := c6
    let v2 : CombinedReportFacts := { originalReportBeingMade := c7, newChangeReportRequired := c8, newTriggerByDayBeforeReport := c9 }
    let v3 : Bool := c10
    let a := KR.Act_010513.Art_173_2.changeSubmissionComplete v0 v1 v2 v3
    let b := KR.Act_010513.Art_173_2.Alt.changeSubmissionComplete v0 v1 v2 v3
    (a, b, fun _ => String.intercalate ", " [
      "delivery.sentToFinancialServicesCommission=" ++ toString c0,
      "delivery.sentToExchange=" ++ toString c1,
      "delivery.noticeMethodSatisfied=" ++ toString c2,
      "delivery.reportedByObligatedParty=" ++ toString c3,
      "delivery.obligatedPartyIsClient=" ++ toString c4,
      "delivery.reportedOnBehalfByInvestmentBusiness=" ++ toString c5,
      "changeDetails=" ++ toString c6,
      "combined.originalReportBeingMade=" ++ toString c7,
      "combined.newChangeReportRequired=" ++ toString c8,
      "combined.newTriggerByDayBeforeReport=" ++ toString c9,
      "reportedTogether=" ++ toString c10])

#eval emit "changeSubmissionComplete" true result_changeSubmissionComplete

-- nodes: KR:act:010513:20261209#173_2-2-1
private def result_policyRole : CmpResult :=
  compareRows "policyRole" (selectRows [2, 2, 2, 2] [0, 0, 0, 0] [1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let v0 : PolicyRoleFacts := { draftsPolicy := c0, establishesPolicy := c1, executesPolicy := c2, policyMayInfluenceExchangeTradedDerivativePrice := c3 }
    let a := KR.Act_010513.Art_173_2.policyRole v0
    let b := KR.Act_010513.Art_173_2.Alt.policyRole v0
    (a, b, fun _ => String.intercalate ", " [
      "f.draftsPolicy=" ++ toString c0,
      "f.establishesPolicy=" ++ toString c1,
      "f.executesPolicy=" ++ toString c2,
      "f.policyMayInfluenceExchangeTradedDerivativePrice=" ++ toString c3])

#eval emit "policyRole" true result_policyRole

-- nodes: KR:act:010513:20261209#173_2-2-2
private def result_informationRole : CmpResult :=
  compareRows "informationRole" (selectRows [2, 2, 2] [0, 0, 0] [1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let v0 : InformationRoleFacts := { createsInformation := c0, managesInformation := c1, informationMayInfluenceExchangeTradedDerivativePrice := c2 }
    let a := KR.Act_010513.Art_173_2.informationRole v0
    let b := KR.Act_010513.Art_173_2.Alt.informationRole v0
    (a, b, fun _ => String.intercalate ", " [
      "f.createsInformation=" ++ toString c0,
      "f.managesInformation=" ++ toString c1,
      "f.informationMayInfluenceExchangeTradedDerivativePrice=" ++ toString c2])

#eval emit "informationRole" true result_informationRole

-- nodes: KR:act:010513:20261209#173_2-2-3
private def result_underlyingWorkRole : CmpResult :=
  compareRows "underlyingWorkRole" (selectRows [2, 2, 2] [0, 0, 0] [1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let v0 : UnderlyingWorkFacts := { brokerageRelatedWork := c0, distributionRelatedWork := c1, inspectionRelatedWork := c2 }
    let a := KR.Act_010513.Art_173_2.underlyingWorkRole v0
    let b := KR.Act_010513.Art_173_2.Alt.underlyingWorkRole v0
    (a, b, fun _ => String.intercalate ", " [
      "f.brokerageRelatedWork=" ++ toString c0,
      "f.distributionRelatedWork=" ++ toString c1,
      "f.inspectionRelatedWork=" ++ toString c2])

#eval emit "underlyingWorkRole" true result_underlyingWorkRole

-- nodes: KR:act:010513:20261209#173_2-2 KR:act:010513:20261209#173_2-2-1 KR:act:010513:20261209#173_2-2-2 KR:act:010513:20261209#173_2-2-3
private def result_coveredInformationSource : CmpResult :=
  compareRows "coveredInformationSource" (selectRows [2, 2, 2, 2, 2] [0, 0, 0, 0, 0] [1, 1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let c4 := (row.getD 4 0) == 0
    let v0 : InformationSourceFacts := { policyRole := c0, informationRole := c1, underlyingWorkRole := c2, learnedInformationThroughWork := c3, informationMayInfluenceDerivativeMarketPrice := c4 }
    let a := KR.Act_010513.Art_173_2.coveredInformationSource v0
    let b := KR.Act_010513.Art_173_2.Alt.coveredInformationSource v0
    (a, b, fun _ => String.intercalate ", " [
      "f.policyRole=" ++ toString c0,
      "f.informationRole=" ++ toString c1,
      "f.underlyingWorkRole=" ++ toString c2,
      "f.learnedInformationThroughWork=" ++ toString c3,
      "f.informationMayInfluenceDerivativeMarketPrice=" ++ toString c4])

#eval emit "coveredInformationSource" true result_coveredInformationSource

-- nodes: KR:act:010513:20261209#173_2-2
private def result_coveredInformationRecipient : CmpResult :=
  compareRows "coveredInformationRecipient" (selectRows [2, 2, 2, 2, 2, 2] [0, 0, 0, 0, 0, 0] [1, 1, 1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let c4 := (row.getD 4 0) == 0
    let c5 := (row.getD 5 0) == 0
    let v0 : InformationSourceFacts := { policyRole := c0, informationRole := c1, underlyingWorkRole := c2, learnedInformationThroughWork := c3, informationMayInfluenceDerivativeMarketPrice := c4 }
    let v1 : Bool := c5
    let a := KR.Act_010513.Art_173_2.coveredInformationRecipient v0 v1
    let b := KR.Act_010513.Art_173_2.Alt.coveredInformationRecipient v0 v1
    (a, b, fun _ => String.intercalate ", " [
      "origin.policyRole=" ++ toString c0,
      "origin.informationRole=" ++ toString c1,
      "origin.underlyingWorkRole=" ++ toString c2,
      "origin.learnedInformationThroughWork=" ++ toString c3,
      "origin.informationMayInfluenceDerivativeMarketPrice=" ++ toString c4,
      "receivedFromOrigin=" ++ toString c5])

#eval emit "coveredInformationRecipient" true result_coveredInformationRecipient

-- nodes: KR:act:010513:20261209#173_2-2
private def result_informationUseProhibitionElements : CmpResult :=
  compareRows "informationUseProhibitionElements" (selectRows [2, 2, 2, 2, 2, 2] [0, 0, 0, 0, 0, 0] [1, 1, 1, 1, 1, 1]) fun row =>
    let c0 := (row.getD 0 0) == 0
    let c1 := (row.getD 1 0) == 0
    let c2 := (row.getD 2 0) == 0
    let c3 := (row.getD 3 0) == 0
    let c4 := (row.getD 4 0) == 0
    let c5 := (row.getD 5 0) == 0
    let v0 : InformationConductFacts := { coveredSource := c0, recipientFromCoveredSource := c1, disclosedInformation := c2, usedInCoveredDerivativeTrading := c3, usedInUnderlyingTrading := c4, causedAnotherToUseThatInformationInCoveredDerivativeOrItsUnderlyingTrading := c5 }
    let a := KR.Act_010513.Art_173_2.informationUseProhibitionElements v0
    let b := KR.Act_010513.Art_173_2.Alt.informationUseProhibitionElements v0
    (a, b, fun _ => String.intercalate ", " [
      "f.coveredSource=" ++ toString c0,
      "f.recipientFromCoveredSource=" ++ toString c1,
      "f.disclosedInformation=" ++ toString c2,
      "f.usedInCoveredDerivativeTrading=" ++ toString c3,
      "f.usedInUnderlyingTrading=" ++ toString c4,
      "f.causedAnotherToUseThatInformationInCoveredDerivativeOrItsUnderlyingTrading=" ++ toString c5])

#eval emit "informationUseProhibitionElements" true result_informationUseProhibitionElements

#eval do
  let results : List CmpResult := [
    result_designatedUnderlying,
    result_excludedReportDay,
    result_withinFiveDays,
    result_reportTimely,
    result_coveredDerivative,
    result_atOrAboveNoticeQuantity,
    result_initialReportRequired,
    result_becameHolderAtNoticeQuantity,
    result_initialReportRequiredFromQuantities,
    result_changeReportRequired,
    result_changeReportRequiredFromQuantity,
    result_holdingReportFieldsComplete,
    result_proxyReportPermitted,
    result_triggerByDayBeforeReport,
    result_combinedReportRequired,
    result_combinedReportRequiredFromDates,
    result_combinedReportSatisfied,
    result_reportDeliverySatisfied,
    result_initialSubmissionComplete,
    result_changeSubmissionComplete,
    result_policyRole,
    result_informationRole,
    result_underlyingWorkRole,
    result_coveredInformationSource,
    result_coveredInformationRecipient,
    result_informationUseProhibitionElements]
  let withDiff := (results.filter (fun (r : CmpResult) => r.diffs != 0)).length
  IO.println s!"CMP_TOTAL functions={results.length} compared={results.length} skipped=0 with_diff={withDiff}"

end KR.Act_010513.Art_173_2.Cmp
