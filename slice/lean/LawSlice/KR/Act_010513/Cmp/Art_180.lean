import LawSlice.KR.Act_010513.Art_180
import LawSlice.KR.Act_010513.Alt.Art_180

namespace KR.Act_010513.Art_180.Cmp

open KR.Act_010513.Art_180

set_option maxRecDepth 4096
set_option maxHeartbeats 0

private structure CmpResult where
  name : String
  inputs : Nat
  diff : Nat
  exhaustive : Bool
  witnesses : Array String

private def compareInputs (name : String) (exhaustive : Bool) (xs : List alpha)
    (evalA evalB : alpha -> Bool) (describe : alpha -> String) : CmpResult := Id.run do
  let mut diff := 0
  let mut witnesses : Array String := #[]
  for x in xs do
    let va := evalA x
    let vb := evalB x
    if va != vb then
      diff := diff + 1
      if witnesses.size < 5 then
        witnesses := witnesses.push s!"DIFF {name} A={va} B={vb} input={describe x}"
  return ⟨name, xs.length, diff, exhaustive, witnesses⟩

private def printResult (r : CmpResult) : IO Unit := do
  IO.println s!"CMP {r.name} inputs={r.inputs} diff={r.diff} exhaustive={r.exhaustive}"
  for w in r.witnesses do
    IO.println w

private def allBits : Nat -> List (Array Bool)
  | 0 => [#[]]
  | n + 1 =>
    let tails := allBits n
    [true, false].flatMap fun b => tails.map fun tail => #[b] ++ tail

-- One assignment for every zero-, one-, or two-field flip of both uniform bases.
-- Field indices are global across all arguments of a function.
private def sparseBits (n : Nat) : List (Array Bool) :=
  let indices := List.range n
  let pairs := indices.flatMap fun i =>
    (indices.filter fun j => decide (i < j)).map fun j => [i, j]
  let flips := [[]] ++ (indices.map fun i => [i]) ++ pairs
  [true, false].flatMap fun base =>
    flips.map fun fs => (indices.map fun i => if fs.contains i then !base else base).toArray

private def showBits (names : List String) (exhaustive : Bool) (bits : Array Bool) : String :=
  let fields := names.zip bits.toList
  if exhaustive then
    String.intercalate ", " (fields.map fun (name, value) => s!"{name}={value}")
  else
    -- Sparse assignments have a unique majority base; the remaining fields are overrides.
    let base := decide (bits.toList.count true * 2 >= bits.size)
    let changed := fields.filter fun p => p.2 != base
    String.intercalate ", " (s!"all_other_fields={base}" ::
      (changed.map fun (name, value) => s!"{name}={value}"))

private def makeSecurityFacts (bits : Array Bool) (offset : Nat) : SecurityFacts :=
  ⟨bits[offset + 0]!,
    bits[offset + 1]!,
    bits[offset + 2]!,
    bits[offset + 3]!,
    bits[offset + 4]!,
    bits[offset + 5]!,
    bits[offset + 6]!,
    bits[offset + 7]!,
    bits[offset + 8]!⟩

private def fieldsSecurityFacts (argName : String) : List String :=
  ["convertibleBond",
    "warrantBond",
    "profitParticipationBond",
    "exchangeableBond",
    "equitySecurity",
    "beneficiarySecurity",
    "derivativeLinkedSecurity",
    "depositaryReceipt",
    "relatedToItemsOneThroughFour"].map fun name => argName ++ "." ++ name

private def makeBorrowedMethodFacts (bits : Array Bool) (offset : Nat) : BorrowedMethodFacts :=
  ⟨bits[offset + 0]!,
    bits[offset + 1]!,
    bits[offset + 2]!,
    bits[offset + 3]!,
    bits[offset + 4]!,
    bits[offset + 5]!,
    bits[offset + 6]!,
    bits[offset + 7]!,
    bits[offset + 8]!,
    bits[offset + 9]!,
    bits[offset + 10]!,
    bits[offset + 11]!,
    bits[offset + 12]!,
    bits[offset + 13]!,
    bits[offset + 14]!,
    bits[offset + 15]!,
    bits[offset + 16]!,
    bits[offset + 17]!,
    bits[offset + 18]!,
    bits[offset + 19]!,
    bits[offset + 20]!,
    bits[offset + 21]!,
    bits[offset + 22]!,
    bits[offset + 23]!⟩

private def fieldsBorrowedMethodFacts (argName : String) : List String :=
  ["atsShortSale",
    "priceUnderExchangeMarketRules",
    "priceUnderAtsRules",
    "investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker",
    "investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToAtsParticipantBroker",
    "investorNotifiedBrokerWhetherShort",
    "investorIsListedIssuerOfficerOrEmployee",
    "investorNotifiedBrokerOfficerOrEmployee",
    "brokerReceivedInvestorSaleEntrustment",
    "brokerConfirmedWhetherShort",
    "brokerConfirmedWhetherSettlementPossible",
    "brokerConfirmationUnderExchangeRules",
    "brokerConfirmationUnderAtsRules",
    "settlementFailureConcern",
    "brokerAcceptedShortEntrustment",
    "brokerPlacedShortOrder",
    "brokerReceivedInvestorShortEntrustment",
    "exchangeBrokerNotifiedExchangeThatSaleWasShort",
    "atsBrokerNotifiedAtsThatSaleWasShort",
    "atsNotifiedExchangeOfShortSaleDetails",
    "exchangeMemberDealerOrBrokerSubmittedSaleBidOrOrder",
    "memberNotifiedExchangeThatSaleWasShort",
    "atsParticipantDealerOrBrokerSubmittedSaleBidOrOrderToAts",
    "participantNotifiedAtsThatSaleWasShort"].map fun name => argName ++ "." ++ name

private def makeDecreeNonShortFacts (bits : Array Bool) (offset : Nat) : DecreeNonShortFacts :=
  ⟨bits[offset + 0]!,
    bits[offset + 1]!,
    bits[offset + 2]!,
    bits[offset + 3]!,
    bits[offset + 4]!,
    bits[offset + 5]!,
    bits[offset + 6]!,
    bits[offset + 7]!,
    bits[offset + 8]!,
    bits[offset + 9]!,
    bits[offset + 10]!,
    bits[offset + 11]!,
    bits[offset + 12]!,
    bits[offset + 13]!⟩

private def fieldsDecreeNonShortFacts (argName : String) : List String :=
  ["settlementPossibleBySettlementDate",
    "listedSecuritySale",
    "heldAtCustodianOtherThanBrokerEntrustedWithSaleOrder",
    "ownershipConfirmedByOtherMeans",
    "saleOfFundSecuritiesToReceiveByAdditionalIssuanceOfListedFund",
    "saleOfListedSecuritiesToReceiveByEtfRedemption",
    "saleOfListedSecuritiesToAcquireByDepositaryReceiptDepositContractTermination",
    "saleOfLentListedSecurity",
    "returnConfirmed",
    "saleOfListedSecuritiesToReceiveByOffMarketTrade",
    "saleOfDepositaryReceiptsToAcquireByDeposit",
    "depositedItemsOneThroughFour",
    "saleOfListedSecurityToReceiveByContractOrAgreementOrRightsExercise",
    "prescribedByExchangeMarketRules"].map fun name => argName ++ "." ++ name

private def makeNonShortFacts (bits : Array Bool) (offset : Nat) : NonShortFacts :=
  ⟨bits[offset + 0]!,
    bits[offset + 1]!,
    bits[offset + 2]!,
    bits[offset + 3]!,
    bits[offset + 4]!,
    bits[offset + 5]!,
    bits[offset + 6]!⟩

private def fieldsNonShortFacts (argName : String) : List String :=
  ["saleOfListedSecurityWithPurchaseContractOnMarket",
    "withinPurchasedQuantity",
    "saleBeforeSettlementDate",
    "saleOfSharesToAcquireByBondRightsOrCapitalIncreaseOrStockDividendOrSimilar",
    "sharesListedBySettlementDate",
    "settlementPossibleBySettlementDate",
    "noSettlementFailureConcern"].map fun name => argName ++ "." ++ name

private def makeShortSaleFacts (bits : Array Bool) (offset : Nat) : ShortSaleFacts :=
  ⟨bits[offset + 0]!,
    bits[offset + 1]!,
    bits[offset + 2]!,
    bits[offset + 3]!,
    bits[offset + 4]!,
    bits[offset + 5]!,
    bits[offset + 6]!⟩

private def fieldsShortSaleFacts (argName : String) : List String :=
  ["onSecuritiesMarketIncludingAts",
    "listedSecurity",
    "saleOfUnownedListedSecurity",
    "saleToSettleWithBorrowedListedSecurity",
    "sells",
    "entrusts",
    "acceptsEntrustment"].map fun name => argName ++ "." ++ name

private def makeRestrictionFacts (bits : Array Bool) (offset : Nat) : RestrictionFacts :=
  ⟨bits[offset + 0]!,
    bits[offset + 1]!,
    bits[offset + 2]!⟩

private def fieldsRestrictionFacts (argName : String) : List String :=
  ["riskToMarketStabilityAndFairPriceFormation",
    "exchangeRequested",
    "restrictionScopeTradeTypesAndTermEtcSpecified"].map fun name => argName ++ "." ++ name

private def result_bondSecurity : CmpResult :=
  compareInputs "bondSecurity" true (allBits 9)
    (fun bits => KR.Act_010513.Art_180.bondSecurity (makeSecurityFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.bondSecurity (makeSecurityFacts bits 0))
    (showBits ((fieldsSecurityFacts "f")) true)

#eval printResult result_bondSecurity

private def result_eligibleDepositaryReceipt : CmpResult :=
  compareInputs "eligibleDepositaryReceipt" true (allBits 9)
    (fun bits => KR.Act_010513.Art_180.eligibleDepositaryReceipt (makeSecurityFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.eligibleDepositaryReceipt (makeSecurityFacts bits 0))
    (showBits ((fieldsSecurityFacts "f")) true)

#eval printResult result_eligibleDepositaryReceipt

private def result_prescribedSecurity : CmpResult :=
  compareInputs "prescribedSecurity" true (allBits 9)
    (fun bits => KR.Act_010513.Art_180.prescribedSecurity (makeSecurityFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.prescribedSecurity (makeSecurityFacts bits 0))
    (showBits ((fieldsSecurityFacts "f")) true)

#eval printResult result_prescribedSecurity

private def result_prescribedPrice : CmpResult :=
  compareInputs "prescribedPrice" false (sparseBits 24)
    (fun bits => KR.Act_010513.Art_180.prescribedPrice (makeBorrowedMethodFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.prescribedPrice (makeBorrowedMethodFacts bits 0))
    (showBits ((fieldsBorrowedMethodFacts "f")) false)

#eval printResult result_prescribedPrice

private def result_investorRoute : CmpResult :=
  compareInputs "investorRoute" false (sparseBits 24)
    (fun bits => KR.Act_010513.Art_180.investorRoute (makeBorrowedMethodFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.investorRoute (makeBorrowedMethodFacts bits 0))
    (showBits ((fieldsBorrowedMethodFacts "f")) false)

#eval printResult result_investorRoute

private def result_investorNotification : CmpResult :=
  compareInputs "investorNotification" false (sparseBits 24)
    (fun bits => KR.Act_010513.Art_180.investorNotification (makeBorrowedMethodFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.investorNotification (makeBorrowedMethodFacts bits 0))
    (showBits ((fieldsBorrowedMethodFacts "f")) false)

#eval printResult result_investorNotification

private def result_brokerConfirmation : CmpResult :=
  compareInputs "brokerConfirmation" false (sparseBits 24)
    (fun bits => KR.Act_010513.Art_180.brokerConfirmation (makeBorrowedMethodFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.brokerConfirmation (makeBorrowedMethodFacts bits 0))
    (showBits ((fieldsBorrowedMethodFacts "f")) false)

#eval printResult result_brokerConfirmation

private def result_brokerSettlementGuard : CmpResult :=
  compareInputs "brokerSettlementGuard" false (sparseBits 24)
    (fun bits => KR.Act_010513.Art_180.brokerSettlementGuard (makeBorrowedMethodFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.brokerSettlementGuard (makeBorrowedMethodFacts bits 0))
    (showBits ((fieldsBorrowedMethodFacts "f")) false)

#eval printResult result_brokerSettlementGuard

private def result_exchangeBrokerNotification : CmpResult :=
  compareInputs "exchangeBrokerNotification" false (sparseBits 24)
    (fun bits => KR.Act_010513.Art_180.exchangeBrokerNotification (makeBorrowedMethodFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.exchangeBrokerNotification (makeBorrowedMethodFacts bits 0))
    (showBits ((fieldsBorrowedMethodFacts "f")) false)

#eval printResult result_exchangeBrokerNotification

private def result_atsBrokerNotification : CmpResult :=
  compareInputs "atsBrokerNotification" false (sparseBits 24)
    (fun bits => KR.Act_010513.Art_180.atsBrokerNotification (makeBorrowedMethodFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.atsBrokerNotification (makeBorrowedMethodFacts bits 0))
    (showBits ((fieldsBorrowedMethodFacts "f")) false)

#eval printResult result_atsBrokerNotification

private def result_investorOrderMethod : CmpResult :=
  compareInputs "investorOrderMethod" false (sparseBits 24)
    (fun bits => KR.Act_010513.Art_180.investorOrderMethod (makeBorrowedMethodFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.investorOrderMethod (makeBorrowedMethodFacts bits 0))
    (showBits ((fieldsBorrowedMethodFacts "f")) false)

#eval printResult result_investorOrderMethod

private def result_exchangeMemberOrderMethod : CmpResult :=
  compareInputs "exchangeMemberOrderMethod" false (sparseBits 24)
    (fun bits => KR.Act_010513.Art_180.exchangeMemberOrderMethod (makeBorrowedMethodFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.exchangeMemberOrderMethod (makeBorrowedMethodFacts bits 0))
    (showBits ((fieldsBorrowedMethodFacts "f")) false)

#eval printResult result_exchangeMemberOrderMethod

private def result_atsParticipantOrderMethod : CmpResult :=
  compareInputs "atsParticipantOrderMethod" false (sparseBits 24)
    (fun bits => KR.Act_010513.Art_180.atsParticipantOrderMethod (makeBorrowedMethodFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.atsParticipantOrderMethod (makeBorrowedMethodFacts bits 0))
    (showBits ((fieldsBorrowedMethodFacts "f")) false)

#eval printResult result_atsParticipantOrderMethod

private def result_prescribedBorrowedMethod : CmpResult :=
  compareInputs "prescribedBorrowedMethod" false (sparseBits 24)
    (fun bits => KR.Act_010513.Art_180.prescribedBorrowedMethod (makeBorrowedMethodFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.prescribedBorrowedMethod (makeBorrowedMethodFacts bits 0))
    (showBits ((fieldsBorrowedMethodFacts "f")) false)

#eval printResult result_prescribedBorrowedMethod

private def result_otherCustodyOrOwnershipSale : CmpResult :=
  compareInputs "otherCustodyOrOwnershipSale" true (allBits 14)
    (fun bits => KR.Act_010513.Art_180.otherCustodyOrOwnershipSale (makeDecreeNonShortFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.otherCustodyOrOwnershipSale (makeDecreeNonShortFacts bits 0))
    (showBits ((fieldsDecreeNonShortFacts "f")) true)

#eval printResult result_otherCustodyOrOwnershipSale

private def result_lentSecurityReturnSale : CmpResult :=
  compareInputs "lentSecurityReturnSale" true (allBits 14)
    (fun bits => KR.Act_010513.Art_180.lentSecurityReturnSale (makeDecreeNonShortFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.lentSecurityReturnSale (makeDecreeNonShortFacts bits 0))
    (showBits ((fieldsDecreeNonShortFacts "f")) true)

#eval printResult result_lentSecurityReturnSale

private def result_depositaryReceiptAcquisitionSale : CmpResult :=
  compareInputs "depositaryReceiptAcquisitionSale" true (allBits 14)
    (fun bits => KR.Act_010513.Art_180.depositaryReceiptAcquisitionSale (makeDecreeNonShortFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.depositaryReceiptAcquisitionSale (makeDecreeNonShortFacts bits 0))
    (showBits ((fieldsDecreeNonShortFacts "f")) true)

#eval printResult result_depositaryReceiptAcquisitionSale

private def result_otherDeliverySale : CmpResult :=
  compareInputs "otherDeliverySale" true (allBits 14)
    (fun bits => KR.Act_010513.Art_180.otherDeliverySale (makeDecreeNonShortFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.otherDeliverySale (makeDecreeNonShortFacts bits 0))
    (showBits ((fieldsDecreeNonShortFacts "f")) true)

#eval printResult result_otherDeliverySale

private def result_prescribedNonShortCase : CmpResult :=
  compareInputs "prescribedNonShortCase" true (allBits 14)
    (fun bits => KR.Act_010513.Art_180.prescribedNonShortCase (makeDecreeNonShortFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.prescribedNonShortCase (makeDecreeNonShortFacts bits 0))
    (showBits ((fieldsDecreeNonShortFacts "f")) true)

#eval printResult result_prescribedNonShortCase

private def result_preSettlementPurchaseSale : CmpResult :=
  compareInputs "preSettlementPurchaseSale" true (allBits 7)
    (fun bits => KR.Act_010513.Art_180.preSettlementPurchaseSale (makeNonShortFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.preSettlementPurchaseSale (makeNonShortFacts bits 0))
    (showBits ((fieldsNonShortFacts "f")) true)

#eval printResult result_preSettlementPurchaseSale

private def result_acquisitionRightsSale : CmpResult :=
  compareInputs "acquisitionRightsSale" true (allBits 7)
    (fun bits => KR.Act_010513.Art_180.acquisitionRightsSale (makeNonShortFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.acquisitionRightsSale (makeNonShortFacts bits 0))
    (showBits ((fieldsNonShortFacts "f")) true)

#eval printResult result_acquisitionRightsSale

private def result_otherNonShortCase : CmpResult :=
  compareInputs "otherNonShortCase" false (sparseBits 21)
    (fun bits => KR.Act_010513.Art_180.otherNonShortCase (makeNonShortFacts bits 0) (makeDecreeNonShortFacts bits 7))
    (fun bits => KR.Act_010513.Art_180.Alt.otherNonShortCase (makeNonShortFacts bits 0) (makeDecreeNonShortFacts bits 7))
    (showBits ((fieldsNonShortFacts "f") ++ (fieldsDecreeNonShortFacts "g")) false)

#eval printResult result_otherNonShortCase

private def result_nonShortCase : CmpResult :=
  compareInputs "nonShortCase" false (sparseBits 21)
    (fun bits => KR.Act_010513.Art_180.nonShortCase (makeNonShortFacts bits 0) (makeDecreeNonShortFacts bits 7))
    (fun bits => KR.Act_010513.Art_180.Alt.nonShortCase (makeNonShortFacts bits 0) (makeDecreeNonShortFacts bits 7))
    (showBits ((fieldsNonShortFacts "f") ++ (fieldsDecreeNonShortFacts "g")) false)

#eval printResult result_nonShortCase

private def result_shortSaleClassified : CmpResult :=
  compareInputs "shortSaleClassified" false (sparseBits 37)
    (fun bits => KR.Act_010513.Art_180.shortSaleClassified (makeShortSaleFacts bits 0) (makeSecurityFacts bits 7) (makeNonShortFacts bits 16) (makeDecreeNonShortFacts bits 23))
    (fun bits => KR.Act_010513.Art_180.Alt.shortSaleClassified (makeShortSaleFacts bits 0) (makeSecurityFacts bits 7) (makeNonShortFacts bits 16) (makeDecreeNonShortFacts bits 23))
    (showBits ((fieldsShortSaleFacts "f") ++ (fieldsSecurityFacts "s") ++ (fieldsNonShortFacts "n") ++ (fieldsDecreeNonShortFacts "g")) false)

#eval printResult result_shortSaleClassified

private def result_borrowedShortException : CmpResult :=
  compareInputs "borrowedShortException" false (sparseBits 61)
    (fun bits => KR.Act_010513.Art_180.borrowedShortException (makeShortSaleFacts bits 0) (makeSecurityFacts bits 7) (makeNonShortFacts bits 16) (makeDecreeNonShortFacts bits 23) (makeBorrowedMethodFacts bits 37))
    (fun bits => KR.Act_010513.Art_180.Alt.borrowedShortException (makeShortSaleFacts bits 0) (makeSecurityFacts bits 7) (makeNonShortFacts bits 16) (makeDecreeNonShortFacts bits 23) (makeBorrowedMethodFacts bits 37))
    (showBits ((fieldsShortSaleFacts "f") ++ (fieldsSecurityFacts "s") ++ (fieldsNonShortFacts "n") ++ (fieldsDecreeNonShortFacts "g") ++ (fieldsBorrowedMethodFacts "m")) false)

#eval printResult result_borrowedShortException

private def result_shortSaleProhibition : CmpResult :=
  compareInputs "shortSaleProhibition" false (sparseBits 61)
    (fun bits => KR.Act_010513.Art_180.shortSaleProhibition (makeShortSaleFacts bits 0) (makeSecurityFacts bits 7) (makeNonShortFacts bits 16) (makeDecreeNonShortFacts bits 23) (makeBorrowedMethodFacts bits 37))
    (fun bits => KR.Act_010513.Art_180.Alt.shortSaleProhibition (makeShortSaleFacts bits 0) (makeSecurityFacts bits 7) (makeNonShortFacts bits 16) (makeDecreeNonShortFacts bits 23) (makeBorrowedMethodFacts bits 37))
    (showBits ((fieldsShortSaleFacts "f") ++ (fieldsSecurityFacts "s") ++ (fieldsNonShortFacts "n") ++ (fieldsDecreeNonShortFacts "g") ++ (fieldsBorrowedMethodFacts "m")) false)

#eval printResult result_shortSaleProhibition

private def result_borrowedRestrictionAuthority : CmpResult :=
  compareInputs "borrowedRestrictionAuthority" true (allBits 3)
    (fun bits => KR.Act_010513.Art_180.borrowedRestrictionAuthority (makeRestrictionFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.borrowedRestrictionAuthority (makeRestrictionFacts bits 0))
    (showBits ((fieldsRestrictionFacts "f")) true)

#eval printResult result_borrowedRestrictionAuthority

private def result_borrowedRestrictionConditions : CmpResult :=
  compareInputs "borrowedRestrictionConditions" true (allBits 3)
    (fun bits => KR.Act_010513.Art_180.borrowedRestrictionConditions (makeRestrictionFacts bits 0))
    (fun bits => KR.Act_010513.Art_180.Alt.borrowedRestrictionConditions (makeRestrictionFacts bits 0))
    (showBits ((fieldsRestrictionFacts "f")) true)

#eval printResult result_borrowedRestrictionConditions

#eval do
  let results := [result_bondSecurity,
    result_eligibleDepositaryReceipt,
    result_prescribedSecurity,
    result_prescribedPrice,
    result_investorRoute,
    result_investorNotification,
    result_brokerConfirmation,
    result_brokerSettlementGuard,
    result_exchangeBrokerNotification,
    result_atsBrokerNotification,
    result_investorOrderMethod,
    result_exchangeMemberOrderMethod,
    result_atsParticipantOrderMethod,
    result_prescribedBorrowedMethod,
    result_otherCustodyOrOwnershipSale,
    result_lentSecurityReturnSale,
    result_depositaryReceiptAcquisitionSale,
    result_otherDeliverySale,
    result_prescribedNonShortCase,
    result_preSettlementPurchaseSale,
    result_acquisitionRightsSale,
    result_otherNonShortCase,
    result_nonShortCase,
    result_shortSaleClassified,
    result_borrowedShortException,
    result_shortSaleProhibition,
    result_borrowedRestrictionAuthority,
    result_borrowedRestrictionConditions]
  let withDiff := (results.filter fun (r : CmpResult) => r.diff != 0).length
  IO.println s!"CMP_TOTAL functions=28 compared={results.length} skipped=0 with_diff={withDiff}"

end KR.Act_010513.Art_180.Cmp
