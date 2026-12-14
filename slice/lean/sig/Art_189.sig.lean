import LawSlice.Basic

namespace KR.Act_010513.Art_189

-- nodes: KR:act:010513:20261209#189-1
def beneficiaryCertificateIssuanceByEqualDivisionSatisfied (managerEstablishedInvestmentTrust beneficiaryRightsOfInvestmentTrustEquallyDivided beneficiaryCertificatesIssued : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#189-2
def beneficiaryProportionalEqualRightsSatisfied (beneficiary rightsEqualAccordingToNumberOfBeneficiaryCertificateUnitsForTrustPrincipalRepaymentAndProfitDistributionEtc : Bool) : Bool :=
  BODY

structure ElectronicIssuanceFacts where
  managerEstablishedInvestmentTrust : Bool
  fullTrustPrincipalSpecifiedInTrustContractPaid : Bool
  confirmationObtainedFromTrustee : Bool
  investmentTrustBeneficiaryRightsIssuedByElectronicRegistrationUnderElectronicRegistrationAct : Bool

-- nodes: KR:act:010513:20261209#189-3
def electronicBeneficiaryRightsIssuanceSatisfied (f : ElectronicIssuanceFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#189-4
def beneficiaryCertificateFormSatisfied (noParValue registeredInName : Bool) : Bool :=
  BODY

structure ElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct where
  managerAndTrusteeTradeNamesRegisteredOrRecorded : Bool
  beneficiaryNameOrDesignationRegisteredOrRecorded : Bool
  trustPrincipalValueAndTotalBeneficiaryCertificateUnitsAtTrustContractConclusionRegisteredOrRecorded : Bool
  beneficiaryCertificateIssuanceDateRegisteredOrRecorded : Bool

-- nodes: KR:act:010513:20261209#189-5 KR:act:010513:20261209#189-5-1 KR:act:010513:20261209#189-5-2 KR:act:010513:20261209#189-5-3 KR:act:010513:20261209#189-5-4
def beneficiaryCertificateRegistrationMattersSatisfied (f : ElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct) : Bool :=
  BODY

structure Decree218RepresentativeConfirmationFacts where
  establishingManagerRepresentativeDirectorOrRepresentativeExecutiveOfficerIfExecutiveOfficerCompanyVerifiedWhetherItemsRegisteredOrRecordedAtElectronicRegistrationInstitutionMatchActualBeneficiaryCertificateIssuanceDetails : Bool
  trusteeKeepingAndManagingThatInvestmentTrustPropertyRepresentativeDirectorOrRepresentativeExecutiveOfficerIfExecutiveOfficerCompanyVerifiedWhetherItemsRegisteredOrRecordedAtElectronicRegistrationInstitutionMatchActualBeneficiaryCertificateIssuanceDetails : Bool
  bothRepresentativesNotifiedEstablishingManagerOfVerificationResultsThroughElectronicRegistrationInstitutionAfterVerification : Bool

-- nodes: KR:decree:010817:20261209#218-0
def decree218RepresentativeConfirmationProcedureSatisfied (f : Decree218RepresentativeConfirmationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#189-5
def beneficiaryCertificateRegistrationAndConfirmationSatisfied (managerEstablishedInvestmentTrust issuingBeneficiaryCertificatesUnderPara3 confirmationObtainedFromRepresentativesOfManagerAndTrusteeKeepingAndManagingThatInvestmentTrustProperty : Bool) (f : ElectronicRegistrationOrRecordFactsUnderElectronicRegistrationAct) (c : Decree218RepresentativeConfirmationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#189-6
def beneficiaryRegisterPreparationEntrustmentSatisfied (managerEstablishedInvestmentTrust beneficiaryRegisterPreparationWorkEntrustedToElectronicRegistrationInstitutionUnderElectronicRegistrationActArt2Item6 : Bool) : Bool :=
  BODY

structure BeneficiaryRegisterFacts where
  electronicRegistrationInstitutionReceivedEntrustmentUnderPara6 : Bool
  beneficiaryAddressAndNameRecorded : Bool
  beneficiaryCertificateUnitsOwnedByBeneficiaryRecorded : Bool
  beneficiaryRegisterPreparedAndKept : Bool

-- nodes: KR:act:010513:20261209#189-7 KR:act:010513:20261209#189-7-1 KR:act:010513:20261209#189-7-2
def beneficiaryRegisterPreparationAndKeepingSatisfied (f : BeneficiaryRegisterFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#219-0
def decree219OtherPermittedProvision (providedUnderFinancialRealNameTransactionAndConfidentialityActArt4Para1Proviso : Bool) : Bool :=
  BODY

structure BeneficiaryRegisterInformationProvisionFacts where
  electronicRegistrationInstitution : Bool
  informationConcerningPara7ItemsProvidedToOtherPersons : Bool
  providedToCollectiveInvestmentManagerForHoldingBeneficiaryMeeting : Bool
  providedUnderFinancialRealNameTransactionAndConfidentialityActArt4Para1Proviso : Bool

-- nodes: KR:act:010513:20261209#189-8
def beneficiaryRegisterInformationProvisionSatisfied (f : BeneficiaryRegisterInformationProvisionFacts) : Bool :=
  BODY

end KR.Act_010513.Art_189
