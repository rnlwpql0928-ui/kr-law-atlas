/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=185 block_sha256=60082e1887945432fccba2fb902c8a7362b5a663e6cad80cded090366c9aa8ed
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_185

inductive Subject where
  | fundManager
  | trustee
  | investmentDealer
  | investmentBroker
  | generalAdministrationCompany
  | fundEvaluationCompany (underArticle258 : Bool)
  | bondEvaluationCompany (underArticle263 : Bool)
  | other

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
example : jointLiabilitySubject .fundManager = true := by decide
example : jointLiabilitySubject (.fundEvaluationCompany true) = true := by decide
example : jointLiabilitySubject (.bondEvaluationCompany false) = false := by decide
example : jointLiabilitySubject .other = false := by decide

structure LiabilityFacts where
  subject : Subject
  liableUnderThisActForDamagesToInvestor : Bool
  attributableFault : Bool

def jointLiabilityRequired (f : LiabilityFacts) : Bool :=
  jointLiabilitySubject f.subject && f.liableUnderThisActForDamagesToInvestor && f.attributableFault
example : jointLiabilityRequired ⟨.trustee, true, true⟩ = true := by decide
example : jointLiabilityRequired ⟨.trustee, true, false⟩ = false := by decide
example : jointLiabilityRequired ⟨.other, true, true⟩ = false := by decide

end KR.Act_010513.Art_185
