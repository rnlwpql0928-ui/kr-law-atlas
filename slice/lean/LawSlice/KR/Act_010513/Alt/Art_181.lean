-- 나 쪽(Gemini 4 Neon, AIS)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_181

namespace KR.Act_010513.Art_181.Alt

open LawSlice
open KR.Act_010513.Art_181

def commercialAndCivilActsApply (isCollectiveInvestmentScheme speciallyProvidedInThisAct : Bool) : Bool :=
  isCollectiveInvestmentScheme && !speciallyProvidedInThisAct

end KR.Act_010513.Art_181.Alt
