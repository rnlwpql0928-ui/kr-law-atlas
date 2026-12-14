/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=207 block_sha256=bef2f00b347cb1dc3ae33c0e365071eb609567c14e7321c4797ea084e75728d3
@source law_id=010817 mst=292487 ef_yd=20261209 article=234 block_sha256=34a48d3cf5969140f736576108a53c07bb7df1485aacb52a3848cad0d3481d4a
법 제207조와 그 위임을 받은 시행령 제234조.
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_207

structure EstablishmentTrigger where
  actorIsCollectiveInvestmentManager : Bool
  actorEstablishesInvestmentLlc : Bool

def appliesManagerEstablishingInvestmentLlc (t : EstablishmentTrigger) : Bool :=
  t.actorIsCollectiveInvestmentManager && t.actorEstablishesInvestmentLlc

example : appliesManagerEstablishingInvestmentLlc ⟨true, true⟩ = true := by decide
example : appliesManagerEstablishingInvestmentLlc ⟨true, false⟩ = false := by decide
example : appliesManagerEstablishingInvestmentLlc ⟨false, true⟩ = false := by decide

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

def decree234RequiredMattersRecorded (f : Decree234ArticlesFacts) : Bool :=
  f.investmentLlcKindUnderArt229ClassificationRecorded &&
  f.investmentTargetAssetsRecorded &&
  (f.mixedAssetCollectiveInvestmentSchemeUnderArt229Item4 || f.principalInvestmentTargetAssetsSeparatelyRecorded) &&
  f.equitySecuritiesAdditionalIssuanceAndCancellationMattersRecorded &&
  (!f.durationOrDissolutionGroundsFixed || f.fixedDurationOrDissolutionGroundsContentRecorded) &&
  f.investmentLlcPropertyValuationAndBasePriceCalculationMattersRecorded &&
  f.distributionOfAssetsEtcOtherThanProfitMattersRecorded &&
  f.outlineOfBusinessEntrustmentContractsToBeConcludedWithManagerTrusteeAndGeneralAdministrationCompanyIncludingRemunerationAndOtherFeesCalculationMethodPaymentMethodAndTimingRecorded &&
  f.managerAndTrusteeChangeMattersIncludingChangeCausesChangeProceduresLossCompensationAndDamagesEtcRecorded &&
  f.articlesOfIncorporationChangeMattersRecorded &&
  f.investmentLlcAccountingPeriodRecorded &&
  f.articlesOfIncorporationPreparationDateRecorded &&
  f.fscNotifiedMemberProtectionMattersRecorded

example : decree234RequiredMattersRecorded ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : decree234RequiredMattersRecorded ⟨true, true, false, false, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide
example : decree234RequiredMattersRecorded ⟨true, true, true, false, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : decree234RequiredMattersRecorded ⟨true, true, false, true, true, true, false, true, true, true, true, true, true, true, true⟩ = false := by decide
example : decree234RequiredMattersRecorded ⟨true, true, false, true, true, false, false, true, true, true, true, true, true, true, true⟩ = true := by decide
example : decree234RequiredMattersRecorded ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, false⟩ = false := by decide

structure ArticlesOfIncorporationMatters where
  purposeRecorded : Bool
  tradeNameRecorded : Bool
  corporateDirectorUnderArt209Para1TradeNameAndBusinessRegistrationNumberRecorded : Bool
  companyLocationRecorded : Bool
  investmentLlcPropertyOperationAndManagementMattersRecorded : Bool
  profitDistributionAndRedemptionMattersRecorded : Bool
  disclosureAndReportsMattersRecorded : Bool

def articlesRequiredMattersRecorded (m : ArticlesOfIncorporationMatters) (d : Decree234ArticlesFacts) : Bool :=
  m.purposeRecorded && m.tradeNameRecorded &&
  m.corporateDirectorUnderArt209Para1TradeNameAndBusinessRegistrationNumberRecorded &&
  m.companyLocationRecorded &&
  m.investmentLlcPropertyOperationAndManagementMattersRecorded &&
  m.profitDistributionAndRedemptionMattersRecorded &&
  m.disclosureAndReportsMattersRecorded &&
  decree234RequiredMattersRecorded d

example : articlesRequiredMattersRecorded ⟨true, true, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : articlesRequiredMattersRecorded ⟨true, true, false, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide
example : articlesRequiredMattersRecorded ⟨true, true, true, true, true, true, true⟩ ⟨false, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide

structure Para1ArticlesFacts where
  managerPreparedArticlesOfIncorporation : Bool
  managerAffixedNameAndSealToArticles : Bool
  managerSignedArticles : Bool

def para1ArticlesPreparationSatisfied (t : EstablishmentTrigger) (f : Para1ArticlesFacts) (m : ArticlesOfIncorporationMatters) (d : Decree234ArticlesFacts) : Bool :=
  !(appliesManagerEstablishingInvestmentLlc t) ||
  (f.managerPreparedArticlesOfIncorporation && articlesRequiredMattersRecorded m d &&
    (f.managerAffixedNameAndSealToArticles || f.managerSignedArticles))

example : para1ArticlesPreparationSatisfied ⟨true, true⟩ ⟨true, true, false⟩ ⟨true, true, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : para1ArticlesPreparationSatisfied ⟨true, true⟩ ⟨true, false, true⟩ ⟨true, true, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : para1ArticlesPreparationSatisfied ⟨true, true⟩ ⟨true, false, false⟩ ⟨true, true, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide
example : para1ArticlesPreparationSatisfied ⟨true, true⟩ ⟨false, true, true⟩ ⟨true, true, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide
example : para1ArticlesPreparationSatisfied ⟨true, true⟩ ⟨true, true, true⟩ ⟨true, false, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide
example : para1ArticlesPreparationSatisfied ⟨false, true⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩ = true := by decide

structure Para2ContributionFacts where
  managerPaidContributionAtInvestmentLlcEstablishmentAfterPreparingArticles : Bool
  contributionPaidInMoney : Bool

def para2ContributionPaymentSatisfied (t : EstablishmentTrigger) (f : Para2ContributionFacts) : Bool :=
  !(appliesManagerEstablishingInvestmentLlc t) ||
  (f.managerPaidContributionAtInvestmentLlcEstablishmentAfterPreparingArticles && f.contributionPaidInMoney)

example : para2ContributionPaymentSatisfied ⟨true, true⟩ ⟨true, true⟩ = true := by decide
example : para2ContributionPaymentSatisfied ⟨true, true⟩ ⟨true, false⟩ = false := by decide
example : para2ContributionPaymentSatisfied ⟨true, true⟩ ⟨false, true⟩ = false := by decide
example : para2ContributionPaymentSatisfied ⟨true, false⟩ ⟨false, false⟩ = true := by decide

def withinTwoWeeks (elapsedWeeksRoundedUpSinceContributionAmountPaid : Nat) : Bool :=
  decide (elapsedWeeksRoundedUpSinceContributionAmountPaid ≤ 2)

example : withinTwoWeeks 2 = true := by decide
example : withinTwoWeeks 3 = false := by decide

structure Para3RegisteredMatters where
  para1Items1To4PurposeTradeNameCorporateDirectorTradeNameAndBusinessRegistrationNumberAndCompanyLocationRegistered : Bool
  durationOrDissolutionGroundsOfInvestmentLlcFixedByArticles : Bool
  fixedDurationOrDissolutionGroundsContentRegistered : Bool

def para3RegisteredMattersSatisfied (r : Para3RegisteredMatters) : Bool :=
  r.para1Items1To4PurposeTradeNameCorporateDirectorTradeNameAndBusinessRegistrationNumberAndCompanyLocationRegistered &&
  (!r.durationOrDissolutionGroundsOfInvestmentLlcFixedByArticles || r.fixedDurationOrDissolutionGroundsContentRegistered)

example : para3RegisteredMattersSatisfied ⟨true, true, true⟩ = true := by decide
example : para3RegisteredMattersSatisfied ⟨true, false, false⟩ = true := by decide
example : para3RegisteredMattersSatisfied ⟨true, true, false⟩ = false := by decide
example : para3RegisteredMattersSatisfied ⟨false, false, false⟩ = false := by decide

structure Decree234RegistrationDocuments where
  articlesOfIncorporationAttached : Bool
  certificateOfContributionPaymentAndCustodyByBankAndOtherFinancialInstitutionInChargeOfContributionPaymentAttached : Bool

def decree234RegistrationDocumentsAttached (d : Decree234RegistrationDocuments) : Bool :=
  d.articlesOfIncorporationAttached &&
  d.certificateOfContributionPaymentAndCustodyByBankAndOtherFinancialInstitutionInChargeOfContributionPaymentAttached

example : decree234RegistrationDocumentsAttached ⟨true, true⟩ = true := by decide
example : decree234RegistrationDocumentsAttached ⟨true, false⟩ = false := by decide
example : decree234RegistrationDocumentsAttached ⟨false, true⟩ = false := by decide

structure Para3RegistrationFacts where
  managerMadeEstablishmentRegistration : Bool
  registrationMadeWithinTwoWeeksFromDateContributionAmountPaid : Bool

def para3EstablishmentRegistrationSatisfied (t : EstablishmentTrigger) (f : Para3RegistrationFacts) (r : Para3RegisteredMatters) (docs : Decree234RegistrationDocuments) : Bool :=
  !(appliesManagerEstablishingInvestmentLlc t) ||
  (f.managerMadeEstablishmentRegistration && f.registrationMadeWithinTwoWeeksFromDateContributionAmountPaid &&
    para3RegisteredMattersSatisfied r && decree234RegistrationDocumentsAttached docs)

example : para3EstablishmentRegistrationSatisfied ⟨true, true⟩ ⟨true, true⟩ ⟨true, false, false⟩ ⟨true, true⟩ = true := by decide
example : para3EstablishmentRegistrationSatisfied ⟨true, true⟩ ⟨true, false⟩ ⟨true, false, false⟩ ⟨true, true⟩ = false := by decide
example : para3EstablishmentRegistrationSatisfied ⟨true, true⟩ ⟨true, true⟩ ⟨true, true, false⟩ ⟨true, true⟩ = false := by decide
example : para3EstablishmentRegistrationSatisfied ⟨true, true⟩ ⟨true, true⟩ ⟨true, false, false⟩ ⟨true, false⟩ = false := by decide
example : para3EstablishmentRegistrationSatisfied ⟨true, true⟩ ⟨false, true⟩ ⟨true, false, false⟩ ⟨true, true⟩ = false := by decide
example : para3EstablishmentRegistrationSatisfied ⟨false, false⟩ ⟨false, false⟩ ⟨false, false, false⟩ ⟨false, false⟩ = true := by decide

structure Para4ContributionObjectFacts where
  contributionByInvestmentLlcMember : Bool
  objectOfMemberContributionIsMoney : Bool

def para4ContributionObjectSatisfied (f : Para4ContributionObjectFacts) : Bool :=
  !f.contributionByInvestmentLlcMember || f.objectOfMemberContributionIsMoney

example : para4ContributionObjectSatisfied ⟨true, true⟩ = true := by decide
example : para4ContributionObjectSatisfied ⟨true, false⟩ = false := by decide
example : para4ContributionObjectSatisfied ⟨false, false⟩ = true := by decide

structure Para5MemberJoiningFacts where
  actorIsInvestmentLlc : Bool
  beforeRegistrationUnderArt182 : Bool
  personOtherThanCollectiveInvestmentManagerMadeToJoinAsMember : Bool

def para5PreRegistrationMemberRestrictionSatisfied (f : Para5MemberJoiningFacts) : Bool :=
  !(f.actorIsInvestmentLlc && f.beforeRegistrationUnderArt182) ||
  !f.personOtherThanCollectiveInvestmentManagerMadeToJoinAsMember

example : para5PreRegistrationMemberRestrictionSatisfied ⟨true, true, false⟩ = true := by decide
example : para5PreRegistrationMemberRestrictionSatisfied ⟨true, true, true⟩ = false := by decide
example : para5PreRegistrationMemberRestrictionSatisfied ⟨true, false, true⟩ = true := by decide

end KR.Act_010513.Art_207
