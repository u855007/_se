# 第 13 週｜用 AI 和 Minilib 學習 Lean 數學證明

**現代軟體工程 · 林峻德（31）**

## Lean 證明了什麼？

[Week13.lean](Week13.lean) 證明三個命題的德摩根律。對任意命題 `p`、`q`、`r`，「三者中至少有一個成立」的否定，等價於「三者都各自不成立」。

```lean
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
```

`∨` 表示「至少有一個成立」，`∧` 表示「兩個都成立」，`¬ A` 是 `A → False`，也就是「如果給我一個 `A` 的證明，我就能推出矛盾」。`↔` 要求證明兩邊能互相推出。

## 這份證明怎麼做？

Minilib 的 `demorgan_or` 已經證明 `¬ (a ∨ b) ↔ ¬ a ∧ ¬ b`。例如，若知道 `h : ¬ (a ∨ b)`，要證明 `¬ a`，就先假設 `ha : a`。由 `Or.inl ha` 得到 `a ∨ b`，再交給 `h` 得到 `False`。三命題的情況可以先把 `q ∨ r` 當成一個命題，再處理它的內層。 [Minilib.Logic 原始碼](https://github.com/ccc-lean/lean-minilib/blob/39d265da42973d435c6cb89d2f57a7241102cbc5/Minilib/Logic.lean#L74-L80)

1. **`constructor` 拆出兩個目標。** 第一個是由左推右，第二個是由右推左。每個 `intro h` 都把該方向的前提加入手上的假設。
2. **由左推右。** `.mp` 使用 Minilib 定理的正向。先從 `h` 得到 `hOuter : ¬ p ∧ ¬ (q ∨ r)`，再把 `hOuter.right` 交給同一個定理，得到 `hInner : ¬ q ∧ ¬ r`。`hOuter.left` 已經是 `¬ p` 的證明，`⟨hOuter.left, hInner⟩` 把兩份證明組成目前需要的合取。
3. **由右推左。** `.mpr` 使用定理的反向。由 `h.right : ¬ q ∧ ¬ r` 得到 `hNotQR : ¬ (q ∨ r)`，再把它和 `h.left : ¬ p` 組成一對。第二次用 `.mpr` 就得到目標 `¬ (p ∨ (q ∨ r))`。

## 為什麼這樣就算證明完畢？

在 Lean 裡，命題可以當成型別。證明一個命題，就是提供一個具有該命題型別的證明項。這裡每個 `exact` 都提供一個符合當前目標型別的證明項。兩個方向都完成後，InfoView 會顯示 `No goals`，Lean 的核心會檢查整個證明項確實具有定理宣告的型別。因為 `p`、`q`、`r` 是任意命題，這個結論適用於任何三個命題。 [Lean 4 官方教材《命題與證明》](https://lean-lang.org/theorem_proving_in_lean4/Propositions-and-Proofs/)

只把第一個分支的最後一句改成 `exact hOuter.left`，Lean 就會報型別不符。那一項只證出了 `¬ p`，當前目標還要求 `¬ q ∧ ¬ r`。這個錯誤讓我看出 `⟨hOuter.left, hInner⟩` 裡的第二份證明為何少不了。

這次用 AI 協助找出可重用的 Minilib 定理，並把每個步驟對應到 Lean 的目標。最後由 Lean 實際檢查證明。檔尾的 `#print axioms demorgan_three` 也會列出傳遞依賴的公理。這份證明的輸出顯示它沒有公理依賴，因此也確認整條證明沒有用到排中律或 `sorryAx`。

## 如何重跑

使用 VS Code 和官方 Lean 4 擴充套件安裝 Lean，或依官方手動安裝頁設定 `elan`。本專案的 `lean-toolchain` 指定 Lean 4.36.0，Lake 會取得固定版本的 Minilib。第一次建置需連網。 [官方安裝指南](https://lean-lang.org/install/) · [手動安裝](https://lean-lang.org/install/manual/)

從儲存庫根目錄執行。想逐步看目標，可以在 VS Code 開啟 `13` 資料夾和 `Week13.lean`，再把游標放到各行 tactic 前後。

```powershell
Set-Location .\13
lake build
lake env lean Week13.lean
```

本次以 Lean 4.36.0 在 Windows 建置成功，最後一個指令輸出 `'Week13.demorgan_three' does not depend on any axioms`。

## 參考資料

- [Minilib](https://github.com/ccc-lean/lean-minilib/)
- [Minilib 書的舊版邏輯章](https://ccc-lean.github.io/lean-minilib-books/book/html/Logic.html)（原連結回傳 404，上文連到本作業使用的原始碼）
- [用 Lean 學 AI 數學證明](https://cccbook.github.io/cccbook2026/%E9%9B%BB%E8%85%A6/%E6%95%B8%E5%AD%B8/%E7%94%A8Lean%E5%AD%B8AI%E6%95%B8%E5%AD%B8%E8%AD%89%E6%98%8E/)
- [用 Lean 學數學](https://cccbook.github.io/cccbook2026/%E9%9B%BB%E8%85%A6/%E6%95%B8%E5%AD%B8/%E7%94%A8Lean%E5%AD%B8%E6%95%B8%E5%AD%B8/)
