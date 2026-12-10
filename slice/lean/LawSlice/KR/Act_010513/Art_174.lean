/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=174 block_sha256=2e8aa3c523cfed23139f022356b55d940a074e2f6a60598610a6c5a324b919b6
@source law_id=010817 mst=292487 ef_yd=20261209 article=201 block_sha256=cf86bf161b45002fd5126ca5fad8dbe2b5c664b026d4f9925221efb04f493cf4
@source law_id=010817 mst=292487 ef_yd=20261209 article=201_2 block_sha256=c187e7b610790732f24cf98d8390f7af850a59cfb0bde9f8892fa31eecaa8cd7
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_174

structure RoleFacts where
  principalAffiliateOfficerEmployeeOrAgent : Bool
  learnedThroughDuties : Bool
  majorShareholderOfPrincipalOrAffiliate : Bool
  learnedDuringExerciseOfRights : Bool
  statutoryAuthorityOverPrincipal : Bool
  learnedDuringExerciseOfAuthority : Bool
  contractWithPrincipalOrNegotiating : Bool
  learnedDuringContractConclusionNegotiationOrPerformance : Bool
  representativeOrEmployeeOrCorporateOfficerOfAnyItemTwoToFourParty : Bool
  learnedThroughRepresentativeOrEmployeeDuties : Bool
  deriving Inhabited

def itemOneRole (f : RoleFacts) : Bool :=
  f.principalAffiliateOfficerEmployeeOrAgent && f.learnedThroughDuties

example : itemOneRole { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } = true := by decide
example : itemOneRole { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true } = false := by decide
example : itemOneRole { (default : RoleFacts) with learnedThroughDuties := true } = false := by decide

def itemTwoRole (f : RoleFacts) : Bool :=
  f.majorShareholderOfPrincipalOrAffiliate && f.learnedDuringExerciseOfRights

example : itemTwoRole { (default : RoleFacts) with majorShareholderOfPrincipalOrAffiliate := true, learnedDuringExerciseOfRights := true } = true := by decide
example : itemTwoRole { (default : RoleFacts) with majorShareholderOfPrincipalOrAffiliate := true } = false := by decide
example : itemTwoRole { (default : RoleFacts) with learnedDuringExerciseOfRights := true } = false := by decide

def itemThreeRole (f : RoleFacts) : Bool :=
  f.statutoryAuthorityOverPrincipal && f.learnedDuringExerciseOfAuthority

example : itemThreeRole { (default : RoleFacts) with statutoryAuthorityOverPrincipal := true, learnedDuringExerciseOfAuthority := true } = true := by decide
example : itemThreeRole { (default : RoleFacts) with statutoryAuthorityOverPrincipal := true } = false := by decide
example : itemThreeRole { (default : RoleFacts) with learnedDuringExerciseOfAuthority := true } = false := by decide

def itemFourRole (f : RoleFacts) : Bool :=
  f.contractWithPrincipalOrNegotiating && f.learnedDuringContractConclusionNegotiationOrPerformance

example : itemFourRole { (default : RoleFacts) with contractWithPrincipalOrNegotiating := true, learnedDuringContractConclusionNegotiationOrPerformance := true } = true := by decide
example : itemFourRole { (default : RoleFacts) with contractWithPrincipalOrNegotiating := true } = false := by decide
example : itemFourRole { (default : RoleFacts) with learnedDuringContractConclusionNegotiationOrPerformance := true } = false := by decide

def itemFiveRole (f : RoleFacts) : Bool :=
  f.representativeOrEmployeeOrCorporateOfficerOfAnyItemTwoToFourParty && f.learnedThroughRepresentativeOrEmployeeDuties

example : itemFiveRole { (default : RoleFacts) with representativeOrEmployeeOrCorporateOfficerOfAnyItemTwoToFourParty := true, learnedThroughRepresentativeOrEmployeeDuties := true } = true := by decide
example : itemFiveRole { (default : RoleFacts) with representativeOrEmployeeOrCorporateOfficerOfAnyItemTwoToFourParty := true } = false := by decide
example : itemFiveRole { (default : RoleFacts) with learnedThroughRepresentativeOrEmployeeDuties := true } = false := by decide

def currentInsider (f : RoleFacts) : Bool :=
  itemOneRole f ||
  itemTwoRole f ||
  itemThreeRole f ||
  itemFourRole f ||
  itemFiveRole f

example : currentInsider { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } = true := by decide
example : currentInsider (default : RoleFacts) = false := by decide
example : currentInsider { (default : RoleFacts) with representativeOrEmployeeOrCorporateOfficerOfAnyItemTwoToFourParty := true, learnedThroughRepresentativeOrEmployeeDuties := true } = true := by decide

def underOneYear (completedYearsSinceCeasing : Nat) : Bool :=
  decide (completedYearsSinceCeasing < 1)

example : underOneYear 0 = true := by decide
example : underOneYear 1 = false := by decide
example : underOneYear 2 = false := by decide

structure FormerRoleFacts where
  previouslyQualifiedItemOneToFive : Bool
  underOneYearSinceCeasing : Bool
  deriving Inhabited

def formerInsider (f : FormerRoleFacts) : Bool :=
  f.previouslyQualifiedItemOneToFive && f.underOneYearSinceCeasing

example : formerInsider { (default : FormerRoleFacts) with previouslyQualifiedItemOneToFive := true, underOneYearSinceCeasing := true } = true := by decide
example : formerInsider { (default : FormerRoleFacts) with previouslyQualifiedItemOneToFive := true } = false := by decide

def currentOrFormerInsider (current : RoleFacts) (former : FormerRoleFacts) : Bool :=
  currentInsider current || formerInsider former

example : currentOrFormerInsider (default : RoleFacts) { (default : FormerRoleFacts) with previouslyQualifiedItemOneToFive := true, underOneYearSinceCeasing := true } = true := by decide
example : currentOrFormerInsider (default : RoleFacts) (default : FormerRoleFacts) = false := by decide
example : currentOrFormerInsider { (default : RoleFacts) with majorShareholderOfPrincipalOrAffiliate := true, learnedDuringExerciseOfRights := true } (default : FormerRoleFacts) = true := by decide

structure SubjectFacts where
  current : RoleFacts
  former : FormerRoleFacts
  sourceCurrent : RoleFacts
  sourceFormer : FormerRoleFacts
  sourceIsInitiator : Bool
  receivedFromSource : Bool
  learnedFromSource : Bool
  deriving Inhabited

def paragraphOneRecipient (f : SubjectFacts) : Bool :=
  f.receivedFromSource && currentOrFormerInsider f.sourceCurrent f.sourceFormer

example : paragraphOneRecipient { (default : SubjectFacts) with receivedFromSource := true, sourceCurrent := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } = true := by decide
example : paragraphOneRecipient { (default : SubjectFacts) with receivedFromSource := true } = false := by decide
example : paragraphOneRecipient { (default : SubjectFacts) with receivedFromSource := true, sourceFormer := { (default : FormerRoleFacts) with previouslyQualifiedItemOneToFive := true, underOneYearSinceCeasing := true } } = true := by decide
example : paragraphOneRecipient { (default : SubjectFacts) with receivedFromSource := true, sourceIsInitiator := true } = false := by decide

def paragraphTwoRecipient (f : SubjectFacts) : Bool :=
  f.receivedFromSource && (f.sourceIsInitiator || currentOrFormerInsider f.sourceCurrent f.sourceFormer)

example : paragraphTwoRecipient { (default : SubjectFacts) with receivedFromSource := true, sourceIsInitiator := true } = true := by decide
example : paragraphTwoRecipient { (default : SubjectFacts) with sourceIsInitiator := true } = false := by decide
example : paragraphTwoRecipient { (default : SubjectFacts) with receivedFromSource := true, sourceFormer := { (default : FormerRoleFacts) with previouslyQualifiedItemOneToFive := true, underOneYearSinceCeasing := true } } = true := by decide

def paragraphThreeRecipient (f : SubjectFacts) : Bool :=
  f.learnedFromSource && (f.sourceIsInitiator || currentOrFormerInsider f.sourceCurrent f.sourceFormer)

example : paragraphThreeRecipient { (default : SubjectFacts) with learnedFromSource := true, sourceIsInitiator := true } = true := by decide
example : paragraphThreeRecipient { (default : SubjectFacts) with receivedFromSource := true, sourceIsInitiator := true } = false := by decide
example : paragraphThreeRecipient { (default : SubjectFacts) with learnedFromSource := true, sourceFormer := { (default : FormerRoleFacts) with previouslyQualifiedItemOneToFive := true, underOneYearSinceCeasing := true } } = true := by decide

def paragraphOneSubject (f : SubjectFacts) : Bool :=
  currentOrFormerInsider f.current f.former || paragraphOneRecipient f

example : paragraphOneSubject { (default : SubjectFacts) with former := { (default : FormerRoleFacts) with previouslyQualifiedItemOneToFive := true, underOneYearSinceCeasing := true } } = true := by decide
example : paragraphOneSubject (default : SubjectFacts) = false := by decide
example : paragraphOneSubject { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } = true := by decide

def paragraphTwoSubject (f : SubjectFacts) : Bool :=
  currentOrFormerInsider f.current f.former || paragraphTwoRecipient f

example : paragraphTwoSubject { (default : SubjectFacts) with former := { (default : FormerRoleFacts) with previouslyQualifiedItemOneToFive := true, underOneYearSinceCeasing := true } } = true := by decide
example : paragraphTwoSubject (default : SubjectFacts) = false := by decide
example : paragraphTwoSubject { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } = true := by decide

def paragraphThreeSubject (f : SubjectFacts) : Bool :=
  currentOrFormerInsider f.current f.former || paragraphThreeRecipient f

example : paragraphThreeSubject { (default : SubjectFacts) with former := { (default : FormerRoleFacts) with previouslyQualifiedItemOneToFive := true, underOneYearSinceCeasing := true } } = true := by decide
example : paragraphThreeSubject (default : SubjectFacts) = false := by decide
example : paragraphThreeSubject { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } = true := by decide

structure CombinationFacts where
  importantBusinessTransferUnderAct161ParagraphOneItemSevenFromUnlistedToListed : Bool
  listedIssuedSharesAsBusinessConsideration : Bool
  importantAssetTransferUnderAct161ParagraphOneItemSevenFromUnlistedMajorHolderOrRelatedPartyToListed : Bool
  listedIssuedSharesAsAssetConsideration : Bool
  inKindContributionUnderCommercialAct422ByUnlistedMajorHolderOrRelatedPartyToListed : Bool
  listedIssuedSharesAsContributionConsideration : Bool
  unlistedMajorHolderOrItsSpeciallyRelatedPartyBecomesLargestListedShareholderAsResultOfCombination : Bool
  deriving Inhabited

def businessTransferCombination (f : CombinationFacts) : Bool :=
  f.importantBusinessTransferUnderAct161ParagraphOneItemSevenFromUnlistedToListed && f.listedIssuedSharesAsBusinessConsideration

example : businessTransferCombination { (default : CombinationFacts) with importantBusinessTransferUnderAct161ParagraphOneItemSevenFromUnlistedToListed := true, listedIssuedSharesAsBusinessConsideration := true } = true := by decide
example : businessTransferCombination { (default : CombinationFacts) with importantBusinessTransferUnderAct161ParagraphOneItemSevenFromUnlistedToListed := true } = false := by decide
example : businessTransferCombination { (default : CombinationFacts) with listedIssuedSharesAsBusinessConsideration := true } = false := by decide

def assetTransferCombination (f : CombinationFacts) : Bool :=
  f.importantAssetTransferUnderAct161ParagraphOneItemSevenFromUnlistedMajorHolderOrRelatedPartyToListed && f.listedIssuedSharesAsAssetConsideration

example : assetTransferCombination { (default : CombinationFacts) with importantAssetTransferUnderAct161ParagraphOneItemSevenFromUnlistedMajorHolderOrRelatedPartyToListed := true, listedIssuedSharesAsAssetConsideration := true } = true := by decide
example : assetTransferCombination { (default : CombinationFacts) with importantAssetTransferUnderAct161ParagraphOneItemSevenFromUnlistedMajorHolderOrRelatedPartyToListed := true } = false := by decide
example : assetTransferCombination { (default : CombinationFacts) with listedIssuedSharesAsAssetConsideration := true } = false := by decide

def contributionCombination (f : CombinationFacts) : Bool :=
  f.inKindContributionUnderCommercialAct422ByUnlistedMajorHolderOrRelatedPartyToListed && f.listedIssuedSharesAsContributionConsideration

example : contributionCombination { (default : CombinationFacts) with inKindContributionUnderCommercialAct422ByUnlistedMajorHolderOrRelatedPartyToListed := true, listedIssuedSharesAsContributionConsideration := true } = true := by decide
example : contributionCombination { (default : CombinationFacts) with inKindContributionUnderCommercialAct422ByUnlistedMajorHolderOrRelatedPartyToListed := true } = false := by decide
example : contributionCombination { (default : CombinationFacts) with listedIssuedSharesAsContributionConsideration := true } = false := by decide

def qualifyingCombination (f : CombinationFacts) : Bool :=
  f.unlistedMajorHolderOrItsSpeciallyRelatedPartyBecomesLargestListedShareholderAsResultOfCombination &&
    (businessTransferCombination f || assetTransferCombination f || contributionCombination f)

example : qualifyingCombination { (default : CombinationFacts) with importantBusinessTransferUnderAct161ParagraphOneItemSevenFromUnlistedToListed := true, listedIssuedSharesAsBusinessConsideration := true, unlistedMajorHolderOrItsSpeciallyRelatedPartyBecomesLargestListedShareholderAsResultOfCombination := true } = true := by decide
example : qualifyingCombination { (default : CombinationFacts) with importantBusinessTransferUnderAct161ParagraphOneItemSevenFromUnlistedToListed := true, listedIssuedSharesAsBusinessConsideration := true } = false := by decide
example : qualifyingCombination { (default : CombinationFacts) with importantAssetTransferUnderAct161ParagraphOneItemSevenFromUnlistedMajorHolderOrRelatedPartyToListed := true, listedIssuedSharesAsAssetConsideration := true, unlistedMajorHolderOrItsSpeciallyRelatedPartyBecomesLargestListedShareholderAsResultOfCombination := true } = true := by decide
example : qualifyingCombination { (default : CombinationFacts) with inKindContributionUnderCommercialAct422ByUnlistedMajorHolderOrRelatedPartyToListed := true, listedIssuedSharesAsContributionConsideration := true, unlistedMajorHolderOrItsSpeciallyRelatedPartyBecomesLargestListedShareholderAsResultOfCombination := true } = true := by decide
example : qualifyingCombination { (default : CombinationFacts) with unlistedMajorHolderOrItsSpeciallyRelatedPartyBecomesLargestListedShareholderAsResultOfCombination := true } = false := by decide

def withinSixMonths (completedMonths : Nat) (beyondExactAnniversary : Bool) : Bool :=
  decide (completedMonths < 6) || (completedMonths == 6 && !beyondExactAnniversary)

example : withinSixMonths 6 false = true := by decide
example : withinSixMonths 6 true = false := by decide
example : withinSixMonths 5 true = true := by decide
example : withinSixMonths 7 false = false := by decide

structure IssuerFacts where
  listed : Bool
  directListingWithinSixMonths : Bool
  unlisted : Bool
  listingEffectWithinSixMonths : Bool
  mergerWithListed : Bool
  comprehensiveShareExchangeWithListed : Bool
  combination : CombinationFacts
  deriving Inhabited

def listedOrScheduledIssuer (f : IssuerFacts) : Bool :=
  f.listed || f.directListingWithinSixMonths ||
    (f.unlisted && f.listingEffectWithinSixMonths &&
      (f.mergerWithListed || f.comprehensiveShareExchangeWithListed || qualifyingCombination f.combination))

example : listedOrScheduledIssuer { (default : IssuerFacts) with unlisted := true, listingEffectWithinSixMonths := true, combination := { (default : CombinationFacts) with importantBusinessTransferUnderAct161ParagraphOneItemSevenFromUnlistedToListed := true, listedIssuedSharesAsBusinessConsideration := true, unlistedMajorHolderOrItsSpeciallyRelatedPartyBecomesLargestListedShareholderAsResultOfCombination := true } } = true := by decide
example : listedOrScheduledIssuer (default : IssuerFacts) = false := by decide
example : listedOrScheduledIssuer { (default : IssuerFacts) with listed := true } = true := by decide
example : listedOrScheduledIssuer { (default : IssuerFacts) with directListingWithinSixMonths := true } = true := by decide
example : listedOrScheduledIssuer { (default : IssuerFacts) with unlisted := true, listingEffectWithinSixMonths := true, mergerWithListed := true } = true := by decide
example : listedOrScheduledIssuer { (default : IssuerFacts) with unlisted := true, listingEffectWithinSixMonths := true, comprehensiveShareExchangeWithListed := true } = true := by decide
example : listedOrScheduledIssuer { (default : IssuerFacts) with unlisted := true, mergerWithListed := true } = false := by decide

def documentDayElapsed (completedStatutoryDaysSincePlacement : Nat) : Bool :=
  decide (1 ≤ completedStatutoryDaysSincePlacement)

example : documentDayElapsed 1 = true := by decide
example : documentDayElapsed 0 = false := by decide

def electronicThreeHoursElapsed (completedHoursSincePublication : Nat) : Bool :=
  decide (3 ≤ completedHoursSincePublication)

example : electronicThreeHoursElapsed 3 = true := by decide
example : electronicThreeHoursElapsed 2 = false := by decide

def newspaperSixHoursElapsed (completedHoursSinceRelevantStart : Nat) : Bool :=
  decide (6 ≤ completedHoursSinceRelevantStart)

example : newspaperSixHoursElapsed 6 = true := by decide
example : newspaperSixHoursElapsed 5 = false := by decide

def twoOrMoreNewspapers (qualifyingNewspaperCount : Nat) : Bool :=
  decide (2 ≤ qualifyingNewspaperCount)

example : twoOrMoreNewspapers 2 = true := by decide
example : twoOrMoreNewspapers 1 = false := by decide
example : twoOrMoreNewspapers 3 = true := by decide

def terrestrialSixHoursElapsed (completedHoursSinceBroadcast : Nat) : Bool :=
  decide (6 ≤ completedHoursSinceBroadcast)

example : terrestrialSixHoursElapsed 6 = true := by decide
example : terrestrialSixHoursElapsed 5 = false := by decide

def yonhapSixHoursElapsed (completedHoursSinceProvision : Nat) : Bool :=
  decide (6 ≤ completedHoursSinceProvision)

example : yonhapSixHoursElapsed 6 = true := by decide
example : yonhapSixHoursElapsed 5 = false := by decide

def documentDisclosure (reportedAndProperlyPlaced : Bool) (dayElapsed : Bool) : Bool :=
  reportedAndProperlyPlaced && dayElapsed

example : documentDisclosure true true = true := by decide
example : documentDisclosure true false = false := by decide
example : documentDisclosure false true = false := by decide

def electronicDisclosure (commissionOrExchangeMediumPublished : Bool) (threeHoursElapsed : Bool) : Bool :=
  commissionOrExchangeMediumPublished && threeHoursElapsed

example : electronicDisclosure true true = true := by decide
example : electronicDisclosure true false = false := by decide
example : electronicDisclosure false true = false := by decide

def newspaperDisclosure (qualifyingNationwideNewspapers : Bool) (atLeastTwo : Bool) (electronicPeriodical : Bool) (printSixHoursElapsed : Bool) (electronicSixHoursElapsed : Bool) : Bool :=
  qualifyingNationwideNewspapers && atLeastTwo &&
    (if electronicPeriodical then electronicSixHoursElapsed else printSixHoursElapsed)

example : newspaperDisclosure true true false true false = true := by decide
example : newspaperDisclosure true true false false true = false := by decide
example : newspaperDisclosure true true true false true = true := by decide
example : newspaperDisclosure true true true true false = false := by decide
example : newspaperDisclosure true false false true true = false := by decide
example : newspaperDisclosure false true true true true = false := by decide

def terrestrialDisclosure (nationwideTerrestrialBroadcast : Bool) (sixHoursElapsed : Bool) : Bool :=
  nationwideTerrestrialBroadcast && sixHoursElapsed

example : terrestrialDisclosure true true = true := by decide
example : terrestrialDisclosure false true = false := by decide
example : terrestrialDisclosure true false = false := by decide

def yonhapDisclosure (providedViaYonhap : Bool) (sixHoursElapsed : Bool) : Bool :=
  providedViaYonhap && sixHoursElapsed

example : yonhapDisclosure true true = true := by decide
example : yonhapDisclosure false true = false := by decide
example : yonhapDisclosure true false = false := by decide

structure DisclosureMethodFacts where
  reportedAndProperlyPlaced : Bool
  documentDayPassed : Bool
  commissionOrExchangeMediumPublished : Bool
  electronicThreeHoursPassed : Bool
  qualifyingNationwideNewspapers : Bool
  atLeastTwoNewspapers : Bool
  electronicPeriodical : Bool
  printSixHoursPassedSinceMidnightAfterPublicationDate : Bool
  electronicSixHoursPassed : Bool
  nationwideTerrestrialBroadcast : Bool
  terrestrialSixHoursPassed : Bool
  providedViaYonhap : Bool
  yonhapSixHoursPassed : Bool
  deriving Inhabited

def disclosureMethodElapsed (f : DisclosureMethodFacts) : Bool :=
  documentDisclosure f.reportedAndProperlyPlaced f.documentDayPassed ||
  electronicDisclosure f.commissionOrExchangeMediumPublished f.electronicThreeHoursPassed ||
  newspaperDisclosure f.qualifyingNationwideNewspapers f.atLeastTwoNewspapers f.electronicPeriodical
    f.printSixHoursPassedSinceMidnightAfterPublicationDate f.electronicSixHoursPassed ||
  terrestrialDisclosure f.nationwideTerrestrialBroadcast f.terrestrialSixHoursPassed ||
  yonhapDisclosure f.providedViaYonhap f.yonhapSixHoursPassed

example : disclosureMethodElapsed { (default : DisclosureMethodFacts) with reportedAndProperlyPlaced := true, documentDayPassed := true } = true := by decide
example : disclosureMethodElapsed (default : DisclosureMethodFacts) = false := by decide
example : disclosureMethodElapsed { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } = true := by decide
example : disclosureMethodElapsed { (default : DisclosureMethodFacts) with qualifyingNationwideNewspapers := true, atLeastTwoNewspapers := true, printSixHoursPassedSinceMidnightAfterPublicationDate := true } = true := by decide
example : disclosureMethodElapsed { (default : DisclosureMethodFacts) with nationwideTerrestrialBroadcast := true, terrestrialSixHoursPassed := true } = true := by decide
example : disclosureMethodElapsed { (default : DisclosureMethodFacts) with providedViaYonhap := true, yonhapSixHoursPassed := true } = true := by decide

structure DisclosureEvent where
  issuerOrItsDelegate : Bool
  issuerStatutorySubsidiaryUnderCommercialAct342TwoParagraphOneOrItsDisclosureDelegate : Bool
  tenderOfferorOrDelegate : Bool
  bulkActorOrDelegate : Bool
  methods : DisclosureMethodFacts
  deriving Inhabited

def corporateDisclosureEvent (f : DisclosureEvent) : Bool :=
  (f.issuerOrItsDelegate || f.issuerStatutorySubsidiaryUnderCommercialAct342TwoParagraphOneOrItsDisclosureDelegate) && disclosureMethodElapsed f.methods

example : corporateDisclosureEvent { (default : DisclosureEvent) with issuerOrItsDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } } = true := by decide
example : corporateDisclosureEvent { (default : DisclosureEvent) with methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } } = false := by decide
example : corporateDisclosureEvent { (default : DisclosureEvent) with issuerStatutorySubsidiaryUnderCommercialAct342TwoParagraphOneOrItsDisclosureDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } } = true := by decide
example : corporateDisclosureEvent { (default : DisclosureEvent) with issuerOrItsDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true } } = false := by decide

def tenderDisclosureEvent (f : DisclosureEvent) : Bool :=
  f.tenderOfferorOrDelegate && disclosureMethodElapsed f.methods

example : tenderDisclosureEvent { (default : DisclosureEvent) with tenderOfferorOrDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } } = true := by decide
example : tenderDisclosureEvent { (default : DisclosureEvent) with issuerOrItsDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } } = false := by decide
example : tenderDisclosureEvent { (default : DisclosureEvent) with tenderOfferorOrDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true } } = false := by decide

def bulkDisclosureEvent (f : DisclosureEvent) : Bool :=
  f.bulkActorOrDelegate && disclosureMethodElapsed f.methods

example : bulkDisclosureEvent { (default : DisclosureEvent) with bulkActorOrDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } } = true := by decide
example : bulkDisclosureEvent { (default : DisclosureEvent) with tenderOfferorOrDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } } = false := by decide
example : bulkDisclosureEvent { (default : DisclosureEvent) with bulkActorOrDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true } } = false := by decide

def corporatePublished (events : List DisclosureEvent) : Bool :=
  events.any corporateDisclosureEvent

example : corporatePublished [{ (default : DisclosureEvent) with issuerOrItsDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } }] = true := by decide
example : corporatePublished [{ (default : DisclosureEvent) with issuerOrItsDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true } }, { (default : DisclosureEvent) with tenderOfferorOrDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } }] = false := by decide
example : corporatePublished [] = false := by decide
example : corporatePublished [{ (default : DisclosureEvent) with tenderOfferorOrDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } }, { (default : DisclosureEvent) with issuerOrItsDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } }] = true := by decide

def tenderPublished (events : List DisclosureEvent) : Bool :=
  events.any tenderDisclosureEvent

example : tenderPublished [{ (default : DisclosureEvent) with tenderOfferorOrDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } }] = true := by decide
example : tenderPublished [{ (default : DisclosureEvent) with tenderOfferorOrDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true } }, { (default : DisclosureEvent) with issuerOrItsDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } }] = false := by decide
example : tenderPublished [] = false := by decide
example : tenderPublished [{ (default : DisclosureEvent) with issuerOrItsDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } }, { (default : DisclosureEvent) with tenderOfferorOrDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } }] = true := by decide

def bulkPublished (events : List DisclosureEvent) : Bool :=
  events.any bulkDisclosureEvent

example : bulkPublished [{ (default : DisclosureEvent) with bulkActorOrDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } }] = true := by decide
example : bulkPublished [{ (default : DisclosureEvent) with bulkActorOrDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true } }, { (default : DisclosureEvent) with tenderOfferorOrDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } }] = false := by decide
example : bulkPublished [] = false := by decide
example : bulkPublished [{ (default : DisclosureEvent) with tenderOfferorOrDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } }, { (default : DisclosureEvent) with bulkActorOrDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } }] = true := by decide

structure BulkTransactionFacts where
  acquisition : Bool
  disposition : Bool
  purposeUnderDecree154ParagraphOne : Bool
  atOrAboveFscNoticeRatio : Bool
  reportableUnderAct147ParagraphOne : Bool
  deriving Inhabited

def bulkPurposeRequirement (acquisition : Bool) (purposeUnderDecree154ParagraphOne : Bool) : Bool :=
  !acquisition || purposeUnderDecree154ParagraphOne

example : bulkPurposeRequirement true true = true := by decide
example : bulkPurposeRequirement true false = false := by decide
example : bulkPurposeRequirement false false = true := by decide

def qualifyingBulkTransaction (f : BulkTransactionFacts) : Bool :=
  (f.acquisition || f.disposition) && bulkPurposeRequirement f.acquisition f.purposeUnderDecree154ParagraphOne &&
    f.atOrAboveFscNoticeRatio && f.reportableUnderAct147ParagraphOne

example : qualifyingBulkTransaction { (default : BulkTransactionFacts) with acquisition := true, purposeUnderDecree154ParagraphOne := true, atOrAboveFscNoticeRatio := true, reportableUnderAct147ParagraphOne := true } = true := by decide
example : qualifyingBulkTransaction { (default : BulkTransactionFacts) with acquisition := true, atOrAboveFscNoticeRatio := true, reportableUnderAct147ParagraphOne := true } = false := by decide
example : qualifyingBulkTransaction { (default : BulkTransactionFacts) with disposition := true, atOrAboveFscNoticeRatio := true, reportableUnderAct147ParagraphOne := true } = true := by decide
example : qualifyingBulkTransaction { (default : BulkTransactionFacts) with disposition := true, reportableUnderAct147ParagraphOne := true } = false := by decide
example : qualifyingBulkTransaction { (default : BulkTransactionFacts) with disposition := true, atOrAboveFscNoticeRatio := true } = false := by decide
example : qualifyingBulkTransaction { (default : BulkTransactionFacts) with atOrAboveFscNoticeRatio := true, reportableUnderAct147ParagraphOne := true } = false := by decide

structure AdvanceInformationFacts where
  usedForPriorDemandSurveyUnder119_3 : Bool
  usedForAdvanceSubscriptionUnder119_4 : Bool
  usedForOtherPurpose : Bool
  compliedWithReferencedConfidentialityAgreements : Bool
  deriving Inhabited

def advancePurposeOnly (f : AdvanceInformationFacts) : Bool :=
  (f.usedForPriorDemandSurveyUnder119_3 || f.usedForAdvanceSubscriptionUnder119_4) && !f.usedForOtherPurpose

example : advancePurposeOnly { (default : AdvanceInformationFacts) with usedForPriorDemandSurveyUnder119_3 := true } = true := by decide
example : advancePurposeOnly { (default : AdvanceInformationFacts) with usedForPriorDemandSurveyUnder119_3 := true, usedForOtherPurpose := true } = false := by decide
example : advancePurposeOnly { (default : AdvanceInformationFacts) with usedForAdvanceSubscriptionUnder119_4 := true } = true := by decide
example : advancePurposeOnly (default : AdvanceInformationFacts) = false := by decide

def advanceInformationException (f : AdvanceInformationFacts) : Bool :=
  advancePurposeOnly f && f.compliedWithReferencedConfidentialityAgreements

example : advanceInformationException { (default : AdvanceInformationFacts) with usedForAdvanceSubscriptionUnder119_4 := true, compliedWithReferencedConfidentialityAgreements := true } = true := by decide
example : advanceInformationException { (default : AdvanceInformationFacts) with usedForAdvanceSubscriptionUnder119_4 := true } = false := by decide
example : advanceInformationException { (default : AdvanceInformationFacts) with usedForPriorDemandSurveyUnder119_3 := true, usedForOtherPurpose := true, compliedWithReferencedConfidentialityAgreements := true } = false := by decide

structure CorporateInformationFacts where
  relatedToIssuerBusiness : Bool
  materialToInvestmentDecision : Bool
  relatedSpecificSecuritiesIncludingScheduledIssuer : Bool
  usedInTrade : Bool
  enabledAnotherToUseInTrade : Bool
  providedUnderAct119_3And119_4ParagraphOneTwo : Bool
  deriving Inhabited

def corporateException (providedUnderAct119_3And119_4ParagraphOneTwo : Bool) (f : AdvanceInformationFacts) : Bool :=
  providedUnderAct119_3And119_4ParagraphOneTwo && advanceInformationException f

example : corporateException true { (default : AdvanceInformationFacts) with usedForPriorDemandSurveyUnder119_3 := true, compliedWithReferencedConfidentialityAgreements := true } = true := by decide
example : corporateException false { (default : AdvanceInformationFacts) with usedForPriorDemandSurveyUnder119_3 := true, compliedWithReferencedConfidentialityAgreements := true } = false := by decide
example : corporateException true { (default : AdvanceInformationFacts) with usedForPriorDemandSurveyUnder119_3 := true } = false := by decide

def paragraphOneConditions (subject : SubjectFacts) (issuer : IssuerFacts) (f : CorporateInformationFacts) (events : List DisclosureEvent) (advance : AdvanceInformationFacts) : Bool :=
  paragraphOneSubject subject && listedOrScheduledIssuer issuer &&
  f.relatedToIssuerBusiness && f.materialToInvestmentDecision && !corporatePublished events &&
  f.relatedSpecificSecuritiesIncludingScheduledIssuer && (f.usedInTrade || f.enabledAnotherToUseInTrade) &&
  !corporateException f.providedUnderAct119_3And119_4ParagraphOneTwo advance

example : paragraphOneConditions { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } { (default : IssuerFacts) with listed := true } { (default : CorporateInformationFacts) with relatedToIssuerBusiness := true, materialToInvestmentDecision := true, relatedSpecificSecuritiesIncludingScheduledIssuer := true, usedInTrade := true } [] default = true := by decide
example : paragraphOneConditions { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } { (default : IssuerFacts) with listed := true } { (default : CorporateInformationFacts) with relatedToIssuerBusiness := true, materialToInvestmentDecision := true, relatedSpecificSecuritiesIncludingScheduledIssuer := true, usedInTrade := true } [{ (default : DisclosureEvent) with issuerOrItsDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } }] default = false := by decide
example : paragraphOneConditions { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } { (default : IssuerFacts) with listed := true } { (default : CorporateInformationFacts) with relatedToIssuerBusiness := true, materialToInvestmentDecision := true, relatedSpecificSecuritiesIncludingScheduledIssuer := true, enabledAnotherToUseInTrade := true } [] default = true := by decide
example : paragraphOneConditions { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } { (default : IssuerFacts) with listed := true } { (default : CorporateInformationFacts) with relatedToIssuerBusiness := true, materialToInvestmentDecision := true, relatedSpecificSecuritiesIncludingScheduledIssuer := true, usedInTrade := true, providedUnderAct119_3And119_4ParagraphOneTwo := true } [] { (default : AdvanceInformationFacts) with usedForPriorDemandSurveyUnder119_3 := true, compliedWithReferencedConfidentialityAgreements := true } = false := by decide
example : paragraphOneConditions { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } { (default : IssuerFacts) with listed := true } { (default : CorporateInformationFacts) with relatedToIssuerBusiness := true, materialToInvestmentDecision := true, relatedSpecificSecuritiesIncludingScheduledIssuer := true, usedInTrade := true, providedUnderAct119_3And119_4ParagraphOneTwo := true } [] default = true := by decide
example : paragraphOneConditions { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } { (default : IssuerFacts) with listed := true } { (default : CorporateInformationFacts) with relatedToIssuerBusiness := true, relatedSpecificSecuritiesIncludingScheduledIssuer := true, usedInTrade := true } [] default = false := by decide

structure TenderInformationFacts where
  tenderOfferUnderAct133ParagraphOne : Bool
  informationAboutExecutionOrSuspension : Bool
  tradeInSpecificSecuritiesRelatedToShares : Bool
  usedInTrade : Bool
  enabledAnotherToUseInTrade : Bool
  actorIsTenderOfferor : Bool
  recognizedNoIntentToUse : Bool
  deriving Inhabited

def tenderException (f : TenderInformationFacts) : Bool :=
  f.actorIsTenderOfferor && f.recognizedNoIntentToUse

example : tenderException { (default : TenderInformationFacts) with actorIsTenderOfferor := true, recognizedNoIntentToUse := true } = true := by decide
example : tenderException { (default : TenderInformationFacts) with recognizedNoIntentToUse := true } = false := by decide
example : tenderException { (default : TenderInformationFacts) with actorIsTenderOfferor := true } = false := by decide

def paragraphTwoConditions (subject : SubjectFacts) (f : TenderInformationFacts) (events : List DisclosureEvent) : Bool :=
  paragraphTwoSubject subject && f.tenderOfferUnderAct133ParagraphOne &&
  f.informationAboutExecutionOrSuspension && !tenderPublished events &&
  f.tradeInSpecificSecuritiesRelatedToShares && (f.usedInTrade || f.enabledAnotherToUseInTrade) &&
  !tenderException f

example : paragraphTwoConditions { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } { (default : TenderInformationFacts) with tenderOfferUnderAct133ParagraphOne := true, informationAboutExecutionOrSuspension := true, tradeInSpecificSecuritiesRelatedToShares := true, usedInTrade := true } [] = true := by decide
example : paragraphTwoConditions { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } { (default : TenderInformationFacts) with tenderOfferUnderAct133ParagraphOne := true, informationAboutExecutionOrSuspension := true, tradeInSpecificSecuritiesRelatedToShares := true, usedInTrade := true } [{ (default : DisclosureEvent) with tenderOfferorOrDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } }] = false := by decide
example : paragraphTwoConditions { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } { (default : TenderInformationFacts) with tenderOfferUnderAct133ParagraphOne := true, informationAboutExecutionOrSuspension := true, tradeInSpecificSecuritiesRelatedToShares := true, usedInTrade := true, actorIsTenderOfferor := true, recognizedNoIntentToUse := true } [] = false := by decide
example : paragraphTwoConditions { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } { (default : TenderInformationFacts) with tenderOfferUnderAct133ParagraphOne := true, informationAboutExecutionOrSuspension := true, tradeInSpecificSecuritiesRelatedToShares := true, usedInTrade := true, recognizedNoIntentToUse := true } [] = true := by decide
example : paragraphTwoConditions { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } { (default : TenderInformationFacts) with tenderOfferUnderAct133ParagraphOne := true, informationAboutExecutionOrSuspension := true, tradeInSpecificSecuritiesRelatedToShares := true, usedInTrade := true } [{ (default : DisclosureEvent) with issuerOrItsDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } }] = true := by decide

structure BulkInformationFacts where
  possibleEffectOnManagementControl : Bool
  informationAboutExecutionOrSuspension : Bool
  tradeInSpecificSecuritiesRelatedToShares : Bool
  usedInTrade : Bool
  enabledAnotherToUseInTrade : Bool
  actorIsBulkInitiator : Bool
  recognizedNoIntentToUse : Bool
  deriving Inhabited

def bulkException (f : BulkInformationFacts) : Bool :=
  f.actorIsBulkInitiator && f.recognizedNoIntentToUse

example : bulkException { (default : BulkInformationFacts) with actorIsBulkInitiator := true, recognizedNoIntentToUse := true } = true := by decide
example : bulkException { (default : BulkInformationFacts) with recognizedNoIntentToUse := true } = false := by decide
example : bulkException { (default : BulkInformationFacts) with actorIsBulkInitiator := true } = false := by decide

def paragraphThreeConditions (subject : SubjectFacts) (transaction : BulkTransactionFacts) (f : BulkInformationFacts) (events : List DisclosureEvent) : Bool :=
  paragraphThreeSubject subject && f.possibleEffectOnManagementControl && qualifyingBulkTransaction transaction &&
  f.informationAboutExecutionOrSuspension && !bulkPublished events &&
  f.tradeInSpecificSecuritiesRelatedToShares && (f.usedInTrade || f.enabledAnotherToUseInTrade) &&
  !bulkException f

example : paragraphThreeConditions { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } { (default : BulkTransactionFacts) with disposition := true, atOrAboveFscNoticeRatio := true, reportableUnderAct147ParagraphOne := true } { (default : BulkInformationFacts) with possibleEffectOnManagementControl := true, informationAboutExecutionOrSuspension := true, tradeInSpecificSecuritiesRelatedToShares := true, usedInTrade := true } [] = true := by decide
example : paragraphThreeConditions { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } { (default : BulkTransactionFacts) with disposition := true, atOrAboveFscNoticeRatio := true, reportableUnderAct147ParagraphOne := true } { (default : BulkInformationFacts) with possibleEffectOnManagementControl := true, informationAboutExecutionOrSuspension := true, tradeInSpecificSecuritiesRelatedToShares := true, usedInTrade := true } [{ (default : DisclosureEvent) with bulkActorOrDelegate := true, methods := { (default : DisclosureMethodFacts) with commissionOrExchangeMediumPublished := true, electronicThreeHoursPassed := true } }] = false := by decide
example : paragraphThreeConditions { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } { (default : BulkTransactionFacts) with disposition := true, atOrAboveFscNoticeRatio := true, reportableUnderAct147ParagraphOne := true } { (default : BulkInformationFacts) with possibleEffectOnManagementControl := true, informationAboutExecutionOrSuspension := true, tradeInSpecificSecuritiesRelatedToShares := true, usedInTrade := true, actorIsBulkInitiator := true, recognizedNoIntentToUse := true } [] = false := by decide
example : paragraphThreeConditions { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } { (default : BulkTransactionFacts) with disposition := true, atOrAboveFscNoticeRatio := true, reportableUnderAct147ParagraphOne := true } { (default : BulkInformationFacts) with possibleEffectOnManagementControl := true, informationAboutExecutionOrSuspension := true, tradeInSpecificSecuritiesRelatedToShares := true, usedInTrade := true, recognizedNoIntentToUse := true } [] = true := by decide
example : paragraphThreeConditions { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } default { (default : BulkInformationFacts) with possibleEffectOnManagementControl := true, informationAboutExecutionOrSuspension := true, tradeInSpecificSecuritiesRelatedToShares := true, usedInTrade := true } [] = false := by decide
example : paragraphThreeConditions { (default : SubjectFacts) with current := { (default : RoleFacts) with principalAffiliateOfficerEmployeeOrAgent := true, learnedThroughDuties := true } } { (default : BulkTransactionFacts) with disposition := true, atOrAboveFscNoticeRatio := true, reportableUnderAct147ParagraphOne := true } { (default : BulkInformationFacts) with informationAboutExecutionOrSuspension := true, tradeInSpecificSecuritiesRelatedToShares := true, usedInTrade := true } [] = false := by decide

end KR.Act_010513.Art_174
