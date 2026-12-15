import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Algebra.Group.Int.Units
import Mathlib.Algebra.Ring.Rat
import Mathlib.Data.Int.Cast.Lemmas
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FinCases

/-!
# Lorentz transformations of the integer lattice

Gorard, Some Relativistic and Gravitational Properties of the Wolfram Model (arXiv 2004.14810,
p. 21, Definition 26), defines the "discrete Lorentz transformation" between inertial frames on the
integer lattice, `t' = cosh(ρ) t - sinh(ρ) x · u` with `v = tanh(ρ) u` and `u ∈ ℤⁿ` (equations 40
to 43), and applies it with the velocity `v = 5/13`. Then `cosh ρ = 13/12` and `sinh ρ = 5/12`, and
the lattice event `(t, x) = (1, 0)` goes to `(13/12, -5/12)`, off the lattice
(`gorardBoost_not_integral`).

In 1+1 dimensions no boost at all keeps the lattice: an integer matrix preserving the form
`diag(1, -1)` is diagonal with entries `±1` (`lorentz2_integral`), so the proper orthochronous group
`SO⁺(1, 1; ℤ)` is trivial (`lorentz2_integral_proper`). In 2+1 dimensions and higher this changes:
`SO⁺(1, n; ℤ)` is infinite for `n ≥ 2` (A. Schild, Discrete Space-Time and Integral Lorentz
Transformations, Canadian Journal of Mathematics 1 (1949) 29-47). Nothing is stated here for those
dimensions beyond one example, the integral boost `boost3` along the diagonal of the plane.
-/

namespace WolframPhysics

open Matrix

/-! ## 1+1 dimensions -/

/-- The integer solutions of `a² - b² = 1` are `b = 0`, `a = ±1`: the two factors of
`(a - b)(a + b) = 1` are both `1` or both `-1`. -/
theorem integral_hyperbola {a b : ℤ} (h : a * a - b * b = 1) : b = 0 ∧ (a = 1 ∨ a = -1) := by
  have h' : (a - b) * (a + b) = 1 := by rw [← h]; ring
  rcases Int.eq_one_or_neg_one_of_mul_eq_one' h' with ⟨h₁, h₂⟩ | ⟨h₁, h₂⟩ <;> omega

/-- The Minkowski form `diag(1, -1)` of 1+1 dimensions. -/
def minkowski2 (R : Type*) [CommRing R] : Matrix (Fin 2) (Fin 2) R := !![1, 0; 0, -1]

theorem lorentz2_apply {R : Type*} [CommRing R] (M : Matrix (Fin 2) (Fin 2) R) (i j : Fin 2) :
    (Mᵀ * minkowski2 R * M) i j = M 0 i * M 0 j - M 1 i * M 1 j := by
  rw [Matrix.mul_apply, Fin.sum_univ_two, Matrix.mul_apply, Matrix.mul_apply, Fin.sum_univ_two,
    Fin.sum_univ_two]
  simp [minkowski2]
  ring

/-- An integer matrix preserving the Minkowski form of 1+1 dimensions is diagonal with entries `±1`:
the lattice `ℤ²` has no Lorentz boost, only reflections of time and space. -/
theorem lorentz2_integral {M : Matrix (Fin 2) (Fin 2) ℤ}
    (h : Mᵀ * minkowski2 ℤ * M = minkowski2 ℤ) :
    M 0 1 = 0 ∧ M 1 0 = 0 ∧ (M 0 0 = 1 ∨ M 0 0 = -1) ∧ (M 1 1 = 1 ∨ M 1 1 = -1) := by
  have h₀₀ := congrFun (congrFun h 0) 0
  have h₁₁ := congrFun (congrFun h 1) 1
  rw [lorentz2_apply] at h₀₀ h₁₁
  have e₀₀ : M 0 0 * M 0 0 - M 1 0 * M 1 0 = 1 := h₀₀
  have e₁₁ : M 1 1 * M 1 1 - M 0 1 * M 0 1 = 1 := by
    have : M 0 1 * M 0 1 - M 1 1 * M 1 1 = -1 := h₁₁
    omega
  obtain ⟨hc, ha⟩ := integral_hyperbola e₀₀
  obtain ⟨hb, hd⟩ := integral_hyperbola e₁₁
  exact ⟨hb, hc, ha, hd⟩

/-- `SO⁺(1, 1; ℤ)` is trivial: an integer matrix that preserves the Minkowski form of 1+1
dimensions, has determinant 1 and keeps the direction of time is the identity. -/
theorem lorentz2_integral_proper {M : Matrix (Fin 2) (Fin 2) ℤ}
    (h : Mᵀ * minkowski2 ℤ * M = minkowski2 ℤ) (hdet : M.det = 1) (hpos : 0 < M 0 0) : M = 1 := by
  obtain ⟨hb, hc, ha, -⟩ := lorentz2_integral h
  rw [det_fin_two, hb, hc] at hdet
  have ha' : M 0 0 = 1 := by omega
  have hd' : M 1 1 = 1 := by
    rw [ha'] at hdet
    omega
  rw [eta_fin_two M, ha', hb, hc, hd', one_fin_two]

/-- The boost of velocity `v = 5/13` in 1+1 dimensions: `γ = 13/12`, `γ v = 5/12`. -/
def gorardBoost : Matrix (Fin 2) (Fin 2) ℚ := !![13 / 12, -(5 / 12); -(5 / 12), 13 / 12]

/-- It is a Lorentz transformation, `(13/12)² - (5/12)² = 1`. -/
theorem gorardBoost_lorentz : gorardBoostᵀ * minkowski2 ℚ * gorardBoost = minkowski2 ℚ := by
  ext i j
  rw [lorentz2_apply]
  fin_cases i <;> fin_cases j <;> norm_num [gorardBoost, minkowski2]

/-- It maps the lattice event `(1, 0)` to `(13/12, -5/12)`. -/
theorem gorardBoost_mulVec : gorardBoost *ᵥ ![1, 0] = ![13 / 12, -(5 / 12)] := by
  ext i
  fin_cases i <;> simp [gorardBoost, Matrix.mulVec_apply_eq_sum, Fin.sum_univ_two]

/-- The discrete Lorentz transformation of Gorard's Definition 26 does not keep the lattice: with
the paper's velocity `v = 5/13` the lattice event `(1, 0)` goes to `(13/12, -5/12)`, which has no
integer coordinates, and in 1+1 dimensions the only proper orthochronous Lorentz transformation that
keeps the lattice is the identity. Gorard, Some Relativistic and Gravitational Properties of the
Wolfram Model (arXiv 2004.14810, p. 21): "The “discrete Lorentz transformation” expresses the F′
coordinates in terms of the F coordinates as" `t' = cosh(ρ) t - sinh(ρ) x · u` (equation 43).
Witness: the event `(1, 0)` and `t' = 13/12`.
Settles: DiscreteLorentzTransformationLeavesLattice (1) -/
theorem gorardBoost_not_integral :
    gorardBoostᵀ * minkowski2 ℚ * gorardBoost = minkowski2 ℚ ∧
      (¬ ∃ p : Fin 2 → ℤ, ∀ i, (p i : ℚ) = (gorardBoost *ᵥ ![1, 0]) i) ∧
      ∀ M : Matrix (Fin 2) (Fin 2) ℤ, Mᵀ * minkowski2 ℤ * M = minkowski2 ℤ → M.det = 1 →
        0 < M 0 0 → M = 1 := by
  refine ⟨gorardBoost_lorentz, ?_, fun M h hdet hpos => lorentz2_integral_proper h hdet hpos⟩
  rintro ⟨p, hp⟩
  rw [gorardBoost_mulVec] at hp
  have h₀ : (p 0 : ℚ) = 13 / 12 := hp 0
  have h₁ : ((12 * p 0 : ℤ) : ℚ) = ((13 : ℤ) : ℚ) := by
    rw [Int.cast_mul, h₀]
    norm_num
  have h₂ : 12 * p 0 = 13 := Int.cast_inj.mp h₁
  omega

/-! ## 2+1 dimensions -/

/-- The Minkowski form `diag(1, -1, -1)` of 2+1 dimensions. -/
def minkowski3 : Matrix (Fin 3) (Fin 3) ℤ := !![1, 0, 0; 0, -1, 0; 0, 0, -1]

/-- An integer boost of 2+1 dimensions along the diagonal of the plane, with `γ = 17`. -/
def boost3 : Matrix (Fin 3) (Fin 3) ℤ := !![17, 12, 12; 12, 9, 8; 12, 8, 9]

/-- In 2+1 dimensions the lattice has a nontrivial proper orthochronous Lorentz transformation:
`boost3` preserves `diag(1, -1, -1)`, has determinant 1, keeps the direction of time and is not the
identity. So the 1+1 triviality does not extend; `SO⁺(1, n; ℤ)` is infinite for `n ≥ 2` (Schild
1949). -/
theorem boost3_integral_lorentz :
    boost3ᵀ * minkowski3 * boost3 = minkowski3 ∧ boost3.det = 1 ∧ 0 < boost3 0 0 ∧ boost3 ≠ 1 :=
  ⟨by decide +kernel, (by rw [det_fin_three]; decide +kernel), by decide +kernel, by decide +kernel⟩

end WolframPhysics
