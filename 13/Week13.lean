import Minilib.Logic

namespace Week13

/-- 否定三個命題的析取，等價於分別否定每一個命題。 -/
theorem demorgan_three (p q r : Prop) :
    ¬ (p ∨ (q ∨ r)) ↔ ¬ p ∧ (¬ q ∧ ¬ r) := by
  constructor
  · intro h
    have hOuter : ¬ p ∧ ¬ (q ∨ r) := Minilib.demorgan_or.mp h
    have hInner : ¬ q ∧ ¬ r := Minilib.demorgan_or.mp hOuter.right
    exact ⟨hOuter.left, hInner⟩
  · intro h
    have hNotQR : ¬ (q ∨ r) := Minilib.demorgan_or.mpr h.right
    exact Minilib.demorgan_or.mpr ⟨h.left, hNotQR⟩

#print axioms demorgan_three

end Week13
