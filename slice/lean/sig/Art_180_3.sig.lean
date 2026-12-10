import LawSlice.Basic

namespace KR.Act_010513.Art_180_3

structure DisclosureFacts where
  sellerUnderArticle180_2 : Bool
  listedShare : Bool
  meets208_2Paragraph4Item1 : Bool
  meets208_2Paragraph4Item2 : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#208_3-1
def prescribedListedSecurity (f : DisclosureFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_3-2
def prescribedDisclosureCriterion (f : DisclosureFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180_3-1 KR:decree:010817:20261209#208_3-1 KR:decree:010817:20261209#208_3-2
def disclosureRequired (f : DisclosureFacts) : Bool :=
  BODY

structure DisclosureContentFacts where
  sellerMattersDisclosed : Bool
  netBalanceMattersDisclosed : Bool
  otherPrescribedMattersIfAnyDisclosed : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#180_3-1
def disclosureContentComplete (f : DisclosureContentFacts) : Bool :=
  BODY

end KR.Act_010513.Art_180_3
