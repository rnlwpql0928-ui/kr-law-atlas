-- 나 쪽(Gemini 4 Neon, AIS 17묶음·웹 1묶음(p5))이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 18묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_182

namespace KR.Act_010513.Art_182.Alt

open LawSlice
open KR.Act_010513.Art_182

def registrationActor (r : Registrant) : Bool :=
  match r.form with
  | .trust => r.isCollectiveInvestmentManagerOfFund
  | .anonymousPartnership => r.isCollectiveInvestmentManagerOfFund
  | .company => r.isRelevantInvestmentCompanyEtc
  | .limitedCompany => r.isRelevantInvestmentCompanyEtc
  | .limitedPartnershipCompany => r.isRelevantInvestmentCompanyEtc
  | .limitedLiabilityCompany => r.isRelevantInvestmentCompanyEtc
  | .limitedPartnership => r.isRelevantInvestmentCompanyEtc

def registrationRequired (r : Registrant) (fundSetUpOrEstablished : Bool) : Bool :=
  registrationActor r && fundSetUpOrEstablished

def registrationApplicationRequired (r : Registrant) (intendsToRegisterFund : Bool) : Bool :=
  registrationActor r && intendsToRegisterFund

def registrationApplicationSubmissionMet (r : Registrant) (intendsToRegisterFund submittedApplicationToFsc : Bool) : Bool :=
  !(registrationApplicationRequired r intendsToRegisterFund) || submittedApplicationToFsc

def deemedRegistration (r : Registrant) (submittedRegistrationApplicationWithSecuritiesRegistrationStatement securitiesRegistrationStatementEffective : Bool) : Bool :=
  registrationActor r &&
    submittedRegistrationApplicationWithSecuritiesRegistrationStatement &&
    securitiesRegistrationStatementEffective

def registrationDutyMet (r : Registrant) (fundSetUpOrEstablished registeredWithFsc submittedApplicationWithSecuritiesStatement securitiesStatementEffective : Bool) : Bool :=
  !(registrationRequired r fundSetUpOrEstablished) ||
    registeredWithFsc ||
    deemedRegistration r submittedApplicationWithSecuritiesStatement securitiesStatementEffective

def noRelevantBusinessSuspension (form : FundForm) (f : SuspensionFacts) : Bool :=
  let generalAdminNotSuspended :=
    match form with
    | FundForm.company =>
      !f.generalAdministratorDelegatedArticle184Paragraph6WorkByThatInvestmentCompanySuspended
    | _ => true
  !f.fundAssetManagingCollectiveInvestmentManagerSuspended &&
    !f.fundAssetHoldingAndManagingTrusteeSuspended &&
    !f.fundSecuritiesSellingDealerOrBrokerSuspended &&
    generalAdminNotSuspended

def oneYearHasPassed (completedYearsSinceSetupOrEstablishment : Nat) : Bool :=
  decide (1 ≤ completedYearsSinceSetupOrEstablishment)

def principalBelowFiftyEok (principalWon : Nat) : Bool :=
  decide (principalWon < 5000000000)

def ratioDenominatorMember (f : OtherFundRatioFacts) : Bool :=
  f.otherFundManagedBySameManager &&
  f.canRaiseAdditionalInvestmentDuringExistence &&
  !f.isPrivateCollectiveInvestmentScheme &&
  f.oneYearHasPassedSinceSetupOrEstablishment

def ratioNumeratorMember (f : OtherFundRatioFacts) : Bool :=
  ratioDenominatorMember f &&
  f.principalBelowFiftyEok &&
  f.fundDesignatedByFscNotice

def fscDesignatedPrincipalBelowFiftyEokFundRatioAmongSameManagerOtherNonPrivateFundsOpenToAdditionalInvestmentDuringExistenceAfterOneYearSinceSetupOrEstablishmentAtMostFivePerHundred (numerator denominator : Nat) : Bool :=
  decide (numerator * 100 ≤ denominator * 5)

def purchasePlanRequirementMet (f : PurchasePlanFacts) : Bool :=
  f.purchasePlanForSecuritiesOfFundToBeRegisteredEstablishedByThatManagerOrItsMajorShareholdersAffiliatesOrProspectusSpecifiedFundAssetManagers &&
    f.purchasePlanMeetsFscNoticeScaleAndPeriodEtc

def contributionPlanRequirementMet (f : ContributionPlanFacts) : Bool :=
  f.contributionPlanForFundToBeRegisteredEstablishedByThatManagerOrItsMajorShareholdersAffiliatesOrProspectusSpecifiedFundAssetManagers &&
    f.contributionPlanMeetsFscNoticeScaleAndPeriodEtc

def ratioRequirementOrException (f : RatioExceptionFacts) : Bool :=
  f.fscDesignatedPrincipalBelowFiftyEokFundRatioAmongSameManagerOtherNonPrivateFundsOpenToAdditionalInvestmentDuringExistenceAfterOneYearSinceSetupOrEstablishmentAtMostFivePerHundred ||
    (f.lowRiskOfHarmingSoundTradingOrderAndInvestorProtection && f.fscNoticeCase)

def trustRequirements209 (plan : PurchasePlanFacts) (ratio : RatioExceptionFacts) : Bool :=
  purchasePlanRequirementMet plan && ratioRequirementOrException ratio

def companyCapitalRequirement (capitalAtApplicationWon fscNoticeAmountWon : Nat) : Bool :=
  decide (100000000 ≤ capitalAtApplicationWon) &&
    decide (fscNoticeAmountWon ≤ capitalAtApplicationWon)

def otherCapitalOrContributionRequirement (capitalOrContributionAtApplicationWon fscNoticeAmountWon : Nat) : Bool :=
  decide (100000000 ≤ capitalOrContributionAtApplicationWon) &&
    decide (fscNoticeAmountWon ≤ capitalOrContributionAtApplicationWon)

def contributionAndRatioRequirements (plan : ContributionPlanFacts) (ratio : RatioExceptionFacts) : Bool :=
  contributionPlanRequirementMet plan &&
    ratioRequirementOrException ratio

def companyRequirements209 (f : Decree209Facts) : Bool :=
  if f.foreignFundRegisteredUnderAct279Paragraph2Item1 then
    !f.supervisoryDirectorDisqualifiedUnderGovernanceActArticle5Paragraph1
  else
    !f.supervisoryDirectorDisqualifiedUnderGovernanceActArticle5Paragraph1 &&
      f.companyCapitalRequirementMet &&
      contributionAndRatioRequirements f.contributionPlan f.ratio

def otherFormRequirements209 (f : Decree209Facts) : Bool :=
  if f.foreignFundRegisteredUnderAct279Paragraph2Item1 then
    true
  else
    f.otherCapitalOrContributionRequirementMet &&
      contributionAndRatioRequirements f.contributionPlan f.ratio

def decree209Requirements (form : FundForm) (f : Decree209Facts) : Bool :=
  match form with
  | .trust => trustRequirements209 f.purchasePlan f.ratio
  | .company => companyRequirements209 f
  | .limitedCompany => otherFormRequirements209 f
  | .limitedPartnershipCompany => otherFormRequirements209 f
  | .limitedLiabilityCompany => otherFormRequirements209 f
  | .limitedPartnership => otherFormRequirements209 f
  | .anonymousPartnership => otherFormRequirements209 f

def fundRulesRequirementMet (fundRulesViolateLawOrRegulations fundRulesClearlyHarmInvestorInterests : Bool) : Bool :=
  !(fundRulesViolateLawOrRegulations || fundRulesClearlyHarmInvestorInterests)

def registrationRequirements (form : FundForm) (f : RegistrationRequirementsFacts) : Bool :=
  noRelevantBusinessSuspension form f.suspension &&
    f.fundLawfullySetUpOrEstablishedUnderAct &&
    fundRulesRequirementMet f.fundRulesViolateLawOrRegulations f.fundRulesClearlyHarmInvestorInterests &&
    decree209Requirements form f.decree

def rule19ExcludedPeriod (f : ReviewPeriodFacts) : Bool :=
  f.waitingForNecessaryDataFromOtherInstitutionsEtcToCheckRegistrationRequirements ||
  f.periodForCorrectionOfApplicationDefectsRequestedUnder182Paragraph4

def excludedFromReviewPeriod (f : ReviewPeriodFacts) : Bool :=
  rule19ExcludedPeriod f

def reviewPeriodWithinTwentyDays (countedReviewDays : Nat) : Bool :=
  decide (countedReviewDays ≤ 20)

def reviewDecisionNoticeDutyMet (f : DecisionNoticeFacts) : Bool :=
  if f.isFsc && f.receivedRegistrationApplication then
    f.reviewedRegistrationApplicationContents &&
    f.decidedWhetherToRegister &&
    f.withinTwentyCountedReviewDaysExcludingRule19Periods &&
    f.notifiedApplicantInWritingOfResultAndReasons &&
    f.withoutDelay
  else
    true

def correctionMayBeRequested (isFsc receivedRegistrationApplication applicationHasDefects : Bool) : Bool :=
  isFsc && receivedRegistrationApplication && applicationHasDefects

def registrationRefusalGroundExists (form : FundForm) (requirements : RegistrationRequirementsFacts) (f : RefusalFacts) : Bool :=
  !(registrationRequirements form requirements) ||
    f.registrationApplicationFalselyPrepared ||
    (f.correctionRequestedUnderParagraph4 && !f.correctionRequestPerformed)

def registrationRefusalProhibited (form : FundForm) (requirements : RegistrationRequirementsFacts) (f : RefusalFacts) : Bool :=
  f.isFsc && f.decidingWhetherToRegister && !(registrationRefusalGroundExists form requirements f)

def refusalConstraintMet (form : FundForm) (requirements : RegistrationRequirementsFacts) (f : RefusalFacts) (refusedRegistration : Bool) : Bool :=
  !(registrationRefusalProhibited form requirements f) || !refusedRegistration

def registrationPublicityDutyMet (f : PublicityFacts) : Bool :=
  if f.isFsc && f.decidedRegistrationUnderParagraph4 then
    f.enteredNecessaryItemsInFundRegister && f.announcedRegistrationContentsOnWebsiteEtc
  else
    true

def decree210Exception (f : ChangeExceptionFacts) : Bool :=
  (f.changedRegisteredMattersPursuantToActAndDecreeAmendments ||
    f.changedRegisteredMattersPursuantToFscOrder) ||
  f.changedRegisteredMattersMinorAsDesignatedByFscNotice

def changeRegistrationRequired (r : Registrant) (f : ChangeRegistrationFacts) : Bool :=
  registrationActor r &&
  f.registeredMattersUnderParagraph1Changed &&
  !(f.noRiskOfHarmingInvestorProtection && decree210Exception f.exceptionFacts)

def changeWithinTwoWeeks (statutorilyCountedElapsedDays : Nat) : Bool :=
  decide (statutorilyCountedElapsedDays ≤ 14)

def deemedChangeApplicationSubmitted (r : Registrant) (submittedCorrectionStatementUnder122Paragraph1 : Bool) : Bool :=
  registrationActor r && submittedCorrectionStatementUnder122Paragraph1

def deemedChangeRegistered (r : Registrant) (submittedCorrectionStatementUnder122Paragraph1 correctionStatementEffective : Bool) : Bool :=
  deemedChangeApplicationSubmitted r submittedCorrectionStatementUnder122Paragraph1 &&
    correctionStatementEffective

def changeRegistrationDutyMet (r : Registrant) (f : ChangeRegistrationFacts) (registeredChangeWithFscWithinTwoWeeks submittedCorrectionStatementUnder122Paragraph1 correctionStatementEffectiveWithinTwoWeeks : Bool) : Bool :=
  !(changeRegistrationRequired r f) ||
    registeredChangeWithFscWithinTwoWeeks ||
    deemedChangeRegistered r submittedCorrectionStatementUnder122Paragraph1 correctionStatementEffectiveWithinTwoWeeks

def contributionEntryMet (form : FundForm) (contributionDetailsEnteredInRegistrationApplication : Bool) : Bool :=
  match form with
  | FundForm.trust => true
  | _ => contributionDetailsEnteredInRegistrationApplication

def managerEntryMet (form : FundForm) (managerDetailsEntered promotersAndSupervisoryDirectorsDetailsEnteredInRegistrationApplication : Bool) : Bool :=
  match form with
  | FundForm.company =>
    managerDetailsEntered && promotersAndSupervisoryDirectorsDetailsEnteredInRegistrationApplication
  | _ =>
    managerDetailsEntered

def trusteeAndAdministratorEntryMet (trusteeDetailsEnteredInRegistrationApplication hasGeneralAdministrator generalAdministratorDetailsEnteredInRegistrationApplication : Bool) : Bool :=
  trusteeDetailsEnteredInRegistrationApplication &&
    (!hasGeneralAdministrator || generalAdministratorDetailsEnteredInRegistrationApplication)

def delegationEntryMet (hasArticle42Delegation article42DelegationDetailsEnteredInRegistrationApplication : Bool) : Bool :=
  !hasArticle42Delegation || article42DelegationDetailsEnteredInRegistrationApplication

def applicationEntriesComplete (form : FundForm) (f : ApplicationEntries) : Bool :=
  f.fundNameEnteredInRegistrationApplication &&
  f.investmentPurposeAndPolicyAndStrategyEnteredInRegistrationApplication &&
  f.rightsAndInvestmentRiskFactorsEnteredInRegistrationApplication &&
  f.managementCompensationAndSalesFeesAndSalesCompensationAndOtherCostsEnteredInRegistrationApplication &&
  contributionEntryMet form f.contributionDetailsEnteredInRegistrationApplication &&
  f.financialDetailsEnteredInRegistrationApplication &&
  managerEntryMet form f.collectiveInvestmentManagerDetailsEnteredInRegistrationApplication f.promotersAndSupervisoryDirectorsDetailsEnteredInRegistrationApplication &&
  f.investmentManagementPersonnelDetailsEnteredInRegistrationApplication &&
  f.fundAssetManagementDetailsEnteredInRegistrationApplication &&
  f.fundSecuritiesSaleAndRedemptionDetailsEnteredInRegistrationApplication &&
  f.fundAssetValuationAndDisclosureEtcEnteredInRegistrationApplication &&
  f.profitLossDistributionAndTaxationEnteredInRegistrationApplication &&
  trusteeAndAdministratorEntryMet f.trusteeDetailsEnteredInRegistrationApplication f.hasGeneralAdministrator f.generalAdministratorDetailsEnteredInRegistrationApplication &&
  delegationEntryMet f.hasArticle42Delegation f.article42DelegationDetailsEnteredInRegistrationApplication &&
  f.additionalItemsDesignatedByFscNoticeEntered

def formationProofAttachmentMet (form : FundForm) (f : AttachmentFacts) : Bool :=
  match form with
  | .trust | .limitedPartnership | .anonymousPartnership => true
  | _ =>
      f.formationCanBeVerifiedByCorporateRegistryCertificate ||
        f.documentEquivalentToCorporateRegistryCertificateProvingCorporateFormationAttachedToRegistrationApplication

def contributionPaymentProofMet (form : FundForm) (f : AttachmentFacts) : Bool :=
  match form with
  | .trust => true
  | _ => f.proofOfContributionPaymentAttachedToRegistrationApplication

def managerContractAttachmentMet (form : FundForm) (f : AttachmentFacts) : Bool :=
  match form with
  | .trust | .anonymousPartnership => true
  | _ => f.managerDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication

def trusteeContractAttachmentMet (f : AttachmentFacts) : Bool :=
  f.trusteeDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication ||
    f.sameTrusteeContractCopyIncludingAnnexesAlreadyAttachedAndSubmittedInFiscalYear

def administratorContractAttachmentMet (f : AttachmentFacts) : Bool :=
  if f.hasGeneralAdministratorDelegationContract then
    f.generalAdministratorDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication ||
      f.sameAdministratorContractCopyIncludingAnnexesAlreadyAttachedAndSubmittedInFiscalYear
  else
    true

def delegateContractAttachmentMet (f : AttachmentFacts) : Bool :=
  if f.hasArticle42DelegateContract then
    f.article42DelegateContractCopyIncludingAnnexesAttached
  else
    true

def delegationContractAttachmentsMet (form : FundForm) (f : AttachmentFacts) : Bool :=
  managerContractAttachmentMet form f &&
    trusteeContractAttachmentMet f &&
    administratorContractAttachmentMet f &&
    delegateContractAttachmentMet f

def planRequiredUnder209 (form : FundForm) (foreignFundRegisteredUnderAct279Paragraph2Item1 : Bool) : Bool :=
  match form with
  | .trust => true
  | .company => !foreignFundRegisteredUnderAct279Paragraph2Item1
  | .limitedCompany => !foreignFundRegisteredUnderAct279Paragraph2Item1
  | .limitedPartnershipCompany => !foreignFundRegisteredUnderAct279Paragraph2Item1
  | .limitedLiabilityCompany => !foreignFundRegisteredUnderAct279Paragraph2Item1
  | .limitedPartnership => !foreignFundRegisteredUnderAct279Paragraph2Item1
  | .anonymousPartnership => !foreignFundRegisteredUnderAct279Paragraph2Item1

def planAttachmentRequirementMet (form : FundForm) (foreignFundRegisteredUnderAct279Paragraph2Item1 : Bool) (f : AttachmentFacts) : Bool :=
  !(planRequiredUnder209 form foreignFundRegisteredUnderAct279Paragraph2Item1) ||
  f.applicablePlanDocumentUnder209AttachedToRegistrationApplication

def applicationAttachmentsComplete (form : FundForm) (foreignFundRegisteredUnderAct279Paragraph2Item1 : Bool) (f : AttachmentFacts) : Bool :=
  f.fundRulesIncludingAnnexesAttachedToRegistrationApplication &&
  formationProofAttachmentMet form f &&
  contributionPaymentProofMet form f &&
  delegationContractAttachmentsMet form f &&
  planAttachmentRequirementMet form foreignFundRegisteredUnderAct279Paragraph2Item1 f &&
  f.additionalDocumentsDesignatedByFscNoticeAttached

def registryCertificateCheckDutyMet (isFsc registrationApplicationUnderParagraph1 checkedCorporateRegistryCertificateViaAdministrativeInformationSharing : Bool) : Bool :=
  !(isFsc && registrationApplicationUnderParagraph1) ||
  checkedCorporateRegistryCertificateViaAdministrativeInformationSharing

def changeApplicationDocumentsComplete (f : ChangeApplicationDocuments) : Bool :=
  f.changeReasonsAndDetailsEnteredInChangeRegistrationApplicationByFscNoticeMethod &&
  f.documentsProvingChangeDetailsAttached

def decree211ReviewDutyMet (f : ReviewProcedureFacts) : Bool :=
  !(f.isFsc && f.registrationOrChangeRegistrationApplication) ||
    (f.registrationOrChangeRegistrationApplicationContentsFactsVerified &&
      f.registrationOrChangeRegistrationRequirementsReviewed)

def reviewedRequirementsResult (form : FundForm) (requirements : RegistrationRequirementsFacts) : Bool :=
  registrationRequirements form requirements

def registrationApplicationFormComplete (form : FundForm) (foreignFundRegisteredUnderAct279Paragraph2Item1 : Bool) (entries : ApplicationEntries) (attachments : AttachmentFacts) : Bool :=
  applicationEntriesComplete form entries &&
    applicationAttachmentsComplete form foreignFundRegisteredUnderAct279Paragraph2Item1 attachments

def changeRegistrationApplicationFormComplete (f : ChangeApplicationDocuments) : Bool :=
  changeApplicationDocumentsComplete f

def registrationReviewProcedureMet (f : ReviewProcedureFacts) : Bool :=
  decree211ReviewDutyMet f

def changeRegistrationRequirements (form : FundForm) (f : RegistrationRequirementsFacts) : Bool :=
  registrationRequirements form f

def changeRegistrationSubmissionDutyMet (r : Registrant) (intendsToRegisterChange submittedChangeApplicationToFsc submittedCorrectionStatementUnder122Paragraph1 : Bool) : Bool :=
  registrationApplicationSubmissionMet r intendsToRegisterChange
    (submittedChangeApplicationToFsc ||
      deemedChangeApplicationSubmitted r submittedCorrectionStatementUnder122Paragraph1)

def changeRegistrationReviewDecisionNoticeDutyMet (f : DecisionNoticeFacts) : Bool :=
  reviewDecisionNoticeDutyMet f

def changeRegistrationCorrectionMayBeRequested (isFsc receivedChangeRegistrationApplication applicationHasDefects : Bool) : Bool :=
  correctionMayBeRequested isFsc receivedChangeRegistrationApplication applicationHasDefects

def changeRegistrationReviewPeriodExcluded (f : ReviewPeriodFacts) : Bool :=
  excludedFromReviewPeriod f

def changeRegistrationRefusalProhibited (form : FundForm) (requirements : RegistrationRequirementsFacts) (f : RefusalFacts) : Bool :=
  registrationRefusalProhibited form requirements f

def changeRegistrationRefusalConstraintMet (form : FundForm) (requirements : RegistrationRequirementsFacts) (f : RefusalFacts) (refusedChangeRegistration : Bool) : Bool :=
  refusalConstraintMet form requirements f refusedChangeRegistration

def changeRegistrationPublicityDutyMet (f : PublicityFacts) : Bool :=
  registrationPublicityDutyMet f

end KR.Act_010513.Art_182.Alt
