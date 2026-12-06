defmodule Chapter1.Ex1_14 do
  @moduledoc """
  ## Exercise 1.14

  (a) Show that swapping the accept and non-accept states of a DFA M for B
  gives a DFA for the complement of B; conclude that the regular languages
  are closed under complement.
  (b) Show by example that swapping the accept states of an NFA need not give
  the complement. Are the NFA-recognisable languages closed under
  complement?

  ### Solution

  **(a)** Let M = (Q, Σ, δ, q0, F) and M' = (Q, Σ, δ, q0, Q − F). M and M'
  have the same δ, so on any w both end in the *same* state δ\\*(q0, w).
  That state is in F iff it is not in Q − F. Hence M' accepts w iff M
  rejects w, i.e. L(M') = Σ\\* − B. If B is regular it has a DFA M, so
  M' witnesses that the complement is regular too.

  **(b)** Over Σ = {a}, take N with states q0 (start, accepting) and q1,
  and arrows q0 --a--> q0 and q0 --a--> q1. L(N) = a\\*, so the complement is
  ∅. Swapping gives N' with accept set {q1}, and N' accepts `a` (branch
  q0 → q1). So L(N') = a⁺ ≠ ∅.

  The argument of (a) breaks because an NFA is in a *set* of states after
  reading w: "some branch accepts" is not the negation of "some branch
  rejects" — here on `a` one branch accepts *and* one rejects.

  The class is nevertheless closed under complement: NFA languages are the
  regular languages (Corollary 1.40), so convert to a DFA, then apply (a).
  `nfa_complement/1` does exactly that.
  """
  use Chapter1.Exercise

  @doc "The counterexample NFA of part (b)."
  def n do
    NFA.new(start: :q0, accept: [:q0], delta: %{q0: %{"a" => [:q0, :q1]}})
  end

  @doc "Swap accept states of an NFA (the wrong construction)."
  def swap(%NFA{} = n), do: %NFA{n | accept: MapSet.difference(n.states, n.accept)}

  @doc "The right construction: subset construction, then complement the DFA."
  def nfa_complement(%NFA{} = n), do: n |> NFA.to_dfa() |> DFA.complement()

  @impl true
  def diagrams, do: [{"N, recognising a*", n()}, {"swap(N) recognises a⁺, not ∅", swap(n())}]
end
