import LawSlice.KR.Act_010513.Art_193
import LawSlice.KR.Act_010513.Alt.Art_193

namespace KR.Act_010513.Art_193.Cmp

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

def fromBitsMergerMethodFacts (row : List Bool) : MergerMethodFacts :=
  ⟨row[0]!, row[1]!⟩

def allMergerMethodFacts : List MergerMethodFacts :=
  (allBits 2).map fromBitsMergerMethodFacts

def renderMergerMethodFacts (x : MergerMethodFacts) : String :=
  String.intercalate ", " [s!"managerEstablishedInvestmentTrust={x.managerEstablishedInvestmentTrust}",
    s!"mergesInvestmentTrustByAbsorbingAnotherInvestmentTrustManagedByThatManager={x.mergesInvestmentTrustByAbsorbingAnotherInvestmentTrustManagedByThatManager}"]

def fromBitsDecreeMergerTerms (row : List Bool) : DecreeMergerTerms :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!, row[7]!, row[8]!⟩

def allDecreeMergerTerms : List DecreeMergerTerms :=
  (allBits 9).map fromBitsDecreeMergerTerms

def renderDecreeMergerTerms (x : DecreeMergerTerms) : String :=
  String.intercalate ", " [s!"distributesProfitsDueToInvestmentTrustMerger={x.distributesProfitsDueToInvestmentTrustMerger}",
    s!"includesProfitDistributionLimit={x.includesProfitDistributionLimit}",
    s!"changesInvestmentTrustContractPeriodOrAccountingPeriodDueToMerger={x.changesInvestmentTrustContractPeriodOrAccountingPeriodDueToMerger}",
    s!"includesThosePeriodChanges={x.includesThosePeriodChanges}",
    s!"changesRemunerationOrRedemptionFeesEtc={x.changesRemunerationOrRedemptionFeesEtc}",
    s!"includesThoseRemunerationOrFeeChanges={x.includesThoseRemunerationOrFeeChanges}",
    s!"includesValuationOfInvestmentTrustPropertyForCalculatingBeneficiarySecurityMergerPrice={x.includesValuationOfInvestmentTrustPropertyForCalculatingBeneficiarySecurityMergerPrice}",
    s!"issuesBeneficiarySecuritiesDueToMerger={x.issuesBeneficiarySecuritiesDueToMerger}",
    s!"includesTreatmentOfFractionBelowOneUnit={x.includesTreatmentOfFractionBelowOneUnit}"]

def fromBitsActMergerTerms (row : List Bool) : ActMergerTerms :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!, row[7]!⟩

def allActMergerTerms : List ActMergerTerms :=
  (allBits 8).map fromBitsActMergerTerms

def renderActMergerTerms (x : ActMergerTerms) : String :=
  String.intercalate ", " [s!"includesIncreasedTrustPrincipalValueAndBeneficiarySecurityUnitsOfSurvivingTrustDueToMerger={x.includesIncreasedTrustPrincipalValueAndBeneficiarySecurityUnitsOfSurvivingTrustDueToMerger}",
    s!"includesAllocationOfBeneficiarySecuritiesIssuedToBeneficiariesOfExtinguishedTrustDueToMerger={x.includesAllocationOfBeneficiarySecuritiesIssuedToBeneficiariesOfExtinguishedTrustDueToMerger}",
    s!"paysCashToBeneficiariesOfExtinguishedTrustDueToMerger={x.paysCashToBeneficiariesOfExtinguishedTrustDueToMerger}",
    s!"includesDetailsOfThatCashPayment={x.includesDetailsOfThatCashPayment}",
    s!"includesMeetingDateOfEachMergingInvestmentTrustBeneficiaryMeeting={x.includesMeetingDateOfEachMergingInvestmentTrustBeneficiaryMeeting}",
    s!"includesMergerDate={x.includesMergerDate}",
    s!"changesTrustContractOfSurvivingTrustDueToMerger={x.changesTrustContractOfSurvivingTrustDueToMerger}",
    s!"includesThoseTrustContractChanges={x.includesThoseTrustContractChanges}"]

def fromBitsSmallMergerFacts (row : List Bool) : SmallMergerFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!⟩

def allSmallMergerFacts : List SmallMergerFacts :=
  (allBits 7).map fromBitsSmallMergerFacts

def renderSmallMergerFacts (x : SmallMergerFacts) : String :=
  String.intercalate ", " [s!"managerEstablishedInvestmentTrust={x.managerEstablishedInvestmentTrust}",
    s!"atLeastOneMergingInvestmentTrustMeets223Item3Or4={x.atLeastOneMergingInvestmentTrustMeets223Item3Or4}",
    s!"sameFundTypeUnderAct229BetweenMergingInvestmentTrusts={x.sameFundTypeUnderAct229BetweenMergingInvestmentTrusts}",
    s!"similarInvestmentTargetAssetsEtcUnderFundRulesBetweenMergingInvestmentTrusts={x.similarInvestmentTargetAssetsEtcUnderFundRulesBetweenMergingInvestmentTrusts}",
    s!"atLeastOneMergingInvestmentTrustMeetsNeither223Item3Nor4={x.atLeastOneMergingInvestmentTrustMeetsNeither223Item3Nor4}",
    s!"obtainedFscConfirmationBeforeMergerOnMergerRatioAdequacy={x.obtainedFscConfirmationBeforeMergerOnMergerRatioAdequacy}",
    s!"obtainedFscConfirmationBeforeMergerOnOtherFscNotifiedMatters={x.obtainedFscConfirmationBeforeMergerOnOtherFscNotifiedMatters}"]

def fromBitsMergerPlanProcedureFacts (row : List Bool) : MergerPlanProcedureFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allMergerPlanProcedureFacts : List MergerPlanProcedureFacts :=
  (allBits 4).map fromBitsMergerPlanProcedureFacts

def renderMergerPlanProcedureFacts (x : MergerPlanProcedureFacts) : String :=
  String.intercalate ", " [s!"managerEstablishedInvestmentTrust={x.managerEstablishedInvestmentTrust}",
    s!"intendsToMergeInvestmentTrustUnderParagraph1={x.intendsToMergeInvestmentTrustUnderParagraph1}",
    s!"preparedMergerPlanStatingRequiredMatters={x.preparedMergerPlanStatingRequiredMatters}",
    s!"obtainedResolutionOfEachMergingInvestmentTrustBeneficiaryMeeting={x.obtainedResolutionOfEachMergingInvestmentTrustBeneficiaryMeeting}"]

def fromBitsMergerDocumentFacts (row : List Bool) : MergerDocumentFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!⟩

def allMergerDocumentFacts : List MergerDocumentFacts :=
  (allBits 6).map fromBitsMergerDocumentFacts

def renderMergerDocumentFacts (x : MergerDocumentFacts) : String :=
  String.intercalate ", " [s!"managerEstablishedInvestmentTrust={x.managerEstablishedInvestmentTrust}",
    s!"keptThroughoutTwoWeeksBeforeBeneficiaryMeetingUntilSixMonthsAfterMerger={x.keptThroughoutTwoWeeksBeforeBeneficiaryMeetingUntilSixMonthsAfterMerger}",
    s!"keptAtHeadOfficeAndOfficesOfInvestmentTraderOrBroker={x.keptAtHeadOfficeAndOfficesOfInvestmentTraderOrBroker}",
    s!"keptFinalSettlementDocumentsOfEachMergingInvestmentTrust={x.keptFinalSettlementDocumentsOfEachMergingInvestmentTrust}",
    s!"keptWrittenAllocationDetailsAndReasonsOfBeneficiaryCertificatesIssuedToBeneficiariesOfExtinguishedTrustDueToMerger={x.keptWrittenAllocationDetailsAndReasonsOfBeneficiaryCertificatesIssuedToBeneficiariesOfExtinguishedTrustDueToMerger}",
    s!"keptMergerPlan={x.keptMergerPlan}"]

def fromBitsMergerDocumentAccessFacts (row : List Bool) : MergerDocumentAccessFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!⟩

def allMergerDocumentAccessFacts : List MergerDocumentAccessFacts :=
  (allBits 5).map fromBitsMergerDocumentAccessFacts

def renderMergerDocumentAccessFacts (x : MergerDocumentAccessFacts) : String :=
  String.intercalate ", " [s!"beneficiaryOfThatInvestmentTrust={x.beneficiaryOfThatInvestmentTrust}",
    s!"creditorOfThatInvestmentTrust={x.creditorOfThatInvestmentTrust}",
    s!"duringBusinessHours={x.duringBusinessHours}",
    s!"requestsInspectionOfThoseDocuments={x.requestsInspectionOfThoseDocuments}",
    s!"requestsCopyOrExtractOfThoseDocuments={x.requestsCopyOrExtractOfThoseDocuments}"]

def fromBitsMergerReportFacts (row : List Bool) : MergerReportFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!⟩

def allMergerReportFacts : List MergerReportFacts :=
  (allBits 5).map fromBitsMergerReportFacts

def renderMergerReportFacts (x : MergerReportFacts) : String :=
  String.intercalate ", " [s!"managerEstablishedInvestmentTrust={x.managerEstablishedInvestmentTrust}",
    s!"mergedInvestmentTrustUnderParagraph1={x.mergedInvestmentTrustUnderParagraph1}",
    s!"reportedThatMergerToFscWithoutDelay={x.reportedThatMergerToFscWithoutDelay}",
    s!"beneficiarySecuritiesOfMergingInvestmentTrustListedOnSecuritiesMarket={x.beneficiarySecuritiesOfMergingInvestmentTrustListedOnSecuritiesMarket}",
    s!"reportedThatMergerAlsoToExchange={x.reportedThatMergerAlsoToExchange}"]

def fromBitsMergerEffectFacts (row : List Bool) : MergerEffectFacts :=
  ⟨row[0]!⟩

def allMergerEffectFacts : List MergerEffectFacts :=
  (allBits 1).map fromBitsMergerEffectFacts

def renderMergerEffectFacts (x : MergerEffectFacts) : String :=
  String.intercalate ", " [s!"managerOfSurvivingInvestmentTrustReportedToFscUnderParagraph5={x.managerOfSurvivingInvestmentTrustReportedToFscUnderParagraph5}"]

def fromBitsMergerSuccessionFacts (row : List Bool) : MergerSuccessionFacts :=
  ⟨row[0]!, row[1]!⟩

def allMergerSuccessionFacts : List MergerSuccessionFacts :=
  (allBits 2).map fromBitsMergerSuccessionFacts

def renderMergerSuccessionFacts (x : MergerSuccessionFacts) : String :=
  String.intercalate ", " [s!"investmentTrustSurvivesAfterMerger={x.investmentTrustSurvivesAfterMerger}",
    s!"rightsAndDutiesBelongToInvestmentTrustExtinguishedDueToMerger={x.rightsAndDutiesBelongToInvestmentTrustExtinguishedDueToMerger}"]

def fromBitsSpecialMergerNoticeFacts (row : List Bool) : SpecialMergerNoticeFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!⟩

def allSpecialMergerNoticeFacts : List SpecialMergerNoticeFacts :=
  (allBits 7).map fromBitsSpecialMergerNoticeFacts

def renderSpecialMergerNoticeFacts (x : SpecialMergerNoticeFacts) : String :=
  String.intercalate ", " [s!"managerMergesInvestmentTrustUnder193_2Proviso={x.managerMergesInvestmentTrustUnder193_2Proviso}",
    s!"gaveWrittenNoticeToBeneficiaryAtLeastTwentyDaysBeforeMerger={x.gaveWrittenNoticeToBeneficiaryAtLeastTwentyDaysBeforeMerger}",
    s!"beneficiaryOwnsAtMostOneHundredthOfTotalIssuedBeneficiarySecurityUnits={x.beneficiaryOwnsAtMostOneHundredthOfTotalIssuedBeneficiarySecurityUnits}",
    s!"publishedRequiredMattersUnderAct89_2MethodsTwentyDaysBeforeMerger={x.publishedRequiredMattersUnderAct89_2MethodsTwentyDaysBeforeMerger}",
    s!"includesBeneficiarySecurityPurchaseClaimRightUnderAct191_1_2={x.includesBeneficiarySecurityPurchaseClaimRightUnderAct191_1_2}",
    s!"managerNotifiesBeneficiaryUnderDecree225_2_2={x.managerNotifiesBeneficiaryUnderDecree225_2_2}",
    s!"entrustedThatNotificationWorkToElectronicRegistrationInstitution={x.entrustedThatNotificationWorkToElectronicRegistrationInstitution}"]

def sampleMergerValuationFacts (numbers : List Int) : List MergerValuationFacts :=
  numbers.flatMap (fun totalAssetsOnBalanceSheetOfDayBeforeInvestmentTrustMerger => numbers.flatMap (fun totalLiabilitiesOnBalanceSheetOfDayBeforeInvestmentTrustMerger => numbers.map (fun basisUsedToCalculateBeneficiarySecurityMergerPrice => ⟨totalAssetsOnBalanceSheetOfDayBeforeInvestmentTrustMerger, totalLiabilitiesOnBalanceSheetOfDayBeforeInvestmentTrustMerger, basisUsedToCalculateBeneficiarySecurityMergerPrice⟩)))

def renderMergerValuationFacts (x : MergerValuationFacts) : String :=
  String.intercalate ", " [s!"totalAssetsOnBalanceSheetOfDayBeforeInvestmentTrustMerger={x.totalAssetsOnBalanceSheetOfDayBeforeInvestmentTrustMerger}",
    s!"totalLiabilitiesOnBalanceSheetOfDayBeforeInvestmentTrustMerger={x.totalLiabilitiesOnBalanceSheetOfDayBeforeInvestmentTrustMerger}",
    s!"basisUsedToCalculateBeneficiarySecurityMergerPrice={x.basisUsedToCalculateBeneficiarySecurityMergerPrice}"]

def fromBitsMeetingSummonsFacts (row : List Bool) : MeetingSummonsFacts :=
  ⟨row[0]!⟩

def allMeetingSummonsFacts : List MeetingSummonsFacts :=
  (allBits 1).map fromBitsMeetingSummonsFacts

def renderMeetingSummonsFacts (x : MeetingSummonsFacts) : String :=
  String.intercalate ", " [s!"beneficiaryMeetingSummonsStatesMainContentsOfMergerPlan={x.beneficiaryMeetingSummonsStatesMainContentsOfMergerPlan}"]

def fromBitsMergerApprovalNoticeFacts (row : List Bool) : MergerApprovalNoticeFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allMergerApprovalNoticeFacts : List MergerApprovalNoticeFacts :=
  (allBits 4).map fromBitsMergerApprovalNoticeFacts

def renderMergerApprovalNoticeFacts (x : MergerApprovalNoticeFacts) : String :=
  String.intercalate ", " [s!"managerObtainedBeneficiaryMeetingApprovalOfAct193_2Items1Through6AndDecree226_1Items={x.managerObtainedBeneficiaryMeetingApprovalOfAct193_2Items1Through6AndDecree226_1Items}",
    s!"notifiedBeneficiariesOfApprovedContentsWithoutDelay={x.notifiedBeneficiariesOfApprovedContentsWithoutDelay}",
    s!"managerNotifiesBeneficiariesUnderDecree226_4={x.managerNotifiesBeneficiariesUnderDecree226_4}",
    s!"entrustedThatNotificationWorkToElectronicRegistrationInstitution={x.entrustedThatNotificationWorkToElectronicRegistrationInstitution}"]

def cmp_mergerMethodPermitted : Report :=
  compareRows (α := MergerMethodFacts) "mergerMethodPermitted"
    (allMergerMethodFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_193.mergerMethodPermitted f, KR.Act_010513.Art_193.Alt.mergerMethodPermitted f))
    (fun f => String.intercalate ", " [("f={" ++ renderMergerMethodFacts f ++ "}")]) true

#eval emitReport cmp_mergerMethodPermitted

def cmp_decreeMergerTermsSatisfied : Report :=
  compareRows (α := DecreeMergerTerms) "decreeMergerTermsSatisfied"
    (allDecreeMergerTerms.map (fun f => f))
    (fun f => (KR.Act_010513.Art_193.decreeMergerTermsSatisfied f, KR.Act_010513.Art_193.Alt.decreeMergerTermsSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderDecreeMergerTerms f ++ "}")]) true

#eval emitReport cmp_decreeMergerTermsSatisfied

def cmp_mergerTermsExcludingMeetingDateSatisfied : Report :=
  compareRows (α := ActMergerTerms × DecreeMergerTerms) "mergerTermsExcludingMeetingDateSatisfied"
    ((sampleBits 17).map (fun row => (fromBitsActMergerTerms (row.drop 0), fromBitsDecreeMergerTerms (row.drop 8))))
    (fun (f, d) => (KR.Act_010513.Art_193.mergerTermsExcludingMeetingDateSatisfied f d, KR.Act_010513.Art_193.Alt.mergerTermsExcludingMeetingDateSatisfied f d))
    (fun (f, d) => String.intercalate ", " [("f={" ++ renderActMergerTerms f ++ "}"), ("d={" ++ renderDecreeMergerTerms d ++ "}")]) false

#eval emitReport cmp_mergerTermsExcludingMeetingDateSatisfied

def cmp_mergerPlanTermsSatisfied : Report :=
  compareRows (α := ActMergerTerms × DecreeMergerTerms) "mergerPlanTermsSatisfied"
    ((sampleBits 17).map (fun row => (fromBitsActMergerTerms (row.drop 0), fromBitsDecreeMergerTerms (row.drop 8))))
    (fun (f, d) => (KR.Act_010513.Art_193.mergerPlanTermsSatisfied f d, KR.Act_010513.Art_193.Alt.mergerPlanTermsSatisfied f d))
    (fun (f, d) => String.intercalate ", " [("f={" ++ renderActMergerTerms f ++ "}"), ("d={" ++ renderDecreeMergerTerms d ++ "}")]) false

#eval emitReport cmp_mergerPlanTermsSatisfied

def cmp_decreeSmallMergerExemptionGround : Report :=
  compareRows (α := SmallMergerFacts) "decreeSmallMergerExemptionGround"
    (allSmallMergerFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_193.decreeSmallMergerExemptionGround f, KR.Act_010513.Art_193.Alt.decreeSmallMergerExemptionGround f))
    (fun f => String.intercalate ", " [("f={" ++ renderSmallMergerFacts f ++ "}")]) true

#eval emitReport cmp_decreeSmallMergerExemptionGround

def cmp_decreeSmallMergerConfirmationSatisfied : Report :=
  compareRows (α := SmallMergerFacts) "decreeSmallMergerConfirmationSatisfied"
    (allSmallMergerFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_193.decreeSmallMergerConfirmationSatisfied f, KR.Act_010513.Art_193.Alt.decreeSmallMergerConfirmationSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderSmallMergerFacts f ++ "}")]) true

#eval emitReport cmp_decreeSmallMergerConfirmationSatisfied

def cmp_smallMergerExemptionRequirements : Report :=
  compareRows (α := SmallMergerFacts) "smallMergerExemptionRequirements"
    (allSmallMergerFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_193.smallMergerExemptionRequirements f, KR.Act_010513.Art_193.Alt.smallMergerExemptionRequirements f))
    (fun f => String.intercalate ", " [("f={" ++ renderSmallMergerFacts f ++ "}")]) true

#eval emitReport cmp_smallMergerExemptionRequirements

def cmp_mergerPlanAndMeetingDutySatisfied : Report :=
  compareRows (α := MergerPlanProcedureFacts × ActMergerTerms × DecreeMergerTerms × SmallMergerFacts) "mergerPlanAndMeetingDutySatisfied"
    ((sampleBits 28).map (fun row => (fromBitsMergerPlanProcedureFacts (row.drop 0), fromBitsActMergerTerms (row.drop 4), fromBitsDecreeMergerTerms (row.drop 12), fromBitsSmallMergerFacts (row.drop 21))))
    (fun (f, a, d, s) => (KR.Act_010513.Art_193.mergerPlanAndMeetingDutySatisfied f a d s, KR.Act_010513.Art_193.Alt.mergerPlanAndMeetingDutySatisfied f a d s))
    (fun (f, a, d, s) => String.intercalate ", " [("f={" ++ renderMergerPlanProcedureFacts f ++ "}"), ("a={" ++ renderActMergerTerms a ++ "}"), ("d={" ++ renderDecreeMergerTerms d ++ "}"), ("s={" ++ renderSmallMergerFacts s ++ "}")]) false

#eval emitReport cmp_mergerPlanAndMeetingDutySatisfied

def cmp_documentRetentionPeriodSatisfied : Report :=
  compareRows (α := Nat × Nat) "documentRetentionPeriodSatisfied"
    (([0, 1, 2, 3, 5, 6, 7] : List Nat).flatMap (fun calendarWeeksBeforeBeneficiaryMeetingDate => ([0, 1, 2, 3, 5, 6, 7] : List Nat).map (fun calendarMonthsAfterMerger => (calendarWeeksBeforeBeneficiaryMeetingDate, calendarMonthsAfterMerger))))
    (fun (calendarWeeksBeforeBeneficiaryMeetingDate, calendarMonthsAfterMerger) => (KR.Act_010513.Art_193.documentRetentionPeriodSatisfied calendarWeeksBeforeBeneficiaryMeetingDate calendarMonthsAfterMerger, KR.Act_010513.Art_193.Alt.documentRetentionPeriodSatisfied calendarWeeksBeforeBeneficiaryMeetingDate calendarMonthsAfterMerger))
    (fun (calendarWeeksBeforeBeneficiaryMeetingDate, calendarMonthsAfterMerger) => String.intercalate ", " [s!"calendarWeeksBeforeBeneficiaryMeetingDate={calendarWeeksBeforeBeneficiaryMeetingDate}", s!"calendarMonthsAfterMerger={calendarMonthsAfterMerger}"]) false

#eval emitReport cmp_documentRetentionPeriodSatisfied

def cmp_mergerDocumentKeepingDutySatisfied : Report :=
  compareRows (α := MergerDocumentFacts) "mergerDocumentKeepingDutySatisfied"
    (allMergerDocumentFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_193.mergerDocumentKeepingDutySatisfied f, KR.Act_010513.Art_193.Alt.mergerDocumentKeepingDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderMergerDocumentFacts f ++ "}")]) true

#eval emitReport cmp_mergerDocumentKeepingDutySatisfied

def cmp_mergerDocumentInspectionPermitted : Report :=
  compareRows (α := MergerDocumentAccessFacts) "mergerDocumentInspectionPermitted"
    (allMergerDocumentAccessFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_193.mergerDocumentInspectionPermitted f, KR.Act_010513.Art_193.Alt.mergerDocumentInspectionPermitted f))
    (fun f => String.intercalate ", " [("f={" ++ renderMergerDocumentAccessFacts f ++ "}")]) true

#eval emitReport cmp_mergerDocumentInspectionPermitted

def cmp_mergerDocumentCopyOrExtractRequestPermitted : Report :=
  compareRows (α := MergerDocumentAccessFacts) "mergerDocumentCopyOrExtractRequestPermitted"
    (allMergerDocumentAccessFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_193.mergerDocumentCopyOrExtractRequestPermitted f, KR.Act_010513.Art_193.Alt.mergerDocumentCopyOrExtractRequestPermitted f))
    (fun f => String.intercalate ", " [("f={" ++ renderMergerDocumentAccessFacts f ++ "}")]) true

#eval emitReport cmp_mergerDocumentCopyOrExtractRequestPermitted

def cmp_mergerReportDutySatisfied : Report :=
  compareRows (α := MergerReportFacts) "mergerReportDutySatisfied"
    (allMergerReportFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_193.mergerReportDutySatisfied f, KR.Act_010513.Art_193.Alt.mergerReportDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderMergerReportFacts f ++ "}")]) true

#eval emitReport cmp_mergerReportDutySatisfied

def cmp_mergerEffective : Report :=
  compareRows (α := MergerEffectFacts) "mergerEffective"
    (allMergerEffectFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_193.mergerEffective f, KR.Act_010513.Art_193.Alt.mergerEffective f))
    (fun f => String.intercalate ", " [("f={" ++ renderMergerEffectFacts f ++ "}")]) true

#eval emitReport cmp_mergerEffective

def cmp_extinguishedInvestmentTrustDeemedTerminated : Report :=
  compareRows (α := MergerEffectFacts) "extinguishedInvestmentTrustDeemedTerminated"
    (allMergerEffectFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_193.extinguishedInvestmentTrustDeemedTerminated f, KR.Act_010513.Art_193.Alt.extinguishedInvestmentTrustDeemedTerminated f))
    (fun f => String.intercalate ", " [("f={" ++ renderMergerEffectFacts f ++ "}")]) true

#eval emitReport cmp_extinguishedInvestmentTrustDeemedTerminated

def cmp_mergerSuccessionApplies : Report :=
  compareRows (α := MergerSuccessionFacts) "mergerSuccessionApplies"
    (allMergerSuccessionFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_193.mergerSuccessionApplies f, KR.Act_010513.Art_193.Alt.mergerSuccessionApplies f))
    (fun f => String.intercalate ", " [("f={" ++ renderMergerSuccessionFacts f ++ "}")]) true

#eval emitReport cmp_mergerSuccessionApplies

def cmp_writtenNoticeAtLeastTwentyDaysBeforeMerger : Report :=
  compareRows (α := Nat) "writtenNoticeAtLeastTwentyDaysBeforeMerger"
    (([0, 1, 2, 3, 9, 10, 11, 19, 20, 21, 22, 23, 24, 88, 89, 90, 99, 100, 101, 192, 193, 194, 2014, 2015, 2016] : List Nat).map (fun daysBeforeMergerDate => daysBeforeMergerDate))
    (fun daysBeforeMergerDate => (KR.Act_010513.Art_193.writtenNoticeAtLeastTwentyDaysBeforeMerger daysBeforeMergerDate, KR.Act_010513.Art_193.Alt.writtenNoticeAtLeastTwentyDaysBeforeMerger daysBeforeMergerDate))
    (fun daysBeforeMergerDate => String.intercalate ", " [s!"daysBeforeMergerDate={daysBeforeMergerDate}"]) false

#eval emitReport cmp_writtenNoticeAtLeastTwentyDaysBeforeMerger

def cmp_publicationTwentyDaysBeforeMerger : Report :=
  compareRows (α := Nat) "publicationTwentyDaysBeforeMerger"
    (([0, 1, 2, 3, 9, 10, 11, 19, 20, 21, 22, 23, 24, 88, 89, 90, 99, 100, 101, 192, 193, 194, 2014, 2015, 2016] : List Nat).map (fun daysBeforeMergerDate => daysBeforeMergerDate))
    (fun daysBeforeMergerDate => (KR.Act_010513.Art_193.publicationTwentyDaysBeforeMerger daysBeforeMergerDate, KR.Act_010513.Art_193.Alt.publicationTwentyDaysBeforeMerger daysBeforeMergerDate))
    (fun daysBeforeMergerDate => String.intercalate ", " [s!"daysBeforeMergerDate={daysBeforeMergerDate}"]) false

#eval emitReport cmp_publicationTwentyDaysBeforeMerger

def cmp_ownsAtMostOneHundredthOfIssuedUnits : Report :=
  compareRows (α := Nat × Nat) "ownsAtMostOneHundredthOfIssuedUnits"
    (([0, 1, 2, 3, 9, 10, 11, 19, 20, 21, 22, 23, 24, 88, 89, 90, 99, 100, 101, 192, 193, 194, 2014, 2015, 2016] : List Nat).flatMap (fun beneficiaryOwnedUnits => ([0, 1, 2, 3, 9, 10, 11, 19, 20, 21, 22, 23, 24, 88, 89, 90, 99, 100, 101, 192, 193, 194, 2014, 2015, 2016] : List Nat).map (fun totalIssuedBeneficiarySecurityUnits => (beneficiaryOwnedUnits, totalIssuedBeneficiarySecurityUnits))))
    (fun (beneficiaryOwnedUnits, totalIssuedBeneficiarySecurityUnits) => (KR.Act_010513.Art_193.ownsAtMostOneHundredthOfIssuedUnits beneficiaryOwnedUnits totalIssuedBeneficiarySecurityUnits, KR.Act_010513.Art_193.Alt.ownsAtMostOneHundredthOfIssuedUnits beneficiaryOwnedUnits totalIssuedBeneficiarySecurityUnits))
    (fun (beneficiaryOwnedUnits, totalIssuedBeneficiarySecurityUnits) => String.intercalate ", " [s!"beneficiaryOwnedUnits={beneficiaryOwnedUnits}", s!"totalIssuedBeneficiarySecurityUnits={totalIssuedBeneficiarySecurityUnits}"]) false

#eval emitReport cmp_ownsAtMostOneHundredthOfIssuedUnits

def cmp_decreeSpecialMergerNoticeContentsSatisfied : Report :=
  compareRows (α := SpecialMergerNoticeFacts × ActMergerTerms × DecreeMergerTerms) "decreeSpecialMergerNoticeContentsSatisfied"
    ((sampleBits 24).map (fun row => (fromBitsSpecialMergerNoticeFacts (row.drop 0), fromBitsActMergerTerms (row.drop 7), fromBitsDecreeMergerTerms (row.drop 15))))
    (fun (f, a, d) => (KR.Act_010513.Art_193.decreeSpecialMergerNoticeContentsSatisfied f a d, KR.Act_010513.Art_193.Alt.decreeSpecialMergerNoticeContentsSatisfied f a d))
    (fun (f, a, d) => String.intercalate ", " [("f={" ++ renderSpecialMergerNoticeFacts f ++ "}"), ("a={" ++ renderActMergerTerms a ++ "}"), ("d={" ++ renderDecreeMergerTerms d ++ "}")]) false

#eval emitReport cmp_decreeSpecialMergerNoticeContentsSatisfied

def cmp_decreeSpecialMergerNoticeDutySatisfied : Report :=
  compareRows (α := SpecialMergerNoticeFacts × ActMergerTerms × DecreeMergerTerms) "decreeSpecialMergerNoticeDutySatisfied"
    ((sampleBits 24).map (fun row => (fromBitsSpecialMergerNoticeFacts (row.drop 0), fromBitsActMergerTerms (row.drop 7), fromBitsDecreeMergerTerms (row.drop 15))))
    (fun (f, a, d) => (KR.Act_010513.Art_193.decreeSpecialMergerNoticeDutySatisfied f a d, KR.Act_010513.Art_193.Alt.decreeSpecialMergerNoticeDutySatisfied f a d))
    (fun (f, a, d) => String.intercalate ", " [("f={" ++ renderSpecialMergerNoticeFacts f ++ "}"), ("a={" ++ renderActMergerTerms a ++ "}"), ("d={" ++ renderDecreeMergerTerms d ++ "}")]) false

#eval emitReport cmp_decreeSpecialMergerNoticeDutySatisfied

def cmp_decreeSpecialMergerNoticeEntrustmentSatisfied : Report :=
  compareRows (α := SpecialMergerNoticeFacts) "decreeSpecialMergerNoticeEntrustmentSatisfied"
    (allSpecialMergerNoticeFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_193.decreeSpecialMergerNoticeEntrustmentSatisfied f, KR.Act_010513.Art_193.Alt.decreeSpecialMergerNoticeEntrustmentSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderSpecialMergerNoticeFacts f ++ "}")]) true

#eval emitReport cmp_decreeSpecialMergerNoticeEntrustmentSatisfied

def cmp_specialMergerNoticeProcedureSatisfied : Report :=
  compareRows (α := SpecialMergerNoticeFacts × ActMergerTerms × DecreeMergerTerms) "specialMergerNoticeProcedureSatisfied"
    ((sampleBits 24).map (fun row => (fromBitsSpecialMergerNoticeFacts (row.drop 0), fromBitsActMergerTerms (row.drop 7), fromBitsDecreeMergerTerms (row.drop 15))))
    (fun (f, a, d) => (KR.Act_010513.Art_193.specialMergerNoticeProcedureSatisfied f a d, KR.Act_010513.Art_193.Alt.specialMergerNoticeProcedureSatisfied f a d))
    (fun (f, a, d) => String.intercalate ", " [("f={" ++ renderSpecialMergerNoticeFacts f ++ "}"), ("a={" ++ renderActMergerTerms a ++ "}"), ("d={" ++ renderDecreeMergerTerms d ++ "}")]) false

#eval emitReport cmp_specialMergerNoticeProcedureSatisfied

def cmp_mergerPriceBasisSatisfied : Report :=
  compareRows (α := MergerValuationFacts) "mergerPriceBasisSatisfied"
    (sampleMergerValuationFacts [0, 7, 8, 9, 10, 11, 20, 21, 22, 192, 193, 194, 2020, 2021, 2022])
    (fun f => (KR.Act_010513.Art_193.mergerPriceBasisSatisfied f, KR.Act_010513.Art_193.Alt.mergerPriceBasisSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderMergerValuationFacts f ++ "}")]) false

#eval emitReport cmp_mergerPriceBasisSatisfied

def cmp_decreeMeetingSummonsSatisfied : Report :=
  compareRows (α := MeetingSummonsFacts) "decreeMeetingSummonsSatisfied"
    (allMeetingSummonsFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_193.decreeMeetingSummonsSatisfied f, KR.Act_010513.Art_193.Alt.decreeMeetingSummonsSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderMeetingSummonsFacts f ++ "}")]) true

#eval emitReport cmp_decreeMeetingSummonsSatisfied

def cmp_decreeApprovalNoticeSatisfied : Report :=
  compareRows (α := MergerApprovalNoticeFacts) "decreeApprovalNoticeSatisfied"
    (allMergerApprovalNoticeFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_193.decreeApprovalNoticeSatisfied f, KR.Act_010513.Art_193.Alt.decreeApprovalNoticeSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderMergerApprovalNoticeFacts f ++ "}")]) true

#eval emitReport cmp_decreeApprovalNoticeSatisfied

def cmp_decreeApprovalNoticeEntrustmentSatisfied : Report :=
  compareRows (α := MergerApprovalNoticeFacts) "decreeApprovalNoticeEntrustmentSatisfied"
    (allMergerApprovalNoticeFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_193.decreeApprovalNoticeEntrustmentSatisfied f, KR.Act_010513.Art_193.Alt.decreeApprovalNoticeEntrustmentSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderMergerApprovalNoticeFacts f ++ "}")]) true

#eval emitReport cmp_decreeApprovalNoticeEntrustmentSatisfied

def cmp_mergerApprovalNoticeProcedureSatisfied : Report :=
  compareRows (α := MergerApprovalNoticeFacts) "mergerApprovalNoticeProcedureSatisfied"
    (allMergerApprovalNoticeFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_193.mergerApprovalNoticeProcedureSatisfied f, KR.Act_010513.Art_193.Alt.mergerApprovalNoticeProcedureSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderMergerApprovalNoticeFacts f ++ "}")]) true

#eval emitReport cmp_mergerApprovalNoticeProcedureSatisfied

#eval emitTotal [cmp_mergerMethodPermitted,
  cmp_decreeMergerTermsSatisfied,
  cmp_mergerTermsExcludingMeetingDateSatisfied,
  cmp_mergerPlanTermsSatisfied,
  cmp_decreeSmallMergerExemptionGround,
  cmp_decreeSmallMergerConfirmationSatisfied,
  cmp_smallMergerExemptionRequirements,
  cmp_mergerPlanAndMeetingDutySatisfied,
  cmp_documentRetentionPeriodSatisfied,
  cmp_mergerDocumentKeepingDutySatisfied,
  cmp_mergerDocumentInspectionPermitted,
  cmp_mergerDocumentCopyOrExtractRequestPermitted,
  cmp_mergerReportDutySatisfied,
  cmp_mergerEffective,
  cmp_extinguishedInvestmentTrustDeemedTerminated,
  cmp_mergerSuccessionApplies,
  cmp_writtenNoticeAtLeastTwentyDaysBeforeMerger,
  cmp_publicationTwentyDaysBeforeMerger,
  cmp_ownsAtMostOneHundredthOfIssuedUnits,
  cmp_decreeSpecialMergerNoticeContentsSatisfied,
  cmp_decreeSpecialMergerNoticeDutySatisfied,
  cmp_decreeSpecialMergerNoticeEntrustmentSatisfied,
  cmp_specialMergerNoticeProcedureSatisfied,
  cmp_mergerPriceBasisSatisfied,
  cmp_decreeMeetingSummonsSatisfied,
  cmp_decreeApprovalNoticeSatisfied,
  cmp_decreeApprovalNoticeEntrustmentSatisfied,
  cmp_mergerApprovalNoticeProcedureSatisfied]

end KR.Act_010513.Art_193.Cmp
