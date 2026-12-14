/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=194 block_sha256=a44ec7296769f1cdf1b216b363263238285831de06c5d6e0b2a651db33f4b4aa
@source law_id=010817 mst=292487 ef_yd=20261209 article=227 block_sha256=173fab3840741d878883c315e87e909b89dc778bd2e17a63cc4a020783128c11
@source law_id=010817 mst=292487 ef_yd=20261209 article=228 block_sha256=b8b074bb38d23e5fc4e55e2c235884bcda541fbed0483c1a4b1572758b58118b
법 제194조와 그 위임을 받은 시행령 제227조·제228조.
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_194

-- 법 제194조제1항
structure PromoterQualificationFacts where
  personNotConformingToArticle5OfActOnCorporateGovernanceOfFinancialCompanies : Bool
  becomesPromoterOfInvestmentCompany : Bool

def promoterQualificationSatisfied (f : PromoterQualificationFacts) : Bool :=
  !f.personNotConformingToArticle5OfActOnCorporateGovernanceOfFinancialCompanies || !f.becomesPromoterOfInvestmentCompany

example : promoterQualificationSatisfied ⟨false, true⟩ = true := by decide
example : promoterQualificationSatisfied ⟨true, true⟩ = false := by decide

-- 시행령 제227조제1항 (법 제194조제2항제11호의 위임)
structure DecreeArticlesMatters where
  statesTypeOfInvestmentCompanyUnderAct229Classification : Bool
  statesInvestmentTargetAssets : Bool
  isMixedAssetCollectiveInvestmentVehicleUnderAct229Item4 : Bool
  statesPrincipalInvestmentTargetAssetsSeparately : Bool
  statesMattersOnAdditionalIssuanceAndRetirementOfShares : Bool
  fixedDurationOrDissolutionGrounds : Bool
  statesThoseDurationOrDissolutionGroundContents : Bool
  statesMattersOnValuationOfInvestmentCompanyPropertyAndCalculationOfBasePrice : Bool
  statesMattersOnDistributionOfAssetsEtcOtherThanProfits : Bool
  statesOutlineOfBusinessEntrustmentContractsToBeConcludedWithCollectiveInvestmentBusinessEntityTrustBusinessEntityAndGeneralAdministrationCompany : Bool
  outlineIncludesMattersOnCalculationMethodPaymentMethodAndTimingOfRemunerationAndOtherFees : Bool
  statesMattersOnChangeOfCollectiveInvestmentBusinessEntityAndTrustBusinessEntity : Bool
  changeMattersIncludeChangeGroundsChangeProceduresLossCompensationAndDamagesEtc : Bool
  statesMattersOnAmendmentOfArticlesOfIncorporation : Bool
  statesStandardsOnRemunerationOfSupervisoryDirectors : Bool
  statesAccountingPeriodOfInvestmentCompany : Bool
  statesDateOfPreparationOfArticlesOfIncorporation : Bool
  statesOtherMattersPrescribedAndNotifiedByFsc : Bool

def decreeArticlesMattersStated (d : DecreeArticlesMatters) : Bool :=
  d.statesTypeOfInvestmentCompanyUnderAct229Classification
    && d.statesInvestmentTargetAssets
    && (d.isMixedAssetCollectiveInvestmentVehicleUnderAct229Item4 || d.statesPrincipalInvestmentTargetAssetsSeparately)
    && d.statesMattersOnAdditionalIssuanceAndRetirementOfShares
    && (!d.fixedDurationOrDissolutionGrounds || d.statesThoseDurationOrDissolutionGroundContents)
    && d.statesMattersOnValuationOfInvestmentCompanyPropertyAndCalculationOfBasePrice
    && d.statesMattersOnDistributionOfAssetsEtcOtherThanProfits
    && d.statesOutlineOfBusinessEntrustmentContractsToBeConcludedWithCollectiveInvestmentBusinessEntityTrustBusinessEntityAndGeneralAdministrationCompany
    && d.outlineIncludesMattersOnCalculationMethodPaymentMethodAndTimingOfRemunerationAndOtherFees
    && d.statesMattersOnChangeOfCollectiveInvestmentBusinessEntityAndTrustBusinessEntity
    && d.changeMattersIncludeChangeGroundsChangeProceduresLossCompensationAndDamagesEtc
    && d.statesMattersOnAmendmentOfArticlesOfIncorporation
    && d.statesStandardsOnRemunerationOfSupervisoryDirectors
    && d.statesAccountingPeriodOfInvestmentCompany
    && d.statesDateOfPreparationOfArticlesOfIncorporation
    && d.statesOtherMattersPrescribedAndNotifiedByFsc

example : decreeArticlesMattersStated ⟨true, true, true, false, true, false, false, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : decreeArticlesMattersStated ⟨true, true, false, false, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide

-- 법 제194조제2항 각 호
structure ActArticlesMatters where
  statesPurpose : Bool
  statesTradeName : Bool
  statesTotalNumberOfSharesToBeIssued : Bool
  statesTotalNumberAndIssuePriceOfSharesIssuedAtIncorporation : Bool
  statesLocationOfCompany : Bool
  statesMattersOnOperationAndManagementOfInvestmentCompanyProperty : Bool
  statesMinimumNetAssetAmountToBeMaintainedByThatInvestmentCompany : Bool
  statesMattersOnProfitDistributionAndRedemption : Bool
  statesMattersOnDisclosureAndReports : Bool
  statesMethodOfPublicNotice : Bool

def netAssetAmount (assets liabilities : LawSlice.Money) : LawSlice.Money :=
  assets - liabilities

def articlesStateRequiredMatters (a : ActArticlesMatters) (d : DecreeArticlesMatters) : Bool :=
  a.statesPurpose
    && a.statesTradeName
    && a.statesTotalNumberOfSharesToBeIssued
    && a.statesTotalNumberAndIssuePriceOfSharesIssuedAtIncorporation
    && a.statesLocationOfCompany
    && a.statesMattersOnOperationAndManagementOfInvestmentCompanyProperty
    && a.statesMinimumNetAssetAmountToBeMaintainedByThatInvestmentCompany
    && a.statesMattersOnProfitDistributionAndRedemption
    && a.statesMattersOnDisclosureAndReports
    && a.statesMethodOfPublicNotice
    && decreeArticlesMattersStated d

example : articlesStateRequiredMatters ⟨true, true, true, true, true, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : articlesStateRequiredMatters ⟨true, true, true, true, true, true, false, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide

-- 법 제194조제2항 각 호 외의 부분
structure ArticlesPreparationFacts where
  promoterEstablishesInvestmentCompany : Bool
  preparedArticlesOfIncorporation : Bool
  allPromotersAffixedNameAndSealOrSigned : Bool

def articlesPreparationDutySatisfied (f : ArticlesPreparationFacts) (a : ActArticlesMatters) (d : DecreeArticlesMatters) : Bool :=
  !f.promoterEstablishesInvestmentCompany
    || (f.preparedArticlesOfIncorporation && articlesStateRequiredMatters a d && f.allPromotersAffixedNameAndSealOrSigned)

example : articlesPreparationDutySatisfied ⟨true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : articlesPreparationDutySatisfied ⟨true, true, false⟩ ⟨true, true, true, true, true, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide

-- 법 제194조제3항
def capitalAtIncorporation (totalIssuePriceOfShares : LawSlice.Money) : LawSlice.Money :=
  totalIssuePriceOfShares

-- 법 제194조제4항
structure IncorporationShareCountFacts where
  investmentCompanyDeterminesTotalNumberOfSharesIssuedAtIncorporation : Bool
  determinesItByMethodOfSettingUpperAndLowerLimits : Bool

def upperAndLowerLimitMethodPermitted (f : IncorporationShareCountFacts) : Bool :=
  f.investmentCompanyDeterminesTotalNumberOfSharesIssuedAtIncorporation && f.determinesItByMethodOfSettingUpperAndLowerLimits

example : upperAndLowerLimitMethodPermitted ⟨true, true⟩ = true := by decide
example : upperAndLowerLimitMethodPermitted ⟨true, false⟩ = false := by decide

-- 법 제194조제6항
structure ShareSubscriptionFacts where
  isPromoterOfInvestmentCompany : Bool
  subscribedTotalNumberOfSharesIssuedAtIncorporationUnderCommercialActArticle293 : Bool

def shareSubscriptionDutySatisfied (f : ShareSubscriptionFacts) : Bool :=
  !f.isPromoterOfInvestmentCompany || f.subscribedTotalNumberOfSharesIssuedAtIncorporationUnderCommercialActArticle293

example : shareSubscriptionDutySatisfied ⟨true, true⟩ = true := by decide
example : shareSubscriptionDutySatisfied ⟨true, false⟩ = false := by decide

-- 법 제194조제7항
structure SubscriptionPaymentFacts where
  promoterSubscribedSharesUnderParagraph6 : Bool
  paidSubscriptionPriceOfSharesInMoney : Bool
  paidWithoutDelay : Bool

def subscriptionPaymentDutySatisfied (f : SubscriptionPaymentFacts) : Bool :=
  !f.promoterSubscribedSharesUnderParagraph6 || (f.paidSubscriptionPriceOfSharesInMoney && f.paidWithoutDelay)

example : subscriptionPaymentDutySatisfied ⟨true, true, true⟩ = true := by decide
example : subscriptionPaymentDutySatisfied ⟨true, false, true⟩ = false := by decide

-- 법 제194조제8항 전단
def majorityOfVotingRightsInFavor (promoterVotingRightsInFavorOfDirectorElection totalPromoterVotingRightsForDirectorElection : Nat) : Bool :=
  decide (promoterVotingRightsInFavorOfDirectorElection * 2 > totalPromoterVotingRightsForDirectorElection)

example : majorityOfVotingRightsInFavor 3 5 = true := by decide
example : majorityOfVotingRightsInFavor 2 4 = false := by decide

structure DirectorElectionFacts where
  isPromoter : Bool
  paymentOfSubscriptionPriceOfSharesIssuedAtInvestmentCompanyIncorporationCompleted : Bool
  electedDirectors : Bool
  electedWithoutDelay : Bool
  electedByConsentOfMajorityOfVotingRights : Bool

def directorElectionDutySatisfied (f : DirectorElectionFacts) : Bool :=
  !(f.isPromoter && f.paymentOfSubscriptionPriceOfSharesIssuedAtInvestmentCompanyIncorporationCompleted)
    || (f.electedDirectors && f.electedWithoutDelay && f.electedByConsentOfMajorityOfVotingRights)

example : directorElectionDutySatisfied ⟨true, true, true, true, true⟩ = true := by decide
example : directorElectionDutySatisfied ⟨true, true, true, true, false⟩ = false := by decide

-- 법 제194조제8항 후단
structure DirectorInvestigationFacts where
  isDirectorElectedUnderParagraph8 : Bool
  investigatedWhetherAnyViolationOfLawsOrArticlesOfInvestmentCompanyConcerningEstablishment : Bool
  reportedInvestigationResultToBoardOfDirectors : Bool

def directorInvestigationAndReportDutySatisfied (f : DirectorInvestigationFacts) : Bool :=
  !f.isDirectorElectedUnderParagraph8
    || (f.investigatedWhetherAnyViolationOfLawsOrArticlesOfInvestmentCompanyConcerningEstablishment && f.reportedInvestigationResultToBoardOfDirectors)

example : directorInvestigationAndReportDutySatisfied ⟨true, true, true⟩ = true := by decide
example : directorInvestigationAndReportDutySatisfied ⟨true, true, false⟩ = false := by decide

-- 법 제194조제9항
structure ViolationReportFacts where
  isDirector : Bool
  foundViolationOfLawsOrArticlesOfInvestmentCompanyAsParagraph8InvestigationResult : Bool
  reportedThatViolationToPromoters : Bool
  reportedWithoutDelay : Bool

def violationReportDutySatisfied (f : ViolationReportFacts) : Bool :=
  !(f.isDirector && f.foundViolationOfLawsOrArticlesOfInvestmentCompanyAsParagraph8InvestigationResult)
    || (f.reportedThatViolationToPromoters && f.reportedWithoutDelay)

example : violationReportDutySatisfied ⟨true, true, true, true⟩ = true := by decide
example : violationReportDutySatisfied ⟨true, true, true, false⟩ = false := by decide

-- 법 제194조제10항
def registrationWithinTwoWeeksFromParagraph8ReportEndDay (elapsedDaysFromParagraph8ReportEndDayToIncorporationRegistration : Nat) : Bool :=
  decide (elapsedDaysFromParagraph8ReportEndDayToIncorporationRegistration ≤ 2 * 7)

example : registrationWithinTwoWeeksFromParagraph8ReportEndDay 14 = true := by decide
example : registrationWithinTwoWeeksFromParagraph8ReportEndDay 15 = false := by decide

structure RegistrationMatters where
  registeredParagraph2Items1Through3AndItems5And7And10Matters : Bool
  articlesFixedDurationOrDissolutionGroundsOfInvestmentCompany : Bool
  registeredThoseDurationOrDissolutionGroundContents : Bool
  registeredNameAndResidentRegistrationNumberOfDirectors : Bool
  someDirectorIsCorporation : Bool
  registeredTradeNameAndBusinessRegistrationNumberForCorporateDirectors : Bool

def registrationMattersRegistered (m : RegistrationMatters) : Bool :=
  m.registeredParagraph2Items1Through3AndItems5And7And10Matters
    && (!m.articlesFixedDurationOrDissolutionGroundsOfInvestmentCompany || m.registeredThoseDurationOrDissolutionGroundContents)
    && m.registeredNameAndResidentRegistrationNumberOfDirectors
    && (!m.someDirectorIsCorporation || m.registeredTradeNameAndBusinessRegistrationNumberForCorporateDirectors)

example : registrationMattersRegistered ⟨true, false, false, true, false, false⟩ = true := by decide
example : registrationMattersRegistered ⟨true, true, false, true, false, false⟩ = false := by decide

-- 시행령 제228조 (법 제194조제10항의 위임)
structure DecreeRegistrationDocuments where
  attachedArticlesOfIncorporation : Bool
  attachedDocumentProvingSubscriptionOfSharesUnderCommercialActArticle293 : Bool
  attachedInvestigationReportOfDirectors : Bool
  attachedDocumentProvingDirectorsAcceptanceOfOffice : Bool
  attachedDocumentProvingEntrustmentOfShareTransferRegistrationAffairs : Bool
  attachedCertificateOnPaymentAndCustodyOfShareMoneyByBankOrOtherFinancialInstitutionInChargeOfShareMoneyPayment : Bool

def decreeRegistrationDocumentsAttached (d : DecreeRegistrationDocuments) : Bool :=
  d.attachedArticlesOfIncorporation
    && d.attachedDocumentProvingSubscriptionOfSharesUnderCommercialActArticle293
    && d.attachedInvestigationReportOfDirectors
    && d.attachedDocumentProvingDirectorsAcceptanceOfOffice
    && d.attachedDocumentProvingEntrustmentOfShareTransferRegistrationAffairs
    && d.attachedCertificateOnPaymentAndCustodyOfShareMoneyByBankOrOtherFinancialInstitutionInChargeOfShareMoneyPayment

example : decreeRegistrationDocumentsAttached ⟨true, true, true, true, true, true⟩ = true := by decide
example : decreeRegistrationDocumentsAttached ⟨true, true, true, true, false, true⟩ = false := by decide

structure IncorporationRegistrationFacts where
  isPromoterOfInvestmentCompany : Bool
  reportUnderParagraph8Ended : Bool
  madeIncorporationRegistration : Bool
  registeredWithinTwoWeeksFromParagraph8ReportEndDay : Bool

def incorporationRegistrationDutySatisfied (f : IncorporationRegistrationFacts) (m : RegistrationMatters) (d : DecreeRegistrationDocuments) : Bool :=
  !(f.isPromoterOfInvestmentCompany && f.reportUnderParagraph8Ended)
    || (f.madeIncorporationRegistration && registrationMattersRegistered m && f.registeredWithinTwoWeeksFromParagraph8ReportEndDay && decreeRegistrationDocumentsAttached d)

example : incorporationRegistrationDutySatisfied ⟨true, true, true, true⟩ ⟨true, false, false, true, false, false⟩ ⟨true, true, true, true, true, true⟩ = true := by decide
example : incorporationRegistrationDutySatisfied ⟨true, true, true, false⟩ ⟨true, false, false, true, false, false⟩ ⟨true, true, true, true, true, true⟩ = false := by decide

-- 법 제194조제11항
structure ShipInvestmentFacts where
  isPromoterOfInvestmentCompany : Bool
  establishesInvestmentCompanyInvestingInvestmentCompanyPropertyInShips : Bool
  isInvestmentCompanyAfterEstablishment : Bool
  amendsItsArticlesSoAsToFallUnderInvestmentCompanyInvestingInvestmentCompanyPropertyInShips : Bool

def shipInvestmentCompanyEstablishmentProhibitionSatisfied (f : ShipInvestmentFacts) : Bool :=
  !f.isPromoterOfInvestmentCompany || !f.establishesInvestmentCompanyInvestingInvestmentCompanyPropertyInShips

example : shipInvestmentCompanyEstablishmentProhibitionSatisfied ⟨true, false, false, false⟩ = true := by decide
example : shipInvestmentCompanyEstablishmentProhibitionSatisfied ⟨true, true, false, false⟩ = false := by decide

def shipInvestmentArticlesAmendmentProhibitionSatisfied (f : ShipInvestmentFacts) : Bool :=
  !f.isInvestmentCompanyAfterEstablishment || !f.amendsItsArticlesSoAsToFallUnderInvestmentCompanyInvestingInvestmentCompanyPropertyInShips

example : shipInvestmentArticlesAmendmentProhibitionSatisfied ⟨false, false, true, false⟩ = true := by decide
example : shipInvestmentArticlesAmendmentProhibitionSatisfied ⟨false, false, true, true⟩ = false := by decide

end KR.Act_010513.Art_194
