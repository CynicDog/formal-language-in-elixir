defmodule Chapter1.Ex1_09 do
  @moduledoc """
  ## Exercise 1.9

  Use the construction in the proof of **Theorem 1.47** to give NFAs for the
  concatenation of the languages of (a) Exercises 1.6g and 1.6i, and
  (b) Exercises 1.6b and 1.6m.

  ### Solution

  Theorem 1.47: run N1; from each of its accept states take an ε-arrow to
  the start state of N2 (nondeterministically guessing "the first part ends
  here"); only N2's accept states accept.

  Part (b) is a nice sanity check: 1.6m is ∅, and A∘∅ = ∅ for every A, so
  the constructed NFA — however many states it has — accepts nothing. The
  test confirms it is empty.
  """
  use Chapter1.Exercise
  alias Chapter1.{Ex1_06, Spec}

  @pairs %{a: {:g, :i}, b: {:b, :m}}
  def parts, do: Map.keys(@pairs)

  def nfa(part) do
    {x, y} = @pairs[part]
    NFA.concat(DFA.to_nfa(Ex1_06.dfa(x)), DFA.to_nfa(Ex1_06.dfa(y)))
  end

  def spec(part, w) do
    {x, y} = @pairs[part]
    Spec.concat?(&Ex1_06.spec(x, &1), &Ex1_06.spec(y, &1), w)
  end

  @impl true
  def diagrams, do: for(p <- parts(), do: {"(#{p}) concatenation", nfa(p)})
end
