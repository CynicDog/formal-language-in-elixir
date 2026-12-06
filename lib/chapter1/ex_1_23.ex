defmodule Chapter1.Ex1_23 do
  @moduledoc """
  ## Exercise 1.23

  Let B be any language over Σ. Prove that B = B⁺ iff BB ⊆ B.

  ### Solution

  Recall B⁺ = BB\\* = B ∪ BB ∪ BBB ∪ ⋯, so B ⊆ B⁺ and BB ⊆ B⁺ always.

  **(⇒)** If B = B⁺ then BB ⊆ B⁺ = B.

  **(⇐)** Assume BB ⊆ B. Since B ⊆ B⁺ always, it suffices to show B⁺ ⊆ B.
  We prove by induction on k ≥ 1: if x1, …, xk ∈ B then x1⋯xk ∈ B.

    * *k = 1:* trivial.
    * *k → k + 1:* x1⋯xk ∈ B by the hypothesis, and x(k+1) ∈ B, so
      (x1⋯xk)x(k+1) ∈ BB ⊆ B.

  Every w ∈ B⁺ is such a product for some k ≥ 1, so w ∈ B. ∎

  ### Checking it by machine

  A proof covers every language; code can only check instances. But for
  *regular* B both sides of the "iff" are decidable — build DFAs for B,
  B⁺ and BB, then test equality and inclusion — so `check/1` evaluates
  `{B = B⁺, BB ⊆ B}` exactly (not by sampling) for a given expression. The
  test runs it on a list of examples where the two sides are true and false,
  and they always agree.
  """
  use Chapter1.Exercise

  @doc "`{b == b_plus, bb ⊆ b}` decided exactly with DFAs."
  def check(source, alphabet \\ ["a", "b"]) do
    nfa_b = RegExp.to_nfa(source, alphabet)
    b = nfa_b |> NFA.to_dfa()
    b_plus = NFA.concat(nfa_b, NFA.star(nfa_b)) |> NFA.to_dfa()
    bb = NFA.concat(nfa_b, nfa_b) |> NFA.to_dfa()
    {DFA.equivalent?(b, b_plus), DFA.subset?(bb, b)}
  end
end
