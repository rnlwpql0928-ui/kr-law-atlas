import LawSlice.Basic

namespace KR.Act_010513.Art_190

-- nodes: KR:act:010513:20261209#190-1
def beneficiaryMeetingCompositionSatisfied (investmentTrust hasMeetingComposedOfAllBeneficiaries : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-1
def meetingResolutionMatterPermitted (matterPrescribedInAct matterPrescribedInTrustContract : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-2
def ordinaryMeetingConvenerSatisfied (convenedByManagerThatEstablishedInvestmentTrust : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-3 KR:act:010513:20261209#190-7 KR:decree:010817:20261209#220-1 KR:decree:010817:20261209#221-1
def fivePercentOwnershipThreshold (beneficiaryOwnedUnits totalIssuedBeneficiaryCertificateUnits : Nat) : Bool :=
  BODY

structure MeetingConveningRequestFacts where
  requesterTrusteeKeepingAndManagingInvestmentTrustProperty : Bool
  requesterBeneficiaryOwningAtLeastFivePercentOfTotalIssuedBeneficiaryCertificateUnits : Bool
  writtenStatementOfMeetingPurposeAndReasonForConveningSubmitted : Bool
  requestToEstablishingManagerToConveneBeneficiaryMeeting : Bool

-- nodes: KR:act:010513:20261209#190-3
def meetingConveningRequestEligible (f : MeetingConveningRequestFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-3
def requestedMeetingConveningSatisfied (f : MeetingConveningRequestFacts) (establishingManagerConvenedBeneficiaryMeetingWithinOneMonthOfRequest : Bool) : Bool :=
  BODY

structure FallbackMeetingConveningFacts where
  managerFailedToTakeProceduresToConveneBeneficiaryMeeting : Bool
  managerHasJustifiableReasonForNotTakingProceduresToConveneBeneficiaryMeeting : Bool
  requestingTrusteeOrFivePercentBeneficiaryObtainedFscApproval : Bool

-- nodes: KR:act:010513:20261209#190-3
def fallbackMeetingMayBeHeld (r : MeetingConveningRequestFacts) (f : FallbackMeetingConveningFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-2 KR:act:010513:20261209#190-3 KR:act:010513:20261209#190-7
def meetingConvenerEligible (managerThatEstablishedInvestmentTrust trusteeOrFivePercentBeneficiaryConveningUnderArt190Para3Latter : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-5 KR:act:010513:20261209#190-8
def majorityOfAttendingBeneficiariesVotingRightsThreshold (affirmativeVotingRights attendingBeneficiariesVotingRights : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-5
def ordinaryStatutoryResolutionIssuedUnitsThreshold (affirmativeUnits totalIssuedBeneficiaryCertificateUnits : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-5
def ordinaryContractOnlyResolutionIssuedUnitsThreshold (affirmativeUnits totalIssuedBeneficiaryCertificateUnits : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-8
def adjournedStatutoryResolutionIssuedUnitsThreshold (affirmativeUnits totalIssuedBeneficiaryCertificateUnits : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-8
def adjournedContractOnlyResolutionIssuedUnitsThreshold (affirmativeUnits totalIssuedBeneficiaryCertificateUnits : Nat) : Bool :=
  BODY

structure MeetingResolutionFacts where
  matterPrescribedInAct : Bool
  matterPrescribedInTrustContract : Bool
  affirmativeVotesMajorityOfAttendingBeneficiariesVotingRights : Bool

-- nodes: KR:act:010513:20261209#190-1 KR:act:010513:20261209#190-5 KR:act:010513:20261209#190-8
def resolutionUnderScopeAndThresholdsSatisfied (f : MeetingResolutionFacts) (statutoryMatterIssuedUnitsThreshold contractOnlyMatterIssuedUnitsThreshold : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-5
def ordinaryMeetingResolutionSatisfied (f : MeetingResolutionFacts) (affirmativeUnitsAtLeastQuarterOfTotalIssuedBeneficiaryCertificateUnits affirmativeUnitsAtLeastFifthOfTotalIssuedBeneficiaryCertificateUnits : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-8
def adjournedMeetingResolutionSatisfied (f : MeetingResolutionFacts) (affirmativeUnitsAtLeastEighthOfTotalIssuedBeneficiaryCertificateUnits affirmativeUnitsAtLeastTenthOfTotalIssuedBeneficiaryCertificateUnits : Bool) : Bool :=
  BODY

structure Rule20PublishedContentFacts where
  allRequiredContentOmittedFromMaterialAlreadyPublishedInOfficialGazetteNewspaperEtc : Bool
  namesAndDatesOfOfficialGazetteNewspaperEtcForAllSuchOmittedContentIndicatedInMaterial : Bool

-- nodes: KR:rule:010820:20261020#20-2
def rule20PublishedContentSubstitutionSatisfied (f : Rule20PublishedContentFacts) : Bool :=
  BODY

structure Rule20ReferenceMaterialsFacts where
  beneficiaryMeetingPurposeMatterConcernsTrustContractChange : Bool
  trustContractChangeMaterialSentToBeneficiary : Bool
  changePurposeAndContentFullyRecordedInMaterial : Bool
  beneficiaryMeetingPurposeMatterConcernsMerger : Bool
  mergerMaterialSentToBeneficiary : Bool
  mergerPurposeCircumstancesAndMajorContentsOfMergerAgreementFullyRecordedInMaterial : Bool
  documentsUnderActArt193Para4ItemsSentToBeneficiary : Bool

-- nodes: KR:rule:010820:20261020#20-1 KR:rule:010820:20261020#20-1-1 KR:rule:010820:20261020#20-1-2 KR:rule:010820:20261020#20-2
def rule20ReferenceMaterialsSatisfied (f : Rule20ReferenceMaterialsFacts) (changePublication mergerPublication : Rule20PublishedContentFacts) : Bool :=
  BODY

-- nodes: KR:rule:010820:20261020#20-1
def rule20DepositoryAndSettlementInstitutionDispatchSatisfied (depositorySendsVotingFormsUnderDecree220Para3 : Bool) (f : Rule20ReferenceMaterialsFacts) (changePublication mergerPublication : Rule20PublishedContentFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#220-1
def decree220MeetingNoticeEntrustmentSatisfied (managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter beneficiaryMeetingConveningNoticeEntrustedToElectronicRegistrationInstitution : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-9
def meetingNoticeEntrustmentUnderPara9Satisfied (managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter beneficiaryMeetingConveningNoticeEntrustedToElectronicRegistrationInstitution : Bool) : Bool :=
  BODY

structure Decree220WrittenFormDispatchFacts where
  electronicRegistrationInstitution : Bool
  meetingConveningNotifiedUnderPara1 : Bool
  beneficiaryRequestedWrittenForm : Bool
  writtenFormForVotingRightsExerciseUnderAct190Para6MainSent : Bool

-- nodes: KR:decree:010817:20261209#220-2
def decree220WrittenFormDispatchSatisfied (f : Decree220WrittenFormDispatchFacts) : Bool :=
  BODY

structure Decree220WrittenFormContentsFacts where
  electronicRegistrationInstitutionSendingWrittenVotingFormUnderPara2 : Bool
  beneficiaryIntentClearlyExpressibleByForAgainstEtcMarks : Bool
  votingReferenceMaterialsReceivedFromCollectiveInvestmentManagerAndSent : Bool

-- nodes: KR:decree:010817:20261209#220-3
def decree220WrittenFormContentsAndMaterialsSatisfied (f : Decree220WrittenFormContentsFacts) (m : Rule20ReferenceMaterialsFacts) (changePublication mergerPublication : Rule20PublishedContentFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-9
def writtenFormDispatchAndMaterialsUnderPara9Satisfied (d : Decree220WrittenFormDispatchFacts) (f : Decree220WrittenFormContentsFacts) (m : Rule20ReferenceMaterialsFacts) (changePublication mergerPublication : Rule20PublishedContentFacts) : Bool :=
  BODY

structure Decree220AdjournedMeetingNoticeFacts where
  managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter : Bool
  intendsToConveneAdjournedMeetingUnderAct190Para7 : Bool
  adjournedMeetingConveningNoticeEntrustedToElectronicRegistrationInstitution : Bool
  adjournedMeetingConveningNotifiedByOneWeekBeforeMeetingDateStatingAct190Para8Contents : Bool

-- nodes: KR:decree:010817:20261209#220-4
def decree220AdjournedMeetingNoticeSatisfied (f : Decree220AdjournedMeetingNoticeFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-7
def adjournedMeetingConveningSatisfied (managerThatEstablishedInvestmentTrust trusteeOrFivePercentBeneficiaryConveningUnderArt190Para3Latter resolutionUnderPara5NotReached adjournedMeetingConvenedWithinTwoWeeksFromDateResolutionNotReached : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-9
def adjournedMeetingNoticeUnderPara9Satisfied (f : Decree220AdjournedMeetingNoticeFacts) : Bool :=
  BODY

structure Decree221WrittenVoteSubmissionFacts where
  beneficiaryIntendsToExerciseVotingRightsInWritingUnderAct190Para6Main : Bool
  votingRightsExerciseContentRecordedOnWrittenFormUnderDecree220Para2 : Bool
  writtenFormSubmittedByDayBeforeMeetingToManagerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter : Bool

-- nodes: KR:decree:010817:20261209#221-1
def decree221WrittenVoteSubmissionSatisfied (f : Decree221WrittenVoteSubmissionFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-6 KR:act:010513:20261209#190-9
def writtenVotingByAbsentBeneficiarySatisfied (beneficiaryDoesNotAttendMeeting : Bool) (f : Decree221WrittenVoteSubmissionFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#221-2
def decree221WrittenVoteCountAggregationSatisfied (votingRightsExercisedInWritingUnderAct190Para6MainCount votingRightsExercisedAttendingBeneficiaryMeetingCount combinedBeneficiaryMeetingVotingRightsCount : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-9 KR:decree:010817:20261209#221-2
def writtenVoteCountAggregationUnderPara9Satisfied (votingRightsExercisedInWritingUnderAct190Para6MainCount votingRightsExercisedAttendingBeneficiaryMeetingCount combinedBeneficiaryMeetingVotingRightsCount : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#221-3
def decree221WrittenMaterialsRetentionSatisfied (collectiveInvestmentManager writtenVotingFormsSubmittedByBeneficiariesUnderPara1AndVotingReferenceMaterialsKeptAtHeadOfficeForSixMonthsFromMeetingDate : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-9
def writtenMaterialsRetentionUnderPara9Satisfied (collectiveInvestmentManager writtenVotingFormsSubmittedByBeneficiariesUnderPara1AndVotingReferenceMaterialsKeptAtHeadOfficeForSixMonthsFromMeetingDate : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#221-4
def decree221InspectionAndCopyingRequestPermitted (beneficiary duringCollectiveInvestmentManagerBusinessHours requestsInspectionAndCopyingOfPara3FormsAndMaterials : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-9
def inspectionAndCopyingRequestUnderPara9Permitted (beneficiary duringCollectiveInvestmentManagerBusinessHours requestsInspectionAndCopyingOfPara3FormsAndMaterials : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#221-5
def decree221MeetingChairSelectionSatisfied (chairChosenFromAmongBeneficiaries electedAtBeneficiaryMeeting : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-9
def meetingChairSelectionUnderPara9Satisfied (chairChosenFromAmongBeneficiaries electedAtBeneficiaryMeeting : Bool) : Bool :=
  BODY

structure Decree221VotingNoticeMethodFacts where
  noticeConveysContentsRecordedInCollectiveInvestmentAgreementUnderAct190Para6Item2 : Bool
  viaWriting : Bool
  viaTelephoneTelegraphOrFax : Bool
  viaEmail : Bool
  viaSimilarElectronicCommunication : Bool

-- nodes: KR:decree:010817:20261209#221-6
def decree221VotingNoticeMethodSatisfied (f : Decree221VotingNoticeMethodFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#221-7
def decree221DeemedVotingResultProvisionSatisfied (deemedVotingResultsUnderAct190Para6ProvisoProvidedToBeneficiariesAsNotifiedByFsc : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-6-3
def deemedVotingParticipationThreshold (beneficiaryCertificateUnitsForWhichVotingRightsExercisedAtBeneficiaryMeeting totalIssuedBeneficiaryCertificateUnits : Nat) : Bool :=
  BODY

structure DeemedVotingFacts where
  votingRightsExerciseNoticeGivenToBeneficiary : Bool
  beneficiaryDidNotExerciseVotingRights : Bool
  deemedVotingMethodRecordedInCollectiveInvestmentAgreement : Bool
  beneficiaryCertificateUnitsForWhichVotingRightsExercisedAtBeneficiaryMeetingAtLeastTenthOfTotalIssuedBeneficiaryCertificateUnits : Bool
  deemedVotingResultsUnderAct190Para6ProvisoProvidedToBeneficiariesAsNotifiedByFsc : Bool

-- nodes: KR:act:010513:20261209#190-6 KR:act:010513:20261209#190-6-1 KR:act:010513:20261209#190-6-2 KR:act:010513:20261209#190-6-3 KR:act:010513:20261209#190-6-4
def deemedVotingRequirementsSatisfied (f : DeemedVotingFacts) (n : Decree221VotingNoticeMethodFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-6
def deemedVotingTreatmentSatisfied (f : DeemedVotingFacts) (n : Decree221VotingNoticeMethodFacts) (treatedAsVotingWithoutAffectingResolutionContentOfTotalUnitsOwnedByAttendingBeneficiaries : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#190-8
def adjournedMeetingDeemedVotingTreatmentSatisfied (f : DeemedVotingFacts) (n : Decree221VotingNoticeMethodFacts) (treatedAsVotingWithoutAffectingResolutionContentOfTotalUnitsOwnedByAttendingBeneficiaries : Bool) : Bool :=
  BODY

end KR.Act_010513.Art_190
