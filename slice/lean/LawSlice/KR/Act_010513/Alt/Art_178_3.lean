-- 나 쪽(Gemini 4 Neon. AIS 요청 한도로 1묶음은 웹 제미나이로 받음)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_178_3

namespace KR.Act_010513.Art_178_3.Alt

open LawSlice
open KR.Act_010513.Art_178_3

def notificationRequired (f : NotificationFacts) : Bool :=
  f.isSecuritiesFuturesCommission &&
  f.penaltyCaseUnderArticle429And429_2 &&
  (f.recognizedSuspicionOfArticle173_2Para2 ||
   f.recognizedSuspicionOfArticle174 ||
   f.recognizedSuspicionOfArticle176 ||
   f.recognizedSuspicionOfArticle178)

def notificationCompliance (f : NotificationFacts) : Bool :=
  if (f.isSecuritiesFuturesCommission &&
      f.penaltyCaseUnderArticle429And429_2 &&
      (f.recognizedSuspicionOfArticle173_2Para2 ||
       f.recognizedSuspicionOfArticle174 ||
       f.recognizedSuspicionOfArticle176 ||
       f.recognizedSuspicionOfArticle178)) then
    f.notifiedChiefOfSeriousCrimesInvestigationAgency
  else
    true

def informationProvisionPermitted (f : InformationRequestFacts) : Bool :=
  f.isSecuritiesFuturesCommission &&
  (f.personViolatedArticle173_2Para2 ||
   f.personViolatedArticle174 ||
   f.personViolatedArticle176 ||
   f.personViolatedArticle178) &&
  (f.prosecutorGeneralRequestsRelevantInformationForProsecution ||
   f.chiefOfSeriousCrimesInvestigationAgencyRequestsRelevantInformationForInvestigation)

end KR.Act_010513.Art_178_3.Alt
