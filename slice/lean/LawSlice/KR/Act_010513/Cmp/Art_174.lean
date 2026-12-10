import LawSlice.KR.Act_010513.Art_174
import LawSlice.KR.Act_010513.Alt.Art_174

namespace KR.Act_010513.Art_174.Cmp

open KR.Act_010513.Art_174

-- Cartesian Bool enumeration, with radius-two samples around both constant assignments.
private def allBits : Nat → List (Array Bool)
  | 0 => [#[]]
  | n + 1 => (allBits n).flatMap fun bs => [bs.push true, bs.push false]

private def nearBits (width : Nat) : List (Array Bool) :=
  [true, false].flatMap fun base =>
    let make := fun (flips : List Nat) =>
      (List.range width).toArray.map fun i => if flips.contains i then !base else base
    [make []] ++
      (List.range width).map (fun i => make [i]) ++
      (List.range width).flatMap (fun i =>
        ((List.range width).filter (fun j => decide (i < j))).map (fun j => make [i, j]))

private structure Comparison where
  name : String
  exhaustive : Bool
  inputs : Nat
  diff : Nat
  examples : List String

private def compareInputs {Input : Type} (name : String) (exhaustive : Bool)
    (inputs : List Input) (test : Input → Bool × Bool) (render : Input → String) : Comparison := Id.run do
  let mut diff := 0
  let mut examples : List String := []
  for input in inputs do
    let (a, b) := test input
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := examples ++ [s!"DIFF {name} A={a} B={b} input={render input}"]
  return { name := name, exhaustive := exhaustive, inputs := inputs.length, diff := diff, examples := examples }

private def emit (r : Comparison) : IO Unit := do
  IO.println s!"CMP {r.name} inputs={r.inputs} diff={r.diff} exhaustive={r.exhaustive}"
  for exampleLine in r.examples do
    IO.println exampleLine

private def emitTotal (rs : List Comparison) (skipped : Nat) : IO Unit :=
  IO.println s!"CMP_TOTAL functions={rs.length + skipped} compared={rs.length} skipped={skipped} with_diff={(rs.filter (fun r => r.diff != 0)).length}"

private def makeRoleFacts (bits : Array Bool) (offset : Nat) : RoleFacts :=
  {
    principalAffiliateOfficerEmployeeOrAgent := bits[offset + 0]!
    learnedThroughDuties := bits[offset + 1]!
    majorShareholderOfPrincipalOrAffiliate := bits[offset + 2]!
    learnedDuringExerciseOfRights := bits[offset + 3]!
    statutoryAuthorityOverPrincipal := bits[offset + 4]!
    learnedDuringExerciseOfAuthority := bits[offset + 5]!
    contractWithPrincipalOrNegotiating := bits[offset + 6]!
    learnedDuringContractConclusionNegotiationOrPerformance := bits[offset + 7]!
    representativeOrEmployeeOrCorporateOfficerOfAnyItemTwoToFourParty := bits[offset + 8]!
    learnedThroughRepresentativeOrEmployeeDuties := bits[offset + 9]!
  }

private def renderRoleFacts (f : RoleFacts) : String :=
  "{" ++ String.intercalate ", " [
    "principalAffiliateOfficerEmployeeOrAgent=" ++ (toString f.principalAffiliateOfficerEmployeeOrAgent),
    "learnedThroughDuties=" ++ (toString f.learnedThroughDuties),
    "majorShareholderOfPrincipalOrAffiliate=" ++ (toString f.majorShareholderOfPrincipalOrAffiliate),
    "learnedDuringExerciseOfRights=" ++ (toString f.learnedDuringExerciseOfRights),
    "statutoryAuthorityOverPrincipal=" ++ (toString f.statutoryAuthorityOverPrincipal),
    "learnedDuringExerciseOfAuthority=" ++ (toString f.learnedDuringExerciseOfAuthority),
    "contractWithPrincipalOrNegotiating=" ++ (toString f.contractWithPrincipalOrNegotiating),
    "learnedDuringContractConclusionNegotiationOrPerformance=" ++ (toString f.learnedDuringContractConclusionNegotiationOrPerformance),
    "representativeOrEmployeeOrCorporateOfficerOfAnyItemTwoToFourParty=" ++ (toString f.representativeOrEmployeeOrCorporateOfficerOfAnyItemTwoToFourParty),
    "learnedThroughRepresentativeOrEmployeeDuties=" ++ (toString f.learnedThroughRepresentativeOrEmployeeDuties)
  ] ++ "}"

private def makeFormerRoleFacts (bits : Array Bool) (offset : Nat) : FormerRoleFacts :=
  {
    previouslyQualifiedItemOneToFive := bits[offset + 0]!
    underOneYearSinceCeasing := bits[offset + 1]!
  }

private def renderFormerRoleFacts (f : FormerRoleFacts) : String :=
  "{" ++ String.intercalate ", " [
    "previouslyQualifiedItemOneToFive=" ++ (toString f.previouslyQualifiedItemOneToFive),
    "underOneYearSinceCeasing=" ++ (toString f.underOneYearSinceCeasing)
  ] ++ "}"

private def makeSubjectFacts (bits : Array Bool) (offset : Nat) : SubjectFacts :=
  {
    current := makeRoleFacts bits (offset + 0)
    former := makeFormerRoleFacts bits (offset + 10)
    sourceCurrent := makeRoleFacts bits (offset + 12)
    sourceFormer := makeFormerRoleFacts bits (offset + 22)
    sourceIsInitiator := bits[offset + 24]!
    receivedFromSource := bits[offset + 25]!
    learnedFromSource := bits[offset + 26]!
  }

private def renderSubjectFacts (f : SubjectFacts) : String :=
  "{" ++ String.intercalate ", " [
    "current=" ++ (renderRoleFacts f.current),
    "former=" ++ (renderFormerRoleFacts f.former),
    "sourceCurrent=" ++ (renderRoleFacts f.sourceCurrent),
    "sourceFormer=" ++ (renderFormerRoleFacts f.sourceFormer),
    "sourceIsInitiator=" ++ (toString f.sourceIsInitiator),
    "receivedFromSource=" ++ (toString f.receivedFromSource),
    "learnedFromSource=" ++ (toString f.learnedFromSource)
  ] ++ "}"

private def makeCombinationFacts (bits : Array Bool) (offset : Nat) : CombinationFacts :=
  {
    importantBusinessTransferUnderAct161ParagraphOneItemSevenFromUnlistedToListed := bits[offset + 0]!
    listedIssuedSharesAsBusinessConsideration := bits[offset + 1]!
    importantAssetTransferUnderAct161ParagraphOneItemSevenFromUnlistedMajorHolderOrRelatedPartyToListed := bits[offset + 2]!
    listedIssuedSharesAsAssetConsideration := bits[offset + 3]!
    inKindContributionUnderCommercialAct422ByUnlistedMajorHolderOrRelatedPartyToListed := bits[offset + 4]!
    listedIssuedSharesAsContributionConsideration := bits[offset + 5]!
    unlistedMajorHolderOrItsSpeciallyRelatedPartyBecomesLargestListedShareholderAsResultOfCombination := bits[offset + 6]!
  }

private def renderCombinationFacts (f : CombinationFacts) : String :=
  "{" ++ String.intercalate ", " [
    "importantBusinessTransferUnderAct161ParagraphOneItemSevenFromUnlistedToListed=" ++ (toString f.importantBusinessTransferUnderAct161ParagraphOneItemSevenFromUnlistedToListed),
    "listedIssuedSharesAsBusinessConsideration=" ++ (toString f.listedIssuedSharesAsBusinessConsideration),
    "importantAssetTransferUnderAct161ParagraphOneItemSevenFromUnlistedMajorHolderOrRelatedPartyToListed=" ++ (toString f.importantAssetTransferUnderAct161ParagraphOneItemSevenFromUnlistedMajorHolderOrRelatedPartyToListed),
    "listedIssuedSharesAsAssetConsideration=" ++ (toString f.listedIssuedSharesAsAssetConsideration),
    "inKindContributionUnderCommercialAct422ByUnlistedMajorHolderOrRelatedPartyToListed=" ++ (toString f.inKindContributionUnderCommercialAct422ByUnlistedMajorHolderOrRelatedPartyToListed),
    "listedIssuedSharesAsContributionConsideration=" ++ (toString f.listedIssuedSharesAsContributionConsideration),
    "unlistedMajorHolderOrItsSpeciallyRelatedPartyBecomesLargestListedShareholderAsResultOfCombination=" ++ (toString f.unlistedMajorHolderOrItsSpeciallyRelatedPartyBecomesLargestListedShareholderAsResultOfCombination)
  ] ++ "}"

private def makeIssuerFacts (bits : Array Bool) (offset : Nat) : IssuerFacts :=
  {
    listed := bits[offset + 0]!
    directListingWithinSixMonths := bits[offset + 1]!
    unlisted := bits[offset + 2]!
    listingEffectWithinSixMonths := bits[offset + 3]!
    mergerWithListed := bits[offset + 4]!
    comprehensiveShareExchangeWithListed := bits[offset + 5]!
    combination := makeCombinationFacts bits (offset + 6)
  }

private def renderIssuerFacts (f : IssuerFacts) : String :=
  "{" ++ String.intercalate ", " [
    "listed=" ++ (toString f.listed),
    "directListingWithinSixMonths=" ++ (toString f.directListingWithinSixMonths),
    "unlisted=" ++ (toString f.unlisted),
    "listingEffectWithinSixMonths=" ++ (toString f.listingEffectWithinSixMonths),
    "mergerWithListed=" ++ (toString f.mergerWithListed),
    "comprehensiveShareExchangeWithListed=" ++ (toString f.comprehensiveShareExchangeWithListed),
    "combination=" ++ (renderCombinationFacts f.combination)
  ] ++ "}"

private def makeDisclosureMethodFacts (bits : Array Bool) (offset : Nat) : DisclosureMethodFacts :=
  {
    reportedAndProperlyPlaced := bits[offset + 0]!
    documentDayPassed := bits[offset + 1]!
    commissionOrExchangeMediumPublished := bits[offset + 2]!
    electronicThreeHoursPassed := bits[offset + 3]!
    qualifyingNationwideNewspapers := bits[offset + 4]!
    atLeastTwoNewspapers := bits[offset + 5]!
    electronicPeriodical := bits[offset + 6]!
    printSixHoursPassedSinceMidnightAfterPublicationDate := bits[offset + 7]!
    electronicSixHoursPassed := bits[offset + 8]!
    nationwideTerrestrialBroadcast := bits[offset + 9]!
    terrestrialSixHoursPassed := bits[offset + 10]!
    providedViaYonhap := bits[offset + 11]!
    yonhapSixHoursPassed := bits[offset + 12]!
  }

private def renderDisclosureMethodFacts (f : DisclosureMethodFacts) : String :=
  "{" ++ String.intercalate ", " [
    "reportedAndProperlyPlaced=" ++ (toString f.reportedAndProperlyPlaced),
    "documentDayPassed=" ++ (toString f.documentDayPassed),
    "commissionOrExchangeMediumPublished=" ++ (toString f.commissionOrExchangeMediumPublished),
    "electronicThreeHoursPassed=" ++ (toString f.electronicThreeHoursPassed),
    "qualifyingNationwideNewspapers=" ++ (toString f.qualifyingNationwideNewspapers),
    "atLeastTwoNewspapers=" ++ (toString f.atLeastTwoNewspapers),
    "electronicPeriodical=" ++ (toString f.electronicPeriodical),
    "printSixHoursPassedSinceMidnightAfterPublicationDate=" ++ (toString f.printSixHoursPassedSinceMidnightAfterPublicationDate),
    "electronicSixHoursPassed=" ++ (toString f.electronicSixHoursPassed),
    "nationwideTerrestrialBroadcast=" ++ (toString f.nationwideTerrestrialBroadcast),
    "terrestrialSixHoursPassed=" ++ (toString f.terrestrialSixHoursPassed),
    "providedViaYonhap=" ++ (toString f.providedViaYonhap),
    "yonhapSixHoursPassed=" ++ (toString f.yonhapSixHoursPassed)
  ] ++ "}"

private def makeDisclosureEvent (bits : Array Bool) (offset : Nat) : DisclosureEvent :=
  {
    issuerOrItsDelegate := bits[offset + 0]!
    issuerStatutorySubsidiaryUnderCommercialAct342TwoParagraphOneOrItsDisclosureDelegate := bits[offset + 1]!
    tenderOfferorOrDelegate := bits[offset + 2]!
    bulkActorOrDelegate := bits[offset + 3]!
    methods := makeDisclosureMethodFacts bits (offset + 4)
  }

private def renderDisclosureEvent (f : DisclosureEvent) : String :=
  "{" ++ String.intercalate ", " [
    "issuerOrItsDelegate=" ++ (toString f.issuerOrItsDelegate),
    "issuerStatutorySubsidiaryUnderCommercialAct342TwoParagraphOneOrItsDisclosureDelegate=" ++ (toString f.issuerStatutorySubsidiaryUnderCommercialAct342TwoParagraphOneOrItsDisclosureDelegate),
    "tenderOfferorOrDelegate=" ++ (toString f.tenderOfferorOrDelegate),
    "bulkActorOrDelegate=" ++ (toString f.bulkActorOrDelegate),
    "methods=" ++ (renderDisclosureMethodFacts f.methods)
  ] ++ "}"

private def makeBulkTransactionFacts (bits : Array Bool) (offset : Nat) : BulkTransactionFacts :=
  {
    acquisition := bits[offset + 0]!
    disposition := bits[offset + 1]!
    purposeUnderDecree154ParagraphOne := bits[offset + 2]!
    atOrAboveFscNoticeRatio := bits[offset + 3]!
    reportableUnderAct147ParagraphOne := bits[offset + 4]!
  }

private def renderBulkTransactionFacts (f : BulkTransactionFacts) : String :=
  "{" ++ String.intercalate ", " [
    "acquisition=" ++ (toString f.acquisition),
    "disposition=" ++ (toString f.disposition),
    "purposeUnderDecree154ParagraphOne=" ++ (toString f.purposeUnderDecree154ParagraphOne),
    "atOrAboveFscNoticeRatio=" ++ (toString f.atOrAboveFscNoticeRatio),
    "reportableUnderAct147ParagraphOne=" ++ (toString f.reportableUnderAct147ParagraphOne)
  ] ++ "}"

private def makeAdvanceInformationFacts (bits : Array Bool) (offset : Nat) : AdvanceInformationFacts :=
  {
    usedForPriorDemandSurveyUnder119_3 := bits[offset + 0]!
    usedForAdvanceSubscriptionUnder119_4 := bits[offset + 1]!
    usedForOtherPurpose := bits[offset + 2]!
    compliedWithReferencedConfidentialityAgreements := bits[offset + 3]!
  }

private def renderAdvanceInformationFacts (f : AdvanceInformationFacts) : String :=
  "{" ++ String.intercalate ", " [
    "usedForPriorDemandSurveyUnder119_3=" ++ (toString f.usedForPriorDemandSurveyUnder119_3),
    "usedForAdvanceSubscriptionUnder119_4=" ++ (toString f.usedForAdvanceSubscriptionUnder119_4),
    "usedForOtherPurpose=" ++ (toString f.usedForOtherPurpose),
    "compliedWithReferencedConfidentialityAgreements=" ++ (toString f.compliedWithReferencedConfidentialityAgreements)
  ] ++ "}"

private def makeCorporateInformationFacts (bits : Array Bool) (offset : Nat) : CorporateInformationFacts :=
  {
    relatedToIssuerBusiness := bits[offset + 0]!
    materialToInvestmentDecision := bits[offset + 1]!
    relatedSpecificSecuritiesIncludingScheduledIssuer := bits[offset + 2]!
    usedInTrade := bits[offset + 3]!
    enabledAnotherToUseInTrade := bits[offset + 4]!
    providedUnderAct119_3And119_4ParagraphOneTwo := bits[offset + 5]!
  }

private def renderCorporateInformationFacts (f : CorporateInformationFacts) : String :=
  "{" ++ String.intercalate ", " [
    "relatedToIssuerBusiness=" ++ (toString f.relatedToIssuerBusiness),
    "materialToInvestmentDecision=" ++ (toString f.materialToInvestmentDecision),
    "relatedSpecificSecuritiesIncludingScheduledIssuer=" ++ (toString f.relatedSpecificSecuritiesIncludingScheduledIssuer),
    "usedInTrade=" ++ (toString f.usedInTrade),
    "enabledAnotherToUseInTrade=" ++ (toString f.enabledAnotherToUseInTrade),
    "providedUnderAct119_3And119_4ParagraphOneTwo=" ++ (toString f.providedUnderAct119_3And119_4ParagraphOneTwo)
  ] ++ "}"

private def makeTenderInformationFacts (bits : Array Bool) (offset : Nat) : TenderInformationFacts :=
  {
    tenderOfferUnderAct133ParagraphOne := bits[offset + 0]!
    informationAboutExecutionOrSuspension := bits[offset + 1]!
    tradeInSpecificSecuritiesRelatedToShares := bits[offset + 2]!
    usedInTrade := bits[offset + 3]!
    enabledAnotherToUseInTrade := bits[offset + 4]!
    actorIsTenderOfferor := bits[offset + 5]!
    recognizedNoIntentToUse := bits[offset + 6]!
  }

private def renderTenderInformationFacts (f : TenderInformationFacts) : String :=
  "{" ++ String.intercalate ", " [
    "tenderOfferUnderAct133ParagraphOne=" ++ (toString f.tenderOfferUnderAct133ParagraphOne),
    "informationAboutExecutionOrSuspension=" ++ (toString f.informationAboutExecutionOrSuspension),
    "tradeInSpecificSecuritiesRelatedToShares=" ++ (toString f.tradeInSpecificSecuritiesRelatedToShares),
    "usedInTrade=" ++ (toString f.usedInTrade),
    "enabledAnotherToUseInTrade=" ++ (toString f.enabledAnotherToUseInTrade),
    "actorIsTenderOfferor=" ++ (toString f.actorIsTenderOfferor),
    "recognizedNoIntentToUse=" ++ (toString f.recognizedNoIntentToUse)
  ] ++ "}"

private def makeBulkInformationFacts (bits : Array Bool) (offset : Nat) : BulkInformationFacts :=
  {
    possibleEffectOnManagementControl := bits[offset + 0]!
    informationAboutExecutionOrSuspension := bits[offset + 1]!
    tradeInSpecificSecuritiesRelatedToShares := bits[offset + 2]!
    usedInTrade := bits[offset + 3]!
    enabledAnotherToUseInTrade := bits[offset + 4]!
    actorIsBulkInitiator := bits[offset + 5]!
    recognizedNoIntentToUse := bits[offset + 6]!
  }

private def renderBulkInformationFacts (f : BulkInformationFacts) : String :=
  "{" ++ String.intercalate ", " [
    "possibleEffectOnManagementControl=" ++ (toString f.possibleEffectOnManagementControl),
    "informationAboutExecutionOrSuspension=" ++ (toString f.informationAboutExecutionOrSuspension),
    "tradeInSpecificSecuritiesRelatedToShares=" ++ (toString f.tradeInSpecificSecuritiesRelatedToShares),
    "usedInTrade=" ++ (toString f.usedInTrade),
    "enabledAnotherToUseInTrade=" ++ (toString f.enabledAnotherToUseInTrade),
    "actorIsBulkInitiator=" ++ (toString f.actorIsBulkInitiator),
    "recognizedNoIntentToUse=" ++ (toString f.recognizedNoIntentToUse)
  ] ++ "}"

private def inputs_itemOneRole : List (RoleFacts) :=
  (allBits 10).map fun bits => makeRoleFacts bits (0)

private def cmp_itemOneRole : Comparison :=
  compareInputs "itemOneRole" true inputs_itemOneRole
    (fun f => (itemOneRole f, Alt.itemOneRole f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderRoleFacts f)])

#eval emit cmp_itemOneRole

private def inputs_itemTwoRole : List (RoleFacts) :=
  (allBits 10).map fun bits => makeRoleFacts bits (0)

private def cmp_itemTwoRole : Comparison :=
  compareInputs "itemTwoRole" true inputs_itemTwoRole
    (fun f => (itemTwoRole f, Alt.itemTwoRole f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderRoleFacts f)])

#eval emit cmp_itemTwoRole

private def inputs_itemThreeRole : List (RoleFacts) :=
  (allBits 10).map fun bits => makeRoleFacts bits (0)

private def cmp_itemThreeRole : Comparison :=
  compareInputs "itemThreeRole" true inputs_itemThreeRole
    (fun f => (itemThreeRole f, Alt.itemThreeRole f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderRoleFacts f)])

#eval emit cmp_itemThreeRole

private def inputs_itemFourRole : List (RoleFacts) :=
  (allBits 10).map fun bits => makeRoleFacts bits (0)

private def cmp_itemFourRole : Comparison :=
  compareInputs "itemFourRole" true inputs_itemFourRole
    (fun f => (itemFourRole f, Alt.itemFourRole f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderRoleFacts f)])

#eval emit cmp_itemFourRole

private def inputs_itemFiveRole : List (RoleFacts) :=
  (allBits 10).map fun bits => makeRoleFacts bits (0)

private def cmp_itemFiveRole : Comparison :=
  compareInputs "itemFiveRole" true inputs_itemFiveRole
    (fun f => (itemFiveRole f, Alt.itemFiveRole f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderRoleFacts f)])

#eval emit cmp_itemFiveRole

private def inputs_currentInsider : List (RoleFacts) :=
  (allBits 10).map fun bits => makeRoleFacts bits (0)

private def cmp_currentInsider : Comparison :=
  compareInputs "currentInsider" true inputs_currentInsider
    (fun f => (currentInsider f, Alt.currentInsider f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderRoleFacts f)])

#eval emit cmp_currentInsider

-- Numeric samples include every printed number in the bound nodes (also citations and amendment dates).
private def inputs_underOneYear : List (Nat) :=
  [0, 1, 2, 3, 4, 5, 6, 7, 11, 12, 13, 27, 28, 29, 118, 119, 120, 132, 133, 134, 148, 149, 150, 442, 443, 444, 2008, 2009, 2010, 2012, 2013, 2014, 2025, 2026, 2027]

private def cmp_underOneYear : Comparison :=
  compareInputs "underOneYear" false inputs_underOneYear
    (fun completedYearsSinceCeasing => (underOneYear completedYearsSinceCeasing, Alt.underOneYear completedYearsSinceCeasing))
    (fun completedYearsSinceCeasing => String.intercalate ", " [
        "completedYearsSinceCeasing=" ++ (toString completedYearsSinceCeasing)])

#eval emit cmp_underOneYear

private def inputs_formerInsider : List (FormerRoleFacts) :=
  (allBits 2).map fun bits => makeFormerRoleFacts bits (0)

private def cmp_formerInsider : Comparison :=
  compareInputs "formerInsider" true inputs_formerInsider
    (fun f => (formerInsider f, Alt.formerInsider f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderFormerRoleFacts f)])

#eval emit cmp_formerInsider

private def inputs_currentOrFormerInsider : List (RoleFacts × FormerRoleFacts) :=
  (allBits 12).map fun bits => (makeRoleFacts bits (0), makeFormerRoleFacts bits (10))

private def cmp_currentOrFormerInsider : Comparison :=
  compareInputs "currentOrFormerInsider" true inputs_currentOrFormerInsider
    (fun (current, former) => (currentOrFormerInsider current former, Alt.currentOrFormerInsider current former))
    (fun (current, former) => String.intercalate ", " [
        "current=" ++ (renderRoleFacts current),
        "former=" ++ (renderFormerRoleFacts former)])

#eval emit cmp_currentOrFormerInsider

private def inputs_paragraphOneRecipient : List (SubjectFacts) :=
  (nearBits 27).map fun bits => makeSubjectFacts bits (0)

private def cmp_paragraphOneRecipient : Comparison :=
  compareInputs "paragraphOneRecipient" false inputs_paragraphOneRecipient
    (fun f => (paragraphOneRecipient f, Alt.paragraphOneRecipient f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderSubjectFacts f)])

#eval emit cmp_paragraphOneRecipient

private def inputs_paragraphTwoRecipient : List (SubjectFacts) :=
  (nearBits 27).map fun bits => makeSubjectFacts bits (0)

private def cmp_paragraphTwoRecipient : Comparison :=
  compareInputs "paragraphTwoRecipient" false inputs_paragraphTwoRecipient
    (fun f => (paragraphTwoRecipient f, Alt.paragraphTwoRecipient f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderSubjectFacts f)])

#eval emit cmp_paragraphTwoRecipient

private def inputs_paragraphThreeRecipient : List (SubjectFacts) :=
  (nearBits 27).map fun bits => makeSubjectFacts bits (0)

private def cmp_paragraphThreeRecipient : Comparison :=
  compareInputs "paragraphThreeRecipient" false inputs_paragraphThreeRecipient
    (fun f => (paragraphThreeRecipient f, Alt.paragraphThreeRecipient f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderSubjectFacts f)])

#eval emit cmp_paragraphThreeRecipient

private def inputs_paragraphOneSubject : List (SubjectFacts) :=
  (nearBits 27).map fun bits => makeSubjectFacts bits (0)

private def cmp_paragraphOneSubject : Comparison :=
  compareInputs "paragraphOneSubject" false inputs_paragraphOneSubject
    (fun f => (paragraphOneSubject f, Alt.paragraphOneSubject f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderSubjectFacts f)])

#eval emit cmp_paragraphOneSubject

private def inputs_paragraphTwoSubject : List (SubjectFacts) :=
  (nearBits 27).map fun bits => makeSubjectFacts bits (0)

private def cmp_paragraphTwoSubject : Comparison :=
  compareInputs "paragraphTwoSubject" false inputs_paragraphTwoSubject
    (fun f => (paragraphTwoSubject f, Alt.paragraphTwoSubject f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderSubjectFacts f)])

#eval emit cmp_paragraphTwoSubject

private def inputs_paragraphThreeSubject : List (SubjectFacts) :=
  (nearBits 27).map fun bits => makeSubjectFacts bits (0)

private def cmp_paragraphThreeSubject : Comparison :=
  compareInputs "paragraphThreeSubject" false inputs_paragraphThreeSubject
    (fun f => (paragraphThreeSubject f, Alt.paragraphThreeSubject f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderSubjectFacts f)])

#eval emit cmp_paragraphThreeSubject

private def inputs_businessTransferCombination : List (CombinationFacts) :=
  (allBits 7).map fun bits => makeCombinationFacts bits (0)

private def cmp_businessTransferCombination : Comparison :=
  compareInputs "businessTransferCombination" true inputs_businessTransferCombination
    (fun f => (businessTransferCombination f, Alt.businessTransferCombination f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderCombinationFacts f)])

#eval emit cmp_businessTransferCombination

private def inputs_assetTransferCombination : List (CombinationFacts) :=
  (allBits 7).map fun bits => makeCombinationFacts bits (0)

private def cmp_assetTransferCombination : Comparison :=
  compareInputs "assetTransferCombination" true inputs_assetTransferCombination
    (fun f => (assetTransferCombination f, Alt.assetTransferCombination f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderCombinationFacts f)])

#eval emit cmp_assetTransferCombination

private def inputs_contributionCombination : List (CombinationFacts) :=
  (allBits 7).map fun bits => makeCombinationFacts bits (0)

private def cmp_contributionCombination : Comparison :=
  compareInputs "contributionCombination" true inputs_contributionCombination
    (fun f => (contributionCombination f, Alt.contributionCombination f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderCombinationFacts f)])

#eval emit cmp_contributionCombination

private def inputs_qualifyingCombination : List (CombinationFacts) :=
  (allBits 7).map fun bits => makeCombinationFacts bits (0)

private def cmp_qualifyingCombination : Comparison :=
  compareInputs "qualifyingCombination" true inputs_qualifyingCombination
    (fun f => (qualifyingCombination f, Alt.qualifyingCombination f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderCombinationFacts f)])

#eval emit cmp_qualifyingCombination

-- Numeric samples include every printed number in the bound nodes (also citations and amendment dates).
private def inputs_withinSixMonths : List (Nat × Bool) :=
  (allBits 1).flatMap fun bits =>
    ([0, 1, 2, 3, 4, 5, 6, 7, 11, 12, 13, 27, 28, 29, 118, 119, 120, 442, 443, 444, 2008, 2009, 2010, 2012, 2013, 2014, 2025, 2026, 2027] : List Nat).map fun completedMonths => (completedMonths, bits[0]!)

private def cmp_withinSixMonths : Comparison :=
  compareInputs "withinSixMonths" false inputs_withinSixMonths
    (fun (completedMonths, beyondExactAnniversary) => (withinSixMonths completedMonths beyondExactAnniversary, Alt.withinSixMonths completedMonths beyondExactAnniversary))
    (fun (completedMonths, beyondExactAnniversary) => String.intercalate ", " [
        "completedMonths=" ++ (toString completedMonths),
        "beyondExactAnniversary=" ++ (toString beyondExactAnniversary)])

#eval emit cmp_withinSixMonths

private def inputs_listedOrScheduledIssuer : List (IssuerFacts) :=
  (allBits 13).map fun bits => makeIssuerFacts bits (0)

private def cmp_listedOrScheduledIssuer : Comparison :=
  compareInputs "listedOrScheduledIssuer" true inputs_listedOrScheduledIssuer
    (fun f => (listedOrScheduledIssuer f, Alt.listedOrScheduledIssuer f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderIssuerFacts f)])

#eval emit cmp_listedOrScheduledIssuer

-- Numeric samples include every printed number in the bound nodes (also citations and amendment dates).
private def inputs_documentDayElapsed : List (Nat) :=
  [0, 1, 2]

private def cmp_documentDayElapsed : Comparison :=
  compareInputs "documentDayElapsed" false inputs_documentDayElapsed
    (fun completedStatutoryDaysSincePlacement => (documentDayElapsed completedStatutoryDaysSincePlacement, Alt.documentDayElapsed completedStatutoryDaysSincePlacement))
    (fun completedStatutoryDaysSincePlacement => String.intercalate ", " [
        "completedStatutoryDaysSincePlacement=" ++ (toString completedStatutoryDaysSincePlacement)])

#eval emit cmp_documentDayElapsed

-- Numeric samples include every printed number in the bound nodes (also citations and amendment dates).
private def inputs_electronicThreeHoursElapsed : List (Nat) :=
  [0, 1, 2, 3, 4]

private def cmp_electronicThreeHoursElapsed : Comparison :=
  compareInputs "electronicThreeHoursElapsed" false inputs_electronicThreeHoursElapsed
    (fun completedHoursSincePublication => (electronicThreeHoursElapsed completedHoursSincePublication, Alt.electronicThreeHoursElapsed completedHoursSincePublication))
    (fun completedHoursSincePublication => String.intercalate ", " [
        "completedHoursSincePublication=" ++ (toString completedHoursSincePublication)])

#eval emit cmp_electronicThreeHoursElapsed

-- Numeric samples include every printed number in the bound nodes (also citations and amendment dates).
private def inputs_newspaperSixHoursElapsed : List (Nat) :=
  [0, 1, 2, 3, 4, 5, 6, 7]

private def cmp_newspaperSixHoursElapsed : Comparison :=
  compareInputs "newspaperSixHoursElapsed" false inputs_newspaperSixHoursElapsed
    (fun completedHoursSinceRelevantStart => (newspaperSixHoursElapsed completedHoursSinceRelevantStart, Alt.newspaperSixHoursElapsed completedHoursSinceRelevantStart))
    (fun completedHoursSinceRelevantStart => String.intercalate ", " [
        "completedHoursSinceRelevantStart=" ++ (toString completedHoursSinceRelevantStart)])

#eval emit cmp_newspaperSixHoursElapsed

-- Numeric samples include every printed number in the bound nodes (also citations and amendment dates).
private def inputs_twoOrMoreNewspapers : List (Nat) :=
  [0, 1, 2, 3, 4, 5, 6, 7]

private def cmp_twoOrMoreNewspapers : Comparison :=
  compareInputs "twoOrMoreNewspapers" false inputs_twoOrMoreNewspapers
    (fun qualifyingNewspaperCount => (twoOrMoreNewspapers qualifyingNewspaperCount, Alt.twoOrMoreNewspapers qualifyingNewspaperCount))
    (fun qualifyingNewspaperCount => String.intercalate ", " [
        "qualifyingNewspaperCount=" ++ (toString qualifyingNewspaperCount)])

#eval emit cmp_twoOrMoreNewspapers

-- Numeric samples include every printed number in the bound nodes (also citations and amendment dates).
private def inputs_terrestrialSixHoursElapsed : List (Nat) :=
  [0, 3, 4, 5, 6, 7]

private def cmp_terrestrialSixHoursElapsed : Comparison :=
  compareInputs "terrestrialSixHoursElapsed" false inputs_terrestrialSixHoursElapsed
    (fun completedHoursSinceBroadcast => (terrestrialSixHoursElapsed completedHoursSinceBroadcast, Alt.terrestrialSixHoursElapsed completedHoursSinceBroadcast))
    (fun completedHoursSinceBroadcast => String.intercalate ", " [
        "completedHoursSinceBroadcast=" ++ (toString completedHoursSinceBroadcast)])

#eval emit cmp_terrestrialSixHoursElapsed

-- Numeric samples include every printed number in the bound nodes (also citations and amendment dates).
private def inputs_yonhapSixHoursElapsed : List (Nat) :=
  [0, 4, 5, 6, 7]

private def cmp_yonhapSixHoursElapsed : Comparison :=
  compareInputs "yonhapSixHoursElapsed" false inputs_yonhapSixHoursElapsed
    (fun completedHoursSinceProvision => (yonhapSixHoursElapsed completedHoursSinceProvision, Alt.yonhapSixHoursElapsed completedHoursSinceProvision))
    (fun completedHoursSinceProvision => String.intercalate ", " [
        "completedHoursSinceProvision=" ++ (toString completedHoursSinceProvision)])

#eval emit cmp_yonhapSixHoursElapsed

private def inputs_documentDisclosure : List (Bool × Bool) :=
  (allBits 2).map fun bits => (bits[0]!, bits[1]!)

private def cmp_documentDisclosure : Comparison :=
  compareInputs "documentDisclosure" true inputs_documentDisclosure
    (fun (reportedAndProperlyPlaced, dayElapsed) => (documentDisclosure reportedAndProperlyPlaced dayElapsed, Alt.documentDisclosure reportedAndProperlyPlaced dayElapsed))
    (fun (reportedAndProperlyPlaced, dayElapsed) => String.intercalate ", " [
        "reportedAndProperlyPlaced=" ++ (toString reportedAndProperlyPlaced),
        "dayElapsed=" ++ (toString dayElapsed)])

#eval emit cmp_documentDisclosure

private def inputs_electronicDisclosure : List (Bool × Bool) :=
  (allBits 2).map fun bits => (bits[0]!, bits[1]!)

private def cmp_electronicDisclosure : Comparison :=
  compareInputs "electronicDisclosure" true inputs_electronicDisclosure
    (fun (commissionOrExchangeMediumPublished, threeHoursElapsed) => (electronicDisclosure commissionOrExchangeMediumPublished threeHoursElapsed, Alt.electronicDisclosure commissionOrExchangeMediumPublished threeHoursElapsed))
    (fun (commissionOrExchangeMediumPublished, threeHoursElapsed) => String.intercalate ", " [
        "commissionOrExchangeMediumPublished=" ++ (toString commissionOrExchangeMediumPublished),
        "threeHoursElapsed=" ++ (toString threeHoursElapsed)])

#eval emit cmp_electronicDisclosure

private def inputs_newspaperDisclosure : List (Bool × Bool × Bool × Bool × Bool) :=
  (allBits 5).map fun bits => (bits[0]!, bits[1]!, bits[2]!, bits[3]!, bits[4]!)

private def cmp_newspaperDisclosure : Comparison :=
  compareInputs "newspaperDisclosure" true inputs_newspaperDisclosure
    (fun (qualifyingNationwideNewspapers, atLeastTwo, electronicPeriodical, printSixHoursElapsed, electronicSixHoursElapsed) => (newspaperDisclosure qualifyingNationwideNewspapers atLeastTwo electronicPeriodical printSixHoursElapsed electronicSixHoursElapsed, Alt.newspaperDisclosure qualifyingNationwideNewspapers atLeastTwo electronicPeriodical printSixHoursElapsed electronicSixHoursElapsed))
    (fun (qualifyingNationwideNewspapers, atLeastTwo, electronicPeriodical, printSixHoursElapsed, electronicSixHoursElapsed) => String.intercalate ", " [
        "qualifyingNationwideNewspapers=" ++ (toString qualifyingNationwideNewspapers),
        "atLeastTwo=" ++ (toString atLeastTwo),
        "electronicPeriodical=" ++ (toString electronicPeriodical),
        "printSixHoursElapsed=" ++ (toString printSixHoursElapsed),
        "electronicSixHoursElapsed=" ++ (toString electronicSixHoursElapsed)])

#eval emit cmp_newspaperDisclosure

private def inputs_terrestrialDisclosure : List (Bool × Bool) :=
  (allBits 2).map fun bits => (bits[0]!, bits[1]!)

private def cmp_terrestrialDisclosure : Comparison :=
  compareInputs "terrestrialDisclosure" true inputs_terrestrialDisclosure
    (fun (nationwideTerrestrialBroadcast, sixHoursElapsed) => (terrestrialDisclosure nationwideTerrestrialBroadcast sixHoursElapsed, Alt.terrestrialDisclosure nationwideTerrestrialBroadcast sixHoursElapsed))
    (fun (nationwideTerrestrialBroadcast, sixHoursElapsed) => String.intercalate ", " [
        "nationwideTerrestrialBroadcast=" ++ (toString nationwideTerrestrialBroadcast),
        "sixHoursElapsed=" ++ (toString sixHoursElapsed)])

#eval emit cmp_terrestrialDisclosure

private def inputs_yonhapDisclosure : List (Bool × Bool) :=
  (allBits 2).map fun bits => (bits[0]!, bits[1]!)

private def cmp_yonhapDisclosure : Comparison :=
  compareInputs "yonhapDisclosure" true inputs_yonhapDisclosure
    (fun (providedViaYonhap, sixHoursElapsed) => (yonhapDisclosure providedViaYonhap sixHoursElapsed, Alt.yonhapDisclosure providedViaYonhap sixHoursElapsed))
    (fun (providedViaYonhap, sixHoursElapsed) => String.intercalate ", " [
        "providedViaYonhap=" ++ (toString providedViaYonhap),
        "sixHoursElapsed=" ++ (toString sixHoursElapsed)])

#eval emit cmp_yonhapDisclosure

private def inputs_disclosureMethodElapsed : List (DisclosureMethodFacts) :=
  (allBits 13).map fun bits => makeDisclosureMethodFacts bits (0)

private def cmp_disclosureMethodElapsed : Comparison :=
  compareInputs "disclosureMethodElapsed" true inputs_disclosureMethodElapsed
    (fun f => (disclosureMethodElapsed f, Alt.disclosureMethodElapsed f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderDisclosureMethodFacts f)])

#eval emit cmp_disclosureMethodElapsed

private def inputs_corporateDisclosureEvent : List (DisclosureEvent) :=
  (nearBits 17).map fun bits => makeDisclosureEvent bits (0)

private def cmp_corporateDisclosureEvent : Comparison :=
  compareInputs "corporateDisclosureEvent" false inputs_corporateDisclosureEvent
    (fun f => (corporateDisclosureEvent f, Alt.corporateDisclosureEvent f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderDisclosureEvent f)])

#eval emit cmp_corporateDisclosureEvent

private def inputs_tenderDisclosureEvent : List (DisclosureEvent) :=
  (nearBits 17).map fun bits => makeDisclosureEvent bits (0)

private def cmp_tenderDisclosureEvent : Comparison :=
  compareInputs "tenderDisclosureEvent" false inputs_tenderDisclosureEvent
    (fun f => (tenderDisclosureEvent f, Alt.tenderDisclosureEvent f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderDisclosureEvent f)])

#eval emit cmp_tenderDisclosureEvent

private def inputs_bulkDisclosureEvent : List (DisclosureEvent) :=
  (nearBits 17).map fun bits => makeDisclosureEvent bits (0)

private def cmp_bulkDisclosureEvent : Comparison :=
  compareInputs "bulkDisclosureEvent" false inputs_bulkDisclosureEvent
    (fun f => (bulkDisclosureEvent f, Alt.bulkDisclosureEvent f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderDisclosureEvent f)])

#eval emit cmp_bulkDisclosureEvent

private def inputs_corporatePublished : List (List DisclosureEvent) :=
  ([0, 1, 2] : List Nat).flatMap fun len =>
    let total := 0 + 17 * len
    (if total ≤ 16 then allBits total else nearBits total).map fun bits =>
      ((List.range len).map (fun i => makeDisclosureEvent bits (0 + 17 * i)))

private def cmp_corporatePublished : Comparison :=
  compareInputs "corporatePublished" false inputs_corporatePublished
    (fun events => (corporatePublished events, Alt.corporatePublished events))
    (fun events => String.intercalate ", " [
        "events=" ++ (("[" ++ String.intercalate "; " (events.map renderDisclosureEvent) ++ "]"))])

#eval emit cmp_corporatePublished

private def inputs_tenderPublished : List (List DisclosureEvent) :=
  ([0, 1, 2] : List Nat).flatMap fun len =>
    let total := 0 + 17 * len
    (if total ≤ 16 then allBits total else nearBits total).map fun bits =>
      ((List.range len).map (fun i => makeDisclosureEvent bits (0 + 17 * i)))

private def cmp_tenderPublished : Comparison :=
  compareInputs "tenderPublished" false inputs_tenderPublished
    (fun events => (tenderPublished events, Alt.tenderPublished events))
    (fun events => String.intercalate ", " [
        "events=" ++ (("[" ++ String.intercalate "; " (events.map renderDisclosureEvent) ++ "]"))])

#eval emit cmp_tenderPublished

private def inputs_bulkPublished : List (List DisclosureEvent) :=
  ([0, 1, 2] : List Nat).flatMap fun len =>
    let total := 0 + 17 * len
    (if total ≤ 16 then allBits total else nearBits total).map fun bits =>
      ((List.range len).map (fun i => makeDisclosureEvent bits (0 + 17 * i)))

private def cmp_bulkPublished : Comparison :=
  compareInputs "bulkPublished" false inputs_bulkPublished
    (fun events => (bulkPublished events, Alt.bulkPublished events))
    (fun events => String.intercalate ", " [
        "events=" ++ (("[" ++ String.intercalate "; " (events.map renderDisclosureEvent) ++ "]"))])

#eval emit cmp_bulkPublished

private def inputs_bulkPurposeRequirement : List (Bool × Bool) :=
  (allBits 2).map fun bits => (bits[0]!, bits[1]!)

private def cmp_bulkPurposeRequirement : Comparison :=
  compareInputs "bulkPurposeRequirement" true inputs_bulkPurposeRequirement
    (fun (acquisition, purposeUnderDecree154ParagraphOne) => (bulkPurposeRequirement acquisition purposeUnderDecree154ParagraphOne, Alt.bulkPurposeRequirement acquisition purposeUnderDecree154ParagraphOne))
    (fun (acquisition, purposeUnderDecree154ParagraphOne) => String.intercalate ", " [
        "acquisition=" ++ (toString acquisition),
        "purposeUnderDecree154ParagraphOne=" ++ (toString purposeUnderDecree154ParagraphOne)])

#eval emit cmp_bulkPurposeRequirement

private def inputs_qualifyingBulkTransaction : List (BulkTransactionFacts) :=
  (allBits 5).map fun bits => makeBulkTransactionFacts bits (0)

private def cmp_qualifyingBulkTransaction : Comparison :=
  compareInputs "qualifyingBulkTransaction" true inputs_qualifyingBulkTransaction
    (fun f => (qualifyingBulkTransaction f, Alt.qualifyingBulkTransaction f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderBulkTransactionFacts f)])

#eval emit cmp_qualifyingBulkTransaction

private def inputs_advancePurposeOnly : List (AdvanceInformationFacts) :=
  (allBits 4).map fun bits => makeAdvanceInformationFacts bits (0)

private def cmp_advancePurposeOnly : Comparison :=
  compareInputs "advancePurposeOnly" true inputs_advancePurposeOnly
    (fun f => (advancePurposeOnly f, Alt.advancePurposeOnly f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderAdvanceInformationFacts f)])

#eval emit cmp_advancePurposeOnly

private def inputs_advanceInformationException : List (AdvanceInformationFacts) :=
  (allBits 4).map fun bits => makeAdvanceInformationFacts bits (0)

private def cmp_advanceInformationException : Comparison :=
  compareInputs "advanceInformationException" true inputs_advanceInformationException
    (fun f => (advanceInformationException f, Alt.advanceInformationException f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderAdvanceInformationFacts f)])

#eval emit cmp_advanceInformationException

private def inputs_corporateException : List (Bool × AdvanceInformationFacts) :=
  (allBits 5).map fun bits => (bits[0]!, makeAdvanceInformationFacts bits (1))

private def cmp_corporateException : Comparison :=
  compareInputs "corporateException" true inputs_corporateException
    (fun (providedUnderAct119_3And119_4ParagraphOneTwo, f) => (corporateException providedUnderAct119_3And119_4ParagraphOneTwo f, Alt.corporateException providedUnderAct119_3And119_4ParagraphOneTwo f))
    (fun (providedUnderAct119_3And119_4ParagraphOneTwo, f) => String.intercalate ", " [
        "providedUnderAct119_3And119_4ParagraphOneTwo=" ++ (toString providedUnderAct119_3And119_4ParagraphOneTwo),
        "f=" ++ (renderAdvanceInformationFacts f)])

#eval emit cmp_corporateException

private def inputs_paragraphOneConditions : List (SubjectFacts × IssuerFacts × CorporateInformationFacts × List DisclosureEvent × AdvanceInformationFacts) :=
  ([0, 1, 2] : List Nat).flatMap fun len =>
    let total := 50 + 17 * len
    (if total ≤ 16 then allBits total else nearBits total).map fun bits =>
      (makeSubjectFacts bits (0), makeIssuerFacts bits (27), makeCorporateInformationFacts bits (40), ((List.range len).map (fun i => makeDisclosureEvent bits (50 + 17 * i))), makeAdvanceInformationFacts bits (46))

private def cmp_paragraphOneConditions : Comparison :=
  compareInputs "paragraphOneConditions" false inputs_paragraphOneConditions
    (fun (subject, issuer, f, events, advance) => (paragraphOneConditions subject issuer f events advance, Alt.paragraphOneConditions subject issuer f events advance))
    (fun (subject, issuer, f, events, advance) => String.intercalate ", " [
        "subject=" ++ (renderSubjectFacts subject),
        "issuer=" ++ (renderIssuerFacts issuer),
        "f=" ++ (renderCorporateInformationFacts f),
        "events=" ++ (("[" ++ String.intercalate "; " (events.map renderDisclosureEvent) ++ "]")),
        "advance=" ++ (renderAdvanceInformationFacts advance)])

#eval emit cmp_paragraphOneConditions

private def inputs_tenderException : List (TenderInformationFacts) :=
  (allBits 7).map fun bits => makeTenderInformationFacts bits (0)

private def cmp_tenderException : Comparison :=
  compareInputs "tenderException" true inputs_tenderException
    (fun f => (tenderException f, Alt.tenderException f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderTenderInformationFacts f)])

#eval emit cmp_tenderException

private def inputs_paragraphTwoConditions : List (SubjectFacts × TenderInformationFacts × List DisclosureEvent) :=
  ([0, 1, 2] : List Nat).flatMap fun len =>
    let total := 34 + 17 * len
    (if total ≤ 16 then allBits total else nearBits total).map fun bits =>
      (makeSubjectFacts bits (0), makeTenderInformationFacts bits (27), ((List.range len).map (fun i => makeDisclosureEvent bits (34 + 17 * i))))

private def cmp_paragraphTwoConditions : Comparison :=
  compareInputs "paragraphTwoConditions" false inputs_paragraphTwoConditions
    (fun (subject, f, events) => (paragraphTwoConditions subject f events, Alt.paragraphTwoConditions subject f events))
    (fun (subject, f, events) => String.intercalate ", " [
        "subject=" ++ (renderSubjectFacts subject),
        "f=" ++ (renderTenderInformationFacts f),
        "events=" ++ (("[" ++ String.intercalate "; " (events.map renderDisclosureEvent) ++ "]"))])

#eval emit cmp_paragraphTwoConditions

private def inputs_bulkException : List (BulkInformationFacts) :=
  (allBits 7).map fun bits => makeBulkInformationFacts bits (0)

private def cmp_bulkException : Comparison :=
  compareInputs "bulkException" true inputs_bulkException
    (fun f => (bulkException f, Alt.bulkException f))
    (fun f => String.intercalate ", " [
        "f=" ++ (renderBulkInformationFacts f)])

#eval emit cmp_bulkException

private def inputs_paragraphThreeConditions : List (SubjectFacts × BulkTransactionFacts × BulkInformationFacts × List DisclosureEvent) :=
  ([0, 1, 2] : List Nat).flatMap fun len =>
    let total := 39 + 17 * len
    (if total ≤ 16 then allBits total else nearBits total).map fun bits =>
      (makeSubjectFacts bits (0), makeBulkTransactionFacts bits (27), makeBulkInformationFacts bits (32), ((List.range len).map (fun i => makeDisclosureEvent bits (39 + 17 * i))))

private def cmp_paragraphThreeConditions : Comparison :=
  compareInputs "paragraphThreeConditions" false inputs_paragraphThreeConditions
    (fun (subject, transaction, f, events) => (paragraphThreeConditions subject transaction f events, Alt.paragraphThreeConditions subject transaction f events))
    (fun (subject, transaction, f, events) => String.intercalate ", " [
        "subject=" ++ (renderSubjectFacts subject),
        "transaction=" ++ (renderBulkTransactionFacts transaction),
        "f=" ++ (renderBulkInformationFacts f),
        "events=" ++ (("[" ++ String.intercalate "; " (events.map renderDisclosureEvent) ++ "]"))])

#eval emit cmp_paragraphThreeConditions

#eval emitTotal [
  cmp_itemOneRole,
  cmp_itemTwoRole,
  cmp_itemThreeRole,
  cmp_itemFourRole,
  cmp_itemFiveRole,
  cmp_currentInsider,
  cmp_underOneYear,
  cmp_formerInsider,
  cmp_currentOrFormerInsider,
  cmp_paragraphOneRecipient,
  cmp_paragraphTwoRecipient,
  cmp_paragraphThreeRecipient,
  cmp_paragraphOneSubject,
  cmp_paragraphTwoSubject,
  cmp_paragraphThreeSubject,
  cmp_businessTransferCombination,
  cmp_assetTransferCombination,
  cmp_contributionCombination,
  cmp_qualifyingCombination,
  cmp_withinSixMonths,
  cmp_listedOrScheduledIssuer,
  cmp_documentDayElapsed,
  cmp_electronicThreeHoursElapsed,
  cmp_newspaperSixHoursElapsed,
  cmp_twoOrMoreNewspapers,
  cmp_terrestrialSixHoursElapsed,
  cmp_yonhapSixHoursElapsed,
  cmp_documentDisclosure,
  cmp_electronicDisclosure,
  cmp_newspaperDisclosure,
  cmp_terrestrialDisclosure,
  cmp_yonhapDisclosure,
  cmp_disclosureMethodElapsed,
  cmp_corporateDisclosureEvent,
  cmp_tenderDisclosureEvent,
  cmp_bulkDisclosureEvent,
  cmp_corporatePublished,
  cmp_tenderPublished,
  cmp_bulkPublished,
  cmp_bulkPurposeRequirement,
  cmp_qualifyingBulkTransaction,
  cmp_advancePurposeOnly,
  cmp_advanceInformationException,
  cmp_corporateException,
  cmp_paragraphOneConditions,
  cmp_tenderException,
  cmp_paragraphTwoConditions,
  cmp_bulkException,
  cmp_paragraphThreeConditions
] 0

end KR.Act_010513.Art_174.Cmp
