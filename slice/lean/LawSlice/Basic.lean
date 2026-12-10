namespace LawSlice

abbrev Money := Int

structure Date where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

end LawSlice
