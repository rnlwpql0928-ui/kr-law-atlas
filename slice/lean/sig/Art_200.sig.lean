import LawSlice.Basic

namespace KR.Act_010513.Art_200

structure BoardConvenerFacts where
  convenerIsDirector : Bool

-- nodes: KR:act:010513:20261209#200-1
def boardConvenerEligible (f : BoardConvenerFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#200-2
def noticeByThreeDaysBeforeMeetingDate (daysFromBoardConveningNoticeByDirectorToEachDirectorUntilMeetingDate : Nat) : Bool :=
  BODY

structure ConveningNoticeFacts where
  isDirector : Bool
  intendsToConveneBoard : Bool
  notifiedEachDirectorOfConvening : Bool
  noticeGivenByThreeDaysBeforeMeetingDate : Bool
  articlesOfIncorporationProvideShortenedNoticePeriod : Bool
  noticeGivenWithinPeriodShortenedAsArticlesProvide : Bool

-- nodes: KR:act:010513:20261209#200-2
def conveningNoticeDutySatisfied (f : ConveningNoticeFacts) : Bool :=
  BODY

structure BoardResolutionScopeFacts where
  boardResolvesOnThatMatter : Bool
  matterPrescribedByThisActAndArticlesOfIncorporation : Bool

-- nodes: KR:act:010513:20261209#200-3
def boardResolutionScopeSatisfied (f : BoardResolutionScopeFacts) : Bool :=
  BODY

structure VacancyMeetingFacts where
  directorVacancyOccurred : Bool
  boardConvenedShareholdersMeetingToElectDirector : Bool
  conveningOfThatMeetingWasImmediate : Bool

-- nodes: KR:act:010513:20261209#200-4
def vacancyMeetingDutySatisfied (f : VacancyMeetingFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#200-5
def directorMajorityAttendanceThreshold (attendingDirectors totalDirectors : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#200-5
def attendingDirectorMajorityApprovalThreshold (approvingDirectors attendingDirectors : Nat) : Bool :=
  BODY

structure BoardResolutionFacts where
  majorityOfDirectorsAttended : Bool
  majorityOfAttendingDirectorsApproved : Bool

-- nodes: KR:act:010513:20261209#200-5
def boardResolutionAdopted (f : BoardResolutionFacts) : Bool :=
  BODY

end KR.Act_010513.Art_200
