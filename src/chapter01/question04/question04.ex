defmodule Chapter01.Question04 do
  use Chapter01.Question

  @sigma ~w[a b]
  @parts ~w[a b c d e f g]a

  def parts(:a),
    do: {Recipes.count(@sigma, "a", 3, &(&1 >= 3)), Recipes.count(@sigma, "b", 2, &(&1 >= 2))}

  def parts(:b),
    do: {Recipes.count(@sigma, "a", 3, &(&1 == 2)), Recipes.count(@sigma, "b", 2, &(&1 >= 2))}

  def parts(:c),
    do: {Recipes.mod(@sigma, "a", 2, &(&1 == 0)), Recipes.count(@sigma, "b", 3, &(&1 in 1..2))}

  def parts(:d), do: {Recipes.mod(@sigma, "a", 2, &(&1 == 0)), each_a_followed_by_b()}
  def parts(:e), do: {Recipes.starts_with(@sigma, "a"), Recipes.count(@sigma, "b", 2, &(&1 <= 1))}
  def parts(:f), do: {Recipes.mod(@sigma, "a", 2, &(&1 == 1)), Recipes.ends_with(@sigma, "b")}

  def parts(:g),
    do: {Recipes.mod(@sigma, nil, 2, &(&1 == 0)), Recipes.mod(@sigma, "a", 2, &(&1 == 1))}

  @doc """
  {w | each a in w is followed by at least one b}: after an `a` we owe a
  `b`; a second `a` before paying is fatal.
  """
  def each_a_followed_by_b do
    DFA.new(
      start: :ok,
      accept: [:ok],
      delta: %{
        ok: %{"a" => :owe, "b" => :ok},
        owe: %{"a" => :dead, "b" => :ok},
        dead: %{["a", "b"] => :dead}
      }
    )
  end

  @doc "The product DFA for a part."
  def dfa(part) do
    {left, right} = parts(part)
    DFA.intersection(left, right)
  end

  @doc "Direct definition of each language, for testing."
  def spec(part, w) do
    a = Words.count_symbol(w, "a")
    b = Words.count_symbol(w, "b")

    case part do
      :a -> a >= 3 and b >= 2
      :b -> a == 2 and b >= 2
      :c -> rem(a, 2) == 0 and b in 1..2
      :d -> rem(a, 2) == 0 and not String.contains?(w <> "$", ["aa", "a$"])
      :e -> String.starts_with?(w, "a") and b <= 1
      :f -> rem(a, 2) == 1 and String.ends_with?(w, "b")
      :g -> rem(String.length(w), 2) == 0 and rem(a, 2) == 1
    end
  end

  def parts, do: @parts

  @impl true
  def diagrams do
    Enum.flat_map(@parts, fn p ->
      {left, right} = parts(p)

      [
        {"(#{p}) left component", left},
        {"(#{p}) right component", right},
        {"(#{p}) product DFA — states are (left, right) pairs", dfa(p)}
      ]
    end)
  end
end
