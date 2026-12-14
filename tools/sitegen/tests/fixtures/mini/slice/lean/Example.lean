/- 머리 주석 -/
namespace Mini
structure Facts where
  ready : Bool
-- <script>&"
def eligible (x : Facts) : Bool := x.ready
example : eligible ⟨true⟩ = true := by decide
example : eligible ⟨false⟩ = false := by decide
def amount : Nat := 3
example : amount = 3 := by decide
end Mini
