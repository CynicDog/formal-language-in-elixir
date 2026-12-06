defmodule Chapter01.Question16 do
  use Chapter01.Question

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
