/-
@source law_id=999001 mst=123 ef_yd=20261209 article=1 block_sha256=254c0cb24fdcbdb3f865e91827968205c7a2a173d11bf7ab8dcd3eeb9e8f0446
@source law_id=999001 mst=123 ef_yd=20261209 article=2 block_sha256=c8e597d1a780df51f822715f2ad312fe05b344047f122703b5e5a3dacf9c19b4
시험용 가짜 조문
-/
namespace TestLaw

def qualifies (n : Nat) : Bool := n == 6
example : qualifies 6 = true := by decide
example : qualifies 8 = false := by decide

def amount : Nat := 50000000 + 1000 + 100 + 5
example : amount = 50001105 := by decide

def itemValue : Nat := 7
structure Fact where
  limit : Nat := 2

def noNumber : String := "900 \"901\"" -- 999
/- 888 /- 777 -/ 666 -/
def projected (pair : Nat × Nat) : Nat := pair.1
def workItem1 : Bool := true
theorem ignored : 9 = 9 := rfl
end TestLaw
