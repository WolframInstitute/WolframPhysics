import Mathlib.Data.Matrix.Mul
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Ring.Rat

/-!
# The completion rule (103) of ZX I is unsound

Gorard, Namuduri and Arsiwalla (arXiv 2010.02752, p. 60, equation 103) complete a multiway system
of ZX diagrams by the rules `L → R` and `R → L`, where `L` is the red (X) phase-0 state copied by
the green (Z) phase-0 copy map and `R` is its color swap, the green phase-0 state copied by the red
copy map. A rule of the ZX calculus is sound when the two sides denote proportional linear maps,
here proportional vectors of `ℂ² ⊗ ℂ²`. They are not: `L` denotes `√2 |00⟩` and `R` denotes
`√2 |++⟩ = (√2 / 2)(1, 1, 1, 1)`.

The matrices below drop the positive scalars, which do not affect proportionality, so that all
entries are rational: the green copy map `|i⟩ ↦ |ii⟩`, the red copy map times `√2`,
`|0⟩ ↦ |00⟩ + |11⟩` and `|1⟩ ↦ |01⟩ + |10⟩`, the red phase-0 state `√2 |0⟩` as `|0⟩`, and the
green phase-0 state `|0⟩ + |1⟩`. Basis order `|00⟩, |01⟩, |10⟩, |11⟩`.
-/

namespace WolframPhysics

open Matrix

/-- The green (Z) phase-0 copy map `|i⟩ ↦ |ii⟩`: its columns are the images of `|0⟩` and `|1⟩`. -/
def zCopy : Matrix (Fin 4) (Fin 2) ℚ := !![1, 0; 0, 0; 0, 0; 0, 1]

/-- The red (X) phase-0 copy map `|±⟩ ↦ |±±⟩`, times `√2`: `|0⟩ ↦ |00⟩ + |11⟩`,
`|1⟩ ↦ |01⟩ + |10⟩`. -/
def xCopy : Matrix (Fin 4) (Fin 2) ℚ := !![1, 0; 0, 1; 0, 1; 1, 0]

/-- The red (X) phase-0 state `|+⟩ + |-⟩ = √2 |0⟩`, without its scalar. -/
def redState : Fin 2 → ℚ := ![1, 0]

/-- The green (Z) phase-0 state `|0⟩ + |1⟩`. -/
def greenState : Fin 2 → ℚ := ![1, 1]

/-- The left side of equation 103, the red state copied by the green copy map: `|00⟩`. -/
def zx103Left : Fin 4 → ℚ := zCopy *ᵥ redState

/-- The right side of equation 103, the green state copied by the red copy map: `(1, 1, 1, 1)`. -/
def zx103Right : Fin 4 → ℚ := xCopy *ᵥ greenState

theorem zx103Left_apply (i : Fin 4) : zx103Left i = zCopy i 0 := by
  simp [zx103Left, redState, Matrix.mulVec_apply_eq_sum, Fin.sum_univ_two]

theorem zx103Right_apply (i : Fin 4) : zx103Right i = xCopy i 0 + xCopy i 1 := by
  simp [zx103Right, greenState, Matrix.mulVec_apply_eq_sum, Fin.sum_univ_two]

/-- The two sides of the completion rule (103) of ZX I are not proportional, either way round, so
neither `L → R` nor `R → L` is sound. Gorard, Namuduri and Arsiwalla (arXiv 2010.02752, p. 60): "In
this particular case, the completion (i.e. the minimal set of additional rewriting rules that must
be added to the multiway system in order to guarantee causal invariance) corresponds to the set"
(103). Witness: the vectors `|00⟩` and `(1, 1, 1, 1)`, which differ at `|01⟩`.
Settles: ZXICompletionRule103 (1) -/
theorem zx103_not_proportional :
    (¬ ∃ c : ℚ, zx103Right = c • zx103Left) ∧ ¬ ∃ c : ℚ, zx103Left = c • zx103Right := by
  constructor
  · rintro ⟨c, h⟩
    simpa [zx103Left_apply, zx103Right_apply, xCopy, zCopy] using congrFun h 1
  · rintro ⟨c, h⟩
    have e₀ : (1 : ℚ) = c := by
      simpa [zx103Left_apply, zx103Right_apply, xCopy, zCopy] using congrFun h 0
    have e₁ : (0 : ℚ) = c := by
      simpa [zx103Left_apply, zx103Right_apply, xCopy, zCopy] using congrFun h 1
    exact one_ne_zero (e₀.trans e₁.symm)

end WolframPhysics
