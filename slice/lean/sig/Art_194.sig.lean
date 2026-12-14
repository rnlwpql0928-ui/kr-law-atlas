import LawSlice.Basic

namespace KR.Act_010513.Art_194

structure PromoterQualificationFacts where
  personNotConformingToArticle5OfActOnCorporateGovernanceOfFinancialCompanies : Bool
  becomesPromoterOfInvestmentCompany : Bool

-- nodes: KR:act:010513:20261209#194-1
def promoterQualificationSatisfied (f : PromoterQualificationFacts) : Bool :=
  BODY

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

-- nodes: KR:decree:010817:20261209#227-1 KR:decree:010817:20261209#227-1-1 KR:decree:010817:20261209#227-1-2 KR:decree:010817:20261209#227-1-3 KR:decree:010817:20261209#227-1-4 KR:decree:010817:20261209#227-1-5 KR:decree:010817:20261209#227-1-6 KR:decree:010817:20261209#227-1-7 KR:decree:010817:20261209#227-1-8 KR:decree:010817:20261209#227-1-9 KR:decree:010817:20261209#227-1-10 KR:decree:010817:20261209#227-1-11 KR:decree:010817:20261209#227-1-12 KR:decree:010817:20261209#227-1-13
def decreeArticlesMattersStated (d : DecreeArticlesMatters) : Bool :=
  BODY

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

-- nodes: KR:act:010513:20261209#194-2-7
def netAssetAmount (assets liabilities : LawSlice.Money) : LawSlice.Money :=
  assets - liabilities

-- nodes: KR:act:010513:20261209#194-2 KR:act:010513:20261209#194-2-1 KR:act:010513:20261209#194-2-2 KR:act:010513:20261209#194-2-3 KR:act:010513:20261209#194-2-4 KR:act:010513:20261209#194-2-5 KR:act:010513:20261209#194-2-6 KR:act:010513:20261209#194-2-7 KR:act:010513:20261209#194-2-8 KR:act:010513:20261209#194-2-9 KR:act:010513:20261209#194-2-10 KR:act:010513:20261209#194-2-11
def articlesStateRequiredMatters (a : ActArticlesMatters) (d : DecreeArticlesMatters) : Bool :=
  BODY

structure ArticlesPreparationFacts where
  promoterEstablishesInvestmentCompany : Bool
  preparedArticlesOfIncorporation : Bool
  allPromotersAffixedNameAndSealOrSigned : Bool

-- nodes: KR:act:010513:20261209#194-2
def articlesPreparationDutySatisfied (f : ArticlesPreparationFacts) (a : ActArticlesMatters) (d : DecreeArticlesMatters) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#194-3
def capitalAtIncorporation (totalIssuePriceOfShares : LawSlice.Money) : LawSlice.Money :=
  totalIssuePriceOfShares

structure IncorporationShareCountFacts where
  investmentCompanyDeterminesTotalNumberOfSharesIssuedAtIncorporation : Bool
  determinesItByMethodOfSettingUpperAndLowerLimits : Bool

-- nodes: KR:act:010513:20261209#194-4
def upperAndLowerLimitMethodPermitted (f : IncorporationShareCountFacts) : Bool :=
  BODY

structure ShareSubscriptionFacts where
  isPromoterOfInvestmentCompany : Bool
  subscribedTotalNumberOfSharesIssuedAtIncorporationUnderCommercialActArticle293 : Bool

-- nodes: KR:act:010513:20261209#194-6
def shareSubscriptionDutySatisfied (f : ShareSubscriptionFacts) : Bool :=
  BODY

structure SubscriptionPaymentFacts where
  promoterSubscribedSharesUnderParagraph6 : Bool
  paidSubscriptionPriceOfSharesInMoney : Bool
  paidWithoutDelay : Bool

-- nodes: KR:act:010513:20261209#194-7
def subscriptionPaymentDutySatisfied (f : SubscriptionPaymentFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#194-8
def majorityOfVotingRightsInFavor (promoterVotingRightsInFavorOfDirectorElection totalPromoterVotingRightsForDirectorElection : Nat) : Bool :=
  BODY

structure DirectorElectionFacts where
  isPromoter : Bool
  paymentOfSubscriptionPriceOfSharesIssuedAtInvestmentCompanyIncorporationCompleted : Bool
  electedDirectors : Bool
  electedWithoutDelay : Bool
  electedByConsentOfMajorityOfVotingRights : Bool

-- nodes: KR:act:010513:20261209#194-8
def directorElectionDutySatisfied (f : DirectorElectionFacts) : Bool :=
  BODY

structure DirectorInvestigationFacts where
  isDirectorElectedUnderParagraph8 : Bool
  investigatedWhetherAnyViolationOfLawsOrArticlesOfInvestmentCompanyConcerningEstablishment : Bool
  reportedInvestigationResultToBoardOfDirectors : Bool

-- nodes: KR:act:010513:20261209#194-8
def directorInvestigationAndReportDutySatisfied (f : DirectorInvestigationFacts) : Bool :=
  BODY

structure ViolationReportFacts where
  isDirector : Bool
  foundViolationOfLawsOrArticlesOfInvestmentCompanyAsParagraph8InvestigationResult : Bool
  reportedThatViolationToPromoters : Bool
  reportedWithoutDelay : Bool

-- nodes: KR:act:010513:20261209#194-9
def violationReportDutySatisfied (f : ViolationReportFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#194-10
def registrationWithinTwoWeeksFromParagraph8ReportEndDay (elapsedDaysFromParagraph8ReportEndDayToIncorporationRegistration : Nat) : Bool :=
  BODY

structure RegistrationMatters where
  registeredParagraph2Items1Through3AndItems5And7And10Matters : Bool
  articlesFixedDurationOrDissolutionGroundsOfInvestmentCompany : Bool
  registeredThoseDurationOrDissolutionGroundContents : Bool
  registeredNameAndResidentRegistrationNumberOfDirectors : Bool
  someDirectorIsCorporation : Bool
  registeredTradeNameAndBusinessRegistrationNumberForCorporateDirectors : Bool

-- nodes: KR:act:010513:20261209#194-10 KR:act:010513:20261209#194-10-1 KR:act:010513:20261209#194-10-2 KR:act:010513:20261209#194-10-3
def registrationMattersRegistered (m : RegistrationMatters) : Bool :=
  BODY

structure DecreeRegistrationDocuments where
  attachedArticlesOfIncorporation : Bool
  attachedDocumentProvingSubscriptionOfSharesUnderCommercialActArticle293 : Bool
  attachedInvestigationReportOfDirectors : Bool
  attachedDocumentProvingDirectorsAcceptanceOfOffice : Bool
  attachedDocumentProvingEntrustmentOfShareTransferRegistrationAffairs : Bool
  attachedCertificateOnPaymentAndCustodyOfShareMoneyByBankOrOtherFinancialInstitutionInChargeOfShareMoneyPayment : Bool

-- nodes: KR:decree:010817:20261209#228-0 KR:decree:010817:20261209#228-0-1 KR:decree:010817:20261209#228-0-2 KR:decree:010817:20261209#228-0-3 KR:decree:010817:20261209#228-0-4 KR:decree:010817:20261209#228-0-5 KR:decree:010817:20261209#228-0-6
def decreeRegistrationDocumentsAttached (d : DecreeRegistrationDocuments) : Bool :=
  BODY

structure IncorporationRegistrationFacts where
  isPromoterOfInvestmentCompany : Bool
  reportUnderParagraph8Ended : Bool
  madeIncorporationRegistration : Bool
  registeredWithinTwoWeeksFromParagraph8ReportEndDay : Bool

-- nodes: KR:act:010513:20261209#194-10
def incorporationRegistrationDutySatisfied (f : IncorporationRegistrationFacts) (m : RegistrationMatters) (d : DecreeRegistrationDocuments) : Bool :=
  BODY

structure ShipInvestmentFacts where
  isPromoterOfInvestmentCompany : Bool
  establishesInvestmentCompanyInvestingInvestmentCompanyPropertyInShips : Bool
  isInvestmentCompanyAfterEstablishment : Bool
  amendsItsArticlesSoAsToFallUnderInvestmentCompanyInvestingInvestmentCompanyPropertyInShips : Bool

-- nodes: KR:act:010513:20261209#194-11
def shipInvestmentCompanyEstablishmentProhibitionSatisfied (f : ShipInvestmentFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#194-11
def shipInvestmentArticlesAmendmentProhibitionSatisfied (f : ShipInvestmentFacts) : Bool :=
  BODY

end KR.Act_010513.Art_194
