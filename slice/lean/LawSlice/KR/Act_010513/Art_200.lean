/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=200 block_sha256=c351a509d6c9cf3782ac4c33deb4c0f867b94e81c7488780e038c7fd09b10ff3
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_200

structure BoardConvenerFacts where
  convenerIsDirector : Bool

def boardConvenerEligible (f : BoardConvenerFacts) : Bool :=
  f.convenerIsDirector

example : boardConvenerEligible ⟨true⟩ = true := by decide
example : boardConvenerEligible ⟨false⟩ = false := by decide

def noticeByThreeDaysBeforeMeetingDate (daysFromBoardConveningNoticeByDirectorToEachDirectorUntilMeetingDate : Nat) : Bool :=
  daysFromBoardConveningNoticeByDirectorToEachDirectorUntilMeetingDate >= 3

example : noticeByThreeDaysBeforeMeetingDate 3 = true := by decide
example : noticeByThreeDaysBeforeMeetingDate 2 = false := by decide

structure ConveningNoticeFacts where
  isDirector : Bool
  intendsToConveneBoard : Bool
  notifiedEachDirectorOfConvening : Bool
  noticeGivenByThreeDaysBeforeMeetingDate : Bool
  articlesOfIncorporationProvideShortenedNoticePeriod : Bool
  noticeGivenWithinPeriodShortenedAsArticlesProvide : Bool

def conveningNoticeDutySatisfied (f : ConveningNoticeFacts) : Bool :=
  !(f.isDirector && f.intendsToConveneBoard) || (f.notifiedEachDirectorOfConvening && (f.noticeGivenByThreeDaysBeforeMeetingDate || (f.articlesOfIncorporationProvideShortenedNoticePeriod && f.noticeGivenWithinPeriodShortenedAsArticlesProvide)))

example : conveningNoticeDutySatisfied ⟨true, true, true, true, false, false⟩ = true := by decide
example : conveningNoticeDutySatisfied ⟨true, true, true, false, false, false⟩ = false := by decide

structure BoardResolutionScopeFacts where
  boardResolvesOnThatMatter : Bool
  matterPrescribedByThisActAndArticlesOfIncorporation : Bool

def boardResolutionScopeSatisfied (f : BoardResolutionScopeFacts) : Bool :=
  !f.boardResolvesOnThatMatter || f.matterPrescribedByThisActAndArticlesOfIncorporation

example : boardResolutionScopeSatisfied ⟨true, true⟩ = true := by decide
example : boardResolutionScopeSatisfied ⟨true, false⟩ = false := by decide

structure VacancyMeetingFacts where
  directorVacancyOccurred : Bool
  boardConvenedShareholdersMeetingToElectDirector : Bool
  conveningOfThatMeetingWasImmediate : Bool

def vacancyMeetingDutySatisfied (f : VacancyMeetingFacts) : Bool :=
  !f.directorVacancyOccurred || (f.boardConvenedShareholdersMeetingToElectDirector && f.conveningOfThatMeetingWasImmediate)

example : vacancyMeetingDutySatisfied ⟨true, true, true⟩ = true := by decide
example : vacancyMeetingDutySatisfied ⟨true, true, false⟩ = false := by decide

def directorMajorityAttendanceThreshold (attendingDirectors totalDirectors : Nat) : Bool :=
  decide (attendingDirectors * 2 > totalDirectors)

example : directorMajorityAttendanceThreshold 2 3 = true := by decide
example : directorMajorityAttendanceThreshold 1 3 = false := by decide

def attendingDirectorMajorityApprovalThreshold (approvingDirectors attendingDirectors : Nat) : Bool :=
  decide (approvingDirectors * 2 > attendingDirectors)

example : attendingDirectorMajorityApprovalThreshold 2 3 = true := by decide
example : attendingDirectorMajorityApprovalThreshold 1 2 = false := by decide

structure BoardResolutionFacts where
  majorityOfDirectorsAttended : Bool
  majorityOfAttendingDirectorsApproved : Bool

def boardResolutionAdopted (f : BoardResolutionFacts) : Bool :=
  f.majorityOfDirectorsAttended && f.majorityOfAttendingDirectorsApproved

example : boardResolutionAdopted ⟨true, true⟩ = true := by decide
example : boardResolutionAdopted ⟨true, false⟩ = false := by decide

end KR.Act_010513.Art_200
