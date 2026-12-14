import LawSlice.KR.Act_010513.Art_192
import LawSlice.KR.Act_010513.Alt.Art_192

namespace KR.Act_010513.Art_192.Cmp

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

def fromBitsSmallTrustFacts (row : List Bool) : SmallTrustFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allSmallTrustFacts : List SmallTrustFacts :=
  (allBits 4).map fromBitsSmallTrustFacts

def renderSmallTrustFacts (x : SmallTrustFacts) : String :=
  String.intercalate ", " [s!"nonPrivateInvestmentTrust={x.nonPrivateInvestmentTrust}",
    s!"canAdditionallyRaiseInvestmentWhileExisting={x.canAdditionallyRaiseInvestmentWhileExisting}",
    s!"principalBelowFiftyEokOnFirstAnniversaryOrSecondAnniversaryForDecree81Para3Item1Scheme={x.principalBelowFiftyEokOnFirstAnniversaryOrSecondAnniversaryForDecree81Para3Item1Scheme}",
    s!"principalContinuouslyBelowFiftyEokForOneMonthAfterFirstAnniversaryOrSecondAnniversaryForDecree81Para3Item1Scheme={x.principalContinuouslyBelowFiftyEokForOneMonthAfterFirstAnniversaryOrSecondAnniversaryForDecree81Para3Item1Scheme}"]

def fromBitsApprovalExemptionFacts (row : List Bool) : ApprovalExemptionFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allApprovalExemptionFacts : List ApprovalExemptionFacts :=
  (allBits 3).map fromBitsApprovalExemptionFacts

def renderApprovalExemptionFacts (x : ApprovalExemptionFacts) : String :=
  String.intercalate ", " [s!"allBeneficiariesConsented={x.allBeneficiariesConsented}",
    s!"receivedRedemptionClaimsForAllBeneficiarySecuritiesOfThatTrustAndIntendsToTerminateTrustContract={x.receivedRedemptionClaimsForAllBeneficiarySecuritiesOfThatTrustAndIntendsToTerminateTrustContract}",
    s!"satisfiesFscNotifiedCriteria={x.satisfiesFscNotifiedCriteria}"]

def fromBitsVoluntaryTerminationFacts (row : List Bool) : VoluntaryTerminationFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!⟩

def allVoluntaryTerminationFacts : List VoluntaryTerminationFacts :=
  (allBits 5).map fromBitsVoluntaryTerminationFacts

def renderVoluntaryTerminationFacts (x : VoluntaryTerminationFacts) : String :=
  String.intercalate ", " [s!"managerEstablishedInvestmentTrust={x.managerEstablishedInvestmentTrust}",
    s!"obtainedFscApprovalToTerminateInvestmentTrust={x.obtainedFscApprovalToTerminateInvestmentTrust}",
    s!"noRiskOfHarmingBeneficiariesInterests={x.noRiskOfHarmingBeneficiariesInterests}",
    s!"terminatedInvestmentTrustWithoutFscApproval={x.terminatedInvestmentTrustWithoutFscApproval}",
    s!"reportedThatTerminationToFscWithoutDelay={x.reportedThatTerminationToFscWithoutDelay}"]

def fromBitsSpecialBeneficiaryFacts (row : List Bool) : SpecialBeneficiaryFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!⟩

def allSpecialBeneficiaryFacts : List SpecialBeneficiaryFacts :=
  (allBits 6).map fromBitsSpecialBeneficiaryFacts

def renderSpecialBeneficiaryFacts (x : SpecialBeneficiaryFacts) : String :=
  String.intercalate ", " [s!"beneficiaryIsSchoolCorporationUnderPrivateSchoolAct2_2={x.beneficiaryIsSchoolCorporationUnderPrivateSchoolAct2_2}",
    s!"beneficiaryIsPublicInterestCorporationUnderPublicInterestCorporationAct2={x.beneficiaryIsPublicInterestCorporationUnderPublicInterestCorporationAct2}",
    s!"beneficiaryIsInHouseLaborWelfareFundCorporationUnderLaborWelfareAct52_2={x.beneficiaryIsInHouseLaborWelfareFundCorporationUnderLaborWelfareAct52_2}",
    s!"beneficiaryIsPersonUnderDecree10_3_13={x.beneficiaryIsPersonUnderDecree10_3_13}",
    s!"beneficiaryIsPersonNotifiedByFsc={x.beneficiaryIsPersonNotifiedByFsc}",
    s!"beneficiaryInvestsInTrustEstablishedUnderFscNotifiedStandardsOnInvestmentStructureManagementEtc={x.beneficiaryInvestsInTrustEstablishedUnderFscNotifiedStandardsOnInvestmentStructureManagementEtc}"]

def fromBitsMandatoryExemptionFacts (row : List Bool) : MandatoryExemptionFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!⟩

def allMandatoryExemptionFacts : List MandatoryExemptionFacts :=
  (allBits 5).map fromBitsMandatoryExemptionFacts

def renderMandatoryExemptionFacts (x : MandatoryExemptionFacts) : String :=
  String.intercalate ", " [s!"beneficiaryIsPersonUnderAnyItemOfAct6_6={x.beneficiaryIsPersonUnderAnyItemOfAct6_6}",
    s!"beneficiaryIsInvestmentTrustUnderItem1_2={x.beneficiaryIsInvestmentTrustUnderItem1_2}",
    s!"beneficiaryIsInvestmentCompanyEstablishedUnder231_2Item1_2={x.beneficiaryIsInvestmentCompanyEstablishedUnder231_2Item1_2}",
    s!"oneMonthNotElapsedSinceInitialInvestmentTrustEstablishment={x.oneMonthNotElapsedSinceInitialInvestmentTrustEstablishment}",
    s!"oneMonthNotElapsedSinceInvestmentTrustBeneficiaryCountBecameOne={x.oneMonthNotElapsedSinceInvestmentTrustBeneficiaryCountBecameOne}"]

def fromBitsMandatoryTerminationFacts (row : List Bool) : MandatoryTerminationFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!, row[7]!, row[8]!, row[9]!, row[10]!⟩

def allMandatoryTerminationFacts : List MandatoryTerminationFacts :=
  (allBits 11).map fromBitsMandatoryTerminationFacts

def renderMandatoryTerminationFacts (x : MandatoryTerminationFacts) : String :=
  String.intercalate ", " [s!"managerEstablishedInvestmentTrust={x.managerEstablishedInvestmentTrust}",
    s!"trustContractPeriodSpecifiedInTrustContractEnded={x.trustContractPeriodSpecifiedInTrustContractEnded}",
    s!"beneficiaryMeetingResolvedInvestmentTrustTermination={x.beneficiaryMeetingResolvedInvestmentTrustTermination}",
    s!"investmentTrustAbsorbedByMerger={x.investmentTrustAbsorbedByMerger}",
    s!"investmentTrustRegistrationRevoked={x.investmentTrustRegistrationRevoked}",
    s!"beneficiaryCountBecameOne={x.beneficiaryCountBecameOne}",
    s!"recognizedUnderAct6_6={x.recognizedUnderAct6_6}",
    s!"noRiskOfHarmingSoundTradingOrder={x.noRiskOfHarmingSoundTradingOrder}",
    s!"receivedTerminationOrderUnder249_9_1ForGeneralPrivateFundThatIsInvestmentTrust={x.receivedTerminationOrderUnder249_9_1ForGeneralPrivateFundThatIsInvestmentTrust}",
    s!"terminatedInvestmentTrustWithoutDelay={x.terminatedInvestmentTrustWithoutDelay}",
    s!"reportedThatTerminationToFscWithoutDelay={x.reportedThatTerminationToFscWithoutDelay}"]

def fromBitsAssetDistributionFacts (row : List Bool) : AssetDistributionFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allAssetDistributionFacts : List AssetDistributionFacts :=
  (allBits 4).map fromBitsAssetDistributionFacts

def renderAssetDistributionFacts (x : AssetDistributionFacts) : String :=
  String.intercalate ", " [s!"managerEstablishedInvestmentTrust={x.managerEstablishedInvestmentTrust}",
    s!"terminatesUnderParagraph1={x.terminatesUnderParagraph1}",
    s!"terminatesUnderParagraph2OtherThanItem3={x.terminatesUnderParagraph2OtherThanItem3}",
    s!"paysInvestmentTrustPropertyAssetsToRelevantBeneficiaryAccordingToTrustContract={x.paysInvestmentTrustPropertyAssetsToRelevantBeneficiaryAccordingToTrustContract}"]

def fromBitsTerminationApplicationFacts (row : List Bool) : TerminationApplicationFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!, row[7]!, row[8]!, row[9]!⟩

def allTerminationApplicationFacts : List TerminationApplicationFacts :=
  (allBits 10).map fromBitsTerminationApplicationFacts

def renderTerminationApplicationFacts (x : TerminationApplicationFacts) : String :=
  String.intercalate ", " [s!"applicantSeekingInvestmentTrustTerminationApprovalUnder192_1={x.applicantSeekingInvestmentTrustTerminationApprovalUnder192_1}",
    s!"submittedTerminationApprovalApplicationToFsc={x.submittedTerminationApprovalApplicationToFsc}",
    s!"statesTargetInvestmentTrustDetails={x.statesTargetInvestmentTrustDetails}",
    s!"statesInvestmentTrustTerminationReason={x.statesInvestmentTrustTerminationReason}",
    s!"statesTargetTrustManagerAndTrusteeAndInvestmentTraderAndBrokerDetails={x.statesTargetTrustManagerAndTrusteeAndInvestmentTraderAndBrokerDetails}",
    s!"statesBeneficiaryDetails={x.statesBeneficiaryDetails}",
    s!"statesOtherFscNotifiedMatters={x.statesOtherFscNotifiedMatters}",
    s!"attachedDocumentsProvingManagersTerminationDecision={x.attachedDocumentsProvingManagersTerminationDecision}",
    s!"attachedFundPropertyStatementAsOfDayBeforeApprovalApplication={x.attachedFundPropertyStatementAsOfDayBeforeApprovalApplication}",
    s!"attachedOtherFscNotifiedDocuments={x.attachedOtherFscNotifiedDocuments}"]

def fromBitsReceivableTransferFacts (row : List Bool) : ReceivableTransferFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allReceivableTransferFacts : List ReceivableTransferFacts :=
  (allBits 4).map fromBitsReceivableTransferFacts

def renderReceivableTransferFacts (x : ReceivableTransferFacts) : String :=
  String.intercalate ", " [s!"managerTerminatesTrustUnder192_1Or2={x.managerTerminatesTrustUnder192_1Or2}",
    s!"hasReceivableClaim={x.hasReceivableClaim}",
    s!"acquiredThatReceivableClaimOnTrustTerminationDayAtFscNotifiedFairValue={x.acquiredThatReceivableClaimOnTrustTerminationDayAtFscNotifiedFairValue}",
    s!"tradesThatReceivableClaimUnder87_1_3={x.tradesThatReceivableClaimUnder87_1_3}"]

def fromBitsPayableTransferFacts (row : List Bool) : PayableTransferFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!⟩

def allPayableTransferFacts : List PayableTransferFacts :=
  (allBits 5).map fromBitsPayableTransferFacts

def renderPayableTransferFacts (x : PayableTransferFacts) : String :=
  String.intercalate ", " [s!"managerTerminatesTrustUnder192_1Or2={x.managerTerminatesTrustUnder192_1Or2}",
    s!"hasPayableDebt={x.hasPayableDebt}",
    s!"assumedThatPayableDebtOnTrustTerminationDayAtFscNotifiedFairValue={x.assumedThatPayableDebtOnTrustTerminationDayAtFscNotifiedFairValue}",
    s!"thatPayableDebtIsFinalized={x.thatPayableDebtIsFinalized}",
    s!"tradesThatPayableDebtUnder87_1_3={x.tradesThatPayableDebtUnder87_1_3}"]

def fromBitsPartialTerminationFacts (row : List Bool) : PartialTerminationFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allPartialTerminationFacts : List PartialTerminationFacts :=
  (allBits 4).map fromBitsPartialTerminationFacts

def renderPartialTerminationFacts (x : PartialTerminationFacts) : String :=
  String.intercalate ", " [s!"managerEstablishedInvestmentTrust={x.managerEstablishedInvestmentTrust}",
    s!"issuedBeneficiarySecuritiesRemainUnsold={x.issuedBeneficiarySecuritiesRemainUnsold}",
    s!"beneficiaryRequestedRedemptionOfBeneficiarySecurities={x.beneficiaryRequestedRedemptionOfBeneficiarySecurities}",
    s!"beneficiaryClaimedPurchaseOfBeneficiarySecuritiesUnder191_1={x.beneficiaryClaimedPurchaseOfBeneficiarySecuritiesUnder191_1}"]

def cmp_principalBelowFiftyEok : Report :=
  compareRows (α := Nat) "principalBelowFiftyEok"
    (([0, 1, 2, 3, 4, 5, 49, 50, 51, 80, 81, 82, 4999999999, 5000000000, 5000000001] : List Nat).map (fun principalWon => principalWon))
    (fun principalWon => (KR.Act_010513.Art_192.principalBelowFiftyEok principalWon, KR.Act_010513.Art_192.Alt.principalBelowFiftyEok principalWon))
    (fun principalWon => String.intercalate ", " [s!"principalWon={principalWon}"]) false

#eval emitReport cmp_principalBelowFiftyEok

def cmp_initialMonthNotElapsed : Report :=
  compareRows (α := Nat) "initialMonthNotElapsed"
    (([0, 1, 2, 3, 4] : List Nat).map (fun completedCalendarMonthsSinceInitialTrustEstablishment => completedCalendarMonthsSinceInitialTrustEstablishment))
    (fun completedCalendarMonthsSinceInitialTrustEstablishment => (KR.Act_010513.Art_192.initialMonthNotElapsed completedCalendarMonthsSinceInitialTrustEstablishment, KR.Act_010513.Art_192.Alt.initialMonthNotElapsed completedCalendarMonthsSinceInitialTrustEstablishment))
    (fun completedCalendarMonthsSinceInitialTrustEstablishment => String.intercalate ", " [s!"completedCalendarMonthsSinceInitialTrustEstablishment={completedCalendarMonthsSinceInitialTrustEstablishment}"]) false

#eval emitReport cmp_initialMonthNotElapsed

def cmp_singleBeneficiaryMonthNotElapsed : Report :=
  compareRows (α := Nat) "singleBeneficiaryMonthNotElapsed"
    (([0, 1, 2, 3, 4, 5] : List Nat).map (fun completedCalendarMonthsSinceBeneficiaryCountBecameOne => completedCalendarMonthsSinceBeneficiaryCountBecameOne))
    (fun completedCalendarMonthsSinceBeneficiaryCountBecameOne => (KR.Act_010513.Art_192.singleBeneficiaryMonthNotElapsed completedCalendarMonthsSinceBeneficiaryCountBecameOne, KR.Act_010513.Art_192.Alt.singleBeneficiaryMonthNotElapsed completedCalendarMonthsSinceBeneficiaryCountBecameOne))
    (fun completedCalendarMonthsSinceBeneficiaryCountBecameOne => String.intercalate ", " [s!"completedCalendarMonthsSinceBeneficiaryCountBecameOne={completedCalendarMonthsSinceBeneficiaryCountBecameOne}"]) false

#eval emitReport cmp_singleBeneficiaryMonthNotElapsed

def cmp_singleBeneficiaryCount : Report :=
  compareRows (α := Nat) "singleBeneficiaryCount"
    (([0, 1, 2, 4, 5, 6, 7] : List Nat).map (fun beneficiaryCount => beneficiaryCount))
    (fun beneficiaryCount => (KR.Act_010513.Art_192.singleBeneficiaryCount beneficiaryCount, KR.Act_010513.Art_192.Alt.singleBeneficiaryCount beneficiaryCount))
    (fun beneficiaryCount => String.intercalate ", " [s!"beneficiaryCount={beneficiaryCount}"]) false

#eval emitReport cmp_singleBeneficiaryCount

def cmp_smallTrustAtAnniversary : Report :=
  compareRows (α := SmallTrustFacts) "smallTrustAtAnniversary"
    (allSmallTrustFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_192.smallTrustAtAnniversary f, KR.Act_010513.Art_192.Alt.smallTrustAtAnniversary f))
    (fun f => String.intercalate ", " [("f={" ++ renderSmallTrustFacts f ++ "}")]) true

#eval emitReport cmp_smallTrustAtAnniversary

def cmp_smallTrustForContinuousMonth : Report :=
  compareRows (α := SmallTrustFacts) "smallTrustForContinuousMonth"
    (allSmallTrustFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_192.smallTrustForContinuousMonth f, KR.Act_010513.Art_192.Alt.smallTrustForContinuousMonth f))
    (fun f => String.intercalate ", " [("f={" ++ renderSmallTrustFacts f ++ "}")]) true

#eval emitReport cmp_smallTrustForContinuousMonth

def cmp_decreeApprovalExemption : Report :=
  compareRows (α := ApprovalExemptionFacts × SmallTrustFacts) "decreeApprovalExemption"
    (allApprovalExemptionFacts.flatMap (fun f => allSmallTrustFacts.map (fun s => (f, s))))
    (fun (f, s) => (KR.Act_010513.Art_192.decreeApprovalExemption f s, KR.Act_010513.Art_192.Alt.decreeApprovalExemption f s))
    (fun (f, s) => String.intercalate ", " [("f={" ++ renderApprovalExemptionFacts f ++ "}"), ("s={" ++ renderSmallTrustFacts s ++ "}")]) true

#eval emitReport cmp_decreeApprovalExemption

def cmp_voluntaryTerminationWithoutApprovalPermitted : Report :=
  compareRows (α := VoluntaryTerminationFacts × ApprovalExemptionFacts × SmallTrustFacts) "voluntaryTerminationWithoutApprovalPermitted"
    (allVoluntaryTerminationFacts.flatMap (fun f => allApprovalExemptionFacts.flatMap (fun e => allSmallTrustFacts.map (fun s => (f, e, s)))))
    (fun (f, e, s) => (KR.Act_010513.Art_192.voluntaryTerminationWithoutApprovalPermitted f e s, KR.Act_010513.Art_192.Alt.voluntaryTerminationWithoutApprovalPermitted f e s))
    (fun (f, e, s) => String.intercalate ", " [("f={" ++ renderVoluntaryTerminationFacts f ++ "}"), ("e={" ++ renderApprovalExemptionFacts e ++ "}"), ("s={" ++ renderSmallTrustFacts s ++ "}")]) true

#eval emitReport cmp_voluntaryTerminationWithoutApprovalPermitted

def cmp_voluntaryTerminationPermitted : Report :=
  compareRows (α := VoluntaryTerminationFacts × ApprovalExemptionFacts × SmallTrustFacts) "voluntaryTerminationPermitted"
    (allVoluntaryTerminationFacts.flatMap (fun f => allApprovalExemptionFacts.flatMap (fun e => allSmallTrustFacts.map (fun s => (f, e, s)))))
    (fun (f, e, s) => (KR.Act_010513.Art_192.voluntaryTerminationPermitted f e s, KR.Act_010513.Art_192.Alt.voluntaryTerminationPermitted f e s))
    (fun (f, e, s) => String.intercalate ", " [("f={" ++ renderVoluntaryTerminationFacts f ++ "}"), ("e={" ++ renderApprovalExemptionFacts e ++ "}"), ("s={" ++ renderSmallTrustFacts s ++ "}")]) true

#eval emitReport cmp_voluntaryTerminationPermitted

def cmp_approvalExemptTerminationReportSatisfied : Report :=
  compareRows (α := VoluntaryTerminationFacts × ApprovalExemptionFacts × SmallTrustFacts) "approvalExemptTerminationReportSatisfied"
    (allVoluntaryTerminationFacts.flatMap (fun f => allApprovalExemptionFacts.flatMap (fun e => allSmallTrustFacts.map (fun s => (f, e, s)))))
    (fun (f, e, s) => (KR.Act_010513.Art_192.approvalExemptTerminationReportSatisfied f e s, KR.Act_010513.Art_192.Alt.approvalExemptTerminationReportSatisfied f e s))
    (fun (f, e, s) => String.intercalate ", " [("f={" ++ renderVoluntaryTerminationFacts f ++ "}"), ("e={" ++ renderApprovalExemptionFacts e ++ "}"), ("s={" ++ renderSmallTrustFacts s ++ "}")]) true

#eval emitReport cmp_approvalExemptTerminationReportSatisfied

def cmp_specialBeneficiaryInvestsInQualifiedTrust : Report :=
  compareRows (α := SpecialBeneficiaryFacts) "specialBeneficiaryInvestsInQualifiedTrust"
    (allSpecialBeneficiaryFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_192.specialBeneficiaryInvestsInQualifiedTrust f, KR.Act_010513.Art_192.Alt.specialBeneficiaryInvestsInQualifiedTrust f))
    (fun f => String.intercalate ", " [("f={" ++ renderSpecialBeneficiaryFacts f ++ "}")]) true

#eval emitReport cmp_specialBeneficiaryInvestsInQualifiedTrust

def cmp_decreeMandatoryTerminationExemption : Report :=
  compareRows (α := MandatoryExemptionFacts × SpecialBeneficiaryFacts) "decreeMandatoryTerminationExemption"
    (allMandatoryExemptionFacts.flatMap (fun f => allSpecialBeneficiaryFacts.map (fun s => (f, s))))
    (fun (f, s) => (KR.Act_010513.Art_192.decreeMandatoryTerminationExemption f s, KR.Act_010513.Art_192.Alt.decreeMandatoryTerminationExemption f s))
    (fun (f, s) => String.intercalate ", " [("f={" ++ renderMandatoryExemptionFacts f ++ "}"), ("s={" ++ renderSpecialBeneficiaryFacts s ++ "}")]) true

#eval emitReport cmp_decreeMandatoryTerminationExemption

def cmp_singleBeneficiaryTerminationGround : Report :=
  compareRows (α := MandatoryTerminationFacts × MandatoryExemptionFacts × SpecialBeneficiaryFacts) "singleBeneficiaryTerminationGround"
    ((sampleBits 22).map (fun row => (fromBitsMandatoryTerminationFacts (row.drop 0), fromBitsMandatoryExemptionFacts (row.drop 11), fromBitsSpecialBeneficiaryFacts (row.drop 16))))
    (fun (f, e, s) => (KR.Act_010513.Art_192.singleBeneficiaryTerminationGround f e s, KR.Act_010513.Art_192.Alt.singleBeneficiaryTerminationGround f e s))
    (fun (f, e, s) => String.intercalate ", " [("f={" ++ renderMandatoryTerminationFacts f ++ "}"), ("e={" ++ renderMandatoryExemptionFacts e ++ "}"), ("s={" ++ renderSpecialBeneficiaryFacts s ++ "}")]) false

#eval emitReport cmp_singleBeneficiaryTerminationGround

def cmp_mandatoryTerminationGround : Report :=
  compareRows (α := MandatoryTerminationFacts × MandatoryExemptionFacts × SpecialBeneficiaryFacts) "mandatoryTerminationGround"
    ((sampleBits 22).map (fun row => (fromBitsMandatoryTerminationFacts (row.drop 0), fromBitsMandatoryExemptionFacts (row.drop 11), fromBitsSpecialBeneficiaryFacts (row.drop 16))))
    (fun (f, e, s) => (KR.Act_010513.Art_192.mandatoryTerminationGround f e s, KR.Act_010513.Art_192.Alt.mandatoryTerminationGround f e s))
    (fun (f, e, s) => String.intercalate ", " [("f={" ++ renderMandatoryTerminationFacts f ++ "}"), ("e={" ++ renderMandatoryExemptionFacts e ++ "}"), ("s={" ++ renderSpecialBeneficiaryFacts s ++ "}")]) false

#eval emitReport cmp_mandatoryTerminationGround

def cmp_mandatoryTerminationDutySatisfied : Report :=
  compareRows (α := MandatoryTerminationFacts × MandatoryExemptionFacts × SpecialBeneficiaryFacts) "mandatoryTerminationDutySatisfied"
    ((sampleBits 22).map (fun row => (fromBitsMandatoryTerminationFacts (row.drop 0), fromBitsMandatoryExemptionFacts (row.drop 11), fromBitsSpecialBeneficiaryFacts (row.drop 16))))
    (fun (f, e, s) => (KR.Act_010513.Art_192.mandatoryTerminationDutySatisfied f e s, KR.Act_010513.Art_192.Alt.mandatoryTerminationDutySatisfied f e s))
    (fun (f, e, s) => String.intercalate ", " [("f={" ++ renderMandatoryTerminationFacts f ++ "}"), ("e={" ++ renderMandatoryExemptionFacts e ++ "}"), ("s={" ++ renderSpecialBeneficiaryFacts s ++ "}")]) false

#eval emitReport cmp_mandatoryTerminationDutySatisfied

def cmp_assetDistributionPermitted : Report :=
  compareRows (α := AssetDistributionFacts) "assetDistributionPermitted"
    (allAssetDistributionFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_192.assetDistributionPermitted f, KR.Act_010513.Art_192.Alt.assetDistributionPermitted f))
    (fun f => String.intercalate ", " [("f={" ++ renderAssetDistributionFacts f ++ "}")]) true

#eval emitReport cmp_assetDistributionPermitted

def cmp_decreeApplicationContentsSatisfied : Report :=
  compareRows (α := TerminationApplicationFacts) "decreeApplicationContentsSatisfied"
    (allTerminationApplicationFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_192.decreeApplicationContentsSatisfied f, KR.Act_010513.Art_192.Alt.decreeApplicationContentsSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderTerminationApplicationFacts f ++ "}")]) true

#eval emitReport cmp_decreeApplicationContentsSatisfied

def cmp_decreeApplicationAttachmentsSatisfied : Report :=
  compareRows (α := TerminationApplicationFacts) "decreeApplicationAttachmentsSatisfied"
    (allTerminationApplicationFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_192.decreeApplicationAttachmentsSatisfied f, KR.Act_010513.Art_192.Alt.decreeApplicationAttachmentsSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderTerminationApplicationFacts f ++ "}")]) true

#eval emitReport cmp_decreeApplicationAttachmentsSatisfied

def cmp_terminationApplicationDutySatisfied : Report :=
  compareRows (α := TerminationApplicationFacts) "terminationApplicationDutySatisfied"
    (allTerminationApplicationFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_192.terminationApplicationDutySatisfied f, KR.Act_010513.Art_192.Alt.terminationApplicationDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderTerminationApplicationFacts f ++ "}")]) true

#eval emitReport cmp_terminationApplicationDutySatisfied

def cmp_decreeReceivableTransferDutySatisfied : Report :=
  compareRows (α := ReceivableTransferFacts) "decreeReceivableTransferDutySatisfied"
    (allReceivableTransferFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_192.decreeReceivableTransferDutySatisfied f, KR.Act_010513.Art_192.Alt.decreeReceivableTransferDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderReceivableTransferFacts f ++ "}")]) true

#eval emitReport cmp_decreeReceivableTransferDutySatisfied

def cmp_decreePayableTransferDutySatisfied : Report :=
  compareRows (α := PayableTransferFacts) "decreePayableTransferDutySatisfied"
    (allPayableTransferFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_192.decreePayableTransferDutySatisfied f, KR.Act_010513.Art_192.Alt.decreePayableTransferDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderPayableTransferFacts f ++ "}")]) true

#eval emitReport cmp_decreePayableTransferDutySatisfied

def cmp_terminationDebtTreatmentSatisfied : Report :=
  compareRows (α := ReceivableTransferFacts × PayableTransferFacts) "terminationDebtTreatmentSatisfied"
    (allReceivableTransferFacts.flatMap (fun r => allPayableTransferFacts.map (fun p => (r, p))))
    (fun (r, p) => (KR.Act_010513.Art_192.terminationDebtTreatmentSatisfied r p, KR.Act_010513.Art_192.Alt.terminationDebtTreatmentSatisfied r p))
    (fun (r, p) => String.intercalate ", " [("r={" ++ renderReceivableTransferFacts r ++ "}"), ("p={" ++ renderPayableTransferFacts p ++ "}")]) true

#eval emitReport cmp_terminationDebtTreatmentSatisfied

def cmp_decreePartialTerminationGround : Report :=
  compareRows (α := PartialTerminationFacts) "decreePartialTerminationGround"
    (allPartialTerminationFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_192.decreePartialTerminationGround f, KR.Act_010513.Art_192.Alt.decreePartialTerminationGround f))
    (fun f => String.intercalate ", " [("f={" ++ renderPartialTerminationFacts f ++ "}")]) true

#eval emitReport cmp_decreePartialTerminationGround

def cmp_partialTerminationPermitted : Report :=
  compareRows (α := PartialTerminationFacts) "partialTerminationPermitted"
    (allPartialTerminationFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_192.partialTerminationPermitted f, KR.Act_010513.Art_192.Alt.partialTerminationPermitted f))
    (fun f => String.intercalate ", " [("f={" ++ renderPartialTerminationFacts f ++ "}")]) true

#eval emitReport cmp_partialTerminationPermitted

#eval emitTotal [cmp_principalBelowFiftyEok,
  cmp_initialMonthNotElapsed,
  cmp_singleBeneficiaryMonthNotElapsed,
  cmp_singleBeneficiaryCount,
  cmp_smallTrustAtAnniversary,
  cmp_smallTrustForContinuousMonth,
  cmp_decreeApprovalExemption,
  cmp_voluntaryTerminationWithoutApprovalPermitted,
  cmp_voluntaryTerminationPermitted,
  cmp_approvalExemptTerminationReportSatisfied,
  cmp_specialBeneficiaryInvestsInQualifiedTrust,
  cmp_decreeMandatoryTerminationExemption,
  cmp_singleBeneficiaryTerminationGround,
  cmp_mandatoryTerminationGround,
  cmp_mandatoryTerminationDutySatisfied,
  cmp_assetDistributionPermitted,
  cmp_decreeApplicationContentsSatisfied,
  cmp_decreeApplicationAttachmentsSatisfied,
  cmp_terminationApplicationDutySatisfied,
  cmp_decreeReceivableTransferDutySatisfied,
  cmp_decreePayableTransferDutySatisfied,
  cmp_terminationDebtTreatmentSatisfied,
  cmp_decreePartialTerminationGround,
  cmp_partialTerminationPermitted]

end KR.Act_010513.Art_192.Cmp
