-- 나 쪽(DeepSeek V4.1 Flash 1017 xhigh)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_194

namespace KR.Act_010513.Art_194.Alt

open LawSlice
open KR.Act_010513.Art_194

def promoterQualificationSatisfied (f : PromoterQualificationFacts) : Bool :=
  !f.personNotConformingToArticle5OfActOnCorporateGovernanceOfFinancialCompanies ||
    !f.becomesPromoterOfInvestmentCompany

def decreeArticlesMattersStated (d : DecreeArticlesMatters) : Bool :=
  d.statesTypeOfInvestmentCompanyUnderAct229Classification &&
  d.statesInvestmentTargetAssets &&
  (!d.isMixedAssetCollectiveInvestmentVehicleUnderAct229Item4 ||
    d.statesPrincipalInvestmentTargetAssetsSeparately) &&
  (!d.fixedDurationOrDissolutionGrounds ||
    d.statesThoseDurationOrDissolutionGroundContents) &&
  d.statesMattersOnAdditionalIssuanceAndRetirementOfShares &&
  d.statesMattersOnValuationOfInvestmentCompanyPropertyAndCalculationOfBasePrice &&
  d.statesMattersOnDistributionOfAssetsEtcOtherThanProfits &&
  (d.statesOutlineOfBusinessEntrustmentContractsToBeConcludedWithCollectiveInvestmentBusinessEntityTrustBusinessEntityAndGeneralAdministrationCompany &&
    d.outlineIncludesMattersOnCalculationMethodPaymentMethodAndTimingOfRemunerationAndOtherFees) &&
  (d.statesMattersOnChangeOfCollectiveInvestmentBusinessEntityAndTrustBusinessEntity &&
    d.changeMattersIncludeChangeGroundsChangeProceduresLossCompensationAndDamagesEtc) &&
  d.statesMattersOnAmendmentOfArticlesOfIncorporation &&
  d.statesStandardsOnRemunerationOfSupervisoryDirectors &&
  d.statesAccountingPeriodOfInvestmentCompany &&
  d.statesDateOfPreparationOfArticlesOfIncorporation &&
  d.statesOtherMattersPrescribedAndNotifiedByFsc

def articlesStateRequiredMatters (a : ActArticlesMatters) (d : DecreeArticlesMatters) : Bool :=
  a.statesPurpose &&
  a.statesTradeName &&
  a.statesTotalNumberOfSharesToBeIssued &&
  a.statesTotalNumberAndIssuePriceOfSharesIssuedAtIncorporation &&
  a.statesLocationOfCompany &&
  a.statesMattersOnOperationAndManagementOfInvestmentCompanyProperty &&
  a.statesMinimumNetAssetAmountToBeMaintainedByThatInvestmentCompany &&
  a.statesMattersOnProfitDistributionAndRedemption &&
  a.statesMattersOnDisclosureAndReports &&
  a.statesMethodOfPublicNotice &&
  decreeArticlesMattersStated d

def articlesPreparationDutySatisfied (f : ArticlesPreparationFacts) (a : ActArticlesMatters) (d : DecreeArticlesMatters) : Bool :=
  !f.promoterEstablishesInvestmentCompany ||
    (f.preparedArticlesOfIncorporation &&
      f.allPromotersAffixedNameAndSealOrSigned &&
      articlesStateRequiredMatters a d)

def upperAndLowerLimitMethodPermitted (f : IncorporationShareCountFacts) : Bool :=
  f.investmentCompanyDeterminesTotalNumberOfSharesIssuedAtIncorporation &&
    f.determinesItByMethodOfSettingUpperAndLowerLimits

def shareSubscriptionDutySatisfied (f : ShareSubscriptionFacts) : Bool :=
  !f.isPromoterOfInvestmentCompany ||
    f.subscribedTotalNumberOfSharesIssuedAtIncorporationUnderCommercialActArticle293

def subscriptionPaymentDutySatisfied (f : SubscriptionPaymentFacts) : Bool :=
  !f.promoterSubscribedSharesUnderParagraph6 ||
    (f.paidSubscriptionPriceOfSharesInMoney && f.paidWithoutDelay)

def majorityOfVotingRightsInFavor (promoterVotingRightsInFavorOfDirectorElection totalPromoterVotingRightsForDirectorElection : Nat) : Bool :=
  decide (promoterVotingRightsInFavorOfDirectorElection * 2 > totalPromoterVotingRightsForDirectorElection)

def directorElectionDutySatisfied (f : DirectorElectionFacts) : Bool :=
  !(f.isPromoter &&
      f.paymentOfSubscriptionPriceOfSharesIssuedAtInvestmentCompanyIncorporationCompleted) ||
    (f.electedDirectors &&
      f.electedWithoutDelay &&
      f.electedByConsentOfMajorityOfVotingRights)

def directorInvestigationAndReportDutySatisfied (f : DirectorInvestigationFacts) : Bool :=
  !f.isDirectorElectedUnderParagraph8 ||
    (f.investigatedWhetherAnyViolationOfLawsOrArticlesOfInvestmentCompanyConcerningEstablishment &&
      f.reportedInvestigationResultToBoardOfDirectors)

def violationReportDutySatisfied (f : ViolationReportFacts) : Bool :=
  !(f.isDirector &&
      f.foundViolationOfLawsOrArticlesOfInvestmentCompanyAsParagraph8InvestigationResult) ||
    (f.reportedThatViolationToPromoters && f.reportedWithoutDelay)

def registrationWithinTwoWeeksFromParagraph8ReportEndDay (elapsedDaysFromParagraph8ReportEndDayToIncorporationRegistration : Nat) : Bool :=
  decide (elapsedDaysFromParagraph8ReportEndDayToIncorporationRegistration ≤ 14)

def registrationMattersRegistered (m : RegistrationMatters) : Bool :=
  m.registeredParagraph2Items1Through3AndItems5And7And10Matters &&
  (!m.articlesFixedDurationOrDissolutionGroundsOfInvestmentCompany ||
    m.registeredThoseDurationOrDissolutionGroundContents) &&
  m.registeredNameAndResidentRegistrationNumberOfDirectors &&
  (!m.someDirectorIsCorporation ||
    m.registeredTradeNameAndBusinessRegistrationNumberForCorporateDirectors)

def decreeRegistrationDocumentsAttached (d : DecreeRegistrationDocuments) : Bool :=
  d.attachedArticlesOfIncorporation &&
  d.attachedDocumentProvingSubscriptionOfSharesUnderCommercialActArticle293 &&
  d.attachedInvestigationReportOfDirectors &&
  d.attachedDocumentProvingDirectorsAcceptanceOfOffice &&
  d.attachedDocumentProvingEntrustmentOfShareTransferRegistrationAffairs &&
  d.attachedCertificateOnPaymentAndCustodyOfShareMoneyByBankOrOtherFinancialInstitutionInChargeOfShareMoneyPayment

def incorporationRegistrationDutySatisfied (f : IncorporationRegistrationFacts) (m : RegistrationMatters) (d : DecreeRegistrationDocuments) : Bool :=
  !(f.isPromoterOfInvestmentCompany && f.reportUnderParagraph8Ended) ||
    (f.madeIncorporationRegistration &&
      f.registeredWithinTwoWeeksFromParagraph8ReportEndDay &&
      registrationMattersRegistered m &&
      decreeRegistrationDocumentsAttached d)

def shipInvestmentCompanyEstablishmentProhibitionSatisfied (f : ShipInvestmentFacts) : Bool :=
  !f.isPromoterOfInvestmentCompany ||
    !f.establishesInvestmentCompanyInvestingInvestmentCompanyPropertyInShips

def shipInvestmentArticlesAmendmentProhibitionSatisfied (f : ShipInvestmentFacts) : Bool :=
  !f.isInvestmentCompanyAfterEstablishment ||
    !f.amendsItsArticlesSoAsToFallUnderInvestmentCompanyInvestingInvestmentCompanyPropertyInShips

end KR.Act_010513.Art_194.Alt
