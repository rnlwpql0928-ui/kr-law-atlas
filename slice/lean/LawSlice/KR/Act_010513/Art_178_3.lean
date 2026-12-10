/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=178_3 block_sha256=84b96316e9e62a1ab381f16ca4fe778d3ac9fa3e9f22a183fdd4e0354686e660
-/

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

def notificationRequired (f : NotificationFacts) : Bool :=
  f.isSecuritiesFuturesCommission && f.penaltyCaseUnderArticle429And429_2 &&
    (f.recognizedSuspicionOfArticle173_2Para2 ||
     f.recognizedSuspicionOfArticle174 ||
     f.recognizedSuspicionOfArticle176 ||
     f.recognizedSuspicionOfArticle178)

example : notificationRequired { (default : NotificationFacts) with isSecuritiesFuturesCommission := true, penaltyCaseUnderArticle429And429_2 := true, recognizedSuspicionOfArticle173_2Para2 := true } = true := by decide
example : notificationRequired { (default : NotificationFacts) with isSecuritiesFuturesCommission := true, penaltyCaseUnderArticle429And429_2 := true, recognizedSuspicionOfArticle174 := true } = true := by decide
example : notificationRequired { (default : NotificationFacts) with isSecuritiesFuturesCommission := true, penaltyCaseUnderArticle429And429_2 := true, recognizedSuspicionOfArticle176 := true } = true := by decide
example : notificationRequired { (default : NotificationFacts) with isSecuritiesFuturesCommission := true, penaltyCaseUnderArticle429And429_2 := true, recognizedSuspicionOfArticle178 := true } = true := by decide
example : notificationRequired { (default : NotificationFacts) with isSecuritiesFuturesCommission := true, penaltyCaseUnderArticle429And429_2 := true } = false := by decide
example : notificationRequired { (default : NotificationFacts) with penaltyCaseUnderArticle429And429_2 := true, recognizedSuspicionOfArticle173_2Para2 := true } = false := by decide
example : notificationRequired { (default : NotificationFacts) with isSecuritiesFuturesCommission := true, recognizedSuspicionOfArticle173_2Para2 := true } = false := by decide

def notificationCompliance (f : NotificationFacts) : Bool :=
  !(notificationRequired f) || f.notifiedChiefOfSeriousCrimesInvestigationAgency

example : notificationCompliance { (default : NotificationFacts) with isSecuritiesFuturesCommission := true, penaltyCaseUnderArticle429And429_2 := true, recognizedSuspicionOfArticle173_2Para2 := true, notifiedChiefOfSeriousCrimesInvestigationAgency := true } = true := by decide
example : notificationCompliance (default : NotificationFacts) = true := by decide
example : notificationCompliance { (default : NotificationFacts) with isSecuritiesFuturesCommission := true, penaltyCaseUnderArticle429And429_2 := true, recognizedSuspicionOfArticle173_2Para2 := true } = false := by decide

structure InformationRequestFacts where
  isSecuritiesFuturesCommission : Bool
  personViolatedArticle173_2Para2 : Bool
  personViolatedArticle174 : Bool
  personViolatedArticle176 : Bool
  personViolatedArticle178 : Bool
  prosecutorGeneralRequestsRelevantInformationForProsecution : Bool
  chiefOfSeriousCrimesInvestigationAgencyRequestsRelevantInformationForInvestigation : Bool
  deriving Inhabited

def informationProvisionPermitted (f : InformationRequestFacts) : Bool :=
  f.isSecuritiesFuturesCommission &&
    (f.personViolatedArticle173_2Para2 ||
     f.personViolatedArticle174 ||
     f.personViolatedArticle176 ||
     f.personViolatedArticle178) &&
    (f.prosecutorGeneralRequestsRelevantInformationForProsecution || f.chiefOfSeriousCrimesInvestigationAgencyRequestsRelevantInformationForInvestigation)

example : informationProvisionPermitted { (default : InformationRequestFacts) with isSecuritiesFuturesCommission := true, personViolatedArticle173_2Para2 := true, prosecutorGeneralRequestsRelevantInformationForProsecution := true } = true := by decide
example : informationProvisionPermitted { (default : InformationRequestFacts) with isSecuritiesFuturesCommission := true, personViolatedArticle174 := true, prosecutorGeneralRequestsRelevantInformationForProsecution := true } = true := by decide
example : informationProvisionPermitted { (default : InformationRequestFacts) with isSecuritiesFuturesCommission := true, personViolatedArticle176 := true, prosecutorGeneralRequestsRelevantInformationForProsecution := true } = true := by decide
example : informationProvisionPermitted { (default : InformationRequestFacts) with isSecuritiesFuturesCommission := true, personViolatedArticle178 := true, prosecutorGeneralRequestsRelevantInformationForProsecution := true } = true := by decide
example : informationProvisionPermitted { (default : InformationRequestFacts) with isSecuritiesFuturesCommission := true, personViolatedArticle173_2Para2 := true, chiefOfSeriousCrimesInvestigationAgencyRequestsRelevantInformationForInvestigation := true } = true := by decide
example : informationProvisionPermitted { (default : InformationRequestFacts) with isSecuritiesFuturesCommission := true, personViolatedArticle173_2Para2 := true } = false := by decide
example : informationProvisionPermitted { (default : InformationRequestFacts) with isSecuritiesFuturesCommission := true, prosecutorGeneralRequestsRelevantInformationForProsecution := true } = false := by decide
example : informationProvisionPermitted { (default : InformationRequestFacts) with personViolatedArticle173_2Para2 := true, chiefOfSeriousCrimesInvestigationAgencyRequestsRelevantInformationForInvestigation := true } = false := by decide

end KR.Act_010513.Art_178_3
