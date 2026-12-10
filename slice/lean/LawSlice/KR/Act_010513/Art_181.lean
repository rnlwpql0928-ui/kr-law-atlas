/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=181 block_sha256=3a9beec516bf5571fce389ad051cc222a83246b76ab2bd79a7aed04ad74062d6
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_181

def commercialAndCivilActsApply (isCollectiveInvestmentScheme speciallyProvidedInThisAct : Bool) : Bool :=
  isCollectiveInvestmentScheme && !speciallyProvidedInThisAct

example : commercialAndCivilActsApply true false = true := by decide
example : commercialAndCivilActsApply true true = false := by decide
example : commercialAndCivilActsApply false false = false := by decide

end KR.Act_010513.Art_181
