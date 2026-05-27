# DeMath: pinned formal statements for review

DeMath counts a solve only when a machine-checked Lean proof passes against a
formal statement that was fixed ahead of time. This file lists those statements.
For each one, the question we would like checked is simple: does the Lean theorem
say the same thing as the stated problem? A proof against a faithful statement
(with a clean axiom set) is a genuine result; a proof against a wrong statement
proves nothing, so the statements are the thing that needs a careful eye.

## Provenance (frozen, reproducible)

We did not formalize these ourselves. They are taken verbatim from DeepMind's
[`formal-conjectures`](https://github.com/google-deepmind/formal-conjectures)
repository (Apache-2.0), apart from the Riemann hypothesis, which is mathlib's own
definition. Everything is pinned:

| | |
|---|---|
| Lean toolchain | `leanprover/lean4:v4.27.0` |
| `formal-conjectures` commit | `bcaee6031a085e19432540650e1039b7fd1cea36` (2026-05-27) |
| mathlib rev | `a3a10db0e9d66acbebf76c5e6a135066525ac900` |

Each source file is also pinned by sha256 (listed per problem below); the verifier
refuses to run if a file's hash drifts.

Provenance and checks:

- Each pinned Erdős theorem carries the upstream `@[category research open]` tag:
  the `formal-conjectures` maintainers classified it as a faithful formalization of
  an open problem, not `solved` or `test`.
- All of them compile against the pinned mathlib and pass a non-triviality check
  (below).
- The definitions they rest on are concrete and non-vacuous: `Set.IsAPOfLengthWith`
  is an AP `{a+n·d : n<l}` with `card = l` (so length ≥ 2 forces `d ≠ 0`),
  `IsSunflower` a common kernel with disjoint petals, `sumRep` the representation
  count `r_A(n)`, `maxSidonSubsetCard` the sup over Sidon subsets. Appendix A lists,
  per problem, which notions are standard mathlib and which are the problem-specific
  definitions a reviewer looks at.
- We did not write these statements: the Erdős ones are `formal-conjectures`',
  Riemann is mathlib's.

## How a proof is checked

1. **Statement-locking.** The solver supplies only the `answer` verdict and the
   proof body. We splice those into our pinned theorem and compile that, so the
   solver cannot restate, weaken, or redefine anything in the statement.
2. **Axiom whitelist.** `#print axioms <thm>` must be a subset of
   `{propext, Classical.choice, Quot.sound}`. A `sorry`, a `native_decide`, or an
   injected `axiom` shows up here and is rejected.
3. **Non-triviality check (run 2026-05-28).** Every statement below resisted
   `simp`, `decide`, `tauto`, `norm_num`, `trivial`, and `aesop` under both
   `answer(True)` and `answer(False)`, so none is vacuous or accidentally closable.
   (`erdos_28` and Riemann are plain theorems; the believed-true direction is built
   in.)

## The `answer(...)` convention

Most statements have the form `theorem … : answer(sorry) ↔ P`. `answer(sorry)`
defaults to `True`, so the published form is a placeholder. Solving means replacing
`answer(sorry)` with `answer(True)` (claim `P` holds) or `answer(False)` (claim `P`
fails) and proving the resulting `↔`. Two problems (`erdos_28`, Riemann) are plain
theorems with no verdict slot.

## Status summary

The assessment column reflects our review together with the upstream
`research open` classification. "Note" marks a formalization choice worth a second
look.

| Problem | Erdős # | Lean theorem | Assessment |
|---|---|---|---|
| Riemann hypothesis | — | `RiemannHypothesis` (mathlib) | faithful; unprovable in practice |
| Arithmetic progressions | 3 | `Erdos3.erdos_3` | faithful |
| Erdős–Hajnal | 61 | `Erdos61.erdos_61` | faithful |
| Additive basis (Erdős–Turán) | 28 | `Erdos28.erdos_28` | faithful (positive direction) |
| Erdős–Szekeres convex polygon | 107 | `Erdos107.erdos_107` | faithful |
| Sunflower (Erdős–Rado) | 20 | `Erdos20.erdos_20` | faithful; note: n/k vs w/k labels |
| Sum–product | 52 | `Erdos52.erdos_52` | faithful; note: integer formulation |
| Maximum Sidon set | 30 | `Erdos30.erdos_30` | faithful; note: upper `O(N^ε)` direction |
| Erdős–Gyárfás cycles | 64 | `Erdos64.erdos_64` | faithful; note: `k≥2` encoding |

---

## Riemann hypothesis (`riemann-hypothesis`)

DeMath statement: every nontrivial zero of the analytically-continued `ζ(s)` has
`Re(s) = 1/2`.

mathlib `Mathlib/NumberTheory/LSeries/RiemannZeta.lean`:
```lean
def RiemannHypothesis : Prop :=
  ∀ (s : ℂ) (_ : riemannZeta s = 0) (_ : ¬∃ n : ℕ, s = -2 * (n + 1)) (_ : s ≠ 1), s.re = 1 / 2
```
Excludes the trivial zeros `-2(n+1)` and the pole `s=1`. A plain theorem (no verdict
slot); solving means producing a term of this type. Correct and lockable today, but
a real proof is a once-in-a-generation event; it is listed as the headliner, not as
something we expect to be closed.

## Arithmetic progressions, Erdős #3 (`erdos-arithmetic-progressions`)

DeMath: if `∑_{a∈A} 1/a` diverges then `A` contains arbitrarily long APs.

`ErdosProblems/3.lean`, sha256 `80684dfd…2aab`:
```lean
theorem erdos_3 : answer(sorry) ↔ ∀ A : Set ℕ,
    (¬ Summable fun a : A ↦ 1 / (a : ℝ)) →
    ∃ᶠ (k : ℕ) in Filter.atTop, ∃ S ⊆ A, S.IsAPOfLength k := by sorry
```
Note: `Set.IsAPOfLength k` is a genuine `k`-term AP; for `k ≥ 2` the definition
forces common difference `d ≠ 0` (a `d=0` set collapses to a single element and
fails `card = k`).

## Erdős–Hajnal, #61 (`erdos-hajnal`)

DeMath: for every fixed `H` there is `c(H)>0` so that any `n`-vertex graph with no
induced `H` has a clique or independent set of size `≥ n^{c}`.

`ErdosProblems/61.lean`, sha256 `da9e9d21…06a2`:
```lean
def IsErdosHajnalLowerBound {α : Type*} [Fintype α] [DecidableEq α]
  (H : SimpleGraph α) (f : ℕ → ℝ) : Prop :=
  ∀ᶠ n in atTop, ∀ G : SimpleGraph (Fin n),
    (¬∃ g : α ↪ Fin n, H = G.comap g) → G.indepNum ≥ f n ∨ G.cliqueNum ≥ f n

theorem erdos_61 : answer(sorry) ↔ ∀ {α : Type*} [Fintype α] [DecidableEq α] (H : SimpleGraph α),
      ∃ c > (0 : ℝ), IsErdosHajnalLowerBound H (fun n : ℕ => (n : ℝ) ^ c) := by sorry
```
"No induced copy" is rendered as no induced embedding `g : α ↪ Fin n` with
`H = G.comap g`.

## Additive basis (Erdős–Turán), #28 (`erdos-turan-additive-basis`)

DeMath: if `A` is an additive basis of order 2 then `r_A(n)` is unbounded.

`ErdosProblems/28.lean`, sha256 `d8b19b53…caf0`:
```lean
theorem erdos_28 (A : Set ℕ) (h : (A + A)ᶜ.Finite) :
    limsup (fun (n : ℕ) => (sumRep A n : ℕ∞)) atTop = (⊤ : ℕ∞) := by sorry
```
A plain theorem (no verdict slot): solving means proving this, the believed-true
direction. A negative resolution would be a different declaration and cannot be
submitted against this theorem, so it should not be read as a two-sided gate.

## Erdős–Szekeres convex polygon, #107 (`erdos-szekeres-convex-polygon`)

DeMath: `ES(n) = 2^{n-2}+1`.

`ErdosProblems/107.lean`, sha256 `1f8584bb…07e1`:
```lean
def cardSet (n : ℕ) := { N | ∀ (pts : Finset ℝ²), pts.card = N → NonTrilinear (pts : Set ℝ²) →
  HasConvexNGon n pts }
noncomputable def f (n : ℕ) : ℕ := sInf (cardSet n)

theorem erdos_107 : answer(sorry) ↔ ∀ n ≥ 3, f n = 2^(n - 2) + 1 := by sorry
```

## Sunflower (Erdős–Rado), #20 (`erdos-sunflower`)

DeMath: for each fixed `k`, `f(k,w) ≤ C_k^w`.

`ErdosProblems/20.lean`, sha256 `a4beaa0e…63f0`:
```lean
noncomputable def f (n k : ℕ) : ℕ :=
  sInf {m | ∀ {α : Type}, ∀ (F : Set (Set α)),
    ((∀ f ∈ F, f.ncard = n) ∧ m ≤ F.ncard) → ∃ S ⊆ F, S.ncard = k ∧ IsSunflower S}

theorem erdos_20 : answer(sorry) ↔ ∃ (c : ℕ → ℕ), ∀ n k, n > 0 → f n k < (c k) ^ n := by sorry
```
Note: the repo's `f n k` uses `n` for set size (DeMath's `w`) and `k` for sunflower
size, so the labels are transposed relative to DeMath's wording; the object is the
same. `IsSunflower` is a common core with disjoint petals.

## Sum–product, #52 (`erdos-sum-product`)

DeMath (aligned to integers, see note): for a finite set of integers `A` and every
`ε>0`, `max(|A+A|,|AA|) ≫_ε |A|^{2-ε}`.

`ErdosProblems/52.lean`, sha256 `843cf417…4354`:
```lean
theorem erdos_52 : answer(sorry) ↔ ∀ (ε : ℝ), 0 < ε → ε < 1 → ∃ (C : ℝ), 0 < C ∧ ∀ (A : Finset ℤ),
    (max (A + A).card (A * A).card : ℝ) ≥ C * (A.card : ℝ) ^ (2 - ε) := by sorry
```
Note: the formal statement is the integer formulation (`A : Finset ℤ`), the standard
Erdős–Szemerédi setting; DeMath's copy is aligned to it. The reals version is a
distinct theorem; we can add an ℝ variant alongside this one if that is preferred.

## Maximum Sidon set, #30 (`erdos-sidon-set-size`)

DeMath: `E(N) = h(N) - √N = O(N^ε)` for every `ε>0`.

`ErdosProblems/30.lean`, sha256 `167052a9…2d85a`:
```lean
noncomputable abbrev h (N : ℕ) : ℕ := Finset.maxSidonSubsetCard (Finset.Icc 1 N)

theorem erdos_30 : answer(sorry) ↔
    ∀ᵉ (ε > 0), (fun N => h N - (N : Real).sqrt) =O[atTop] fun N => (N : ℝ)^(ε : ℝ) := by sorry
```
Note: this captures the upper `O(N^ε)` conjecture (`=O[atTop]`, one-sided).
Lower-bound or exact-order improvements are tracked separately by DeMath, not by
this theorem.

## Erdős–Gyárfás cycles, #64 (`erdos-gyarfas-cycles`)

DeMath: every graph with minimum degree `≥3` has a cycle whose length is a power of 2.

`ErdosProblems/64.lean`, sha256 `8c06a914…65b2`:
```lean
theorem erdos_64 : answer(sorry) ↔ ∀ (V : Type*) (G : SimpleGraph V) [Fintype V] [DecidableRel G.Adj],
        G.minDegree ≥ 3 → ∃ (k : ℕ) (v : V) (c : G.Walk v v),
            k ≥ 2 ∧ c.IsCycle ∧ c.length = 2^k := by sorry
```
Note: `k ≥ 2`, i.e. lengths in `{4,8,16,…}`, is the correct encoding: a simple cycle
has length `≥ 3`, so `2^0=1` and `2^1=2` cannot occur. DeMath's "power of 2" wording
agrees with this.

---

## Review

These statements are frozen and published for review. Corrections or objections are
welcome as issues or pull requests on the repository. The notes above (#20 labels,
#52 integer formulation, #30 scope, #64 encoding) record the formalization choices
most worth a second look. Once ratified the set is frozen; any later change is a new
pinned version with its own audit.

---

## Appendix A: what is trusted, what to review

Per the [Lean reference](https://lean-lang.org/doc/reference/latest/ValidatingProofs/),
a machine-checked proof is meaningful when the statement matches its intended meaning
and the imported library is trusted. So the review surface for each problem is the
theorem plus the problem-specific definitions it names. Core mathlib notions are the
trusted library, resolvable by name in the pinned mathlib `a3a10db`; we do not
reproduce them here.

| # | core mathlib (trusted) | definitions to review (in formal-conjectures `bcaee60`) |
|---|---|---|
| 3 | `Set ℕ`, `Summable`, `Filter.atTop`, `∃ᶠ` | `Set.IsAPOfLength` (`∃ a d, card = l ∧ s = {a+n·d : n<l}`) |
| 61 | `SimpleGraph`, `Fintype`, `↪`, `comap`, `indepNum`, `cliqueNum`, `∀ᶠ atTop` | `IsErdosHajnalLowerBound` (shown inline) |
| 28 | `Set ℕ`, `Set.Finite`, `Filter.limsup`, `ℕ∞` | `sumRep` (`1_A ∗ 1_A`, the representation count) |
| 107 | `Finset ℝ²`, `sInf` | `cardSet`, `f` (shown inline), `NonTrilinear`, `HasConvexNGon` |
| 20 | `Set (Set α)`, `Set.ncard`, `sInf` | `f` (shown inline), `IsSunflower` (common kernel, disjoint petals) |
| 52 | `Finset ℤ`, `Finset.card`, `A+A`, `A*A` | none beyond standard |
| 30 | `Finset.Icc`, `Real.sqrt`, `Asymptotics.IsBigO` (`=O[atTop]`) | `maxSidonSubsetCard`, `IsSidon` |
| 64 | `SimpleGraph`, `minDegree`, `Walk.IsCycle`, `Walk.length` | none beyond standard |

## Appendix B: sanity-check lemmas the source proves

These are shipped and machine-checked in the same files. They show the definitions
compute the right known values, and that known partial results are expressible,
which is the usual way to gain confidence in a definition without unfolding it.

- #20: `f_0_1 : f 0 1 = 1` (the sunflower-counting function on the smallest case).
- #107: `f_zero_eq : f 0 = 0`, `f_three_eq : f 3 = 3` (known small values of `ES`);
  `nonempty_cardSet : ∀ n ≥ 3, (cardSet n).Nonempty`;
  `ersz_bounds : ∀ n ≥ 3, 2^(n-2)+1 ≤ f n ∧ f n ≤ C(2n-4, n-2)+1` (the classical
  Erdős–Szekeres bounds, so `f` provably has the right order).
- #61: `variants.erha89` (the `exp(c√log n)` Erdős–Hajnal 1989 lower bound) and
  `variants.bnss23` (the `exp(c√(log n·log log n))` Bucić–Nguyen–Scott–Seymour 2023
  bound), both stated through `IsErdosHajnalLowerBound`, so the known results live in
  the same framework as the conjecture.
- #3, #28, #30, #52, #64: no auxiliary lemmas shipped; confidence rests on the
  upstream `research open` tag, the definition spot-checks in Appendix A, and the
  non-triviality check.
