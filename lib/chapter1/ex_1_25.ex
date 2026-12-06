defmodule Chapter1.Ex1_25 do
  @moduledoc """
  ## Exercise 1.25

  Give a formal definition of the FST model of Exercise 1.24, following
  Definition 1.5, including a formal definition of its computation.
  (An FST has input alphabet Σ, output alphabet Γ and no accept states.)

  ### Solution

  **Definition.** A *finite state transducer* is a 5-tuple
  (Q, Σ, Γ, δ, q0), where

    1. Q is a finite set called the *states*,
    2. Σ is a finite set called the *input alphabet*,
    3. Γ is a finite set called the *output alphabet*,
    4. δ : Q × Σ → Q × Γ is the *transition function*,
    5. q0 ∈ Q is the *start state*.

  **Computation.** Let T = (Q, Σ, Γ, δ, q0), let w = w1w2⋯wn ∈ Σ\\*, and let
  y = y1y2⋯yn ∈ Γ\\*. T *on input w outputs y* if there is a sequence of
  states r0, r1, …, rn ∈ Q such that

    1. r0 = q0, and
    2. δ(ri, w(i+1)) = (r(i+1), y(i+1)) for i = 0, 1, …, n − 1.

  Since δ is a function, the sequence r0,…,rn and the output y are unique,
  and |y| = |w|.

  The struct `FormalLanguage.FST` is this definition in code: its fields
  are the five components, and `FST.run/2` computes r0,…,rn and y by
  following condition 2 from left to right.
  """
  use Chapter1.Exercise

  @doc "The five components of an FST, in the order of the definition."
  def components(%FST{} = t),
    do: {t.states, t.input_alphabet, t.output_alphabet, t.delta, t.start}
end
