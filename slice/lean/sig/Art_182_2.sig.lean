import LawSlice.Basic

namespace KR.Act_010513.Art_182_2

structure AgreementFacts where
  memorandumBetweenKoreanAndForeignGovernments : Bool
  establishesCommonCrossSaleStandardsForFundSecurities : Bool
  memorandumNotifiedByFsc : Bool

-- nodes: KR:decree:010817:20261209#211_2-1
def crossSaleAgreement (f : AgreementFacts) : Bool :=
  BODY

structure RegistrationSubjectFacts where
  investmentTrustOrSilentPartnershipManagerOrInvestmentCompanyEtc : Bool
  intendsToSellFundSecuritiesInAgreementForeignCountry : Bool

-- nodes: KR:act:010513:20261209#182_2-1
def crossSaleRegistrationScope (f : RegistrationSubjectFacts) (agreement : AgreementFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211_2-2-1
def equityAtLeastMillionUsd (equityUsd : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211_2-2-2-2
def designatedPersonnelAtLeastOne (qualifiedDesignatedPersonnel : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211_2-2-3
def managedAssetsAtLeastFiveHundredMillionUsd (lastFiscalYearEndAssetsUsd : Nat) : Bool :=
  BODY

structure PersonnelFacts where
  representativeDirectorOrInsideDirectorOrEquivalentOfficerOfRelevantTrustOrSilentPartnershipFundManagerOrInvestmentCompanyEtcHasFinancialServicesExperience : Bool
  atLeastOneOfficerOrInvestmentManagementPersonnelWithFinancialServicesExperienceDesignatedWithCrossSaleFundInvestmentDecisionAuthorityOrSupervisoryResponsibility : Bool
  meetsFscNotifiedOfficerAndManagementPersonnelNumberAndExperienceStandards : Bool

-- nodes: KR:decree:010817:20261209#211_2-2-2 KR:decree:010817:20261209#211_2-2-2-1 KR:decree:010817:20261209#211_2-2-2-2
def personnelRequirements (f : PersonnelFacts) : Bool :=
  BODY

structure OperatorFacts where
  isManagerOfTrustOrSilentPartnershipOrInvestmentCompanyEtcOperatingCrossSaleFund : Bool
  equityAtLeastMillionUsd : Bool
  equityMeetsFscNotifiedAmount : Bool
  lastFiscalYearEndManagedAssetsAtLeastFiveHundredMillionUsdCalculatedByFscMethod : Bool
  meetsFscNotifiedOrganizationAndEstablishmentAndOperationStandards : Bool

-- nodes: KR:decree:010817:20261209#211_2-2-1
def equityRequirements (f : OperatorFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211_2-2 KR:decree:010817:20261209#211_2-2-1 KR:decree:010817:20261209#211_2-2-2 KR:decree:010817:20261209#211_2-2-3
def decreeOperatorRequirements (f : OperatorFacts) (p : PersonnelFacts) : Bool :=
  BODY

structure GoldCertificateFacts where
  issuerIsCorporationConductingBankingInKoreaOrForeignCountry : Bool
  documentsDutyToProvideSpecifiedGoldAtCertificateHolderDirection : Bool

-- nodes: KR:decree:010817:20261209#211_2-3-1-4
def goldCertificate (f : GoldCertificateFacts) : Bool :=
  BODY

structure AssetOrMethodFacts where
  currency : Bool
  deposit : Bool
  security : Bool
  goldCertificate : GoldCertificateFacts
  shortTermFinancialProductNotifiedByFsc : Bool
  otherFinancialProductNotifiedByFscConsideringAgreement : Bool
  derivativeTrading : Bool
  securitiesLending : Bool

-- nodes: KR:decree:010817:20261209#211_2-3-1 KR:decree:010817:20261209#211_2-3-1-1 KR:decree:010817:20261209#211_2-3-1-2 KR:decree:010817:20261209#211_2-3-1-3 KR:decree:010817:20261209#211_2-3-1-4
def permittedAssetOrMethod (f : AssetOrMethodFacts) : Bool :=
  BODY

structure FundRequirementsFacts where
  allFundPropertyManagedUsingPermittedAssetsOrMethods : Bool
  custodianAndAdministratorOfCrossSaleFundPropertyMeetsFscNotifiedEligibility : Bool
  meetsOtherFscNotifiedInvestorProtectionRequirements : Bool

-- nodes: KR:decree:010817:20261209#211_2-3 KR:decree:010817:20261209#211_2-3-1
def decreeFundRequirements (f : FundRequirementsFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182_2-2 KR:act:010513:20261209#182_2-2-1 KR:act:010513:20261209#182_2-2-2 KR:act:010513:20261209#182_2-2-3
def crossSaleRegistrationRequirements (registeredUnderArticle182Para1 : Bool) (operator : OperatorFacts) (personnel : PersonnelFacts) (fund : FundRequirementsFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182_2-1 KR:act:010513:20261209#182_2-2
def crossSaleRegistrationEligible (subject : RegistrationSubjectFacts) (agreement : AgreementFacts) (registeredUnderArticle182Para1 : Bool) (operator : OperatorFacts) (personnel : PersonnelFacts) (fund : FundRequirementsFacts) : Bool :=
  BODY

structure ChangeExceptionFacts where
  changesRegisteredMatterDueToActAndDecreeRevisionOrFscOrder : Bool
  changesMinorRegisteredMatterNotifiedByFsc : Bool

-- nodes: KR:decree:010817:20261209#211_2-4
def decreeChangeException (f : ChangeExceptionFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182_2-3
def withinTwoWeeks (elapsedWeeksRoundedUp : Nat) : Bool :=
  BODY

structure ChangeRegistrationFacts where
  investmentTrustOrSilentPartnershipManagerOrInvestmentCompanyEtc : Bool
  mattersRegisteredUnderPara1Changed : Bool
  noRiskOfHarmingInvestorProtection : Bool
  changedContentsRegisteredWithFsc : Bool
  registeredWithinTwoWeeks : Bool

-- nodes: KR:act:010513:20261209#182_2-3
def changeRegistrationRequired (f : ChangeRegistrationFacts) (e : ChangeExceptionFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182_2-3
def changeRegistrationDutySatisfied (f : ChangeRegistrationFacts) (e : ChangeExceptionFacts) : Bool :=
  BODY

structure ApplicationProcedureFacts where
  crossSaleFundRegistrationWithFscUnderPara1 : Bool
  crossSaleFundChangeRegistrationWithFscUnderPara3 : Bool
  article211InitialRegistrationApplicationMethodAndProcedureSatisfied : Bool
  article211ChangeRegistrationApplicationMethodAndProcedureSatisfied : Bool
  article182Para3Through7AsAppliedToCrossSaleFundRegistrationAndChangeRegistrationSatisfied : Bool

-- nodes: KR:decree:010817:20261209#211_2-5
def decreeApplicationProcedureSatisfied (f : ApplicationProcedureFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182_2-4
def crossSaleProcedureSatisfied (f : ApplicationProcedureFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211_2-6
def uniqueRegistrationNumberDutySatisfied (fscRegistersCrossSaleFundUnderPara1 assignsUniqueNumberToFund : Bool) : Bool :=
  BODY

end KR.Act_010513.Art_182_2
