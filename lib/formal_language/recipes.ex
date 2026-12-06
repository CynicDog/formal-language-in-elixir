defmodule FormalLanguage.Recipes do
  @moduledoc """
  Small DFAs for the design patterns of Section 1.1 ("Designing finite
  automata", p. 41): remember only what you need — a capped counter, a
  count modulo k, how much of a pattern you have seen so far.

  The exercises combine these with the closure constructions in
  `FormalLanguage.DFA` (product, complement) exactly as the book asks.
  """

  alias FormalLanguage.DFA

  @doc """
  Counts occurrences of `symbol` (or all symbols if `nil`, i.e. the length),
  saturating at `cap`; `accept?.(count)` decides acceptance.

      iex> m = FormalLanguage.Recipes.count(~w[a b], "a", 3, &(&1 >= 3))
      iex> FormalLanguage.DFA.accepts?(m, "babaa")
      true
  """
  @spec count(Enumerable.t(), String.t() | nil, pos_integer, (non_neg_integer -> boolean)) ::
          DFA.t()
  def count(sigma, symbol, cap, accept?) do
    DFA.from_step(
      0,
      sigma,
      fn n, a -> if symbol in [nil, a], do: min(n + 1, cap), else: n end,
      accept?
    )
  end

  @doc "Counts `symbol` (or length if `nil`) modulo `k`."
  @spec mod(Enumerable.t(), String.t() | nil, pos_integer, (non_neg_integer -> boolean)) ::
          DFA.t()
  def mod(sigma, symbol, k, accept?) do
    DFA.from_step(
      0,
      sigma,
      fn n, a -> if symbol in [nil, a], do: rem(n + 1, k), else: n end,
      accept?
    )
  end

  @doc """
  {w | w contains `pattern` as a substring}. The state is the length of the
  longest suffix of the input read so far that is a prefix of `pattern`
  (the Knuth–Morris–Pratt automaton); reaching the full length is final.
  """
  @spec contains(Enumerable.t(), String.t()) :: DFA.t()
  def contains(sigma, pattern) do
    k = String.length(pattern)

    DFA.from_step(
      0,
      sigma,
      fn
        ^k, _a -> k
        j, a -> longest_border(String.slice(pattern, 0, j) <> a, pattern)
      end,
      &(&1 == k)
    )
  end

  defp longest_border(text, pattern) do
    n = String.length(text)

    Enum.find(min(n, String.length(pattern))..0//-1, fn j ->
      String.slice(text, n - j, j) == String.slice(pattern, 0, j)
    end)
  end

  @doc "{w | w starts with `prefix`}."
  @spec starts_with(Enumerable.t(), String.t()) :: DFA.t()
  def starts_with(sigma, prefix) do
    k = String.length(prefix)

    DFA.from_step(
      0,
      sigma,
      fn
        :dead, _ -> :dead
        ^k, _ -> k
        j, a -> if String.at(prefix, j) == a, do: j + 1, else: :dead
      end,
      &(&1 == k)
    )
  end

  @doc "{w | w ends with `suffix`}: same states as `contains/2`, but nothing is final."
  @spec ends_with(Enumerable.t(), String.t()) :: DFA.t()
  def ends_with(sigma, suffix) do
    k = String.length(suffix)

    DFA.from_step(
      0,
      sigma,
      fn j, a -> longest_border(String.slice(suffix, 0, min(j, k)) <> a, suffix) end,
      &(&1 == k)
    )
  end

  @doc "Exactly the finite set `words` (a trie plus a dead state)."
  @spec finite(Enumerable.t(), [String.t()]) :: DFA.t()
  def finite(sigma, words) do
    prefixes = MapSet.new(for w <- words, i <- 0..String.length(w), do: String.slice(w, 0, i))

    DFA.from_step(
      "",
      sigma,
      fn
        :dead, _ -> :dead
        u, a -> if MapSet.member?(prefixes, u <> a), do: u <> a, else: :dead
      end,
      &(&1 in words)
    )
  end
end
