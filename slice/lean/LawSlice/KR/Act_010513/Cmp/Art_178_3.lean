import LawSlice.KR.Act_010513.Art_178_3
import LawSlice.KR.Act_010513.Alt.Art_178_3

namespace KR.Act_010513.Art_178_3.Cmp

-- All Boolean fields are independent; bit i is the i-th field in signature order.
private def bitAt (mask index : Nat) : Bool :=
  mask / (2 ^ index) % 2 == 1

private def decodeNotificationFacts (mask : Nat) : NotificationFacts :=
  { isSecuritiesFuturesCommission := bitAt mask 0
    , penaltyCaseUnderArticle429And429_2 := bitAt mask 1
    , recognizedSuspicionOfArticle173_2Para2 := bitAt mask 2
    , recognizedSuspicionOfArticle174 := bitAt mask 3
    , recognizedSuspicionOfArticle176 := bitAt mask 4
    , recognizedSuspicionOfArticle178 := bitAt mask 5
    , notifiedChiefOfSeriousCrimesInvestigationAgency := bitAt mask 6 }

private def allNotificationFacts : List NotificationFacts :=
  (List.range (2 ^ 7)).map decodeNotificationFacts

private def showNotificationFacts (x : NotificationFacts) : String :=
  String.intercalate ", " [s!"isSecuritiesFuturesCommission={x.isSecuritiesFuturesCommission}",
    s!"penaltyCaseUnderArticle429And429_2={x.penaltyCaseUnderArticle429And429_2}",
    s!"recognizedSuspicionOfArticle173_2Para2={x.recognizedSuspicionOfArticle173_2Para2}",
    s!"recognizedSuspicionOfArticle174={x.recognizedSuspicionOfArticle174}",
    s!"recognizedSuspicionOfArticle176={x.recognizedSuspicionOfArticle176}",
    s!"recognizedSuspicionOfArticle178={x.recognizedSuspicionOfArticle178}",
    s!"notifiedChiefOfSeriousCrimesInvestigationAgency={x.notifiedChiefOfSeriousCrimesInvestigationAgency}"]

private def decodeInformationRequestFacts (mask : Nat) : InformationRequestFacts :=
  { isSecuritiesFuturesCommission := bitAt mask 0
    , personViolatedArticle173_2Para2 := bitAt mask 1
    , personViolatedArticle174 := bitAt mask 2
    , personViolatedArticle176 := bitAt mask 3
    , personViolatedArticle178 := bitAt mask 4
    , prosecutorGeneralRequestsRelevantInformationForProsecution := bitAt mask 5
    , chiefOfSeriousCrimesInvestigationAgencyRequestsRelevantInformationForInvestigation := bitAt mask 6 }

private def allInformationRequestFacts : List InformationRequestFacts :=
  (List.range (2 ^ 7)).map decodeInformationRequestFacts

private def showInformationRequestFacts (x : InformationRequestFacts) : String :=
  String.intercalate ", " [s!"isSecuritiesFuturesCommission={x.isSecuritiesFuturesCommission}",
    s!"personViolatedArticle173_2Para2={x.personViolatedArticle173_2Para2}",
    s!"personViolatedArticle174={x.personViolatedArticle174}",
    s!"personViolatedArticle176={x.personViolatedArticle176}",
    s!"personViolatedArticle178={x.personViolatedArticle178}",
    s!"prosecutorGeneralRequestsRelevantInformationForProsecution={x.prosecutorGeneralRequestsRelevantInformationForProsecution}",
    s!"chiefOfSeriousCrimesInvestigationAgencyRequestsRelevantInformationForInvestigation={x.chiefOfSeriousCrimesInvestigationAgencyRequestsRelevantInformationForInvestigation}"]

private structure Result where
  inputs : Nat
  diff : Nat
  examples : List String

private def report (name : String) (exhaustive : Bool) (r : Result) : IO Unit := do
  IO.println s!"CMP {name} inputs={r.inputs} diff={r.diff} exhaustive={exhaustive}"
  for exampleLine in r.examples do
    IO.println s!"DIFF {name} {exampleLine}"

private def result_notificationRequired : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allNotificationFacts do
    let a := KR.Act_010513.Art_178_3.notificationRequired f
    let b := KR.Act_010513.Art_178_3.Alt.notificationRequired f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showNotificationFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "notificationRequired" true result_notificationRequired

private def result_notificationCompliance : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allNotificationFacts do
    let a := KR.Act_010513.Art_178_3.notificationCompliance f
    let b := KR.Act_010513.Art_178_3.Alt.notificationCompliance f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showNotificationFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "notificationCompliance" true result_notificationCompliance

private def result_informationProvisionPermitted : Result := Id.run do
  let mut inputs := 0
  let mut diff := 0
  let mut examples : List String := []
  for f in allInformationRequestFacts do
    let a := KR.Act_010513.Art_178_3.informationProvisionPermitted f
    let b := KR.Act_010513.Art_178_3.Alt.informationProvisionPermitted f
    inputs := inputs + 1
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := s!"A={a} B={b} input=f=({showInformationRequestFacts f})" :: examples
  return { inputs := inputs, diff := diff, examples := examples.reverse }

#eval report "informationProvisionPermitted" true result_informationProvisionPermitted

private def reportTotal (rs : List Result) : IO Unit :=
  IO.println s!"CMP_TOTAL functions={rs.length} compared={rs.length} skipped=0 with_diff={(rs.filter fun r => r.diff != 0).length}"

#eval reportTotal [result_notificationRequired,
  result_notificationCompliance,
  result_informationProvisionPermitted]

end KR.Act_010513.Art_178_3.Cmp

