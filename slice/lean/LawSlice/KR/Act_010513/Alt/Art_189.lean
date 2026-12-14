-- 나 쪽(Gemini 4 Neon, 웹 high)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 3묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_189

namespace KR.Act_010513.Art_189.Alt

open LawSlice
open KR.Act_010513.Art_189

def beneficiaryCertificateIssuanceByEqualDivisionSatisfied (managerEstablishedInvestmentTrust beneficiaryRightsOfInvestmentTrustEquallyDivided beneficiaryCertificatesIssued : Bool) : Bool :=
  if managerEstablishedInvestmentTrust then
    beneficiaryRightsOfInvestmentTrustEquallyDivided && beneficiaryCertificatesIssued
  else
    true

def beneficiaryProportionalEqualRightsSatisfied (beneficiary rightsEqualAccordingToNumberOfBeneficiaryCertificateUnitsForTrustPrincipalRepaymentAndProfitDistributionEtc : Bool) : Bool :=
  if beneficiary then
    rightsEqualAccordingToNumberOfBeneficiaryCertificateUnitsForTrustPrincipalRepaymentAndProfitDistributionEtc
  else
    true

def electronicBeneficiaryRightsIssuanceSatisfied (f : ElectronicIssuanceFacts) : Bool :=
  if f.managerEstablishedInvestmentTrust && f.fullTrustPrincipalSpecifiedInTrustContractPaid then
    f.confirmationObtainedFromTrustee &&
      f.investmentTrustBeneficiaryRightsIssuedByElectronicRegistrationUnderElectronicRegistrationAct
  else
    true

def beneficiaryCertificateFormSatisfied (noParValue registeredInName : Bool) : Bool :=
  noParValue && registeredInName

def beneficiaryCertificateRegistrationMattersSatisfied (f : ElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct) : Bool :=
  f.managerAndTrusteeTradeNamesRegisteredOrRecorded &&
  f.beneficiaryNameOrDesignationRegisteredOrRecorded &&
  f.trustPrincipalValueAndTotalBeneficiaryCertificateUnitsAtTrustContractConclusionRegisteredOrRecorded &&
  f.beneficiaryCertificateIssuanceDateRegisteredOrRecorded

def decree218RepresentativeConfirmationProcedureSatisfied (f : Decree218RepresentativeConfirmationFacts) : Bool :=
  f.establishingManagerRepresentativeDirectorOrRepresentativeExecutiveOfficerIfExecutiveOfficerCompanyVerifiedWhetherItemsRegisteredOrRecordedAtElectronicRegistrationInstitutionMatchActualBeneficiaryCertificateIssuanceDetails &&
  f.trusteeKeepingAndManagingThatInvestmentTrustPropertyRepresentativeDirectorOrRepresentativeExecutiveOfficerIfExecutiveOfficerCompanyVerifiedWhetherItemsRegisteredOrRecordedAtElectronicRegistrationInstitutionMatchActualBeneficiaryCertificateIssuanceDetails &&
  f.bothRepresentativesNotifiedEstablishingManagerOfVerificationResultsThroughElectronicRegistrationInstitutionAfterVerification

def beneficiaryCertificateRegistrationAndConfirmationSatisfied (managerEstablishedInvestmentTrust issuingBeneficiaryCertificatesUnderPara3 confirmationObtainedFromRepresentativesOfManagerAndTrusteeKeepingAndManagingThatInvestmentTrustProperty : Bool) (f : ElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct) (c : Decree218RepresentativeConfirmationFacts) : Bool :=
  if managerEstablishedInvestmentTrust && issuingBeneficiaryCertificatesUnderPara3 then
    beneficiaryCertificateRegistrationMattersSatisfied f &&
    confirmationObtainedFromRepresentativesOfManagerAndTrusteeKeepingAndManagingThatInvestmentTrustProperty &&
    decree218RepresentativeConfirmationProcedureSatisfied c
  else
    true

def beneficiaryRegisterPreparationEntrustmentSatisfied (managerEstablishedInvestmentTrust beneficiaryRegisterPreparationWorkEntrustedToElectronicRegistrationInstitutionUnderElectronicRegistrationActArt2Item6 : Bool) : Bool :=
  if managerEstablishedInvestmentTrust then
    beneficiaryRegisterPreparationWorkEntrustedToElectronicRegistrationInstitutionUnderElectronicRegistrationActArt2Item6
  else
    true

def beneficiaryRegisterPreparationAndKeepingSatisfied (f : BeneficiaryRegisterFacts) : Bool :=
  if f.electronicRegistrationInstitutionReceivedEntrustmentUnderPara6 then
    f.beneficiaryAddressAndNameRecorded &&
    f.beneficiaryCertificateUnitsOwnedByBeneficiaryRecorded &&
    f.beneficiaryRegisterPreparedAndKept
  else
    true

def decree219OtherPermittedProvision (providedUnderFinancialRealNameTransactionAndConfidentialityActArt4Para1Proviso : Bool) : Bool :=
  providedUnderFinancialRealNameTransactionAndConfidentialityActArt4Para1Proviso

def beneficiaryRegisterInformationProvisionSatisfied (f : BeneficiaryRegisterInformationProvisionFacts) : Bool :=
  if f.electronicRegistrationInstitution then
    if f.informationConcerningPara7ItemsProvidedToOtherPersons then
      f.providedToCollectiveInvestmentManagerForHoldingBeneficiaryMeeting ||
      Alt.decree219OtherPermittedProvision f.providedUnderFinancialRealNameTransactionAndConfidentialityActArt4Para1Proviso
    else
      true
  else
    true

end KR.Act_010513.Art_189.Alt
