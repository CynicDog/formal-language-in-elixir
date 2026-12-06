defmodule Chapter01.Question10 do
  use Chapter01.Question
  alias Chapter01.{Question06, Spec}

  @pairs %{a: :b, b: :j, c: :m}
  def parts, do: @pairs |> Map.keys() |> Enum.sort()

  def nfa(part), do: NFA.star(DFA.to_nfa(Question06.dfa(@pairs[part])))

  def spec(part, w), do: Spec.star?(&Question06.spec(@pairs[part], &1), w)

  @impl true
  def diagrams, do: for(p <- parts(), do: {"(#{p}) star", nfa(p)})
end
