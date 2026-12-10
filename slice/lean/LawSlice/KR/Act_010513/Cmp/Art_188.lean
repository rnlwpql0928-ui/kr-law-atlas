import LawSlice.KR.Act_010513.Art_188
import LawSlice.KR.Act_010513.Alt.Art_188

namespace KR.Act_010513.Art_188.Cmp

open KR.Act_010513.Art_188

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

def allDecree215ContractFacts : List Decree215ContractFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.flatMap (fun x2 =>
        bools.flatMap (fun x3 =>
          bools.flatMap (fun x4 =>
            bools.flatMap (fun x5 =>
              bools.flatMap (fun x6 =>
                bools.flatMap (fun x7 =>
                  bools.flatMap (fun x8 =>
                    bools.flatMap (fun x9 =>
                      bools.flatMap (fun x10 =>
                        bools.flatMap (fun x11 =>
                          bools.flatMap (fun x12 =>
                            bools.flatMap (fun x13 =>
                              bools.map (fun x14 => ⟨x0, x1, x2, x3, x4, x5, x6, x7, x8, x9, x10, x11, x12, x13, x14⟩)))))))))))))))

def bitsDecree215ContractFacts (xs : Array Bool) (offset : Nat) : Decree215ContractFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!, xs[offset + 3]!, xs[offset + 4]!, xs[offset + 5]!, xs[offset + 6]!, xs[offset + 7]!, xs[offset + 8]!, xs[offset + 9]!, xs[offset + 10]!, xs[offset + 11]!, xs[offset + 12]!, xs[offset + 13]!, xs[offset + 14]!⟩

def showDecree215ContractFacts (argName : String) (x : Decree215ContractFacts) : String :=
  String.intercalate ", " [argName ++ ".investmentTrustKindUnderArt229Recorded=" ++ toString x.investmentTrustKindUnderArt229Recorded,
    argName ++ ".investmentTrustNameRecorded=" ++ toString x.investmentTrustNameRecorded,
    argName ++ ".investmentTargetAssetsRecorded=" ++ toString x.investmentTargetAssetsRecorded,
    argName ++ ".mixedAssetCollectiveInvestmentSchemeUnderArt229Item4=" ++ toString x.mixedAssetCollectiveInvestmentSchemeUnderArt229Item4,
    argName ++ ".principalInvestmentTargetAssetsSeparatelyRecorded=" ++ toString x.principalInvestmentTargetAssetsSeparatelyRecorded,
    argName ++ ".managerAndTrusteeWorkMattersRecorded=" ++ toString x.managerAndTrusteeWorkMattersRecorded,
    argName ++ ".beneficiaryCertificateAdditionalIssuanceAndCancellationMattersRecorded=" ++ toString x.beneficiaryCertificateAdditionalIssuanceAndCancellationMattersRecorded,
    argName ++ ".trustContractPeriodFixed=" ++ toString x.trustContractPeriodFixed,
    argName ++ ".fixedTrustContractPeriodRecorded=" ++ toString x.fixedTrustContractPeriodRecorded,
    argName ++ ".investmentTrustPropertyValuationAndBasePriceCalculationMattersRecorded=" ++ toString x.investmentTrustPropertyValuationAndBasePriceCalculationMattersRecorded,
    argName ++ ".distributionOfAssetsOtherThanProfitEtcMattersRecorded=" ++ toString x.distributionOfAssetsOtherThanProfitEtcMattersRecorded,
    argName ++ ".managerAndTrusteeChangeMattersIncludingCausesProceduresLossCompensationAndDamagesRecorded=" ++ toString x.managerAndTrusteeChangeMattersIncludingCausesProceduresLossCompensationAndDamagesRecorded,
    argName ++ ".trustContractChangeAndTerminationMattersRecorded=" ++ toString x.trustContractChangeAndTerminationMattersRecorded,
    argName ++ ".investmentTrustAccountingPeriodRecorded=" ++ toString x.investmentTrustAccountingPeriodRecorded,
    argName ++ ".fscNotifiedBeneficiaryProtectionMattersRecorded=" ++ toString x.fscNotifiedBeneficiaryProtectionMattersRecorded]

def allTrustContractMatters : List TrustContractMatters :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.flatMap (fun x2 =>
        bools.flatMap (fun x3 =>
          bools.flatMap (fun x4 =>
            bools.flatMap (fun x5 =>
              bools.flatMap (fun x6 =>
                bools.flatMap (fun x7 =>
                  bools.map (fun x8 => ⟨x0, x1, x2, x3, x4, x5, x6, x7, x8⟩)))))))))

def bitsTrustContractMatters (xs : Array Bool) (offset : Nat) : TrustContractMatters :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!, xs[offset + 3]!, xs[offset + 4]!, xs[offset + 5]!, xs[offset + 6]!, xs[offset + 7]!, xs[offset + 8]!⟩

def showTrustContractMatters (argName : String) (x : TrustContractMatters) : String :=
  String.intercalate ", " [argName ++ ".managerAndTrusteeTradeNamesRecorded=" ++ toString x.managerAndTrusteeTradeNamesRecorded,
    argName ++ ".trustPrincipalValueAndTotalUnitsOfBeneficiaryRightsIssuedUnderArt189Paras1And3Recorded=" ++ toString x.trustPrincipalValueAndTotalUnitsOfBeneficiaryRightsIssuedUnderArt189Paras1And3Recorded,
    argName ++ ".investmentTrustPropertyOperationAndManagementMattersRecorded=" ++ toString x.investmentTrustPropertyOperationAndManagementMattersRecorded,
    argName ++ ".profitDistributionAndRedemptionMattersRecorded=" ++ toString x.profitDistributionAndRedemptionMattersRecorded,
    argName ++ ".managerTrusteeEtcRemunerationAndOtherFeeCalculationPaymentTimeAndMethodRecorded=" ++ toString x.managerTrusteeEtcRemunerationAndOtherFeeCalculationPaymentTimeAndMethodRecorded,
    argName ++ ".managerOutsourcedBasePriceCalculation=" ++ toString x.managerOutsourcedBasePriceCalculation,
    argName ++ ".outsourcedBasePriceCalculationFeeBorneByRelevantInvestmentTrustPropertyStated=" ++ toString x.outsourcedBasePriceCalculationFeeBorneByRelevantInvestmentTrustPropertyStated,
    argName ++ ".beneficiaryMeetingMattersRecorded=" ++ toString x.beneficiaryMeetingMattersRecorded,
    argName ++ ".disclosureAndReportMattersRecorded=" ++ toString x.disclosureAndReportMattersRecorded]

def allDecree216TrusteeChangeFacts : List Decree216TrusteeChangeFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.flatMap (fun x2 =>
        bools.flatMap (fun x3 =>
          bools.flatMap (fun x4 =>
            bools.flatMap (fun x5 =>
              bools.flatMap (fun x6 =>
                bools.map (fun x7 => ⟨x0, x1, x2, x3, x4, x5, x6, x7⟩))))))))

def bitsDecree216TrusteeChangeFacts (xs : Array Bool) (offset : Nat) : Decree216TrusteeChangeFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!, xs[offset + 3]!, xs[offset + 4]!, xs[offset + 5]!, xs[offset + 6]!, xs[offset + 7]!⟩

def showDecree216TrusteeChangeFacts (argName : String) (x : Decree216TrusteeChangeFacts) : String :=
  String.intercalate ", " [argName ++ ".entireTrustContractTransferredByBusinessTransferEtc=" ++ toString x.entireTrustContractTransferredByBusinessTransferEtc,
    argName ++ ".partOfTrustContractTransferredToComplyWithArt184Para4Art246Para1EtcRelatedLegislation=" ++ toString x.partOfTrustContractTransferredToComplyWithArt184Para4Art246Para1EtcRelatedLegislation,
    argName ++ ".partialTransferUnavoidableForComplianceWithRelatedLegislation=" ++ toString x.partialTransferUnavoidableForComplianceWithRelatedLegislation,
    argName ++ ".trusteeChangedByFscMeasuresUnderArt420Para3Items1And2=" ++ toString x.trusteeChangedByFscMeasuresUnderArt420Para3Items1And2,
    argName ++ ".trusteeChangedByFscOrderUnderFinancialIndustryStructuralImprovementActArt10Para1Items6To8=" ++ toString x.trusteeChangedByFscOrderUnderFinancialIndustryStructuralImprovementActArt10Para1Items6To8,
    argName ++ ".assetsOfCollectiveInvestmentSchemesTransferredToAnotherMasterSchemeUnderDecree245Para5=" ++ toString x.assetsOfCollectiveInvestmentSchemesTransferredToAnotherMasterSchemeUnderDecree245Para5,
    argName ++ ".numberOfCollectiveInvestmentSchemesWhoseAssetsWereTransferredAtLeastTwo=" ++ toString x.numberOfCollectiveInvestmentSchemesWhoseAssetsWereTransferredAtLeastTwo,
    argName ++ ".trusteeOfThoseCollectiveInvestmentSchemesChangedDueToSuchAssetTransfer=" ++ toString x.trusteeOfThoseCollectiveInvestmentSchemesChangedDueToSuchAssetTransfer]

def allDecree217ManagerChangeExceptionFacts : List Decree217ManagerChangeExceptionFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.map (fun x2 => ⟨x0, x1, x2⟩)))

def bitsDecree217ManagerChangeExceptionFacts (xs : Array Bool) (offset : Nat) : Decree217ManagerChangeExceptionFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!⟩

def showDecree217ManagerChangeExceptionFacts (argName : String) (x : Decree217ManagerChangeExceptionFacts) : String :=
  String.intercalate ", " [argName ++ ".mergerSplitOrSplitMerger=" ++ toString x.mergerSplitOrSplitMerger,
    argName ++ ".managerChangedByFscMeasuresUnderArt420Para3Items1And2=" ++ toString x.managerChangedByFscMeasuresUnderArt420Para3Items1And2,
    argName ++ ".managerChangedByFscOrderUnderFinancialIndustryStructuralImprovementActArt10Para1Items6To8=" ++ toString x.managerChangedByFscOrderUnderFinancialIndustryStructuralImprovementActArt10Para1Items6To8]

def allDecree217ChangeFacts : List Decree217ChangeFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.flatMap (fun x2 =>
        bools.flatMap (fun x3 =>
          bools.flatMap (fun x4 =>
            bools.flatMap (fun x5 =>
              bools.flatMap (fun x6 =>
                bools.flatMap (fun x7 =>
                  bools.flatMap (fun x8 =>
                    bools.flatMap (fun x9 =>
                      bools.flatMap (fun x10 =>
                        bools.flatMap (fun x11 =>
                          bools.flatMap (fun x12 =>
                            bools.flatMap (fun x13 =>
                              bools.flatMap (fun x14 =>
                                bools.map (fun x15 => ⟨x0, x1, x2, x3, x4, x5, x6, x7, x8, x9, x10, x11, x12, x13, x14, x15⟩))))))))))))))))

def bitsDecree217ChangeFacts (xs : Array Bool) (offset : Nat) : Decree217ChangeFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!, xs[offset + 3]!, xs[offset + 4]!, xs[offset + 5]!, xs[offset + 6]!, xs[offset + 7]!, xs[offset + 8]!, xs[offset + 9]!, xs[offset + 10]!, xs[offset + 11]!, xs[offset + 12]!, xs[offset + 13]!, xs[offset + 14]!, xs[offset + 15]!⟩

def showDecree217ChangeFacts (argName : String) (x : Decree217ChangeFacts) : String :=
  String.intercalate ", " [argName ++ ".investmentTrustKindUnderArt229Changed=" ++ toString x.investmentTrustKindUnderArt229Changed,
    argName ++ ".conversionToOtherInvestmentTrustKindPlannedFromEstablishment=" ++ toString x.conversionToOtherInvestmentTrustKindPlannedFromEstablishment,
    argName ++ ".plannedConversionStatedInTrustContract=" ++ toString x.plannedConversionStatedInTrustContract,
    argName ++ ".principalInvestmentTargetAssetsChanged=" ++ toString x.principalInvestmentTargetAssetsChanged,
    argName ++ ".investmentLimitForInvestmentTargetAssetsChanged=" ++ toString x.investmentLimitForInvestmentTargetAssetsChanged,
    argName ++ ".changeCausedByInvestmentActUnderDecree80Para1Item3_2OutsideSubitems=" ++ toString x.changeCausedByInvestmentActUnderDecree80Para1Item3_2OutsideSubitems,
    argName ++ ".collectiveInvestmentManagerChanged=" ++ toString x.collectiveInvestmentManagerChanged,
    argName ++ ".investmentTrustChanged=" ++ toString x.investmentTrustChanged,
    argName ++ ".priorInvestmentTrustHadFixedExistencePeriod=" ++ toString x.priorInvestmentTrustHadFixedExistencePeriod,
    argName ++ ".priorInvestmentTrustBeneficiaryCertificateRedemptionCouldNotBeRequested=" ++ toString x.priorInvestmentTrustBeneficiaryCertificateRedemptionCouldNotBeRequested,
    argName ++ ".resultingInvestmentTrustHasFixedExistencePeriod=" ++ toString x.resultingInvestmentTrustHasFixedExistencePeriod,
    argName ++ ".resultingInvestmentTrustBeneficiaryCertificateRedemptionCannotBeRequested=" ++ toString x.resultingInvestmentTrustBeneficiaryCertificateRedemptionCannotBeRequested,
    argName ++ ".redemptionPaymentDateExtended=" ++ toString x.redemptionPaymentDateExtended,
    argName ++ ".otherFscNotifiedBeneficiaryProtectionMattersChanged=" ++ toString x.otherFscNotifiedBeneficiaryProtectionMattersChanged,
    argName ++ ".noRiskOfHarmToBeneficiaryProtectionAndStableInvestmentTrustPropertyOperation=" ++ toString x.noRiskOfHarmToBeneficiaryProtectionAndStableInvestmentTrustPropertyOperation,
    argName ++ ".caseNotifiedByFsc=" ++ toString x.caseNotifiedByFsc]

def allContractChangeFacts : List ContractChangeFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.flatMap (fun x2 =>
        bools.flatMap (fun x3 =>
          bools.flatMap (fun x4 =>
            bools.flatMap (fun x5 =>
              bools.flatMap (fun x6 =>
                bools.flatMap (fun x7 =>
                  bools.map (fun x8 => ⟨x0, x1, x2, x3, x4, x5, x6, x7, x8⟩)))))))))

def bitsContractChangeFacts (xs : Array Bool) (offset : Nat) : ContractChangeFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!, xs[offset + 3]!, xs[offset + 4]!, xs[offset + 5]!, xs[offset + 6]!, xs[offset + 7]!, xs[offset + 8]!⟩

def showContractChangeFacts (argName : String) (x : ContractChangeFacts) : String :=
  String.intercalate ", " [argName ++ ".managerEstablishedInvestmentTrust=" ++ toString x.managerEstablishedInvestmentTrust,
    argName ++ ".intendsToChangeTrustContract=" ++ toString x.intendsToChangeTrustContract,
    argName ++ ".changeContractConcludedWithTrustee=" ++ toString x.changeContractConcludedWithTrustee,
    argName ++ ".managerTrusteeEtcRemunerationOrOtherFeesIncreased=" ++ toString x.managerTrusteeEtcRemunerationOrOtherFeesIncreased,
    argName ++ ".trusteeChanged=" ++ toString x.trusteeChanged,
    argName ++ ".trusteeChangedDueToMergerSplitOrSplitMerger=" ++ toString x.trusteeChangedDueToMergerSplitOrSplitMerger,
    argName ++ ".trustContractPeriodChanged=" ++ toString x.trustContractPeriodChanged,
    argName ++ ".periodChangeStatedInTrustContractAtInvestmentTrustEstablishment=" ++ toString x.periodChangeStatedInTrustContractAtInvestmentTrustEstablishment,
    argName ++ ".priorBeneficiaryMeetingResolutionUnderArt190Para5Main=" ++ toString x.priorBeneficiaryMeetingResolutionUnderArt190Para5Main]

def allContractChangeDisclosureFacts : List ContractChangeDisclosureFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.flatMap (fun x2 =>
        bools.flatMap (fun x3 =>
          bools.map (fun x4 => ⟨x0, x1, x2, x3, x4⟩)))))

def bitsContractChangeDisclosureFacts (xs : Array Bool) (offset : Nat) : ContractChangeDisclosureFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!, xs[offset + 3]!, xs[offset + 4]!⟩

def showContractChangeDisclosureFacts (argName : String) (x : ContractChangeDisclosureFacts) : String :=
  String.intercalate ", " [argName ++ ".managerEstablishedInvestmentTrust=" ++ toString x.managerEstablishedInvestmentTrust,
    argName ++ ".trustContractChangedUnderPara2=" ++ toString x.trustContractChangedUnderPara2,
    argName ++ ".disclosedViaInternetHomepageEtc=" ++ toString x.disclosedViaInternetHomepageEtc,
    argName ++ ".trustContractChangedUnderPara2Latter=" ++ toString x.trustContractChangedUnderPara2Latter,
    argName ++ ".changeNotifiedToBeneficiaries=" ++ toString x.changeNotifiedToBeneficiaries]

def inputs_decree215RequiredMattersRecorded : List (Decree215ContractFacts) :=
  allDecree215ContractFacts.map (fun x0 => x0)

def result_decree215RequiredMattersRecorded : Comparison :=
  runComparison "decree215RequiredMattersRecorded" inputs_decree215RequiredMattersRecorded
    (fun x0 => KR.Act_010513.Art_188.decree215RequiredMattersRecorded x0)
    (fun x0 => KR.Act_010513.Art_188.Alt.decree215RequiredMattersRecorded x0)
    (fun x0 => String.intercalate ", " [showDecree215ContractFacts "f" x0]) true

#eval printComparison result_decree215RequiredMattersRecorded

def inputs_trustContractFormationSatisfied : List (Bool × Bool × TrustContractMatters × Decree215ContractFacts) :=
  (flipMasks 26).map (fun bits => (bits[0]!, bits[1]!, bitsTrustContractMatters bits 2, bitsDecree215ContractFacts bits 11))

def result_trustContractFormationSatisfied : Comparison :=
  runComparison "trustContractFormationSatisfied" inputs_trustContractFormationSatisfied
    (fun (x0, x1, x2, x3) => KR.Act_010513.Art_188.trustContractFormationSatisfied x0 x1 x2 x3)
    (fun (x0, x1, x2, x3) => KR.Act_010513.Art_188.Alt.trustContractFormationSatisfied x0 x1 x2 x3)
    (fun (x0, x1, x2, x3) => String.intercalate ", " ["managerIntendsToEstablishInvestmentTrust=" ++ toString x0, "contractConcludedWithTrusteeBasedOnTrustContract=" ++ toString x1, showTrustContractMatters "f" x2, showDecree215ContractFacts "d" x3]) false

#eval printComparison result_trustContractFormationSatisfied

-- Numeric samples from the linked scope nodes: KR:decree:010817:20261209#216-0-5
def nums_twoOrMoreCollectiveInvestmentSchemesThreshold : List Nat := [0, 1, 2, 3, 4, 5, 6, 244, 245, 246]

def inputs_twoOrMoreCollectiveInvestmentSchemesThreshold : List (Nat) :=
  nums_twoOrMoreCollectiveInvestmentSchemesThreshold.map (fun x0 => x0)

def result_twoOrMoreCollectiveInvestmentSchemesThreshold : Comparison :=
  runComparison "twoOrMoreCollectiveInvestmentSchemesThreshold" inputs_twoOrMoreCollectiveInvestmentSchemesThreshold
    (fun x0 => KR.Act_010513.Art_188.twoOrMoreCollectiveInvestmentSchemesThreshold x0)
    (fun x0 => KR.Act_010513.Art_188.Alt.twoOrMoreCollectiveInvestmentSchemesThreshold x0)
    (fun x0 => String.intercalate ", " ["collectiveInvestmentSchemeCount=" ++ toString x0]) false

#eval printComparison result_twoOrMoreCollectiveInvestmentSchemesThreshold

def inputs_decree216TrusteeChangeExemption : List (Decree216TrusteeChangeFacts) :=
  allDecree216TrusteeChangeFacts.map (fun x0 => x0)

def result_decree216TrusteeChangeExemption : Comparison :=
  runComparison "decree216TrusteeChangeExemption" inputs_decree216TrusteeChangeExemption
    (fun x0 => KR.Act_010513.Art_188.decree216TrusteeChangeExemption x0)
    (fun x0 => KR.Act_010513.Art_188.Alt.decree216TrusteeChangeExemption x0)
    (fun x0 => String.intercalate ", " [showDecree216TrusteeChangeFacts "f" x0]) true

#eval printComparison result_decree216TrusteeChangeExemption

def inputs_decree217ManagerChangeException : List (Decree217ManagerChangeExceptionFacts) :=
  allDecree217ManagerChangeExceptionFacts.map (fun x0 => x0)

def result_decree217ManagerChangeException : Comparison :=
  runComparison "decree217ManagerChangeException" inputs_decree217ManagerChangeException
    (fun x0 => KR.Act_010513.Art_188.decree217ManagerChangeException x0)
    (fun x0 => KR.Act_010513.Art_188.Alt.decree217ManagerChangeException x0)
    (fun x0 => String.intercalate ", " [showDecree217ManagerChangeExceptionFacts "f" x0]) true

#eval printComparison result_decree217ManagerChangeException

def inputs_closedEndInvestmentTrust : List (Bool × Bool) :=
  bools.flatMap (fun x0 =>
    bools.map (fun x1 => (x0, x1)))

def result_closedEndInvestmentTrust : Comparison :=
  runComparison "closedEndInvestmentTrust" inputs_closedEndInvestmentTrust
    (fun (x0, x1) => KR.Act_010513.Art_188.closedEndInvestmentTrust x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_188.Alt.closedEndInvestmentTrust x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["fixedExistencePeriod=" ++ toString x0, "beneficiaryCertificateRedemptionCannotBeRequested=" ++ toString x1]) true

#eval printComparison result_closedEndInvestmentTrust

def inputs_decree217AdditionalResolutionMatter : List (Decree217ChangeFacts × Decree217ManagerChangeExceptionFacts) :=
  (flipMasks 19).map (fun bits => (bitsDecree217ChangeFacts bits 0, bitsDecree217ManagerChangeExceptionFacts bits 16))

def result_decree217AdditionalResolutionMatter : Comparison :=
  runComparison "decree217AdditionalResolutionMatter" inputs_decree217AdditionalResolutionMatter
    (fun (x0, x1) => KR.Act_010513.Art_188.decree217AdditionalResolutionMatter x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_188.Alt.decree217AdditionalResolutionMatter x0 x1)
    (fun (x0, x1) => String.intercalate ", " [showDecree217ChangeFacts "f" x0, showDecree217ManagerChangeExceptionFacts "e" x1]) false

#eval printComparison result_decree217AdditionalResolutionMatter

def inputs_priorBeneficiaryMeetingResolutionRequired : List (ContractChangeFacts × Decree216TrusteeChangeFacts × Decree217ChangeFacts × Decree217ManagerChangeExceptionFacts) :=
  (flipMasks 36).map (fun bits => (bitsContractChangeFacts bits 0, bitsDecree216TrusteeChangeFacts bits 9, bitsDecree217ChangeFacts bits 17, bitsDecree217ManagerChangeExceptionFacts bits 33))

def result_priorBeneficiaryMeetingResolutionRequired : Comparison :=
  runComparison "priorBeneficiaryMeetingResolutionRequired" inputs_priorBeneficiaryMeetingResolutionRequired
    (fun (x0, x1, x2, x3) => KR.Act_010513.Art_188.priorBeneficiaryMeetingResolutionRequired x0 x1 x2 x3)
    (fun (x0, x1, x2, x3) => KR.Act_010513.Art_188.Alt.priorBeneficiaryMeetingResolutionRequired x0 x1 x2 x3)
    (fun (x0, x1, x2, x3) => String.intercalate ", " [showContractChangeFacts "f" x0, showDecree216TrusteeChangeFacts "d216" x1, showDecree217ChangeFacts "d217" x2, showDecree217ManagerChangeExceptionFacts "e" x3]) false

#eval printComparison result_priorBeneficiaryMeetingResolutionRequired

def inputs_trustContractChangeSatisfied : List (ContractChangeFacts × Decree216TrusteeChangeFacts × Decree217ChangeFacts × Decree217ManagerChangeExceptionFacts) :=
  (flipMasks 36).map (fun bits => (bitsContractChangeFacts bits 0, bitsDecree216TrusteeChangeFacts bits 9, bitsDecree217ChangeFacts bits 17, bitsDecree217ManagerChangeExceptionFacts bits 33))

def result_trustContractChangeSatisfied : Comparison :=
  runComparison "trustContractChangeSatisfied" inputs_trustContractChangeSatisfied
    (fun (x0, x1, x2, x3) => KR.Act_010513.Art_188.trustContractChangeSatisfied x0 x1 x2 x3)
    (fun (x0, x1, x2, x3) => KR.Act_010513.Art_188.Alt.trustContractChangeSatisfied x0 x1 x2 x3)
    (fun (x0, x1, x2, x3) => String.intercalate ", " [showContractChangeFacts "f" x0, showDecree216TrusteeChangeFacts "d216" x1, showDecree217ChangeFacts "d217" x2, showDecree217ManagerChangeExceptionFacts "e" x3]) false

#eval printComparison result_trustContractChangeSatisfied

def inputs_trustContractChangeDisclosureSatisfied : List (ContractChangeDisclosureFacts) :=
  allContractChangeDisclosureFacts.map (fun x0 => x0)

def result_trustContractChangeDisclosureSatisfied : Comparison :=
  runComparison "trustContractChangeDisclosureSatisfied" inputs_trustContractChangeDisclosureSatisfied
    (fun x0 => KR.Act_010513.Art_188.trustContractChangeDisclosureSatisfied x0)
    (fun x0 => KR.Act_010513.Art_188.Alt.trustContractChangeDisclosureSatisfied x0)
    (fun x0 => String.intercalate ", " [showContractChangeDisclosureFacts "f" x0]) true

#eval printComparison result_trustContractChangeDisclosureSatisfied

def inputs_trustPrincipalPaymentSatisfied : List (Bool × Bool) :=
  bools.flatMap (fun x0 =>
    bools.map (fun x1 => (x0, x1)))

def result_trustPrincipalPaymentSatisfied : Comparison :=
  runComparison "trustPrincipalPaymentSatisfied" inputs_trustPrincipalPaymentSatisfied
    (fun (x0, x1) => KR.Act_010513.Art_188.trustPrincipalPaymentSatisfied x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_188.Alt.trustPrincipalPaymentSatisfied x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["managerEstablishingInvestmentTrustUnderPara1IncludingAdditionalEstablishment=" ++ toString x0, "fullPrincipalSpecifiedInRelevantTrustContractPaidInMoneyToTrustee=" ++ toString x1]) true

#eval printComparison result_trustPrincipalPaymentSatisfied

def results : List Comparison :=
  [result_decree215RequiredMattersRecorded,
    result_trustContractFormationSatisfied,
    result_twoOrMoreCollectiveInvestmentSchemesThreshold,
    result_decree216TrusteeChangeExemption,
    result_decree217ManagerChangeException,
    result_closedEndInvestmentTrust,
    result_decree217AdditionalResolutionMatter,
    result_priorBeneficiaryMeetingResolutionRequired,
    result_trustContractChangeSatisfied,
    result_trustContractChangeDisclosureSatisfied,
    result_trustPrincipalPaymentSatisfied]

#eval IO.println s!"CMP_TOTAL functions=11 compared={results.length} skipped=0 with_diff={(results.filter (fun r => r.diff > 0)).length}"

end KR.Act_010513.Art_188.Cmp
