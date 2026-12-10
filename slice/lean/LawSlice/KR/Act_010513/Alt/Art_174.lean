-- 나 쪽(Gemini 4 Neon, AIS)이 뼈대와 원문만 보고 따로 쓴 본문. 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_174

namespace KR.Act_010513.Art_174.Alt

open LawSlice
open KR.Act_010513.Art_174

def itemOneRole (f : RoleFacts) : Bool :=
  f.principalAffiliateOfficerEmployeeOrAgent && f.learnedThroughDuties

def itemTwoRole (f : RoleFacts) : Bool :=
  f.majorShareholderOfPrincipalOrAffiliate && f.learnedDuringExerciseOfRights

def itemThreeRole (f : RoleFacts) : Bool :=
  f.statutoryAuthorityOverPrincipal && f.learnedDuringExerciseOfAuthority

def itemFourRole (f : RoleFacts) : Bool :=
  f.contractWithPrincipalOrNegotiating && f.learnedDuringContractConclusionNegotiationOrPerformance

def itemFiveRole (f : RoleFacts) : Bool :=
  f.representativeOrEmployeeOrCorporateOfficerOfAnyItemTwoToFourParty && f.learnedThroughRepresentativeOrEmployeeDuties

def currentInsider (f : RoleFacts) : Bool :=
  itemOneRole f || itemTwoRole f || itemThreeRole f || itemFourRole f || itemFiveRole f

def underOneYear (completedYearsSinceCeasing : Nat) : Bool :=
  decide (completedYearsSinceCeasing < 1)

def formerInsider (f : FormerRoleFacts) : Bool :=
  f.previouslyQualifiedItemOneToFive && f.underOneYearSinceCeasing

def currentOrFormerInsider (current : RoleFacts) (former : FormerRoleFacts) : Bool :=
  currentInsider current || formerInsider former

def paragraphOneRecipient (f : SubjectFacts) : Bool :=
  currentOrFormerInsider f.sourceCurrent f.sourceFormer && f.receivedFromSource

def paragraphTwoRecipient (f : SubjectFacts) : Bool :=
  (f.sourceIsInitiator || currentOrFormerInsider f.sourceCurrent f.sourceFormer) && f.receivedFromSource

def paragraphThreeRecipient (f : SubjectFacts) : Bool :=
  (f.sourceIsInitiator || currentOrFormerInsider f.sourceCurrent f.sourceFormer) && f.learnedFromSource

def paragraphOneSubject (f : SubjectFacts) : Bool :=
  currentOrFormerInsider f.current f.former || paragraphOneRecipient f

def paragraphTwoSubject (f : SubjectFacts) : Bool :=
  currentOrFormerInsider f.current f.former || paragraphTwoRecipient f

def paragraphThreeSubject (f : SubjectFacts) : Bool :=
  currentOrFormerInsider f.current f.former || paragraphThreeRecipient f

def businessTransferCombination (f : CombinationFacts) : Bool :=
  f.importantBusinessTransferUnderAct161ParagraphOneItemSevenFromUnlistedToListed && f.listedIssuedSharesAsBusinessConsideration

def assetTransferCombination (f : CombinationFacts) : Bool :=
  f.importantAssetTransferUnderAct161ParagraphOneItemSevenFromUnlistedMajorHolderOrRelatedPartyToListed && f.listedIssuedSharesAsAssetConsideration

def contributionCombination (f : CombinationFacts) : Bool :=
  f.inKindContributionUnderCommercialAct422ByUnlistedMajorHolderOrRelatedPartyToListed && f.listedIssuedSharesAsContributionConsideration

def qualifyingCombination (f : CombinationFacts) : Bool :=
  (businessTransferCombination f || assetTransferCombination f || contributionCombination f) &&
    f.unlistedMajorHolderOrItsSpeciallyRelatedPartyBecomesLargestListedShareholderAsResultOfCombination

def withinSixMonths (completedMonths : Nat) (beyondExactAnniversary : Bool) : Bool :=
  decide (completedMonths < 6) || (decide (completedMonths = 6) && !beyondExactAnniversary)

def listedOrScheduledIssuer (f : IssuerFacts) : Bool :=
  f.listed ||
  f.directListingWithinSixMonths ||
  (f.unlisted && f.listingEffectWithinSixMonths &&
    (f.mergerWithListed || f.comprehensiveShareExchangeWithListed || qualifyingCombination f.combination))

def documentDayElapsed (completedStatutoryDaysSincePlacement : Nat) : Bool :=
  decide (1 ≤ completedStatutoryDaysSincePlacement)

def electronicThreeHoursElapsed (completedHoursSincePublication : Nat) : Bool :=
  decide (3 ≤ completedHoursSincePublication)

def newspaperSixHoursElapsed (completedHoursSinceRelevantStart : Nat) : Bool :=
  decide (6 ≤ completedHoursSinceRelevantStart)

def twoOrMoreNewspapers (qualifyingNewspaperCount : Nat) : Bool :=
  decide (2 ≤ qualifyingNewspaperCount)

def terrestrialSixHoursElapsed (completedHoursSinceBroadcast : Nat) : Bool :=
  decide (6 ≤ completedHoursSinceBroadcast)

def yonhapSixHoursElapsed (completedHoursSinceProvision : Nat) : Bool :=
  decide (6 ≤ completedHoursSinceProvision)

def documentDisclosure (reportedAndProperlyPlaced : Bool) (dayElapsed : Bool) : Bool :=
  reportedAndProperlyPlaced && dayElapsed

def electronicDisclosure (commissionOrExchangeMediumPublished : Bool) (threeHoursElapsed : Bool) : Bool :=
  commissionOrExchangeMediumPublished && threeHoursElapsed

def newspaperDisclosure (qualifyingNationwideNewspapers : Bool) (atLeastTwo : Bool) (electronicPeriodical : Bool) (printSixHoursElapsed : Bool) (electronicSixHoursElapsed : Bool) : Bool :=
  qualifyingNationwideNewspapers && atLeastTwo &&
    (if electronicPeriodical then electronicSixHoursElapsed else printSixHoursElapsed)

def terrestrialDisclosure (nationwideTerrestrialBroadcast : Bool) (sixHoursElapsed : Bool) : Bool :=
  nationwideTerrestrialBroadcast && sixHoursElapsed

def yonhapDisclosure (providedViaYonhap : Bool) (sixHoursElapsed : Bool) : Bool :=
  providedViaYonhap && sixHoursElapsed

def disclosureMethodElapsed (f : DisclosureMethodFacts) : Bool :=
  documentDisclosure f.reportedAndProperlyPlaced f.documentDayPassed ||
  electronicDisclosure f.commissionOrExchangeMediumPublished f.electronicThreeHoursPassed ||
  newspaperDisclosure f.qualifyingNationwideNewspapers f.atLeastTwoNewspapers f.electronicPeriodical f.printSixHoursPassedSinceMidnightAfterPublicationDate f.electronicSixHoursPassed ||
  terrestrialDisclosure f.nationwideTerrestrialBroadcast f.terrestrialSixHoursPassed ||
  yonhapDisclosure f.providedViaYonhap f.yonhapSixHoursPassed

def corporateDisclosureEvent (f : DisclosureEvent) : Bool :=
  (f.issuerOrItsDelegate || f.issuerStatutorySubsidiaryUnderCommercialAct342TwoParagraphOneOrItsDisclosureDelegate) && disclosureMethodElapsed f.methods

def tenderDisclosureEvent (f : DisclosureEvent) : Bool :=
  f.tenderOfferorOrDelegate && disclosureMethodElapsed f.methods

def bulkDisclosureEvent (f : DisclosureEvent) : Bool :=
  f.bulkActorOrDelegate && disclosureMethodElapsed f.methods

def corporatePublished (events : List DisclosureEvent) : Bool :=
  events.any corporateDisclosureEvent

def tenderPublished (events : List DisclosureEvent) : Bool :=
  events.any tenderDisclosureEvent

def bulkPublished (events : List DisclosureEvent) : Bool :=
  events.any bulkDisclosureEvent

def bulkPurposeRequirement (acquisition : Bool) (purposeUnderDecree154ParagraphOne : Bool) : Bool :=
  !acquisition || purposeUnderDecree154ParagraphOne

def qualifyingBulkTransaction (f : BulkTransactionFacts) : Bool :=
  (f.acquisition || f.disposition) &&
  bulkPurposeRequirement f.acquisition f.purposeUnderDecree154ParagraphOne &&
  f.atOrAboveFscNoticeRatio &&
  f.reportableUnderAct147ParagraphOne

def advancePurposeOnly (f : AdvanceInformationFacts) : Bool :=
  (f.usedForPriorDemandSurveyUnder119_3 || f.usedForAdvanceSubscriptionUnder119_4) && !f.usedForOtherPurpose

def advanceInformationException (f : AdvanceInformationFacts) : Bool :=
  advancePurposeOnly f && f.compliedWithReferencedConfidentialityAgreements

def corporateException (providedUnderAct119_3And119_4ParagraphOneTwo : Bool) (f : AdvanceInformationFacts) : Bool :=
  providedUnderAct119_3And119_4ParagraphOneTwo && advanceInformationException f

def paragraphOneConditions (subject : SubjectFacts) (issuer : IssuerFacts) (f : CorporateInformationFacts) (events : List DisclosureEvent) (advance : AdvanceInformationFacts) : Bool :=
  paragraphOneSubject subject &&
  listedOrScheduledIssuer issuer &&
  f.relatedToIssuerBusiness &&
  f.materialToInvestmentDecision &&
  !(corporatePublished events) &&
  f.relatedSpecificSecuritiesIncludingScheduledIssuer &&
  (f.usedInTrade || f.enabledAnotherToUseInTrade) &&
  !(corporateException f.providedUnderAct119_3And119_4ParagraphOneTwo advance)

def tenderException (f : TenderInformationFacts) : Bool :=
  f.actorIsTenderOfferor && f.recognizedNoIntentToUse

def paragraphTwoConditions (subject : SubjectFacts) (f : TenderInformationFacts) (events : List DisclosureEvent) : Bool :=
  paragraphTwoSubject subject &&
  f.tenderOfferUnderAct133ParagraphOne &&
  f.informationAboutExecutionOrSuspension &&
  !(tenderPublished events) &&
  f.tradeInSpecificSecuritiesRelatedToShares &&
  (f.usedInTrade || f.enabledAnotherToUseInTrade) &&
  !(tenderException f)

def bulkException (f : BulkInformationFacts) : Bool :=
  f.actorIsBulkInitiator && f.recognizedNoIntentToUse

def paragraphThreeConditions (subject : SubjectFacts) (transaction : BulkTransactionFacts) (f : BulkInformationFacts) (events : List DisclosureEvent) : Bool :=
  paragraphThreeSubject subject &&
  f.possibleEffectOnManagementControl &&
  qualifyingBulkTransaction transaction &&
  f.informationAboutExecutionOrSuspension &&
  !(bulkPublished events) &&
  f.tradeInSpecificSecuritiesRelatedToShares &&
  (f.usedInTrade || f.enabledAnotherToUseInTrade) &&
  !(bulkException f)

end KR.Act_010513.Art_174.Alt
