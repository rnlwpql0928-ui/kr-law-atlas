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

-- nodes: KR:act:010513:20261209#174-1-1 KR:act:010513:20261209#174-2-1 KR:act:010513:20261209#174-3-1
def itemOneRole (f : RoleFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#174-1-2 KR:act:010513:20261209#174-2-2 KR:act:010513:20261209#174-3-2
def itemTwoRole (f : RoleFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#174-1-3 KR:act:010513:20261209#174-2-3 KR:act:010513:20261209#174-3-3
def itemThreeRole (f : RoleFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#174-1-4 KR:act:010513:20261209#174-2-4 KR:act:010513:20261209#174-3-4
def itemFourRole (f : RoleFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#174-1-5 KR:act:010513:20261209#174-2-5 KR:act:010513:20261209#174-3-5
def itemFiveRole (f : RoleFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#174-1 KR:act:010513:20261209#174-2 KR:act:010513:20261209#174-3 KR:act:010513:20261209#174-1-1 KR:act:010513:20261209#174-2-1 KR:act:010513:20261209#174-3-1 KR:act:010513:20261209#174-1-2 KR:act:010513:20261209#174-2-2 KR:act:010513:20261209#174-3-2 KR:act:010513:20261209#174-1-3 KR:act:010513:20261209#174-2-3 KR:act:010513:20261209#174-3-3 KR:act:010513:20261209#174-1-4 KR:act:010513:20261209#174-2-4 KR:act:010513:20261209#174-3-4 KR:act:010513:20261209#174-1-5 KR:act:010513:20261209#174-2-5 KR:act:010513:20261209#174-3-5
def currentInsider (f : RoleFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#174-1 KR:act:010513:20261209#174-2 KR:act:010513:20261209#174-3 KR:act:010513:20261209#174-1-6 KR:act:010513:20261209#174-2-6 KR:act:010513:20261209#174-3-6
def underOneYear (completedYearsSinceCeasing : Nat) : Bool :=
  BODY

structure FormerRoleFacts where
  previouslyQualifiedItemOneToFive : Bool
  underOneYearSinceCeasing : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#174-1 KR:act:010513:20261209#174-2 KR:act:010513:20261209#174-3 KR:act:010513:20261209#174-1-6 KR:act:010513:20261209#174-2-6 KR:act:010513:20261209#174-3-6
def formerInsider (f : FormerRoleFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#174-1 KR:act:010513:20261209#174-2 KR:act:010513:20261209#174-3 KR:act:010513:20261209#174-1-6 KR:act:010513:20261209#174-2-6 KR:act:010513:20261209#174-3-6
def currentOrFormerInsider (current : RoleFacts) (former : FormerRoleFacts) : Bool :=
  BODY

structure SubjectFacts where
  current : RoleFacts
  former : FormerRoleFacts
  sourceCurrent : RoleFacts
  sourceFormer : FormerRoleFacts
  sourceIsInitiator : Bool
  receivedFromSource : Bool
  learnedFromSource : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#174-1-6
def paragraphOneRecipient (f : SubjectFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#174-2-6
def paragraphTwoRecipient (f : SubjectFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#174-3-6
def paragraphThreeRecipient (f : SubjectFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#174-1 KR:act:010513:20261209#174-1-6
def paragraphOneSubject (f : SubjectFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#174-2 KR:act:010513:20261209#174-2-6
def paragraphTwoSubject (f : SubjectFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#174-3 KR:act:010513:20261209#174-3-6
def paragraphThreeSubject (f : SubjectFacts) : Bool :=
  BODY

structure CombinationFacts where
  importantBusinessTransferUnderAct161ParagraphOneItemSevenFromUnlistedToListed : Bool
  listedIssuedSharesAsBusinessConsideration : Bool
  importantAssetTransferUnderAct161ParagraphOneItemSevenFromUnlistedMajorHolderOrRelatedPartyToListed : Bool
  listedIssuedSharesAsAssetConsideration : Bool
  inKindContributionUnderCommercialAct422ByUnlistedMajorHolderOrRelatedPartyToListed : Bool
  listedIssuedSharesAsContributionConsideration : Bool
  unlistedMajorHolderOrItsSpeciallyRelatedPartyBecomesLargestListedShareholderAsResultOfCombination : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#201-1-1
def businessTransferCombination (f : CombinationFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-1-2
def assetTransferCombination (f : CombinationFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-1-3
def contributionCombination (f : CombinationFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-1 KR:decree:010817:20261209#201-1-1 KR:decree:010817:20261209#201-1-2 KR:decree:010817:20261209#201-1-3
def qualifyingCombination (f : CombinationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#174-1
def withinSixMonths (completedMonths : Nat) (beyondExactAnniversary : Bool) : Bool :=
  BODY

structure IssuerFacts where
  listed : Bool
  directListingWithinSixMonths : Bool
  unlisted : Bool
  listingEffectWithinSixMonths : Bool
  mergerWithListed : Bool
  comprehensiveShareExchangeWithListed : Bool
  combination : CombinationFacts
  deriving Inhabited

-- nodes: KR:act:010513:20261209#174-1 KR:decree:010817:20261209#201-1
def listedOrScheduledIssuer (f : IssuerFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-2-1
def documentDayElapsed (completedStatutoryDaysSincePlacement : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-2-2
def electronicThreeHoursElapsed (completedHoursSincePublication : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-2-3
def newspaperSixHoursElapsed (completedHoursSinceRelevantStart : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-2-3
def twoOrMoreNewspapers (qualifyingNewspaperCount : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-2-4
def terrestrialSixHoursElapsed (completedHoursSinceBroadcast : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-2-5
def yonhapSixHoursElapsed (completedHoursSinceProvision : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-2-1
def documentDisclosure (reportedAndProperlyPlaced : Bool) (dayElapsed : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-2-2
def electronicDisclosure (commissionOrExchangeMediumPublished : Bool) (threeHoursElapsed : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-2-3
def newspaperDisclosure (qualifyingNationwideNewspapers : Bool) (atLeastTwo : Bool) (electronicPeriodical : Bool) (printSixHoursElapsed : Bool) (electronicSixHoursElapsed : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-2-4
def terrestrialDisclosure (nationwideTerrestrialBroadcast : Bool) (sixHoursElapsed : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-2-5
def yonhapDisclosure (providedViaYonhap : Bool) (sixHoursElapsed : Bool) : Bool :=
  BODY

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

-- nodes: KR:decree:010817:20261209#201-2 KR:decree:010817:20261209#201-2-1 KR:decree:010817:20261209#201-2-2 KR:decree:010817:20261209#201-2-3 KR:decree:010817:20261209#201-2-4 KR:decree:010817:20261209#201-2-5
def disclosureMethodElapsed (f : DisclosureMethodFacts) : Bool :=
  BODY

structure DisclosureEvent where
  issuerOrItsDelegate : Bool
  issuerStatutorySubsidiaryUnderCommercialAct342TwoParagraphOneOrItsDisclosureDelegate : Bool
  tenderOfferorOrDelegate : Bool
  bulkActorOrDelegate : Bool
  methods : DisclosureMethodFacts
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#201-2
def corporateDisclosureEvent (f : DisclosureEvent) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-3 KR:decree:010817:20261209#201-2
def tenderDisclosureEvent (f : DisclosureEvent) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-5 KR:decree:010817:20261209#201-2
def bulkDisclosureEvent (f : DisclosureEvent) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-2
def corporatePublished (events : List DisclosureEvent) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-3 KR:decree:010817:20261209#201-2
def tenderPublished (events : List DisclosureEvent) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-5 KR:decree:010817:20261209#201-2
def bulkPublished (events : List DisclosureEvent) : Bool :=
  BODY

structure BulkTransactionFacts where
  acquisition : Bool
  disposition : Bool
  purposeUnderDecree154ParagraphOne : Bool
  atOrAboveFscNoticeRatio : Bool
  reportableUnderAct147ParagraphOne : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#201-4-1
def bulkPurposeRequirement (acquisition : Bool) (purposeUnderDecree154ParagraphOne : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201-4 KR:decree:010817:20261209#201-4-1 KR:decree:010817:20261209#201-4-2 KR:decree:010817:20261209#201-4-3
def qualifyingBulkTransaction (f : BulkTransactionFacts) : Bool :=
  BODY

structure AdvanceInformationFacts where
  usedForPriorDemandSurveyUnder119_3 : Bool
  usedForAdvanceSubscriptionUnder119_4 : Bool
  usedForOtherPurpose : Bool
  compliedWithReferencedConfidentialityAgreements : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#201_2-0-1
def advancePurposeOnly (f : AdvanceInformationFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#201_2-0 KR:decree:010817:20261209#201_2-0-1 KR:decree:010817:20261209#201_2-0-2
def advanceInformationException (f : AdvanceInformationFacts) : Bool :=
  BODY

structure CorporateInformationFacts where
  relatedToIssuerBusiness : Bool
  materialToInvestmentDecision : Bool
  relatedSpecificSecuritiesIncludingScheduledIssuer : Bool
  usedInTrade : Bool
  enabledAnotherToUseInTrade : Bool
  providedUnderAct119_3And119_4ParagraphOneTwo : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#174-1 KR:decree:010817:20261209#201_2-0
def corporateException (providedUnderAct119_3And119_4ParagraphOneTwo : Bool) (f : AdvanceInformationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#174-1 KR:decree:010817:20261209#201-1 KR:decree:010817:20261209#201-2 KR:decree:010817:20261209#201_2-0
def paragraphOneConditions (subject : SubjectFacts) (issuer : IssuerFacts) (f : CorporateInformationFacts) (events : List DisclosureEvent) (advance : AdvanceInformationFacts) : Bool :=
  BODY

structure TenderInformationFacts where
  tenderOfferUnderAct133ParagraphOne : Bool
  informationAboutExecutionOrSuspension : Bool
  tradeInSpecificSecuritiesRelatedToShares : Bool
  usedInTrade : Bool
  enabledAnotherToUseInTrade : Bool
  actorIsTenderOfferor : Bool
  recognizedNoIntentToUse : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#174-2
def tenderException (f : TenderInformationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#174-2 KR:decree:010817:20261209#201-3
def paragraphTwoConditions (subject : SubjectFacts) (f : TenderInformationFacts) (events : List DisclosureEvent) : Bool :=
  BODY

structure BulkInformationFacts where
  possibleEffectOnManagementControl : Bool
  informationAboutExecutionOrSuspension : Bool
  tradeInSpecificSecuritiesRelatedToShares : Bool
  usedInTrade : Bool
  enabledAnotherToUseInTrade : Bool
  actorIsBulkInitiator : Bool
  recognizedNoIntentToUse : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#174-3
def bulkException (f : BulkInformationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#174-3 KR:decree:010817:20261209#201-4 KR:decree:010817:20261209#201-5
def paragraphThreeConditions (subject : SubjectFacts) (transaction : BulkTransactionFacts) (f : BulkInformationFacts) (events : List DisclosureEvent) : Bool :=
  BODY

end KR.Act_010513.Art_174
