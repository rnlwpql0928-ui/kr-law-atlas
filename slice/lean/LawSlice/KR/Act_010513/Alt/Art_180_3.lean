-- 나 쪽(Gemini 4 Neon. AIS 요청 한도로 1묶음은 웹 제미나이로 받음)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_180_3

namespace KR.Act_010513.Art_180_3.Alt

open LawSlice
open KR.Act_010513.Art_180_3

def prescribedListedSecurity (f : DisclosureFacts) : Bool :=
  f.listedShare

def prescribedDisclosureCriterion (f : DisclosureFacts) : Bool :=
  f.meets208_2Paragraph4Item1 || f.meets208_2Paragraph4Item2

def disclosureRequired (f : DisclosureFacts) : Bool :=
  f.sellerUnderArticle180_2 &&
  prescribedListedSecurity f &&
  prescribedDisclosureCriterion f

def disclosureContentComplete (f : DisclosureContentFacts) : Bool :=
  f.sellerMattersDisclosed &&
  f.netBalanceMattersDisclosed &&
  f.otherPrescribedMattersIfAnyDisclosed

end KR.Act_010513.Art_180_3.Alt
