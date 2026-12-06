defmodule Chapter01.Question15 do
  use Chapter01.Question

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
