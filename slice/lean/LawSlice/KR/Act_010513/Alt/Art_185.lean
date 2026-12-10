-- 나 쪽(Gemini 4 Neon, AIS)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_185

namespace KR.Act_010513.Art_185.Alt

open LawSlice
open KR.Act_010513.Art_185

def jointLiabilitySubject (s : Subject) : Bool :=
  match s with
  | .fundManager => true
  | .trustee => true
  | .investmentDealer => true
  | .investmentBroker => true
  | .generalAdministrationCompany => true
  | .fundEvaluationCompany underArticle258 => underArticle258
  | .bondEvaluationCompany underArticle263 => underArticle263
  | .other => false

def jointLiabilityRequired (f : LiabilityFacts) : Bool :=
  jointLiabilitySubject f.subject &&
    f.liableUnderThisActForDamagesToInvestor &&
    f.attributableFault

end KR.Act_010513.Art_185.Alt
