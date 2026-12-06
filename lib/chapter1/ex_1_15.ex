defmodule Chapter1.Ex1_15 do
  @moduledoc """
  ## Exercise 1.15

  A proposed proof of closure under star (Theorem 1.49) reuses N1's start
  state instead of adding a new one: keep Q1 and q1, set F = {q1} ∪ F1, and
  add ε-arrows from the accept states back to q1. Give a counterexample
  N1 for which this N does not recognise L(N1)\\*.

  ### Solution

  The flaw: making q1 accepting accepts not only ε but every string that
  *returns* to q1 — and q1 may have incoming arrows from inside N1.

  Take N1 over {a, b}: q1 loops on `a`, q1 --b--> q2, F1 = {q2}. Then
  L(N1) = a\\*b, so every non-empty string of L(N1)\\* ends in `b`.
  The bad construction makes q1 accepting, so N accepts `a` (q1 → q1).
  But `a` ∉ (a\\*b)\\*. Contradiction.

  `bad_star/1` implements the flawed construction; `counterexample/1`
  searches for the shortest word on which it disagrees with the correct
  `NFA.star/1`, and finds `a`.
  """
  use Chapter1.Exercise

  def n1, do: NFA.new(start: :q1, accept: [:q2], delta: %{q1: %{"a" => [:q1], "b" => [:q2]}})

  @doc "The flawed construction from the exercise."
  def bad_star(%NFA{} = n) do
    delta = Enum.reduce(n.accept, n.delta, &NFA.add_arrow(&2, &1, :eps, n.start))
    %NFA{n | delta: delta, accept: MapSet.put(n.accept, n.start)}
  end

  @doc "Shortest word on which `bad_star(n)` and the real star disagree (or nil)."
  def counterexample(n) do
    case DFA.compare(NFA.to_dfa(bad_star(n)), NFA.to_dfa(NFA.star(n))) do
      :equal -> nil
      {:differ, w} -> w
    end
  end

  @impl true
  def diagrams do
    [
      {"N1, recognising a*b", n1()},
      {"bad_star(N1) — accepts a", bad_star(n1())},
      {"correct NFA.star(N1)", NFA.star(n1())}
    ]
  end
end
