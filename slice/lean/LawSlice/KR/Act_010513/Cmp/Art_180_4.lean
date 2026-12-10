import LawSlice.KR.Act_010513.Art_180_4
import LawSlice.KR.Act_010513.Alt.Art_180_4

namespace KR.Act_010513.Art_180_4.Cmp

-- Generated from the BODY signatures and their SCOPE nodes.
-- Finite products up to 65536 inputs are exhaustive; larger Boolean products
-- use both uniform bases with zero, one, or two distinct field flips.
-- Numeric arguments use 0 and the neighbors of every decimal integer in the
-- linked text (including references and amendment metadata); Nat drops negatives.
private def boolValues : List Bool := [true, false]

private def flipped (n : Nat) (base : Bool) (flips : List Nat) : List Bool :=
  (List.range n).map fun i => if flips.contains i then !base else base

private def flipVectors (n : Nat) : List (List Bool) :=
  boolValues.flatMap fun base =>
    let positions := List.range n
    [flipped n base []] ++
      positions.map (fun i => flipped n base [i]) ++
      positions.flatMap (fun i =>
        (positions.filter fun j => decide (i < j)).map fun j => flipped n base [i, j])

private structure Comparison where
  name : String
  inputs : Nat
  diff : Nat
  exhaustive : Bool
  witnesses : List String

private def compareInputs {Input : Type} (name : String) (exhaustive : Bool)
    (inputs : List Input) (a b : Input → Bool) (showInput : Input → String) : Comparison := Id.run do
  let mut diff := 0
  let mut witnesses : List String := []
  for input in inputs do
    let av := a input
    let bv := b input
    if av != bv then
      diff := diff + 1
      if diff <= 5 then
        witnesses := witnesses ++ [s!"DIFF {name} A={av} B={bv} input={showInput input}"]
  return ⟨name, inputs.length, diff, exhaustive, witnesses⟩

private def reportComparison (r : Comparison) : IO Unit := do
  IO.println s!"CMP {r.name} inputs={r.inputs} diff={r.diff} exhaustive={r.exhaustive}"
  for witness in r.witnesses do
    IO.println witness

private def allSharePeriodFacts : List SharePeriodFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.map fun b1 =>
      ⟨b0, b1⟩

private def renderSharePeriodFacts (x : SharePeriodFacts) : String :=
  s!"afterEarliestDisclosureDay={x.afterEarliestDisclosureDay}, noLaterThanOfferingOrSalePriceDecisionDay={x.noLaterThanOfferingOrSalePriceDecisionDay}"

private def allBondPeriodFacts : List BondPeriodFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.map fun b2 =>
        ⟨b0, b1, b2⟩

private def renderBondPeriodFacts (x : BondPeriodFacts) : String :=
  s!"afterEarliestDisclosureDay={x.afterEarliestDisclosureDay}, noLaterThanConversionOrExercisePriceDecisionDay={x.noLaterThanConversionOrExercisePriceDecisionDay}, priceDecisionDayBeforeIssuanceDay={x.priceDecisionDayBeforeIssuanceDay}"

private def allPurchaseFacts : List PurchaseFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.flatMap fun b2 =>
        boolValues.flatMap fun b3 =>
          boolValues.map fun b4 =>
            ⟨b0, b1, b2, b3, b4⟩

private def renderPurchaseFacts (x : PurchaseFacts) : String :=
  s!"purchaseExceedsAllShortOrders={x.purchaseExceedsAllShortOrders}, boughtByPriceCompetition={x.boughtByPriceCompetition}, onMultilateralTradingCompany={x.onMultilateralTradingCompany}, withinExchangeRegularHoursUnderRules={x.withinExchangeRegularHoursUnderRules}, withinMultilateralRegularHoursUnderRules={x.withinMultilateralRegularHoursUnderRules}"

private def allNoticeExceptionFacts : List NoticeExceptionFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.flatMap fun b2 =>
        boolValues.flatMap fun b3 =>
          boolValues.map fun b4 =>
            ⟨b0, b1, b2, b3, b4⟩

private def renderNoticeExceptionFacts (x : NoticeExceptionFacts) : String :=
  s!"liquiditySupplyForRelevantShares={x.liquiditySupplyForRelevantShares}, shortSoldOrEntrustedShortOrder={x.shortSoldOrEntrustedShortOrder}, fscLiquidityNoticeSatisfied={x.fscLiquidityNoticeSatisfied}, analogousToItemOneOrTwo={x.analogousToItemOneOrTwo}, fscNoticeReasonForSmoothTrading={x.fscNoticeReasonForSmoothTrading}"

private def allShareAcquisitionFacts : List ShareAcquisitionFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.flatMap fun b2 =>
        boolValues.flatMap fun b3 =>
          boolValues.flatMap fun b4 =>
            boolValues.flatMap fun b5 =>
              boolValues.map fun b6 =>
                ⟨b0, b1, b2, b3, b4, b5, b6⟩

private def renderShareAcquisitionFacts (x : ShareAcquisitionFacts) : String :=
  s!"listedShareOfferingOrSalePlanDisclosed={x.listedShareOfferingOrSalePlanDisclosed}, beforeOfferingOrSalePriceDecision={x.beforeOfferingOrSalePriceDecision}, sameIssueInSecuritiesMarket={x.sameIssueInSecuritiesMarket}, shortSold={x.shortSold}, entrustedShortOrder={x.entrustedShortOrder}, acquisitionUnderThatOfferingOrSale={x.acquisitionUnderThatOfferingOrSale}, fairOfferingOrSalePriceFormationNotImpaired={x.fairOfferingOrSalePriceFormationNotImpaired}"

private def allBondAcquisitionFacts : List BondAcquisitionFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.flatMap fun b2 =>
        boolValues.flatMap fun b3 =>
          boolValues.flatMap fun b4 =>
            boolValues.flatMap fun b5 =>
              boolValues.map fun b6 =>
                ⟨b0, b1, b2, b3, b4, b5, b6⟩

private def renderBondAcquisitionFacts (x : BondAcquisitionFacts) : String :=
  s!"listedCorporationConvertibleOrWarrantBondIssuePlanDisclosed={x.listedCorporationConvertibleOrWarrantBondIssuePlanDisclosed}, beforeConversionOrExercisePriceDecision={x.beforeConversionOrExercisePriceDecision}, issuerSharesInSecuritiesMarket={x.issuerSharesInSecuritiesMarket}, shortSold={x.shortSold}, entrustedShortOrder={x.entrustedShortOrder}, acquisitionOfConvertibleOrWarrantBondUnderThatIssue={x.acquisitionOfConvertibleOrWarrantBondUnderThatIssue}, fairConversionOrExercisePriceFormationNotImpaired={x.fairConversionOrExercisePriceFormationNotImpaired}"

private def cases_sharePeriod : List (SharePeriodFacts) :=
  allSharePeriodFacts.map fun f =>
    f

private def cmp_sharePeriod : Comparison :=
  compareInputs "sharePeriod" true cases_sharePeriod
    (fun f => KR.Act_010513.Art_180_4.sharePeriod f)
    (fun f => KR.Act_010513.Art_180_4.Alt.sharePeriod f)
    (fun f => s!"f=({renderSharePeriodFacts f})")

#eval reportComparison cmp_sharePeriod

private def cases_sharePeriodByDays : List (Int × Int × Int) :=
  ([0,1,2,3,4,5,24,25,26,122,123,124,128,129,130,131,179,180,181,390,391,392,2024,2025,2026] : List Int).flatMap fun earliestDisclosureDay =>
    ([0,1,2,3,4,5,24,25,26,122,123,124,128,129,130,131,179,180,181,390,391,392,2024,2025,2026] : List Int).flatMap fun priceDecisionDay =>
      ([0,1,2,3,4,5,24,25,26,122,123,124,128,129,130,131,179,180,181,390,391,392,2024,2025,2026] : List Int).map fun eventDay =>
        (earliestDisclosureDay, priceDecisionDay, eventDay)

private def cmp_sharePeriodByDays : Comparison :=
  compareInputs "sharePeriodByDays" false cases_sharePeriodByDays
    (fun (earliestDisclosureDay, priceDecisionDay, eventDay) => KR.Act_010513.Art_180_4.sharePeriodByDays earliestDisclosureDay priceDecisionDay eventDay)
    (fun (earliestDisclosureDay, priceDecisionDay, eventDay) => KR.Act_010513.Art_180_4.Alt.sharePeriodByDays earliestDisclosureDay priceDecisionDay eventDay)
    (fun (earliestDisclosureDay, priceDecisionDay, eventDay) => s!"earliestDisclosureDay={earliestDisclosureDay}, priceDecisionDay={priceDecisionDay}, eventDay={eventDay}")

#eval reportComparison cmp_sharePeriodByDays

private def cases_bondPeriod : List (BondPeriodFacts) :=
  allBondPeriodFacts.map fun f =>
    f

private def cmp_bondPeriod : Comparison :=
  compareInputs "bondPeriod" true cases_bondPeriod
    (fun f => KR.Act_010513.Art_180_4.bondPeriod f)
    (fun f => KR.Act_010513.Art_180_4.Alt.bondPeriod f)
    (fun f => s!"f=({renderBondPeriodFacts f})")

#eval reportComparison cmp_bondPeriod

private def cases_bondPeriodByDays : List (Int × Int × Int × Int) :=
  ([0,1,2,3,4,5,24,25,26,122,123,124,128,129,130,131,179,180,181,390,391,392,2024,2025,2026] : List Int).flatMap fun earliestDisclosureDay =>
    ([0,1,2,3,4,5,24,25,26,122,123,124,128,129,130,131,179,180,181,390,391,392,2024,2025,2026] : List Int).flatMap fun priceDecisionDay =>
      ([0,1,2,3,4,5,24,25,26,122,123,124,128,129,130,131,179,180,181,390,391,392,2024,2025,2026] : List Int).flatMap fun issuanceDay =>
        ([0,1,2,3,4,5,24,25,26,122,123,124,128,129,130,131,179,180,181,390,391,392,2024,2025,2026] : List Int).map fun eventDay =>
          (earliestDisclosureDay, priceDecisionDay, issuanceDay, eventDay)

private def cmp_bondPeriodByDays : Comparison :=
  compareInputs "bondPeriodByDays" false cases_bondPeriodByDays
    (fun (earliestDisclosureDay, priceDecisionDay, issuanceDay, eventDay) => KR.Act_010513.Art_180_4.bondPeriodByDays earliestDisclosureDay priceDecisionDay issuanceDay eventDay)
    (fun (earliestDisclosureDay, priceDecisionDay, issuanceDay, eventDay) => KR.Act_010513.Art_180_4.Alt.bondPeriodByDays earliestDisclosureDay priceDecisionDay issuanceDay eventDay)
    (fun (earliestDisclosureDay, priceDecisionDay, issuanceDay, eventDay) => s!"earliestDisclosureDay={earliestDisclosureDay}, priceDecisionDay={priceDecisionDay}, issuanceDay={issuanceDay}, eventDay={eventDay}")

#eval reportComparison cmp_bondPeriodByDays

private def cases_purchaseExceedsShortOrders : List (Nat × Nat) :=
  ([0,1,2,3,4] : List Nat).flatMap fun purchaseQuantity =>
    ([0,1,2,3,4] : List Nat).map fun totalShortOrderQuantity =>
      (purchaseQuantity, totalShortOrderQuantity)

private def cmp_purchaseExceedsShortOrders : Comparison :=
  compareInputs "purchaseExceedsShortOrders" false cases_purchaseExceedsShortOrders
    (fun (purchaseQuantity, totalShortOrderQuantity) => KR.Act_010513.Art_180_4.purchaseExceedsShortOrders purchaseQuantity totalShortOrderQuantity)
    (fun (purchaseQuantity, totalShortOrderQuantity) => KR.Act_010513.Art_180_4.Alt.purchaseExceedsShortOrders purchaseQuantity totalShortOrderQuantity)
    (fun (purchaseQuantity, totalShortOrderQuantity) => s!"purchaseQuantity={purchaseQuantity}, totalShortOrderQuantity={totalShortOrderQuantity}")

#eval reportComparison cmp_purchaseExceedsShortOrders

private def cases_purchaseException : List (Bool × PurchaseFacts) :=
  boolValues.flatMap fun contractDateInApplicablePeriod =>
    allPurchaseFacts.map fun f =>
      (contractDateInApplicablePeriod, f)

private def cmp_purchaseException : Comparison :=
  compareInputs "purchaseException" true cases_purchaseException
    (fun (contractDateInApplicablePeriod, f) => KR.Act_010513.Art_180_4.purchaseException contractDateInApplicablePeriod f)
    (fun (contractDateInApplicablePeriod, f) => KR.Act_010513.Art_180_4.Alt.purchaseException contractDateInApplicablePeriod f)
    (fun (contractDateInApplicablePeriod, f) => s!"contractDateInApplicablePeriod={contractDateInApplicablePeriod}, f=({renderPurchaseFacts f})")

#eval reportComparison cmp_purchaseException

private def cases_decreeException : List (Bool × PurchaseFacts × NoticeExceptionFacts) :=
  boolValues.flatMap fun purchaseContractDateInApplicablePeriod =>
    allPurchaseFacts.flatMap fun p =>
      allNoticeExceptionFacts.map fun n =>
        (purchaseContractDateInApplicablePeriod, p, n)

private def cmp_decreeException : Comparison :=
  compareInputs "decreeException" true cases_decreeException
    (fun (purchaseContractDateInApplicablePeriod, p, n) => KR.Act_010513.Art_180_4.decreeException purchaseContractDateInApplicablePeriod p n)
    (fun (purchaseContractDateInApplicablePeriod, p, n) => KR.Act_010513.Art_180_4.Alt.decreeException purchaseContractDateInApplicablePeriod p n)
    (fun (purchaseContractDateInApplicablePeriod, p, n) => s!"purchaseContractDateInApplicablePeriod={purchaseContractDateInApplicablePeriod}, p=({renderPurchaseFacts p}), n=({renderNoticeExceptionFacts n})")

#eval reportComparison cmp_decreeException

private def cases_shareAcquisitionRestricted : List (ShareAcquisitionFacts × SharePeriodFacts × SharePeriodFacts × PurchaseFacts × NoticeExceptionFacts) :=
  (flipVectors 21).map fun v =>
    (⟨v[0]!, v[1]!, v[2]!, v[3]!, v[4]!, v[5]!, v[6]!⟩, ⟨v[7]!, v[8]!⟩, ⟨v[9]!, v[10]!⟩, ⟨v[11]!, v[12]!, v[13]!, v[14]!, v[15]!⟩, ⟨v[16]!, v[17]!, v[18]!, v[19]!, v[20]!⟩)

private def cmp_shareAcquisitionRestricted : Comparison :=
  compareInputs "shareAcquisitionRestricted" false cases_shareAcquisitionRestricted
    (fun (f, shortPeriod, purchasePeriod, p, n) => KR.Act_010513.Art_180_4.shareAcquisitionRestricted f shortPeriod purchasePeriod p n)
    (fun (f, shortPeriod, purchasePeriod, p, n) => KR.Act_010513.Art_180_4.Alt.shareAcquisitionRestricted f shortPeriod purchasePeriod p n)
    (fun (f, shortPeriod, purchasePeriod, p, n) => s!"f=({renderShareAcquisitionFacts f}), shortPeriod=({renderSharePeriodFacts shortPeriod}), purchasePeriod=({renderSharePeriodFacts purchasePeriod}), p=({renderPurchaseFacts p}), n=({renderNoticeExceptionFacts n})")

#eval reportComparison cmp_shareAcquisitionRestricted

private def cases_bondAcquisitionRestricted : List (BondAcquisitionFacts × BondPeriodFacts × BondPeriodFacts × PurchaseFacts × NoticeExceptionFacts) :=
  (flipVectors 23).map fun v =>
    (⟨v[0]!, v[1]!, v[2]!, v[3]!, v[4]!, v[5]!, v[6]!⟩, ⟨v[7]!, v[8]!, v[9]!⟩, ⟨v[10]!, v[11]!, v[12]!⟩, ⟨v[13]!, v[14]!, v[15]!, v[16]!, v[17]!⟩, ⟨v[18]!, v[19]!, v[20]!, v[21]!, v[22]!⟩)

private def cmp_bondAcquisitionRestricted : Comparison :=
  compareInputs "bondAcquisitionRestricted" false cases_bondAcquisitionRestricted
    (fun (f, shortPeriod, purchasePeriod, p, n) => KR.Act_010513.Art_180_4.bondAcquisitionRestricted f shortPeriod purchasePeriod p n)
    (fun (f, shortPeriod, purchasePeriod, p, n) => KR.Act_010513.Art_180_4.Alt.bondAcquisitionRestricted f shortPeriod purchasePeriod p n)
    (fun (f, shortPeriod, purchasePeriod, p, n) => s!"f=({renderBondAcquisitionFacts f}), shortPeriod=({renderBondPeriodFacts shortPeriod}), purchasePeriod=({renderBondPeriodFacts purchasePeriod}), p=({renderPurchaseFacts p}), n=({renderNoticeExceptionFacts n})")

#eval reportComparison cmp_bondAcquisitionRestricted

private def comparisons : List Comparison := [cmp_sharePeriod, cmp_sharePeriodByDays, cmp_bondPeriod, cmp_bondPeriodByDays, cmp_purchaseExceedsShortOrders, cmp_purchaseException, cmp_decreeException, cmp_shareAcquisitionRestricted, cmp_bondAcquisitionRestricted]

#eval IO.println s!"CMP_TOTAL functions=9 compared={comparisons.length} skipped=0 with_diff={(comparisons.filter fun r => r.diff != 0).length}"

end KR.Act_010513.Art_180_4.Cmp
