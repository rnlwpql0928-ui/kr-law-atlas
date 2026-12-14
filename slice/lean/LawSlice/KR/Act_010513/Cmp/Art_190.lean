import LawSlice.KR.Act_010513.Art_190
import LawSlice.KR.Act_010513.Alt.Art_190

namespace KR.Act_010513.Art_190.Cmp

open KR.Act_010513.Art_190

set_option maxHeartbeats 0
set_option maxRecDepth 4096

def bools : List Bool := [true, false]

/-- Both uniform bases, plus every single and unordered pair of flipped fields. -/
def flipMasks (n : Nat) : List (Array Bool) :=
  let flips : List (List Nat) := [[]] ++ (List.range n).map (fun i => [i]) ++
    (List.range n).flatMap (fun i => ((List.range n).filter (fun j => i < j)).map (fun j => [i, j]))
  bools.flatMap (fun base => flips.map (fun fs =>
    ((List.range n).map (fun i => if fs.contains i then !base else base)).toArray))

structure Comparison where
  name : String
  inputs : Nat
  diff : Nat
  exhaustive : Bool
  witnesses : List String

def runComparison {α : Type} (name : String) (inputs : List α) (a b : α → Bool)
    (render : α → String) (exhaustive : Bool) : Comparison := Id.run do
  let mut diff := 0
  let mut witnesses : List String := []
  for input in inputs do
    let av := a input
    let bv := b input
    if av != bv then
      diff := diff + 1
      if witnesses.length < 5 then
        witnesses := witnesses ++ [s!"DIFF {name} A={av} B={bv} input={render input}"]
  return ⟨name, inputs.length, diff, exhaustive, witnesses⟩

def printComparison (r : Comparison) : IO Unit := do
  IO.println s!"CMP {r.name} inputs={r.inputs} diff={r.diff} exhaustive={r.exhaustive}"
  for w in r.witnesses do
    IO.println w

def allMeetingConveningRequestFacts : List MeetingConveningRequestFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.flatMap (fun x2 =>
        bools.map (fun x3 => ⟨x0, x1, x2, x3⟩))))

def bitsMeetingConveningRequestFacts (xs : Array Bool) (offset : Nat) : MeetingConveningRequestFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!, xs[offset + 3]!⟩

def showMeetingConveningRequestFacts (argName : String) (x : MeetingConveningRequestFacts) : String :=
  String.intercalate ", " [argName ++ ".requesterTrusteeKeepingAndManagingInvestmentTrustProperty=" ++ toString x.requesterTrusteeKeepingAndManagingInvestmentTrustProperty,
    argName ++ ".requesterBeneficiaryOwningAtLeastFivePercentOfTotalIssuedBeneficiaryCertificateUnits=" ++ toString x.requesterBeneficiaryOwningAtLeastFivePercentOfTotalIssuedBeneficiaryCertificateUnits,
    argName ++ ".writtenStatementOfMeetingPurposeAndReasonForConveningSubmitted=" ++ toString x.writtenStatementOfMeetingPurposeAndReasonForConveningSubmitted,
    argName ++ ".requestToEstablishingManagerToConveneBeneficiaryMeeting=" ++ toString x.requestToEstablishingManagerToConveneBeneficiaryMeeting]

def allFallbackMeetingConveningFacts : List FallbackMeetingConveningFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.map (fun x2 => ⟨x0, x1, x2⟩)))

def bitsFallbackMeetingConveningFacts (xs : Array Bool) (offset : Nat) : FallbackMeetingConveningFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!⟩

def showFallbackMeetingConveningFacts (argName : String) (x : FallbackMeetingConveningFacts) : String :=
  String.intercalate ", " [argName ++ ".managerFailedToTakeProceduresToConveneBeneficiaryMeeting=" ++ toString x.managerFailedToTakeProceduresToConveneBeneficiaryMeeting,
    argName ++ ".managerHasJustifiableReasonForNotTakingProceduresToConveneBeneficiaryMeeting=" ++ toString x.managerHasJustifiableReasonForNotTakingProceduresToConveneBeneficiaryMeeting,
    argName ++ ".requestingTrusteeOrFivePercentBeneficiaryObtainedFscApproval=" ++ toString x.requestingTrusteeOrFivePercentBeneficiaryObtainedFscApproval]

def allMeetingResolutionFacts : List MeetingResolutionFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.map (fun x2 => ⟨x0, x1, x2⟩)))

def bitsMeetingResolutionFacts (xs : Array Bool) (offset : Nat) : MeetingResolutionFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!⟩

def showMeetingResolutionFacts (argName : String) (x : MeetingResolutionFacts) : String :=
  String.intercalate ", " [argName ++ ".matterPrescribedInAct=" ++ toString x.matterPrescribedInAct,
    argName ++ ".matterPrescribedInTrustContract=" ++ toString x.matterPrescribedInTrustContract,
    argName ++ ".affirmativeVotesMajorityOfAttendingBeneficiariesVotingRights=" ++ toString x.affirmativeVotesMajorityOfAttendingBeneficiariesVotingRights]

def allRule20PublishedContentFacts : List Rule20PublishedContentFacts :=
  bools.flatMap (fun x0 =>
    bools.map (fun x1 => ⟨x0, x1⟩))

def bitsRule20PublishedContentFacts (xs : Array Bool) (offset : Nat) : Rule20PublishedContentFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!⟩

def showRule20PublishedContentFacts (argName : String) (x : Rule20PublishedContentFacts) : String :=
  String.intercalate ", " [argName ++ ".allRequiredContentOmittedFromMaterialAlreadyPublishedInOfficialGazetteNewspaperEtc=" ++ toString x.allRequiredContentOmittedFromMaterialAlreadyPublishedInOfficialGazetteNewspaperEtc,
    argName ++ ".namesAndDatesOfOfficialGazetteNewspaperEtcForAllSuchOmittedContentIndicatedInMaterial=" ++ toString x.namesAndDatesOfOfficialGazetteNewspaperEtcForAllSuchOmittedContentIndicatedInMaterial]

def allRule20ReferenceMaterialsFacts : List Rule20ReferenceMaterialsFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.flatMap (fun x2 =>
        bools.flatMap (fun x3 =>
          bools.flatMap (fun x4 =>
            bools.flatMap (fun x5 =>
              bools.map (fun x6 => ⟨x0, x1, x2, x3, x4, x5, x6⟩)))))))

def bitsRule20ReferenceMaterialsFacts (xs : Array Bool) (offset : Nat) : Rule20ReferenceMaterialsFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!, xs[offset + 3]!, xs[offset + 4]!, xs[offset + 5]!, xs[offset + 6]!⟩

def showRule20ReferenceMaterialsFacts (argName : String) (x : Rule20ReferenceMaterialsFacts) : String :=
  String.intercalate ", " [argName ++ ".beneficiaryMeetingPurposeMatterConcernsTrustContractChange=" ++ toString x.beneficiaryMeetingPurposeMatterConcernsTrustContractChange,
    argName ++ ".trustContractChangeMaterialSentToBeneficiary=" ++ toString x.trustContractChangeMaterialSentToBeneficiary,
    argName ++ ".changePurposeAndContentFullyRecordedInMaterial=" ++ toString x.changePurposeAndContentFullyRecordedInMaterial,
    argName ++ ".beneficiaryMeetingPurposeMatterConcernsMerger=" ++ toString x.beneficiaryMeetingPurposeMatterConcernsMerger,
    argName ++ ".mergerMaterialSentToBeneficiary=" ++ toString x.mergerMaterialSentToBeneficiary,
    argName ++ ".mergerPurposeCircumstancesAndMajorContentsOfMergerAgreementFullyRecordedInMaterial=" ++ toString x.mergerPurposeCircumstancesAndMajorContentsOfMergerAgreementFullyRecordedInMaterial,
    argName ++ ".documentsUnderActArt193Para4ItemsSentToBeneficiary=" ++ toString x.documentsUnderActArt193Para4ItemsSentToBeneficiary]

def allDecree220WrittenFormDispatchFacts : List Decree220WrittenFormDispatchFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.flatMap (fun x2 =>
        bools.map (fun x3 => ⟨x0, x1, x2, x3⟩))))

def bitsDecree220WrittenFormDispatchFacts (xs : Array Bool) (offset : Nat) : Decree220WrittenFormDispatchFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!, xs[offset + 3]!⟩

def showDecree220WrittenFormDispatchFacts (argName : String) (x : Decree220WrittenFormDispatchFacts) : String :=
  String.intercalate ", " [argName ++ ".electronicRegistrationInstitution=" ++ toString x.electronicRegistrationInstitution,
    argName ++ ".meetingConveningNotifiedUnderPara1=" ++ toString x.meetingConveningNotifiedUnderPara1,
    argName ++ ".beneficiaryRequestedWrittenForm=" ++ toString x.beneficiaryRequestedWrittenForm,
    argName ++ ".writtenFormForVotingRightsExerciseUnderAct190Para6MainSent=" ++ toString x.writtenFormForVotingRightsExerciseUnderAct190Para6MainSent]

def allDecree220WrittenFormContentsFacts : List Decree220WrittenFormContentsFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.map (fun x2 => ⟨x0, x1, x2⟩)))

def bitsDecree220WrittenFormContentsFacts (xs : Array Bool) (offset : Nat) : Decree220WrittenFormContentsFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!⟩

def showDecree220WrittenFormContentsFacts (argName : String) (x : Decree220WrittenFormContentsFacts) : String :=
  String.intercalate ", " [argName ++ ".electronicRegistrationInstitutionSendingWrittenVotingFormUnderPara2=" ++ toString x.electronicRegistrationInstitutionSendingWrittenVotingFormUnderPara2,
    argName ++ ".beneficiaryIntentClearlyExpressibleByForAgainstEtcMarks=" ++ toString x.beneficiaryIntentClearlyExpressibleByForAgainstEtcMarks,
    argName ++ ".votingReferenceMaterialsReceivedFromCollectiveInvestmentManagerAndSent=" ++ toString x.votingReferenceMaterialsReceivedFromCollectiveInvestmentManagerAndSent]

def allDecree220AdjournedMeetingNoticeFacts : List Decree220AdjournedMeetingNoticeFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.flatMap (fun x2 =>
        bools.map (fun x3 => ⟨x0, x1, x2, x3⟩))))

def bitsDecree220AdjournedMeetingNoticeFacts (xs : Array Bool) (offset : Nat) : Decree220AdjournedMeetingNoticeFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!, xs[offset + 3]!⟩

def showDecree220AdjournedMeetingNoticeFacts (argName : String) (x : Decree220AdjournedMeetingNoticeFacts) : String :=
  String.intercalate ", " [argName ++ ".managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter=" ++ toString x.managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter,
    argName ++ ".intendsToConveneAdjournedMeetingUnderAct190Para7=" ++ toString x.intendsToConveneAdjournedMeetingUnderAct190Para7,
    argName ++ ".adjournedMeetingConveningNoticeEntrustedToElectronicRegistrationInstitution=" ++ toString x.adjournedMeetingConveningNoticeEntrustedToElectronicRegistrationInstitution,
    argName ++ ".adjournedMeetingConveningNotifiedByOneWeekBeforeMeetingDateStatingAct190Para8Contents=" ++ toString x.adjournedMeetingConveningNotifiedByOneWeekBeforeMeetingDateStatingAct190Para8Contents]

def allDecree221WrittenVoteSubmissionFacts : List Decree221WrittenVoteSubmissionFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.map (fun x2 => ⟨x0, x1, x2⟩)))

def bitsDecree221WrittenVoteSubmissionFacts (xs : Array Bool) (offset : Nat) : Decree221WrittenVoteSubmissionFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!⟩

def showDecree221WrittenVoteSubmissionFacts (argName : String) (x : Decree221WrittenVoteSubmissionFacts) : String :=
  String.intercalate ", " [argName ++ ".beneficiaryIntendsToExerciseVotingRightsInWritingUnderAct190Para6Main=" ++ toString x.beneficiaryIntendsToExerciseVotingRightsInWritingUnderAct190Para6Main,
    argName ++ ".votingRightsExerciseContentRecordedOnWrittenFormUnderDecree220Para2=" ++ toString x.votingRightsExerciseContentRecordedOnWrittenFormUnderDecree220Para2,
    argName ++ ".writtenFormSubmittedByDayBeforeMeetingToManagerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter=" ++ toString x.writtenFormSubmittedByDayBeforeMeetingToManagerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter]

def allDecree221VotingNoticeMethodFacts : List Decree221VotingNoticeMethodFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.flatMap (fun x2 =>
        bools.flatMap (fun x3 =>
          bools.map (fun x4 => ⟨x0, x1, x2, x3, x4⟩)))))

def bitsDecree221VotingNoticeMethodFacts (xs : Array Bool) (offset : Nat) : Decree221VotingNoticeMethodFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!, xs[offset + 3]!, xs[offset + 4]!⟩

def showDecree221VotingNoticeMethodFacts (argName : String) (x : Decree221VotingNoticeMethodFacts) : String :=
  String.intercalate ", " [argName ++ ".noticeConveysContentsRecordedInCollectiveInvestmentAgreementUnderAct190Para6Item2=" ++ toString x.noticeConveysContentsRecordedInCollectiveInvestmentAgreementUnderAct190Para6Item2,
    argName ++ ".viaWriting=" ++ toString x.viaWriting,
    argName ++ ".viaTelephoneTelegraphOrFax=" ++ toString x.viaTelephoneTelegraphOrFax,
    argName ++ ".viaEmail=" ++ toString x.viaEmail,
    argName ++ ".viaSimilarElectronicCommunication=" ++ toString x.viaSimilarElectronicCommunication]

def allDeemedVotingFacts : List DeemedVotingFacts :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.flatMap (fun x2 =>
        bools.flatMap (fun x3 =>
          bools.map (fun x4 => ⟨x0, x1, x2, x3, x4⟩)))))

def bitsDeemedVotingFacts (xs : Array Bool) (offset : Nat) : DeemedVotingFacts :=
  ⟨xs[offset + 0]!, xs[offset + 1]!, xs[offset + 2]!, xs[offset + 3]!, xs[offset + 4]!⟩

def showDeemedVotingFacts (argName : String) (x : DeemedVotingFacts) : String :=
  String.intercalate ", " [argName ++ ".votingRightsExerciseNoticeGivenToBeneficiary=" ++ toString x.votingRightsExerciseNoticeGivenToBeneficiary,
    argName ++ ".beneficiaryDidNotExerciseVotingRights=" ++ toString x.beneficiaryDidNotExerciseVotingRights,
    argName ++ ".deemedVotingMethodRecordedInCollectiveInvestmentAgreement=" ++ toString x.deemedVotingMethodRecordedInCollectiveInvestmentAgreement,
    argName ++ ".beneficiaryCertificateUnitsForWhichVotingRightsExercisedAtBeneficiaryMeetingAtLeastTenthOfTotalIssuedBeneficiaryCertificateUnits=" ++ toString x.beneficiaryCertificateUnitsForWhichVotingRightsExercisedAtBeneficiaryMeetingAtLeastTenthOfTotalIssuedBeneficiaryCertificateUnits,
    argName ++ ".deemedVotingResultsUnderAct190Para6ProvisoProvidedToBeneficiariesAsNotifiedByFsc=" ++ toString x.deemedVotingResultsUnderAct190Para6ProvisoProvidedToBeneficiariesAsNotifiedByFsc]

def inputs_beneficiaryMeetingCompositionSatisfied : List (Bool × Bool) :=
  bools.flatMap (fun x0 =>
    bools.map (fun x1 => (x0, x1)))

def result_beneficiaryMeetingCompositionSatisfied : Comparison :=
  runComparison "beneficiaryMeetingCompositionSatisfied" inputs_beneficiaryMeetingCompositionSatisfied
    (fun (x0, x1) => KR.Act_010513.Art_190.beneficiaryMeetingCompositionSatisfied x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.beneficiaryMeetingCompositionSatisfied x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["investmentTrust=" ++ toString x0, "hasMeetingComposedOfAllBeneficiaries=" ++ toString x1]) true

#eval printComparison result_beneficiaryMeetingCompositionSatisfied

def inputs_meetingResolutionMatterPermitted : List (Bool × Bool) :=
  bools.flatMap (fun x0 =>
    bools.map (fun x1 => (x0, x1)))

def result_meetingResolutionMatterPermitted : Comparison :=
  runComparison "meetingResolutionMatterPermitted" inputs_meetingResolutionMatterPermitted
    (fun (x0, x1) => KR.Act_010513.Art_190.meetingResolutionMatterPermitted x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.meetingResolutionMatterPermitted x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["matterPrescribedInAct=" ++ toString x0, "matterPrescribedInTrustContract=" ++ toString x1]) true

#eval printComparison result_meetingResolutionMatterPermitted

def inputs_ordinaryMeetingConvenerSatisfied : List (Bool) :=
  bools.map (fun x0 => x0)

def result_ordinaryMeetingConvenerSatisfied : Comparison :=
  runComparison "ordinaryMeetingConvenerSatisfied" inputs_ordinaryMeetingConvenerSatisfied
    (fun x0 => KR.Act_010513.Art_190.ordinaryMeetingConvenerSatisfied x0)
    (fun x0 => KR.Act_010513.Art_190.Alt.ordinaryMeetingConvenerSatisfied x0)
    (fun x0 => String.intercalate ", " ["convenedByManagerThatEstablishedInvestmentTrust=" ++ toString x0]) true

#eval printComparison result_ordinaryMeetingConvenerSatisfied

-- Numeric samples from the linked scope nodes: KR:act:010513:20261209#190-3 KR:act:010513:20261209#190-7 KR:decree:010817:20261209#220-1 KR:decree:010817:20261209#221-1
def nums_fivePercentOwnershipThreshold : List Nat := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 24, 25, 26, 27, 28, 29, 30, 99, 100, 101, 189, 190, 191, 219, 220, 221, 2007, 2008, 2009, 2012, 2013, 2014, 2018, 2019, 2020]

def inputs_fivePercentOwnershipThreshold : List (Nat × Nat) :=
  nums_fivePercentOwnershipThreshold.flatMap (fun x0 =>
    nums_fivePercentOwnershipThreshold.map (fun x1 => (x0, x1)))

def result_fivePercentOwnershipThreshold : Comparison :=
  runComparison "fivePercentOwnershipThreshold" inputs_fivePercentOwnershipThreshold
    (fun (x0, x1) => KR.Act_010513.Art_190.fivePercentOwnershipThreshold x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.fivePercentOwnershipThreshold x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["beneficiaryOwnedUnits=" ++ toString x0, "totalIssuedBeneficiaryCertificateUnits=" ++ toString x1]) false

#eval printComparison result_fivePercentOwnershipThreshold

def inputs_meetingConveningRequestEligible : List (MeetingConveningRequestFacts) :=
  allMeetingConveningRequestFacts.map (fun x0 => x0)

def result_meetingConveningRequestEligible : Comparison :=
  runComparison "meetingConveningRequestEligible" inputs_meetingConveningRequestEligible
    (fun x0 => KR.Act_010513.Art_190.meetingConveningRequestEligible x0)
    (fun x0 => KR.Act_010513.Art_190.Alt.meetingConveningRequestEligible x0)
    (fun x0 => String.intercalate ", " [showMeetingConveningRequestFacts "f" x0]) true

#eval printComparison result_meetingConveningRequestEligible

def inputs_requestedMeetingConveningSatisfied : List (MeetingConveningRequestFacts × Bool) :=
  allMeetingConveningRequestFacts.flatMap (fun x0 =>
    bools.map (fun x1 => (x0, x1)))

def result_requestedMeetingConveningSatisfied : Comparison :=
  runComparison "requestedMeetingConveningSatisfied" inputs_requestedMeetingConveningSatisfied
    (fun (x0, x1) => KR.Act_010513.Art_190.requestedMeetingConveningSatisfied x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.requestedMeetingConveningSatisfied x0 x1)
    (fun (x0, x1) => String.intercalate ", " [showMeetingConveningRequestFacts "f" x0, "establishingManagerConvenedBeneficiaryMeetingWithinOneMonthOfRequest=" ++ toString x1]) true

#eval printComparison result_requestedMeetingConveningSatisfied

def inputs_fallbackMeetingMayBeHeld : List (MeetingConveningRequestFacts × FallbackMeetingConveningFacts) :=
  allMeetingConveningRequestFacts.flatMap (fun x0 =>
    allFallbackMeetingConveningFacts.map (fun x1 => (x0, x1)))

def result_fallbackMeetingMayBeHeld : Comparison :=
  runComparison "fallbackMeetingMayBeHeld" inputs_fallbackMeetingMayBeHeld
    (fun (x0, x1) => KR.Act_010513.Art_190.fallbackMeetingMayBeHeld x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.fallbackMeetingMayBeHeld x0 x1)
    (fun (x0, x1) => String.intercalate ", " [showMeetingConveningRequestFacts "r" x0, showFallbackMeetingConveningFacts "f" x1]) true

#eval printComparison result_fallbackMeetingMayBeHeld

def inputs_meetingConvenerEligible : List (Bool × Bool) :=
  bools.flatMap (fun x0 =>
    bools.map (fun x1 => (x0, x1)))

def result_meetingConvenerEligible : Comparison :=
  runComparison "meetingConvenerEligible" inputs_meetingConvenerEligible
    (fun (x0, x1) => KR.Act_010513.Art_190.meetingConvenerEligible x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.meetingConvenerEligible x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["managerThatEstablishedInvestmentTrust=" ++ toString x0, "trusteeOrFivePercentBeneficiaryConveningUnderArt190Para3Latter=" ++ toString x1]) true

#eval printComparison result_meetingConvenerEligible

-- Numeric samples from the linked scope nodes: KR:act:010513:20261209#190-5 KR:act:010513:20261209#190-8
def nums_majorityOfAttendingBeneficiariesVotingRightsThreshold : List Nat := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 27, 28, 29, 2012, 2013, 2014]

def inputs_majorityOfAttendingBeneficiariesVotingRightsThreshold : List (Nat × Nat) :=
  nums_majorityOfAttendingBeneficiariesVotingRightsThreshold.flatMap (fun x0 =>
    nums_majorityOfAttendingBeneficiariesVotingRightsThreshold.map (fun x1 => (x0, x1)))

def result_majorityOfAttendingBeneficiariesVotingRightsThreshold : Comparison :=
  runComparison "majorityOfAttendingBeneficiariesVotingRightsThreshold" inputs_majorityOfAttendingBeneficiariesVotingRightsThreshold
    (fun (x0, x1) => KR.Act_010513.Art_190.majorityOfAttendingBeneficiariesVotingRightsThreshold x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.majorityOfAttendingBeneficiariesVotingRightsThreshold x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["affirmativeVotingRights=" ++ toString x0, "attendingBeneficiariesVotingRights=" ++ toString x1]) false

#eval printComparison result_majorityOfAttendingBeneficiariesVotingRightsThreshold

-- Numeric samples from the linked scope nodes: KR:act:010513:20261209#190-5
def nums_ordinaryStatutoryResolutionIssuedUnitsThreshold : List Nat := [0, 1, 2, 3, 4, 5, 6, 27, 28, 29, 2012, 2013, 2014]

def inputs_ordinaryStatutoryResolutionIssuedUnitsThreshold : List (Nat × Nat) :=
  nums_ordinaryStatutoryResolutionIssuedUnitsThreshold.flatMap (fun x0 =>
    nums_ordinaryStatutoryResolutionIssuedUnitsThreshold.map (fun x1 => (x0, x1)))

def result_ordinaryStatutoryResolutionIssuedUnitsThreshold : Comparison :=
  runComparison "ordinaryStatutoryResolutionIssuedUnitsThreshold" inputs_ordinaryStatutoryResolutionIssuedUnitsThreshold
    (fun (x0, x1) => KR.Act_010513.Art_190.ordinaryStatutoryResolutionIssuedUnitsThreshold x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.ordinaryStatutoryResolutionIssuedUnitsThreshold x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["affirmativeUnits=" ++ toString x0, "totalIssuedBeneficiaryCertificateUnits=" ++ toString x1]) false

#eval printComparison result_ordinaryStatutoryResolutionIssuedUnitsThreshold

-- Numeric samples from the linked scope nodes: KR:act:010513:20261209#190-5
def nums_ordinaryContractOnlyResolutionIssuedUnitsThreshold : List Nat := [0, 1, 2, 3, 4, 5, 6, 27, 28, 29, 2012, 2013, 2014]

def inputs_ordinaryContractOnlyResolutionIssuedUnitsThreshold : List (Nat × Nat) :=
  nums_ordinaryContractOnlyResolutionIssuedUnitsThreshold.flatMap (fun x0 =>
    nums_ordinaryContractOnlyResolutionIssuedUnitsThreshold.map (fun x1 => (x0, x1)))

def result_ordinaryContractOnlyResolutionIssuedUnitsThreshold : Comparison :=
  runComparison "ordinaryContractOnlyResolutionIssuedUnitsThreshold" inputs_ordinaryContractOnlyResolutionIssuedUnitsThreshold
    (fun (x0, x1) => KR.Act_010513.Art_190.ordinaryContractOnlyResolutionIssuedUnitsThreshold x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.ordinaryContractOnlyResolutionIssuedUnitsThreshold x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["affirmativeUnits=" ++ toString x0, "totalIssuedBeneficiaryCertificateUnits=" ++ toString x1]) false

#eval printComparison result_ordinaryContractOnlyResolutionIssuedUnitsThreshold

-- Numeric samples from the linked scope nodes: KR:act:010513:20261209#190-8
def nums_adjournedStatutoryResolutionIssuedUnitsThreshold : List Nat := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 27, 28, 29, 2012, 2013, 2014]

def inputs_adjournedStatutoryResolutionIssuedUnitsThreshold : List (Nat × Nat) :=
  nums_adjournedStatutoryResolutionIssuedUnitsThreshold.flatMap (fun x0 =>
    nums_adjournedStatutoryResolutionIssuedUnitsThreshold.map (fun x1 => (x0, x1)))

def result_adjournedStatutoryResolutionIssuedUnitsThreshold : Comparison :=
  runComparison "adjournedStatutoryResolutionIssuedUnitsThreshold" inputs_adjournedStatutoryResolutionIssuedUnitsThreshold
    (fun (x0, x1) => KR.Act_010513.Art_190.adjournedStatutoryResolutionIssuedUnitsThreshold x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.adjournedStatutoryResolutionIssuedUnitsThreshold x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["affirmativeUnits=" ++ toString x0, "totalIssuedBeneficiaryCertificateUnits=" ++ toString x1]) false

#eval printComparison result_adjournedStatutoryResolutionIssuedUnitsThreshold

-- Numeric samples from the linked scope nodes: KR:act:010513:20261209#190-8
def nums_adjournedContractOnlyResolutionIssuedUnitsThreshold : List Nat := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 27, 28, 29, 2012, 2013, 2014]

def inputs_adjournedContractOnlyResolutionIssuedUnitsThreshold : List (Nat × Nat) :=
  nums_adjournedContractOnlyResolutionIssuedUnitsThreshold.flatMap (fun x0 =>
    nums_adjournedContractOnlyResolutionIssuedUnitsThreshold.map (fun x1 => (x0, x1)))

def result_adjournedContractOnlyResolutionIssuedUnitsThreshold : Comparison :=
  runComparison "adjournedContractOnlyResolutionIssuedUnitsThreshold" inputs_adjournedContractOnlyResolutionIssuedUnitsThreshold
    (fun (x0, x1) => KR.Act_010513.Art_190.adjournedContractOnlyResolutionIssuedUnitsThreshold x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.adjournedContractOnlyResolutionIssuedUnitsThreshold x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["affirmativeUnits=" ++ toString x0, "totalIssuedBeneficiaryCertificateUnits=" ++ toString x1]) false

#eval printComparison result_adjournedContractOnlyResolutionIssuedUnitsThreshold

def inputs_resolutionUnderScopeAndThresholdsSatisfied : List (MeetingResolutionFacts × Bool × Bool) :=
  allMeetingResolutionFacts.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.map (fun x2 => (x0, x1, x2))))

def result_resolutionUnderScopeAndThresholdsSatisfied : Comparison :=
  runComparison "resolutionUnderScopeAndThresholdsSatisfied" inputs_resolutionUnderScopeAndThresholdsSatisfied
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.resolutionUnderScopeAndThresholdsSatisfied x0 x1 x2)
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.Alt.resolutionUnderScopeAndThresholdsSatisfied x0 x1 x2)
    (fun (x0, x1, x2) => String.intercalate ", " [showMeetingResolutionFacts "f" x0, "statutoryMatterIssuedUnitsThreshold=" ++ toString x1, "contractOnlyMatterIssuedUnitsThreshold=" ++ toString x2]) true

#eval printComparison result_resolutionUnderScopeAndThresholdsSatisfied

def inputs_ordinaryMeetingResolutionSatisfied : List (MeetingResolutionFacts × Bool × Bool) :=
  allMeetingResolutionFacts.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.map (fun x2 => (x0, x1, x2))))

def result_ordinaryMeetingResolutionSatisfied : Comparison :=
  runComparison "ordinaryMeetingResolutionSatisfied" inputs_ordinaryMeetingResolutionSatisfied
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.ordinaryMeetingResolutionSatisfied x0 x1 x2)
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.Alt.ordinaryMeetingResolutionSatisfied x0 x1 x2)
    (fun (x0, x1, x2) => String.intercalate ", " [showMeetingResolutionFacts "f" x0, "affirmativeUnitsAtLeastQuarterOfTotalIssuedBeneficiaryCertificateUnits=" ++ toString x1, "affirmativeUnitsAtLeastFifthOfTotalIssuedBeneficiaryCertificateUnits=" ++ toString x2]) true

#eval printComparison result_ordinaryMeetingResolutionSatisfied

def inputs_adjournedMeetingResolutionSatisfied : List (MeetingResolutionFacts × Bool × Bool) :=
  allMeetingResolutionFacts.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.map (fun x2 => (x0, x1, x2))))

def result_adjournedMeetingResolutionSatisfied : Comparison :=
  runComparison "adjournedMeetingResolutionSatisfied" inputs_adjournedMeetingResolutionSatisfied
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.adjournedMeetingResolutionSatisfied x0 x1 x2)
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.Alt.adjournedMeetingResolutionSatisfied x0 x1 x2)
    (fun (x0, x1, x2) => String.intercalate ", " [showMeetingResolutionFacts "f" x0, "affirmativeUnitsAtLeastEighthOfTotalIssuedBeneficiaryCertificateUnits=" ++ toString x1, "affirmativeUnitsAtLeastTenthOfTotalIssuedBeneficiaryCertificateUnits=" ++ toString x2]) true

#eval printComparison result_adjournedMeetingResolutionSatisfied

def inputs_rule20PublishedContentSubstitutionSatisfied : List (Rule20PublishedContentFacts) :=
  allRule20PublishedContentFacts.map (fun x0 => x0)

def result_rule20PublishedContentSubstitutionSatisfied : Comparison :=
  runComparison "rule20PublishedContentSubstitutionSatisfied" inputs_rule20PublishedContentSubstitutionSatisfied
    (fun x0 => KR.Act_010513.Art_190.rule20PublishedContentSubstitutionSatisfied x0)
    (fun x0 => KR.Act_010513.Art_190.Alt.rule20PublishedContentSubstitutionSatisfied x0)
    (fun x0 => String.intercalate ", " [showRule20PublishedContentFacts "f" x0]) true

#eval printComparison result_rule20PublishedContentSubstitutionSatisfied

def inputs_rule20ReferenceMaterialsSatisfied : List (Rule20ReferenceMaterialsFacts × Rule20PublishedContentFacts × Rule20PublishedContentFacts) :=
  allRule20ReferenceMaterialsFacts.flatMap (fun x0 =>
    allRule20PublishedContentFacts.flatMap (fun x1 =>
      allRule20PublishedContentFacts.map (fun x2 => (x0, x1, x2))))

def result_rule20ReferenceMaterialsSatisfied : Comparison :=
  runComparison "rule20ReferenceMaterialsSatisfied" inputs_rule20ReferenceMaterialsSatisfied
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.rule20ReferenceMaterialsSatisfied x0 x1 x2)
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.Alt.rule20ReferenceMaterialsSatisfied x0 x1 x2)
    (fun (x0, x1, x2) => String.intercalate ", " [showRule20ReferenceMaterialsFacts "f" x0, showRule20PublishedContentFacts "changePublication" x1, showRule20PublishedContentFacts "mergerPublication" x2]) true

#eval printComparison result_rule20ReferenceMaterialsSatisfied

def inputs_rule20DepositoryAndSettlementInstitutionDispatchSatisfied : List (Bool × Rule20ReferenceMaterialsFacts × Rule20PublishedContentFacts × Rule20PublishedContentFacts) :=
  bools.flatMap (fun x0 =>
    allRule20ReferenceMaterialsFacts.flatMap (fun x1 =>
      allRule20PublishedContentFacts.flatMap (fun x2 =>
        allRule20PublishedContentFacts.map (fun x3 => (x0, x1, x2, x3)))))

def result_rule20DepositoryAndSettlementInstitutionDispatchSatisfied : Comparison :=
  runComparison "rule20DepositoryAndSettlementInstitutionDispatchSatisfied" inputs_rule20DepositoryAndSettlementInstitutionDispatchSatisfied
    (fun (x0, x1, x2, x3) => KR.Act_010513.Art_190.rule20DepositoryAndSettlementInstitutionDispatchSatisfied x0 x1 x2 x3)
    (fun (x0, x1, x2, x3) => KR.Act_010513.Art_190.Alt.rule20DepositoryAndSettlementInstitutionDispatchSatisfied x0 x1 x2 x3)
    (fun (x0, x1, x2, x3) => String.intercalate ", " ["depositorySendsVotingFormsUnderDecree220Para3=" ++ toString x0, showRule20ReferenceMaterialsFacts "f" x1, showRule20PublishedContentFacts "changePublication" x2, showRule20PublishedContentFacts "mergerPublication" x3]) true

#eval printComparison result_rule20DepositoryAndSettlementInstitutionDispatchSatisfied

def inputs_decree220MeetingNoticeEntrustmentSatisfied : List (Bool × Bool) :=
  bools.flatMap (fun x0 =>
    bools.map (fun x1 => (x0, x1)))

def result_decree220MeetingNoticeEntrustmentSatisfied : Comparison :=
  runComparison "decree220MeetingNoticeEntrustmentSatisfied" inputs_decree220MeetingNoticeEntrustmentSatisfied
    (fun (x0, x1) => KR.Act_010513.Art_190.decree220MeetingNoticeEntrustmentSatisfied x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.decree220MeetingNoticeEntrustmentSatisfied x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter=" ++ toString x0, "beneficiaryMeetingConveningNoticeEntrustedToElectronicRegistrationInstitution=" ++ toString x1]) true

#eval printComparison result_decree220MeetingNoticeEntrustmentSatisfied

def inputs_meetingNoticeEntrustmentUnderPara9Satisfied : List (Bool × Bool) :=
  bools.flatMap (fun x0 =>
    bools.map (fun x1 => (x0, x1)))

def result_meetingNoticeEntrustmentUnderPara9Satisfied : Comparison :=
  runComparison "meetingNoticeEntrustmentUnderPara9Satisfied" inputs_meetingNoticeEntrustmentUnderPara9Satisfied
    (fun (x0, x1) => KR.Act_010513.Art_190.meetingNoticeEntrustmentUnderPara9Satisfied x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.meetingNoticeEntrustmentUnderPara9Satisfied x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["managerOrTrusteeOrFivePercentBeneficiaryConveningUnderAct190Para3Latter=" ++ toString x0, "beneficiaryMeetingConveningNoticeEntrustedToElectronicRegistrationInstitution=" ++ toString x1]) true

#eval printComparison result_meetingNoticeEntrustmentUnderPara9Satisfied

def inputs_decree220WrittenFormDispatchSatisfied : List (Decree220WrittenFormDispatchFacts) :=
  allDecree220WrittenFormDispatchFacts.map (fun x0 => x0)

def result_decree220WrittenFormDispatchSatisfied : Comparison :=
  runComparison "decree220WrittenFormDispatchSatisfied" inputs_decree220WrittenFormDispatchSatisfied
    (fun x0 => KR.Act_010513.Art_190.decree220WrittenFormDispatchSatisfied x0)
    (fun x0 => KR.Act_010513.Art_190.Alt.decree220WrittenFormDispatchSatisfied x0)
    (fun x0 => String.intercalate ", " [showDecree220WrittenFormDispatchFacts "f" x0]) true

#eval printComparison result_decree220WrittenFormDispatchSatisfied

def inputs_decree220WrittenFormContentsAndMaterialsSatisfied : List (Decree220WrittenFormContentsFacts × Rule20ReferenceMaterialsFacts × Rule20PublishedContentFacts × Rule20PublishedContentFacts) :=
  allDecree220WrittenFormContentsFacts.flatMap (fun x0 =>
    allRule20ReferenceMaterialsFacts.flatMap (fun x1 =>
      allRule20PublishedContentFacts.flatMap (fun x2 =>
        allRule20PublishedContentFacts.map (fun x3 => (x0, x1, x2, x3)))))

def result_decree220WrittenFormContentsAndMaterialsSatisfied : Comparison :=
  runComparison "decree220WrittenFormContentsAndMaterialsSatisfied" inputs_decree220WrittenFormContentsAndMaterialsSatisfied
    (fun (x0, x1, x2, x3) => KR.Act_010513.Art_190.decree220WrittenFormContentsAndMaterialsSatisfied x0 x1 x2 x3)
    (fun (x0, x1, x2, x3) => KR.Act_010513.Art_190.Alt.decree220WrittenFormContentsAndMaterialsSatisfied x0 x1 x2 x3)
    (fun (x0, x1, x2, x3) => String.intercalate ", " [showDecree220WrittenFormContentsFacts "f" x0, showRule20ReferenceMaterialsFacts "m" x1, showRule20PublishedContentFacts "changePublication" x2, showRule20PublishedContentFacts "mergerPublication" x3]) true

#eval printComparison result_decree220WrittenFormContentsAndMaterialsSatisfied

def inputs_writtenFormDispatchAndMaterialsUnderPara9Satisfied : List (Decree220WrittenFormDispatchFacts × Decree220WrittenFormContentsFacts × Rule20ReferenceMaterialsFacts × Rule20PublishedContentFacts × Rule20PublishedContentFacts) :=
  (flipMasks 18).map (fun bits => (bitsDecree220WrittenFormDispatchFacts bits 0, bitsDecree220WrittenFormContentsFacts bits 4, bitsRule20ReferenceMaterialsFacts bits 7, bitsRule20PublishedContentFacts bits 14, bitsRule20PublishedContentFacts bits 16))

def result_writtenFormDispatchAndMaterialsUnderPara9Satisfied : Comparison :=
  runComparison "writtenFormDispatchAndMaterialsUnderPara9Satisfied" inputs_writtenFormDispatchAndMaterialsUnderPara9Satisfied
    (fun (x0, x1, x2, x3, x4) => KR.Act_010513.Art_190.writtenFormDispatchAndMaterialsUnderPara9Satisfied x0 x1 x2 x3 x4)
    (fun (x0, x1, x2, x3, x4) => KR.Act_010513.Art_190.Alt.writtenFormDispatchAndMaterialsUnderPara9Satisfied x0 x1 x2 x3 x4)
    (fun (x0, x1, x2, x3, x4) => String.intercalate ", " [showDecree220WrittenFormDispatchFacts "d" x0, showDecree220WrittenFormContentsFacts "f" x1, showRule20ReferenceMaterialsFacts "m" x2, showRule20PublishedContentFacts "changePublication" x3, showRule20PublishedContentFacts "mergerPublication" x4]) false

#eval printComparison result_writtenFormDispatchAndMaterialsUnderPara9Satisfied

def inputs_decree220AdjournedMeetingNoticeSatisfied : List (Decree220AdjournedMeetingNoticeFacts) :=
  allDecree220AdjournedMeetingNoticeFacts.map (fun x0 => x0)

def result_decree220AdjournedMeetingNoticeSatisfied : Comparison :=
  runComparison "decree220AdjournedMeetingNoticeSatisfied" inputs_decree220AdjournedMeetingNoticeSatisfied
    (fun x0 => KR.Act_010513.Art_190.decree220AdjournedMeetingNoticeSatisfied x0)
    (fun x0 => KR.Act_010513.Art_190.Alt.decree220AdjournedMeetingNoticeSatisfied x0)
    (fun x0 => String.intercalate ", " [showDecree220AdjournedMeetingNoticeFacts "f" x0]) true

#eval printComparison result_decree220AdjournedMeetingNoticeSatisfied

def inputs_adjournedMeetingConveningSatisfied : List (Bool × Bool × Bool × Bool) :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.flatMap (fun x2 =>
        bools.map (fun x3 => (x0, x1, x2, x3)))))

def result_adjournedMeetingConveningSatisfied : Comparison :=
  runComparison "adjournedMeetingConveningSatisfied" inputs_adjournedMeetingConveningSatisfied
    (fun (x0, x1, x2, x3) => KR.Act_010513.Art_190.adjournedMeetingConveningSatisfied x0 x1 x2 x3)
    (fun (x0, x1, x2, x3) => KR.Act_010513.Art_190.Alt.adjournedMeetingConveningSatisfied x0 x1 x2 x3)
    (fun (x0, x1, x2, x3) => String.intercalate ", " ["managerThatEstablishedInvestmentTrust=" ++ toString x0, "trusteeOrFivePercentBeneficiaryConveningUnderArt190Para3Latter=" ++ toString x1, "resolutionUnderPara5NotReached=" ++ toString x2, "adjournedMeetingConvenedWithinTwoWeeksFromDateResolutionNotReached=" ++ toString x3]) true

#eval printComparison result_adjournedMeetingConveningSatisfied

def inputs_adjournedMeetingNoticeUnderPara9Satisfied : List (Decree220AdjournedMeetingNoticeFacts) :=
  allDecree220AdjournedMeetingNoticeFacts.map (fun x0 => x0)

def result_adjournedMeetingNoticeUnderPara9Satisfied : Comparison :=
  runComparison "adjournedMeetingNoticeUnderPara9Satisfied" inputs_adjournedMeetingNoticeUnderPara9Satisfied
    (fun x0 => KR.Act_010513.Art_190.adjournedMeetingNoticeUnderPara9Satisfied x0)
    (fun x0 => KR.Act_010513.Art_190.Alt.adjournedMeetingNoticeUnderPara9Satisfied x0)
    (fun x0 => String.intercalate ", " [showDecree220AdjournedMeetingNoticeFacts "f" x0]) true

#eval printComparison result_adjournedMeetingNoticeUnderPara9Satisfied

def inputs_decree221WrittenVoteSubmissionSatisfied : List (Decree221WrittenVoteSubmissionFacts) :=
  allDecree221WrittenVoteSubmissionFacts.map (fun x0 => x0)

def result_decree221WrittenVoteSubmissionSatisfied : Comparison :=
  runComparison "decree221WrittenVoteSubmissionSatisfied" inputs_decree221WrittenVoteSubmissionSatisfied
    (fun x0 => KR.Act_010513.Art_190.decree221WrittenVoteSubmissionSatisfied x0)
    (fun x0 => KR.Act_010513.Art_190.Alt.decree221WrittenVoteSubmissionSatisfied x0)
    (fun x0 => String.intercalate ", " [showDecree221WrittenVoteSubmissionFacts "f" x0]) true

#eval printComparison result_decree221WrittenVoteSubmissionSatisfied

def inputs_writtenVotingByAbsentBeneficiarySatisfied : List (Bool × Decree221WrittenVoteSubmissionFacts) :=
  bools.flatMap (fun x0 =>
    allDecree221WrittenVoteSubmissionFacts.map (fun x1 => (x0, x1)))

def result_writtenVotingByAbsentBeneficiarySatisfied : Comparison :=
  runComparison "writtenVotingByAbsentBeneficiarySatisfied" inputs_writtenVotingByAbsentBeneficiarySatisfied
    (fun (x0, x1) => KR.Act_010513.Art_190.writtenVotingByAbsentBeneficiarySatisfied x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.writtenVotingByAbsentBeneficiarySatisfied x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["beneficiaryDoesNotAttendMeeting=" ++ toString x0, showDecree221WrittenVoteSubmissionFacts "f" x1]) true

#eval printComparison result_writtenVotingByAbsentBeneficiarySatisfied

-- Numeric samples from the linked scope nodes: KR:decree:010817:20261209#221-2
def nums_decree221WrittenVoteCountAggregationSatisfied : List Nat := [0, 1, 2, 3, 5, 6, 7, 8, 9, 26, 27, 28, 189, 190, 191, 2012, 2013, 2014]

def inputs_decree221WrittenVoteCountAggregationSatisfied : List (Nat × Nat × Nat) :=
  nums_decree221WrittenVoteCountAggregationSatisfied.flatMap (fun x0 =>
    nums_decree221WrittenVoteCountAggregationSatisfied.flatMap (fun x1 =>
      nums_decree221WrittenVoteCountAggregationSatisfied.map (fun x2 => (x0, x1, x2))))

def result_decree221WrittenVoteCountAggregationSatisfied : Comparison :=
  runComparison "decree221WrittenVoteCountAggregationSatisfied" inputs_decree221WrittenVoteCountAggregationSatisfied
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.decree221WrittenVoteCountAggregationSatisfied x0 x1 x2)
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.Alt.decree221WrittenVoteCountAggregationSatisfied x0 x1 x2)
    (fun (x0, x1, x2) => String.intercalate ", " ["votingRightsExercisedInWritingUnderAct190Para6MainCount=" ++ toString x0, "votingRightsExercisedAttendingBeneficiaryMeetingCount=" ++ toString x1, "combinedBeneficiaryMeetingVotingRightsCount=" ++ toString x2]) false

#eval printComparison result_decree221WrittenVoteCountAggregationSatisfied

-- Numeric samples from the linked scope nodes: KR:act:010513:20261209#190-9 KR:decree:010817:20261209#221-2
def nums_writtenVoteCountAggregationUnderPara9Satisfied : List Nat := [0, 1, 2, 3, 5, 6, 7, 8, 9, 10, 26, 27, 28, 189, 190, 191, 2012, 2013, 2014]

def inputs_writtenVoteCountAggregationUnderPara9Satisfied : List (Nat × Nat × Nat) :=
  nums_writtenVoteCountAggregationUnderPara9Satisfied.flatMap (fun x0 =>
    nums_writtenVoteCountAggregationUnderPara9Satisfied.flatMap (fun x1 =>
      nums_writtenVoteCountAggregationUnderPara9Satisfied.map (fun x2 => (x0, x1, x2))))

def result_writtenVoteCountAggregationUnderPara9Satisfied : Comparison :=
  runComparison "writtenVoteCountAggregationUnderPara9Satisfied" inputs_writtenVoteCountAggregationUnderPara9Satisfied
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.writtenVoteCountAggregationUnderPara9Satisfied x0 x1 x2)
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.Alt.writtenVoteCountAggregationUnderPara9Satisfied x0 x1 x2)
    (fun (x0, x1, x2) => String.intercalate ", " ["votingRightsExercisedInWritingUnderAct190Para6MainCount=" ++ toString x0, "votingRightsExercisedAttendingBeneficiaryMeetingCount=" ++ toString x1, "combinedBeneficiaryMeetingVotingRightsCount=" ++ toString x2]) false

#eval printComparison result_writtenVoteCountAggregationUnderPara9Satisfied

def inputs_decree221WrittenMaterialsRetentionSatisfied : List (Bool × Bool) :=
  bools.flatMap (fun x0 =>
    bools.map (fun x1 => (x0, x1)))

def result_decree221WrittenMaterialsRetentionSatisfied : Comparison :=
  runComparison "decree221WrittenMaterialsRetentionSatisfied" inputs_decree221WrittenMaterialsRetentionSatisfied
    (fun (x0, x1) => KR.Act_010513.Art_190.decree221WrittenMaterialsRetentionSatisfied x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.decree221WrittenMaterialsRetentionSatisfied x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["collectiveInvestmentManager=" ++ toString x0, "writtenVotingFormsSubmittedByBeneficiariesUnderPara1AndVotingReferenceMaterialsKeptAtHeadOfficeForSixMonthsFromMeetingDate=" ++ toString x1]) true

#eval printComparison result_decree221WrittenMaterialsRetentionSatisfied

def inputs_writtenMaterialsRetentionUnderPara9Satisfied : List (Bool × Bool) :=
  bools.flatMap (fun x0 =>
    bools.map (fun x1 => (x0, x1)))

def result_writtenMaterialsRetentionUnderPara9Satisfied : Comparison :=
  runComparison "writtenMaterialsRetentionUnderPara9Satisfied" inputs_writtenMaterialsRetentionUnderPara9Satisfied
    (fun (x0, x1) => KR.Act_010513.Art_190.writtenMaterialsRetentionUnderPara9Satisfied x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.writtenMaterialsRetentionUnderPara9Satisfied x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["collectiveInvestmentManager=" ++ toString x0, "writtenVotingFormsSubmittedByBeneficiariesUnderPara1AndVotingReferenceMaterialsKeptAtHeadOfficeForSixMonthsFromMeetingDate=" ++ toString x1]) true

#eval printComparison result_writtenMaterialsRetentionUnderPara9Satisfied

def inputs_decree221InspectionAndCopyingRequestPermitted : List (Bool × Bool × Bool) :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.map (fun x2 => (x0, x1, x2))))

def result_decree221InspectionAndCopyingRequestPermitted : Comparison :=
  runComparison "decree221InspectionAndCopyingRequestPermitted" inputs_decree221InspectionAndCopyingRequestPermitted
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.decree221InspectionAndCopyingRequestPermitted x0 x1 x2)
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.Alt.decree221InspectionAndCopyingRequestPermitted x0 x1 x2)
    (fun (x0, x1, x2) => String.intercalate ", " ["beneficiary=" ++ toString x0, "duringCollectiveInvestmentManagerBusinessHours=" ++ toString x1, "requestsInspectionAndCopyingOfPara3FormsAndMaterials=" ++ toString x2]) true

#eval printComparison result_decree221InspectionAndCopyingRequestPermitted

def inputs_inspectionAndCopyingRequestUnderPara9Permitted : List (Bool × Bool × Bool) :=
  bools.flatMap (fun x0 =>
    bools.flatMap (fun x1 =>
      bools.map (fun x2 => (x0, x1, x2))))

def result_inspectionAndCopyingRequestUnderPara9Permitted : Comparison :=
  runComparison "inspectionAndCopyingRequestUnderPara9Permitted" inputs_inspectionAndCopyingRequestUnderPara9Permitted
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.inspectionAndCopyingRequestUnderPara9Permitted x0 x1 x2)
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.Alt.inspectionAndCopyingRequestUnderPara9Permitted x0 x1 x2)
    (fun (x0, x1, x2) => String.intercalate ", " ["beneficiary=" ++ toString x0, "duringCollectiveInvestmentManagerBusinessHours=" ++ toString x1, "requestsInspectionAndCopyingOfPara3FormsAndMaterials=" ++ toString x2]) true

#eval printComparison result_inspectionAndCopyingRequestUnderPara9Permitted

def inputs_decree221MeetingChairSelectionSatisfied : List (Bool × Bool) :=
  bools.flatMap (fun x0 =>
    bools.map (fun x1 => (x0, x1)))

def result_decree221MeetingChairSelectionSatisfied : Comparison :=
  runComparison "decree221MeetingChairSelectionSatisfied" inputs_decree221MeetingChairSelectionSatisfied
    (fun (x0, x1) => KR.Act_010513.Art_190.decree221MeetingChairSelectionSatisfied x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.decree221MeetingChairSelectionSatisfied x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["chairChosenFromAmongBeneficiaries=" ++ toString x0, "electedAtBeneficiaryMeeting=" ++ toString x1]) true

#eval printComparison result_decree221MeetingChairSelectionSatisfied

def inputs_meetingChairSelectionUnderPara9Satisfied : List (Bool × Bool) :=
  bools.flatMap (fun x0 =>
    bools.map (fun x1 => (x0, x1)))

def result_meetingChairSelectionUnderPara9Satisfied : Comparison :=
  runComparison "meetingChairSelectionUnderPara9Satisfied" inputs_meetingChairSelectionUnderPara9Satisfied
    (fun (x0, x1) => KR.Act_010513.Art_190.meetingChairSelectionUnderPara9Satisfied x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.meetingChairSelectionUnderPara9Satisfied x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["chairChosenFromAmongBeneficiaries=" ++ toString x0, "electedAtBeneficiaryMeeting=" ++ toString x1]) true

#eval printComparison result_meetingChairSelectionUnderPara9Satisfied

def inputs_decree221VotingNoticeMethodSatisfied : List (Decree221VotingNoticeMethodFacts) :=
  allDecree221VotingNoticeMethodFacts.map (fun x0 => x0)

def result_decree221VotingNoticeMethodSatisfied : Comparison :=
  runComparison "decree221VotingNoticeMethodSatisfied" inputs_decree221VotingNoticeMethodSatisfied
    (fun x0 => KR.Act_010513.Art_190.decree221VotingNoticeMethodSatisfied x0)
    (fun x0 => KR.Act_010513.Art_190.Alt.decree221VotingNoticeMethodSatisfied x0)
    (fun x0 => String.intercalate ", " [showDecree221VotingNoticeMethodFacts "f" x0]) true

#eval printComparison result_decree221VotingNoticeMethodSatisfied

def inputs_decree221DeemedVotingResultProvisionSatisfied : List (Bool) :=
  bools.map (fun x0 => x0)

def result_decree221DeemedVotingResultProvisionSatisfied : Comparison :=
  runComparison "decree221DeemedVotingResultProvisionSatisfied" inputs_decree221DeemedVotingResultProvisionSatisfied
    (fun x0 => KR.Act_010513.Art_190.decree221DeemedVotingResultProvisionSatisfied x0)
    (fun x0 => KR.Act_010513.Art_190.Alt.decree221DeemedVotingResultProvisionSatisfied x0)
    (fun x0 => String.intercalate ", " ["deemedVotingResultsUnderAct190Para6ProvisoProvidedToBeneficiariesAsNotifiedByFsc=" ++ toString x0]) true

#eval printComparison result_decree221DeemedVotingResultProvisionSatisfied

-- Numeric samples from the linked scope nodes: KR:act:010513:20261209#190-6-3
def nums_deemedVotingParticipationThreshold : List Nat := [0, 1, 2, 3, 4, 9, 10, 11]

def inputs_deemedVotingParticipationThreshold : List (Nat × Nat) :=
  nums_deemedVotingParticipationThreshold.flatMap (fun x0 =>
    nums_deemedVotingParticipationThreshold.map (fun x1 => (x0, x1)))

def result_deemedVotingParticipationThreshold : Comparison :=
  runComparison "deemedVotingParticipationThreshold" inputs_deemedVotingParticipationThreshold
    (fun (x0, x1) => KR.Act_010513.Art_190.deemedVotingParticipationThreshold x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.deemedVotingParticipationThreshold x0 x1)
    (fun (x0, x1) => String.intercalate ", " ["beneficiaryCertificateUnitsForWhichVotingRightsExercisedAtBeneficiaryMeeting=" ++ toString x0, "totalIssuedBeneficiaryCertificateUnits=" ++ toString x1]) false

#eval printComparison result_deemedVotingParticipationThreshold

def inputs_deemedVotingRequirementsSatisfied : List (DeemedVotingFacts × Decree221VotingNoticeMethodFacts) :=
  allDeemedVotingFacts.flatMap (fun x0 =>
    allDecree221VotingNoticeMethodFacts.map (fun x1 => (x0, x1)))

def result_deemedVotingRequirementsSatisfied : Comparison :=
  runComparison "deemedVotingRequirementsSatisfied" inputs_deemedVotingRequirementsSatisfied
    (fun (x0, x1) => KR.Act_010513.Art_190.deemedVotingRequirementsSatisfied x0 x1)
    (fun (x0, x1) => KR.Act_010513.Art_190.Alt.deemedVotingRequirementsSatisfied x0 x1)
    (fun (x0, x1) => String.intercalate ", " [showDeemedVotingFacts "f" x0, showDecree221VotingNoticeMethodFacts "n" x1]) true

#eval printComparison result_deemedVotingRequirementsSatisfied

def inputs_deemedVotingTreatmentSatisfied : List (DeemedVotingFacts × Decree221VotingNoticeMethodFacts × Bool) :=
  allDeemedVotingFacts.flatMap (fun x0 =>
    allDecree221VotingNoticeMethodFacts.flatMap (fun x1 =>
      bools.map (fun x2 => (x0, x1, x2))))

def result_deemedVotingTreatmentSatisfied : Comparison :=
  runComparison "deemedVotingTreatmentSatisfied" inputs_deemedVotingTreatmentSatisfied
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.deemedVotingTreatmentSatisfied x0 x1 x2)
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.Alt.deemedVotingTreatmentSatisfied x0 x1 x2)
    (fun (x0, x1, x2) => String.intercalate ", " [showDeemedVotingFacts "f" x0, showDecree221VotingNoticeMethodFacts "n" x1, "treatedAsVotingWithoutAffectingResolutionContentOfTotalUnitsOwnedByAttendingBeneficiaries=" ++ toString x2]) true

#eval printComparison result_deemedVotingTreatmentSatisfied

def inputs_adjournedMeetingDeemedVotingTreatmentSatisfied : List (DeemedVotingFacts × Decree221VotingNoticeMethodFacts × Bool) :=
  allDeemedVotingFacts.flatMap (fun x0 =>
    allDecree221VotingNoticeMethodFacts.flatMap (fun x1 =>
      bools.map (fun x2 => (x0, x1, x2))))

def result_adjournedMeetingDeemedVotingTreatmentSatisfied : Comparison :=
  runComparison "adjournedMeetingDeemedVotingTreatmentSatisfied" inputs_adjournedMeetingDeemedVotingTreatmentSatisfied
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.adjournedMeetingDeemedVotingTreatmentSatisfied x0 x1 x2)
    (fun (x0, x1, x2) => KR.Act_010513.Art_190.Alt.adjournedMeetingDeemedVotingTreatmentSatisfied x0 x1 x2)
    (fun (x0, x1, x2) => String.intercalate ", " [showDeemedVotingFacts "f" x0, showDecree221VotingNoticeMethodFacts "n" x1, "treatedAsVotingWithoutAffectingResolutionContentOfTotalUnitsOwnedByAttendingBeneficiaries=" ++ toString x2]) true

#eval printComparison result_adjournedMeetingDeemedVotingTreatmentSatisfied

def results : List Comparison :=
  [result_beneficiaryMeetingCompositionSatisfied,
    result_meetingResolutionMatterPermitted,
    result_ordinaryMeetingConvenerSatisfied,
    result_fivePercentOwnershipThreshold,
    result_meetingConveningRequestEligible,
    result_requestedMeetingConveningSatisfied,
    result_fallbackMeetingMayBeHeld,
    result_meetingConvenerEligible,
    result_majorityOfAttendingBeneficiariesVotingRightsThreshold,
    result_ordinaryStatutoryResolutionIssuedUnitsThreshold,
    result_ordinaryContractOnlyResolutionIssuedUnitsThreshold,
    result_adjournedStatutoryResolutionIssuedUnitsThreshold,
    result_adjournedContractOnlyResolutionIssuedUnitsThreshold,
    result_resolutionUnderScopeAndThresholdsSatisfied,
    result_ordinaryMeetingResolutionSatisfied,
    result_adjournedMeetingResolutionSatisfied,
    result_rule20PublishedContentSubstitutionSatisfied,
    result_rule20ReferenceMaterialsSatisfied,
    result_rule20DepositoryAndSettlementInstitutionDispatchSatisfied,
    result_decree220MeetingNoticeEntrustmentSatisfied,
    result_meetingNoticeEntrustmentUnderPara9Satisfied,
    result_decree220WrittenFormDispatchSatisfied,
    result_decree220WrittenFormContentsAndMaterialsSatisfied,
    result_writtenFormDispatchAndMaterialsUnderPara9Satisfied,
    result_decree220AdjournedMeetingNoticeSatisfied,
    result_adjournedMeetingConveningSatisfied,
    result_adjournedMeetingNoticeUnderPara9Satisfied,
    result_decree221WrittenVoteSubmissionSatisfied,
    result_writtenVotingByAbsentBeneficiarySatisfied,
    result_decree221WrittenVoteCountAggregationSatisfied,
    result_writtenVoteCountAggregationUnderPara9Satisfied,
    result_decree221WrittenMaterialsRetentionSatisfied,
    result_writtenMaterialsRetentionUnderPara9Satisfied,
    result_decree221InspectionAndCopyingRequestPermitted,
    result_inspectionAndCopyingRequestUnderPara9Permitted,
    result_decree221MeetingChairSelectionSatisfied,
    result_meetingChairSelectionUnderPara9Satisfied,
    result_decree221VotingNoticeMethodSatisfied,
    result_decree221DeemedVotingResultProvisionSatisfied,
    result_deemedVotingParticipationThreshold,
    result_deemedVotingRequirementsSatisfied,
    result_deemedVotingTreatmentSatisfied,
    result_adjournedMeetingDeemedVotingTreatmentSatisfied]

#eval IO.println s!"CMP_TOTAL functions=43 compared={results.length} skipped=0 with_diff={(results.filter (fun r => r.diff > 0)).length}"

end KR.Act_010513.Art_190.Cmp
