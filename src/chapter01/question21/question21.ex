defmodule Chapter01.Question21 do
  use Chapter01.Question

  def dfa(:a) do
    DFA.new(
      start: 1,
      accept: [2],
      delta: %{1 => %{"a" => 1, "b" => 2}, 2 => %{"a" => 2, "b" => 1}}
    )
  end

  def dfa(:b) do
    DFA.new(
      start: 1,
      accept: [1, 3],
      delta: %{1 => %{["a", "b"] => 2}, 2 => %{"a" => 2, "b" => 3}, 3 => %{"a" => 1, "b" => 2}}
    )
  end

  def regex(part, order \\ nil), do: GNFA.to_regex(dfa(part), order)

  @doc "The GNFA labels after each rip, as printable `{ripped, [{from, to, regex}]}`."
  def steps(part, order \\ nil) do
    for {ripped, g} <- GNFA.steps(dfa(part), order) do
      edges =
        for {{qi, qj}, r} <- Enum.sort(g.edges), do: {qi, qj, RegExp.to_string(r)}

      {ripped, edges}
    end
  end

  @impl true
  def diagrams, do: [{"(a)", dfa(:a)}, {"(b)", dfa(:b)}]
end
