defmodule Chapter1.Ex1_16 do
  @moduledoc """
  ## Exercise 1.16

  Use the construction of **Theorem 1.39** (the subset construction) to
  convert the two NFAs drawn on p. 86 into equivalent DFAs.

  ### Solution

  DFA states are sets of NFA states. The start state is E({q0}), the
  ε-closure of the NFA's start; δ'(R, a) = E(⋃ δ(r, a) for r ∈ R); a set is
  accepting iff it contains an NFA accept state. `NFA.to_dfa/1` builds only
  the reachable subsets; `NFA.to_dfa(n, full: true)` builds all of P(Q),
  as the proof does literally (the extra subsets are unreachable).

  **(a)** NFA: 1 (start, accept) --a--> {1, 2}, 1 --b--> 2, 2 --b--> 1.

  | DFA state | a | b | accept? |
  |---|---|---|---|
  | → {1} | {1,2} | {2} | yes |
  | {1,2} | {1,2} | {1,2} | yes |
  | {2} | ∅ | {1} | no |
  | ∅ | ∅ | ∅ | no |

  **(b)** NFA: 1 --ε--> 2, 1 --a--> 3, 2 --a--> 1, 3 --a--> 2,
  3 --b--> {2, 3}; accept state 2. The start state is E({1}) = {1, 2}
  — forgetting the ε-closure of the start is the usual mistake.

  | DFA state | a | b | accept? |
  |---|---|---|---|
  | → {1,2} | {1,2,3} | ∅ | yes |
  | {1,2,3} | {1,2,3} | {2,3} | yes |
  | {2,3} | {1,2} | {2,3} | yes |
  | ∅ | ∅ | ∅ | no |

  For (b), δ'({2,3}, a) = E(δ(2,a) ∪ δ(3,a)) = E({1, 2}) = {1, 2}.
  """
  use Chapter1.Exercise

  def nfa(:a),
    do:
      NFA.new(
        start: 1,
        accept: [1],
        delta: %{1 => %{"a" => [1, 2], "b" => [2]}, 2 => %{"b" => [1]}}
      )

  def nfa(:b) do
    NFA.new(
      start: 1,
      accept: [2],
      delta: %{
        1 => %{:eps => [2], "a" => [3]},
        2 => %{"a" => [1]},
        3 => %{"a" => [2], "b" => [2, 3]}
      }
    )
  end

  def dfa(part), do: NFA.to_dfa(nfa(part))

  @impl true
  def diagrams do
    Enum.flat_map([:a, :b], fn p ->
      [{"(#{p}) NFA", nfa(p)}, {"(#{p}) DFA (reachable subsets)", dfa(p)}]
    end)
  end
end
