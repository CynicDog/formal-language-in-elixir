defmodule Chapter1.Ex1_10 do
  @moduledoc """
  ## Exercise 1.10

  Use the construction in the proof of **Theorem 1.49** to give NFAs for the
  star of the languages of (a) Exercise 1.6b, (b) Exercise 1.6j and
  (c) Exercise 1.6m.

  ### Solution

  Theorem 1.49: add a new start state that is also accepting (so ε ∈ A\\*),
  with an ε-arrow to the old start; add ε-arrows from the old accept states
  back to the old start ("begin the next piece").

  * (a) (≥ three 1s)\\* = {ε} ∪ {w | w has ≥ three 1s}: a concatenation of
    pieces that each have three 1s has at least three 1s, and conversely one
    piece suffices.
  * (c) ∅\\* = {ε}. The new accepting start state is exactly why the
    construction needs a *new* state: ε must be accepted even when the old
    start state is not accepting (compare Exercise 1.15).
  """
  use Chapter1.Exercise
  alias Chapter1.{Ex1_06, Spec}

  @pairs %{a: :b, b: :j, c: :m}
  def parts, do: Map.keys(@pairs)

  def nfa(part), do: NFA.star(DFA.to_nfa(Ex1_06.dfa(@pairs[part])))

  def spec(part, w), do: Spec.star?(&Ex1_06.spec(@pairs[part], &1), w)

  @impl true
  def diagrams, do: for(p <- parts(), do: {"(#{p}) star", nfa(p)})
end
