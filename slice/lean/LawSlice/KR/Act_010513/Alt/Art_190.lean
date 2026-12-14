-- 나 쪽(Gemini 4 Neon, 웹 high)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 11묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_190

namespace KR.Act_010513.Art_190.Alt

open LawSlice
open KR.Act_010513.Art_190

def beneficiaryMeetingCompositionSatisfied (investmentTrust hasMeetingComposedOfAllBeneficiaries : Bool) : Bool :=
  if investmentTrust then hasMeetingComposedOfAllBeneficiaries else true

def meetingResolutionMatterPermitted (matterPrescribedInAct matterPrescribedInTrustContract : Bool) : Bool :=
  matterPrescribedInAct || matterPrescribedInTrustContract

def ordinaryMeetingConvenerSatisfied (convenedByManagerThatEstablishedInvestmentTrust : Bool) : Bool :=
  convenedByManagerThatEstablishedInvestmentTrust

def fivePercentOwnershipThreshold (beneficiaryOwnedUnits totalIssuedBeneficiaryCertificateUnits : Nat) : Bool :=
  decide (5 * totalIssuedBeneficiaryCertificateUnits ≤ 100 * beneficiaryOwnedUnits)

def meetingConveningRequestEligible (f : MeetingConveningRequestFacts) : Bool :=
  (f.requesterTrusteeKeepingAndManagingInvestmentTrustProperty ||
    f.requesterBeneficiaryOwningAtLeastFivePercentOfTotalIssuedBeneficiaryCertificateUnits) &&
  f.writtenStatementOfMeetingPurposeAndReasonForConveningSubmitted &&
  f.requestToEstablishingManagerToConveneBeneficiaryMeeting

def requestedMeetingConveningSatisfied (f : MeetingConveningRequestFacts) (establishingManagerConvenedBeneficiaryMeetingWithinOneMonthOfRequest : Bool) : Bool :=
  if meetingConveningRequestEligible f then
    establishingManagerConvenedBeneficiaryMeetingWithinOneMonthOfRequest
  else
    true

def fallbackMeetingMayBeHeld (r : MeetingConveningRequestFacts) (f : FallbackMeetingConveningFacts) : Bool :=
  meetingConveningRequestEligible r &&
  f.managerFailedToTakeProceduresToConveneBeneficiaryMeeting &&
  !f.managerHasJustifiableReasonForNotTakingProceduresToConveneBeneficiaryMeeting &&
  f.requestingTrusteeOrFivePercentBeneficiaryObtainedFscApproval

def meetingConvenerEligible (managerThatEstablishedInvestmentTrust trusteeOrFivePercentBeneficiaryConveningUnderArt190Para3Latter : Bool) : Bool :=
  managerThatEstablishedInvestmentTrust ||
  trusteeOrFivePercentBeneficiaryConveningUnderArt190Para3Latter

def majorityOfAttendingBeneficiariesVotingRightsThreshold (affirmativeVotingRights attendingBeneficiariesVotingRights : Nat) : Bool :=
  decide (attendingBeneficiariesVotingRights < 2 * affirmativeVotingRights)

def ordinaryStatutoryResolutionIssuedUnitsThreshold (affirmativeUnits totalIssuedBeneficiaryCertificateUnits : Nat) : Bool :=
  decide (totalIssuedBeneficiaryCertificateUnits ≤ 4 * affirmativeUnits)

def ordinaryContractOnlyResolutionIssuedUnitsThreshold (affirmativeUnits totalIssuedBeneficiaryCertificateUnits : Nat) : Bool :=
  decide (totalIssuedBeneficiaryCertificateUnits ≤ 5 * affirmativeUnits)

def adjournedStatutoryResolutionIssuedUnitsThreshold (affirmativeUnits totalIssuedBeneficiaryCertificateUnits : Nat) : Bool :=
  decide (totalIssuedBeneficiaryCertificateUnits ≤ 8 * affirmativeUnits)

def adjournedContractOnlyResolutionIssuedUnitsThreshold (affirmativeUnits totalIssuedBeneficiaryCertificateUnits : Nat) : Bool :=
  decide (totalIssuedBeneficiaryCertificateUnits ≤ 10 * affirmativeUnits)

def resolutionUnderScopeAndThresholdsSatisfied (f : MeetingResolutionFacts) (statutoryMatterIssuedUnitsThreshold contractOnlyMatterIssuedUnitsThreshold : Bool) : Bool :=
  meetingResolutionMatterPermitted f.matterPrescribedInAct f.matterPrescribedInTrustContract &&
  f.affirmativeVotesMajorityOfAttendingBeneficiariesVotingRights &&
  if f.matterPrescribedInAct then
    statutoryMatterIssuedUnitsThreshold
  else
    contractOnlyMatterIssuedUnitsThreshold

def ordinaryMeetingResolutionSatisfied (f : MeetingResolutionFacts) (affirmativeUnitsAtLeastQuarterOfTotalIssuedBeneficiaryCertificateUnits affirmativeUnitsAtLeastFifthOfTotalIssuedBeneficiaryCertificateUnits : Bool) : Bool :=
  resolutionUnderScopeAndThresholdsSatisfied f affirmativeUnitsAtLeastQuarterOfTotalIssuedBeneficiaryCertificateUnits affirmativeUnitsAtLeastFifthOfTotalIssuedBeneficiaryCertificateUnits

def adjournedMeetingResolutionSatisfied (f : MeetingResolutionFacts) (affirmativeUnitsAtLeastEighthOfTotalIssuedBeneficiaryCertificateUnits affirmativeUnitsAtLeastTenthOfTotalIssuedBeneficiaryCertificateUnits : Bool) : Bool :=
  resolutionUnderScopeAndThresholdsSatisfied f affirmativeUnitsAtLeastEighthOfTotalIssuedBeneficiaryCertificateUnits affirmativeUnitsAtLeastTenthOfTotalIssuedBeneficiaryCertificateUnits

def rule20PublishedContentSubstitutionSatisfied (f : Rule20PublishedContentFacts) : Bool :=
  f.allRequiredContentOmittedFromMaterialAlreadyPublishedInOfficialGazetteNewspaperEtc &&
  f.namesAndDatesOfOfficialGazetteNewspaperEtcForAllSuchOmittedContentIndicatedInMaterial

def rule20ReferenceMaterialsSatisfied (f : Rule20ReferenceMaterialsFacts) (changePublication mergerPublication : Rule20PublishedContentFacts) : Bool :=
  (!f.beneficiaryMeetingPurposeMatterConcernsTrustContractChange ||
    (f.trustContractChangeMaterialSentToBeneficiary &&
      (f.changePurposeAndContentFullyRecordedInMaterial ||
        rule20PublishedContentSubstitutionSatisfied changePublication))) &&
  (!f.beneficiaryMeetingPurposeMatterConcernsMerger ||
    (f.mergerMaterialSentToBeneficiary &&
      (f.mergerPurposeCircumstancesAndMajorContentsOfMergerAgreementFullyRecordedInMaterial ||
        rule20PublishedContentSubstitutionSatisfied mergerPublication) &&
      f.documentsUnderActArt193Para4ItemsSentToBeneficiary))

def rule20DepositoryAndSettlementInstitutionDispatchSatisfied (depositorySendsVotingFormsUnderDecree220Para3 : Bool) (f : Rule20ReferenceMaterialsFacts) (changePublication mergerPublication : Rule20PublishedContentFacts) : Bool :=
  !depositorySendsVotingFormsUnderDecree220Para3 ||
  rule20ReferenceMaterialsSatisfied f changePublication mergerPublication

def decree220MeetingNoticeEntrustmentSatisfied (managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter beneficiaryMeetingConveningNoticeEntrustedToElectronicRegistrationInstitution : Bool) : Bool :=
  !managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter ||
  beneficiaryMeetingConveningNoticeEntrustedToElectronicRegistrationInstitution

def meetingNoticeEntrustmentUnderPara9Satisfied (managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter beneficiaryMeetingConveningNoticeEntrustedToElectronicRegistrationInstitution : Bool) : Bool :=
  decree220MeetingNoticeEntrustmentSatisfied managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter beneficiaryMeetingConveningNoticeEntrustedToElectronicRegistrationInstitution

def decree220WrittenFormDispatchSatisfied (f : Decree220WrittenFormDispatchFacts) : Bool :=
  if f.electronicRegistrationInstitution &&
      (f.meetingConveningNotifiedUnderPara1 || f.beneficiaryRequestedWrittenForm) then
    f.writtenFormForVotingRightsExerciseUnderAct190Para6MainSent
  else
    true

def decree220WrittenFormContentsAndMaterialsSatisfied (f : Decree220WrittenFormContentsFacts) (m : Rule20ReferenceMaterialsFacts) (changePublication mergerPublication : Rule20PublishedContentFacts) : Bool :=
  if f.electronicRegistrationInstitutionSendingWrittenVotingFormUnderPara2 then
    f.beneficiaryIntentClearlyExpressibleByForAgainstEtcMarks &&
      f.votingReferenceMaterialsReceivedFromCollectiveInvestmentManagerAndSent &&
      rule20ReferenceMaterialsSatisfied m changePublication mergerPublication
  else
    true

def writtenFormDispatchAndMaterialsUnderPara9Satisfied (d : Decree220WrittenFormDispatchFacts) (f : Decree220WrittenFormContentsFacts) (m : Rule20ReferenceMaterialsFacts) (changePublication mergerPublication : Rule20PublishedContentFacts) : Bool :=
  decree220WrittenFormDispatchSatisfied d &&
    decree220WrittenFormContentsAndMaterialsSatisfied f m changePublication mergerPublication

def decree220AdjournedMeetingNoticeSatisfied (f : Decree220AdjournedMeetingNoticeFacts) : Bool :=
  if f.managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter &&
      f.intendsToConveneAdjournedMeetingUnderAct190Para7 then
    decree220MeetingNoticeEntrustmentSatisfied
      f.managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter
      f.adjournedMeetingConveningNoticeEntrustedToElectronicRegistrationInstitution &&
    f.adjournedMeetingConveningNotifiedByOneWeekBeforeMeetingDateStatingAct190Para8Contents
  else
    true

def adjournedMeetingConveningSatisfied (managerThatEstablishedInvestmentTrust trusteeOrFivePercentBeneficiaryConveningUnderArt190Para3Latter resolutionUnderPara5NotReached adjournedMeetingConvenedWithinTwoWeeksFromDateResolutionNotReached : Bool) : Bool :=
  if meetingConvenerEligible managerThatEstablishedInvestmentTrust trusteeOrFivePercentBeneficiaryConveningUnderArt190Para3Latter &&
      resolutionUnderPara5NotReached then
    adjournedMeetingConvenedWithinTwoWeeksFromDateResolutionNotReached
  else
    true

def adjournedMeetingNoticeUnderPara9Satisfied (f : Decree220AdjournedMeetingNoticeFacts) : Bool :=
  decree220AdjournedMeetingNoticeSatisfied f

def decree221WrittenVoteSubmissionSatisfied (f : Decree221WrittenVoteSubmissionFacts) : Bool :=
  if f.beneficiaryIntendsToExerciseVotingRightsInWritingUnderAct190Para6Main then
    f.votingRightsExerciseContentRecordedOnWrittenFormUnderDecree220Para2 &&
    f.writtenFormSubmittedByDayBeforeMeetingToManagerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter
  else
    true

def writtenVotingByAbsentBeneficiarySatisfied (beneficiaryDoesNotAttendMeeting : Bool) (f : Decree221WrittenVoteSubmissionFacts) : Bool :=
  beneficiaryDoesNotAttendMeeting &&
  f.beneficiaryIntendsToExerciseVotingRightsInWritingUnderAct190Para6Main &&
  decree221WrittenVoteSubmissionSatisfied f

def decree221WrittenVoteCountAggregationSatisfied (votingRightsExercisedInWritingUnderAct190Para6MainCount votingRightsExercisedAttendingBeneficiaryMeetingCount combinedBeneficiaryMeetingVotingRightsCount : Nat) : Bool :=
  decide (combinedBeneficiaryMeetingVotingRightsCount = votingRightsExercisedInWritingUnderAct190Para6MainCount + votingRightsExercisedAttendingBeneficiaryMeetingCount)

def writtenVoteCountAggregationUnderPara9Satisfied (votingRightsExercisedInWritingUnderAct190Para6MainCount votingRightsExercisedAttendingBeneficiaryMeetingCount combinedBeneficiaryMeetingVotingRightsCount : Nat) : Bool :=
  decree221WrittenVoteCountAggregationSatisfied votingRightsExercisedInWritingUnderAct190Para6MainCount votingRightsExercisedAttendingBeneficiaryMeetingCount combinedBeneficiaryMeetingVotingRightsCount

def decree221WrittenMaterialsRetentionSatisfied (collectiveInvestmentManager writtenVotingFormsSubmittedByBeneficiariesUnderPara1AndVotingReferenceMaterialsKeptAtHeadOfficeForSixMonthsFromMeetingDate : Bool) : Bool :=
  collectiveInvestmentManager &&
  writtenVotingFormsSubmittedByBeneficiariesUnderPara1AndVotingReferenceMaterialsKeptAtHeadOfficeForSixMonthsFromMeetingDate

def writtenMaterialsRetentionUnderPara9Satisfied (collectiveInvestmentManager writtenVotingFormsSubmittedByBeneficiariesUnderPara1AndVotingReferenceMaterialsKeptAtHeadOfficeForSixMonthsFromMeetingDate : Bool) : Bool :=
  decree221WrittenMaterialsRetentionSatisfied
    collectiveInvestmentManager
    writtenVotingFormsSubmittedByBeneficiariesUnderPara1AndVotingReferenceMaterialsKeptAtHeadOfficeForSixMonthsFromMeetingDate

def decree221InspectionAndCopyingRequestPermitted (beneficiary duringCollectiveInvestmentManagerBusinessHours requestsInspectionAndCopyingOfPara3FormsAndMaterials : Bool) : Bool :=
  beneficiary
    && duringCollectiveInvestmentManagerBusinessHours
    && requestsInspectionAndCopyingOfPara3FormsAndMaterials

def inspectionAndCopyingRequestUnderPara9Permitted (beneficiary duringCollectiveInvestmentManagerBusinessHours requestsInspectionAndCopyingOfPara3FormsAndMaterials : Bool) : Bool :=
  Alt.decree221InspectionAndCopyingRequestPermitted
    beneficiary
    duringCollectiveInvestmentManagerBusinessHours
    requestsInspectionAndCopyingOfPara3FormsAndMaterials

def decree221MeetingChairSelectionSatisfied (chairChosenFromAmongBeneficiaries electedAtBeneficiaryMeeting : Bool) : Bool :=
  chairChosenFromAmongBeneficiaries && electedAtBeneficiaryMeeting

def meetingChairSelectionUnderPara9Satisfied (chairChosenFromAmongBeneficiaries electedAtBeneficiaryMeeting : Bool) : Bool :=
  decree221MeetingChairSelectionSatisfied chairChosenFromAmongBeneficiaries electedAtBeneficiaryMeeting

def decree221VotingNoticeMethodSatisfied (f : Decree221VotingNoticeMethodFacts) : Bool :=
  f.noticeConveysContentsRecordedInCollectiveInvestmentAgreementUnderAct190Para6Item2 &&
    (f.viaWriting || f.viaTelephoneTelegraphOrFax || f.viaEmail || f.viaSimilarElectronicCommunication)

def decree221DeemedVotingResultProvisionSatisfied (deemedVotingResultsUnderAct190Para6ProvisoProvidedToBeneficiariesAsNotifiedByFsc : Bool) : Bool :=
  deemedVotingResultsUnderAct190Para6ProvisoProvidedToBeneficiariesAsNotifiedByFsc

def deemedVotingParticipationThreshold (beneficiaryCertificateUnitsForWhichVotingRightsExercisedAtBeneficiaryMeeting totalIssuedBeneficiaryCertificateUnits : Nat) : Bool :=
  decide (totalIssuedBeneficiaryCertificateUnits ≤ 10 * beneficiaryCertificateUnitsForWhichVotingRightsExercisedAtBeneficiaryMeeting)

def deemedVotingRequirementsSatisfied (f : DeemedVotingFacts) (n : Decree221VotingNoticeMethodFacts) : Bool :=
  decree221VotingNoticeMethodSatisfied n &&
  f.votingRightsExerciseNoticeGivenToBeneficiary &&
  f.beneficiaryDidNotExerciseVotingRights &&
  f.deemedVotingMethodRecordedInCollectiveInvestmentAgreement &&
  f.beneficiaryCertificateUnitsForWhichVotingRightsExercisedAtBeneficiaryMeetingAtLeastTenthOfTotalIssuedBeneficiaryCertificateUnits &&
  decree221DeemedVotingResultProvisionSatisfied f.deemedVotingResultsUnderAct190Para6ProvisoProvidedToBeneficiariesAsNotifiedByFsc

def deemedVotingTreatmentSatisfied (f : DeemedVotingFacts) (n : Decree221VotingNoticeMethodFacts) (treatedAsVotingWithoutAffectingResolutionContentOfTotalUnitsOwnedByAttendingBeneficiaries : Bool) : Bool :=
  Alt.deemedVotingRequirementsSatisfied f n &&
  treatedAsVotingWithoutAffectingResolutionContentOfTotalUnitsOwnedByAttendingBeneficiaries

def adjournedMeetingDeemedVotingTreatmentSatisfied (f : DeemedVotingFacts) (n : Decree221VotingNoticeMethodFacts) (treatedAsVotingWithoutAffectingResolutionContentOfTotalUnitsOwnedByAttendingBeneficiaries : Bool) : Bool :=
  Alt.deemedVotingTreatmentSatisfied f n treatedAsVotingWithoutAffectingResolutionContentOfTotalUnitsOwnedByAttendingBeneficiaries

end KR.Act_010513.Art_190.Alt
