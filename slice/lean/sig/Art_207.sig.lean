import LawSlice.Basic

namespace KR.Act_010513.Art_207

structure EstablishmentTrigger where
  actorIsCollectiveInvestmentManager : Bool
  actorEstablishesInvestmentLlc : Bool

-- nodes: KR:act:010513:20261209#207-1 KR:act:010513:20261209#207-2 KR:act:010513:20261209#207-3
def appliesManagerEstablishingInvestmentLlc (t : EstablishmentTrigger) : Bool :=
  BODY

structure Decree234ArticlesFacts where
  investmentLlcKindUnderArt229ClassificationRecorded : Bool
  investmentTargetAssetsRecorded : Bool
  mixedAssetCollectiveInvestmentSchemeUnderArt229Item4 : Bool
  principalInvestmentTargetAssetsSeparatelyRecorded : Bool
  equitySecuritiesAdditionalIssuanceAndCancellationMattersRecorded : Bool
  durationOrDissolutionGroundsFixed : Bool
  fixedDurationOrDissolutionGroundsContentRecorded : Bool
  investmentLlcPropertyValuationAndBasePriceCalculationMattersRecorded : Bool
  distributionOfAssetsEtcOtherThanProfitMattersRecorded : Bool
  outlineOfBusinessEntrustmentContractsToBeConcludedWithManagerTrusteeAndGeneralAdministrationCompanyIncludingRemunerationAndOtherFeesCalculationMethodPaymentMethodAndTimingRecorded : Bool
  managerAndTrusteeChangeMattersIncludingChangeCausesChangeProceduresLossCompensationAndDamagesEtcRecorded : Bool
  articlesOfIncorporationChangeMattersRecorded : Bool
  investmentLlcAccountingPeriodRecorded : Bool
  articlesOfIncorporationPreparationDateRecorded : Bool
  fscNotifiedMemberProtectionMattersRecorded : Bool

-- nodes: KR:decree:010817:20261209#234-1 KR:decree:010817:20261209#234-1-1 KR:decree:010817:20261209#234-1-2 KR:decree:010817:20261209#234-1-3 KR:decree:010817:20261209#234-1-4 KR:decree:010817:20261209#234-1-5 KR:decree:010817:20261209#234-1-6 KR:decree:010817:20261209#234-1-7 KR:decree:010817:20261209#234-1-8 KR:decree:010817:20261209#234-1-9 KR:decree:010817:20261209#234-1-10 KR:decree:010817:20261209#234-1-11 KR:decree:010817:20261209#234-1-12 KR:act:010513:20261209#207-1-8
def decree234RequiredMattersRecorded (f : Decree234ArticlesFacts) : Bool :=
  BODY

structure ArticlesOfIncorporationMatters where
  purposeRecorded : Bool
  tradeNameRecorded : Bool
  corporateDirectorUnderArt209Para1TradeNameAndBusinessRegistrationNumberRecorded : Bool
  companyLocationRecorded : Bool
  investmentLlcPropertyOperationAndManagementMattersRecorded : Bool
  profitDistributionAndRedemptionMattersRecorded : Bool
  disclosureAndReportsMattersRecorded : Bool

-- nodes: KR:act:010513:20261209#207-1 KR:act:010513:20261209#207-1-1 KR:act:010513:20261209#207-1-2 KR:act:010513:20261209#207-1-3 KR:act:010513:20261209#207-1-4 KR:act:010513:20261209#207-1-5 KR:act:010513:20261209#207-1-6 KR:act:010513:20261209#207-1-7 KR:act:010513:20261209#207-1-8
def articlesRequiredMattersRecorded (m : ArticlesOfIncorporationMatters) (d : Decree234ArticlesFacts) : Bool :=
  BODY

structure Para1ArticlesFacts where
  managerPreparedArticlesOfIncorporation : Bool
  managerAffixedNameAndSealToArticles : Bool
  managerSignedArticles : Bool

-- nodes: KR:act:010513:20261209#207-1 KR:act:010513:20261209#207-1-1 KR:act:010513:20261209#207-1-2 KR:act:010513:20261209#207-1-3 KR:act:010513:20261209#207-1-4 KR:act:010513:20261209#207-1-5 KR:act:010513:20261209#207-1-6 KR:act:010513:20261209#207-1-7 KR:act:010513:20261209#207-1-8
def para1ArticlesPreparationSatisfied (t : EstablishmentTrigger) (f : Para1ArticlesFacts) (m : ArticlesOfIncorporationMatters) (d : Decree234ArticlesFacts) : Bool :=
  BODY

structure Para2ContributionFacts where
  managerPaidContributionAtInvestmentLlcEstablishmentAfterPreparingArticles : Bool
  contributionPaidInMoney : Bool

-- nodes: KR:act:010513:20261209#207-2
def para2ContributionPaymentSatisfied (t : EstablishmentTrigger) (f : Para2ContributionFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#207-3
def withinTwoWeeks (elapsedWeeksRoundedUpSinceContributionAmountPaid : Nat) : Bool :=
  BODY

structure Para3RegisteredMatters where
  para1Items1To4PurposeTradeNameCorporateDirectorTradeNameAndBusinessRegistrationNumberAndCompanyLocationRegistered : Bool
  durationOrDissolutionGroundsOfInvestmentLlcFixedByArticles : Bool
  fixedDurationOrDissolutionGroundsContentRegistered : Bool

-- nodes: KR:act:010513:20261209#207-3-1 KR:act:010513:20261209#207-3-2
def para3RegisteredMattersSatisfied (r : Para3RegisteredMatters) : Bool :=
  BODY

structure Decree234RegistrationDocuments where
  articlesOfIncorporationAttached : Bool
  certificateOfContributionPaymentAndCustodyByBankAndOtherFinancialInstitutionInChargeOfContributionPaymentAttached : Bool

-- nodes: KR:decree:010817:20261209#234-2 KR:decree:010817:20261209#234-2-1 KR:decree:010817:20261209#234-2-2
def decree234RegistrationDocumentsAttached (d : Decree234RegistrationDocuments) : Bool :=
  BODY

structure Para3RegistrationFacts where
  managerMadeEstablishmentRegistration : Bool
  registrationMadeWithinTwoWeeksFromDateContributionAmountPaid : Bool

-- nodes: KR:act:010513:20261209#207-3 KR:act:010513:20261209#207-3-1 KR:act:010513:20261209#207-3-2
def para3EstablishmentRegistrationSatisfied (t : EstablishmentTrigger) (f : Para3RegistrationFacts) (r : Para3RegisteredMatters) (docs : Decree234RegistrationDocuments) : Bool :=
  BODY

structure Para4ContributionObjectFacts where
  contributionByInvestmentLlcMember : Bool
  objectOfMemberContributionIsMoney : Bool

-- nodes: KR:act:010513:20261209#207-4
def para4ContributionObjectSatisfied (f : Para4ContributionObjectFacts) : Bool :=
  BODY

structure Para5MemberJoiningFacts where
  actorIsInvestmentLlc : Bool
  beforeRegistrationUnderArt182 : Bool
  personOtherThanCollectiveInvestmentManagerMadeToJoinAsMember : Bool

-- nodes: KR:act:010513:20261209#207-5
def para5PreRegistrationMemberRestrictionSatisfied (f : Para5MemberJoiningFacts) : Bool :=
  BODY

end KR.Act_010513.Art_207
