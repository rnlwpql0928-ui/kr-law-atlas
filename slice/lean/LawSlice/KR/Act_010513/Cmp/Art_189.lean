import LawSlice.KR.Act_010513.Art_189
import LawSlice.KR.Act_010513.Alt.Art_189

namespace KR.Act_010513.Art_189.Cmp

open KR.Act_010513.Art_189

set_option maxHeartbeats 0
set_option maxRecDepth 4096

def bools : List Bool := [true, false]

/-- Both uniform bases, plus every single and unordered pair of flipped fields. -/
def flipMasks (n : Nat) : List (Array Bool) :=
  let flips : List (List Nat) := [[]] ++ (List.range n).map (fun i => [i]) ++
    (List.range n).flatMap (fun i => ((List.range n).filter (fun j => i < j)).map (fun j => [i, j]))
  bools.flatMap (fun base => flips.map (fun fs =>
    ((List.range n).map (fun i => if fs.contains i then !base else base)).toArray))

structure Comparison where
  name : String
  inputs : Nat
  diff : Nat
  exhaustive : Bool
  witnesses : List String

def runComparison {α : Type} (name : String) (inputs : List α) (a b : α → Bool)
    (render : α → String) (exhaustive : Bool) : Comparison := Id.run do
  let mut diff := 0
  let mut witnesses : List String := []
  for input in inputs do
    let av := a input
    let bv := b input
    if av != bv then
      diff := diff + 1
      if witnesses.length < 5 then
        witnesses := witnesses ++ [s!"DIFF {name} A={av} B={bv} input={render input}"]
  return ⟨name, inputs.length, diff, exhaustive, witnesses⟩

def printComparison (r : Comparison) : IO Unit := do
  IO.println s!"CMP {r.name} inputs={r.inputs} diff={r.diff} exhaustive={r.exhaustive}"
  for w in r.witnesses do
    IO.println w

def allElectronicIssuanceFacts : List ElectronicIssuanceFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.flatMap (fun x2 =>
        bools.map (fun x3 => ⟨x0, x1, x2, x3⟩))))

def bitsElectronicIssuanceFacts (xs : Array Bool) (offset : Nat) : ElectronicIssuanceFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!, xs[offset + 3]!⟩

def showElectronicIssuanceFacts (argName : String) (x : ElectronicIssuanceFacts) : String :=
  String.intercalate ", " [argName ++ ".managerEstablishedInvestmentTrust=" ++ toString x.managerEstablishedInvestmentTrust,
    argName ++ ".fullTrustPrincipalSpecifiedInTrustContractPaid=" ++ toString x.fullTrustPrincipalSpecifiedInTrustContractPaid,
    argName ++ ".confirmationObtainedFromTrustee=" ++ toString x.confirmationObtainedFromTrustee,
    argName ++ ".investmentTrustBeneficiaryRightsIssuedByElectronicRegistrationUnderElectronicRegistrationAct=" ++ toString x.investmentTrustBeneficiaryRightsIssuedByElectronicRegistrationUnderElectronicRegistrationAct]

def allElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct : List ElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.flatMap (fun x2 =>
        bools.map (fun x3 => ⟨x0, x1, x2, x3⟩))))

def bitsElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct (xs : Array Bool) (offset : Nat) : ElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!, xs[offset + 3]!⟩

def showElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct (argName : String) (x : ElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct) : String :=
  String.intercalate ", " [argName ++ ".managerAndTrusteeTradeNamesRegisteredOrRecorded=" ++ toString x.managerAndTrusteeTradeNamesRegisteredOrRecorded,
    argName ++ ".beneficiaryNameOrDesignationRegisteredOrRecorded=" ++ toString x.beneficiaryNameOrDesignationRegisteredOrRecorded,
    argName ++ ".trustPrincipalValueAndTotalBeneficiaryCertificateUnitsAtTrustContractConclusionRegisteredOrRecorded=" ++ toString x.trustPrincipalValueAndTotalBeneficiaryCertificateUnitsAtTrustContractConclusionRegisteredOrRecorded,
    argName ++ ".beneficiaryCertificateIssuanceDateRegisteredOrRecorded=" ++ toString x.beneficiaryCertificateIssuanceDateRegisteredOrRecorded]

def allDecree218RepresentativeConfirmationFacts : List Decree218RepresentativeConfirmationFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.map (fun x2 => ⟨x0, x1, x2⟩)))

def bitsDecree218RepresentativeConfirmationFacts (xs : Array Bool) (offset : Nat) : Decree218RepresentativeConfirmationFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!⟩

def showDecree218RepresentativeConfirmationFacts (argName : String) (x : Decree218RepresentativeConfirmationFacts) : String :=
  String.intercalate ", " [argName ++ ".establishingManagerRepresentativeDirectorOrRepresentativeExecutiveOfficerIfExecutiveOfficerCompanyVerifiedWhetherItemsRegisteredOrRecordedAtElectronicRegistrationInstitutionMatchActualBeneficiaryCertificateIssuanceDetails=" ++ toString x.establishingManagerRepresentativeDirectorOrRepresentativeExecutiveOfficerIfExecutiveOfficerCompanyVerifiedWhetherItemsRegisteredOrRecordedAtElectronicRegistrationInstitutionMatchActualBeneficiaryCertificateIssuanceDetails,
    argName ++ ".trusteeKeepingAndManagingThatInvestmentTrustPropertyRepresentativeDirectorOrRepresentativeExecutiveOfficerIfExecutiveOfficerCompanyVerifiedWhetherItemsRegisteredOrRecordedAtElectronicRegistrationInstitutionMatchActualBeneficiaryCertificateIssuanceDetails=" ++ toString x.trusteeKeepingAndManagingThatInvestmentTrustPropertyRepresentativeDirectorOrRepresentativeExecutiveOfficerIfExecutiveOfficerCompanyVerifiedWhetherItemsRegisteredOrRecordedAtElectronicRegistrationInstitutionMatchActualBeneficiaryCertificateIssuanceDetails,
    argName ++ ".bothRepresentativesNotifiedEstablishingManagerOfVerificationResultsThroughElectronicRegistrationInstitutionAfterVerification=" ++ toString x.bothRepresentativesNotifiedEstablishingManagerOfVerificationResultsThroughElectronicRegistrationInstitutionAfterVerification]

def allBeneficiaryRegisterFacts : List BeneficiaryRegisterFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.flatMap (fun x2 =>
        bools.map (fun x3 => ⟨x0, x1, x2, x3⟩))))

def bitsBeneficiaryRegisterFacts (xs : Array Bool) (offset : Nat) : BeneficiaryRegisterFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!, xs[offset + 3]!⟩

def showBeneficiaryRegisterFacts (argName : String) (x : BeneficiaryRegisterFacts) : String :=
  String.intercalate ", " [argName ++ ".electronicRegistrationInstitutionReceivedEntrustmentUnderPara6=" ++ toString x.electronicRegistrationInstitutionReceivedEntrustmentUnderPara6,
    argName ++ ".beneficiaryAddressAndNameRecorded=" ++ toString x.beneficiaryAddressAndNameRecorded,
    argName ++ ".beneficiaryCertificateUnitsOwnedByBeneficiaryRecorded=" ++ toString x.beneficiaryCertificateUnitsOwnedByBeneficiaryRecorded,
    argName ++ ".beneficiaryRegisterPreparedAndKept=" ++ toString x.beneficiaryRegisterPreparedAndKept]

def allBeneficiaryRegisterInformationProvisionFacts : List BeneficiaryRegisterInformationProvisionFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.flatMap (fun x2 =>
        bools.map (fun x3 => ⟨x0, x1, x2, x3⟩))))

def bitsBeneficiaryRegisterInformationProvisionFacts (xs : Array Bool) (offset : Nat) : BeneficiaryRegisterInformationProvisionFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!, xs[offset + 3]!⟩

def showBeneficiaryRegisterInformationProvisionFacts (argName : String) (x : BeneficiaryRegisterInformationProvisionFacts) : String :=
  String.intercalate ", " [argName ++ ".electronicRegistrationInstitution=" ++ toString x.electronicRegistrationInstitution,
    argName ++ ".informationConcerningPara7ItemsProvidedToOtherPersons=" ++ toString x.informationConcerningPara7ItemsProvidedToOtherPersons,
    argName ++ ".providedToCollectiveInvestmentManagerForHoldingBeneficiaryMeeting=" ++ toString x.providedToCollectiveInvestmentManagerForHoldingBeneficiaryMeeting,
    argName ++ ".providedUnderFinancialRealNameTransactionAndConfidentialityActArt4Para1Proviso=" ++ toString x.providedUnderFinancialRealNameTransactionAndConfidentialityActArt4Para1Proviso]

def inputs_beneficiaryCertificateIssuanceByEqualDivisionSatisfied : List (Bool × Bool × Bool) :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.map (fun x2 => (x0, x1, x2))))

def result_beneficiaryCertificateIssuanceByEqualDivisionSatisfied : Comparison :=
  runComparison "beneficiaryCertificateIssuanceByEqualDivisionSatisfied" inputs_beneficiaryCertificateIssuanceByEqualDivisionSatisfied
    (fun (x0, x1, x2) => KR.Act_010513.Art_189.beneficiaryCertificateIssuanceByEqualDivisionSatisfied x0 x1 x2)
    (fun (x0, x1, x2) => KR.Act_010513.Art_189.Alt.beneficiaryCertificateIssuanceByEqualDivisionSatisfied x0 x1 x2)
    (fun (x0, x1, x2) => String.intercalate ", " ["managerEstablishedInvestmentTrust=" ++ toString x0, "beneficiaryRightsOfInvestmentTrustEquallyDivided=" ++ toString x1, "beneficiaryCertificatesIssued=" ++ toString x2]) true

#eval printComparison result_beneficiaryCertificateIssuanceByEqualDivisionSatisfied

def inputs_beneficiaryProportionalEqualRightsSatisfied : List (Bool × Bool) :=
  bools.flatMap (fun x0 =>
    bools.map (fun x1 => (x0, x1)))

def result_beneficiaryProportionalEqualRightsSatisfied : Comparison :=
  runComparison "beneficiaryProportionalEqualRightsSatisfied" inputs_beneficiaryProportionalEqualRightsSatisfied
    (fun (x0, x1) => KR.Act_010513.Art_189.beneficiaryProportionalEqualRightsSatisfied x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_189.Alt.beneficiaryProportionalEqualRightsSatisfied x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["beneficiary=" ++ toString x0, "rightsEqualAccordingToNumberOfBeneficiaryCertificateUnitsForTrustPrincipalRepaymentAndProfitDistributionEtc=" ++ toString x1]) true

#eval printComparison result_beneficiaryProportionalEqualRightsSatisfied

def inputs_electronicBeneficiaryRightsIssuanceSatisfied : List (ElectronicIssuanceFacts) :=
  allElectronicIssuanceFacts.map (fun x0 => x0)

def result_electronicBeneficiaryRightsIssuanceSatisfied : Comparison :=
  runComparison "electronicBeneficiaryRightsIssuanceSatisfied" inputs_electronicBeneficiaryRightsIssuanceSatisfied
    (fun x0 => KR.Act_010513.Art_189.electronicBeneficiaryRightsIssuanceSatisfied x0)
    (fun x0 => KR.Act_010513.Art_189.Alt.electronicBeneficiaryRightsIssuanceSatisfied x0)
    (fun x0 => String.intercalate ", " [showElectronicIssuanceFacts "f" x0]) true

#eval printComparison result_electronicBeneficiaryRightsIssuanceSatisfied

def inputs_beneficiaryCertificateFormSatisfied : List (Bool × Bool) :=
  bools.flatMap (fun x0 =>
    bools.map (fun x1 => (x0, x1)))

def result_beneficiaryCertificateFormSatisfied : Comparison :=
  runComparison "beneficiaryCertificateFormSatisfied" inputs_beneficiaryCertificateFormSatisfied
    (fun (x0, x1) => KR.Act_010513.Art_189.beneficiaryCertificateFormSatisfied x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_189.Alt.beneficiaryCertificateFormSatisfied x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["noParValue=" ++ toString x0, "registeredInName=" ++ toString x1]) true

#eval printComparison result_beneficiaryCertificateFormSatisfied

def inputs_beneficiaryCertificateRegistrationMattersSatisfied : List (ElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct) :=
  allElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct.map (fun x0 => x0)

def result_beneficiaryCertificateRegistrationMattersSatisfied : Comparison :=
  runComparison "beneficiaryCertificateRegistrationMattersSatisfied" inputs_beneficiaryCertificateRegistrationMattersSatisfied
    (fun x0 => KR.Act_010513.Art_189.beneficiaryCertificateRegistrationMattersSatisfied x0)
    (fun x0 => KR.Act_010513.Art_189.Alt.beneficiaryCertificateRegistrationMattersSatisfied x0)
    (fun x0 => String.intercalate ", " [showElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct "f" x0]) true

#eval printComparison result_beneficiaryCertificateRegistrationMattersSatisfied

def inputs_decree218RepresentativeConfirmationProcedureSatisfied : List (Decree218RepresentativeConfirmationFacts) :=
  allDecree218RepresentativeConfirmationFacts.map (fun x0 => x0)

def result_decree218RepresentativeConfirmationProcedureSatisfied : Comparison :=
  runComparison "decree218RepresentativeConfirmationProcedureSatisfied" inputs_decree218RepresentativeConfirmationProcedureSatisfied
    (fun x0 => KR.Act_010513.Art_189.decree218RepresentativeConfirmationProcedureSatisfied x0)
    (fun x0 => KR.Act_010513.Art_189.Alt.decree218RepresentativeConfirmationProcedureSatisfied x0)
    (fun x0 => String.intercalate ", " [showDecree218RepresentativeConfirmationFacts "f" x0]) true

#eval printComparison result_decree218RepresentativeConfirmationProcedureSatisfied

def inputs_beneficiaryCertificateRegistrationAndConfirmationSatisfied : List (Bool × Bool × Bool × ElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct × Decree218RepresentativeConfirmationFacts) :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.flatMap (fun x2 =>
        allElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct.flatMap (fun x3 =>
          allDecree218RepresentativeConfirmationFacts.map (fun x4 => (x0, x1, x2, x3, x4))))))

def result_beneficiaryCertificateRegistrationAndConfirmationSatisfied : Comparison :=
  runComparison "beneficiaryCertificateRegistrationAndConfirmationSatisfied" inputs_beneficiaryCertificateRegistrationAndConfirmationSatisfied
    (fun (x0, x1, x2, x3, x4) => KR.Act_010513.Art_189.beneficiaryCertificateRegistrationAndConfirmationSatisfied x0 x1 x2 x3 x4)
    (fun (x0, x1, x2, x3, x4) => KR.Act_010513.Art_189.Alt.beneficiaryCertificateRegistrationAndConfirmationSatisfied x0 x1 x2 x3 x4)
    (fun (x0, x1, x2, x3, x4) => String.intercalate ", " ["managerEstablishedInvestmentTrust=" ++ toString x0, "issuingBeneficiaryCertificatesUnderPara3=" ++ toString x1, "confirmationObtainedFromRepresentativesOfManagerAndTrusteeKeepingAndManagingThatInvestmentTrustProperty=" ++ toString x2, showElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct "f" x3, showDecree218RepresentativeConfirmationFacts "c" x4]) true

#eval printComparison result_beneficiaryCertificateRegistrationAndConfirmationSatisfied

def inputs_beneficiaryRegisterPreparationEntrustmentSatisfied : List (Bool × Bool) :=
  bools.flatMap (fun x0 =>
    bools.map (fun x1 => (x0, x1)))

def result_beneficiaryRegisterPreparationEntrustmentSatisfied : Comparison :=
  runComparison "beneficiaryRegisterPreparationEntrustmentSatisfied" inputs_beneficiaryRegisterPreparationEntrustmentSatisfied
    (fun (x0, x1) => KR.Act_010513.Art_189.beneficiaryRegisterPreparationEntrustmentSatisfied x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_189.Alt.beneficiaryRegisterPreparationEntrustmentSatisfied x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["managerEstablishedInvestmentTrust=" ++ toString x0, "beneficiaryRegisterPreparationWorkEntrustedToElectronicRegistrationInstitutionUnderElectronicRegistrationActArt2Item6=" ++ toString x1]) true

#eval printComparison result_beneficiaryRegisterPreparationEntrustmentSatisfied

def inputs_beneficiaryRegisterPreparationAndKeepingSatisfied : List (BeneficiaryRegisterFacts) :=
  allBeneficiaryRegisterFacts.map (fun x0 => x0)

def result_beneficiaryRegisterPreparationAndKeepingSatisfied : Comparison :=
  runComparison "beneficiaryRegisterPreparationAndKeepingSatisfied" inputs_beneficiaryRegisterPreparationAndKeepingSatisfied
    (fun x0 => KR.Act_010513.Art_189.beneficiaryRegisterPreparationAndKeepingSatisfied x0)
    (fun x0 => KR.Act_010513.Art_189.Alt.beneficiaryRegisterPreparationAndKeepingSatisfied x0)
    (fun x0 => String.intercalate ", " [showBeneficiaryRegisterFacts "f" x0]) true

#eval printComparison result_beneficiaryRegisterPreparationAndKeepingSatisfied

def inputs_decree219OtherPermittedProvision : List (Bool) :=
  bools.map (fun x0 => x0)

def result_decree219OtherPermittedProvision : Comparison :=
  runComparison "decree219OtherPermittedProvision" inputs_decree219OtherPermittedProvision
    (fun x0 => KR.Act_010513.Art_189.decree219OtherPermittedProvision x0)
    (fun x0 => KR.Act_010513.Art_189.Alt.decree219OtherPermittedProvision x0)
    (fun x0 => String.intercalate ", " ["providedUnderFinancialRealNameTransactionAndConfidentialityActArt4Para1Proviso=" ++ toString x0]) true

#eval printComparison result_decree219OtherPermittedProvision

def inputs_beneficiaryRegisterInformationProvisionSatisfied : List (BeneficiaryRegisterInformationProvisionFacts) :=
  allBeneficiaryRegisterInformationProvisionFacts.map (fun x0 => x0)

def result_beneficiaryRegisterInformationProvisionSatisfied : Comparison :=
  runComparison "beneficiaryRegisterInformationProvisionSatisfied" inputs_beneficiaryRegisterInformationProvisionSatisfied
    (fun x0 => KR.Act_010513.Art_189.beneficiaryRegisterInformationProvisionSatisfied x0)
    (fun x0 => KR.Act_010513.Art_189.Alt.beneficiaryRegisterInformationProvisionSatisfied x0)
    (fun x0 => String.intercalate ", " [showBeneficiaryRegisterInformationProvisionFacts "f" x0]) true

#eval printComparison result_beneficiaryRegisterInformationProvisionSatisfied

def results : List Comparison :=
  [result_beneficiaryCertificateIssuanceByEqualDivisionSatisfied,
    result_beneficiaryProportionalEqualRightsSatisfied,
    result_electronicBeneficiaryRightsIssuanceSatisfied,
    result_beneficiaryCertificateFormSatisfied,
    result_beneficiaryCertificateRegistrationMattersSatisfied,
    result_decree218RepresentativeConfirmationProcedureSatisfied,
    result_beneficiaryCertificateRegistrationAndConfirmationSatisfied,
    result_beneficiaryRegisterPreparationEntrustmentSatisfied,
    result_beneficiaryRegisterPreparationAndKeepingSatisfied,
    result_decree219OtherPermittedProvision,
    result_beneficiaryRegisterInformationProvisionSatisfied]

#eval IO.println s!"CMP_TOTAL functions=11 compared={results.length} skipped=0 with_diff={(results.filter (fun r => r.diff > 0)).length}"

end KR.Act_010513.Art_189.Cmp
