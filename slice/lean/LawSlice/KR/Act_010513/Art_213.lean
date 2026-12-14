/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=213 block_sha256=1a27164ef10ca099ca9d1a94a22132eac3ebcb5e6b26efa9876d82f4775b521f
@source law_id=010817 mst=292487 ef_yd=20261209 article=236 block_sha256=d01a7fccc621e97bf143ab748ab5bd03d6a37e6136613207049df0a5836c6a74
법 제213조(투자합자회사의 설립 등)와 그 위임을 받은 시행령 제236조.
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_213

structure EstablishmentTrigger where
  actorIsCollectiveInvestmentManager : Bool
  actorEstablishesInvestmentLimitedPartnership : Bool

def appliesManagerEstablishingInvestmentLimitedPartnership (t : EstablishmentTrigger) : Bool :=
  t.actorIsCollectiveInvestmentManager && t.actorEstablishesInvestmentLimitedPartnership

example : appliesManagerEstablishingInvestmentLimitedPartnership ⟨true, true⟩ = true := by decide
example : appliesManagerEstablishingInvestmentLimitedPartnership ⟨true, false⟩ = false := by decide
example : appliesManagerEstablishingInvestmentLimitedPartnership ⟨false, true⟩ = false := by decide

structure Decree236ArticlesFacts where
  investmentLimitedPartnershipKindUnderArt229ClassificationRecorded : Bool
  investmentTargetAssetsRecorded : Bool
  mixedAssetCollectiveInvestmentSchemeUnderArt229Item4 : Bool
  principalInvestmentTargetAssetsSeparatelyRecorded : Bool
  equitySecuritiesIssuanceAndCancellationMattersRecorded : Bool
  durationOrDissolutionGroundsFixed : Bool
  fixedDurationOrDissolutionGroundsContentRecorded : Bool
  investmentLimitedPartnershipPropertyValuationAndBasePriceCalculationMattersRecorded : Bool
  distributionOfAssetsEtcOtherThanProfitMattersRecorded : Bool
  outlineOfBusinessEntrustmentContractsToBeConcludedWithManagerTrusteeAndGeneralAdministrationCompanyIncludingRemunerationAndOtherFeesCalculationMethodPaymentMethodAndTimingRecorded : Bool
  managerAndTrusteeChangeMattersIncludingChangeCausesChangeProceduresLossCompensationAndDamagesEtcRecorded : Bool
  articlesOfIncorporationChangeMattersRecorded : Bool
  investmentLimitedPartnershipAccountingPeriodRecorded : Bool
  articlesOfIncorporationPreparationDateRecorded : Bool
  fscNotifiedMemberProtectionMattersRecorded : Bool

def decree236RequiredMattersRecorded (f : Decree236ArticlesFacts) : Bool :=
  f.investmentLimitedPartnershipKindUnderArt229ClassificationRecorded &&
  f.investmentTargetAssetsRecorded &&
  (f.mixedAssetCollectiveInvestmentSchemeUnderArt229Item4 || f.principalInvestmentTargetAssetsSeparatelyRecorded) &&
  f.equitySecuritiesIssuanceAndCancellationMattersRecorded &&
  (!f.durationOrDissolutionGroundsFixed || f.fixedDurationOrDissolutionGroundsContentRecorded) &&
  f.investmentLimitedPartnershipPropertyValuationAndBasePriceCalculationMattersRecorded &&
  f.distributionOfAssetsEtcOtherThanProfitMattersRecorded &&
  f.outlineOfBusinessEntrustmentContractsToBeConcludedWithManagerTrusteeAndGeneralAdministrationCompanyIncludingRemunerationAndOtherFeesCalculationMethodPaymentMethodAndTimingRecorded &&
  f.managerAndTrusteeChangeMattersIncludingChangeCausesChangeProceduresLossCompensationAndDamagesEtcRecorded &&
  f.articlesOfIncorporationChangeMattersRecorded &&
  f.investmentLimitedPartnershipAccountingPeriodRecorded &&
  f.articlesOfIncorporationPreparationDateRecorded &&
  f.fscNotifiedMemberProtectionMattersRecorded

example : decree236RequiredMattersRecorded ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : decree236RequiredMattersRecorded ⟨true, true, false, false, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide
example : decree236RequiredMattersRecorded ⟨true, true, true, false, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : decree236RequiredMattersRecorded ⟨true, true, false, true, true, true, false, true, true, true, true, true, true, true, true⟩ = false := by decide
example : decree236RequiredMattersRecorded ⟨true, true, false, true, true, false, false, true, true, true, true, true, true, true, true⟩ = true := by decide

structure ArticlesOfIncorporationMatters where
  purposeRecorded : Bool
  tradeNameRecorded : Bool
  managingPartnerTradeNameAndBusinessRegistrationNumberRecorded : Bool
  companyLocationRecorded : Bool
  investmentLimitedPartnershipPropertyOperationAndManagementMattersRecorded : Bool
  profitDistributionAndRedemptionMattersRecorded : Bool
  disclosureAndReportsMattersRecorded : Bool

def articlesRequiredMattersRecorded (m : ArticlesOfIncorporationMatters) (d : Decree236ArticlesFacts) : Bool :=
  m.purposeRecorded && m.tradeNameRecorded &&
  m.managingPartnerTradeNameAndBusinessRegistrationNumberRecorded &&
  m.companyLocationRecorded &&
  m.investmentLimitedPartnershipPropertyOperationAndManagementMattersRecorded &&
  m.profitDistributionAndRedemptionMattersRecorded &&
  m.disclosureAndReportsMattersRecorded &&
  decree236RequiredMattersRecorded d

example : articlesRequiredMattersRecorded ⟨true, true, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : articlesRequiredMattersRecorded ⟨true, true, false, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide
example : articlesRequiredMattersRecorded ⟨true, true, true, true, true, true, true⟩ ⟨false, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide

structure Para1ArticlesFacts where
  managerPreparedArticlesOfIncorporation : Bool
  oneGeneralPartnerAffixedNameAndSealOrSignedArticles : Bool
  oneLimitedPartnerAffixedNameAndSealOrSignedArticles : Bool

def para1ArticlesPreparationSatisfied (t : EstablishmentTrigger) (f : Para1ArticlesFacts) (m : ArticlesOfIncorporationMatters) (d : Decree236ArticlesFacts) : Bool :=
  !(appliesManagerEstablishingInvestmentLimitedPartnership t) ||
  (f.managerPreparedArticlesOfIncorporation && articlesRequiredMattersRecorded m d &&
    f.oneGeneralPartnerAffixedNameAndSealOrSignedArticles &&
    f.oneLimitedPartnerAffixedNameAndSealOrSignedArticles)

example : para1ArticlesPreparationSatisfied ⟨true, true⟩ ⟨true, true, true⟩ ⟨true, true, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : para1ArticlesPreparationSatisfied ⟨true, true⟩ ⟨true, true, false⟩ ⟨true, true, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide
example : para1ArticlesPreparationSatisfied ⟨true, true⟩ ⟨false, true, true⟩ ⟨true, true, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide
example : para1ArticlesPreparationSatisfied ⟨false, true⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩ = true := by decide

structure Para2ContributionFacts where
  managerPaidContributionAtInvestmentLimitedPartnershipEstablishmentAfterPreparingArticles : Bool
  contributionPaidInMoney : Bool

def para2ContributionPaymentSatisfied (t : EstablishmentTrigger) (f : Para2ContributionFacts) : Bool :=
  !(appliesManagerEstablishingInvestmentLimitedPartnership t) ||
  (f.managerPaidContributionAtInvestmentLimitedPartnershipEstablishmentAfterPreparingArticles && f.contributionPaidInMoney)

example : para2ContributionPaymentSatisfied ⟨true, true⟩ ⟨true, true⟩ = true := by decide
example : para2ContributionPaymentSatisfied ⟨true, true⟩ ⟨true, false⟩ = false := by decide
example : para2ContributionPaymentSatisfied ⟨true, true⟩ ⟨false, true⟩ = false := by decide
example : para2ContributionPaymentSatisfied ⟨true, false⟩ ⟨false, false⟩ = true := by decide

def withinTwoWeeks (elapsedWeeksRoundedUpSinceContributionAmountPaid : Nat) : Bool :=
  decide (elapsedWeeksRoundedUpSinceContributionAmountPaid ≤ 2)

example : withinTwoWeeks 2 = true := by decide
example : withinTwoWeeks 3 = false := by decide

structure Para3RegisteredMatters where
  para1Items1To4PurposeTradeNameManagingPartnerTradeNameAndBusinessRegistrationNumberAndCompanyLocationRegistered : Bool
  durationOrDissolutionGroundsFixedInArticles : Bool
  fixedDurationOrDissolutionGroundsContentRegistered : Bool

def para3RegisteredMattersSatisfied (m : Para3RegisteredMatters) : Bool :=
  m.para1Items1To4PurposeTradeNameManagingPartnerTradeNameAndBusinessRegistrationNumberAndCompanyLocationRegistered &&
  (!m.durationOrDissolutionGroundsFixedInArticles || m.fixedDurationOrDissolutionGroundsContentRegistered)

example : para3RegisteredMattersSatisfied ⟨true, true, true⟩ = true := by decide
example : para3RegisteredMattersSatisfied ⟨true, false, false⟩ = true := by decide
example : para3RegisteredMattersSatisfied ⟨true, true, false⟩ = false := by decide
example : para3RegisteredMattersSatisfied ⟨false, false, false⟩ = false := by decide

structure Decree236RegistrationDocuments where
  articlesOfIncorporationAttached : Bool
  certificateOfPaymentAndCustodyOfContributionFromBankOrFinancialInstitutionEntrustedWithPaymentAttached : Bool

def decree236RegistrationDocumentsAttached (d : Decree236RegistrationDocuments) : Bool :=
  d.articlesOfIncorporationAttached &&
  d.certificateOfPaymentAndCustodyOfContributionFromBankOrFinancialInstitutionEntrustedWithPaymentAttached

example : decree236RegistrationDocumentsAttached ⟨true, true⟩ = true := by decide
example : decree236RegistrationDocumentsAttached ⟨true, false⟩ = false := by decide
example : decree236RegistrationDocumentsAttached ⟨false, true⟩ = false := by decide

structure Para3RegistrationFacts where
  establishmentRegistrationMade : Bool
  registrationMadeWithinTwoWeeksFromDateContributionAmountPaid : Bool

def para3EstablishmentRegistrationSatisfied (t : EstablishmentTrigger) (f : Para3RegistrationFacts) (m : Para3RegisteredMatters) (d : Decree236RegistrationDocuments) : Bool :=
  !(appliesManagerEstablishingInvestmentLimitedPartnership t) ||
  (f.establishmentRegistrationMade &&
    f.registrationMadeWithinTwoWeeksFromDateContributionAmountPaid &&
    para3RegisteredMattersSatisfied m &&
    decree236RegistrationDocumentsAttached d)

example : para3EstablishmentRegistrationSatisfied ⟨true, true⟩ ⟨true, true⟩ ⟨true, false, false⟩ ⟨true, true⟩ = true := by decide
example : para3EstablishmentRegistrationSatisfied ⟨true, true⟩ ⟨true, false⟩ ⟨true, false, false⟩ ⟨true, true⟩ = false := by decide
example : para3EstablishmentRegistrationSatisfied ⟨true, true⟩ ⟨true, true⟩ ⟨true, true, false⟩ ⟨true, true⟩ = false := by decide
example : para3EstablishmentRegistrationSatisfied ⟨true, true⟩ ⟨true, true⟩ ⟨true, false, false⟩ ⟨true, false⟩ = false := by decide
example : para3EstablishmentRegistrationSatisfied ⟨false, true⟩ ⟨false, false⟩ ⟨false, false, false⟩ ⟨false, false⟩ = true := by decide

structure Para4ContributionObjectFacts where
  contributionMadeByInvestmentLimitedPartnershipMember : Bool
  contributionObjectIsMoney : Bool

def para4ContributionObjectSatisfied (f : Para4ContributionObjectFacts) : Bool :=
  !f.contributionMadeByInvestmentLimitedPartnershipMember || f.contributionObjectIsMoney

example : para4ContributionObjectSatisfied ⟨true, true⟩ = true := by decide
example : para4ContributionObjectSatisfied ⟨true, false⟩ = false := by decide
example : para4ContributionObjectSatisfied ⟨false, false⟩ = true := by decide

structure Para5MemberJoiningFacts where
  actorIsInvestmentLimitedPartnership : Bool
  beforeRegistrationUnderActArt182 : Bool
  personOtherThanMemberUnderPara1JoinedAsMember : Bool

def para5PreRegistrationMemberRestrictionSatisfied (f : Para5MemberJoiningFacts) : Bool :=
  !(f.actorIsInvestmentLimitedPartnership && f.beforeRegistrationUnderActArt182) ||
  !f.personOtherThanMemberUnderPara1JoinedAsMember

example : para5PreRegistrationMemberRestrictionSatisfied ⟨true, true, false⟩ = true := by decide
example : para5PreRegistrationMemberRestrictionSatisfied ⟨true, true, true⟩ = false := by decide
example : para5PreRegistrationMemberRestrictionSatisfied ⟨true, false, true⟩ = true := by decide
example : para5PreRegistrationMemberRestrictionSatisfied ⟨false, true, true⟩ = true := by decide

end KR.Act_010513.Art_213
