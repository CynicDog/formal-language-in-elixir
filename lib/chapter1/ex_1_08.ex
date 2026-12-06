defmodule Chapter1.Ex1_08 do
  @moduledoc """
  ## Exercise 1.8

  Use the construction in the proof of **Theorem 1.45** to give NFAs for the
  union of the languages of (a) Exercises 1.6a and 1.6b, and (b) Exercises
  1.6c and 1.6f.

  ### Solution

  Theorem 1.45: given N1 and N2, add a new start state with ε-arrows to both
  old start states; keep every old accept state. The new machine guesses, at
  the very first step, which of the two languages the input belongs to.

  `nfa/1` applies `FormalLanguage.NFA.union/2` to the 1.6 machines (viewed as
  NFAs). The result has |Q1| + |Q2| + 1 states: 4 + 4 + 1 = 9 for (a) and
  5 + 4 + 1 = 10 for (b).
  """
  use Chapter1.Exercise
  alias Chapter1.Ex1_06

  @pairs %{a: {:a, :b}, b: {:c, :f}}
  def parts, do: Map.keys(@pairs)

  def nfa(part) do
    {x, y} = @pairs[part]
    NFA.union(DFA.to_nfa(Ex1_06.dfa(x)), DFA.to_nfa(Ex1_06.dfa(y)))
  end

  def spec(part, w) do
    {x, y} = @pairs[part]
    Ex1_06.spec(x, w) or Ex1_06.spec(y, w)
  end

  @impl true
  def diagrams, do: for(p <- parts(), do: {"(#{p}) union", nfa(p)})
end
