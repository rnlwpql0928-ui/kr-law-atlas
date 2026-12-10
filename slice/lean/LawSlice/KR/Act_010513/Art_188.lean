/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=188 block_sha256=e17450ac4c80c75dd1b706a20128e050fead8e9b26c1c96a0dd5ab53f4fe4e1b
@source law_id=010817 mst=292487 ef_yd=20261209 article=215 block_sha256=f21743c95138c0b4ef35d244a8ad431fbe93eceabadcbc6a028ef4bbd9552240
@source law_id=010817 mst=292487 ef_yd=20261209 article=216 block_sha256=f0c2141435d6a26fe5b8cb0f15be78ad0b777e6de3ee91b47505476915572b84
@source law_id=010817 mst=292487 ef_yd=20261209 article=217 block_sha256=ea6c4f899a4221825108010323ea9f018ba61d9bcb72bc34456f2cc5a050d1d9
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_188

structure Decree215ContractFacts where
  investmentTrustKindUnderArt229Recorded : Bool
  investmentTrustNameRecorded : Bool
  investmentTargetAssetsRecorded : Bool
  mixedAssetCollectiveInvestmentSchemeUnderArt229Item4 : Bool
  principalInvestmentTargetAssetsSeparatelyRecorded : Bool
  managerAndTrusteeWorkMattersRecorded : Bool
  beneficiaryCertificateAdditionalIssuanceAndCancellationMattersRecorded : Bool
  trustContractPeriodFixed : Bool
  fixedTrustContractPeriodRecorded : Bool
  investmentTrustPropertyValuationAndBasePriceCalculationMattersRecorded : Bool
  distributionOfAssetsOtherThanProfitEtcMattersRecorded : Bool
  managerAndTrusteeChangeMattersIncludingCausesProceduresLossCompensationAndDamagesRecorded : Bool
  trustContractChangeAndTerminationMattersRecorded : Bool
  investmentTrustAccountingPeriodRecorded : Bool
  fscNotifiedBeneficiaryProtectionMattersRecorded : Bool

def decree215RequiredMattersRecorded (f : Decree215ContractFacts) : Bool :=
  f.investmentTrustKindUnderArt229Recorded && f.investmentTrustNameRecorded &&
  f.investmentTargetAssetsRecorded &&
  (f.mixedAssetCollectiveInvestmentSchemeUnderArt229Item4 || f.principalInvestmentTargetAssetsSeparatelyRecorded) &&
  f.managerAndTrusteeWorkMattersRecorded &&
  f.beneficiaryCertificateAdditionalIssuanceAndCancellationMattersRecorded &&
  (!f.trustContractPeriodFixed || f.fixedTrustContractPeriodRecorded) &&
  f.investmentTrustPropertyValuationAndBasePriceCalculationMattersRecorded &&
  f.distributionOfAssetsOtherThanProfitEtcMattersRecorded &&
  f.managerAndTrusteeChangeMattersIncludingCausesProceduresLossCompensationAndDamagesRecorded &&
  f.trustContractChangeAndTerminationMattersRecorded &&
  f.investmentTrustAccountingPeriodRecorded && f.fscNotifiedBeneficiaryProtectionMattersRecorded

example : decree215RequiredMattersRecorded ⟨true, true, true, false, true, true, true, false, false, true, true, true, true, true, true⟩ = true := by decide
example : decree215RequiredMattersRecorded ⟨true, true, true, false, false, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide
example : decree215RequiredMattersRecorded ⟨true, true, true, true, false, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : decree215RequiredMattersRecorded ⟨true, true, true, true, true, true, true, true, false, true, true, true, true, true, true⟩ = false := by decide

structure TrustContractMatters where
  managerAndTrusteeTradeNamesRecorded : Bool
  trustPrincipalValueAndTotalUnitsOfBeneficiaryRightsIssuedUnderArt189Paras1And3Recorded : Bool
  investmentTrustPropertyOperationAndManagementMattersRecorded : Bool
  profitDistributionAndRedemptionMattersRecorded : Bool
  managerTrusteeEtcRemunerationAndOtherFeeCalculationPaymentTimeAndMethodRecorded : Bool
  managerOutsourcedBasePriceCalculation : Bool
  outsourcedBasePriceCalculationFeeBorneByRelevantInvestmentTrustPropertyStated : Bool
  beneficiaryMeetingMattersRecorded : Bool
  disclosureAndReportMattersRecorded : Bool

def trustContractFormationSatisfied (managerIntendsToEstablishInvestmentTrust contractConcludedWithTrusteeBasedOnTrustContract : Bool) (f : TrustContractMatters) (d : Decree215ContractFacts) : Bool :=
  !managerIntendsToEstablishInvestmentTrust ||
  (contractConcludedWithTrusteeBasedOnTrustContract &&
  f.managerAndTrusteeTradeNamesRecorded &&
  f.trustPrincipalValueAndTotalUnitsOfBeneficiaryRightsIssuedUnderArt189Paras1And3Recorded &&
  f.investmentTrustPropertyOperationAndManagementMattersRecorded && f.profitDistributionAndRedemptionMattersRecorded &&
  f.managerTrusteeEtcRemunerationAndOtherFeeCalculationPaymentTimeAndMethodRecorded &&
  (!f.managerOutsourcedBasePriceCalculation || f.outsourcedBasePriceCalculationFeeBorneByRelevantInvestmentTrustPropertyStated) &&
  f.beneficiaryMeetingMattersRecorded && f.disclosureAndReportMattersRecorded &&
  decree215RequiredMattersRecorded d)

example : trustContractFormationSatisfied true true ⟨true, true, true, true, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : trustContractFormationSatisfied true true ⟨true, true, true, true, true, true, false, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide
example : trustContractFormationSatisfied true true ⟨true, true, true, true, true, false, false, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : trustContractFormationSatisfied true true ⟨true, true, true, true, true, true, true, true, true⟩ ⟨false, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide
example : trustContractFormationSatisfied false true ⟨true, true, true, true, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide

def twoOrMoreCollectiveInvestmentSchemesThreshold (collectiveInvestmentSchemeCount : Nat) : Bool :=
  decide (collectiveInvestmentSchemeCount ≥ 2)

example : twoOrMoreCollectiveInvestmentSchemesThreshold 2 = true := by decide
example : twoOrMoreCollectiveInvestmentSchemesThreshold 1 = false := by decide

structure Decree216TrusteeChangeFacts where
  entireTrustContractTransferredByBusinessTransferEtc : Bool
  partOfTrustContractTransferredToComplyWithArt184Para4Art246Para1EtcRelatedLegislation : Bool
  partialTransferUnavoidableForComplianceWithRelatedLegislation : Bool
  trusteeChangedByFscMeasuresUnderArt420Para3Items1And2 : Bool
  trusteeChangedByFscOrderUnderFinancialIndustryStructuralImprovementActArt10Para1Items6To8 : Bool
  assetsOfCollectiveInvestmentSchemesTransferredToAnotherMasterSchemeUnderDecree245Para5 : Bool
  numberOfCollectiveInvestmentSchemesWhoseAssetsWereTransferredAtLeastTwo : Bool
  trusteeOfThoseCollectiveInvestmentSchemesChangedDueToSuchAssetTransfer : Bool

def decree216TrusteeChangeExemption (f : Decree216TrusteeChangeFacts) : Bool :=
  f.entireTrustContractTransferredByBusinessTransferEtc ||
  (f.partOfTrustContractTransferredToComplyWithArt184Para4Art246Para1EtcRelatedLegislation &&
    f.partialTransferUnavoidableForComplianceWithRelatedLegislation) ||
  f.trusteeChangedByFscMeasuresUnderArt420Para3Items1And2 ||
  f.trusteeChangedByFscOrderUnderFinancialIndustryStructuralImprovementActArt10Para1Items6To8 ||
  (f.assetsOfCollectiveInvestmentSchemesTransferredToAnotherMasterSchemeUnderDecree245Para5 && f.numberOfCollectiveInvestmentSchemesWhoseAssetsWereTransferredAtLeastTwo &&
    f.trusteeOfThoseCollectiveInvestmentSchemesChangedDueToSuchAssetTransfer)

example : decree216TrusteeChangeExemption ⟨true, false, false, false, false, false, false, false⟩ = true := by decide
example : decree216TrusteeChangeExemption ⟨false, true, false, false, false, false, false, false⟩ = false := by decide
example : decree216TrusteeChangeExemption ⟨false, true, true, false, false, false, false, false⟩ = true := by decide
example : decree216TrusteeChangeExemption ⟨false, false, false, false, false, true, true, true⟩ = true := by decide

example : decree216TrusteeChangeExemption ⟨false, false, false, false, false, true, false, true⟩ = false := by decide

structure Decree217ManagerChangeExceptionFacts where
  mergerSplitOrSplitMerger : Bool
  managerChangedByFscMeasuresUnderArt420Para3Items1And2 : Bool
  managerChangedByFscOrderUnderFinancialIndustryStructuralImprovementActArt10Para1Items6To8 : Bool

def decree217ManagerChangeException (f : Decree217ManagerChangeExceptionFacts) : Bool :=
  f.mergerSplitOrSplitMerger || f.managerChangedByFscMeasuresUnderArt420Para3Items1And2 ||
  f.managerChangedByFscOrderUnderFinancialIndustryStructuralImprovementActArt10Para1Items6To8

example : decree217ManagerChangeException ⟨false, true, false⟩ = true := by decide
example : decree217ManagerChangeException ⟨false, false, false⟩ = false := by decide

def closedEndInvestmentTrust (fixedExistencePeriod beneficiaryCertificateRedemptionCannotBeRequested : Bool) : Bool :=
  fixedExistencePeriod && beneficiaryCertificateRedemptionCannotBeRequested

example : closedEndInvestmentTrust true true = true := by decide
example : closedEndInvestmentTrust true false = false := by decide
example : closedEndInvestmentTrust false true = false := by decide

structure Decree217ChangeFacts where
  investmentTrustKindUnderArt229Changed : Bool
  conversionToOtherInvestmentTrustKindPlannedFromEstablishment : Bool
  plannedConversionStatedInTrustContract : Bool
  principalInvestmentTargetAssetsChanged : Bool
  investmentLimitForInvestmentTargetAssetsChanged : Bool
  changeCausedByInvestmentActUnderDecree80Para1Item3_2OutsideSubitems : Bool
  collectiveInvestmentManagerChanged : Bool
  investmentTrustChanged : Bool
  priorInvestmentTrustHadFixedExistencePeriod : Bool
  priorInvestmentTrustBeneficiaryCertificateRedemptionCouldNotBeRequested : Bool
  resultingInvestmentTrustHasFixedExistencePeriod : Bool
  resultingInvestmentTrustBeneficiaryCertificateRedemptionCannotBeRequested : Bool
  redemptionPaymentDateExtended : Bool
  otherFscNotifiedBeneficiaryProtectionMattersChanged : Bool
  noRiskOfHarmToBeneficiaryProtectionAndStableInvestmentTrustPropertyOperation : Bool
  caseNotifiedByFsc : Bool

def decree217AdditionalResolutionMatter (f : Decree217ChangeFacts) (e : Decree217ManagerChangeExceptionFacts) : Bool :=
  let alwaysIncluded := (f.collectiveInvestmentManagerChanged && !decree217ManagerChangeException e) ||
    f.redemptionPaymentDateExtended || f.otherFscNotifiedBeneficiaryProtectionMattersChanged
  alwaysIncluded ||
    (!(f.noRiskOfHarmToBeneficiaryProtectionAndStableInvestmentTrustPropertyOperation && f.caseNotifiedByFsc) &&
      ((f.investmentTrustKindUnderArt229Changed &&
        !(f.conversionToOtherInvestmentTrustKindPlannedFromEstablishment && f.plannedConversionStatedInTrustContract)) ||
        f.principalInvestmentTargetAssetsChanged ||
        (f.investmentLimitForInvestmentTargetAssetsChanged && f.changeCausedByInvestmentActUnderDecree80Para1Item3_2OutsideSubitems) ||
        (f.investmentTrustChanged &&
          !closedEndInvestmentTrust f.priorInvestmentTrustHadFixedExistencePeriod f.priorInvestmentTrustBeneficiaryCertificateRedemptionCouldNotBeRequested &&
          closedEndInvestmentTrust f.resultingInvestmentTrustHasFixedExistencePeriod f.resultingInvestmentTrustBeneficiaryCertificateRedemptionCannotBeRequested)))

example : decree217AdditionalResolutionMatter ⟨true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ = true := by decide
example : decree217AdditionalResolutionMatter ⟨true, true, true, false, false, false, false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ = false := by decide
example : decree217AdditionalResolutionMatter ⟨false, false, false, true, false, false, false, false, false, false, false, false, false, false, true, true⟩ ⟨false, false, false⟩ = false := by decide
example : decree217AdditionalResolutionMatter ⟨false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true⟩ ⟨false, false, false⟩ = true := by decide
example : decree217AdditionalResolutionMatter ⟨false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩ ⟨true, false, false⟩ = false := by decide
example : decree217AdditionalResolutionMatter ⟨false, false, false, false, true, true, false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ = true := by decide

example : decree217AdditionalResolutionMatter ⟨false, false, false, false, false, false, false, true, false, false, true, true, false, false, false, false⟩ ⟨false, false, false⟩ = true := by decide
example : decree217AdditionalResolutionMatter ⟨false, false, false, false, false, false, false, true, true, true, true, true, false, false, false, false⟩ ⟨false, false, false⟩ = false := by decide

structure ContractChangeFacts where
  managerEstablishedInvestmentTrust : Bool
  intendsToChangeTrustContract : Bool
  changeContractConcludedWithTrustee : Bool
  managerTrusteeEtcRemunerationOrOtherFeesIncreased : Bool
  trusteeChanged : Bool
  trusteeChangedDueToMergerSplitOrSplitMerger : Bool
  trustContractPeriodChanged : Bool
  periodChangeStatedInTrustContractAtInvestmentTrustEstablishment : Bool
  priorBeneficiaryMeetingResolutionUnderArt190Para5Main : Bool

def priorBeneficiaryMeetingResolutionRequired (f : ContractChangeFacts) (d216 : Decree216TrusteeChangeFacts) (d217 : Decree217ChangeFacts) (e : Decree217ManagerChangeExceptionFacts) : Bool :=
  f.managerEstablishedInvestmentTrust && f.intendsToChangeTrustContract &&
  (f.managerTrusteeEtcRemunerationOrOtherFeesIncreased ||
    (f.trusteeChanged && !(f.trusteeChangedDueToMergerSplitOrSplitMerger || decree216TrusteeChangeExemption d216)) ||
    (f.trustContractPeriodChanged && !f.periodChangeStatedInTrustContractAtInvestmentTrustEstablishment) ||
    decree217AdditionalResolutionMatter d217 e)

example : priorBeneficiaryMeetingResolutionRequired ⟨true, true, false, true, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ = true := by decide
example : priorBeneficiaryMeetingResolutionRequired ⟨true, true, false, false, true, true, false, false, false⟩ ⟨false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ = false := by decide
example : priorBeneficiaryMeetingResolutionRequired ⟨true, true, false, false, true, false, false, false, false⟩ ⟨true, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ = false := by decide
example : priorBeneficiaryMeetingResolutionRequired ⟨true, true, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false⟩ ⟨false, false, false⟩ = true := by decide

def trustContractChangeSatisfied (f : ContractChangeFacts) (d216 : Decree216TrusteeChangeFacts) (d217 : Decree217ChangeFacts) (e : Decree217ManagerChangeExceptionFacts) : Bool :=
  !(f.managerEstablishedInvestmentTrust && f.intendsToChangeTrustContract) ||
  (f.changeContractConcludedWithTrustee &&
  (!priorBeneficiaryMeetingResolutionRequired f d216 d217 e || f.priorBeneficiaryMeetingResolutionUnderArt190Para5Main))

example : trustContractChangeSatisfied ⟨true, true, true, true, false, false, false, false, true⟩ ⟨false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ = true := by decide
example : trustContractChangeSatisfied ⟨true, true, true, true, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ = false := by decide
example : trustContractChangeSatisfied ⟨false, true, true, true, false, false, false, false, true⟩ ⟨false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false⟩ = true := by decide

structure ContractChangeDisclosureFacts where
  managerEstablishedInvestmentTrust : Bool
  trustContractChangedUnderPara2 : Bool
  disclosedViaInternetHomepageEtc : Bool
  trustContractChangedUnderPara2Latter : Bool
  changeNotifiedToBeneficiaries : Bool

def trustContractChangeDisclosureSatisfied (f : ContractChangeDisclosureFacts) : Bool :=
  !(f.managerEstablishedInvestmentTrust && (f.trustContractChangedUnderPara2 || f.trustContractChangedUnderPara2Latter)) ||
  (f.disclosedViaInternetHomepageEtc &&
  (!f.trustContractChangedUnderPara2Latter || f.changeNotifiedToBeneficiaries))

example : trustContractChangeDisclosureSatisfied ⟨true, true, true, true, true⟩ = true := by decide
example : trustContractChangeDisclosureSatisfied ⟨true, true, true, true, false⟩ = false := by decide
example : trustContractChangeDisclosureSatisfied ⟨true, true, true, false, false⟩ = true := by decide
example : trustContractChangeDisclosureSatisfied ⟨false, true, true, true, true⟩ = true := by decide

def trustPrincipalPaymentSatisfied (managerEstablishingInvestmentTrustUnderPara1IncludingAdditionalEstablishment fullPrincipalSpecifiedInRelevantTrustContractPaidInMoneyToTrustee : Bool) : Bool :=
  !managerEstablishingInvestmentTrustUnderPara1IncludingAdditionalEstablishment ||
  fullPrincipalSpecifiedInRelevantTrustContractPaidInMoneyToTrustee

example : trustPrincipalPaymentSatisfied true true = true := by decide
example : trustPrincipalPaymentSatisfied true false = false := by decide
example : trustPrincipalPaymentSatisfied false true = true := by decide

end KR.Act_010513.Art_188
