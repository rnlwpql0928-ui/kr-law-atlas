-- 나 쪽(DeepSeek V4.1 Flash 1017 xhigh)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_200

namespace KR.Act_010513.Art_200.Alt

open LawSlice
open KR.Act_010513.Art_200

def boardConvenerEligible (f : BoardConvenerFacts) : Bool :=
  f.convenerIsDirector

def noticeByThreeDaysBeforeMeetingDate (daysFromBoardConveningNoticeByDirectorToEachDirectorUntilMeetingDate : Nat) : Bool :=
  decide (3 ≤ daysFromBoardConveningNoticeByDirectorToEachDirectorUntilMeetingDate)

def conveningNoticeDutySatisfied (f : ConveningNoticeFacts) : Bool :=
  !(f.isDirector && f.intendsToConveneBoard) ||
    (f.notifiedEachDirectorOfConvening &&
      (f.noticeGivenByThreeDaysBeforeMeetingDate ||
        (f.articlesOfIncorporationProvideShortenedNoticePeriod &&
          f.noticeGivenWithinPeriodShortenedAsArticlesProvide)))

def boardResolutionScopeSatisfied (f : BoardResolutionScopeFacts) : Bool :=
  f.boardResolvesOnThatMatter && f.matterPrescribedByThisActAndArticlesOfIncorporation

def vacancyMeetingDutySatisfied (f : VacancyMeetingFacts) : Bool :=
  !(f.directorVacancyOccurred) ||
    (f.boardConvenedShareholdersMeetingToElectDirector && f.conveningOfThatMeetingWasImmediate)

def directorMajorityAttendanceThreshold (attendingDirectors totalDirectors : Nat) : Bool :=
  decide (totalDirectors < 2 * attendingDirectors)

def attendingDirectorMajorityApprovalThreshold (approvingDirectors attendingDirectors : Nat) : Bool :=
  decide (attendingDirectors < 2 * approvingDirectors)

def boardResolutionAdopted (f : BoardResolutionFacts) : Bool :=
  f.majorityOfDirectorsAttended && f.majorityOfAttendingDirectorsApproved

end KR.Act_010513.Art_200.Alt
