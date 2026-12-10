import LawSlice.Basic

namespace KR.Act_010513.Art_178_3

structure NotificationFacts where
  isSecuritiesFuturesCommission : Bool
  penaltyCaseUnderArticle429And429_2 : Bool
  recognizedSuspicionOfArticle173_2Para2 : Bool
  recognizedSuspicionOfArticle174 : Bool
  recognizedSuspicionOfArticle176 : Bool
  recognizedSuspicionOfArticle178 : Bool
  notifiedChiefOfSeriousCrimesInvestigationAgency : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#178_3-1
def notificationRequired (f : NotificationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#178_3-1
def notificationCompliance (f : NotificationFacts) : Bool :=
  BODY

structure InformationRequestFacts where
  isSecuritiesFuturesCommission : Bool
  personViolatedArticle173_2Para2 : Bool
  personViolatedArticle174 : Bool
  personViolatedArticle176 : Bool
  personViolatedArticle178 : Bool
  prosecutorGeneralRequestsRelevantInformationForProsecution : Bool
  chiefOfSeriousCrimesInvestigationAgencyRequestsRelevantInformationForInvestigation : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#178_3-2
def informationProvisionPermitted (f : InformationRequestFacts) : Bool :=
  BODY

end KR.Act_010513.Art_178_3
