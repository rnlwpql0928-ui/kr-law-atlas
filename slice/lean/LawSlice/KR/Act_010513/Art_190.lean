/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=190 block_sha256=6a665061b1b002af58eb890dba6d96573ee1bc71b0a0ab5d067cfb79ae2e36c1
@source law_id=010817 mst=292487 ef_yd=20261209 article=220 block_sha256=d48a8f92ac82704588ceee3e6b877f030afcebe1a3e2cf152c09c83b5bd005b5
@source law_id=010817 mst=292487 ef_yd=20261209 article=221 block_sha256=95427a6dc4bca9c479bdc6a1f775c32415a4f9f00878a045d1899aee074c967a
@source law_id=010820 mst=291415 ef_yd=20261020 article=20 block_sha256=ff83c89be68ccbb62ab51ede563dd1059f46198a7e6591e08a08699371920713
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_190

-- nodes: KR:act:010513:20261209#190-1
def beneficiaryMeetingCompositionSatisfied (investmentTrust hasMeetingComposedOfAllBeneficiaries : Bool) : Bool :=
  !investmentTrust ||
  hasMeetingComposedOfAllBeneficiaries

example : beneficiaryMeetingCompositionSatisfied true true = true := by decide
example : beneficiaryMeetingCompositionSatisfied true false = false := by decide
example : beneficiaryMeetingCompositionSatisfied false true = true := by decide

-- nodes: KR:act:010513:20261209#190-1
def meetingResolutionMatterPermitted (matterPrescribedInAct matterPrescribedInTrustContract : Bool) : Bool :=
  matterPrescribedInAct || matterPrescribedInTrustContract

example : meetingResolutionMatterPermitted false true = true := by decide
example : meetingResolutionMatterPermitted false false = false := by decide

-- nodes: KR:act:010513:20261209#190-2
def ordinaryMeetingConvenerSatisfied (convenedByManagerThatEstablishedInvestmentTrust : Bool) : Bool :=
  convenedByManagerThatEstablishedInvestmentTrust

example : ordinaryMeetingConvenerSatisfied true = true := by decide
example : ordinaryMeetingConvenerSatisfied false = false := by decide

-- nodes: KR:act:010513:20261209#190-3 KR:act:010513:20261209#190-7 KR:decree:010817:20261209#220-1 KR:decree:010817:20261209#221-1
def fivePercentOwnershipThreshold (beneficiaryOwnedUnits totalIssuedBeneficiaryCertificateUnits : Nat) : Bool :=
  decide (0 < totalIssuedBeneficiaryCertificateUnits ∧ beneficiaryOwnedUnits * 100 ≥ totalIssuedBeneficiaryCertificateUnits * 5)

example : fivePercentOwnershipThreshold 5 100 = true := by decide
example : fivePercentOwnershipThreshold 4 100 = false := by decide
example : fivePercentOwnershipThreshold 0 0 = false := by decide

-- nodes: KR:act:010513:20261209#190-3
structure MeetingConveningRequestFacts where
  requesterTrusteeKeepingAndManagingInvestmentTrustProperty : Bool
  requesterBeneficiaryOwningAtLeastFivePercentOfTotalIssuedBeneficiaryCertificateUnits : Bool
  writtenStatementOfMeetingPurposeAndReasonForConveningSubmitted : Bool
  requestToEstablishingManagerToConveneBeneficiaryMeeting : Bool

-- nodes: KR:act:010513:20261209#190-3
def meetingConveningRequestEligible (f : MeetingConveningRequestFacts) : Bool :=
  (f.requesterTrusteeKeepingAndManagingInvestmentTrustProperty ||
    f.requesterBeneficiaryOwningAtLeastFivePercentOfTotalIssuedBeneficiaryCertificateUnits) &&
  f.writtenStatementOfMeetingPurposeAndReasonForConveningSubmitted &&
  f.requestToEstablishingManagerToConveneBeneficiaryMeeting

example : meetingConveningRequestEligible ⟨false, true, true, true⟩ = true := by decide
example : meetingConveningRequestEligible ⟨false, false, true, true⟩ = false := by decide
example : meetingConveningRequestEligible ⟨true, false, false, true⟩ = false := by decide

-- nodes: KR:act:010513:20261209#190-3
def requestedMeetingConveningSatisfied (f : MeetingConveningRequestFacts) (establishingManagerConvenedBeneficiaryMeetingWithinOneMonthOfRequest : Bool) : Bool :=
  !(meetingConveningRequestEligible f) ||
  establishingManagerConvenedBeneficiaryMeetingWithinOneMonthOfRequest

example : requestedMeetingConveningSatisfied ⟨true, false, true, true⟩ true = true := by decide
example : requestedMeetingConveningSatisfied ⟨true, false, true, true⟩ false = false := by decide
example : requestedMeetingConveningSatisfied ⟨false, false, true, true⟩ true = true := by decide

-- nodes: KR:act:010513:20261209#190-3
structure FallbackMeetingConveningFacts where
  managerFailedToTakeProceduresToConveneBeneficiaryMeeting : Bool
  managerHasJustifiableReasonForNotTakingProceduresToConveneBeneficiaryMeeting : Bool
  requestingTrusteeOrFivePercentBeneficiaryObtainedFscApproval : Bool

-- nodes: KR:act:010513:20261209#190-3
def fallbackMeetingMayBeHeld (r : MeetingConveningRequestFacts) (f : FallbackMeetingConveningFacts) : Bool :=
  meetingConveningRequestEligible r && f.managerFailedToTakeProceduresToConveneBeneficiaryMeeting &&
  !f.managerHasJustifiableReasonForNotTakingProceduresToConveneBeneficiaryMeeting &&
  f.requestingTrusteeOrFivePercentBeneficiaryObtainedFscApproval

example : fallbackMeetingMayBeHeld ⟨true, false, true, true⟩ ⟨true, false, true⟩ = true := by decide
example : fallbackMeetingMayBeHeld ⟨true, false, true, true⟩ ⟨true, true, true⟩ = false := by decide
example : fallbackMeetingMayBeHeld ⟨true, false, true, true⟩ ⟨true, false, false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#190-2 KR:act:010513:20261209#190-3 KR:act:010513:20261209#190-7
def meetingConvenerEligible (managerThatEstablishedInvestmentTrust trusteeOrFivePercentBeneficiaryConveningUnderArt190Para3Latter : Bool) : Bool :=
  managerThatEstablishedInvestmentTrust || trusteeOrFivePercentBeneficiaryConveningUnderArt190Para3Latter

example : meetingConvenerEligible false true = true := by decide
example : meetingConvenerEligible false false = false := by decide

-- nodes: KR:act:010513:20261209#190-5 KR:act:010513:20261209#190-8
def majorityOfAttendingBeneficiariesVotingRightsThreshold (affirmativeVotingRights attendingBeneficiariesVotingRights : Nat) : Bool :=
  decide (affirmativeVotingRights * 2 > attendingBeneficiariesVotingRights)

example : majorityOfAttendingBeneficiariesVotingRightsThreshold 51 100 = true := by decide
example : majorityOfAttendingBeneficiariesVotingRightsThreshold 50 100 = false := by decide

-- nodes: KR:act:010513:20261209#190-5
def ordinaryStatutoryResolutionIssuedUnitsThreshold (affirmativeUnits totalIssuedBeneficiaryCertificateUnits : Nat) : Bool :=
  decide (0 < totalIssuedBeneficiaryCertificateUnits ∧ affirmativeUnits * 4 ≥ totalIssuedBeneficiaryCertificateUnits)

example : ordinaryStatutoryResolutionIssuedUnitsThreshold 25 100 = true := by decide
example : ordinaryStatutoryResolutionIssuedUnitsThreshold 24 100 = false := by decide
example : ordinaryStatutoryResolutionIssuedUnitsThreshold 0 0 = false := by decide

-- nodes: KR:act:010513:20261209#190-5
def ordinaryContractOnlyResolutionIssuedUnitsThreshold (affirmativeUnits totalIssuedBeneficiaryCertificateUnits : Nat) : Bool :=
  decide (0 < totalIssuedBeneficiaryCertificateUnits ∧ affirmativeUnits * 5 ≥ totalIssuedBeneficiaryCertificateUnits)

example : ordinaryContractOnlyResolutionIssuedUnitsThreshold 20 100 = true := by decide
example : ordinaryContractOnlyResolutionIssuedUnitsThreshold 19 100 = false := by decide
example : ordinaryContractOnlyResolutionIssuedUnitsThreshold 0 0 = false := by decide

-- nodes: KR:act:010513:20261209#190-8
def adjournedStatutoryResolutionIssuedUnitsThreshold (affirmativeUnits totalIssuedBeneficiaryCertificateUnits : Nat) : Bool :=
  decide (0 < totalIssuedBeneficiaryCertificateUnits ∧ affirmativeUnits * 8 ≥ totalIssuedBeneficiaryCertificateUnits)

example : adjournedStatutoryResolutionIssuedUnitsThreshold 10 80 = true := by decide
example : adjournedStatutoryResolutionIssuedUnitsThreshold 9 80 = false := by decide
example : adjournedStatutoryResolutionIssuedUnitsThreshold 0 0 = false := by decide

-- nodes: KR:act:010513:20261209#190-8
def adjournedContractOnlyResolutionIssuedUnitsThreshold (affirmativeUnits totalIssuedBeneficiaryCertificateUnits : Nat) : Bool :=
  decide (0 < totalIssuedBeneficiaryCertificateUnits ∧ affirmativeUnits * 10 ≥ totalIssuedBeneficiaryCertificateUnits)

example : adjournedContractOnlyResolutionIssuedUnitsThreshold 10 100 = true := by decide
example : adjournedContractOnlyResolutionIssuedUnitsThreshold 9 100 = false := by decide
example : adjournedContractOnlyResolutionIssuedUnitsThreshold 0 0 = false := by decide

-- nodes: KR:act:010513:20261209#190-1 KR:act:010513:20261209#190-5
structure MeetingResolutionFacts where
  matterPrescribedInAct : Bool
  matterPrescribedInTrustContract : Bool
  affirmativeVotesMajorityOfAttendingBeneficiariesVotingRights : Bool

-- nodes: KR:act:010513:20261209#190-1 KR:act:010513:20261209#190-5 KR:act:010513:20261209#190-8
def resolutionUnderScopeAndThresholdsSatisfied (f : MeetingResolutionFacts) (statutoryMatterIssuedUnitsThreshold contractOnlyMatterIssuedUnitsThreshold : Bool) : Bool :=
  f.affirmativeVotesMajorityOfAttendingBeneficiariesVotingRights &&
  (if f.matterPrescribedInAct then statutoryMatterIssuedUnitsThreshold
   else f.matterPrescribedInTrustContract && contractOnlyMatterIssuedUnitsThreshold)

example : resolutionUnderScopeAndThresholdsSatisfied ⟨false, true, true⟩ false true = true := by decide
example : resolutionUnderScopeAndThresholdsSatisfied ⟨true, true, true⟩ false true = false := by decide

-- nodes: KR:act:010513:20261209#190-5
def ordinaryMeetingResolutionSatisfied (f : MeetingResolutionFacts) (affirmativeUnitsAtLeastQuarterOfTotalIssuedBeneficiaryCertificateUnits affirmativeUnitsAtLeastFifthOfTotalIssuedBeneficiaryCertificateUnits : Bool) : Bool :=
  resolutionUnderScopeAndThresholdsSatisfied f affirmativeUnitsAtLeastQuarterOfTotalIssuedBeneficiaryCertificateUnits affirmativeUnitsAtLeastFifthOfTotalIssuedBeneficiaryCertificateUnits

example : ordinaryMeetingResolutionSatisfied ⟨true, false, true⟩ true false = true := by decide
example : ordinaryMeetingResolutionSatisfied ⟨true, false, true⟩ false true = false := by decide
example : ordinaryMeetingResolutionSatisfied ⟨false, true, true⟩ false true = true := by decide
example : ordinaryMeetingResolutionSatisfied ⟨false, true, false⟩ true true = false := by decide

-- nodes: KR:act:010513:20261209#190-8
def adjournedMeetingResolutionSatisfied (f : MeetingResolutionFacts) (affirmativeUnitsAtLeastEighthOfTotalIssuedBeneficiaryCertificateUnits affirmativeUnitsAtLeastTenthOfTotalIssuedBeneficiaryCertificateUnits : Bool) : Bool :=
  resolutionUnderScopeAndThresholdsSatisfied f affirmativeUnitsAtLeastEighthOfTotalIssuedBeneficiaryCertificateUnits affirmativeUnitsAtLeastTenthOfTotalIssuedBeneficiaryCertificateUnits

example : adjournedMeetingResolutionSatisfied ⟨true, false, true⟩ true false = true := by decide
example : adjournedMeetingResolutionSatisfied ⟨true, true, true⟩ false true = false := by decide
example : adjournedMeetingResolutionSatisfied ⟨false, true, true⟩ false true = true := by decide

-- nodes: KR:rule:010820:20261020#20-2
structure Rule20PublishedContentFacts where
  allRequiredContentOmittedFromMaterialAlreadyPublishedInOfficialGazetteNewspaperEtc : Bool
  namesAndDatesOfOfficialGazetteNewspaperEtcForAllSuchOmittedContentIndicatedInMaterial : Bool

-- nodes: KR:rule:010820:20261020#20-2
def rule20PublishedContentSubstitutionSatisfied (f : Rule20PublishedContentFacts) : Bool :=
  f.allRequiredContentOmittedFromMaterialAlreadyPublishedInOfficialGazetteNewspaperEtc && f.namesAndDatesOfOfficialGazetteNewspaperEtcForAllSuchOmittedContentIndicatedInMaterial

example : rule20PublishedContentSubstitutionSatisfied ⟨true, true⟩ = true := by decide
example : rule20PublishedContentSubstitutionSatisfied ⟨true, false⟩ = false := by decide

-- nodes: KR:rule:010820:20261020#20-1-1 KR:rule:010820:20261020#20-1 KR:rule:010820:20261020#20-1-2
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
  (!f.beneficiaryMeetingPurposeMatterConcernsTrustContractChange ||
    (f.trustContractChangeMaterialSentToBeneficiary &&
      (f.changePurposeAndContentFullyRecordedInMaterial || rule20PublishedContentSubstitutionSatisfied changePublication))) &&
  (!f.beneficiaryMeetingPurposeMatterConcernsMerger ||
    (f.mergerMaterialSentToBeneficiary && f.documentsUnderActArt193Para4ItemsSentToBeneficiary &&
      (f.mergerPurposeCircumstancesAndMajorContentsOfMergerAgreementFullyRecordedInMaterial ||
        rule20PublishedContentSubstitutionSatisfied mergerPublication)))

example : rule20ReferenceMaterialsSatisfied ⟨true, true, false, true, true, true, true⟩ ⟨true, true⟩ ⟨false, false⟩ = true := by decide
example : rule20ReferenceMaterialsSatisfied ⟨true, true, false, true, true, true, true⟩ ⟨true, false⟩ ⟨false, false⟩ = false := by decide
example : rule20ReferenceMaterialsSatisfied ⟨false, false, false, true, true, true, false⟩ ⟨false, false⟩ ⟨false, false⟩ = false := by decide
example : rule20ReferenceMaterialsSatisfied ⟨false, false, false, false, false, false, false⟩ ⟨false, false⟩ ⟨false, false⟩ = true := by decide

-- nodes: KR:rule:010820:20261020#20-1
def rule20DepositoryAndSettlementInstitutionDispatchSatisfied (depositorySendsVotingFormsUnderDecree220Para3 : Bool) (f : Rule20ReferenceMaterialsFacts) (changePublication mergerPublication : Rule20PublishedContentFacts) : Bool :=
  !depositorySendsVotingFormsUnderDecree220Para3 ||
  (rule20ReferenceMaterialsSatisfied f changePublication mergerPublication)

example : rule20DepositoryAndSettlementInstitutionDispatchSatisfied true ⟨true, true, true, false, false, false, false⟩ ⟨false, false⟩ ⟨false, false⟩ = true := by decide
example : rule20DepositoryAndSettlementInstitutionDispatchSatisfied false ⟨true, true, true, false, false, false, false⟩ ⟨false, false⟩ ⟨false, false⟩ = true := by decide
example : rule20DepositoryAndSettlementInstitutionDispatchSatisfied true ⟨true, true, false, true, true, true, true⟩ ⟨true, false⟩ ⟨false, false⟩ = false := by decide

-- nodes: KR:decree:010817:20261209#220-1
def decree220MeetingNoticeEntrustmentSatisfied (managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter beneficiaryMeetingConveningNoticeEntrustedToElectronicRegistrationInstitution : Bool) : Bool :=
  !managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter ||
  beneficiaryMeetingConveningNoticeEntrustedToElectronicRegistrationInstitution

example : decree220MeetingNoticeEntrustmentSatisfied true true = true := by decide
example : decree220MeetingNoticeEntrustmentSatisfied true false = false := by decide
example : decree220MeetingNoticeEntrustmentSatisfied false true = true := by decide

-- nodes: KR:act:010513:20261209#190-9
def meetingNoticeEntrustmentUnderPara9Satisfied (managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter beneficiaryMeetingConveningNoticeEntrustedToElectronicRegistrationInstitution : Bool) : Bool :=
  decree220MeetingNoticeEntrustmentSatisfied managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter beneficiaryMeetingConveningNoticeEntrustedToElectronicRegistrationInstitution

example : meetingNoticeEntrustmentUnderPara9Satisfied true true = true := by decide
example : meetingNoticeEntrustmentUnderPara9Satisfied false true = true := by decide
example : meetingNoticeEntrustmentUnderPara9Satisfied true false = false := by decide

-- nodes: KR:decree:010817:20261209#220-2
structure Decree220WrittenFormDispatchFacts where
  electronicRegistrationInstitution : Bool
  meetingConveningNotifiedUnderPara1 : Bool
  beneficiaryRequestedWrittenForm : Bool
  writtenFormForVotingRightsExerciseUnderAct190Para6MainSent : Bool

-- nodes: KR:decree:010817:20261209#220-2
def decree220WrittenFormDispatchSatisfied (f : Decree220WrittenFormDispatchFacts) : Bool :=
  !(f.electronicRegistrationInstitution && (f.meetingConveningNotifiedUnderPara1 || f.beneficiaryRequestedWrittenForm)) ||
  f.writtenFormForVotingRightsExerciseUnderAct190Para6MainSent

example : decree220WrittenFormDispatchSatisfied ⟨true, false, true, true⟩ = true := by decide
example : decree220WrittenFormDispatchSatisfied ⟨true, true, false, false⟩ = false := by decide
example : decree220WrittenFormDispatchSatisfied ⟨false, false, true, true⟩ = true := by decide

-- nodes: KR:decree:010817:20261209#220-3
structure Decree220WrittenFormContentsFacts where
  electronicRegistrationInstitutionSendingWrittenVotingFormUnderPara2 : Bool
  beneficiaryIntentClearlyExpressibleByForAgainstEtcMarks : Bool
  votingReferenceMaterialsReceivedFromCollectiveInvestmentManagerAndSent : Bool

-- nodes: KR:decree:010817:20261209#220-3
def decree220WrittenFormContentsAndMaterialsSatisfied (f : Decree220WrittenFormContentsFacts) (m : Rule20ReferenceMaterialsFacts) (changePublication mergerPublication : Rule20PublishedContentFacts) : Bool :=
  !f.electronicRegistrationInstitutionSendingWrittenVotingFormUnderPara2 ||
  (f.beneficiaryIntentClearlyExpressibleByForAgainstEtcMarks &&
  f.votingReferenceMaterialsReceivedFromCollectiveInvestmentManagerAndSent &&
  rule20ReferenceMaterialsSatisfied m changePublication mergerPublication)

example : decree220WrittenFormContentsAndMaterialsSatisfied ⟨true, true, true⟩ ⟨true, true, true, false, false, false, false⟩ ⟨false, false⟩ ⟨false, false⟩ = true := by decide
example : decree220WrittenFormContentsAndMaterialsSatisfied ⟨true, true, true⟩ ⟨true, true, false, false, false, false, false⟩ ⟨false, false⟩ ⟨false, false⟩ = false := by decide
example : decree220WrittenFormContentsAndMaterialsSatisfied ⟨false, true, true⟩ ⟨true, true, true, false, false, false, false⟩ ⟨false, false⟩ ⟨false, false⟩ = true := by decide

-- nodes: KR:act:010513:20261209#190-9
def writtenFormDispatchAndMaterialsUnderPara9Satisfied (d : Decree220WrittenFormDispatchFacts) (f : Decree220WrittenFormContentsFacts) (m : Rule20ReferenceMaterialsFacts) (changePublication mergerPublication : Rule20PublishedContentFacts) : Bool :=
  decree220WrittenFormDispatchSatisfied d && decree220WrittenFormContentsAndMaterialsSatisfied f m changePublication mergerPublication

example : writtenFormDispatchAndMaterialsUnderPara9Satisfied ⟨true, true, false, true⟩ ⟨true, true, true⟩ ⟨false, false, false, false, false, false, false⟩ ⟨false, false⟩ ⟨false, false⟩ = true := by decide
example : writtenFormDispatchAndMaterialsUnderPara9Satisfied ⟨true, true, false, true⟩ ⟨true, false, true⟩ ⟨false, false, false, false, false, false, false⟩ ⟨false, false⟩ ⟨false, false⟩ = false := by decide

-- nodes: KR:decree:010817:20261209#220-1 KR:decree:010817:20261209#220-4
structure Decree220AdjournedMeetingNoticeFacts where
  managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter : Bool
  intendsToConveneAdjournedMeetingUnderAct190Para7 : Bool
  adjournedMeetingConveningNoticeEntrustedToElectronicRegistrationInstitution : Bool
  adjournedMeetingConveningNotifiedByOneWeekBeforeMeetingDateStatingAct190Para8Contents : Bool

-- nodes: KR:decree:010817:20261209#220-4
def decree220AdjournedMeetingNoticeSatisfied (f : Decree220AdjournedMeetingNoticeFacts) : Bool :=
  !(f.managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter && f.intendsToConveneAdjournedMeetingUnderAct190Para7) ||
  (decree220MeetingNoticeEntrustmentSatisfied f.managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter f.adjournedMeetingConveningNoticeEntrustedToElectronicRegistrationInstitution &&
  f.adjournedMeetingConveningNotifiedByOneWeekBeforeMeetingDateStatingAct190Para8Contents)

example : decree220AdjournedMeetingNoticeSatisfied ⟨true, true, true, true⟩ = true := by decide
example : decree220AdjournedMeetingNoticeSatisfied ⟨true, true, true, false⟩ = false := by decide
example : decree220AdjournedMeetingNoticeSatisfied ⟨false, true, true, true⟩ = true := by decide

-- nodes: KR:act:010513:20261209#190-7
def adjournedMeetingConveningSatisfied (managerThatEstablishedInvestmentTrust trusteeOrFivePercentBeneficiaryConveningUnderArt190Para3Latter resolutionUnderPara5NotReached adjournedMeetingConvenedWithinTwoWeeksFromDateResolutionNotReached : Bool) : Bool :=
  !(meetingConvenerEligible managerThatEstablishedInvestmentTrust trusteeOrFivePercentBeneficiaryConveningUnderArt190Para3Latter && resolutionUnderPara5NotReached) ||
  adjournedMeetingConvenedWithinTwoWeeksFromDateResolutionNotReached

example : adjournedMeetingConveningSatisfied false true true true = true := by decide
example : adjournedMeetingConveningSatisfied true false true false = false := by decide
example : adjournedMeetingConveningSatisfied false false true true = true := by decide

-- nodes: KR:act:010513:20261209#190-9
def adjournedMeetingNoticeUnderPara9Satisfied (f : Decree220AdjournedMeetingNoticeFacts) : Bool :=
  decree220AdjournedMeetingNoticeSatisfied f

example : adjournedMeetingNoticeUnderPara9Satisfied ⟨true, true, true, true⟩ = true := by decide
example : adjournedMeetingNoticeUnderPara9Satisfied ⟨true, true, false, true⟩ = false := by decide

-- nodes: KR:decree:010817:20261209#221-1
structure Decree221WrittenVoteSubmissionFacts where
  beneficiaryIntendsToExerciseVotingRightsInWritingUnderAct190Para6Main : Bool
  votingRightsExerciseContentRecordedOnWrittenFormUnderDecree220Para2 : Bool
  writtenFormSubmittedByDayBeforeMeetingToManagerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter : Bool

-- nodes: KR:decree:010817:20261209#221-1
def decree221WrittenVoteSubmissionSatisfied (f : Decree221WrittenVoteSubmissionFacts) : Bool :=
  f.beneficiaryIntendsToExerciseVotingRightsInWritingUnderAct190Para6Main &&
  f.votingRightsExerciseContentRecordedOnWrittenFormUnderDecree220Para2 &&
  f.writtenFormSubmittedByDayBeforeMeetingToManagerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter

example : decree221WrittenVoteSubmissionSatisfied ⟨true, true, true⟩ = true := by decide
example : decree221WrittenVoteSubmissionSatisfied ⟨true, true, false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#190-6 KR:act:010513:20261209#190-9
def writtenVotingByAbsentBeneficiarySatisfied (beneficiaryDoesNotAttendMeeting : Bool) (f : Decree221WrittenVoteSubmissionFacts) : Bool :=
  beneficiaryDoesNotAttendMeeting && decree221WrittenVoteSubmissionSatisfied f

example : writtenVotingByAbsentBeneficiarySatisfied true ⟨true, true, true⟩ = true := by decide
example : writtenVotingByAbsentBeneficiarySatisfied true ⟨true, true, false⟩ = false := by decide

-- nodes: KR:decree:010817:20261209#221-2
def decree221WrittenVoteCountAggregationSatisfied (votingRightsExercisedInWritingUnderAct190Para6MainCount votingRightsExercisedAttendingBeneficiaryMeetingCount combinedBeneficiaryMeetingVotingRightsCount : Nat) : Bool :=
  decide (combinedBeneficiaryMeetingVotingRightsCount = votingRightsExercisedAttendingBeneficiaryMeetingCount + votingRightsExercisedInWritingUnderAct190Para6MainCount)

example : decree221WrittenVoteCountAggregationSatisfied 15 80 95 = true := by decide
example : decree221WrittenVoteCountAggregationSatisfied 15 80 80 = false := by decide

-- nodes: KR:act:010513:20261209#190-9 KR:decree:010817:20261209#221-2
def writtenVoteCountAggregationUnderPara9Satisfied (votingRightsExercisedInWritingUnderAct190Para6MainCount votingRightsExercisedAttendingBeneficiaryMeetingCount combinedBeneficiaryMeetingVotingRightsCount : Nat) : Bool :=
  decree221WrittenVoteCountAggregationSatisfied votingRightsExercisedInWritingUnderAct190Para6MainCount votingRightsExercisedAttendingBeneficiaryMeetingCount combinedBeneficiaryMeetingVotingRightsCount

example : writtenVoteCountAggregationUnderPara9Satisfied 10 20 30 = true := by decide
example : writtenVoteCountAggregationUnderPara9Satisfied 10 20 20 = false := by decide

-- nodes: KR:decree:010817:20261209#221-3
def decree221WrittenMaterialsRetentionSatisfied (collectiveInvestmentManager writtenVotingFormsSubmittedByBeneficiariesUnderPara1AndVotingReferenceMaterialsKeptAtHeadOfficeForSixMonthsFromMeetingDate : Bool) : Bool :=
  !collectiveInvestmentManager ||
  writtenVotingFormsSubmittedByBeneficiariesUnderPara1AndVotingReferenceMaterialsKeptAtHeadOfficeForSixMonthsFromMeetingDate

example : decree221WrittenMaterialsRetentionSatisfied true true = true := by decide
example : decree221WrittenMaterialsRetentionSatisfied true false = false := by decide
example : decree221WrittenMaterialsRetentionSatisfied false false = true := by decide

-- nodes: KR:act:010513:20261209#190-9
def writtenMaterialsRetentionUnderPara9Satisfied (collectiveInvestmentManager writtenVotingFormsSubmittedByBeneficiariesUnderPara1AndVotingReferenceMaterialsKeptAtHeadOfficeForSixMonthsFromMeetingDate : Bool) : Bool :=
  decree221WrittenMaterialsRetentionSatisfied collectiveInvestmentManager writtenVotingFormsSubmittedByBeneficiariesUnderPara1AndVotingReferenceMaterialsKeptAtHeadOfficeForSixMonthsFromMeetingDate

example : writtenMaterialsRetentionUnderPara9Satisfied true true = true := by decide
example : writtenMaterialsRetentionUnderPara9Satisfied true false = false := by decide

-- nodes: KR:decree:010817:20261209#221-4
def decree221InspectionAndCopyingRequestPermitted (beneficiary duringCollectiveInvestmentManagerBusinessHours requestsInspectionAndCopyingOfPara3FormsAndMaterials : Bool) : Bool :=
  beneficiary && duringCollectiveInvestmentManagerBusinessHours && requestsInspectionAndCopyingOfPara3FormsAndMaterials

example : decree221InspectionAndCopyingRequestPermitted true true true = true := by decide
example : decree221InspectionAndCopyingRequestPermitted true false true = false := by decide

-- nodes: KR:act:010513:20261209#190-9
def inspectionAndCopyingRequestUnderPara9Permitted (beneficiary duringCollectiveInvestmentManagerBusinessHours requestsInspectionAndCopyingOfPara3FormsAndMaterials : Bool) : Bool :=
  decree221InspectionAndCopyingRequestPermitted beneficiary duringCollectiveInvestmentManagerBusinessHours requestsInspectionAndCopyingOfPara3FormsAndMaterials

example : inspectionAndCopyingRequestUnderPara9Permitted true true true = true := by decide
example : inspectionAndCopyingRequestUnderPara9Permitted false true true = false := by decide

-- nodes: KR:decree:010817:20261209#221-5
def decree221MeetingChairSelectionSatisfied (chairChosenFromAmongBeneficiaries electedAtBeneficiaryMeeting : Bool) : Bool :=
  chairChosenFromAmongBeneficiaries && electedAtBeneficiaryMeeting

example : decree221MeetingChairSelectionSatisfied true true = true := by decide
example : decree221MeetingChairSelectionSatisfied false true = false := by decide

-- nodes: KR:act:010513:20261209#190-9
def meetingChairSelectionUnderPara9Satisfied (chairChosenFromAmongBeneficiaries electedAtBeneficiaryMeeting : Bool) : Bool :=
  decree221MeetingChairSelectionSatisfied chairChosenFromAmongBeneficiaries electedAtBeneficiaryMeeting

example : meetingChairSelectionUnderPara9Satisfied true true = true := by decide
example : meetingChairSelectionUnderPara9Satisfied true false = false := by decide

-- nodes: KR:decree:010817:20261209#221-6
structure Decree221VotingNoticeMethodFacts where
  noticeConveysContentsRecordedInCollectiveInvestmentAgreementUnderAct190Para6Item2 : Bool
  viaWriting : Bool
  viaTelephoneTelegraphOrFax : Bool
  viaEmail : Bool
  viaSimilarElectronicCommunication : Bool

-- nodes: KR:decree:010817:20261209#221-6
def decree221VotingNoticeMethodSatisfied (f : Decree221VotingNoticeMethodFacts) : Bool :=
  f.noticeConveysContentsRecordedInCollectiveInvestmentAgreementUnderAct190Para6Item2 &&
  (f.viaWriting || f.viaTelephoneTelegraphOrFax || f.viaEmail || f.viaSimilarElectronicCommunication)

example : decree221VotingNoticeMethodSatisfied ⟨true, false, false, true, false⟩ = true := by decide
example : decree221VotingNoticeMethodSatisfied ⟨false, true, true, true, true⟩ = false := by decide
example : decree221VotingNoticeMethodSatisfied ⟨true, false, false, false, false⟩ = false := by decide

-- nodes: KR:decree:010817:20261209#221-7
def decree221DeemedVotingResultProvisionSatisfied (deemedVotingResultsUnderAct190Para6ProvisoProvidedToBeneficiariesAsNotifiedByFsc : Bool) : Bool :=
  deemedVotingResultsUnderAct190Para6ProvisoProvidedToBeneficiariesAsNotifiedByFsc

example : decree221DeemedVotingResultProvisionSatisfied true = true := by decide
example : decree221DeemedVotingResultProvisionSatisfied false = false := by decide

-- nodes: KR:act:010513:20261209#190-6-3
def deemedVotingParticipationThreshold (beneficiaryCertificateUnitsForWhichVotingRightsExercisedAtBeneficiaryMeeting totalIssuedBeneficiaryCertificateUnits : Nat) : Bool :=
  decide (0 < totalIssuedBeneficiaryCertificateUnits ∧ beneficiaryCertificateUnitsForWhichVotingRightsExercisedAtBeneficiaryMeeting * 10 ≥ totalIssuedBeneficiaryCertificateUnits)

example : deemedVotingParticipationThreshold 10 100 = true := by decide
example : deemedVotingParticipationThreshold 9 100 = false := by decide
example : deemedVotingParticipationThreshold 0 0 = false := by decide

-- nodes: KR:act:010513:20261209#190-6-1 KR:act:010513:20261209#190-6-2 KR:act:010513:20261209#190-6-3 KR:decree:010817:20261209#221-7 KR:act:010513:20261209#190-6-4
structure DeemedVotingFacts where
  votingRightsExerciseNoticeGivenToBeneficiary : Bool
  beneficiaryDidNotExerciseVotingRights : Bool
  deemedVotingMethodRecordedInCollectiveInvestmentAgreement : Bool
  beneficiaryCertificateUnitsForWhichVotingRightsExercisedAtBeneficiaryMeetingAtLeastTenthOfTotalIssuedBeneficiaryCertificateUnits : Bool
  deemedVotingResultsUnderAct190Para6ProvisoProvidedToBeneficiariesAsNotifiedByFsc : Bool

-- nodes: KR:act:010513:20261209#190-6 KR:act:010513:20261209#190-6-1 KR:act:010513:20261209#190-6-2 KR:act:010513:20261209#190-6-3 KR:act:010513:20261209#190-6-4
def deemedVotingRequirementsSatisfied (f : DeemedVotingFacts) (n : Decree221VotingNoticeMethodFacts) : Bool :=
  f.votingRightsExerciseNoticeGivenToBeneficiary && decree221VotingNoticeMethodSatisfied n &&
  f.beneficiaryDidNotExerciseVotingRights && f.deemedVotingMethodRecordedInCollectiveInvestmentAgreement &&
  f.beneficiaryCertificateUnitsForWhichVotingRightsExercisedAtBeneficiaryMeetingAtLeastTenthOfTotalIssuedBeneficiaryCertificateUnits &&
  decree221DeemedVotingResultProvisionSatisfied f.deemedVotingResultsUnderAct190Para6ProvisoProvidedToBeneficiariesAsNotifiedByFsc

example : deemedVotingRequirementsSatisfied ⟨true, true, true, true, true⟩ ⟨true, true, false, false, false⟩ = true := by decide
example : deemedVotingRequirementsSatisfied ⟨true, true, true, true, false⟩ ⟨true, true, false, false, false⟩ = false := by decide
example : deemedVotingRequirementsSatisfied ⟨true, true, true, true, true⟩ ⟨true, false, false, false, false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#190-6
def deemedVotingTreatmentSatisfied (f : DeemedVotingFacts) (n : Decree221VotingNoticeMethodFacts) (treatedAsVotingWithoutAffectingResolutionContentOfTotalUnitsOwnedByAttendingBeneficiaries : Bool) : Bool :=
  deemedVotingRequirementsSatisfied f n && treatedAsVotingWithoutAffectingResolutionContentOfTotalUnitsOwnedByAttendingBeneficiaries

example : deemedVotingTreatmentSatisfied ⟨true, true, true, true, true⟩ ⟨true, true, false, false, false⟩ true = true := by decide
example : deemedVotingTreatmentSatisfied ⟨true, true, true, true, true⟩ ⟨true, true, false, false, false⟩ false = false := by decide

-- nodes: KR:act:010513:20261209#190-8
def adjournedMeetingDeemedVotingTreatmentSatisfied (f : DeemedVotingFacts) (n : Decree221VotingNoticeMethodFacts) (treatedAsVotingWithoutAffectingResolutionContentOfTotalUnitsOwnedByAttendingBeneficiaries : Bool) : Bool :=
  deemedVotingTreatmentSatisfied f n treatedAsVotingWithoutAffectingResolutionContentOfTotalUnitsOwnedByAttendingBeneficiaries

example : adjournedMeetingDeemedVotingTreatmentSatisfied ⟨true, true, true, true, true⟩ ⟨true, true, false, false, false⟩ true = true := by decide
example : adjournedMeetingDeemedVotingTreatmentSatisfied ⟨true, false, true, true, true⟩ ⟨true, true, false, false, false⟩ true = false := by decide

end KR.Act_010513.Art_190
