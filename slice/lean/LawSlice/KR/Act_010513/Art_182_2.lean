/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=182_2 block_sha256=21616b3763f15c83a6cedfa1d2e607cdf263b323241679ae6925d19c5ec90399
@source law_id=010817 mst=292487 ef_yd=20261209 article=211_2 block_sha256=b2456fb084d8959fb5043989b51d9c261958b052eb9dd421774efd0019c80279
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_182_2

structure AgreementFacts where
  memorandumBetweenKoreanAndForeignGovernments : Bool
  establishesCommonCrossSaleStandardsForFundSecurities : Bool
  memorandumNotifiedByFsc : Bool

def crossSaleAgreement (f : AgreementFacts) : Bool :=
  f.memorandumBetweenKoreanAndForeignGovernments &&
  f.establishesCommonCrossSaleStandardsForFundSecurities && f.memorandumNotifiedByFsc
example : crossSaleAgreement ⟨true, true, true⟩ = true := by decide
example : crossSaleAgreement ⟨true, true, false⟩ = false := by decide

structure RegistrationSubjectFacts where
  investmentTrustOrSilentPartnershipManagerOrInvestmentCompanyEtc : Bool
  intendsToSellFundSecuritiesInAgreementForeignCountry : Bool

def crossSaleRegistrationScope (f : RegistrationSubjectFacts) (agreement : AgreementFacts) : Bool :=
  f.investmentTrustOrSilentPartnershipManagerOrInvestmentCompanyEtc &&
  f.intendsToSellFundSecuritiesInAgreementForeignCountry && crossSaleAgreement agreement
example : crossSaleRegistrationScope ⟨true, true⟩ ⟨true, true, true⟩ = true := by decide
example : crossSaleRegistrationScope ⟨true, true⟩ ⟨true, false, true⟩ = false := by decide
example : crossSaleRegistrationScope ⟨false, true⟩ ⟨true, true, true⟩ = false := by decide

def equityAtLeastMillionUsd (equityUsd : Nat) : Bool :=
  decide (1000000 ≤ equityUsd)
example : equityAtLeastMillionUsd 1000000 = true := by decide
example : equityAtLeastMillionUsd 999999 = false := by decide

def designatedPersonnelAtLeastOne (qualifiedDesignatedPersonnel : Nat) : Bool :=
  decide (1 ≤ qualifiedDesignatedPersonnel)
example : designatedPersonnelAtLeastOne 1 = true := by decide
example : designatedPersonnelAtLeastOne 0 = false := by decide

def managedAssetsAtLeastFiveHundredMillionUsd (lastFiscalYearEndAssetsUsd : Nat) : Bool :=
  decide (500000000 ≤ lastFiscalYearEndAssetsUsd)
example : managedAssetsAtLeastFiveHundredMillionUsd 500000000 = true := by decide
example : managedAssetsAtLeastFiveHundredMillionUsd 499999999 = false := by decide

structure PersonnelFacts where
  representativeDirectorOrInsideDirectorOrEquivalentOfficerOfRelevantTrustOrSilentPartnershipFundManagerOrInvestmentCompanyEtcHasFinancialServicesExperience : Bool
  atLeastOneOfficerOrInvestmentManagementPersonnelWithFinancialServicesExperienceDesignatedWithCrossSaleFundInvestmentDecisionAuthorityOrSupervisoryResponsibility : Bool
  meetsFscNotifiedOfficerAndManagementPersonnelNumberAndExperienceStandards : Bool

def personnelRequirements (f : PersonnelFacts) : Bool :=
  f.representativeDirectorOrInsideDirectorOrEquivalentOfficerOfRelevantTrustOrSilentPartnershipFundManagerOrInvestmentCompanyEtcHasFinancialServicesExperience &&
  f.atLeastOneOfficerOrInvestmentManagementPersonnelWithFinancialServicesExperienceDesignatedWithCrossSaleFundInvestmentDecisionAuthorityOrSupervisoryResponsibility &&
  f.meetsFscNotifiedOfficerAndManagementPersonnelNumberAndExperienceStandards
example : personnelRequirements ⟨true, true, true⟩ = true := by decide
example : personnelRequirements ⟨true, false, true⟩ = false := by decide
example : personnelRequirements ⟨true, true, false⟩ = false := by decide

structure OperatorFacts where
  isManagerOfTrustOrSilentPartnershipOrInvestmentCompanyEtcOperatingCrossSaleFund : Bool
  equityAtLeastMillionUsd : Bool
  equityMeetsFscNotifiedAmount : Bool
  lastFiscalYearEndManagedAssetsAtLeastFiveHundredMillionUsdCalculatedByFscMethod : Bool
  meetsFscNotifiedOrganizationAndEstablishmentAndOperationStandards : Bool

def equityRequirements (f : OperatorFacts) : Bool :=
  f.equityAtLeastMillionUsd && f.equityMeetsFscNotifiedAmount
example : equityRequirements ⟨true, true, true, true, true⟩ = true := by decide
example : equityRequirements ⟨true, true, false, true, true⟩ = false := by decide

def decreeOperatorRequirements (f : OperatorFacts) (p : PersonnelFacts) : Bool :=
  f.isManagerOfTrustOrSilentPartnershipOrInvestmentCompanyEtcOperatingCrossSaleFund &&
  equityRequirements f && personnelRequirements p &&
  f.lastFiscalYearEndManagedAssetsAtLeastFiveHundredMillionUsdCalculatedByFscMethod &&
  f.meetsFscNotifiedOrganizationAndEstablishmentAndOperationStandards
example : decreeOperatorRequirements ⟨true, true, true, true, true⟩ ⟨true, true, true⟩ = true := by decide
example : decreeOperatorRequirements ⟨true, true, true, false, true⟩ ⟨true, true, true⟩ = false := by decide
example : decreeOperatorRequirements ⟨true, true, true, true, false⟩ ⟨true, true, true⟩ = false := by decide

structure GoldCertificateFacts where
  issuerIsCorporationConductingBankingInKoreaOrForeignCountry : Bool
  documentsDutyToProvideSpecifiedGoldAtCertificateHolderDirection : Bool

def goldCertificate (f : GoldCertificateFacts) : Bool :=
  f.issuerIsCorporationConductingBankingInKoreaOrForeignCountry &&
  f.documentsDutyToProvideSpecifiedGoldAtCertificateHolderDirection
example : goldCertificate ⟨true, true⟩ = true := by decide
example : goldCertificate ⟨true, false⟩ = false := by decide

structure AssetOrMethodFacts where
  currency : Bool
  deposit : Bool
  security : Bool
  goldCertificate : GoldCertificateFacts
  shortTermFinancialProductNotifiedByFsc : Bool
  otherFinancialProductNotifiedByFscConsideringAgreement : Bool
  derivativeTrading : Bool
  securitiesLending : Bool

def permittedAssetOrMethod (f : AssetOrMethodFacts) : Bool :=
  f.currency || f.deposit || f.security || goldCertificate f.goldCertificate ||
  f.shortTermFinancialProductNotifiedByFsc || f.otherFinancialProductNotifiedByFscConsideringAgreement ||
  f.derivativeTrading || f.securitiesLending
example : permittedAssetOrMethod ⟨true, false, false, ⟨false, false⟩, false, false, false, false⟩ = true := by decide
example : permittedAssetOrMethod ⟨false, false, false, ⟨false, false⟩, false, false, true, false⟩ = true := by decide
example : permittedAssetOrMethod ⟨false, false, false, ⟨false, false⟩, false, false, false, false⟩ = false := by decide

structure FundRequirementsFacts where
  allFundPropertyManagedUsingPermittedAssetsOrMethods : Bool
  custodianAndAdministratorOfCrossSaleFundPropertyMeetsFscNotifiedEligibility : Bool
  meetsOtherFscNotifiedInvestorProtectionRequirements : Bool

def decreeFundRequirements (f : FundRequirementsFacts) : Bool :=
  f.allFundPropertyManagedUsingPermittedAssetsOrMethods &&
  f.custodianAndAdministratorOfCrossSaleFundPropertyMeetsFscNotifiedEligibility &&
  f.meetsOtherFscNotifiedInvestorProtectionRequirements
example : decreeFundRequirements ⟨true, true, true⟩ = true := by decide
example : decreeFundRequirements ⟨true, false, true⟩ = false := by decide

def crossSaleRegistrationRequirements (registeredUnderArticle182Para1 : Bool) (operator : OperatorFacts) (personnel : PersonnelFacts) (fund : FundRequirementsFacts) : Bool :=
  registeredUnderArticle182Para1 && decreeOperatorRequirements operator personnel &&
  decreeFundRequirements fund
example : crossSaleRegistrationRequirements true ⟨true, true, true, true, true⟩ ⟨true, true, true⟩ ⟨true, true, true⟩ = true := by decide
example : crossSaleRegistrationRequirements false ⟨true, true, true, true, true⟩ ⟨true, true, true⟩ ⟨true, true, true⟩ = false := by decide
example : crossSaleRegistrationRequirements true ⟨true, true, true, true, true⟩ ⟨true, false, true⟩ ⟨true, true, true⟩ = false := by decide

def crossSaleRegistrationEligible (subject : RegistrationSubjectFacts) (agreement : AgreementFacts) (registeredUnderArticle182Para1 : Bool) (operator : OperatorFacts) (personnel : PersonnelFacts) (fund : FundRequirementsFacts) : Bool :=
  crossSaleRegistrationScope subject agreement &&
  crossSaleRegistrationRequirements registeredUnderArticle182Para1 operator personnel fund
example : crossSaleRegistrationEligible ⟨true, true⟩ ⟨true, true, true⟩ true ⟨true, true, true, true, true⟩ ⟨true, true, true⟩ ⟨true, true, true⟩ = true := by decide
example : crossSaleRegistrationEligible ⟨true, false⟩ ⟨true, true, true⟩ true ⟨true, true, true, true, true⟩ ⟨true, true, true⟩ ⟨true, true, true⟩ = false := by decide

structure ChangeExceptionFacts where
  changesRegisteredMatterDueToActAndDecreeRevisionOrFscOrder : Bool
  changesMinorRegisteredMatterNotifiedByFsc : Bool

def decreeChangeException (f : ChangeExceptionFacts) : Bool :=
  f.changesRegisteredMatterDueToActAndDecreeRevisionOrFscOrder ||
  f.changesMinorRegisteredMatterNotifiedByFsc
example : decreeChangeException ⟨true, false⟩ = true := by decide
example : decreeChangeException ⟨false, true⟩ = true := by decide
example : decreeChangeException ⟨false, false⟩ = false := by decide

def withinTwoWeeks (elapsedWeeksRoundedUp : Nat) : Bool :=
  decide (elapsedWeeksRoundedUp ≤ 2)
example : withinTwoWeeks 2 = true := by decide
example : withinTwoWeeks 3 = false := by decide

structure ChangeRegistrationFacts where
  investmentTrustOrSilentPartnershipManagerOrInvestmentCompanyEtc : Bool
  mattersRegisteredUnderPara1Changed : Bool
  noRiskOfHarmingInvestorProtection : Bool
  changedContentsRegisteredWithFsc : Bool
  registeredWithinTwoWeeks : Bool

def changeRegistrationRequired (f : ChangeRegistrationFacts) (e : ChangeExceptionFacts) : Bool :=
  f.investmentTrustOrSilentPartnershipManagerOrInvestmentCompanyEtc &&
  f.mattersRegisteredUnderPara1Changed &&
  !(f.noRiskOfHarmingInvestorProtection && decreeChangeException e)
example : changeRegistrationRequired ⟨true, true, false, false, false⟩ ⟨true, false⟩ = true := by decide
example : changeRegistrationRequired ⟨true, true, true, false, false⟩ ⟨true, false⟩ = false := by decide

def changeRegistrationDutySatisfied (f : ChangeRegistrationFacts) (e : ChangeExceptionFacts) : Bool :=
  !changeRegistrationRequired f e || (f.changedContentsRegisteredWithFsc && f.registeredWithinTwoWeeks)
example : changeRegistrationDutySatisfied ⟨true, true, false, true, true⟩ ⟨false, false⟩ = true := by decide
example : changeRegistrationDutySatisfied ⟨true, true, false, true, false⟩ ⟨false, false⟩ = false := by decide

structure ApplicationProcedureFacts where
  crossSaleFundRegistrationWithFscUnderPara1 : Bool
  crossSaleFundChangeRegistrationWithFscUnderPara3 : Bool
  article211InitialRegistrationApplicationMethodAndProcedureSatisfied : Bool
  article211ChangeRegistrationApplicationMethodAndProcedureSatisfied : Bool
  article182Para3Through7AsAppliedToCrossSaleFundRegistrationAndChangeRegistrationSatisfied : Bool

def decreeApplicationProcedureSatisfied (f : ApplicationProcedureFacts) : Bool :=
  (!f.crossSaleFundRegistrationWithFscUnderPara1 || f.article211InitialRegistrationApplicationMethodAndProcedureSatisfied) &&
  (!f.crossSaleFundChangeRegistrationWithFscUnderPara3 || f.article211ChangeRegistrationApplicationMethodAndProcedureSatisfied)
example : decreeApplicationProcedureSatisfied ⟨true, true, true, true, true⟩ = true := by decide
example : decreeApplicationProcedureSatisfied ⟨false, true, true, false, true⟩ = false := by decide

def crossSaleProcedureSatisfied (f : ApplicationProcedureFacts) : Bool :=
  (!(f.crossSaleFundRegistrationWithFscUnderPara1 || f.crossSaleFundChangeRegistrationWithFscUnderPara3) ||
    f.article182Para3Through7AsAppliedToCrossSaleFundRegistrationAndChangeRegistrationSatisfied) && decreeApplicationProcedureSatisfied f
example : crossSaleProcedureSatisfied ⟨true, false, true, false, true⟩ = true := by decide
example : crossSaleProcedureSatisfied ⟨true, false, true, false, false⟩ = false := by decide
example : crossSaleProcedureSatisfied ⟨false, true, true, false, true⟩ = false := by decide

def uniqueRegistrationNumberDutySatisfied (fscRegistersCrossSaleFundUnderPara1 assignsUniqueNumberToFund : Bool) : Bool :=
  !fscRegistersCrossSaleFundUnderPara1 || assignsUniqueNumberToFund
example : uniqueRegistrationNumberDutySatisfied true true = true := by decide
example : uniqueRegistrationNumberDutySatisfied true false = false := by decide

end KR.Act_010513.Art_182_2
