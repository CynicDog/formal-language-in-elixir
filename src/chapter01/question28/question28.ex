defmodule Chapter01.Question28 do
  use Chapter01.Question

  @sources %{a: "a(abb)* ∪ b", b: "a+ ∪ (ab)+", c: "(a ∪ b+)a+b+"}

  def parts, do: @sources |> Map.keys() |> Enum.sort()
  def source(part), do: @sources[part]
  def nfa(part), do: RegExp.to_nfa(@sources[part], ["a", "b"]) |> NFA.relabel()

  def spec(:a, w), do: Regex.match?(~r/^(a(abb)*|b)$/, w)
  def spec(:b, w), do: Regex.match?(~r/^(a+|(ab)+)$/, w)
  def spec(:c, w), do: Regex.match?(~r/^(a|b+)a+b+$/, w)

  @impl true
  def diagrams, do: for(p <- parts(), do: {"(#{p}) #{source(p)}", nfa(p)})
end
