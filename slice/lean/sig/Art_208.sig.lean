import LawSlice.Basic

namespace KR.Act_010513.Art_208

structure MemberRightsFacts where
  memberOfInvestmentLlc : Bool
  rightsEqualAccordingToNumberOfEquitySecuritiesForReturnOfContributionAmountAndProfitDistributionEtc : Bool

-- nodes: KR:act:010513:20261209#208-1
def memberEqualRightsSatisfied (f : MemberRightsFacts) : Bool :=
  BODY

structure Decree235EquitySecurityStatementFacts where
  symbolAndNumberStated : Bool
  timeOfDistributionOfProfitsEtcStated : Bool
  nonRedeemableEquitySecurity : Bool
  redemptionConditionsOfEquitySecurityStated : Bool
  statementThatRedemptionCannotBeRequestedStated : Bool
  durationOfExistenceFixed : Bool
  thatDurationOfExistenceStated : Bool
  nameOfInvestmentDealerOrInvestmentBrokerThatSoldThatEquitySecurityStated : Bool

-- nodes: KR:decree:010817:20261209#235-0-3
def decree235RedemptionConditionStated (d : Decree235EquitySecurityStatementFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#235-0-4
def decree235DurationStated (d : Decree235EquitySecurityStatementFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#235-0 KR:decree:010817:20261209#235-0-1 KR:decree:010817:20261209#235-0-2 KR:decree:010817:20261209#235-0-3 KR:decree:010817:20261209#235-0-4 KR:decree:010817:20261209#235-0-5
def decree235MattersStated (d : Decree235EquitySecurityStatementFacts) : Bool :=
  BODY

structure EquitySecurityStatementFacts where
  equitySecurityOfInvestmentLlc : Bool
  tradeNameOfCompanyStated : Bool
  dateOfEstablishmentOfCompanyStated : Bool
  issueDateOfEquitySecurityStated : Bool
  memberIsCorporation : Bool
  nameOfInvestmentLlcMemberStated : Bool
  tradeNameOfCorporateInvestmentLlcMemberStated : Bool
  corporateDirectorUnderArticle209Para1AffixedNameAndSealOrSigned : Bool

-- nodes: KR:act:010513:20261209#208-2-4
def memberNameItemStated (f : EquitySecurityStatementFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#208-2 KR:act:010513:20261209#208-2-1 KR:act:010513:20261209#208-2-2 KR:act:010513:20261209#208-2-3 KR:act:010513:20261209#208-2-4 KR:act:010513:20261209#208-2-5
def equitySecurityStatementAndSignatureSatisfied (f : EquitySecurityStatementFacts) (d : Decree235EquitySecurityStatementFacts) : Bool :=
  BODY

structure IncorporatedArticle196Facts where
  equitySecurityOfInvestmentLlc : Bool
  article196ExceptPara2SatisfiedForEquitySecuritiesOfInvestmentLlcWithSubstitutedTerms : Bool

-- nodes: KR:act:010513:20261209#208-3
def incorporatedArticle196Satisfied (f : IncorporatedArticle196Facts) : Bool :=
  BODY

end KR.Act_010513.Art_208
