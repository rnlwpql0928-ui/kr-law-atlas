import LawSlice.KR.Act_010513.Art_207
import LawSlice.KR.Act_010513.Alt.Art_207

namespace KR.Act_010513.Art_207.Cmp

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

def fromBitsEstablishmentTrigger (row : List Bool) : EstablishmentTrigger :=
  ⟨row[0]!, row[1]!⟩

def allEstablishmentTrigger : List EstablishmentTrigger :=
  (allBits 2).map fromBitsEstablishmentTrigger

def renderEstablishmentTrigger (x : EstablishmentTrigger) : String :=
  String.intercalate ", " [s!"actorIsCollectiveInvestmentManager={x.actorIsCollectiveInvestmentManager}",
    s!"actorEstablishesInvestmentLlc={x.actorEstablishesInvestmentLlc}"]

def fromBitsDecree234ArticlesFacts (row : List Bool) : Decree234ArticlesFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!, row[7]!, row[8]!, row[9]!, row[10]!, row[11]!, row[12]!, row[13]!, row[14]!⟩

def allDecree234ArticlesFacts : List Decree234ArticlesFacts :=
  (allBits 15).map fromBitsDecree234ArticlesFacts

def renderDecree234ArticlesFacts (x : Decree234ArticlesFacts) : String :=
  String.intercalate ", " [s!"investmentLlcKindUnderArt229ClassificationRecorded={x.investmentLlcKindUnderArt229ClassificationRecorded}",
    s!"investmentTargetAssetsRecorded={x.investmentTargetAssetsRecorded}",
    s!"mixedAssetCollectiveInvestmentSchemeUnderArt229Item4={x.mixedAssetCollectiveInvestmentSchemeUnderArt229Item4}",
    s!"principalInvestmentTargetAssetsSeparatelyRecorded={x.principalInvestmentTargetAssetsSeparatelyRecorded}",
    s!"equitySecuritiesAdditionalIssuanceAndCancellationMattersRecorded={x.equitySecuritiesAdditionalIssuanceAndCancellationMattersRecorded}",
    s!"durationOrDissolutionGroundsFixed={x.durationOrDissolutionGroundsFixed}",
    s!"fixedDurationOrDissolutionGroundsContentRecorded={x.fixedDurationOrDissolutionGroundsContentRecorded}",
    s!"investmentLlcPropertyValuationAndBasePriceCalculationMattersRecorded={x.investmentLlcPropertyValuationAndBasePriceCalculationMattersRecorded}",
    s!"distributionOfAssetsEtcOtherThanProfitMattersRecorded={x.distributionOfAssetsEtcOtherThanProfitMattersRecorded}",
    s!"outlineOfBusinessEntrustmentContractsToBeConcludedWithManagerTrusteeAndGeneralAdministrationCompanyIncludingRemunerationAndOtherFeesCalculationMethodPaymentMethodAndTimingRecorded={x.outlineOfBusinessEntrustmentContractsToBeConcludedWithManagerTrusteeAndGeneralAdministrationCompanyIncludingRemunerationAndOtherFeesCalculationMethodPaymentMethodAndTimingRecorded}",
    s!"managerAndTrusteeChangeMattersIncludingChangeCausesChangeProceduresLossCompensationAndDamagesEtcRecorded={x.managerAndTrusteeChangeMattersIncludingChangeCausesChangeProceduresLossCompensationAndDamagesEtcRecorded}",
    s!"articlesOfIncorporationChangeMattersRecorded={x.articlesOfIncorporationChangeMattersRecorded}",
    s!"investmentLlcAccountingPeriodRecorded={x.investmentLlcAccountingPeriodRecorded}",
    s!"articlesOfIncorporationPreparationDateRecorded={x.articlesOfIncorporationPreparationDateRecorded}",
    s!"fscNotifiedMemberProtectionMattersRecorded={x.fscNotifiedMemberProtectionMattersRecorded}"]

def fromBitsArticlesOfIncorporationMatters (row : List Bool) : ArticlesOfIncorporationMatters :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!⟩

def allArticlesOfIncorporationMatters : List ArticlesOfIncorporationMatters :=
  (allBits 7).map fromBitsArticlesOfIncorporationMatters

def renderArticlesOfIncorporationMatters (x : ArticlesOfIncorporationMatters) : String :=
  String.intercalate ", " [s!"purposeRecorded={x.purposeRecorded}",
    s!"tradeNameRecorded={x.tradeNameRecorded}",
    s!"corporateDirectorUnderArt209Para1TradeNameAndBusinessRegistrationNumberRecorded={x.corporateDirectorUnderArt209Para1TradeNameAndBusinessRegistrationNumberRecorded}",
    s!"companyLocationRecorded={x.companyLocationRecorded}",
    s!"investmentLlcPropertyOperationAndManagementMattersRecorded={x.investmentLlcPropertyOperationAndManagementMattersRecorded}",
    s!"profitDistributionAndRedemptionMattersRecorded={x.profitDistributionAndRedemptionMattersRecorded}",
    s!"disclosureAndReportsMattersRecorded={x.disclosureAndReportsMattersRecorded}"]

def fromBitsPara1ArticlesFacts (row : List Bool) : Para1ArticlesFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allPara1ArticlesFacts : List Para1ArticlesFacts :=
  (allBits 3).map fromBitsPara1ArticlesFacts

def renderPara1ArticlesFacts (x : Para1ArticlesFacts) : String :=
  String.intercalate ", " [s!"managerPreparedArticlesOfIncorporation={x.managerPreparedArticlesOfIncorporation}",
    s!"managerAffixedNameAndSealToArticles={x.managerAffixedNameAndSealToArticles}",
    s!"managerSignedArticles={x.managerSignedArticles}"]

def fromBitsPara2ContributionFacts (row : List Bool) : Para2ContributionFacts :=
  ⟨row[0]!, row[1]!⟩

def allPara2ContributionFacts : List Para2ContributionFacts :=
  (allBits 2).map fromBitsPara2ContributionFacts

def renderPara2ContributionFacts (x : Para2ContributionFacts) : String :=
  String.intercalate ", " [s!"managerPaidContributionAtInvestmentLlcEstablishmentAfterPreparingArticles={x.managerPaidContributionAtInvestmentLlcEstablishmentAfterPreparingArticles}",
    s!"contributionPaidInMoney={x.contributionPaidInMoney}"]

def fromBitsPara3RegisteredMatters (row : List Bool) : Para3RegisteredMatters :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allPara3RegisteredMatters : List Para3RegisteredMatters :=
  (allBits 3).map fromBitsPara3RegisteredMatters

def renderPara3RegisteredMatters (x : Para3RegisteredMatters) : String :=
  String.intercalate ", " [s!"para1Items1To4PurposeTradeNameCorporateDirectorTradeNameAndBusinessRegistrationNumberAndCompanyLocationRegistered={x.para1Items1To4PurposeTradeNameCorporateDirectorTradeNameAndBusinessRegistrationNumberAndCompanyLocationRegistered}",
    s!"durationOrDissolutionGroundsOfInvestmentLlcFixedByArticles={x.durationOrDissolutionGroundsOfInvestmentLlcFixedByArticles}",
    s!"fixedDurationOrDissolutionGroundsContentRegistered={x.fixedDurationOrDissolutionGroundsContentRegistered}"]

def fromBitsDecree234RegistrationDocuments (row : List Bool) : Decree234RegistrationDocuments :=
  ⟨row[0]!, row[1]!⟩

def allDecree234RegistrationDocuments : List Decree234RegistrationDocuments :=
  (allBits 2).map fromBitsDecree234RegistrationDocuments

def renderDecree234RegistrationDocuments (x : Decree234RegistrationDocuments) : String :=
  String.intercalate ", " [s!"articlesOfIncorporationAttached={x.articlesOfIncorporationAttached}",
    s!"certificateOfContributionPaymentAndCustodyByBankAndOtherFinancialInstitutionInChargeOfContributionPaymentAttached={x.certificateOfContributionPaymentAndCustodyByBankAndOtherFinancialInstitutionInChargeOfContributionPaymentAttached}"]

def fromBitsPara3RegistrationFacts (row : List Bool) : Para3RegistrationFacts :=
  ⟨row[0]!, row[1]!⟩

def allPara3RegistrationFacts : List Para3RegistrationFacts :=
  (allBits 2).map fromBitsPara3RegistrationFacts

def renderPara3RegistrationFacts (x : Para3RegistrationFacts) : String :=
  String.intercalate ", " [s!"managerMadeEstablishmentRegistration={x.managerMadeEstablishmentRegistration}",
    s!"registrationMadeWithinTwoWeeksFromDateContributionAmountPaid={x.registrationMadeWithinTwoWeeksFromDateContributionAmountPaid}"]

def fromBitsPara4ContributionObjectFacts (row : List Bool) : Para4ContributionObjectFacts :=
  ⟨row[0]!, row[1]!⟩

def allPara4ContributionObjectFacts : List Para4ContributionObjectFacts :=
  (allBits 2).map fromBitsPara4ContributionObjectFacts

def renderPara4ContributionObjectFacts (x : Para4ContributionObjectFacts) : String :=
  String.intercalate ", " [s!"contributionByInvestmentLlcMember={x.contributionByInvestmentLlcMember}",
    s!"objectOfMemberContributionIsMoney={x.objectOfMemberContributionIsMoney}"]

def fromBitsPara5MemberJoiningFacts (row : List Bool) : Para5MemberJoiningFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allPara5MemberJoiningFacts : List Para5MemberJoiningFacts :=
  (allBits 3).map fromBitsPara5MemberJoiningFacts

def renderPara5MemberJoiningFacts (x : Para5MemberJoiningFacts) : String :=
  String.intercalate ", " [s!"actorIsInvestmentLlc={x.actorIsInvestmentLlc}",
    s!"beforeRegistrationUnderArt182={x.beforeRegistrationUnderArt182}",
    s!"personOtherThanCollectiveInvestmentManagerMadeToJoinAsMember={x.personOtherThanCollectiveInvestmentManagerMadeToJoinAsMember}"]

def cmp_appliesManagerEstablishingInvestmentLlc : Report :=
  compareRows (α := EstablishmentTrigger) "appliesManagerEstablishingInvestmentLlc"
    (allEstablishmentTrigger.map (fun t => t))
    (fun t => (KR.Act_010513.Art_207.appliesManagerEstablishingInvestmentLlc t, KR.Act_010513.Art_207.Alt.appliesManagerEstablishingInvestmentLlc t))
    (fun t => String.intercalate ", " [("t={" ++ renderEstablishmentTrigger t ++ "}")]) true

#eval emitReport cmp_appliesManagerEstablishingInvestmentLlc

def cmp_decree234RequiredMattersRecorded : Report :=
  compareRows (α := Decree234ArticlesFacts) "decree234RequiredMattersRecorded"
    (allDecree234ArticlesFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_207.decree234RequiredMattersRecorded f, KR.Act_010513.Art_207.Alt.decree234RequiredMattersRecorded f))
    (fun f => String.intercalate ", " [("f={" ++ renderDecree234ArticlesFacts f ++ "}")]) true

#eval emitReport cmp_decree234RequiredMattersRecorded

def cmp_articlesRequiredMattersRecorded : Report :=
  compareRows (α := ArticlesOfIncorporationMatters × Decree234ArticlesFacts) "articlesRequiredMattersRecorded"
    ((sampleBits 22).map (fun row => (fromBitsArticlesOfIncorporationMatters (row.drop 0), fromBitsDecree234ArticlesFacts (row.drop 7))))
    (fun (m, d) => (KR.Act_010513.Art_207.articlesRequiredMattersRecorded m d, KR.Act_010513.Art_207.Alt.articlesRequiredMattersRecorded m d))
    (fun (m, d) => String.intercalate ", " [("m={" ++ renderArticlesOfIncorporationMatters m ++ "}"), ("d={" ++ renderDecree234ArticlesFacts d ++ "}")]) false

#eval emitReport cmp_articlesRequiredMattersRecorded

def cmp_para1ArticlesPreparationSatisfied : Report :=
  compareRows (α := EstablishmentTrigger × Para1ArticlesFacts × ArticlesOfIncorporationMatters × Decree234ArticlesFacts) "para1ArticlesPreparationSatisfied"
    ((sampleBits 27).map (fun row => (fromBitsEstablishmentTrigger (row.drop 0), fromBitsPara1ArticlesFacts (row.drop 2), fromBitsArticlesOfIncorporationMatters (row.drop 5), fromBitsDecree234ArticlesFacts (row.drop 12))))
    (fun (t, f, m, d) => (KR.Act_010513.Art_207.para1ArticlesPreparationSatisfied t f m d, KR.Act_010513.Art_207.Alt.para1ArticlesPreparationSatisfied t f m d))
    (fun (t, f, m, d) => String.intercalate ", " [("t={" ++ renderEstablishmentTrigger t ++ "}"), ("f={" ++ renderPara1ArticlesFacts f ++ "}"), ("m={" ++ renderArticlesOfIncorporationMatters m ++ "}"), ("d={" ++ renderDecree234ArticlesFacts d ++ "}")]) false

#eval emitReport cmp_para1ArticlesPreparationSatisfied

def cmp_para2ContributionPaymentSatisfied : Report :=
  compareRows (α := EstablishmentTrigger × Para2ContributionFacts) "para2ContributionPaymentSatisfied"
    (allEstablishmentTrigger.flatMap (fun t => allPara2ContributionFacts.map (fun f => (t, f))))
    (fun (t, f) => (KR.Act_010513.Art_207.para2ContributionPaymentSatisfied t f, KR.Act_010513.Art_207.Alt.para2ContributionPaymentSatisfied t f))
    (fun (t, f) => String.intercalate ", " [("t={" ++ renderEstablishmentTrigger t ++ "}"), ("f={" ++ renderPara2ContributionFacts f ++ "}")]) true

#eval emitReport cmp_para2ContributionPaymentSatisfied

def cmp_withinTwoWeeks : Report :=
  compareRows (α := Nat) "withinTwoWeeks"
    (([0, 1, 2, 3] : List Nat).map (fun elapsedWeeksRoundedUpSinceContributionAmountPaid => elapsedWeeksRoundedUpSinceContributionAmountPaid))
    (fun elapsedWeeksRoundedUpSinceContributionAmountPaid => (KR.Act_010513.Art_207.withinTwoWeeks elapsedWeeksRoundedUpSinceContributionAmountPaid, KR.Act_010513.Art_207.Alt.withinTwoWeeks elapsedWeeksRoundedUpSinceContributionAmountPaid))
    (fun elapsedWeeksRoundedUpSinceContributionAmountPaid => String.intercalate ", " [s!"elapsedWeeksRoundedUpSinceContributionAmountPaid={elapsedWeeksRoundedUpSinceContributionAmountPaid}"]) false

#eval emitReport cmp_withinTwoWeeks

def cmp_para3RegisteredMattersSatisfied : Report :=
  compareRows (α := Para3RegisteredMatters) "para3RegisteredMattersSatisfied"
    (allPara3RegisteredMatters.map (fun r => r))
    (fun r => (KR.Act_010513.Art_207.para3RegisteredMattersSatisfied r, KR.Act_010513.Art_207.Alt.para3RegisteredMattersSatisfied r))
    (fun r => String.intercalate ", " [("r={" ++ renderPara3RegisteredMatters r ++ "}")]) true

#eval emitReport cmp_para3RegisteredMattersSatisfied

def cmp_decree234RegistrationDocumentsAttached : Report :=
  compareRows (α := Decree234RegistrationDocuments) "decree234RegistrationDocumentsAttached"
    (allDecree234RegistrationDocuments.map (fun d => d))
    (fun d => (KR.Act_010513.Art_207.decree234RegistrationDocumentsAttached d, KR.Act_010513.Art_207.Alt.decree234RegistrationDocumentsAttached d))
    (fun d => String.intercalate ", " [("d={" ++ renderDecree234RegistrationDocuments d ++ "}")]) true

#eval emitReport cmp_decree234RegistrationDocumentsAttached

def cmp_para3EstablishmentRegistrationSatisfied : Report :=
  compareRows (α := EstablishmentTrigger × Para3RegistrationFacts × Para3RegisteredMatters × Decree234RegistrationDocuments) "para3EstablishmentRegistrationSatisfied"
    (allEstablishmentTrigger.flatMap (fun t => allPara3RegistrationFacts.flatMap (fun f => allPara3RegisteredMatters.flatMap (fun r => allDecree234RegistrationDocuments.map (fun docs => (t, f, r, docs))))))
    (fun (t, f, r, docs) => (KR.Act_010513.Art_207.para3EstablishmentRegistrationSatisfied t f r docs, KR.Act_010513.Art_207.Alt.para3EstablishmentRegistrationSatisfied t f r docs))
    (fun (t, f, r, docs) => String.intercalate ", " [("t={" ++ renderEstablishmentTrigger t ++ "}"), ("f={" ++ renderPara3RegistrationFacts f ++ "}"), ("r={" ++ renderPara3RegisteredMatters r ++ "}"), ("docs={" ++ renderDecree234RegistrationDocuments docs ++ "}")]) true

#eval emitReport cmp_para3EstablishmentRegistrationSatisfied

def cmp_para4ContributionObjectSatisfied : Report :=
  compareRows (α := Para4ContributionObjectFacts) "para4ContributionObjectSatisfied"
    (allPara4ContributionObjectFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_207.para4ContributionObjectSatisfied f, KR.Act_010513.Art_207.Alt.para4ContributionObjectSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderPara4ContributionObjectFacts f ++ "}")]) true

#eval emitReport cmp_para4ContributionObjectSatisfied

def cmp_para5PreRegistrationMemberRestrictionSatisfied : Report :=
  compareRows (α := Para5MemberJoiningFacts) "para5PreRegistrationMemberRestrictionSatisfied"
    (allPara5MemberJoiningFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_207.para5PreRegistrationMemberRestrictionSatisfied f, KR.Act_010513.Art_207.Alt.para5PreRegistrationMemberRestrictionSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderPara5MemberJoiningFacts f ++ "}")]) true

#eval emitReport cmp_para5PreRegistrationMemberRestrictionSatisfied

#eval emitTotal [cmp_appliesManagerEstablishingInvestmentLlc,
  cmp_decree234RequiredMattersRecorded,
  cmp_articlesRequiredMattersRecorded,
  cmp_para1ArticlesPreparationSatisfied,
  cmp_para2ContributionPaymentSatisfied,
  cmp_withinTwoWeeks,
  cmp_para3RegisteredMattersSatisfied,
  cmp_decree234RegistrationDocumentsAttached,
  cmp_para3EstablishmentRegistrationSatisfied,
  cmp_para4ContributionObjectSatisfied,
  cmp_para5PreRegistrationMemberRestrictionSatisfied]

end KR.Act_010513.Art_207.Cmp
