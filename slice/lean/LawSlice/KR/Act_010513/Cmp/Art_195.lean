import LawSlice.KR.Act_010513.Art_195
import LawSlice.KR.Act_010513.Alt.Art_195

namespace KR.Act_010513.Art_195.Cmp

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

def fromBitsDecreeImportantMatterFacts (row : List Bool) : DecreeImportantMatterFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!, row[7]!, row[8]!, row[9]!, row[10]!⟩

def allDecreeImportantMatterFacts : List DecreeImportantMatterFacts :=
  (allBits 11).map fromBitsDecreeImportantMatterFacts

def renderDecreeImportantMatterFacts (x : DecreeImportantMatterFacts) : String :=
  String.intercalate ", " [s!"changesInvestmentCompanyTypeUnderAct229Classification={x.changesInvestmentCompanyTypeUnderAct229Classification}",
    s!"conversionToOtherTypeOfInvestmentCompanyPlannedFromIncorporation={x.conversionToOtherTypeOfInvestmentCompanyPlannedFromIncorporation}",
    s!"thatConversionContentStatedInArticles={x.thatConversionContentStatedInArticles}",
    s!"changesPrincipalInvestmentTargetAssets={x.changesPrincipalInvestmentTargetAssets}",
    s!"changesInvestmentLimitOnInvestmentTargetAssets={x.changesInvestmentLimitOnInvestmentTargetAssets}",
    s!"thatLimitChangeDueToInvestmentActUnderDecree80_1_3_2Chapeau={x.thatLimitChangeDueToInvestmentActUnderDecree80_1_3_2Chapeau}",
    s!"changesOpenEndCompanyUnderAct196_4ToFixedDurationNoRedemptionCompany={x.changesOpenEndCompanyUnderAct196_4ToFixedDurationNoRedemptionCompany}",
    s!"extendsRedemptionPaymentDate={x.extendsRedemptionPaymentDate}",
    s!"matterNotifiedByFsc={x.matterNotifiedByFsc}",
    s!"noRiskOfHarmingBeneficiaryProtectionAndStableOperationOfInvestmentCompanyProperty={x.noRiskOfHarmingBeneficiaryProtectionAndStableOperationOfInvestmentCompanyProperty}",
    s!"caseNotifiedByFsc={x.caseNotifiedByFsc}"]

def fromBitsShareholderMeetingMatterFacts (row : List Bool) : ShareholderMeetingMatterFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allShareholderMeetingMatterFacts : List ShareholderMeetingMatterFacts :=
  (allBits 4).map fromBitsShareholderMeetingMatterFacts

def renderShareholderMeetingMatterFacts (x : ShareholderMeetingMatterFacts) : String :=
  String.intercalate ", " [s!"raisesRemunerationAndOtherFeesReceivedByManagerTrusteeEtc={x.raisesRemunerationAndOtherFeesReceivedByManagerTrusteeEtc}",
    s!"changesManagerOrTrustee={x.changesManagerOrTrustee}",
    s!"articlesFixedCompanyDurationOrDissolutionGround={x.articlesFixedCompanyDurationOrDissolutionGround}",
    s!"changesThatDurationOrDissolutionGround={x.changesThatDurationOrDissolutionGround}"]

def fromBitsArticlesAmendmentFacts (row : List Bool) : ArticlesAmendmentFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allArticlesAmendmentFacts : List ArticlesAmendmentFacts :=
  (allBits 4).map fromBitsArticlesAmendmentFacts

def renderArticlesAmendmentFacts (x : ArticlesAmendmentFacts) : String :=
  String.intercalate ", " [s!"isInvestmentCompany={x.isInvestmentCompany}",
    s!"boardResolutionToAmendArticles={x.boardResolutionToAmendArticles}",
    s!"intendsToAmendArticlesMatterListedInItems={x.intendsToAmendArticlesMatterListedInItems}",
    s!"passedShareholderMeetingResolutionUnderAct201_2Main={x.passedShareholderMeetingResolutionUnderAct201_2Main}"]

def fromBitsDecreeChangeGroundFacts (row : List Bool) : DecreeChangeGroundFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!⟩

def allDecreeChangeGroundFacts : List DecreeChangeGroundFacts :=
  (allBits 7).map fromBitsDecreeChangeGroundFacts

def renderDecreeChangeGroundFacts (x : DecreeChangeGroundFacts) : String :=
  String.intercalate ", " [s!"managerChangedByFscMeasureUnderAct420_3_1And2={x.managerChangedByFscMeasureUnderAct420_3_1And2}",
    s!"managerChangedByFscOrderUnderFinancialIndustryStructuralImprovementAct10_1_6To8={x.managerChangedByFscOrderUnderFinancialIndustryStructuralImprovementAct10_1_6To8}",
    s!"allInvestmentCompanyPropertyCustodyAndManagementContractTransferredByBusinessTransferEtc={x.allInvestmentCompanyPropertyCustodyAndManagementContractTransferredByBusinessTransferEtc}",
    s!"partOfInvestmentCompanyPropertyCustodyAndManagementContractTransferred={x.partOfInvestmentCompanyPropertyCustodyAndManagementContractTransferred}",
    s!"thatPartialTransferUnavoidableToComplyWithRelatedLawsIncludingAct184_4AndAct246_1={x.thatPartialTransferUnavoidableToComplyWithRelatedLawsIncludingAct184_4AndAct246_1}",
    s!"trusteeChangedByFscMeasureUnderAct420_3_1And2={x.trusteeChangedByFscMeasureUnderAct420_3_1And2}",
    s!"trusteeChangedByFscOrderUnderFinancialIndustryStructuralImprovementAct10_1_6To8={x.trusteeChangedByFscOrderUnderFinancialIndustryStructuralImprovementAct10_1_6To8}"]

def fromBitsNoResolutionAmendmentFacts (row : List Bool) : NoResolutionAmendmentFacts :=
  ⟨row[0]!, row[1]!⟩

def allNoResolutionAmendmentFacts : List NoResolutionAmendmentFacts :=
  (allBits 2).map fromBitsNoResolutionAmendmentFacts

def renderNoResolutionAmendmentFacts (x : NoResolutionAmendmentFacts) : String :=
  String.intercalate ", " [s!"isInvestmentCompany={x.isInvestmentCompany}",
    s!"managerOrTrusteeChangedDueToMergerSplitSplitMerger={x.managerOrTrusteeChangedDueToMergerSplitSplitMerger}"]

def fromBitsAmendmentDisclosureFacts (row : List Bool) : AmendmentDisclosureFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!⟩

def allAmendmentDisclosureFacts : List AmendmentDisclosureFacts :=
  (allBits 5).map fromBitsAmendmentDisclosureFacts

def renderAmendmentDisclosureFacts (x : AmendmentDisclosureFacts) : String :=
  String.intercalate ", " [s!"isInvestmentCompany={x.isInvestmentCompany}",
    s!"amendedArticlesUnderPara1OrPara2={x.amendedArticlesUnderPara1OrPara2}",
    s!"amendedArticlesUnderPara1Proviso={x.amendedArticlesUnderPara1Proviso}",
    s!"disclosedThatAmendmentUsingWebsiteEtc={x.disclosedThatAmendmentUsingWebsiteEtc}",
    s!"notifiedThatAmendmentToShareholders={x.notifiedThatAmendmentToShareholders}"]

def cmp_decreeTypeChangeMatter : Report :=
  compareRows (α := DecreeImportantMatterFacts) "decreeTypeChangeMatter"
    (allDecreeImportantMatterFacts.map (fun d => d))
    (fun d => (KR.Act_010513.Art_195.decreeTypeChangeMatter d, KR.Act_010513.Art_195.Alt.decreeTypeChangeMatter d))
    (fun d => String.intercalate ", " [("d={" ++ renderDecreeImportantMatterFacts d ++ "}")]) true

#eval emitReport cmp_decreeTypeChangeMatter

def cmp_decreeLimitChangeMatter : Report :=
  compareRows (α := DecreeImportantMatterFacts) "decreeLimitChangeMatter"
    (allDecreeImportantMatterFacts.map (fun d => d))
    (fun d => (KR.Act_010513.Art_195.decreeLimitChangeMatter d, KR.Act_010513.Art_195.Alt.decreeLimitChangeMatter d))
    (fun d => String.intercalate ", " [("d={" ++ renderDecreeImportantMatterFacts d ++ "}")]) true

#eval emitReport cmp_decreeLimitChangeMatter

def cmp_decreeProvisoCase : Report :=
  compareRows (α := DecreeImportantMatterFacts) "decreeProvisoCase"
    (allDecreeImportantMatterFacts.map (fun d => d))
    (fun d => (KR.Act_010513.Art_195.decreeProvisoCase d, KR.Act_010513.Art_195.Alt.decreeProvisoCase d))
    (fun d => String.intercalate ", " [("d={" ++ renderDecreeImportantMatterFacts d ++ "}")]) true

#eval emitReport cmp_decreeProvisoCase

def cmp_decreeImportantMatter : Report :=
  compareRows (α := DecreeImportantMatterFacts) "decreeImportantMatter"
    (allDecreeImportantMatterFacts.map (fun d => d))
    (fun d => (KR.Act_010513.Art_195.decreeImportantMatter d, KR.Act_010513.Art_195.Alt.decreeImportantMatter d))
    (fun d => String.intercalate ", " [("d={" ++ renderDecreeImportantMatterFacts d ++ "}")]) true

#eval emitReport cmp_decreeImportantMatter

def cmp_shareholderMeetingMatter : Report :=
  compareRows (α := ShareholderMeetingMatterFacts × DecreeImportantMatterFacts) "shareholderMeetingMatter"
    (allShareholderMeetingMatterFacts.flatMap (fun m => allDecreeImportantMatterFacts.map (fun d => (m, d))))
    (fun (m, d) => (KR.Act_010513.Art_195.shareholderMeetingMatter m d, KR.Act_010513.Art_195.Alt.shareholderMeetingMatter m d))
    (fun (m, d) => String.intercalate ", " [("m={" ++ renderShareholderMeetingMatterFacts m ++ "}"), ("d={" ++ renderDecreeImportantMatterFacts d ++ "}")]) true

#eval emitReport cmp_shareholderMeetingMatter

def cmp_boardResolutionAmendmentPermitted : Report :=
  compareRows (α := ArticlesAmendmentFacts × ShareholderMeetingMatterFacts × DecreeImportantMatterFacts) "boardResolutionAmendmentPermitted"
    ((sampleBits 19).map (fun row => (fromBitsArticlesAmendmentFacts (row.drop 0), fromBitsShareholderMeetingMatterFacts (row.drop 4), fromBitsDecreeImportantMatterFacts (row.drop 8))))
    (fun (f, m, d) => (KR.Act_010513.Art_195.boardResolutionAmendmentPermitted f m d, KR.Act_010513.Art_195.Alt.boardResolutionAmendmentPermitted f m d))
    (fun (f, m, d) => String.intercalate ", " [("f={" ++ renderArticlesAmendmentFacts f ++ "}"), ("m={" ++ renderShareholderMeetingMatterFacts m ++ "}"), ("d={" ++ renderDecreeImportantMatterFacts d ++ "}")]) false

#eval emitReport cmp_boardResolutionAmendmentPermitted

def cmp_shareholderMeetingResolutionDutySatisfied : Report :=
  compareRows (α := ArticlesAmendmentFacts × ShareholderMeetingMatterFacts × DecreeImportantMatterFacts × NoResolutionAmendmentFacts × DecreeChangeGroundFacts) "shareholderMeetingResolutionDutySatisfied"
    ((sampleBits 28).map (fun row => (fromBitsArticlesAmendmentFacts (row.drop 0), fromBitsShareholderMeetingMatterFacts (row.drop 4), fromBitsDecreeImportantMatterFacts (row.drop 8), fromBitsNoResolutionAmendmentFacts (row.drop 19), fromBitsDecreeChangeGroundFacts (row.drop 21))))
    (fun (f, m, d, n, g) => (KR.Act_010513.Art_195.shareholderMeetingResolutionDutySatisfied f m d n g, KR.Act_010513.Art_195.Alt.shareholderMeetingResolutionDutySatisfied f m d n g))
    (fun (f, m, d, n, g) => String.intercalate ", " [("f={" ++ renderArticlesAmendmentFacts f ++ "}"), ("m={" ++ renderShareholderMeetingMatterFacts m ++ "}"), ("d={" ++ renderDecreeImportantMatterFacts d ++ "}"), ("n={" ++ renderNoResolutionAmendmentFacts n ++ "}"), ("g={" ++ renderDecreeChangeGroundFacts g ++ "}")]) false

#eval emitReport cmp_shareholderMeetingResolutionDutySatisfied

def cmp_decreeManagerChangeGround : Report :=
  compareRows (α := DecreeChangeGroundFacts) "decreeManagerChangeGround"
    (allDecreeChangeGroundFacts.map (fun g => g))
    (fun g => (KR.Act_010513.Art_195.decreeManagerChangeGround g, KR.Act_010513.Art_195.Alt.decreeManagerChangeGround g))
    (fun g => String.intercalate ", " [("g={" ++ renderDecreeChangeGroundFacts g ++ "}")]) true

#eval emitReport cmp_decreeManagerChangeGround

def cmp_decreeTrusteeChangeGround : Report :=
  compareRows (α := DecreeChangeGroundFacts) "decreeTrusteeChangeGround"
    (allDecreeChangeGroundFacts.map (fun g => g))
    (fun g => (KR.Act_010513.Art_195.decreeTrusteeChangeGround g, KR.Act_010513.Art_195.Alt.decreeTrusteeChangeGround g))
    (fun g => String.intercalate ", " [("g={" ++ renderDecreeChangeGroundFacts g ++ "}")]) true

#eval emitReport cmp_decreeTrusteeChangeGround

def cmp_decreeChangeGround : Report :=
  compareRows (α := DecreeChangeGroundFacts) "decreeChangeGround"
    (allDecreeChangeGroundFacts.map (fun g => g))
    (fun g => (KR.Act_010513.Art_195.decreeChangeGround g, KR.Act_010513.Art_195.Alt.decreeChangeGround g))
    (fun g => String.intercalate ", " [("g={" ++ renderDecreeChangeGroundFacts g ++ "}")]) true

#eval emitReport cmp_decreeChangeGround

def cmp_noResolutionAmendmentGround : Report :=
  compareRows (α := NoResolutionAmendmentFacts × DecreeChangeGroundFacts) "noResolutionAmendmentGround"
    (allNoResolutionAmendmentFacts.flatMap (fun f => allDecreeChangeGroundFacts.map (fun g => (f, g))))
    (fun (f, g) => (KR.Act_010513.Art_195.noResolutionAmendmentGround f g, KR.Act_010513.Art_195.Alt.noResolutionAmendmentGround f g))
    (fun (f, g) => String.intercalate ", " [("f={" ++ renderNoResolutionAmendmentFacts f ++ "}"), ("g={" ++ renderDecreeChangeGroundFacts g ++ "}")]) true

#eval emitReport cmp_noResolutionAmendmentGround

def cmp_noResolutionAmendmentPermitted : Report :=
  compareRows (α := NoResolutionAmendmentFacts × DecreeChangeGroundFacts) "noResolutionAmendmentPermitted"
    (allNoResolutionAmendmentFacts.flatMap (fun f => allDecreeChangeGroundFacts.map (fun g => (f, g))))
    (fun (f, g) => (KR.Act_010513.Art_195.noResolutionAmendmentPermitted f g, KR.Act_010513.Art_195.Alt.noResolutionAmendmentPermitted f g))
    (fun (f, g) => String.intercalate ", " [("f={" ++ renderNoResolutionAmendmentFacts f ++ "}"), ("g={" ++ renderDecreeChangeGroundFacts g ++ "}")]) true

#eval emitReport cmp_noResolutionAmendmentPermitted

def cmp_amendmentDisclosureDutySatisfied : Report :=
  compareRows (α := AmendmentDisclosureFacts) "amendmentDisclosureDutySatisfied"
    (allAmendmentDisclosureFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_195.amendmentDisclosureDutySatisfied f, KR.Act_010513.Art_195.Alt.amendmentDisclosureDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderAmendmentDisclosureFacts f ++ "}")]) true

#eval emitReport cmp_amendmentDisclosureDutySatisfied

def cmp_provisoAmendmentShareholderNoticeDutySatisfied : Report :=
  compareRows (α := AmendmentDisclosureFacts) "provisoAmendmentShareholderNoticeDutySatisfied"
    (allAmendmentDisclosureFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_195.provisoAmendmentShareholderNoticeDutySatisfied f, KR.Act_010513.Art_195.Alt.provisoAmendmentShareholderNoticeDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderAmendmentDisclosureFacts f ++ "}")]) true

#eval emitReport cmp_provisoAmendmentShareholderNoticeDutySatisfied

def cmp_amendmentDisclosureAndNoticeDutiesSatisfied : Report :=
  compareRows (α := AmendmentDisclosureFacts) "amendmentDisclosureAndNoticeDutiesSatisfied"
    (allAmendmentDisclosureFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_195.amendmentDisclosureAndNoticeDutiesSatisfied f, KR.Act_010513.Art_195.Alt.amendmentDisclosureAndNoticeDutiesSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderAmendmentDisclosureFacts f ++ "}")]) true

#eval emitReport cmp_amendmentDisclosureAndNoticeDutiesSatisfied

#eval emitTotal [cmp_decreeTypeChangeMatter,
  cmp_decreeLimitChangeMatter,
  cmp_decreeProvisoCase,
  cmp_decreeImportantMatter,
  cmp_shareholderMeetingMatter,
  cmp_boardResolutionAmendmentPermitted,
  cmp_shareholderMeetingResolutionDutySatisfied,
  cmp_decreeManagerChangeGround,
  cmp_decreeTrusteeChangeGround,
  cmp_decreeChangeGround,
  cmp_noResolutionAmendmentGround,
  cmp_noResolutionAmendmentPermitted,
  cmp_amendmentDisclosureDutySatisfied,
  cmp_provisoAmendmentShareholderNoticeDutySatisfied,
  cmp_amendmentDisclosureAndNoticeDutiesSatisfied]

end KR.Act_010513.Art_195.Cmp
