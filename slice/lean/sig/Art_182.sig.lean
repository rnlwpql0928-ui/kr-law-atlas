import LawSlice.Basic

namespace KR.Act_010513.Art_182

inductive FundForm where
  | trust
  | company
  | limitedCompany
  | limitedPartnershipCompany
  | limitedLiabilityCompany
  | limitedPartnership
  | anonymousPartnership
  deriving DecidableEq, Repr, Inhabited

structure Registrant where
  form : FundForm
  isCollectiveInvestmentManagerOfFund : Bool
  isRelevantInvestmentCompanyEtc : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#182-1 KR:act:010513:20261209#182-3 KR:act:010513:20261209#182-8
def registrationActor (r : Registrant) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-1
def registrationRequired (r : Registrant) (fundSetUpOrEstablished : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-3
def registrationApplicationRequired (r : Registrant) (intendsToRegisterFund : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-3
def registrationApplicationSubmissionMet (r : Registrant) (intendsToRegisterFund submittedApplicationToFsc : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211-5 KR:act:010513:20261209#182-1 KR:act:010513:20261209#182-3
def deemedRegistration (r : Registrant) (submittedRegistrationApplicationWithSecuritiesRegistrationStatement securitiesRegistrationStatementEffective : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-1 KR:decree:010817:20261209#211-5
def registrationDutyMet (r : Registrant) (fundSetUpOrEstablished registeredWithFsc submittedApplicationWithSecuritiesStatement securitiesStatementEffective : Bool) : Bool :=
  BODY

structure SuspensionFacts where
  fundAssetManagingCollectiveInvestmentManagerSuspended : Bool
  fundAssetHoldingAndManagingTrusteeSuspended : Bool
  fundSecuritiesSellingDealerOrBrokerSuspended : Bool
  generalAdministratorDelegatedArticle184Paragraph6WorkByThatInvestmentCompanySuspended : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#182-2-1 KR:act:010513:20261209#182-2-1-1 KR:act:010513:20261209#182-2-1-2 KR:act:010513:20261209#182-2-1-3 KR:act:010513:20261209#182-2-1-4
def noRelevantBusinessSuspension (form : FundForm) (f : SuspensionFacts) : Bool :=
  BODY

structure OtherFundRatioFacts where
  otherFundManagedBySameManager : Bool
  canRaiseAdditionalInvestmentDuringExistence : Bool
  isPrivateCollectiveInvestmentScheme : Bool
  oneYearHasPassedSinceSetupOrEstablishment : Bool
  principalBelowFiftyEok : Bool
  fundDesignatedByFscNotice : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#209-0-1-2
def oneYearHasPassed (completedYearsSinceSetupOrEstablishment : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#209-0-1-2
def principalBelowFiftyEok (principalWon : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#209-0-1-2
def ratioDenominatorMember (f : OtherFundRatioFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#209-0-1-2
def ratioNumeratorMember (f : OtherFundRatioFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#209-0-1-2
def fscDesignatedPrincipalBelowFiftyEokFundRatioAmongSameManagerOtherNonPrivateFundsOpenToAdditionalInvestmentDuringExistenceAfterOneYearSinceSetupOrEstablishmentAtMostFivePerHundred (numerator denominator : Nat) : Bool :=
  BODY

structure PurchasePlanFacts where
  purchasePlanForSecuritiesOfFundToBeRegisteredEstablishedByThatManagerOrItsMajorShareholdersAffiliatesOrProspectusSpecifiedFundAssetManagers : Bool
  purchasePlanMeetsFscNoticeScaleAndPeriodEtc : Bool
  deriving Inhabited

structure ContributionPlanFacts where
  contributionPlanForFundToBeRegisteredEstablishedByThatManagerOrItsMajorShareholdersAffiliatesOrProspectusSpecifiedFundAssetManagers : Bool
  contributionPlanMeetsFscNoticeScaleAndPeriodEtc : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#209-0-1-1
def purchasePlanRequirementMet (f : PurchasePlanFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#209-0-1_2-3 KR:decree:010817:20261209#209-0-2-2 KR:decree:010817:20261209#209-0-1-1
def contributionPlanRequirementMet (f : ContributionPlanFacts) : Bool :=
  BODY

structure RatioExceptionFacts where
  lowRiskOfHarmingSoundTradingOrderAndInvestorProtection : Bool
  fscNoticeCase : Bool
  fscDesignatedPrincipalBelowFiftyEokFundRatioAmongSameManagerOtherNonPrivateFundsOpenToAdditionalInvestmentDuringExistenceAfterOneYearSinceSetupOrEstablishmentAtMostFivePerHundred : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#209-0-1 KR:decree:010817:20261209#209-0-1-2
def ratioRequirementOrException (f : RatioExceptionFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#209-0-1
def trustRequirements209 (plan : PurchasePlanFacts) (ratio : RatioExceptionFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#209-0-1_2-2
def companyCapitalRequirement (capitalAtApplicationWon fscNoticeAmountWon : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#209-0-2-1
def otherCapitalOrContributionRequirement (capitalOrContributionAtApplicationWon fscNoticeAmountWon : Nat) : Bool :=
  BODY

structure Decree209Facts where
  foreignFundRegisteredUnderAct279Paragraph2Item1 : Bool
  purchasePlan : PurchasePlanFacts
  contributionPlan : ContributionPlanFacts
  ratio : RatioExceptionFacts
  supervisoryDirectorDisqualifiedUnderGovernanceActArticle5Paragraph1 : Bool
  companyCapitalRequirementMet : Bool
  otherCapitalOrContributionRequirementMet : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#209-0-1_2-3 KR:decree:010817:20261209#209-0-2-2
def contributionAndRatioRequirements (plan : ContributionPlanFacts) (ratio : RatioExceptionFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#209-0-1_2
def companyRequirements209 (f : Decree209Facts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#209-0-2
def otherFormRequirements209 (f : Decree209Facts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#209-0 KR:act:010513:20261209#182-2-4
def decree209Requirements (form : FundForm) (f : Decree209Facts) : Bool :=
  BODY

structure RegistrationRequirementsFacts where
  suspension : SuspensionFacts
  fundLawfullySetUpOrEstablishedUnderAct : Bool
  fundRulesViolateLawOrRegulations : Bool
  fundRulesClearlyHarmInvestorInterests : Bool
  decree : Decree209Facts
  deriving Inhabited

-- nodes: KR:act:010513:20261209#182-2-3
def fundRulesRequirementMet (fundRulesViolateLawOrRegulations fundRulesClearlyHarmInvestorInterests : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-2 KR:act:010513:20261209#182-2-4
def registrationRequirements (form : FundForm) (f : RegistrationRequirementsFacts) : Bool :=
  BODY

structure ReviewPeriodFacts where
  waitingForNecessaryDataFromOtherInstitutionsEtcToCheckRegistrationRequirements : Bool
  periodForCorrectionOfApplicationDefectsRequestedUnder182Paragraph4 : Bool
  deriving Inhabited

-- nodes: KR:rule:010820:20261020#19-0 KR:rule:010820:20261020#19-0-1 KR:rule:010820:20261020#19-0-2
def rule19ExcludedPeriod (f : ReviewPeriodFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-5
def excludedFromReviewPeriod (f : ReviewPeriodFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-4
def reviewPeriodWithinTwentyDays (countedReviewDays : Nat) : Bool :=
  BODY

structure DecisionNoticeFacts where
  isFsc : Bool
  receivedRegistrationApplication : Bool
  reviewedRegistrationApplicationContents : Bool
  decidedWhetherToRegister : Bool
  withinTwentyCountedReviewDaysExcludingRule19Periods : Bool
  notifiedApplicantInWritingOfResultAndReasons : Bool
  withoutDelay : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#182-4
def reviewDecisionNoticeDutyMet (f : DecisionNoticeFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-4
def correctionMayBeRequested (isFsc receivedRegistrationApplication applicationHasDefects : Bool) : Bool :=
  BODY

structure RefusalFacts where
  isFsc : Bool
  decidingWhetherToRegister : Bool
  registrationApplicationFalselyPrepared : Bool
  correctionRequestedUnderParagraph4 : Bool
  correctionRequestPerformed : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#182-6 KR:act:010513:20261209#182-6-1 KR:act:010513:20261209#182-6-2 KR:act:010513:20261209#182-6-3
def registrationRefusalGroundExists (form : FundForm) (requirements : RegistrationRequirementsFacts) (f : RefusalFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-6
def registrationRefusalProhibited (form : FundForm) (requirements : RegistrationRequirementsFacts) (f : RefusalFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-6
def refusalConstraintMet (form : FundForm) (requirements : RegistrationRequirementsFacts) (f : RefusalFacts) (refusedRegistration : Bool) : Bool :=
  BODY

structure PublicityFacts where
  isFsc : Bool
  decidedRegistrationUnderParagraph4 : Bool
  enteredNecessaryItemsInFundRegister : Bool
  announcedRegistrationContentsOnWebsiteEtc : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#182-7
def registrationPublicityDutyMet (f : PublicityFacts) : Bool :=
  BODY

structure ChangeExceptionFacts where
  changedRegisteredMattersPursuantToActAndDecreeAmendments : Bool
  changedRegisteredMattersPursuantToFscOrder : Bool
  changedRegisteredMattersMinorAsDesignatedByFscNotice : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#210-0 KR:decree:010817:20261209#210-0-1
def decree210Exception (f : ChangeExceptionFacts) : Bool :=
  BODY

structure ChangeRegistrationFacts where
  registeredMattersUnderParagraph1Changed : Bool
  noRiskOfHarmingInvestorProtection : Bool
  exceptionFacts : ChangeExceptionFacts
  deriving Inhabited

-- nodes: KR:act:010513:20261209#182-8
def changeRegistrationRequired (r : Registrant) (f : ChangeRegistrationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-8
def changeWithinTwoWeeks (statutorilyCountedElapsedDays : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211-6 KR:act:010513:20261209#182-8
def deemedChangeApplicationSubmitted (r : Registrant) (submittedCorrectionStatementUnder122Paragraph1 : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211-6 KR:act:010513:20261209#182-8
def deemedChangeRegistered (r : Registrant) (submittedCorrectionStatementUnder122Paragraph1 correctionStatementEffective : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-8 KR:decree:010817:20261209#211-6
def changeRegistrationDutyMet (r : Registrant) (f : ChangeRegistrationFacts) (registeredChangeWithFscWithinTwoWeeks submittedCorrectionStatementUnder122Paragraph1 correctionStatementEffectiveWithinTwoWeeks : Bool) : Bool :=
  BODY

structure ApplicationEntries where
  fundNameEnteredInRegistrationApplication : Bool
  investmentPurposeAndPolicyAndStrategyEnteredInRegistrationApplication : Bool
  rightsAndInvestmentRiskFactorsEnteredInRegistrationApplication : Bool
  managementCompensationAndSalesFeesAndSalesCompensationAndOtherCostsEnteredInRegistrationApplication : Bool
  contributionDetailsEnteredInRegistrationApplication : Bool
  financialDetailsEnteredInRegistrationApplication : Bool
  collectiveInvestmentManagerDetailsEnteredInRegistrationApplication : Bool
  promotersAndSupervisoryDirectorsDetailsEnteredInRegistrationApplication : Bool
  investmentManagementPersonnelDetailsEnteredInRegistrationApplication : Bool
  fundAssetManagementDetailsEnteredInRegistrationApplication : Bool
  fundSecuritiesSaleAndRedemptionDetailsEnteredInRegistrationApplication : Bool
  fundAssetValuationAndDisclosureEtcEnteredInRegistrationApplication : Bool
  profitLossDistributionAndTaxationEnteredInRegistrationApplication : Bool
  trusteeDetailsEnteredInRegistrationApplication : Bool
  hasGeneralAdministrator : Bool
  generalAdministratorDetailsEnteredInRegistrationApplication : Bool
  hasArticle42Delegation : Bool
  article42DelegationDetailsEnteredInRegistrationApplication : Bool
  additionalItemsDesignatedByFscNoticeEntered : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#211-1-5
def contributionEntryMet (form : FundForm) (contributionDetailsEnteredInRegistrationApplication : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211-1-7
def managerEntryMet (form : FundForm) (managerDetailsEntered promotersAndSupervisoryDirectorsDetailsEnteredInRegistrationApplication : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211-1-13
def trusteeAndAdministratorEntryMet (trusteeDetailsEnteredInRegistrationApplication hasGeneralAdministrator generalAdministratorDetailsEnteredInRegistrationApplication : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211-1-14
def delegationEntryMet (hasArticle42Delegation article42DelegationDetailsEnteredInRegistrationApplication : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211-1
def applicationEntriesComplete (form : FundForm) (f : ApplicationEntries) : Bool :=
  BODY

structure AttachmentFacts where
  fundRulesIncludingAnnexesAttachedToRegistrationApplication : Bool
  formationCanBeVerifiedByCorporateRegistryCertificate : Bool
  documentEquivalentToCorporateRegistryCertificateProvingCorporateFormationAttachedToRegistrationApplication : Bool
  proofOfContributionPaymentAttachedToRegistrationApplication : Bool
  managerDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication : Bool
  trusteeDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication : Bool
  sameTrusteeContractCopyIncludingAnnexesAlreadyAttachedAndSubmittedInFiscalYear : Bool
  hasGeneralAdministratorDelegationContract : Bool
  generalAdministratorDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication : Bool
  sameAdministratorContractCopyIncludingAnnexesAlreadyAttachedAndSubmittedInFiscalYear : Bool
  hasArticle42DelegateContract : Bool
  article42DelegateContractCopyIncludingAnnexesAttached : Bool
  applicablePlanDocumentUnder209AttachedToRegistrationApplication : Bool
  additionalDocumentsDesignatedByFscNoticeAttached : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#211-2-2
def formationProofAttachmentMet (form : FundForm) (f : AttachmentFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211-2-3
def contributionPaymentProofMet (form : FundForm) (f : AttachmentFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211-2-4-1
def managerContractAttachmentMet (form : FundForm) (f : AttachmentFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211-2-4-2 KR:decree:010817:20261209#211-2-4
def trusteeContractAttachmentMet (f : AttachmentFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211-2-4-3 KR:decree:010817:20261209#211-2-4
def administratorContractAttachmentMet (f : AttachmentFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211-2-4-4
def delegateContractAttachmentMet (f : AttachmentFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211-2-4
def delegationContractAttachmentsMet (form : FundForm) (f : AttachmentFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#209-0-1 KR:decree:010817:20261209#209-0-1_2 KR:decree:010817:20261209#209-0-2 KR:decree:010817:20261209#211-2-5
def planRequiredUnder209 (form : FundForm) (foreignFundRegisteredUnderAct279Paragraph2Item1 : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211-2-5
def planAttachmentRequirementMet (form : FundForm) (foreignFundRegisteredUnderAct279Paragraph2Item1 : Bool) (f : AttachmentFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211-2
def applicationAttachmentsComplete (form : FundForm) (foreignFundRegisteredUnderAct279Paragraph2Item1 : Bool) (f : AttachmentFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211-2
def registryCertificateCheckDutyMet (isFsc registrationApplicationUnderParagraph1 checkedCorporateRegistryCertificateViaAdministrativeInformationSharing : Bool) : Bool :=
  BODY

structure ChangeApplicationDocuments where
  changeReasonsAndDetailsEnteredInChangeRegistrationApplicationByFscNoticeMethod : Bool
  documentsProvingChangeDetailsAttached : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#211-3
def changeApplicationDocumentsComplete (f : ChangeApplicationDocuments) : Bool :=
  BODY

structure ReviewProcedureFacts where
  isFsc : Bool
  registrationOrChangeRegistrationApplication : Bool
  registrationOrChangeRegistrationApplicationContentsFactsVerified : Bool
  registrationOrChangeRegistrationRequirementsReviewed : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#211-4
def decree211ReviewDutyMet (f : ReviewProcedureFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#211-4 KR:act:010513:20261209#182-2 KR:act:010513:20261209#182-8
def reviewedRequirementsResult (form : FundForm) (requirements : RegistrationRequirementsFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-9 KR:decree:010817:20261209#211-1 KR:decree:010817:20261209#211-2
def registrationApplicationFormComplete (form : FundForm) (foreignFundRegisteredUnderAct279Paragraph2Item1 : Bool) (entries : ApplicationEntries) (attachments : AttachmentFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-9 KR:decree:010817:20261209#211-3
def changeRegistrationApplicationFormComplete (f : ChangeApplicationDocuments) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-9 KR:decree:010817:20261209#211-4
def registrationReviewProcedureMet (f : ReviewProcedureFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-8 KR:act:010513:20261209#182-2
def changeRegistrationRequirements (form : FundForm) (f : RegistrationRequirementsFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-8 KR:act:010513:20261209#182-3 KR:decree:010817:20261209#211-6
def changeRegistrationSubmissionDutyMet (r : Registrant) (intendsToRegisterChange submittedChangeApplicationToFsc submittedCorrectionStatementUnder122Paragraph1 : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-8 KR:act:010513:20261209#182-4
def changeRegistrationReviewDecisionNoticeDutyMet (f : DecisionNoticeFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-8 KR:act:010513:20261209#182-4
def changeRegistrationCorrectionMayBeRequested (isFsc receivedChangeRegistrationApplication applicationHasDefects : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-8 KR:act:010513:20261209#182-5
def changeRegistrationReviewPeriodExcluded (f : ReviewPeriodFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-8 KR:act:010513:20261209#182-6
def changeRegistrationRefusalProhibited (form : FundForm) (requirements : RegistrationRequirementsFacts) (f : RefusalFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-8 KR:act:010513:20261209#182-6
def changeRegistrationRefusalConstraintMet (form : FundForm) (requirements : RegistrationRequirementsFacts) (f : RefusalFacts) (refusedChangeRegistration : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#182-8 KR:act:010513:20261209#182-7
def changeRegistrationPublicityDutyMet (f : PublicityFacts) : Bool :=
  BODY

end KR.Act_010513.Art_182
