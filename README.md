# DeMath pinned formal statements

The formal Lean 4 statements that [DeMath](https://demath.org) verifies a solve
against. They are frozen and public so anyone can check that a machine-checked
proof against them would actually establish the stated problem.

The statements are not ours. The Erdős problems are taken verbatim from DeepMind's
[`formal-conjectures`](https://github.com/google-deepmind/formal-conjectures)
(Apache-2.0); the Riemann hypothesis is mathlib's `RiemannHypothesis`. Everything
is pinned:

| | |
|---|---|
| Lean toolchain | `leanprover/lean4:v4.27.0` |
| `formal-conjectures` commit | `bcaee6031a085e19432540650e1039b7fd1cea36` |
| mathlib rev | `a3a10db0e9d66acbebf76c5e6a135066525ac900` (via `formal-conjectures`) |

## Verify it yourself

```sh
lake exe cache get   # prebuilt mathlib oleans
lake build
```

`DemathStatements.lean` imports each pinned problem and `#check`s the exact theorem
DeMath gates on, plus the sanity-check lemmas the source proves. If any name or type
drifts from the pinned upstream, the build fails. CI runs this on every commit.

## The statements

| Problem | Erdős # | theorem |
|---|---|---|
| Riemann hypothesis | — | `RiemannHypothesis` |
| Arithmetic progressions | 3 | `Erdos3.erdos_3` |
| Sunflower (Erdős–Rado) | 20 | `Erdos20.erdos_20` |
| Additive basis (Erdős–Turán) | 28 | `Erdos28.erdos_28` |
| Maximum Sidon set | 30 | `Erdos30.erdos_30` |
| Sum–product | 52 | `Erdos52.erdos_52` |
| Erdős–Hajnal | 61 | `Erdos61.erdos_61` |
| Erdős–Gyárfás cycles | 64 | `Erdos64.erdos_64` |
| Erdős–Szekeres convex polygon | 107 | `Erdos107.erdos_107` |

`docs/pinned-statements.md` gives, for each one, the exact theorem, its provenance
and sha256, the trust model (statement-locking + axiom whitelist), and notes on the
formalization choices.

## How a proof is gated

A solver supplies only the answer verdict and the proof body; those are spliced into
the pinned theorem and compiled, so the statement cannot be restated or weakened.
A proof is accepted only if `#print axioms` is a subset of
`{propext, Classical.choice, Quot.sound}` (no `sorry`, no injected axiom).

## Review

Corrections or objections to any statement are welcome as issues or pull requests.

## License

Apache-2.0, matching the upstream sources. See `LICENSE` and `NOTICE`.
