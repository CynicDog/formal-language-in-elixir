defmodule Chapter1.Ex1_11 do
  @moduledoc """
  ## Exercise 1.11

  Prove that every NFA can be converted to an equivalent one that has a
  single accept state.

  ### Solution

  Let N = (Q, Σ, δ, q0, F). Build N' = (Q ∪ {q_accept}, Σ, δ', q0, {q_accept})
  where q_accept is a new state and, for q ∈ Q and a ∈ Σ_ε,

      δ'(q, a) = δ(q, a)                 if a ≠ ε or q ∉ F
      δ'(q, ε) = δ(q, ε) ∪ {q_accept}    if q ∈ F
      δ'(q_accept, a) = ∅

  *Correctness.* If N accepts w, some branch ends in a state f ∈ F after
  reading w; N' can follow the same branch and then take the ε-arrow
  f → q_accept, so N' accepts w. Conversely, an accepting branch of N' ends
  in q_accept, which has no outgoing arrows and is entered only by ε-arrows
  from states of F; dropping that last ε-move gives a branch of N that ends
  in F after reading w. Hence L(N') = L(N).

  (This needs ε-arrows. For DFAs the claim is false: {ε, a} needs two
  accept states.)

  `single_accept/1` implements N'; the tests run it on every NFA of
  Exercise 1.7 and check that the language is unchanged.
  """
  use Chapter1.Exercise

  @doc "The construction N ↦ N'."
  def single_accept(%NFA{} = n) do
    t = NFA.tag(n, :old)
    delta = Enum.reduce(t.accept, t.delta, &NFA.add_arrow(&2, &1, :eps, :q_accept))

    %NFA{
      t
      | states: MapSet.put(t.states, :q_accept),
        delta: delta,
        accept: MapSet.new([:q_accept])
    }
  end

  @impl true
  def diagrams do
    n = Chapter1.Ex1_07.nfa(:c)
    [{"N = Exercise 1.7c (two accept states)", n}, {"N' — single accept state", single_accept(n)}]
  end
end
