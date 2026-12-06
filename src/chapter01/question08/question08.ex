defmodule Chapter01.Question08 do
  use Chapter01.Question
  alias Chapter01.Question06

  @pairs %{a: {:a, :b}, b: {:c, :f}}
  def parts, do: @pairs |> Map.keys() |> Enum.sort()

  def nfa(part) do
    {x, y} = @pairs[part]
    NFA.union(DFA.to_nfa(Question06.dfa(x)), DFA.to_nfa(Question06.dfa(y)))
  end

  def spec(part, w) do
    {x, y} = @pairs[part]
    Question06.spec(x, w) or Question06.spec(y, w)
  end

  @impl true
  def diagrams, do: for(p <- parts(), do: {"(#{p}) union", nfa(p)})
end
