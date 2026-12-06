defmodule Chapter01.Question19 do
  use Chapter01.Question

  @sources %{a: "(0 ∪ 1)*000(0 ∪ 1)*", b: "(((00)*(11)) ∪ 01)*", c: "∅*"}

  def parts, do: @sources |> Map.keys() |> Enum.sort()
  def source(part), do: @sources[part]
  def nfa(part), do: RegExp.to_nfa(@sources[part], ["0", "1"]) |> NFA.relabel()

  def spec(:a, w), do: String.contains?(w, "000")
  def spec(:b, w), do: Chapter01.Spec.star?(&Regex.match?(~r/^((00)*11|01)$/, &1), w)
  def spec(:c, w), do: w == ""

  @impl true
  def diagrams, do: for(p <- parts(), do: {"(#{p}) #{source(p)}", nfa(p)})
end
