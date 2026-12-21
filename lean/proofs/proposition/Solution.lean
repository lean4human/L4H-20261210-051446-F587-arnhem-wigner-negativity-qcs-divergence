-- trureturing-ref: 8e9aaf9c60afecff0af6c95a63afa99573210e8c
import Target
import D5.S3.Quantum.Analysis.Wigner.ExactSmallQCS

open Filter MeasureTheory NullConeGravity HilbertSchmidt
open scoped ComplexOrder FourierTransform InnerProductSpace

private theorem arnhemPositionGraph {f qf : ArnhemQCS.H}
    (h : ArnhemQCS.IsPosition f qf) :
    ∃ hf : MemLp (fun x : ℝ => (x : ℂ) * f x) 2 volume,
      qf = D5.S3.Quantum.Analysis.Wigner.positionMul f hf := by
  change (fun x : ℝ => qf x) =ᵐ[volume] (fun x : ℝ => (x : ℂ) * f x) at h
  have hf := (Lp.memLp qf).ae_eq h
  exact ⟨hf, Lp.ext (h.trans hf.coeFn_toLp.symm)⟩

private theorem arnhemMomentumGraph {f pf : ArnhemQCS.H}
    (h : ArnhemQCS.IsMomentum f pf) :
    ∃ hf : MemLp (fun ξ : ℝ => (ξ : ℂ) * (𝓕 f : ArnhemQCS.H) ξ) 2 volume,
      pf = D5.S3.Quantum.Analysis.Wigner.momentumMul f hf := by
  let scale : ℝ := 2 * Real.pi
  let m (ξ : ℝ) : ℂ := (ξ : ℂ) * (𝓕 f : ArnhemQCS.H) ξ
  change (fun ξ : ℝ => (𝓕 pf : ArnhemQCS.H) ξ) =ᵐ[volume]
    (fun ξ : ℝ => (2 * (Real.pi : ℂ) * (ξ : ℂ)) * (𝓕 f : ArnhemQCS.H) ξ) at h
  have hscaled : (fun ξ : ℝ => (𝓕 pf : ArnhemQCS.H) ξ) =ᵐ[volume]
      (fun ξ : ℝ => (scale : ℂ) * m ξ) := by
    simpa only [scale, m, Complex.ofReal_mul, Complex.ofReal_ofNat, mul_assoc] using h
  have hscale : (scale : ℂ) ≠ 0 := by
    have hpos : 0 < scale := by
      dsimp [scale]
      positivity
    exact_mod_cast (ne_of_gt hpos)
  have hm : MemLp m 2 volume := by
    have hp := (Lp.memLp (𝓕 pf : ArnhemQCS.H)).ae_eq hscaled
    refine (hp.const_mul (scale : ℂ)⁻¹).ae_eq (Eventually.of_forall fun ξ => ?_)
    rw [← mul_assoc, inv_mul_cancel₀ hscale, one_mul]
  refine ⟨hm, ?_⟩
  let F := Lp.fourierTransformₗᵢ ℝ ℂ
  let u := D5.S3.Quantum.Analysis.Wigner.positionMul (𝓕 f) hm
  have hFourier : F (D5.S3.Quantum.Analysis.Wigner.momentumMul f hm) = scale • u := by
    change F (scale • F.symm u) = _
    calc
      F (scale • F.symm u) = F (algebraMap ℝ ℂ scale • F.symm u) := by
        rw [algebraMap_smul]
      _ = algebraMap ℝ ℂ scale • u := by rw [map_smul, F.apply_symm_apply]
      _ = scale • u := algebraMap_smul ℂ scale u
  apply F.injective
  rw [hFourier]
  apply Lp.ext
  have hu : (fun ξ : ℝ => u ξ) =ᵐ[volume] m := hm.coeFn_toLp
  filter_upwards [hscaled, Lp.coeFn_smul scale u, hu] with ξ hξ hs huξ
  change (𝓕 pf : ArnhemQCS.H) ξ = (scale • u : ArnhemQCS.H) ξ
  calc
    (𝓕 pf : ArnhemQCS.H) ξ = (scale : ℂ) * m ξ := hξ
    _ = scale • u ξ := by rw [Complex.real_smul, huξ]
    _ = (scale • u : ArnhemQCS.H) ξ := hs.symm

private theorem arnhemTraceReCongr {A B : ArnhemQCS.Op}
    (h : A = B) (hA : IsTraceClass A) (hB : IsTraceClass B) :
    (trace A hA).re = (trace B hB).re := by
  subst B
  rfl

/-- Diagonal summability for a nonnegative trace-class operator on any complex Hilbert space. -/
private theorem ArnhemBridge.summable_diag_of_nonneg {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℂ E] [CompleteSpace E] {T : E →L[ℂ] E} (hT : 0 ≤ T) (h : IsTraceClass T)
    {w : Set E} (b : HilbertBasis w ℂ E) :
    Summable (fun i => (⟪b i, T (b i)⟫_ℂ).re) := by
  simpa only [CFC.abs_of_nonneg T hT] using summable_inner_abs_of_hilbertBasis h b

/-- The upstream full-domain witnesses give values in the frozen target's range. -/
private theorem arnhemSquaredValuesOfUpstream {N c : ℝ}
    (hc : c ∈ D5.S3.Quantum.Analysis.Wigner.squaredQuadratureValues N) :
    c ∈ ArnhemQCS.squaredValues N := by
  classical
  obtain ⟨K, hK, w, Q, P, hpos, ⟨hρ, htrace⟩, hw, hwigner, hmass, hQpair, hPpair,
    hQ, hP, hρsq, hc⟩ := hc
  let ρ := integralKernelOp (volume : Measure ℝ) K hK
  obtain ⟨b, _, _, _, _⟩ := D5.S3.Quantum.Analysis.Wigner.one_mode_oscillator_basis
  let v : Set ArnhemQCS.H := Set.range (b : ℕ → ArnhemQCS.H)
  let e : ℕ ≃ v := Equiv.ofInjective _ b.orthonormal.linearIndependent.injective
  have hRange : Set.range (Subtype.val : v → ArnhemQCS.H) = v := by
    ext x
    constructor
    · rintro ⟨i, rfl⟩
      exact i.property
    · intro hx
      exact ⟨⟨x, hx⟩, rfl⟩
  have hDense : ⊤ ≤ (Submodule.span ℂ (Set.range (Subtype.val : v → ArnhemQCS.H))).topologicalClosure := by
    rw [hRange]
    exact b.dense_span.ge
  let bv := HilbertBasis.mk b.orthonormal.toSubtypeRange hDense
  have hb (n : ℕ) : bv (e n) = b n :=
    congrFun (HilbertBasis.coe_mk b.orthonormal.toSubtypeRange hDense) (e n)
  have sumOnNat (u : ArnhemQCS.H → ℝ) :
      (∑' i : v, u (bv i)) = ∑' n : ℕ, u (b n) := by
    simpa only [hb] using (e.tsum_eq (fun i : v => u (bv i))).symm
  have summableOnNat (u : ArnhemQCS.H → ℝ) (hu : Summable (fun i : v => u (bv i))) :
      Summable (fun n : ℕ => u (b n)) := by
    simpa only [Function.comp_def, hb] using e.summable_iff.mpr hu
  have hsSummable (A : ArnhemQCS.Op) (hA : HilbertSchmidt.IsHilbertSchmidt A) :
      ArnhemQCS.IsHilbertSchmidt b A :=
    summableOnNat (fun x => ‖A x‖ ^ 2) (summable_norm_sq_apply_of_hilbertBasis v bv hA)
  have hsTrace (A : ArnhemQCS.Op) (hA : IsTraceClass (star A * A)) :
      (trace (star A * A) hA).re = ArnhemQCS.hilbertSchmidtSq b A := by
    rw [trace_eq_of_hilbertBasis_of_nonneg (star_mul_self_nonneg A) hA bv]
    have hdiag (i : v) : ⟪bv i, (star A * A) (bv i)⟫_ℂ = (‖A (bv i)‖ ^ 2 : ℝ) := by
      rw [ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.mul_def,
        ContinuousLinearMap.comp_apply, ContinuousLinearMap.adjoint_inner_right,
        inner_self_eq_norm_sq_to_K]
      norm_cast
    simp_rw [hdiag]
    rw [← Complex.ofReal_tsum, Complex.ofReal_re]
    exact sumOnNat (fun x => ‖A x‖ ^ 2)
  have hρpos : ρ.IsPositive :=
    (ContinuousLinearMap.nonneg_iff_isPositive (f := ρ)).mp hpos
  have hρdiag : Summable (fun i : v => (⟪bv i, ρ (bv i)⟫_ℂ).re) := by
    exact ArnhemBridge.summable_diag_of_nonneg hpos hρ bv
  have hρtrace : (∑' n : ℕ, (⟪b n, ρ (b n)⟫_ℂ).re) = 1 := by
    have hdiag (i : v) : ⟪bv i, ρ (bv i)⟫_ℂ = ((⟪bv i, ρ (bv i)⟫_ℂ).re : ℂ) := by
      rw [← hρpos.inner_left_eq_inner_right (bv i) (bv i)]
      exact ((ContinuousLinearMap.isPositive_iff_complex ρ).mp hρpos (bv i)).1.symm
    have hdiagSum : (∑' i : v, ⟪bv i, ρ (bv i)⟫_ℂ) =
        Complex.ofReal (∑' i : v, (⟪bv i, ρ (bv i)⟫_ℂ).re) :=
      (tsum_congr hdiag).trans (Complex.ofReal_tsum _).symm
    have he := congrArg Complex.re htrace
    change (trace ρ hρ).re = 1 at he
    rw [trace_eq_of_hilbertBasis_of_nonneg hpos hρ bv, hdiagSum, Complex.ofReal_re] at he
    exact (sumOnNat (fun x => (⟪x, ρ x⟫_ℂ).re)).symm.trans he
  have hDensity : ArnhemQCS.IsDensity b ρ :=
    ⟨fun f g => (hρpos.inner_left_eq_inner_right f g).symm, hρpos.re_inner_nonneg_right,
      summableOnNat (fun x => (⟪x, ρ x⟫_ℂ).re) hρdiag, hρtrace⟩
  have hρHS := integralKernelOp_hilbertSchmidt (volume : Measure ℝ) K hK
  have hself : star ρ = ρ := hρpos.isSelfAdjoint.star_eq
  have hprod : star ρ * ρ = ρ * ρ := congrArg (· * ρ) hself
  have hPurity : (trace (ρ * ρ) hρsq).re = ArnhemQCS.hilbertSchmidtSq b ρ :=
    (arnhemTraceReCongr hprod.symm hρsq
      (isTraceClass_star_mul_self_of_isHilbertSchmidt hρHS)).trans (hsTrace ρ _)
  obtain ⟨hρsq', hPurityPos⟩ :=
    D5.S3.Quantum.Analysis.Wigner.positive_trace_one_purity hpos hρ htrace
  have hPurity' : (trace (integralKernelOp (volume : Measure ℝ) K hK *
      integralKernelOp (volume : Measure ℝ) K hK) hρsq).re = ArnhemQCS.hilbertSchmidtSq b ρ :=
    hPurity
  have hρNormPos : 0 < ArnhemQCS.hilbertSchmidtSq b ρ := by
    rw [← hPurity]
    exact hPurityPos
  refine ⟨b, ρ, Q, P, K, w, hK, integralKernelOp_ae volume K hK, hDensity, ?_, ?_, ?_,
    ?_, ?_, hsSummable ρ hρHS, hsSummable Q hQ, hsSummable P hP, hρNormPos, ?_⟩
  · simpa only [ArnhemQCS.planeMeasure, Measure.volume_eq_prod ℝ ℝ] using hw
  · apply Eventually.of_forall
    intro z
    dsimp only
    rw [hwigner z]
    unfold D5.S3.Quantum.Analysis.Wigner.wigner ArnhemQCS.wigner
    rw [one_div]
  · simpa only [ArnhemQCS.planeMeasure, Measure.volume_eq_prod ℝ ℝ] using hmass
  · intro f g qf qg hf hg
    obtain ⟨hf', rfl⟩ := arnhemPositionGraph hf
    obtain ⟨hg', rfl⟩ := arnhemPositionGraph hg
    exact hQpair f g hf' hg'
  · intro f g pf pg hf hg
    obtain ⟨hf', rfl⟩ := arnhemMomentumGraph hf
    obtain ⟨hg', rfl⟩ := arnhemMomentumGraph hg
    exact hPpair f g hf' hg'
  · simpa only [hsTrace Q (isTraceClass_star_mul_self_of_isHilbertSchmidt hQ),
      hsTrace P (isTraceClass_star_mul_self_of_isHilbertSchmidt hP), hPurity'] using hc

/-- Every exact mass admits a strictly positive squared scale below any positive threshold. -/
private theorem arnhemSquaredValuesBelow {N E : ℝ} (hN : 1 ≤ N) (hE : 0 < E) :
    ∃ c ∈ ArnhemQCS.squaredValues N, 0 < c ∧ c < E := by
  obtain ⟨c, hc, hlt⟩ :=
    D5.S3.Quantum.Analysis.Wigner.squaredQuadratureValues_approach_zero hN hE
  exact ⟨c, arnhemSquaredValuesOfUpstream hc,
    D5.S3.Quantum.Analysis.Wigner.squaredQuadratureValues_pos hc, hlt⟩

/-- Refutation of the frozen form of equation (131). -/
theorem wishpool_disproof : ¬ wishpool_target_prop := by
  intro h
  unfold wishpool_target_prop at h
  obtain ⟨N₀, hN₀, hbound⟩ := h 1 one_pos
  obtain ⟨c, hc, _, hlt⟩ := arnhemSquaredValuesBelow hN₀ one_pos
  exact (not_le_of_gt hlt) ((hbound N₀ le_rfl).2 c hc)
