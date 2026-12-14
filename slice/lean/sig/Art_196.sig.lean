import LawSlice.Basic

namespace KR.Act_010513.Art_196

structure ShareFormFacts where
  isShareOfInvestmentCompany : Bool
  shareIsNoParValue : Bool
  shareIsRegistered : Bool

-- nodes: KR:act:010513:20261209#196-1
def shareFormDutySatisfied (f : ShareFormFacts) : Bool :=
  BODY

structure ShareIssuanceFacts where
  isInvestmentCompany : Bool
  companyIncorporationDateOrNewSharePaymentDateArrived : Bool
  issuedSharesWithoutDelayOnIncorporationDateOrNewSharePaymentDate : Bool
  issuedSharesByElectronicRegistrationMethodUnderElectronicRegistrationOfSharesBondsEtcAct : Bool

-- nodes: KR:act:010513:20261209#196-2
def shareIssuanceDutySatisfied (f : ShareIssuanceFacts) : Bool :=
  BODY

structure NewShareTermsFacts where
  isInvestmentCompany : Bool
  issuesNewSharesAfterIncorporation : Bool
  boardDecidedNumberIssuePriceAndPaymentDateOfNewShares : Bool
  articlesProvideOtherwiseOnThoseMatters : Bool
  followedThatArticlesProvision : Bool

-- nodes: KR:act:010513:20261209#196-3
def newShareTermsDecisionSatisfied (f : NewShareTermsFacts) : Bool :=
  BODY

structure OpenEndCompanyFacts where
  isInvestmentCompany : Bool
  canPurchaseThatShareholdersSharesUponShareholderClaim : Bool

-- nodes: KR:act:010513:20261209#196-4
def openEndCompany (o : OpenEndCompanyFacts) : Bool :=
  BODY

structure BoardDecisionMatterFacts where
  matterIsNewShareIssuePeriod : Bool
  matterIsUpperLimitOfNewSharesIssuedWithinThatIssuePeriod : Bool
  matterIsMethodToFixDailyIssuePriceAndSharePaymentDateDuringThatIssuePeriod : Bool

structure OpenEndIssueFacts where
  issuesNewSharesAfterIncorporation : Bool
  boardDecidedMattersOfEachItemUnderPara4 : Bool
  postedDailyIssuePriceFixedByItem3MethodAtBranchesOrOtherOfficesOfDealerOrBrokerSellingThatCompanysShares : Bool
  disclosedThatDailyIssuePriceUsingWebsiteEtc : Bool

-- nodes: KR:act:010513:20261209#196-4 KR:act:010513:20261209#196-4-1 KR:act:010513:20261209#196-4-2 KR:act:010513:20261209#196-4-3
def openEndBoardDecisionPermitted (o : OpenEndCompanyFacts) (i : OpenEndIssueFacts) (m : BoardDecisionMatterFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#196-4
def dailyIssuePricePostingAndDisclosureDutySatisfied (o : OpenEndCompanyFacts) (i : OpenEndIssueFacts) : Bool :=
  BODY

structure DecreeIssuePriceMethodFacts where
  issuePriceComputedByStandardPriceCalculationMethodUnderAct238_6 : Bool
  isNoRedemptionInvestmentCompany : Bool
  newShareIssuePriceSetConsideringAmountByStandardPriceMethodAndPriceTradedOnSecuritiesMarket : Bool

-- nodes: KR:decree:010817:20261209#230-0
def decreeIssuePriceMethod (d : DecreeIssuePriceMethodFacts) : Bool :=
  BODY

structure NewShareUniformTermsFacts where
  isInvestmentCompany : Bool
  issuesNewSharesAfterIncorporation : Bool
  setIssuePriceAndOtherIssueTermsOfNewSharesIssuedOnSameDayUniformly : Bool
  newShareIssuePriceComputedBasedOnNetAssetValueOfAssetsOwnedByThatCompany : Bool

-- nodes: KR:act:010513:20261209#196-5 KR:decree:010817:20261209#230-0
def newShareUniformTermsDutySatisfied (f : NewShareUniformTermsFacts) (d : DecreeIssuePriceMethodFacts) : Bool :=
  BODY

structure SubscriberRightsFacts where
  isShareSubscriber : Bool
  investmentCompanyIssuesNewSharesAfterIncorporation : Bool
  paidSharePaymentMoney : Bool

-- nodes: KR:act:010513:20261209#196-7
def subscriberHasShareholderRightsAndDuties (s : SubscriberRightsFacts) : Bool :=
  BODY

end KR.Act_010513.Art_196
