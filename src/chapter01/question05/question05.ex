defmodule Chapter01.Question05 do
  use Chapter01.Question

  @sigma ~w[a b]
  @parts ~w[a b c d e f g h]a

  def parts, do: @parts

  def simpler(:a), do: Recipes.contains(@sigma, "ab")
  def simpler(:b), do: Recipes.contains(@sigma, "baba")
  def simpler(:c), do: DFA.union(Recipes.contains(@sigma, "ab"), Recipes.contains(@sigma, "ba"))

  def simpler(:d) do
    DFA.new(
      start: :as,
      accept: [:as, :bs],
      delta: %{
        as: %{"a" => :as, "b" => :bs},
        bs: %{"a" => :dead, "b" => :bs},
        dead: %{["a", "b"] => :dead}
      }
    )
  end

  def simpler(:e) do
    DFA.new(
      start: :start,
      accept: [:start, :in_bs],
      delta: %{
        start: %{"a" => :after_a, "b" => :dead},
        after_a: %{"a" => :dead, "b" => :in_bs},
        in_bs: %{"a" => :after_a, "b" => :in_bs},
        dead: %{["a", "b"] => :dead}
      }
    )
  end

  def simpler(:f) do
    DFA.new(
      start: :empty,
      accept: [:empty, :only_a, :only_b],
      delta: %{
        empty: %{"a" => :only_a, "b" => :only_b},
        only_a: %{"a" => :only_a, "b" => :mixed},
        only_b: %{"a" => :mixed, "b" => :only_b},
        mixed: %{["a", "b"] => :mixed}
      }
    )
  end

  def simpler(:g), do: Recipes.count(@sigma, "a", 3, &(&1 == 2))
  def simpler(:h), do: Recipes.finite(@sigma, ["a", "b"])

  @doc "The answer: the complement of the simpler DFA."
  def dfa(part), do: DFA.complement(simpler(part))

  @doc "Direct definition of each language, for testing."
  def spec(part, w) do
    case part do
      :a -> not String.contains?(w, "ab")
      :b -> not String.contains?(w, "baba")
      :c -> not String.contains?(w, ["ab", "ba"])
      :d -> not Regex.match?(~r/^a*b*$/, w)
      :e -> not Regex.match?(~r/^(ab+)*$/, w)
      :f -> not Regex.match?(~r/^(a*|b*)$/, w)
      :g -> Words.count_symbol(w, "a") != 2
      :h -> w not in ["a", "b"]
    end
  end

  @impl true
  def diagrams do
    Enum.flat_map(@parts, fn p ->
      [{"(#{p}) simpler language", simpler(p)}, {"(#{p}) answer = complement", dfa(p)}]
    end)
  end
end
