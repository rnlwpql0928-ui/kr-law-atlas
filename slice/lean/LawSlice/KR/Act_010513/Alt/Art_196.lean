-- 나 쪽(DeepSeek V4.1 Flash 1017 xhigh)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_196

namespace KR.Act_010513.Art_196.Alt

open LawSlice
open KR.Act_010513.Art_196

def shareFormDutySatisfied (f : ShareFormFacts) : Bool :=
  !f.isShareOfInvestmentCompany || (f.shareIsNoParValue && f.shareIsRegistered)

def shareIssuanceDutySatisfied (f : ShareIssuanceFacts) : Bool :=
  !f.isInvestmentCompany || !f.companyIncorporationDateOrNewSharePaymentDateArrived ||
    (f.issuedSharesWithoutDelayOnIncorporationDateOrNewSharePaymentDate &&
      f.issuedSharesByElectronicRegistrationMethodUnderElectronicRegistrationOfSharesBondsEtcAct)

def newShareTermsDecisionSatisfied (f : NewShareTermsFacts) : Bool :=
  !f.isInvestmentCompany || !f.issuesNewSharesAfterIncorporation ||
    (if f.articlesProvideOtherwiseOnThoseMatters then f.followedThatArticlesProvision
     else f.boardDecidedNumberIssuePriceAndPaymentDateOfNewShares)

def openEndCompany (o : OpenEndCompanyFacts) : Bool :=
  o.isInvestmentCompany && o.canPurchaseThatShareholdersSharesUponShareholderClaim

def openEndBoardDecisionPermitted (o : OpenEndCompanyFacts) (i : OpenEndIssueFacts)
    (m : BoardDecisionMatterFacts) : Bool :=
  openEndCompany o && i.issuesNewSharesAfterIncorporation &&
    m.matterIsNewShareIssuePeriod &&
    m.matterIsUpperLimitOfNewSharesIssuedWithinThatIssuePeriod &&
    m.matterIsMethodToFixDailyIssuePriceAndSharePaymentDateDuringThatIssuePeriod

def dailyIssuePricePostingAndDisclosureDutySatisfied (o : OpenEndCompanyFacts)
    (i : OpenEndIssueFacts) : Bool :=
  !(openEndCompany o && i.issuesNewSharesAfterIncorporation &&
      i.boardDecidedMattersOfEachItemUnderPara4) ||
    (i.postedDailyIssuePriceFixedByItem3MethodAtBranchesOrOtherOfficesOfDealerOrBrokerSellingThatCompanysShares &&
      i.disclosedThatDailyIssuePriceUsingWebsiteEtc)

def decreeIssuePriceMethod (d : DecreeIssuePriceMethodFacts) : Bool :=
  d.issuePriceComputedByStandardPriceCalculationMethodUnderAct238_6 ||
    (d.isNoRedemptionInvestmentCompany &&
      d.newShareIssuePriceSetConsideringAmountByStandardPriceMethodAndPriceTradedOnSecuritiesMarket)

def newShareUniformTermsDutySatisfied (f : NewShareUniformTermsFacts)
    (d : DecreeIssuePriceMethodFacts) : Bool :=
  !(f.isInvestmentCompany && f.issuesNewSharesAfterIncorporation) ||
    (f.setIssuePriceAndOtherIssueTermsOfNewSharesIssuedOnSameDayUniformly &&
      f.newShareIssuePriceComputedBasedOnNetAssetValueOfAssetsOwnedByThatCompany &&
      decreeIssuePriceMethod d)

def subscriberHasShareholderRightsAndDuties (s : SubscriberRightsFacts) : Bool :=
  s.isShareSubscriber && s.investmentCompanyIssuesNewSharesAfterIncorporation &&
    s.paidSharePaymentMoney

end KR.Act_010513.Art_196.Alt
