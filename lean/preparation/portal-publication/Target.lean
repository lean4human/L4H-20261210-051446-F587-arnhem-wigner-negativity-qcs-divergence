import Mathlib

open MeasureTheory
open scoped FourierTransform InnerProductSpace

noncomputable abbrev ArnhemQCS.H := Lp ℂ 2 (volume : Measure ℝ)
abbrev ArnhemQCS.Op := ArnhemQCS.H →L[ℂ] ArnhemQCS.H
noncomputable def ArnhemQCS.planeMeasure : Measure (ℝ × ℝ) :=
  (volume : Measure ℝ).prod volume

/-- The position kernel acts on each input as an equality in Lebesgue (L^2). -/
def ArnhemQCS.HasKernel (ρ : ArnhemQCS.Op) (K : ℝ × ℝ → ℂ) : Prop :=
  ∀ f : ArnhemQCS.H, (fun x : ℝ => (ρ f) x) =ᵐ[volume]
    fun x : ℝ => ∫ y : ℝ, K (x, y) * f y

/-- The Wigner density in real phase space is half of the paper's Wigner function. -/
noncomputable def ArnhemQCS.wigner (K : ℝ × ℝ → ℂ) (z : ℝ × ℝ) : ℂ :=
  (1 / (2 * (Real.pi : ℂ))) *
    ∫ u : ℝ, Complex.exp (Complex.I * (z.2 : ℂ) * (u : ℂ)) *
      K (z.1 - u / 2, z.1 + u / 2)

/-- The graph of position multiplication on its full domain. -/
def ArnhemQCS.IsPosition (f qf : ArnhemQCS.H) : Prop :=
  (fun x : ℝ => qf x) =ᵐ[volume] fun x : ℝ => (x : ℂ) * f x

/-- The graph of momentum in the unitary Fourier representation. -/
def ArnhemQCS.IsMomentum (f pf : ArnhemQCS.H) : Prop :=
  (fun ξ : ℝ => (𝓕 pf : ArnhemQCS.H) ξ) =ᵐ[volume]
    fun ξ : ℝ => (2 * (Real.pi : ℂ) * (ξ : ℂ)) * (𝓕 f : ArnhemQCS.H) ξ

def ArnhemQCS.IsWeakCommutator (ρ A : ArnhemQCS.Op)
    (graph : ArnhemQCS.H → ArnhemQCS.H → Prop) : Prop :=
  ∀ f g af ag : ArnhemQCS.H, graph f af → graph g ag →
    ⟪f, A g⟫_ℂ = ⟪af, ρ g⟫_ℂ - ⟪f, ρ ag⟫_ℂ

/-- Positivity and trace one via a complete orthonormal basis. -/
def ArnhemQCS.IsDensity (b : HilbertBasis ℕ ℂ ArnhemQCS.H) (ρ : ArnhemQCS.Op) : Prop :=
  (∀ f g : ArnhemQCS.H, ⟪f, ρ g⟫_ℂ = ⟪ρ f, g⟫_ℂ) ∧
  (∀ f : ArnhemQCS.H, 0 ≤ (⟪f, ρ f⟫_ℂ).re) ∧
  Summable (fun n : ℕ => (⟪b n, ρ (b n)⟫_ℂ).re) ∧
  (∑' n : ℕ, (⟪b n, ρ (b n)⟫_ℂ).re) = 1

def ArnhemQCS.IsHilbertSchmidt (b : HilbertBasis ℕ ℂ ArnhemQCS.H)
    (A : ArnhemQCS.Op) : Prop :=
  Summable (fun n : ℕ => ‖A (b n)‖ ^ 2)

noncomputable def ArnhemQCS.hilbertSchmidtSq (b : HilbertBasis ℕ ℂ ArnhemQCS.H)
    (A : ArnhemQCS.Op) : ℝ :=
  ∑' n : ℕ, ‖A (b n)‖ ^ 2

/-- Squared quadrature coherence scales at exactly the given absolute Wigner mass. -/
noncomputable def ArnhemQCS.squaredValues (N : ℝ) : Set ℝ :=
  {c | ∃ (b : HilbertBasis ℕ ℂ ArnhemQCS.H) (ρ Q P : ArnhemQCS.Op)
      (K : ℝ × ℝ → ℂ) (w : ℝ × ℝ → ℝ),
    MemLp K 2 ArnhemQCS.planeMeasure ∧ ArnhemQCS.HasKernel ρ K ∧
    ArnhemQCS.IsDensity b ρ ∧ Integrable w ArnhemQCS.planeMeasure ∧
    ((fun z : ℝ × ℝ => (w z : ℂ)) =ᵐ[ArnhemQCS.planeMeasure] ArnhemQCS.wigner K) ∧
    (∫ z, ‖w z‖ ∂ArnhemQCS.planeMeasure) = N ∧
    ArnhemQCS.IsWeakCommutator ρ Q ArnhemQCS.IsPosition ∧
    ArnhemQCS.IsWeakCommutator ρ P ArnhemQCS.IsMomentum ∧
    ArnhemQCS.IsHilbertSchmidt b ρ ∧ ArnhemQCS.IsHilbertSchmidt b Q ∧
    ArnhemQCS.IsHilbertSchmidt b P ∧ 0 < ArnhemQCS.hilbertSchmidtSq b ρ ∧
    c = (ArnhemQCS.hilbertSchmidtSq b Q + ArnhemQCS.hilbertSchmidtSq b P) /
      (2 * ArnhemQCS.hilbertSchmidtSq b ρ)}

/-- Equation (131) as a uniform lower bound at every sufficiently large exact mass. -/
def wishpool_target_prop : Prop :=
  ∀ E : ℝ, 0 < E → ∃ N₀ : ℝ, 1 ≤ N₀ ∧
    ∀ N : ℝ, N₀ ≤ N →
      (ArnhemQCS.squaredValues N).Nonempty ∧
      ∀ c ∈ ArnhemQCS.squaredValues N, E ≤ c
