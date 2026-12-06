defmodule Chapter1.Ex1_05 do
  @moduledoc """
  ## Exercise 1.5

  Each language is the complement of a simpler one. Build a DFA for the
  simpler language, then swap its accept and non-accept states. Σ = {a, b}.

  | part | language | simpler language (complemented) |
  |---|---|---|
  | a | w does not contain `ab` | contains `ab` |
  | b | w does not contain `baba` | contains `baba` |
  | c | w contains neither `ab` nor `ba` | contains `ab` or `ba` |
  | d | w ∉ a\\*b\\* | a\\*b\\* |
  | e | w ∉ (ab⁺)\\* | (ab⁺)\\* |
  | f | w ∉ a\\* ∪ b\\* | a\\* ∪ b\\* |
  | g | w does not contain exactly two a's | exactly two a's |
  | h | w is anything except `a` and `b` | {a, b} |

  ### Solution

  `simpler/1` is the DFA for the simpler language and `dfa/1` is
  `DFA.complement(simpler(part))`. Complementing is only this easy for a
  *DFA*, whose δ is total — every string ends in exactly one state, so
  flipping F flips the answer (see Exercise 1.14 for why NFAs differ).
  Note that every simpler DFA has an explicit dead state; forgetting it is
  the classic mistake, because after complementing it becomes the state that
  accepts all the "garbage" strings.

  Two of the simpler machines are worth reading:

    * (d) a\\*b\\*: read a's, then b's; an `a` after a `b` is fatal.
    * (e) (ab⁺)\\*: blocks that start with one `a` and continue with one or
      more `b`s. States: `:start` (accept, between blocks), `:after_a` (need
      a b), `:in_bs` (accept; another b, or start a new block with a).
  """
  use Chapter1.Exercise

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
