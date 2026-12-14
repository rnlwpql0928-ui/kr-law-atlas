-- 나 쪽(DeepSeek V4.1 Flash 1017 xhigh)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_197

namespace KR.Act_010513.Art_197.Alt

open LawSlice
open KR.Act_010513.Art_197

def isCorporateDirector (f : DirectorClassificationFacts) : Bool :=
  f.isDirectorOfInvestmentCompany && f.directorIsCollectiveInvestmentBusinessEntity

def corporateDirectorCountRequirement (appointedCorporateDirectorCount : Nat) : Bool :=
  decide (appointedCorporateDirectorCount = 1)

def supervisoryDirectorCountRequirement (appointedSupervisoryDirectorCount : Nat) : Bool :=
  decide (2 ≤ appointedSupervisoryDirectorCount)

def directorAppointmentDutySatisfied (f : DirectorAppointmentFacts) : Bool :=
  !(f.isInvestmentCompany) ||
    (f.appointedOneCorporateDirector && f.appointedTwoOrMoreSupervisoryDirectors)

end KR.Act_010513.Art_197.Alt
