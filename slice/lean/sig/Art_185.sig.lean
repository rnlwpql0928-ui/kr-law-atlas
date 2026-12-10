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

-- nodes: KR:act:010513:20261209#185-0
def jointLiabilitySubject (s : Subject) : Bool :=
  BODY

structure LiabilityFacts where
  subject : Subject
  liableUnderThisActForDamagesToInvestor : Bool
  attributableFault : Bool

-- nodes: KR:act:010513:20261209#185-0
def jointLiabilityRequired (f : LiabilityFacts) : Bool :=
  BODY

end KR.Act_010513.Art_185
