import LawSlice.KR.Act_010513.Art_194
import LawSlice.KR.Act_010513.Alt.Art_194

namespace KR.Act_010513.Art_194.Cmp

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

def fromBitsPromoterQualificationFacts (row : List Bool) : PromoterQualificationFacts :=
  ⟨row[0]!, row[1]!⟩

def allPromoterQualificationFacts : List PromoterQualificationFacts :=
  (allBits 2).map fromBitsPromoterQualificationFacts

def renderPromoterQualificationFacts (x : PromoterQualificationFacts) : String :=
  String.intercalate ", " [s!"personNotConformingToArticle5OfActOnCorporateGovernanceOfFinancialCompanies={x.personNotConformingToArticle5OfActOnCorporateGovernanceOfFinancialCompanies}",
    s!"becomesPromoterOfInvestmentCompany={x.becomesPromoterOfInvestmentCompany}"]

def fromBitsDecreeArticlesMatters (row : List Bool) : DecreeArticlesMatters :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!, row[7]!, row[8]!, row[9]!, row[10]!, row[11]!, row[12]!, row[13]!, row[14]!, row[15]!, row[16]!, row[17]!⟩

def renderDecreeArticlesMatters (x : DecreeArticlesMatters) : String :=
  String.intercalate ", " [s!"statesTypeOfInvestmentCompanyUnderAct229Classification={x.statesTypeOfInvestmentCompanyUnderAct229Classification}",
    s!"statesInvestmentTargetAssets={x.statesInvestmentTargetAssets}",
    s!"isMixedAssetCollectiveInvestmentVehicleUnderAct229Item4={x.isMixedAssetCollectiveInvestmentVehicleUnderAct229Item4}",
    s!"statesPrincipalInvestmentTargetAssetsSeparately={x.statesPrincipalInvestmentTargetAssetsSeparately}",
    s!"statesMattersOnAdditionalIssuanceAndRetirementOfShares={x.statesMattersOnAdditionalIssuanceAndRetirementOfShares}",
    s!"fixedDurationOrDissolutionGrounds={x.fixedDurationOrDissolutionGrounds}",
    s!"statesThoseDurationOrDissolutionGroundContents={x.statesThoseDurationOrDissolutionGroundContents}",
    s!"statesMattersOnValuationOfInvestmentCompanyPropertyAndCalculationOfBasePrice={x.statesMattersOnValuationOfInvestmentCompanyPropertyAndCalculationOfBasePrice}",
    s!"statesMattersOnDistributionOfAssetsEtcOtherThanProfits={x.statesMattersOnDistributionOfAssetsEtcOtherThanProfits}",
    s!"statesOutlineOfBusinessEntrustmentContractsToBeConcludedWithCollectiveInvestmentBusinessEntityTrustBusinessEntityAndGeneralAdministrationCompany={x.statesOutlineOfBusinessEntrustmentContractsToBeConcludedWithCollectiveInvestmentBusinessEntityTrustBusinessEntityAndGeneralAdministrationCompany}",
    s!"outlineIncludesMattersOnCalculationMethodPaymentMethodAndTimingOfRemunerationAndOtherFees={x.outlineIncludesMattersOnCalculationMethodPaymentMethodAndTimingOfRemunerationAndOtherFees}",
    s!"statesMattersOnChangeOfCollectiveInvestmentBusinessEntityAndTrustBusinessEntity={x.statesMattersOnChangeOfCollectiveInvestmentBusinessEntityAndTrustBusinessEntity}",
    s!"changeMattersIncludeChangeGroundsChangeProceduresLossCompensationAndDamagesEtc={x.changeMattersIncludeChangeGroundsChangeProceduresLossCompensationAndDamagesEtc}",
    s!"statesMattersOnAmendmentOfArticlesOfIncorporation={x.statesMattersOnAmendmentOfArticlesOfIncorporation}",
    s!"statesStandardsOnRemunerationOfSupervisoryDirectors={x.statesStandardsOnRemunerationOfSupervisoryDirectors}",
    s!"statesAccountingPeriodOfInvestmentCompany={x.statesAccountingPeriodOfInvestmentCompany}",
    s!"statesDateOfPreparationOfArticlesOfIncorporation={x.statesDateOfPreparationOfArticlesOfIncorporation}",
    s!"statesOtherMattersPrescribedAndNotifiedByFsc={x.statesOtherMattersPrescribedAndNotifiedByFsc}"]

def fromBitsActArticlesMatters (row : List Bool) : ActArticlesMatters :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!, row[7]!, row[8]!, row[9]!⟩

def allActArticlesMatters : List ActArticlesMatters :=
  (allBits 10).map fromBitsActArticlesMatters

def renderActArticlesMatters (x : ActArticlesMatters) : String :=
  String.intercalate ", " [s!"statesPurpose={x.statesPurpose}",
    s!"statesTradeName={x.statesTradeName}",
    s!"statesTotalNumberOfSharesToBeIssued={x.statesTotalNumberOfSharesToBeIssued}",
    s!"statesTotalNumberAndIssuePriceOfSharesIssuedAtIncorporation={x.statesTotalNumberAndIssuePriceOfSharesIssuedAtIncorporation}",
    s!"statesLocationOfCompany={x.statesLocationOfCompany}",
    s!"statesMattersOnOperationAndManagementOfInvestmentCompanyProperty={x.statesMattersOnOperationAndManagementOfInvestmentCompanyProperty}",
    s!"statesMinimumNetAssetAmountToBeMaintainedByThatInvestmentCompany={x.statesMinimumNetAssetAmountToBeMaintainedByThatInvestmentCompany}",
    s!"statesMattersOnProfitDistributionAndRedemption={x.statesMattersOnProfitDistributionAndRedemption}",
    s!"statesMattersOnDisclosureAndReports={x.statesMattersOnDisclosureAndReports}",
    s!"statesMethodOfPublicNotice={x.statesMethodOfPublicNotice}"]

def fromBitsArticlesPreparationFacts (row : List Bool) : ArticlesPreparationFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allArticlesPreparationFacts : List ArticlesPreparationFacts :=
  (allBits 3).map fromBitsArticlesPreparationFacts

def renderArticlesPreparationFacts (x : ArticlesPreparationFacts) : String :=
  String.intercalate ", " [s!"promoterEstablishesInvestmentCompany={x.promoterEstablishesInvestmentCompany}",
    s!"preparedArticlesOfIncorporation={x.preparedArticlesOfIncorporation}",
    s!"allPromotersAffixedNameAndSealOrSigned={x.allPromotersAffixedNameAndSealOrSigned}"]

def fromBitsIncorporationShareCountFacts (row : List Bool) : IncorporationShareCountFacts :=
  ⟨row[0]!, row[1]!⟩

def allIncorporationShareCountFacts : List IncorporationShareCountFacts :=
  (allBits 2).map fromBitsIncorporationShareCountFacts

def renderIncorporationShareCountFacts (x : IncorporationShareCountFacts) : String :=
  String.intercalate ", " [s!"investmentCompanyDeterminesTotalNumberOfSharesIssuedAtIncorporation={x.investmentCompanyDeterminesTotalNumberOfSharesIssuedAtIncorporation}",
    s!"determinesItByMethodOfSettingUpperAndLowerLimits={x.determinesItByMethodOfSettingUpperAndLowerLimits}"]

def fromBitsShareSubscriptionFacts (row : List Bool) : ShareSubscriptionFacts :=
  ⟨row[0]!, row[1]!⟩

def allShareSubscriptionFacts : List ShareSubscriptionFacts :=
  (allBits 2).map fromBitsShareSubscriptionFacts

def renderShareSubscriptionFacts (x : ShareSubscriptionFacts) : String :=
  String.intercalate ", " [s!"isPromoterOfInvestmentCompany={x.isPromoterOfInvestmentCompany}",
    s!"subscribedTotalNumberOfSharesIssuedAtIncorporationUnderCommercialActArticle293={x.subscribedTotalNumberOfSharesIssuedAtIncorporationUnderCommercialActArticle293}"]

def fromBitsSubscriptionPaymentFacts (row : List Bool) : SubscriptionPaymentFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allSubscriptionPaymentFacts : List SubscriptionPaymentFacts :=
  (allBits 3).map fromBitsSubscriptionPaymentFacts

def renderSubscriptionPaymentFacts (x : SubscriptionPaymentFacts) : String :=
  String.intercalate ", " [s!"promoterSubscribedSharesUnderParagraph6={x.promoterSubscribedSharesUnderParagraph6}",
    s!"paidSubscriptionPriceOfSharesInMoney={x.paidSubscriptionPriceOfSharesInMoney}",
    s!"paidWithoutDelay={x.paidWithoutDelay}"]

def fromBitsDirectorElectionFacts (row : List Bool) : DirectorElectionFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!⟩

def allDirectorElectionFacts : List DirectorElectionFacts :=
  (allBits 5).map fromBitsDirectorElectionFacts

def renderDirectorElectionFacts (x : DirectorElectionFacts) : String :=
  String.intercalate ", " [s!"isPromoter={x.isPromoter}",
    s!"paymentOfSubscriptionPriceOfSharesIssuedAtInvestmentCompanyIncorporationCompleted={x.paymentOfSubscriptionPriceOfSharesIssuedAtInvestmentCompanyIncorporationCompleted}",
    s!"electedDirectors={x.electedDirectors}",
    s!"electedWithoutDelay={x.electedWithoutDelay}",
    s!"electedByConsentOfMajorityOfVotingRights={x.electedByConsentOfMajorityOfVotingRights}"]

def fromBitsDirectorInvestigationFacts (row : List Bool) : DirectorInvestigationFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allDirectorInvestigationFacts : List DirectorInvestigationFacts :=
  (allBits 3).map fromBitsDirectorInvestigationFacts

def renderDirectorInvestigationFacts (x : DirectorInvestigationFacts) : String :=
  String.intercalate ", " [s!"isDirectorElectedUnderParagraph8={x.isDirectorElectedUnderParagraph8}",
    s!"investigatedWhetherAnyViolationOfLawsOrArticlesOfInvestmentCompanyConcerningEstablishment={x.investigatedWhetherAnyViolationOfLawsOrArticlesOfInvestmentCompanyConcerningEstablishment}",
    s!"reportedInvestigationResultToBoardOfDirectors={x.reportedInvestigationResultToBoardOfDirectors}"]

def fromBitsViolationReportFacts (row : List Bool) : ViolationReportFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allViolationReportFacts : List ViolationReportFacts :=
  (allBits 4).map fromBitsViolationReportFacts

def renderViolationReportFacts (x : ViolationReportFacts) : String :=
  String.intercalate ", " [s!"isDirector={x.isDirector}",
    s!"foundViolationOfLawsOrArticlesOfInvestmentCompanyAsParagraph8InvestigationResult={x.foundViolationOfLawsOrArticlesOfInvestmentCompanyAsParagraph8InvestigationResult}",
    s!"reportedThatViolationToPromoters={x.reportedThatViolationToPromoters}",
    s!"reportedWithoutDelay={x.reportedWithoutDelay}"]

def fromBitsRegistrationMatters (row : List Bool) : RegistrationMatters :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!⟩

def allRegistrationMatters : List RegistrationMatters :=
  (allBits 6).map fromBitsRegistrationMatters

def renderRegistrationMatters (x : RegistrationMatters) : String :=
  String.intercalate ", " [s!"registeredParagraph2Items1Through3AndItems5And7And10Matters={x.registeredParagraph2Items1Through3AndItems5And7And10Matters}",
    s!"articlesFixedDurationOrDissolutionGroundsOfInvestmentCompany={x.articlesFixedDurationOrDissolutionGroundsOfInvestmentCompany}",
    s!"registeredThoseDurationOrDissolutionGroundContents={x.registeredThoseDurationOrDissolutionGroundContents}",
    s!"registeredNameAndResidentRegistrationNumberOfDirectors={x.registeredNameAndResidentRegistrationNumberOfDirectors}",
    s!"someDirectorIsCorporation={x.someDirectorIsCorporation}",
    s!"registeredTradeNameAndBusinessRegistrationNumberForCorporateDirectors={x.registeredTradeNameAndBusinessRegistrationNumberForCorporateDirectors}"]

def fromBitsDecreeRegistrationDocuments (row : List Bool) : DecreeRegistrationDocuments :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!⟩

def allDecreeRegistrationDocuments : List DecreeRegistrationDocuments :=
  (allBits 6).map fromBitsDecreeRegistrationDocuments

def renderDecreeRegistrationDocuments (x : DecreeRegistrationDocuments) : String :=
  String.intercalate ", " [s!"attachedArticlesOfIncorporation={x.attachedArticlesOfIncorporation}",
    s!"attachedDocumentProvingSubscriptionOfSharesUnderCommercialActArticle293={x.attachedDocumentProvingSubscriptionOfSharesUnderCommercialActArticle293}",
    s!"attachedInvestigationReportOfDirectors={x.attachedInvestigationReportOfDirectors}",
    s!"attachedDocumentProvingDirectorsAcceptanceOfOffice={x.attachedDocumentProvingDirectorsAcceptanceOfOffice}",
    s!"attachedDocumentProvingEntrustmentOfShareTransferRegistrationAffairs={x.attachedDocumentProvingEntrustmentOfShareTransferRegistrationAffairs}",
    s!"attachedCertificateOnPaymentAndCustodyOfShareMoneyByBankOrOtherFinancialInstitutionInChargeOfShareMoneyPayment={x.attachedCertificateOnPaymentAndCustodyOfShareMoneyByBankOrOtherFinancialInstitutionInChargeOfShareMoneyPayment}"]

def fromBitsIncorporationRegistrationFacts (row : List Bool) : IncorporationRegistrationFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allIncorporationRegistrationFacts : List IncorporationRegistrationFacts :=
  (allBits 4).map fromBitsIncorporationRegistrationFacts

def renderIncorporationRegistrationFacts (x : IncorporationRegistrationFacts) : String :=
  String.intercalate ", " [s!"isPromoterOfInvestmentCompany={x.isPromoterOfInvestmentCompany}",
    s!"reportUnderParagraph8Ended={x.reportUnderParagraph8Ended}",
    s!"madeIncorporationRegistration={x.madeIncorporationRegistration}",
    s!"registeredWithinTwoWeeksFromParagraph8ReportEndDay={x.registeredWithinTwoWeeksFromParagraph8ReportEndDay}"]

def fromBitsShipInvestmentFacts (row : List Bool) : ShipInvestmentFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allShipInvestmentFacts : List ShipInvestmentFacts :=
  (allBits 4).map fromBitsShipInvestmentFacts

def renderShipInvestmentFacts (x : ShipInvestmentFacts) : String :=
  String.intercalate ", " [s!"isPromoterOfInvestmentCompany={x.isPromoterOfInvestmentCompany}",
    s!"establishesInvestmentCompanyInvestingInvestmentCompanyPropertyInShips={x.establishesInvestmentCompanyInvestingInvestmentCompanyPropertyInShips}",
    s!"isInvestmentCompanyAfterEstablishment={x.isInvestmentCompanyAfterEstablishment}",
    s!"amendsItsArticlesSoAsToFallUnderInvestmentCompanyInvestingInvestmentCompanyPropertyInShips={x.amendsItsArticlesSoAsToFallUnderInvestmentCompanyInvestingInvestmentCompanyPropertyInShips}"]

def cmp_promoterQualificationSatisfied : Report :=
  compareRows (α := PromoterQualificationFacts) "promoterQualificationSatisfied"
    (allPromoterQualificationFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_194.promoterQualificationSatisfied f, KR.Act_010513.Art_194.Alt.promoterQualificationSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderPromoterQualificationFacts f ++ "}")]) true

#eval emitReport cmp_promoterQualificationSatisfied

def cmp_decreeArticlesMattersStated : Report :=
  compareRows (α := DecreeArticlesMatters) "decreeArticlesMattersStated"
    ((sampleBits 18).map (fun row => fromBitsDecreeArticlesMatters (row.drop 0)))
    (fun d => (KR.Act_010513.Art_194.decreeArticlesMattersStated d, KR.Act_010513.Art_194.Alt.decreeArticlesMattersStated d))
    (fun d => String.intercalate ", " [("d={" ++ renderDecreeArticlesMatters d ++ "}")]) false

#eval emitReport cmp_decreeArticlesMattersStated

def cmp_articlesStateRequiredMatters : Report :=
  compareRows (α := ActArticlesMatters × DecreeArticlesMatters) "articlesStateRequiredMatters"
    ((sampleBits 28).map (fun row => (fromBitsActArticlesMatters (row.drop 0), fromBitsDecreeArticlesMatters (row.drop 10))))
    (fun (a, d) => (KR.Act_010513.Art_194.articlesStateRequiredMatters a d, KR.Act_010513.Art_194.Alt.articlesStateRequiredMatters a d))
    (fun (a, d) => String.intercalate ", " [("a={" ++ renderActArticlesMatters a ++ "}"), ("d={" ++ renderDecreeArticlesMatters d ++ "}")]) false

#eval emitReport cmp_articlesStateRequiredMatters

def cmp_articlesPreparationDutySatisfied : Report :=
  compareRows (α := ArticlesPreparationFacts × ActArticlesMatters × DecreeArticlesMatters) "articlesPreparationDutySatisfied"
    ((sampleBits 31).map (fun row => (fromBitsArticlesPreparationFacts (row.drop 0), fromBitsActArticlesMatters (row.drop 3), fromBitsDecreeArticlesMatters (row.drop 13))))
    (fun (f, a, d) => (KR.Act_010513.Art_194.articlesPreparationDutySatisfied f a d, KR.Act_010513.Art_194.Alt.articlesPreparationDutySatisfied f a d))
    (fun (f, a, d) => String.intercalate ", " [("f={" ++ renderArticlesPreparationFacts f ++ "}"), ("a={" ++ renderActArticlesMatters a ++ "}"), ("d={" ++ renderDecreeArticlesMatters d ++ "}")]) false

#eval emitReport cmp_articlesPreparationDutySatisfied

def cmp_upperAndLowerLimitMethodPermitted : Report :=
  compareRows (α := IncorporationShareCountFacts) "upperAndLowerLimitMethodPermitted"
    (allIncorporationShareCountFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_194.upperAndLowerLimitMethodPermitted f, KR.Act_010513.Art_194.Alt.upperAndLowerLimitMethodPermitted f))
    (fun f => String.intercalate ", " [("f={" ++ renderIncorporationShareCountFacts f ++ "}")]) true

#eval emitReport cmp_upperAndLowerLimitMethodPermitted

def cmp_shareSubscriptionDutySatisfied : Report :=
  compareRows (α := ShareSubscriptionFacts) "shareSubscriptionDutySatisfied"
    (allShareSubscriptionFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_194.shareSubscriptionDutySatisfied f, KR.Act_010513.Art_194.Alt.shareSubscriptionDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderShareSubscriptionFacts f ++ "}")]) true

#eval emitReport cmp_shareSubscriptionDutySatisfied

def cmp_subscriptionPaymentDutySatisfied : Report :=
  compareRows (α := SubscriptionPaymentFacts) "subscriptionPaymentDutySatisfied"
    (allSubscriptionPaymentFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_194.subscriptionPaymentDutySatisfied f, KR.Act_010513.Art_194.Alt.subscriptionPaymentDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderSubscriptionPaymentFacts f ++ "}")]) true

#eval emitReport cmp_subscriptionPaymentDutySatisfied

def cmp_majorityOfVotingRightsInFavor : Report :=
  compareRows (α := Nat × Nat) "majorityOfVotingRightsInFavor"
    ((List.range 7).flatMap (fun promoterVotingRightsInFavorOfDirectorElection => (List.range 7).map (fun totalPromoterVotingRightsForDirectorElection => (promoterVotingRightsInFavorOfDirectorElection, totalPromoterVotingRightsForDirectorElection))))
    (fun (promoterVotingRightsInFavorOfDirectorElection, totalPromoterVotingRightsForDirectorElection) => (KR.Act_010513.Art_194.majorityOfVotingRightsInFavor promoterVotingRightsInFavorOfDirectorElection totalPromoterVotingRightsForDirectorElection, KR.Act_010513.Art_194.Alt.majorityOfVotingRightsInFavor promoterVotingRightsInFavorOfDirectorElection totalPromoterVotingRightsForDirectorElection))
    (fun (promoterVotingRightsInFavorOfDirectorElection, totalPromoterVotingRightsForDirectorElection) => String.intercalate ", " [s!"promoterVotingRightsInFavorOfDirectorElection={promoterVotingRightsInFavorOfDirectorElection}", s!"totalPromoterVotingRightsForDirectorElection={totalPromoterVotingRightsForDirectorElection}"]) false

#eval emitReport cmp_majorityOfVotingRightsInFavor

def cmp_directorElectionDutySatisfied : Report :=
  compareRows (α := DirectorElectionFacts) "directorElectionDutySatisfied"
    (allDirectorElectionFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_194.directorElectionDutySatisfied f, KR.Act_010513.Art_194.Alt.directorElectionDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderDirectorElectionFacts f ++ "}")]) true

#eval emitReport cmp_directorElectionDutySatisfied

def cmp_directorInvestigationAndReportDutySatisfied : Report :=
  compareRows (α := DirectorInvestigationFacts) "directorInvestigationAndReportDutySatisfied"
    (allDirectorInvestigationFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_194.directorInvestigationAndReportDutySatisfied f, KR.Act_010513.Art_194.Alt.directorInvestigationAndReportDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderDirectorInvestigationFacts f ++ "}")]) true

#eval emitReport cmp_directorInvestigationAndReportDutySatisfied

def cmp_violationReportDutySatisfied : Report :=
  compareRows (α := ViolationReportFacts) "violationReportDutySatisfied"
    (allViolationReportFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_194.violationReportDutySatisfied f, KR.Act_010513.Art_194.Alt.violationReportDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderViolationReportFacts f ++ "}")]) true

#eval emitReport cmp_violationReportDutySatisfied

def cmp_registrationWithinTwoWeeksFromParagraph8ReportEndDay : Report :=
  compareRows (α := Nat) "registrationWithinTwoWeeksFromParagraph8ReportEndDay"
    (([0, 1, 2, 3, 7, 8, 9, 13, 14, 15] : List Nat).map (fun elapsedDaysFromParagraph8ReportEndDayToIncorporationRegistration => elapsedDaysFromParagraph8ReportEndDayToIncorporationRegistration))
    (fun elapsedDaysFromParagraph8ReportEndDayToIncorporationRegistration => (KR.Act_010513.Art_194.registrationWithinTwoWeeksFromParagraph8ReportEndDay elapsedDaysFromParagraph8ReportEndDayToIncorporationRegistration, KR.Act_010513.Art_194.Alt.registrationWithinTwoWeeksFromParagraph8ReportEndDay elapsedDaysFromParagraph8ReportEndDayToIncorporationRegistration))
    (fun elapsedDaysFromParagraph8ReportEndDayToIncorporationRegistration => String.intercalate ", " [s!"elapsedDaysFromParagraph8ReportEndDayToIncorporationRegistration={elapsedDaysFromParagraph8ReportEndDayToIncorporationRegistration}"]) false

#eval emitReport cmp_registrationWithinTwoWeeksFromParagraph8ReportEndDay

def cmp_registrationMattersRegistered : Report :=
  compareRows (α := RegistrationMatters) "registrationMattersRegistered"
    (allRegistrationMatters.map (fun m => m))
    (fun m => (KR.Act_010513.Art_194.registrationMattersRegistered m, KR.Act_010513.Art_194.Alt.registrationMattersRegistered m))
    (fun m => String.intercalate ", " [("m={" ++ renderRegistrationMatters m ++ "}")]) true

#eval emitReport cmp_registrationMattersRegistered

def cmp_decreeRegistrationDocumentsAttached : Report :=
  compareRows (α := DecreeRegistrationDocuments) "decreeRegistrationDocumentsAttached"
    (allDecreeRegistrationDocuments.map (fun d => d))
    (fun d => (KR.Act_010513.Art_194.decreeRegistrationDocumentsAttached d, KR.Act_010513.Art_194.Alt.decreeRegistrationDocumentsAttached d))
    (fun d => String.intercalate ", " [("d={" ++ renderDecreeRegistrationDocuments d ++ "}")]) true

#eval emitReport cmp_decreeRegistrationDocumentsAttached

def cmp_incorporationRegistrationDutySatisfied : Report :=
  compareRows (α := IncorporationRegistrationFacts × RegistrationMatters × DecreeRegistrationDocuments) "incorporationRegistrationDutySatisfied"
    (allIncorporationRegistrationFacts.flatMap (fun f => allRegistrationMatters.flatMap (fun m => allDecreeRegistrationDocuments.map (fun d => (f, m, d)))))
    (fun (f, m, d) => (KR.Act_010513.Art_194.incorporationRegistrationDutySatisfied f m d, KR.Act_010513.Art_194.Alt.incorporationRegistrationDutySatisfied f m d))
    (fun (f, m, d) => String.intercalate ", " [("f={" ++ renderIncorporationRegistrationFacts f ++ "}"), ("m={" ++ renderRegistrationMatters m ++ "}"), ("d={" ++ renderDecreeRegistrationDocuments d ++ "}")]) true

#eval emitReport cmp_incorporationRegistrationDutySatisfied

def cmp_shipInvestmentCompanyEstablishmentProhibitionSatisfied : Report :=
  compareRows (α := ShipInvestmentFacts) "shipInvestmentCompanyEstablishmentProhibitionSatisfied"
    (allShipInvestmentFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_194.shipInvestmentCompanyEstablishmentProhibitionSatisfied f, KR.Act_010513.Art_194.Alt.shipInvestmentCompanyEstablishmentProhibitionSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderShipInvestmentFacts f ++ "}")]) true

#eval emitReport cmp_shipInvestmentCompanyEstablishmentProhibitionSatisfied

def cmp_shipInvestmentArticlesAmendmentProhibitionSatisfied : Report :=
  compareRows (α := ShipInvestmentFacts) "shipInvestmentArticlesAmendmentProhibitionSatisfied"
    (allShipInvestmentFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_194.shipInvestmentArticlesAmendmentProhibitionSatisfied f, KR.Act_010513.Art_194.Alt.shipInvestmentArticlesAmendmentProhibitionSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderShipInvestmentFacts f ++ "}")]) true

#eval emitReport cmp_shipInvestmentArticlesAmendmentProhibitionSatisfied

#eval emitTotal [cmp_promoterQualificationSatisfied,
  cmp_decreeArticlesMattersStated,
  cmp_articlesStateRequiredMatters,
  cmp_articlesPreparationDutySatisfied,
  cmp_upperAndLowerLimitMethodPermitted,
  cmp_shareSubscriptionDutySatisfied,
  cmp_subscriptionPaymentDutySatisfied,
  cmp_majorityOfVotingRightsInFavor,
  cmp_directorElectionDutySatisfied,
  cmp_directorInvestigationAndReportDutySatisfied,
  cmp_violationReportDutySatisfied,
  cmp_registrationWithinTwoWeeksFromParagraph8ReportEndDay,
  cmp_registrationMattersRegistered,
  cmp_decreeRegistrationDocumentsAttached,
  cmp_incorporationRegistrationDutySatisfied,
  cmp_shipInvestmentCompanyEstablishmentProhibitionSatisfied,
  cmp_shipInvestmentArticlesAmendmentProhibitionSatisfied]

end KR.Act_010513.Art_194.Cmp
