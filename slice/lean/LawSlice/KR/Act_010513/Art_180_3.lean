/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=180_3 block_sha256=684cbe8645018a46f086d53b8d6a5771aafffedec612cfed0322b8a0a5ab82f6
@source law_id=010817 mst=292487 ef_yd=20261209 article=208_3 block_sha256=28a588502f12afa2ba355166205c14845f19992a73da176b7cf53eb6199f1c74
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_180_3

structure DisclosureFacts where
  sellerUnderArticle180_2 : Bool
  listedShare : Bool
  meets208_2Paragraph4Item1 : Bool
  meets208_2Paragraph4Item2 : Bool
  deriving Inhabited

def prescribedListedSecurity (f : DisclosureFacts) : Bool :=
  f.listedShare

example : prescribedListedSecurity ({ (default : DisclosureFacts) with listedShare := true } : DisclosureFacts) = true := by decide
example : prescribedListedSecurity (default : DisclosureFacts) = false := by decide

def prescribedDisclosureCriterion (f : DisclosureFacts) : Bool :=
  f.meets208_2Paragraph4Item1 || f.meets208_2Paragraph4Item2

example : prescribedDisclosureCriterion ({ (default : DisclosureFacts) with meets208_2Paragraph4Item1 := true } : DisclosureFacts) = true := by decide
example : prescribedDisclosureCriterion ({ (default : DisclosureFacts) with meets208_2Paragraph4Item2 := true } : DisclosureFacts) = true := by decide
example : prescribedDisclosureCriterion (default : DisclosureFacts) = false := by decide

def disclosureRequired (f : DisclosureFacts) : Bool :=
  f.sellerUnderArticle180_2 && prescribedListedSecurity f && prescribedDisclosureCriterion f

example : disclosureRequired ({ (default : DisclosureFacts) with sellerUnderArticle180_2 := true, listedShare := true, meets208_2Paragraph4Item1 := true } : DisclosureFacts) = true := by decide
example : disclosureRequired ({ (default : DisclosureFacts) with sellerUnderArticle180_2 := true, listedShare := true, meets208_2Paragraph4Item2 := true } : DisclosureFacts) = true := by decide
example : disclosureRequired ({ (default : DisclosureFacts) with listedShare := true, meets208_2Paragraph4Item1 := true } : DisclosureFacts) = false := by decide
example : disclosureRequired ({ (default : DisclosureFacts) with sellerUnderArticle180_2 := true, meets208_2Paragraph4Item2 := true } : DisclosureFacts) = false := by decide
example : disclosureRequired ({ (default : DisclosureFacts) with sellerUnderArticle180_2 := true, listedShare := true } : DisclosureFacts) = false := by decide

structure DisclosureContentFacts where
  sellerMattersDisclosed : Bool
  netBalanceMattersDisclosed : Bool
  otherPrescribedMattersIfAnyDisclosed : Bool
  deriving Inhabited

def disclosureContentComplete (f : DisclosureContentFacts) : Bool :=
  f.sellerMattersDisclosed && f.netBalanceMattersDisclosed && f.otherPrescribedMattersIfAnyDisclosed

example : disclosureContentComplete ({ (default : DisclosureContentFacts) with sellerMattersDisclosed := true, netBalanceMattersDisclosed := true, otherPrescribedMattersIfAnyDisclosed := true } : DisclosureContentFacts) = true := by decide
example : disclosureContentComplete ({ (default : DisclosureContentFacts) with sellerMattersDisclosed := true, netBalanceMattersDisclosed := true } : DisclosureContentFacts) = false := by decide
example : disclosureContentComplete ({ (default : DisclosureContentFacts) with netBalanceMattersDisclosed := true, otherPrescribedMattersIfAnyDisclosed := true } : DisclosureContentFacts) = false := by decide

end KR.Act_010513.Art_180_3
