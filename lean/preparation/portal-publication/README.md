# Lean4Human publication

**Status: preparing**

The portal freezes the statement below and registers the exact [Lean target](../../targets/proposition/Target.lean). The [Mathesis worksheet](../../PROPOSITION.md) describes source review and admission.

## Title

    Arnhem et al.’s conjecture on quadrature coherence at fixed Wigner negativity

## Original statement

    For a finite real $N\ge 1$, let $S_N$ be the set of squared quadrature coherence scales $\mathcal C(\rho)^2$ of one-mode density operators with Wigner negativity exactly $\mathcal N(\rho)=N$. The range includes pure and mixed states with finite Wigner negativity and finite quadrature coherence scale.
    
    Does the sharp lower bound on $\mathcal C(\rho)$ tend to $+\infty$ as $N\to+\infty$? In the Lean target, for every real $E>0$ there must be a real $N_0\ge1$ such that every real $N\ge N_0$ satisfies
    $$
    S_N\ne\varnothing\qquad\text{and}\qquad E\le c\quad\text{for all }c\in S_N.
    $$
    Equation (130) writes the optimum as a minimum. The target uses the infimum interpretation of the divergence in Eq. (131), so attainment is a separate issue.

## Source or original work

    Matthieu Arnhem, Valerio Crescimanna, Giuseppe Patera, and Stephan De Bièvre. Tradeoff between Wigner negativity and decoherence time for cubic Gaussian states. arXiv:2610.10073v1 [quant-ph], 7 October 2026. DOI 10.48550/arXiv.2610.10073. § XI, “Conclusion and outlook,” printed and PDF p. 23. Equation (130) fixes the exact negativity level and Eq. (131) asks for divergence as that level tends to infinity. [Paper, p. 23](https://arxiv.org/pdf/2610.10073v1#page=23)

## Definitions and assumptions

    Take $H=L^2(\mathbb R;\mathbb C)$ and let $\rho$ be a positive trace-class operator on $H$ with $\operatorname{Tr}(\rho)=1$. For its position kernel $K$, use the real phase-space density $w_\rho(q,p)=W_\rho(q,p)/2$ of Eqs. (4)–(6) and the absolute mass of Eq. (33):
    $$
    w_\rho(q,p)=\frac{1}{2\pi}\int_{\mathbb R} e^{ipu}K(q-u/2,q+u/2)\,du,\qquad
    \mathcal N(\rho)=\int_{\mathbb R^2}|w_\rho(q,p)|\,dq\,dp.
    $$
    Use integrable $w_\rho$ and equalities of kernels and phase-space densities up to sets of Lebesgue measure zero. The nonnegative-Wigner baseline is $N=1$.
    
    Let $\hat q$ act by multiplication by $x$ and use the Fourier convention $\mathcal F f(\xi)=\int_{\mathbb R}e^{-2\pi i x\xi}f(x)\,dx$, extended to $L^2$. In this convention $\hat p$ acts by multiplication by $2\pi\xi$ in the Fourier representation. Take the full domains on which the respective products lie in $L^2$. Let $Q$ and $P$ be bounded Hilbert–Schmidt extensions of the weak commutator forms
    $$
    \langle f,[A,\rho]g\rangle=\langle Af,\rho g\rangle-\langle f,\rho Ag\rangle
    \qquad(f,g\in D(A),\ A=\hat q\text{ or }\hat p).
    $$
    Then Eq. (40) gives
    $$
    \mathcal C(\rho)^2=\frac{\lVert Q\rVert_{\mathrm{HS}}^2+\lVert P\rVert_{\mathrm{HS}}^2}
    {2\operatorname{Tr}(\rho^2)}.
    $$
    Lean expresses the trace-one condition and the Hilbert–Schmidt norms through a complete orthonormal basis, using $\operatorname{Tr}(\rho^2)=\lVert\rho\rVert_{\mathrm{HS}}^2$. There is no common bound on photon number or energy.
