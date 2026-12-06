defmodule Chapter1.Ex1_17 do
  @moduledoc """
  ## Exercise 1.17

  (a) Give an NFA for (01 ∪ 001 ∪ 010)\\*. (b) Convert it to a DFA, giving
  only the part reachable from the start state.

  ### Solution

  **(a)** One hub state `q` (start and accept) and a loop through it for each
  of the three words. The words `01` and `010` share the prefix `01`, so
  their loops can share the first two arrows:

      q --0--> x --1--> q                 (01)
      q --0--> x --1--> y --0--> q        (010)
      q --0--> x --0--> z --1--> q        (001)

  Four states: q, x, y, z. Reading `1` in x is genuinely nondeterministic
  (finish `01` or continue `010`).

  **(b)** The subset construction from {q} (no ε-arrows, so no closure
  needed) reaches seven of the 16 subsets:

  | DFA state | 0 | 1 | accept? |
  |---|---|---|---|
  | → {q} | {x} | ∅ | yes |
  | {x} | {z} | {q,y} | no |
  | {z} | ∅ | {q} | no |
  | {q,y} | {q,x} | ∅ | yes |
  | {q,x} | {x,z} | {q,y} | yes |
  | {x,z} | {z} | {q,y} | no |
  | ∅ | ∅ | ∅ | no |

  The test checks the table and the DFA's language against the regular
  expression.
  """
  use Chapter1.Exercise

  def nfa do
    NFA.new(
      start: :q,
      accept: [:q],
      delta: %{
        q: %{"0" => [:x]},
        x: %{"1" => [:q, :y], "0" => [:z]},
        y: %{"0" => [:q]},
        z: %{"1" => [:q]}
      }
    )
  end

  def dfa, do: NFA.to_dfa(nfa())

  def regex, do: RegExp.parse!("(01 ∪ 001 ∪ 010)*")

  @impl true
  def diagrams, do: [{"(a) NFA", nfa()}, {"(b) DFA, reachable part", dfa()}]
end
