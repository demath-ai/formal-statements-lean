/-
DeMath pinned formal statements.

Each `#check` below names a theorem that DeMath verifies a solve against. The Erdős
problems come from the pinned `formal-conjectures` commit; the Riemann hypothesis is
mathlib's. If any name or signature drifts from the pinned upstream, this file stops
compiling — that is the point of the file, and CI runs it on every commit.

See docs/pinned-statements.md for the statements in full, their provenance and
sha256, the trust model, and notes on the formalization choices.
-/

import FormalConjectures.ErdosProblems.«3»
import FormalConjectures.ErdosProblems.«20»
import FormalConjectures.ErdosProblems.«28»
import FormalConjectures.ErdosProblems.«30»
import FormalConjectures.ErdosProblems.«52»
import FormalConjectures.ErdosProblems.«61»
import FormalConjectures.ErdosProblems.«64»
import FormalConjectures.ErdosProblems.«107»
import Mathlib.NumberTheory.LSeries.RiemannZeta

-- The exact theorems DeMath gates a solve on.
#check @Erdos3.erdos_3
#check @Erdos20.erdos_20
#check @Erdos28.erdos_28
#check @Erdos30.erdos_30
#check @Erdos52.erdos_52
#check @Erdos61.erdos_61
#check @Erdos64.erdos_64
#check @Erdos107.erdos_107
#check @RiemannHypothesis

-- Sanity-check lemmas the source proves: the definitions compute the right known
-- values, and known partial results are expressible in the same framework.
#check @Erdos20.f_0_1
#check @Erdos107.f_zero_eq
#check @Erdos107.f_three_eq
#check @Erdos107.nonempty_cardSet
