defmodule Chapter01.Question09 do
  use Chapter01.Question
  alias Chapter01.{Question06, Spec}

  @pairs %{a: {:g, :i}, b: {:b, :m}}
  def parts, do: @pairs |> Map.keys() |> Enum.sort()

  def nfa(part) do
    {x, y} = @pairs[part]
    NFA.concat(DFA.to_nfa(Question06.dfa(x)), DFA.to_nfa(Question06.dfa(y)))
  end

  def spec(part, w) do
    {x, y} = @pairs[part]
    Spec.concat?(&Question06.spec(x, &1), &Question06.spec(y, &1), w)
  end

  @impl true
  def diagrams, do: for(p <- parts(), do: {"(#{p}) concatenation", nfa(p)})
end
