/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=189 block_sha256=a41be866272ed920f5426aa74742f338b447e56da5d3ffba6871694c8e5f2fbe
@source law_id=010817 mst=292487 ef_yd=20261209 article=218 block_sha256=edc58d0bfadd0116c3c79e1ee2a1896d9a4b119a2e9e114261e0f4f8f1f167ff
@source law_id=010817 mst=292487 ef_yd=20261209 article=219 block_sha256=ad9fa038efbf50671154c4e3fdac5c2bf4b53bc0a094df923eb75aca84433ed2
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_189

def beneficiaryCertificateIssuanceByEqualDivisionSatisfied (managerEstablishedInvestmentTrust beneficiaryRightsOfInvestmentTrustEquallyDivided beneficiaryCertificatesIssued : Bool) : Bool :=
  !managerEstablishedInvestmentTrust ||
  (beneficiaryRightsOfInvestmentTrustEquallyDivided && beneficiaryCertificatesIssued)

example : beneficiaryCertificateIssuanceByEqualDivisionSatisfied true true true = true := by decide
example : beneficiaryCertificateIssuanceByEqualDivisionSatisfied true false true = false := by decide
example : beneficiaryCertificateIssuanceByEqualDivisionSatisfied false true true = true := by decide

def beneficiaryProportionalEqualRightsSatisfied (beneficiary rightsEqualAccordingToNumberOfBeneficiaryCertificateUnitsForTrustPrincipalRepaymentAndProfitDistributionEtc : Bool) : Bool :=
  !beneficiary ||
  rightsEqualAccordingToNumberOfBeneficiaryCertificateUnitsForTrustPrincipalRepaymentAndProfitDistributionEtc

example : beneficiaryProportionalEqualRightsSatisfied true true = true := by decide
example : beneficiaryProportionalEqualRightsSatisfied true false = false := by decide
example : beneficiaryProportionalEqualRightsSatisfied false true = true := by decide

structure ElectronicIssuanceFacts where
  managerEstablishedInvestmentTrust : Bool
  fullTrustPrincipalSpecifiedInTrustContractPaid : Bool
  confirmationObtainedFromTrustee : Bool
  investmentTrustBeneficiaryRightsIssuedByElectronicRegistrationUnderElectronicRegistrationAct : Bool

def electronicBeneficiaryRightsIssuanceSatisfied (f : ElectronicIssuanceFacts) : Bool :=
  !(f.managerEstablishedInvestmentTrust && f.fullTrustPrincipalSpecifiedInTrustContractPaid) ||
  (f.confirmationObtainedFromTrustee && f.investmentTrustBeneficiaryRightsIssuedByElectronicRegistrationUnderElectronicRegistrationAct)

example : electronicBeneficiaryRightsIssuanceSatisfied ⟨true, true, true, true⟩ = true := by decide
example : electronicBeneficiaryRightsIssuanceSatisfied ⟨true, true, false, true⟩ = false := by decide
example : electronicBeneficiaryRightsIssuanceSatisfied ⟨true, false, true, true⟩ = true := by decide
example : electronicBeneficiaryRightsIssuanceSatisfied ⟨false, true, true, true⟩ = true := by decide

def beneficiaryCertificateFormSatisfied (noParValue registeredInName : Bool) : Bool :=
  noParValue && registeredInName

example : beneficiaryCertificateFormSatisfied true true = true := by decide
example : beneficiaryCertificateFormSatisfied true false = false := by decide

structure ElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct where
  managerAndTrusteeTradeNamesRegisteredOrRecorded : Bool
  beneficiaryNameOrDesignationRegisteredOrRecorded : Bool
  trustPrincipalValueAndTotalBeneficiaryCertificateUnitsAtTrustContractConclusionRegisteredOrRecorded : Bool
  beneficiaryCertificateIssuanceDateRegisteredOrRecorded : Bool

def beneficiaryCertificateRegistrationMattersSatisfied (f : ElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct) : Bool :=
  f.managerAndTrusteeTradeNamesRegisteredOrRecorded && f.beneficiaryNameOrDesignationRegisteredOrRecorded &&
  f.trustPrincipalValueAndTotalBeneficiaryCertificateUnitsAtTrustContractConclusionRegisteredOrRecorded &&
  f.beneficiaryCertificateIssuanceDateRegisteredOrRecorded

example : beneficiaryCertificateRegistrationMattersSatisfied ⟨true, true, true, true⟩ = true := by decide
example : beneficiaryCertificateRegistrationMattersSatisfied ⟨true, true, false, true⟩ = false := by decide

structure Decree218RepresentativeConfirmationFacts where
  establishingManagerRepresentativeDirectorOrRepresentativeExecutiveOfficerIfExecutiveOfficerCompanyVerifiedWhetherItemsRegisteredOrRecordedAtElectronicRegistrationInstitutionMatchActualBeneficiaryCertificateIssuanceDetails : Bool
  trusteeKeepingAndManagingThatInvestmentTrustPropertyRepresentativeDirectorOrRepresentativeExecutiveOfficerIfExecutiveOfficerCompanyVerifiedWhetherItemsRegisteredOrRecordedAtElectronicRegistrationInstitutionMatchActualBeneficiaryCertificateIssuanceDetails : Bool
  bothRepresentativesNotifiedEstablishingManagerOfVerificationResultsThroughElectronicRegistrationInstitutionAfterVerification : Bool

def decree218RepresentativeConfirmationProcedureSatisfied (f : Decree218RepresentativeConfirmationFacts) : Bool :=
  f.establishingManagerRepresentativeDirectorOrRepresentativeExecutiveOfficerIfExecutiveOfficerCompanyVerifiedWhetherItemsRegisteredOrRecordedAtElectronicRegistrationInstitutionMatchActualBeneficiaryCertificateIssuanceDetails &&
  f.trusteeKeepingAndManagingThatInvestmentTrustPropertyRepresentativeDirectorOrRepresentativeExecutiveOfficerIfExecutiveOfficerCompanyVerifiedWhetherItemsRegisteredOrRecordedAtElectronicRegistrationInstitutionMatchActualBeneficiaryCertificateIssuanceDetails &&
  f.bothRepresentativesNotifiedEstablishingManagerOfVerificationResultsThroughElectronicRegistrationInstitutionAfterVerification

example : decree218RepresentativeConfirmationProcedureSatisfied ⟨true, true, true⟩ = true := by decide
example : decree218RepresentativeConfirmationProcedureSatisfied ⟨true, false, true⟩ = false := by decide
example : decree218RepresentativeConfirmationProcedureSatisfied ⟨true, true, false⟩ = false := by decide

def beneficiaryCertificateRegistrationAndConfirmationSatisfied (managerEstablishedInvestmentTrust issuingBeneficiaryCertificatesUnderPara3 confirmationObtainedFromRepresentativesOfManagerAndTrusteeKeepingAndManagingThatInvestmentTrustProperty : Bool) (f : ElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct) (c : Decree218RepresentativeConfirmationFacts) : Bool :=
  !(managerEstablishedInvestmentTrust && issuingBeneficiaryCertificatesUnderPara3) ||
  (beneficiaryCertificateRegistrationMattersSatisfied f &&
  confirmationObtainedFromRepresentativesOfManagerAndTrusteeKeepingAndManagingThatInvestmentTrustProperty &&
  decree218RepresentativeConfirmationProcedureSatisfied c)

example : beneficiaryCertificateRegistrationAndConfirmationSatisfied true true true ⟨true, true, true, true⟩ ⟨true, true, true⟩ = true := by decide
example : beneficiaryCertificateRegistrationAndConfirmationSatisfied true true true ⟨true, true, true, true⟩ ⟨true, true, false⟩ = false := by decide
example : beneficiaryCertificateRegistrationAndConfirmationSatisfied true true false ⟨true, true, true, true⟩ ⟨true, true, true⟩ = false := by decide
example : beneficiaryCertificateRegistrationAndConfirmationSatisfied false true true ⟨true, true, true, true⟩ ⟨true, true, true⟩ = true := by decide

def beneficiaryRegisterPreparationEntrustmentSatisfied (managerEstablishedInvestmentTrust beneficiaryRegisterPreparationWorkEntrustedToElectronicRegistrationInstitutionUnderElectronicRegistrationActArt2Item6 : Bool) : Bool :=
  !managerEstablishedInvestmentTrust ||
  beneficiaryRegisterPreparationWorkEntrustedToElectronicRegistrationInstitutionUnderElectronicRegistrationActArt2Item6

example : beneficiaryRegisterPreparationEntrustmentSatisfied true true = true := by decide
example : beneficiaryRegisterPreparationEntrustmentSatisfied true false = false := by decide
example : beneficiaryRegisterPreparationEntrustmentSatisfied false true = true := by decide

structure BeneficiaryRegisterFacts where
  electronicRegistrationInstitutionReceivedEntrustmentUnderPara6 : Bool
  beneficiaryAddressAndNameRecorded : Bool
  beneficiaryCertificateUnitsOwnedByBeneficiaryRecorded : Bool
  beneficiaryRegisterPreparedAndKept : Bool

def beneficiaryRegisterPreparationAndKeepingSatisfied (f : BeneficiaryRegisterFacts) : Bool :=
  !f.electronicRegistrationInstitutionReceivedEntrustmentUnderPara6 ||
  (f.beneficiaryAddressAndNameRecorded &&
  f.beneficiaryCertificateUnitsOwnedByBeneficiaryRecorded && f.beneficiaryRegisterPreparedAndKept)

example : beneficiaryRegisterPreparationAndKeepingSatisfied ⟨true, true, true, true⟩ = true := by decide
example : beneficiaryRegisterPreparationAndKeepingSatisfied ⟨true, true, false, true⟩ = false := by decide
example : beneficiaryRegisterPreparationAndKeepingSatisfied ⟨false, true, true, true⟩ = true := by decide

def decree219OtherPermittedProvision (providedUnderFinancialRealNameTransactionAndConfidentialityActArt4Para1Proviso : Bool) : Bool :=
  providedUnderFinancialRealNameTransactionAndConfidentialityActArt4Para1Proviso

example : decree219OtherPermittedProvision true = true := by decide
example : decree219OtherPermittedProvision false = false := by decide

structure BeneficiaryRegisterInformationProvisionFacts where
  electronicRegistrationInstitution : Bool
  informationConcerningPara7ItemsProvidedToOtherPersons : Bool
  providedToCollectiveInvestmentManagerForHoldingBeneficiaryMeeting : Bool
  providedUnderFinancialRealNameTransactionAndConfidentialityActArt4Para1Proviso : Bool

def beneficiaryRegisterInformationProvisionSatisfied (f : BeneficiaryRegisterInformationProvisionFacts) : Bool :=
  !f.electronicRegistrationInstitution ||
  (!f.informationConcerningPara7ItemsProvidedToOtherPersons ||
    f.providedToCollectiveInvestmentManagerForHoldingBeneficiaryMeeting ||
    decree219OtherPermittedProvision f.providedUnderFinancialRealNameTransactionAndConfidentialityActArt4Para1Proviso)

example : beneficiaryRegisterInformationProvisionSatisfied ⟨true, true, true, false⟩ = true := by decide
example : beneficiaryRegisterInformationProvisionSatisfied ⟨true, true, false, false⟩ = false := by decide
example : beneficiaryRegisterInformationProvisionSatisfied ⟨true, false, false, false⟩ = true := by decide
example : beneficiaryRegisterInformationProvisionSatisfied ⟨true, true, false, true⟩ = true := by decide
example : beneficiaryRegisterInformationProvisionSatisfied ⟨false, true, true, false⟩ = true := by decide

end KR.Act_010513.Art_189
