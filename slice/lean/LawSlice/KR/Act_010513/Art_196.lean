/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=196 block_sha256=351965f628d85859c1ccdac817774ef829f7bb1edccd962bec7aadc9732985e3
@source law_id=010817 mst=292487 ef_yd=20261209 article=230 block_sha256=b0de8c2203d660e043a53e68489ff2500f496bbedb2072ca2c60e6c0794e5f8b
법 제196조와 그 위임 시행령 제230조.
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_196

-- 법 제196조제1항
structure ShareFormFacts where
  isShareOfInvestmentCompany : Bool
  shareIsNoParValue : Bool
  shareIsRegistered : Bool

def shareFormDutySatisfied (f : ShareFormFacts) : Bool :=
  !f.isShareOfInvestmentCompany || (f.shareIsNoParValue && f.shareIsRegistered)

example : shareFormDutySatisfied ⟨true, true, true⟩ = true := by decide
example : shareFormDutySatisfied ⟨true, true, false⟩ = false := by decide

-- 법 제196조제2항
structure ShareIssuanceFacts where
  isInvestmentCompany : Bool
  companyIncorporationDateOrNewSharePaymentDateArrived : Bool
  issuedSharesWithoutDelayOnIncorporationDateOrNewSharePaymentDate : Bool
  issuedSharesByElectronicRegistrationMethodUnderElectronicRegistrationOfSharesBondsEtcAct : Bool

def shareIssuanceDutySatisfied (f : ShareIssuanceFacts) : Bool :=
  !(f.isInvestmentCompany && f.companyIncorporationDateOrNewSharePaymentDateArrived) ||
    (f.issuedSharesWithoutDelayOnIncorporationDateOrNewSharePaymentDate &&
      f.issuedSharesByElectronicRegistrationMethodUnderElectronicRegistrationOfSharesBondsEtcAct)

example : shareIssuanceDutySatisfied ⟨true, true, true, true⟩ = true := by decide
example : shareIssuanceDutySatisfied ⟨true, true, true, false⟩ = false := by decide

-- 법 제196조제3항
structure NewShareTermsFacts where
  isInvestmentCompany : Bool
  issuesNewSharesAfterIncorporation : Bool
  boardDecidedNumberIssuePriceAndPaymentDateOfNewShares : Bool
  articlesProvideOtherwiseOnThoseMatters : Bool
  followedThatArticlesProvision : Bool

def newShareTermsDecisionSatisfied (f : NewShareTermsFacts) : Bool :=
  !(f.isInvestmentCompany && f.issuesNewSharesAfterIncorporation) ||
    ((f.articlesProvideOtherwiseOnThoseMatters && f.followedThatArticlesProvision) ||
      (!f.articlesProvideOtherwiseOnThoseMatters && f.boardDecidedNumberIssuePriceAndPaymentDateOfNewShares))

example : newShareTermsDecisionSatisfied ⟨true, true, true, false, false⟩ = true := by decide
example : newShareTermsDecisionSatisfied ⟨true, true, false, true, true⟩ = true := by decide
example : newShareTermsDecisionSatisfied ⟨true, true, false, false, false⟩ = false := by decide
example : newShareTermsDecisionSatisfied ⟨true, true, true, true, false⟩ = false := by decide

-- 법 제196조제4항: 개방형투자회사
structure OpenEndCompanyFacts where
  isInvestmentCompany : Bool
  canPurchaseThatShareholdersSharesUponShareholderClaim : Bool

def openEndCompany (o : OpenEndCompanyFacts) : Bool :=
  o.isInvestmentCompany && o.canPurchaseThatShareholdersSharesUponShareholderClaim

example : openEndCompany ⟨true, true⟩ = true := by decide
example : openEndCompany ⟨true, false⟩ = false := by decide

-- 법 제196조제4항 각 호: 이사회가 결정할 수 있는 사항
structure BoardDecisionMatterFacts where
  matterIsNewShareIssuePeriod : Bool
  matterIsUpperLimitOfNewSharesIssuedWithinThatIssuePeriod : Bool
  matterIsMethodToFixDailyIssuePriceAndSharePaymentDateDuringThatIssuePeriod : Bool

structure OpenEndIssueFacts where
  issuesNewSharesAfterIncorporation : Bool
  boardDecidedMattersOfEachItemUnderPara4 : Bool
  postedDailyIssuePriceFixedByItem3MethodAtBranchesOrOtherOfficesOfDealerOrBrokerSellingThatCompanysShares : Bool
  disclosedThatDailyIssuePriceUsingWebsiteEtc : Bool

def openEndBoardDecisionPermitted (o : OpenEndCompanyFacts) (i : OpenEndIssueFacts) (m : BoardDecisionMatterFacts) : Bool :=
  openEndCompany o && i.issuesNewSharesAfterIncorporation &&
    (m.matterIsNewShareIssuePeriod || m.matterIsUpperLimitOfNewSharesIssuedWithinThatIssuePeriod ||
      m.matterIsMethodToFixDailyIssuePriceAndSharePaymentDateDuringThatIssuePeriod)

example : openEndBoardDecisionPermitted ⟨true, true⟩ ⟨true, false, false, false⟩ ⟨true, false, false⟩ = true := by decide
example : openEndBoardDecisionPermitted ⟨true, false⟩ ⟨true, false, false, false⟩ ⟨true, false, false⟩ = false := by decide
example : openEndBoardDecisionPermitted ⟨true, true⟩ ⟨true, false, false, false⟩ ⟨false, false, false⟩ = false := by decide

def dailyIssuePricePostingAndDisclosureDutySatisfied (o : OpenEndCompanyFacts) (i : OpenEndIssueFacts) : Bool :=
  !(openEndCompany o && i.issuesNewSharesAfterIncorporation && i.boardDecidedMattersOfEachItemUnderPara4) ||
    (i.postedDailyIssuePriceFixedByItem3MethodAtBranchesOrOtherOfficesOfDealerOrBrokerSellingThatCompanysShares &&
      i.disclosedThatDailyIssuePriceUsingWebsiteEtc)

example : dailyIssuePricePostingAndDisclosureDutySatisfied ⟨true, true⟩ ⟨true, true, true, true⟩ = true := by decide
example : dailyIssuePricePostingAndDisclosureDutySatisfied ⟨true, true⟩ ⟨true, true, true, false⟩ = false := by decide

-- 시행령 제230조: 법 제196조제5항 후단의 「대통령령으로 정하는 방법」
structure DecreeIssuePriceMethodFacts where
  issuePriceComputedByStandardPriceCalculationMethodUnderAct238_6 : Bool
  isNoRedemptionInvestmentCompany : Bool
  newShareIssuePriceSetConsideringAmountByStandardPriceMethodAndPriceTradedOnSecuritiesMarket : Bool

def decreeIssuePriceMethod (d : DecreeIssuePriceMethodFacts) : Bool :=
  d.issuePriceComputedByStandardPriceCalculationMethodUnderAct238_6 ||
    (d.isNoRedemptionInvestmentCompany &&
      d.newShareIssuePriceSetConsideringAmountByStandardPriceMethodAndPriceTradedOnSecuritiesMarket)

example : decreeIssuePriceMethod ⟨true, false, false⟩ = true := by decide
example : decreeIssuePriceMethod ⟨false, true, true⟩ = true := by decide
example : decreeIssuePriceMethod ⟨false, false, true⟩ = false := by decide

-- 법 제196조제5항
structure NewShareUniformTermsFacts where
  isInvestmentCompany : Bool
  issuesNewSharesAfterIncorporation : Bool
  setIssuePriceAndOtherIssueTermsOfNewSharesIssuedOnSameDayUniformly : Bool
  newShareIssuePriceComputedBasedOnNetAssetValueOfAssetsOwnedByThatCompany : Bool

def newShareUniformTermsDutySatisfied (f : NewShareUniformTermsFacts) (d : DecreeIssuePriceMethodFacts) : Bool :=
  !(f.isInvestmentCompany && f.issuesNewSharesAfterIncorporation) ||
    (f.setIssuePriceAndOtherIssueTermsOfNewSharesIssuedOnSameDayUniformly &&
      f.newShareIssuePriceComputedBasedOnNetAssetValueOfAssetsOwnedByThatCompany &&
      decreeIssuePriceMethod d)

example : newShareUniformTermsDutySatisfied ⟨true, true, true, true⟩ ⟨true, false, false⟩ = true := by decide
example : newShareUniformTermsDutySatisfied ⟨true, true, false, true⟩ ⟨true, false, false⟩ = false := by decide
example : newShareUniformTermsDutySatisfied ⟨true, true, true, true⟩ ⟨false, false, true⟩ = false := by decide

-- 법 제196조제7항
structure SubscriberRightsFacts where
  isShareSubscriber : Bool
  investmentCompanyIssuesNewSharesAfterIncorporation : Bool
  paidSharePaymentMoney : Bool

def subscriberHasShareholderRightsAndDuties (s : SubscriberRightsFacts) : Bool :=
  s.isShareSubscriber && s.investmentCompanyIssuesNewSharesAfterIncorporation && s.paidSharePaymentMoney

example : subscriberHasShareholderRightsAndDuties ⟨true, true, true⟩ = true := by decide
example : subscriberHasShareholderRightsAndDuties ⟨true, true, false⟩ = false := by decide

end KR.Act_010513.Art_196
