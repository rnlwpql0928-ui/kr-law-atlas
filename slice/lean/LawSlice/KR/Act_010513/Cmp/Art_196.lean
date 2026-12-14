import LawSlice.KR.Act_010513.Art_196
import LawSlice.KR.Act_010513.Alt.Art_196

namespace KR.Act_010513.Art_196.Cmp

-- Compare BODY declarations from the signature on identical inputs.
-- All finite products up to 65536; otherwise both bases and all 1/2-bit flips.
-- Numeric samples: zero and neighbors of numbers in the attached SCOPE nodes.
def allBits : Nat → List (List Bool)
  | 0 => [[]]
  | n+1 => [true, false].flatMap (fun b => (allBits n).map (fun bs => b :: bs))

def sampleBits (n : Nat) : List (List Bool) :=
  let indices := List.range n
  let singles := indices.map (fun i => [i])
  let pairs := indices.flatMap (fun i =>
    (indices.filter (fun j => decide (i < j))).map (fun j => [i, j]))
  [true, false].flatMap (fun base =>
    ([] :: (singles ++ pairs)).map (fun flips =>
      indices.map (fun i => if flips.contains i then !base else base)))

structure Report where
  name : String
  inputs : Nat
  different : Nat
  isExhaustive : Bool
  examples : List String

def compareRows (name : String) (rows : List α) (evaluate : α → Bool × Bool)
    (render : α → String) (isExhaustive : Bool) : Report := Id.run do
  let mut diff := 0
  let mut examples : List String := []
  for x in rows do
    let (a, b) := evaluate x
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := examples ++ [s!"DIFF {name} A={a} B={b} input={render x}"]
  return ⟨name, rows.length, diff, isExhaustive, examples⟩

def emitReport (r : Report) : IO Unit := do
  IO.println s!"CMP {r.name} inputs={r.inputs} diff={r.different} exhaustive={r.isExhaustive}"
  for line in r.examples do
    IO.println line

def emitTotal (rs : List Report) : IO Unit :=
  IO.println s!"CMP_TOTAL functions={rs.length} compared={rs.length} skipped=0 with_diff={(rs.filter (fun r => r.different != 0)).length}"

def fromBitsShareFormFacts (row : List Bool) : ShareFormFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allShareFormFacts : List ShareFormFacts :=
  (allBits 3).map fromBitsShareFormFacts

def renderShareFormFacts (x : ShareFormFacts) : String :=
  String.intercalate ", " [s!"isShareOfInvestmentCompany={x.isShareOfInvestmentCompany}",
    s!"shareIsNoParValue={x.shareIsNoParValue}",
    s!"shareIsRegistered={x.shareIsRegistered}"]

def fromBitsShareIssuanceFacts (row : List Bool) : ShareIssuanceFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allShareIssuanceFacts : List ShareIssuanceFacts :=
  (allBits 4).map fromBitsShareIssuanceFacts

def renderShareIssuanceFacts (x : ShareIssuanceFacts) : String :=
  String.intercalate ", " [s!"isInvestmentCompany={x.isInvestmentCompany}",
    s!"companyIncorporationDateOrNewSharePaymentDateArrived={x.companyIncorporationDateOrNewSharePaymentDateArrived}",
    s!"issuedSharesWithoutDelayOnIncorporationDateOrNewSharePaymentDate={x.issuedSharesWithoutDelayOnIncorporationDateOrNewSharePaymentDate}",
    s!"issuedSharesByElectronicRegistrationMethodUnderElectronicRegistrationOfSharesBondsEtcAct={x.issuedSharesByElectronicRegistrationMethodUnderElectronicRegistrationOfSharesBondsEtcAct}"]

def fromBitsNewShareTermsFacts (row : List Bool) : NewShareTermsFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!⟩

def allNewShareTermsFacts : List NewShareTermsFacts :=
  (allBits 5).map fromBitsNewShareTermsFacts

def renderNewShareTermsFacts (x : NewShareTermsFacts) : String :=
  String.intercalate ", " [s!"isInvestmentCompany={x.isInvestmentCompany}",
    s!"issuesNewSharesAfterIncorporation={x.issuesNewSharesAfterIncorporation}",
    s!"boardDecidedNumberIssuePriceAndPaymentDateOfNewShares={x.boardDecidedNumberIssuePriceAndPaymentDateOfNewShares}",
    s!"articlesProvideOtherwiseOnThoseMatters={x.articlesProvideOtherwiseOnThoseMatters}",
    s!"followedThatArticlesProvision={x.followedThatArticlesProvision}"]

def fromBitsOpenEndCompanyFacts (row : List Bool) : OpenEndCompanyFacts :=
  ⟨row[0]!, row[1]!⟩

def allOpenEndCompanyFacts : List OpenEndCompanyFacts :=
  (allBits 2).map fromBitsOpenEndCompanyFacts

def renderOpenEndCompanyFacts (x : OpenEndCompanyFacts) : String :=
  String.intercalate ", " [s!"isInvestmentCompany={x.isInvestmentCompany}",
    s!"canPurchaseThatShareholdersSharesUponShareholderClaim={x.canPurchaseThatShareholdersSharesUponShareholderClaim}"]

def fromBitsBoardDecisionMatterFacts (row : List Bool) : BoardDecisionMatterFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allBoardDecisionMatterFacts : List BoardDecisionMatterFacts :=
  (allBits 3).map fromBitsBoardDecisionMatterFacts

def renderBoardDecisionMatterFacts (x : BoardDecisionMatterFacts) : String :=
  String.intercalate ", " [s!"matterIsNewShareIssuePeriod={x.matterIsNewShareIssuePeriod}",
    s!"matterIsUpperLimitOfNewSharesIssuedWithinThatIssuePeriod={x.matterIsUpperLimitOfNewSharesIssuedWithinThatIssuePeriod}",
    s!"matterIsMethodToFixDailyIssuePriceAndSharePaymentDateDuringThatIssuePeriod={x.matterIsMethodToFixDailyIssuePriceAndSharePaymentDateDuringThatIssuePeriod}"]

def fromBitsOpenEndIssueFacts (row : List Bool) : OpenEndIssueFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allOpenEndIssueFacts : List OpenEndIssueFacts :=
  (allBits 4).map fromBitsOpenEndIssueFacts

def renderOpenEndIssueFacts (x : OpenEndIssueFacts) : String :=
  String.intercalate ", " [s!"issuesNewSharesAfterIncorporation={x.issuesNewSharesAfterIncorporation}",
    s!"boardDecidedMattersOfEachItemUnderPara4={x.boardDecidedMattersOfEachItemUnderPara4}",
    s!"postedDailyIssuePriceFixedByItem3MethodAtBranchesOrOtherOfficesOfDealerOrBrokerSellingThatCompanysShares={x.postedDailyIssuePriceFixedByItem3MethodAtBranchesOrOtherOfficesOfDealerOrBrokerSellingThatCompanysShares}",
    s!"disclosedThatDailyIssuePriceUsingWebsiteEtc={x.disclosedThatDailyIssuePriceUsingWebsiteEtc}"]

def fromBitsDecreeIssuePriceMethodFacts (row : List Bool) : DecreeIssuePriceMethodFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allDecreeIssuePriceMethodFacts : List DecreeIssuePriceMethodFacts :=
  (allBits 3).map fromBitsDecreeIssuePriceMethodFacts

def renderDecreeIssuePriceMethodFacts (x : DecreeIssuePriceMethodFacts) : String :=
  String.intercalate ", " [s!"issuePriceComputedByStandardPriceCalculationMethodUnderAct238_6={x.issuePriceComputedByStandardPriceCalculationMethodUnderAct238_6}",
    s!"isNoRedemptionInvestmentCompany={x.isNoRedemptionInvestmentCompany}",
    s!"newShareIssuePriceSetConsideringAmountByStandardPriceMethodAndPriceTradedOnSecuritiesMarket={x.newShareIssuePriceSetConsideringAmountByStandardPriceMethodAndPriceTradedOnSecuritiesMarket}"]

def fromBitsNewShareUniformTermsFacts (row : List Bool) : NewShareUniformTermsFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allNewShareUniformTermsFacts : List NewShareUniformTermsFacts :=
  (allBits 4).map fromBitsNewShareUniformTermsFacts

def renderNewShareUniformTermsFacts (x : NewShareUniformTermsFacts) : String :=
  String.intercalate ", " [s!"isInvestmentCompany={x.isInvestmentCompany}",
    s!"issuesNewSharesAfterIncorporation={x.issuesNewSharesAfterIncorporation}",
    s!"setIssuePriceAndOtherIssueTermsOfNewSharesIssuedOnSameDayUniformly={x.setIssuePriceAndOtherIssueTermsOfNewSharesIssuedOnSameDayUniformly}",
    s!"newShareIssuePriceComputedBasedOnNetAssetValueOfAssetsOwnedByThatCompany={x.newShareIssuePriceComputedBasedOnNetAssetValueOfAssetsOwnedByThatCompany}"]

def fromBitsSubscriberRightsFacts (row : List Bool) : SubscriberRightsFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allSubscriberRightsFacts : List SubscriberRightsFacts :=
  (allBits 3).map fromBitsSubscriberRightsFacts

def renderSubscriberRightsFacts (x : SubscriberRightsFacts) : String :=
  String.intercalate ", " [s!"isShareSubscriber={x.isShareSubscriber}",
    s!"investmentCompanyIssuesNewSharesAfterIncorporation={x.investmentCompanyIssuesNewSharesAfterIncorporation}",
    s!"paidSharePaymentMoney={x.paidSharePaymentMoney}"]

def cmp_shareFormDutySatisfied : Report :=
  compareRows (α := ShareFormFacts) "shareFormDutySatisfied"
    (allShareFormFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_196.shareFormDutySatisfied f, KR.Act_010513.Art_196.Alt.shareFormDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderShareFormFacts f ++ "}")]) true

#eval emitReport cmp_shareFormDutySatisfied

def cmp_shareIssuanceDutySatisfied : Report :=
  compareRows (α := ShareIssuanceFacts) "shareIssuanceDutySatisfied"
    (allShareIssuanceFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_196.shareIssuanceDutySatisfied f, KR.Act_010513.Art_196.Alt.shareIssuanceDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderShareIssuanceFacts f ++ "}")]) true

#eval emitReport cmp_shareIssuanceDutySatisfied

def cmp_newShareTermsDecisionSatisfied : Report :=
  compareRows (α := NewShareTermsFacts) "newShareTermsDecisionSatisfied"
    (allNewShareTermsFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_196.newShareTermsDecisionSatisfied f, KR.Act_010513.Art_196.Alt.newShareTermsDecisionSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderNewShareTermsFacts f ++ "}")]) true

#eval emitReport cmp_newShareTermsDecisionSatisfied

def cmp_openEndCompany : Report :=
  compareRows (α := OpenEndCompanyFacts) "openEndCompany"
    (allOpenEndCompanyFacts.map (fun o => o))
    (fun o => (KR.Act_010513.Art_196.openEndCompany o, KR.Act_010513.Art_196.Alt.openEndCompany o))
    (fun o => String.intercalate ", " [("o={" ++ renderOpenEndCompanyFacts o ++ "}")]) true

#eval emitReport cmp_openEndCompany

def cmp_openEndBoardDecisionPermitted : Report :=
  compareRows (α := OpenEndCompanyFacts × OpenEndIssueFacts × BoardDecisionMatterFacts) "openEndBoardDecisionPermitted"
    (allOpenEndCompanyFacts.flatMap (fun o => allOpenEndIssueFacts.flatMap (fun i => allBoardDecisionMatterFacts.map (fun m => (o, i, m)))))
    (fun (o, i, m) => (KR.Act_010513.Art_196.openEndBoardDecisionPermitted o i m, KR.Act_010513.Art_196.Alt.openEndBoardDecisionPermitted o i m))
    (fun (o, i, m) => String.intercalate ", " [("o={" ++ renderOpenEndCompanyFacts o ++ "}"), ("i={" ++ renderOpenEndIssueFacts i ++ "}"), ("m={" ++ renderBoardDecisionMatterFacts m ++ "}")]) true

#eval emitReport cmp_openEndBoardDecisionPermitted

def cmp_dailyIssuePricePostingAndDisclosureDutySatisfied : Report :=
  compareRows (α := OpenEndCompanyFacts × OpenEndIssueFacts) "dailyIssuePricePostingAndDisclosureDutySatisfied"
    (allOpenEndCompanyFacts.flatMap (fun o => allOpenEndIssueFacts.map (fun i => (o, i))))
    (fun (o, i) => (KR.Act_010513.Art_196.dailyIssuePricePostingAndDisclosureDutySatisfied o i, KR.Act_010513.Art_196.Alt.dailyIssuePricePostingAndDisclosureDutySatisfied o i))
    (fun (o, i) => String.intercalate ", " [("o={" ++ renderOpenEndCompanyFacts o ++ "}"), ("i={" ++ renderOpenEndIssueFacts i ++ "}")]) true

#eval emitReport cmp_dailyIssuePricePostingAndDisclosureDutySatisfied

def cmp_decreeIssuePriceMethod : Report :=
  compareRows (α := DecreeIssuePriceMethodFacts) "decreeIssuePriceMethod"
    (allDecreeIssuePriceMethodFacts.map (fun d => d))
    (fun d => (KR.Act_010513.Art_196.decreeIssuePriceMethod d, KR.Act_010513.Art_196.Alt.decreeIssuePriceMethod d))
    (fun d => String.intercalate ", " [("d={" ++ renderDecreeIssuePriceMethodFacts d ++ "}")]) true

#eval emitReport cmp_decreeIssuePriceMethod

def cmp_newShareUniformTermsDutySatisfied : Report :=
  compareRows (α := NewShareUniformTermsFacts × DecreeIssuePriceMethodFacts) "newShareUniformTermsDutySatisfied"
    (allNewShareUniformTermsFacts.flatMap (fun f => allDecreeIssuePriceMethodFacts.map (fun d => (f, d))))
    (fun (f, d) => (KR.Act_010513.Art_196.newShareUniformTermsDutySatisfied f d, KR.Act_010513.Art_196.Alt.newShareUniformTermsDutySatisfied f d))
    (fun (f, d) => String.intercalate ", " [("f={" ++ renderNewShareUniformTermsFacts f ++ "}"), ("d={" ++ renderDecreeIssuePriceMethodFacts d ++ "}")]) true

#eval emitReport cmp_newShareUniformTermsDutySatisfied

def cmp_subscriberHasShareholderRightsAndDuties : Report :=
  compareRows (α := SubscriberRightsFacts) "subscriberHasShareholderRightsAndDuties"
    (allSubscriberRightsFacts.map (fun s => s))
    (fun s => (KR.Act_010513.Art_196.subscriberHasShareholderRightsAndDuties s, KR.Act_010513.Art_196.Alt.subscriberHasShareholderRightsAndDuties s))
    (fun s => String.intercalate ", " [("s={" ++ renderSubscriberRightsFacts s ++ "}")]) true

#eval emitReport cmp_subscriberHasShareholderRightsAndDuties

#eval emitTotal [cmp_shareFormDutySatisfied,
  cmp_shareIssuanceDutySatisfied,
  cmp_newShareTermsDecisionSatisfied,
  cmp_openEndCompany,
  cmp_openEndBoardDecisionPermitted,
  cmp_dailyIssuePricePostingAndDisclosureDutySatisfied,
  cmp_decreeIssuePriceMethod,
  cmp_newShareUniformTermsDutySatisfied,
  cmp_subscriberHasShareholderRightsAndDuties]

end KR.Act_010513.Art_196.Cmp
