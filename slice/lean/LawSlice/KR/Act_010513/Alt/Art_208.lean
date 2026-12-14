-- 나 쪽(DeepSeek V4.1 Flash 1017 xhigh)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_208

namespace KR.Act_010513.Art_208.Alt

open LawSlice
open KR.Act_010513.Art_208

def memberEqualRightsSatisfied (f : MemberRightsFacts) : Bool :=
  !f.memberOfInvestmentLlc ||
    f.rightsEqualAccordingToNumberOfEquitySecuritiesForReturnOfContributionAmountAndProfitDistributionEtc

def decree235RedemptionConditionStated (d : Decree235EquitySecurityStatementFacts) : Bool :=
  if d.nonRedeemableEquitySecurity then
    d.statementThatRedemptionCannotBeRequestedStated
  else
    d.redemptionConditionsOfEquitySecurityStated

def decree235DurationStated (d : Decree235EquitySecurityStatementFacts) : Bool :=
  !d.durationOfExistenceFixed || d.thatDurationOfExistenceStated

def decree235MattersStated (d : Decree235EquitySecurityStatementFacts) : Bool :=
  d.symbolAndNumberStated &&
  d.timeOfDistributionOfProfitsEtcStated &&
  decree235RedemptionConditionStated d &&
  decree235DurationStated d &&
  d.nameOfInvestmentDealerOrInvestmentBrokerThatSoldThatEquitySecurityStated

def memberNameItemStated (f : EquitySecurityStatementFacts) : Bool :=
  if f.memberIsCorporation then
    f.tradeNameOfCorporateInvestmentLlcMemberStated
  else
    f.nameOfInvestmentLlcMemberStated

def equitySecurityStatementAndSignatureSatisfied (f : EquitySecurityStatementFacts) (d : Decree235EquitySecurityStatementFacts) : Bool :=
  !f.equitySecurityOfInvestmentLlc ||
    (f.tradeNameOfCompanyStated &&
     f.dateOfEstablishmentOfCompanyStated &&
     f.issueDateOfEquitySecurityStated &&
     memberNameItemStated f &&
     decree235MattersStated d &&
     f.corporateDirectorUnderArticle209Para1AffixedNameAndSealOrSigned)

def incorporatedArticle196Satisfied (f : IncorporatedArticle196Facts) : Bool :=
  !f.equitySecurityOfInvestmentLlc ||
    f.article196ExceptPara2SatisfiedForEquitySecuritiesOfInvestmentLlcWithSubstitutedTerms

end KR.Act_010513.Art_208.Alt
