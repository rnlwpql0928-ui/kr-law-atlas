-- 나 쪽(Gemini 4 Neon, AIS 4묶음·웹 1묶음(p5))이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 5묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_182_2

namespace KR.Act_010513.Art_182_2.Alt

open LawSlice
open KR.Act_010513.Art_182_2

def crossSaleAgreement (f : AgreementFacts) : Bool :=
  f.memorandumBetweenKoreanAndForeignGovernments &&
  f.establishesCommonCrossSaleStandardsForFundSecurities &&
  f.memorandumNotifiedByFsc

def crossSaleRegistrationScope (f : RegistrationSubjectFacts) (agreement : AgreementFacts) : Bool :=
  f.investmentTrustOrSilentPartnershipManagerOrInvestmentCompanyEtc &&
  f.intendsToSellFundSecuritiesInAgreementForeignCountry &&
  crossSaleAgreement agreement

def equityAtLeastMillionUsd (equityUsd : Nat) : Bool :=
  decide (1000000 ≤ equityUsd)

def designatedPersonnelAtLeastOne (qualifiedDesignatedPersonnel : Nat) : Bool :=
  decide (1 ≤ qualifiedDesignatedPersonnel)

def managedAssetsAtLeastFiveHundredMillionUsd (lastFiscalYearEndAssetsUsd : Nat) : Bool :=
  decide (500000000 <= lastFiscalYearEndAssetsUsd)

def personnelRequirements (f : PersonnelFacts) : Bool :=
  f.representativeDirectorOrInsideDirectorOrEquivalentOfficerOfRelevantTrustOrSilentPartnershipFundManagerOrInvestmentCompanyEtcHasFinancialServicesExperience &&
  f.atLeastOneOfficerOrInvestmentManagementPersonnelWithFinancialServicesExperienceDesignatedWithCrossSaleFundInvestmentDecisionAuthorityOrSupervisoryResponsibility &&
  f.meetsFscNotifiedOfficerAndManagementPersonnelNumberAndExperienceStandards

def equityRequirements (f : OperatorFacts) : Bool :=
  f.equityAtLeastMillionUsd &&
  f.equityMeetsFscNotifiedAmount

def decreeOperatorRequirements (f : OperatorFacts) (p : PersonnelFacts) : Bool :=
  equityRequirements f &&
  personnelRequirements p &&
  f.lastFiscalYearEndManagedAssetsAtLeastFiveHundredMillionUsdCalculatedByFscMethod &&
  f.meetsFscNotifiedOrganizationAndEstablishmentAndOperationStandards

def goldCertificate (f : GoldCertificateFacts) : Bool :=
  f.issuerIsCorporationConductingBankingInKoreaOrForeignCountry &&
  f.documentsDutyToProvideSpecifiedGoldAtCertificateHolderDirection

def permittedAssetOrMethod (f : AssetOrMethodFacts) : Bool :=
  f.currency ||
  f.deposit ||
  f.security ||
  goldCertificate f.goldCertificate ||
  f.shortTermFinancialProductNotifiedByFsc ||
  f.otherFinancialProductNotifiedByFscConsideringAgreement ||
  f.derivativeTrading ||
  f.securitiesLending

def decreeFundRequirements (f : FundRequirementsFacts) : Bool :=
  f.allFundPropertyManagedUsingPermittedAssetsOrMethods &&
  f.custodianAndAdministratorOfCrossSaleFundPropertyMeetsFscNotifiedEligibility &&
  f.meetsOtherFscNotifiedInvestorProtectionRequirements

def crossSaleRegistrationRequirements (registeredUnderArticle182Para1 : Bool) (operator : OperatorFacts) (personnel : PersonnelFacts) (fund : FundRequirementsFacts) : Bool :=
  registeredUnderArticle182Para1 &&
  operator.isManagerOfTrustOrSilentPartnershipOrInvestmentCompanyEtcOperatingCrossSaleFund &&
  decreeOperatorRequirements operator personnel &&
  decreeFundRequirements fund

def crossSaleRegistrationEligible (subject : RegistrationSubjectFacts) (agreement : AgreementFacts) (registeredUnderArticle182Para1 : Bool) (operator : OperatorFacts) (personnel : PersonnelFacts) (fund : FundRequirementsFacts) : Bool :=
  crossSaleRegistrationScope subject agreement &&
  crossSaleRegistrationRequirements registeredUnderArticle182Para1 operator personnel fund

def decreeChangeException (f : ChangeExceptionFacts) : Bool :=
  f.changesRegisteredMatterDueToActAndDecreeRevisionOrFscOrder ||
  f.changesMinorRegisteredMatterNotifiedByFsc

def withinTwoWeeks (elapsedWeeksRoundedUp : Nat) : Bool :=
  decide (elapsedWeeksRoundedUp ≤ 2)

def changeRegistrationRequired (f : ChangeRegistrationFacts) (e : ChangeExceptionFacts) : Bool :=
  f.investmentTrustOrSilentPartnershipManagerOrInvestmentCompanyEtc &&
  f.mattersRegisteredUnderPara1Changed &&
  !(f.noRiskOfHarmingInvestorProtection && decreeChangeException e)

def changeRegistrationDutySatisfied (f : ChangeRegistrationFacts) (e : ChangeExceptionFacts) : Bool :=
  !(changeRegistrationRequired f e) ||
    (f.changedContentsRegisteredWithFsc && f.registeredWithinTwoWeeks)

def decreeApplicationProcedureSatisfied (f : ApplicationProcedureFacts) : Bool :=
  (!f.crossSaleFundRegistrationWithFscUnderPara1 ||
    f.article211InitialRegistrationApplicationMethodAndProcedureSatisfied) &&
  (!f.crossSaleFundChangeRegistrationWithFscUnderPara3 ||
    f.article211ChangeRegistrationApplicationMethodAndProcedureSatisfied)

def crossSaleProcedureSatisfied (f : ApplicationProcedureFacts) : Bool :=
  (!(f.crossSaleFundRegistrationWithFscUnderPara1 ||
      f.crossSaleFundChangeRegistrationWithFscUnderPara3) ||
    f.article182Para3Through7AsAppliedToCrossSaleFundRegistrationAndChangeRegistrationSatisfied) &&
  decreeApplicationProcedureSatisfied f

def uniqueRegistrationNumberDutySatisfied (fscRegistersCrossSaleFundUnderPara1 assignsUniqueNumberToFund : Bool) : Bool :=
  !fscRegistersCrossSaleFundUnderPara1 || assignsUniqueNumberToFund

end KR.Act_010513.Art_182_2.Alt
