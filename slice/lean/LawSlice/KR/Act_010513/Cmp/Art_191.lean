import LawSlice.KR.Act_010513.Art_191
import LawSlice.KR.Act_010513.Alt.Art_191

namespace KR.Act_010513.Art_191.Cmp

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

def fromBitsResolutionClaimFacts (row : List Bool) : ResolutionClaimFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allResolutionClaimFacts : List ResolutionClaimFacts :=
  (allBits 3).map fromBitsResolutionClaimFacts

def renderResolutionClaimFacts (x : ResolutionClaimFacts) : String :=
  String.intercalate ", " [s!"opposesBeneficiaryMeetingResolutionOnTrustContractChangeUnder188_2ChapeauLatterSentenceOrMergerUnder193_2={x.opposesBeneficiaryMeetingResolutionOnTrustContractChangeUnder188_2ChapeauLatterSentenceOrMergerUnder193_2}",
    s!"gaveWrittenNoticeOfOppositionToRelevantManagerBeforeBeneficiaryMeeting={x.gaveWrittenNoticeOfOppositionToRelevantManagerBeforeBeneficiaryMeeting}",
    s!"claimsPurchaseOfBeneficiaryCertificatesWithinTwentyDaysOfBeneficiaryMeetingResolution={x.claimsPurchaseOfBeneficiaryCertificatesWithinTwentyDaysOfBeneficiaryMeetingResolution}"]

def fromBitsSpecialMergerOppositionFacts (row : List Bool) : SpecialMergerOppositionFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allSpecialMergerOppositionFacts : List SpecialMergerOppositionFacts :=
  (allBits 3).map fromBitsSpecialMergerOppositionFacts

def renderSpecialMergerOppositionFacts (x : SpecialMergerOppositionFacts) : String :=
  String.intercalate ", " [s!"opposesMergerUnder193_2Proviso={x.opposesMergerUnder193_2Proviso}",
    s!"gaveWrittenMergerOppositionNoticeToThatManager={x.gaveWrittenMergerOppositionNoticeToThatManager}",
    s!"noticeWithinTwentyDaysOfManagerNoticeUnder225_2_2={x.noticeWithinTwentyDaysOfManagerNoticeUnder225_2_2}"]

def fromBitsPurchaseClaimFacts (row : List Bool) : PurchaseClaimFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allPurchaseClaimFacts : List PurchaseClaimFacts :=
  (allBits 3).map fromBitsPurchaseClaimFacts

def renderPurchaseClaimFacts (x : PurchaseClaimFacts) : String :=
  String.intercalate ", " [s!"investmentTrustBeneficiary={x.investmentTrustBeneficiary}",
    s!"writtenClaimToManagerSpecifyingNumberOfBeneficiarySecurities={x.writtenClaimToManagerSpecifyingNumberOfBeneficiarySecurities}",
    s!"claimsPurchaseOfOwnBeneficiarySecurities={x.claimsPurchaseOfOwnBeneficiarySecurities}"]

def fromBitsPurchaseFeeFacts (row : List Bool) : PurchaseFeeFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allPurchaseFeeFacts : List PurchaseFeeFacts :=
  (allBits 3).map fromBitsPurchaseFeeFacts

def renderPurchaseFeeFacts (x : PurchaseFeeFacts) : String :=
  String.intercalate ", " [s!"managerEstablishedInvestmentTrust={x.managerEstablishedInvestmentTrust}",
    s!"claimUnderParagraph1={x.claimUnderParagraph1}",
    s!"chargedRelevantBeneficiaryFeeOrOtherCostForBeneficiarySecuritiesPurchase={x.chargedRelevantBeneficiaryFeeOrOtherCostForBeneficiarySecuritiesPurchase}"]

def fromBitsPurchaseMethodFacts (row : List Bool) : PurchaseMethodFacts :=
  ⟨row[0]!, row[1]!⟩

def allPurchaseMethodFacts : List PurchaseMethodFacts :=
  (allBits 2).map fromBitsPurchaseMethodFacts

def renderPurchaseMethodFacts (x : PurchaseMethodFacts) : String :=
  String.intercalate ", " [s!"deemedRedemptionClaimOnPurchaseClaimPeriodEndDate={x.deemedRedemptionClaimOnPurchaseClaimPeriodEndDate}",
    s!"purchaseAccordingToTrustContract={x.purchaseAccordingToTrustContract}"]

def fromBitsPurchaseDutyFacts (row : List Bool) : PurchaseDutyFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!⟩

def allPurchaseDutyFacts : List PurchaseDutyFacts :=
  (allBits 6).map fromBitsPurchaseDutyFacts

def renderPurchaseDutyFacts (x : PurchaseDutyFacts) : String :=
  String.intercalate ", " [s!"managerEstablishedInvestmentTrust={x.managerEstablishedInvestmentTrust}",
    s!"claimUnderParagraph1={x.claimUnderParagraph1}",
    s!"purchasedThoseBeneficiarySecuritiesWithThatInvestmentTrustProperty={x.purchasedThoseBeneficiarySecuritiesWithThatInvestmentTrustProperty}",
    s!"purchaseWithinFifteenDaysOfClaimPeriodExpiry={x.purchaseWithinFifteenDaysOfClaimPeriodExpiry}",
    s!"unableToPurchaseDueToInsufficientPurchaseFunds={x.unableToPurchaseDueToInsufficientPurchaseFunds}",
    s!"obtainedFscApprovalToPostponePurchase={x.obtainedFscApprovalToPostponePurchase}"]

def fromBitsCancellationFacts (row : List Bool) : CancellationFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allCancellationFacts : List CancellationFacts :=
  (allBits 3).map fromBitsCancellationFacts

def renderCancellationFacts (x : CancellationFacts) : String :=
  String.intercalate ", " [s!"managerEstablishedInvestmentTrust={x.managerEstablishedInvestmentTrust}",
    s!"purchasedBeneficiarySecuritiesUnderParagraph3MainText={x.purchasedBeneficiarySecuritiesUnderParagraph3MainText}",
    s!"cancelledThoseSecuritiesWithoutDelay={x.cancelledThoseSecuritiesWithoutDelay}"]

def cmp_resolutionClaimWithinTwentyDays : Report :=
  compareRows (α := Nat) "resolutionClaimWithinTwentyDays"
    (([0, 1, 2, 3, 19, 20, 21, 187, 188, 189, 192, 193, 194] : List Nat).map (fun daysSinceBeneficiaryMeetingResolution => daysSinceBeneficiaryMeetingResolution))
    (fun daysSinceBeneficiaryMeetingResolution => (KR.Act_010513.Art_191.resolutionClaimWithinTwentyDays daysSinceBeneficiaryMeetingResolution, KR.Act_010513.Art_191.Alt.resolutionClaimWithinTwentyDays daysSinceBeneficiaryMeetingResolution))
    (fun daysSinceBeneficiaryMeetingResolution => String.intercalate ", " [s!"daysSinceBeneficiaryMeetingResolution={daysSinceBeneficiaryMeetingResolution}"]) false

#eval emitReport cmp_resolutionClaimWithinTwentyDays

def cmp_specialMergerOppositionWithinTwentyDays : Report :=
  compareRows (α := Nat) "specialMergerOppositionWithinTwentyDays"
    (([0, 1, 2, 3, 19, 20, 21, 190, 191, 192, 224, 225, 226] : List Nat).map (fun daysSinceManagerNoticeUnder225_2_2 => daysSinceManagerNoticeUnder225_2_2))
    (fun daysSinceManagerNoticeUnder225_2_2 => (KR.Act_010513.Art_191.specialMergerOppositionWithinTwentyDays daysSinceManagerNoticeUnder225_2_2, KR.Act_010513.Art_191.Alt.specialMergerOppositionWithinTwentyDays daysSinceManagerNoticeUnder225_2_2))
    (fun daysSinceManagerNoticeUnder225_2_2 => String.intercalate ", " [s!"daysSinceManagerNoticeUnder225_2_2={daysSinceManagerNoticeUnder225_2_2}"]) false

#eval emitReport cmp_specialMergerOppositionWithinTwentyDays

def cmp_resolutionOppositionGround : Report :=
  compareRows (α := ResolutionClaimFacts) "resolutionOppositionGround"
    (allResolutionClaimFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_191.resolutionOppositionGround f, KR.Act_010513.Art_191.Alt.resolutionOppositionGround f))
    (fun f => String.intercalate ", " [("f={" ++ renderResolutionClaimFacts f ++ "}")]) true

#eval emitReport cmp_resolutionOppositionGround

def cmp_decreeOppositionMethod : Report :=
  compareRows (α := SpecialMergerOppositionFacts) "decreeOppositionMethod"
    (allSpecialMergerOppositionFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_191.decreeOppositionMethod f, KR.Act_010513.Art_191.Alt.decreeOppositionMethod f))
    (fun f => String.intercalate ", " [("f={" ++ renderSpecialMergerOppositionFacts f ++ "}")]) true

#eval emitReport cmp_decreeOppositionMethod

def cmp_specialMergerOppositionGround : Report :=
  compareRows (α := SpecialMergerOppositionFacts) "specialMergerOppositionGround"
    (allSpecialMergerOppositionFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_191.specialMergerOppositionGround f, KR.Act_010513.Art_191.Alt.specialMergerOppositionGround f))
    (fun f => String.intercalate ", " [("f={" ++ renderSpecialMergerOppositionFacts f ++ "}")]) true

#eval emitReport cmp_specialMergerOppositionGround

def cmp_purchaseClaimRequirements : Report :=
  compareRows (α := PurchaseClaimFacts × ResolutionClaimFacts × SpecialMergerOppositionFacts) "purchaseClaimRequirements"
    (allPurchaseClaimFacts.flatMap (fun f => allResolutionClaimFacts.flatMap (fun r => allSpecialMergerOppositionFacts.map (fun s => (f, r, s)))))
    (fun (f, r, s) => (KR.Act_010513.Art_191.purchaseClaimRequirements f r s, KR.Act_010513.Art_191.Alt.purchaseClaimRequirements f r s))
    (fun (f, r, s) => String.intercalate ", " [("f={" ++ renderPurchaseClaimFacts f ++ "}"), ("r={" ++ renderResolutionClaimFacts r ++ "}"), ("s={" ++ renderSpecialMergerOppositionFacts s ++ "}")]) true

#eval emitReport cmp_purchaseClaimRequirements

def cmp_purchaseFeeDutySatisfied : Report :=
  compareRows (α := PurchaseFeeFacts) "purchaseFeeDutySatisfied"
    (allPurchaseFeeFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_191.purchaseFeeDutySatisfied f, KR.Act_010513.Art_191.Alt.purchaseFeeDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderPurchaseFeeFacts f ++ "}")]) true

#eval emitReport cmp_purchaseFeeDutySatisfied

def cmp_purchaseWithinFifteenDays : Report :=
  compareRows (α := Nat) "purchaseWithinFifteenDays"
    (([0, 1, 2, 3, 14, 15, 16, 28, 29, 30, 2007, 2008, 2009] : List Nat).map (fun daysSincePurchaseClaimPeriodExpired => daysSincePurchaseClaimPeriodExpired))
    (fun daysSincePurchaseClaimPeriodExpired => (KR.Act_010513.Art_191.purchaseWithinFifteenDays daysSincePurchaseClaimPeriodExpired, KR.Act_010513.Art_191.Alt.purchaseWithinFifteenDays daysSincePurchaseClaimPeriodExpired))
    (fun daysSincePurchaseClaimPeriodExpired => String.intercalate ", " [s!"daysSincePurchaseClaimPeriodExpired={daysSincePurchaseClaimPeriodExpired}"]) false

#eval emitReport cmp_purchaseWithinFifteenDays

def cmp_decreePurchaseMethod : Report :=
  compareRows (α := PurchaseMethodFacts) "decreePurchaseMethod"
    (allPurchaseMethodFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_191.decreePurchaseMethod f, KR.Act_010513.Art_191.Alt.decreePurchaseMethod f))
    (fun f => String.intercalate ", " [("f={" ++ renderPurchaseMethodFacts f ++ "}")]) true

#eval emitReport cmp_decreePurchaseMethod

def cmp_purchasePostponementPermitted : Report :=
  compareRows (α := PurchaseDutyFacts) "purchasePostponementPermitted"
    (allPurchaseDutyFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_191.purchasePostponementPermitted f, KR.Act_010513.Art_191.Alt.purchasePostponementPermitted f))
    (fun f => String.intercalate ", " [("f={" ++ renderPurchaseDutyFacts f ++ "}")]) true

#eval emitReport cmp_purchasePostponementPermitted

def cmp_purchaseDutySatisfied : Report :=
  compareRows (α := PurchaseDutyFacts × PurchaseMethodFacts) "purchaseDutySatisfied"
    (allPurchaseDutyFacts.flatMap (fun f => allPurchaseMethodFacts.map (fun m => (f, m))))
    (fun (f, m) => (KR.Act_010513.Art_191.purchaseDutySatisfied f m, KR.Act_010513.Art_191.Alt.purchaseDutySatisfied f m))
    (fun (f, m) => String.intercalate ", " [("f={" ++ renderPurchaseDutyFacts f ++ "}"), ("m={" ++ renderPurchaseMethodFacts m ++ "}")]) true

#eval emitReport cmp_purchaseDutySatisfied

def cmp_cancellationDutySatisfied : Report :=
  compareRows (α := CancellationFacts) "cancellationDutySatisfied"
    (allCancellationFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_191.cancellationDutySatisfied f, KR.Act_010513.Art_191.Alt.cancellationDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderCancellationFacts f ++ "}")]) true

#eval emitReport cmp_cancellationDutySatisfied

#eval emitTotal [cmp_resolutionClaimWithinTwentyDays,
  cmp_specialMergerOppositionWithinTwentyDays,
  cmp_resolutionOppositionGround,
  cmp_decreeOppositionMethod,
  cmp_specialMergerOppositionGround,
  cmp_purchaseClaimRequirements,
  cmp_purchaseFeeDutySatisfied,
  cmp_purchaseWithinFifteenDays,
  cmp_decreePurchaseMethod,
  cmp_purchasePostponementPermitted,
  cmp_purchaseDutySatisfied,
  cmp_cancellationDutySatisfied]

end KR.Act_010513.Art_191.Cmp
