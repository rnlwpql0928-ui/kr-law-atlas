/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=205 block_sha256=e2807ef1d14f2257e89f9e5be63d44140cd756ec6748a9f12d29c7d22e84501f
법 제205조. 제1항(제3편제3장 적용 배제)만 옮김. 제2항은 준용하는 다른 법 조문이 사본에 없어 옮기지 않음(sources.json의 reason).
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_205

structure Part3Chapter3ApplicationFacts where
  targetIsInvestmentCompany : Bool

def part3Chapter3ApplicationExcluded (f : Part3Chapter3ApplicationFacts) : Bool :=
  f.targetIsInvestmentCompany

example : part3Chapter3ApplicationExcluded ⟨true⟩ = true := by decide
example : part3Chapter3ApplicationExcluded ⟨false⟩ = false := by decide

end KR.Act_010513.Art_205
