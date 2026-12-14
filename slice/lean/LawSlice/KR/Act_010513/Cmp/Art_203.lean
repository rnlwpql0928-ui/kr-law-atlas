import LawSlice.KR.Act_010513.Art_203
import LawSlice.KR.Act_010513.Alt.Art_203

namespace KR.Act_010513.Art_203.Cmp

-- Compare BODY declarations from the signature on identical inputs.
-- All finite products up to 65536; otherwise both bases and all 1/2-bit flips.
-- Numeric samples: zero and neighbors of numbers in the attached SCOPE nodes.
-- Bool part times numeric samples: all bits if the product stays within 65536.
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

def fromBitsLiquidatorInventoryFacts (row : List Bool) : LiquidatorInventoryFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!⟩

def allLiquidatorInventoryFacts : List LiquidatorInventoryFacts :=
  (allBits 5).map fromBitsLiquidatorInventoryFacts

def renderLiquidatorInventoryFacts (x : LiquidatorInventoryFacts) : String :=
  String.intercalate ", " [s!"liquidatorTookOffice={x.liquidatorTookOffice}",
    s!"investigatedInvestmentCompanyPropertyStatusWithoutDelayAfterTakingOffice={x.investigatedInvestmentCompanyPropertyStatusWithoutDelayAfterTakingOffice}",
    s!"preparedPropertyInventoryAndBalanceSheet={x.preparedPropertyInventoryAndBalanceSheet}",
    s!"submittedThemToLiquidatorsMeetingAndObtainedItsApproval={x.submittedThemToLiquidatorsMeetingAndObtainedItsApproval}",
    s!"submittedCertifiedCopyOfThemToFscWithoutDelay={x.submittedCertifiedCopyOfThemToFscWithoutDelay}"]

def fromBitsLiquidationSupervisorReportFacts (row : List Bool) : LiquidationSupervisorReportFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allLiquidationSupervisorReportFacts : List LiquidationSupervisorReportFacts :=
  (allBits 3).map fromBitsLiquidationSupervisorReportFacts

def renderLiquidationSupervisorReportFacts (x : LiquidationSupervisorReportFacts) : String :=
  String.intercalate ", " [s!"liquidationSupervisorFoundLiquidatorViolatedStatutesOrArticlesOfIncorporationInConnectionWithPerformingDuties={x.liquidationSupervisorFoundLiquidatorViolatedStatutesOrArticlesOfIncorporationInConnectionWithPerformingDuties}",
    s!"liquidationSupervisorFoundOtherFactInConnectionWithLiquidatorPerformingDutiesThatMaySignificantlyCauseLossToInvestmentCompany={x.liquidationSupervisorFoundOtherFactInConnectionWithLiquidatorPerformingDutiesThatMaySignificantlyCauseLossToInvestmentCompany}",
    s!"liquidationSupervisorReportedItToFsc={x.liquidationSupervisorReportedItToFsc}"]

def fromBitsCreditorClaimDemandFacts (row : List Bool) : CreditorClaimDemandFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!⟩

def allCreditorClaimDemandFacts : List CreditorClaimDemandFacts :=
  (allBits 5).map fromBitsCreditorClaimDemandFacts

def renderCreditorClaimDemandFacts (x : CreditorClaimDemandFacts) : String :=
  String.intercalate ", " [s!"liquidatorTookOffice={x.liquidatorTookOffice}",
    s!"demandedByPublicNoticeWithinOneMonthFromLiquidatorTakingOfficeDay={x.demandedByPublicNoticeWithinOneMonthFromLiquidatorTakingOfficeDay}",
    s!"noticeToldInvestmentCompanyCreditorsToFileClaimsWithinFixedPeriod={x.noticeToldInvestmentCompanyCreditorsToFileClaimsWithinFixedPeriod}",
    s!"noticeToldThemUnfiledClaimsWithinThatPeriodAreExcludedFromLiquidation={x.noticeToldThemUnfiledClaimsWithinThatPeriodAreExcludedFromLiquidation}",
    s!"claimFilingPeriodAtLeastOneMonth={x.claimFilingPeriodAtLeastOneMonth}"]

def fromBitsDecreeOmissionNoticeFacts (row : List Bool) : DecreeOmissionNoticeFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allDecreeOmissionNoticeFacts : List DecreeOmissionNoticeFacts :=
  (allBits 4).map fromBitsDecreeOmissionNoticeFacts

def renderDecreeOmissionNoticeFacts (x : DecreeOmissionNoticeFacts) : String :=
  String.intercalate ", " [s!"investmentCompanyIntendsToOmitCreditorDemandUnderAct203Paragraph4MainText={x.investmentCompanyIntendsToOmitCreditorDemandUnderAct203Paragraph4MainText}",
    s!"noticeContainsThatIntentAndDebtRelatedMattersSuchAsDebtContentsAndPerformanceMethod={x.noticeContainsThatIntentAndDebtRelatedMattersSuchAsDebtContentsAndPerformanceMethod}",
    s!"publishedInDailyNewspaperWithNationwideDistributionArea={x.publishedInDailyNewspaperWithNationwideDistributionArea}",
    s!"reportedItToFscWithoutDelay={x.reportedItToFscWithoutDelay}"]

def fromBitsOmissionProhibitedCaseFacts (row : List Bool) : OmissionProhibitedCaseFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allOmissionProhibitedCaseFacts : List OmissionProhibitedCaseFacts :=
  (allBits 3).map fromBitsOmissionProhibitedCaseFacts

def renderOmissionProhibitedCaseFacts (x : OmissionProhibitedCaseFacts) : String :=
  String.intercalate ", " [s!"hasContractPerformanceLiabilityFromTradingExchangeTradedOrOverTheCounterDerivatives={x.hasContractPerformanceLiabilityFromTradingExchangeTradedOrOverTheCounterDerivatives}",
    s!"lawsuitThatMaySignificantlyAffectInvestmentCompanyPropertyIsPending={x.lawsuitThatMaySignificantlyAffectInvestmentCompanyPropertyIsPending}",
    s!"hasRemainingDebtDueToMoneyBorrowingEtcUnderAct83Paragraph1Proviso={x.hasRemainingDebtDueToMoneyBorrowingEtcUnderAct83Paragraph1Proviso}"]

def fromBitsCreditorDemandOmissionFacts (row : List Bool) : CreditorDemandOmissionFacts :=
  ⟨row[0]!, row[1]!⟩

def allCreditorDemandOmissionFacts : List CreditorDemandOmissionFacts :=
  (allBits 2).map fromBitsCreditorDemandOmissionFacts

def renderCreditorDemandOmissionFacts (x : CreditorDemandOmissionFacts) : String :=
  String.intercalate ", " [s!"investmentCompanyRestrictedInBorrowingFundsOrGuaranteeingDebtsOrProvidingCollateral={x.investmentCompanyRestrictedInBorrowingFundsOrGuaranteeingDebtsOrProvidingCollateral}",
    s!"liquidatorOmittedCreditorDemandProcedure={x.liquidatorOmittedCreditorDemandProcedure}"]

def fromBitsLiquidatorFinalSettlementReportFacts (row : List Bool) : LiquidatorFinalSettlementReportFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!⟩

def allLiquidatorFinalSettlementReportFacts : List LiquidatorFinalSettlementReportFacts :=
  (allBits 5).map fromBitsLiquidatorFinalSettlementReportFacts

def renderLiquidatorFinalSettlementReportFacts (x : LiquidatorFinalSettlementReportFacts) : String :=
  String.intercalate ", " [s!"liquidationAffairsConcluded={x.liquidationAffairsConcluded}",
    s!"preparedFinalSettlementReportWithoutDelay={x.preparedFinalSettlementReportWithoutDelay}",
    s!"obtainedShareholdersMeetingApprovalOfIt={x.obtainedShareholdersMeetingApprovalOfIt}",
    s!"publiclyNoticedThatFinalSettlementReport={x.publiclyNoticedThatFinalSettlementReport}",
    s!"submittedItToFscAndAssociation={x.submittedItToFscAndAssociation}"]

def fromBitsRemunerationFacts (row : List Bool) : RemunerationFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!⟩

def allRemunerationFacts : List RemunerationFacts :=
  (allBits 6).map fromBitsRemunerationFacts

def renderRemunerationFacts (x : RemunerationFacts) : String :=
  String.intercalate ", " [s!"recipientIsLiquidatorOrLiquidationSupervisor={x.recipientIsLiquidatorOrLiquidationSupervisor}",
    s!"caseUnderArticle202Paragraph5={x.caseUnderArticle202Paragraph5}",
    s!"paidAsDeterminedByArticlesOfIncorporationOrShareholdersMeeting={x.paidAsDeterminedByArticlesOfIncorporationOrShareholdersMeeting}",
    s!"appointedUnderArticle202Paragraphs6And7={x.appointedUnderArticle202Paragraphs6And7}",
    s!"paidAsDeterminedByFsc={x.paidAsDeterminedByFsc}",
    s!"remunerationPaidByInvestmentCompany={x.remunerationPaidByInvestmentCompany}"]

def fromBitsLiquidatorApprovedInventoryKeepingFacts (row : List Bool) : LiquidatorApprovedInventoryKeepingFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allLiquidatorApprovedInventoryKeepingFacts : List LiquidatorApprovedInventoryKeepingFacts :=
  (allBits 4).map fromBitsLiquidatorApprovedInventoryKeepingFacts

def renderLiquidatorApprovedInventoryKeepingFacts (x : LiquidatorApprovedInventoryKeepingFacts) : String :=
  String.intercalate ", " [s!"propertyInventoryAndBalanceSheetApprovedUnderParagraph1={x.propertyInventoryAndBalanceSheetApprovedUnderParagraph1}",
    s!"keptThemAtInvestmentCompanyUntilLiquidationConclusion={x.keptThemAtInvestmentCompanyUntilLiquidationConclusion}",
    s!"sentThemToCollectiveInvestmentBusinessEntityAndInvestmentDealerAndInvestmentBroker={x.sentThemToCollectiveInvestmentBusinessEntityAndInvestmentDealerAndInvestmentBroker}",
    s!"hadThemKeptAtThoseEntitiesBusinessOffices={x.hadThemKeptAtThoseEntitiesBusinessOffices}"]

def cmp_rule21SubmissionWithinFifteenDays : Report :=
  compareRows (α := Nat) "rule21SubmissionWithinFifteenDays"
    (([0, 1, 2, 9, 10, 11, 14, 15, 16, 21, 22, 23, 202, 203, 204, 2020, 2021, 2022] : List Nat).map (fun calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting => calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting))
    (fun calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting => (KR.Act_010513.Art_203.rule21SubmissionWithinFifteenDays calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting, KR.Act_010513.Art_203.Alt.rule21SubmissionWithinFifteenDays calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting))
    (fun calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting => String.intercalate ", " [s!"calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting={calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting}"]) false

#eval emitReport cmp_rule21SubmissionWithinFifteenDays

def cmp_inventoryAndBalanceSheetDutySatisfied : Report :=
  compareRows (α := LiquidatorInventoryFacts × Nat) "inventoryAndBalanceSheetDutySatisfied"
    (allLiquidatorInventoryFacts.flatMap (fun f => ([0, 1, 2, 3, 4, 5, 9, 10, 11, 14, 15, 16, 19, 20, 21, 22, 23, 28, 29, 30, 202, 203, 204, 2007, 2008, 2009, 2020, 2021, 2022] : List Nat).map (fun calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting => (f, calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting))))
    (fun (f, calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting) => (KR.Act_010513.Art_203.inventoryAndBalanceSheetDutySatisfied f calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting, KR.Act_010513.Art_203.Alt.inventoryAndBalanceSheetDutySatisfied f calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting))
    (fun (f, calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting) => String.intercalate ", " [("f={" ++ renderLiquidatorInventoryFacts f ++ "}"), s!"calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting={calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting}"]) false

#eval emitReport cmp_inventoryAndBalanceSheetDutySatisfied

def cmp_liquidationSupervisorReportRequired : Report :=
  compareRows (α := LiquidationSupervisorReportFacts) "liquidationSupervisorReportRequired"
    (allLiquidationSupervisorReportFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_203.liquidationSupervisorReportRequired f, KR.Act_010513.Art_203.Alt.liquidationSupervisorReportRequired f))
    (fun f => String.intercalate ", " [("f={" ++ renderLiquidationSupervisorReportFacts f ++ "}")]) true

#eval emitReport cmp_liquidationSupervisorReportRequired

def cmp_liquidationSupervisorReportDutySatisfied : Report :=
  compareRows (α := LiquidationSupervisorReportFacts) "liquidationSupervisorReportDutySatisfied"
    (allLiquidationSupervisorReportFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_203.liquidationSupervisorReportDutySatisfied f, KR.Act_010513.Art_203.Alt.liquidationSupervisorReportDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderLiquidationSupervisorReportFacts f ++ "}")]) true

#eval emitReport cmp_liquidationSupervisorReportDutySatisfied

def cmp_claimFilingDemandNoticeAtLeastTwice : Report :=
  compareRows (α := Nat) "claimFilingDemandNoticeAtLeastTwice"
    (([0, 1, 2, 3] : List Nat).map (fun investmentCompanyCreditorClaimFilingDemandPublicNoticeCount => investmentCompanyCreditorClaimFilingDemandPublicNoticeCount))
    (fun investmentCompanyCreditorClaimFilingDemandPublicNoticeCount => (KR.Act_010513.Art_203.claimFilingDemandNoticeAtLeastTwice investmentCompanyCreditorClaimFilingDemandPublicNoticeCount, KR.Act_010513.Art_203.Alt.claimFilingDemandNoticeAtLeastTwice investmentCompanyCreditorClaimFilingDemandPublicNoticeCount))
    (fun investmentCompanyCreditorClaimFilingDemandPublicNoticeCount => String.intercalate ", " [s!"investmentCompanyCreditorClaimFilingDemandPublicNoticeCount={investmentCompanyCreditorClaimFilingDemandPublicNoticeCount}"]) false

#eval emitReport cmp_claimFilingDemandNoticeAtLeastTwice

def cmp_creditorClaimDemandSatisfied : Report :=
  compareRows (α := CreditorClaimDemandFacts × Nat) "creditorClaimDemandSatisfied"
    (allCreditorClaimDemandFacts.flatMap (fun f => ([0, 1, 2, 3] : List Nat).map (fun investmentCompanyCreditorClaimFilingDemandPublicNoticeCount => (f, investmentCompanyCreditorClaimFilingDemandPublicNoticeCount))))
    (fun (f, investmentCompanyCreditorClaimFilingDemandPublicNoticeCount) => (KR.Act_010513.Art_203.creditorClaimDemandSatisfied f investmentCompanyCreditorClaimFilingDemandPublicNoticeCount, KR.Act_010513.Art_203.Alt.creditorClaimDemandSatisfied f investmentCompanyCreditorClaimFilingDemandPublicNoticeCount))
    (fun (f, investmentCompanyCreditorClaimFilingDemandPublicNoticeCount) => String.intercalate ", " [("f={" ++ renderCreditorClaimDemandFacts f ++ "}"), s!"investmentCompanyCreditorClaimFilingDemandPublicNoticeCount={investmentCompanyCreditorClaimFilingDemandPublicNoticeCount}"]) false

#eval emitReport cmp_creditorClaimDemandSatisfied

def cmp_decree233NewspaperNoticeAtLeastTwice : Report :=
  compareRows (α := Nat) "decree233NewspaperNoticeAtLeastTwice"
    (([0, 1, 2, 3, 4, 5, 202, 203, 204] : List Nat).map (fun creditorDemandOmissionNationwideDailyNewspaperNoticeCount => creditorDemandOmissionNationwideDailyNewspaperNoticeCount))
    (fun creditorDemandOmissionNationwideDailyNewspaperNoticeCount => (KR.Act_010513.Art_203.decree233NewspaperNoticeAtLeastTwice creditorDemandOmissionNationwideDailyNewspaperNoticeCount, KR.Act_010513.Art_203.Alt.decree233NewspaperNoticeAtLeastTwice creditorDemandOmissionNationwideDailyNewspaperNoticeCount))
    (fun creditorDemandOmissionNationwideDailyNewspaperNoticeCount => String.intercalate ", " [s!"creditorDemandOmissionNationwideDailyNewspaperNoticeCount={creditorDemandOmissionNationwideDailyNewspaperNoticeCount}"]) false

#eval emitReport cmp_decree233NewspaperNoticeAtLeastTwice

def cmp_decree233OmissionMethodFollowed : Report :=
  compareRows (α := DecreeOmissionNoticeFacts × Nat) "decree233OmissionMethodFollowed"
    (allDecreeOmissionNoticeFacts.flatMap (fun f => ([0, 1, 2, 3, 4, 5, 202, 203, 204] : List Nat).map (fun creditorDemandOmissionNationwideDailyNewspaperNoticeCount => (f, creditorDemandOmissionNationwideDailyNewspaperNoticeCount))))
    (fun (f, creditorDemandOmissionNationwideDailyNewspaperNoticeCount) => (KR.Act_010513.Art_203.decree233OmissionMethodFollowed f creditorDemandOmissionNationwideDailyNewspaperNoticeCount, KR.Act_010513.Art_203.Alt.decree233OmissionMethodFollowed f creditorDemandOmissionNationwideDailyNewspaperNoticeCount))
    (fun (f, creditorDemandOmissionNationwideDailyNewspaperNoticeCount) => String.intercalate ", " [("f={" ++ renderDecreeOmissionNoticeFacts f ++ "}"), s!"creditorDemandOmissionNationwideDailyNewspaperNoticeCount={creditorDemandOmissionNationwideDailyNewspaperNoticeCount}"]) false

#eval emitReport cmp_decree233OmissionMethodFollowed

def cmp_decree233OmissionNoticeDutySatisfied : Report :=
  compareRows (α := DecreeOmissionNoticeFacts × Nat) "decree233OmissionNoticeDutySatisfied"
    (allDecreeOmissionNoticeFacts.flatMap (fun f => ([0, 1, 2, 3, 4, 5, 202, 203, 204] : List Nat).map (fun creditorDemandOmissionNationwideDailyNewspaperNoticeCount => (f, creditorDemandOmissionNationwideDailyNewspaperNoticeCount))))
    (fun (f, creditorDemandOmissionNationwideDailyNewspaperNoticeCount) => (KR.Act_010513.Art_203.decree233OmissionNoticeDutySatisfied f creditorDemandOmissionNationwideDailyNewspaperNoticeCount, KR.Act_010513.Art_203.Alt.decree233OmissionNoticeDutySatisfied f creditorDemandOmissionNationwideDailyNewspaperNoticeCount))
    (fun (f, creditorDemandOmissionNationwideDailyNewspaperNoticeCount) => String.intercalate ", " [("f={" ++ renderDecreeOmissionNoticeFacts f ++ "}"), s!"creditorDemandOmissionNationwideDailyNewspaperNoticeCount={creditorDemandOmissionNationwideDailyNewspaperNoticeCount}"]) false

#eval emitReport cmp_decree233OmissionNoticeDutySatisfied

def cmp_decree233OmissionProhibitedCase : Report :=
  compareRows (α := OmissionProhibitedCaseFacts) "decree233OmissionProhibitedCase"
    (allOmissionProhibitedCaseFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_203.decree233OmissionProhibitedCase f, KR.Act_010513.Art_203.Alt.decree233OmissionProhibitedCase f))
    (fun f => String.intercalate ", " [("f={" ++ renderOmissionProhibitedCaseFacts f ++ "}")]) true

#eval emitReport cmp_decree233OmissionProhibitedCase

def cmp_creditorDemandOmissionPermitted : Report :=
  compareRows (α := CreditorDemandOmissionFacts × DecreeOmissionNoticeFacts × Nat × OmissionProhibitedCaseFacts) "creditorDemandOmissionPermitted"
    (allCreditorDemandOmissionFacts.flatMap (fun o => allDecreeOmissionNoticeFacts.flatMap (fun m => ([0, 1, 2, 3, 4, 5, 202, 203, 204] : List Nat).flatMap (fun creditorDemandOmissionNationwideDailyNewspaperNoticeCount => allOmissionProhibitedCaseFacts.map (fun p => (o, m, creditorDemandOmissionNationwideDailyNewspaperNoticeCount, p))))))
    (fun (o, m, creditorDemandOmissionNationwideDailyNewspaperNoticeCount, p) => (KR.Act_010513.Art_203.creditorDemandOmissionPermitted o m creditorDemandOmissionNationwideDailyNewspaperNoticeCount p, KR.Act_010513.Art_203.Alt.creditorDemandOmissionPermitted o m creditorDemandOmissionNationwideDailyNewspaperNoticeCount p))
    (fun (o, m, creditorDemandOmissionNationwideDailyNewspaperNoticeCount, p) => String.intercalate ", " [("o={" ++ renderCreditorDemandOmissionFacts o ++ "}"), ("m={" ++ renderDecreeOmissionNoticeFacts m ++ "}"), s!"creditorDemandOmissionNationwideDailyNewspaperNoticeCount={creditorDemandOmissionNationwideDailyNewspaperNoticeCount}", ("p={" ++ renderOmissionProhibitedCaseFacts p ++ "}")]) false

#eval emitReport cmp_creditorDemandOmissionPermitted

def cmp_omissionProhibitionSatisfied : Report :=
  compareRows (α := CreditorDemandOmissionFacts × OmissionProhibitedCaseFacts) "omissionProhibitionSatisfied"
    (allCreditorDemandOmissionFacts.flatMap (fun o => allOmissionProhibitedCaseFacts.map (fun p => (o, p))))
    (fun (o, p) => (KR.Act_010513.Art_203.omissionProhibitionSatisfied o p, KR.Act_010513.Art_203.Alt.omissionProhibitionSatisfied o p))
    (fun (o, p) => String.intercalate ", " [("o={" ++ renderCreditorDemandOmissionFacts o ++ "}"), ("p={" ++ renderOmissionProhibitedCaseFacts p ++ "}")]) true

#eval emitReport cmp_omissionProhibitionSatisfied

def cmp_creditorDemandDutySatisfied : Report :=
  compareRows (α := CreditorClaimDemandFacts × Nat × CreditorDemandOmissionFacts × DecreeOmissionNoticeFacts × Nat × OmissionProhibitedCaseFacts) "creditorDemandDutySatisfied"
    ((sampleBits 14).flatMap (fun row => ([0, 1, 2, 3, 4] : List Nat).flatMap (fun investmentCompanyCreditorClaimFilingDemandPublicNoticeCount => ([0, 1, 2, 3, 4] : List Nat).map (fun creditorDemandOmissionNationwideDailyNewspaperNoticeCount => (fromBitsCreditorClaimDemandFacts (row.drop 0), investmentCompanyCreditorClaimFilingDemandPublicNoticeCount, fromBitsCreditorDemandOmissionFacts (row.drop 5), fromBitsDecreeOmissionNoticeFacts (row.drop 7), creditorDemandOmissionNationwideDailyNewspaperNoticeCount, fromBitsOmissionProhibitedCaseFacts (row.drop 11))))))
    (fun (f, investmentCompanyCreditorClaimFilingDemandPublicNoticeCount, o, m, creditorDemandOmissionNationwideDailyNewspaperNoticeCount, p) => (KR.Act_010513.Art_203.creditorDemandDutySatisfied f investmentCompanyCreditorClaimFilingDemandPublicNoticeCount o m creditorDemandOmissionNationwideDailyNewspaperNoticeCount p, KR.Act_010513.Art_203.Alt.creditorDemandDutySatisfied f investmentCompanyCreditorClaimFilingDemandPublicNoticeCount o m creditorDemandOmissionNationwideDailyNewspaperNoticeCount p))
    (fun (f, investmentCompanyCreditorClaimFilingDemandPublicNoticeCount, o, m, creditorDemandOmissionNationwideDailyNewspaperNoticeCount, p) => String.intercalate ", " [("f={" ++ renderCreditorClaimDemandFacts f ++ "}"), s!"investmentCompanyCreditorClaimFilingDemandPublicNoticeCount={investmentCompanyCreditorClaimFilingDemandPublicNoticeCount}", ("o={" ++ renderCreditorDemandOmissionFacts o ++ "}"), ("m={" ++ renderDecreeOmissionNoticeFacts m ++ "}"), s!"creditorDemandOmissionNationwideDailyNewspaperNoticeCount={creditorDemandOmissionNationwideDailyNewspaperNoticeCount}", ("p={" ++ renderOmissionProhibitedCaseFacts p ++ "}")]) false

#eval emitReport cmp_creditorDemandDutySatisfied

def cmp_finalSettlementReportDutySatisfied : Report :=
  compareRows (α := LiquidatorFinalSettlementReportFacts) "finalSettlementReportDutySatisfied"
    (allLiquidatorFinalSettlementReportFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_203.finalSettlementReportDutySatisfied f, KR.Act_010513.Art_203.Alt.finalSettlementReportDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderLiquidatorFinalSettlementReportFacts f ++ "}")]) true

#eval emitReport cmp_finalSettlementReportDutySatisfied

def cmp_remunerationReceiptPermitted : Report :=
  compareRows (α := RemunerationFacts) "remunerationReceiptPermitted"
    (allRemunerationFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_203.remunerationReceiptPermitted f, KR.Act_010513.Art_203.Alt.remunerationReceiptPermitted f))
    (fun f => String.intercalate ", " [("f={" ++ renderRemunerationFacts f ++ "}")]) true

#eval emitReport cmp_remunerationReceiptPermitted

def cmp_approvedInventoryKeepingDutySatisfied : Report :=
  compareRows (α := LiquidatorApprovedInventoryKeepingFacts) "approvedInventoryKeepingDutySatisfied"
    (allLiquidatorApprovedInventoryKeepingFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_203.approvedInventoryKeepingDutySatisfied f, KR.Act_010513.Art_203.Alt.approvedInventoryKeepingDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderLiquidatorApprovedInventoryKeepingFacts f ++ "}")]) true

#eval emitReport cmp_approvedInventoryKeepingDutySatisfied

#eval emitTotal [cmp_rule21SubmissionWithinFifteenDays,
  cmp_inventoryAndBalanceSheetDutySatisfied,
  cmp_liquidationSupervisorReportRequired,
  cmp_liquidationSupervisorReportDutySatisfied,
  cmp_claimFilingDemandNoticeAtLeastTwice,
  cmp_creditorClaimDemandSatisfied,
  cmp_decree233NewspaperNoticeAtLeastTwice,
  cmp_decree233OmissionMethodFollowed,
  cmp_decree233OmissionNoticeDutySatisfied,
  cmp_decree233OmissionProhibitedCase,
  cmp_creditorDemandOmissionPermitted,
  cmp_omissionProhibitionSatisfied,
  cmp_creditorDemandDutySatisfied,
  cmp_finalSettlementReportDutySatisfied,
  cmp_remunerationReceiptPermitted,
  cmp_approvedInventoryKeepingDutySatisfied]

end KR.Act_010513.Art_203.Cmp
