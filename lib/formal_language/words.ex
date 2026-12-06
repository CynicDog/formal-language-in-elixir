defmodule FormalLanguage.Words do
  @moduledoc """
  Strings over a finite alphabet Σ.

  A *word* is an Elixir binary whose symbols are its graphemes, so `"aabb"`
  is the word a·a·b·b and `""` is the empty string ε.

  `upto/2` enumerates Σ^≤n in *shortlex* (string) order. It is the brute-force
  oracle the test suite uses to check every machine against the plain-English
  definition of its language.
  """

  @type symbol :: String.t()
  @type word :: String.t()
  @type alphabet :: Enumerable.t()

  @doc "The symbols of `w`, in order."
  @spec symbols(word) :: [symbol]
  def symbols(w) when is_binary(w), do: String.graphemes(w)

  @doc "The alphabet as a sorted list."
  @spec sort(alphabet) :: [symbol]
  def sort(alphabet), do: alphabet |> Enum.uniq() |> Enum.sort()

  @doc """
  All words of length exactly `n`, in lexicographic order.

      iex> FormalLanguage.Words.of_length(["a", "b"], 2)
      ["aa", "ab", "ba", "bb"]
  """
  @spec of_length(alphabet, non_neg_integer) :: [word]
  def of_length(_alphabet, 0), do: [""]

  def of_length(alphabet, n) when n > 0 do
    sigma = sort(alphabet)
    for prefix <- of_length(sigma, n - 1), a <- sigma, do: prefix <> a
  end

  @doc """
  All words of length at most `n`, in shortlex order.

      iex> FormalLanguage.Words.upto(["0", "1"], 2)
      ["", "0", "1", "00", "01", "10", "11"]
  """
  @spec upto(alphabet, non_neg_integer) :: [word]
  def upto(alphabet, n), do: Enum.flat_map(0..n, &of_length(alphabet, &1))

  @doc "Number of (possibly overlapping) occurrences of `sub` in `w`."
  @spec count(word, word) :: non_neg_integer
  def count(w, sub) do
    k = String.length(sub)
    n = String.length(w)

    if k == 0 or k > n,
      do: 0,
      else: Enum.count(0..(n - k), &(String.slice(w, &1, k) == sub))
  end

  @doc "Number of occurrences of the single symbol `a` in `w`."
  @spec count_symbol(word, symbol) :: non_neg_integer
  def count_symbol(w, a), do: w |> symbols() |> Enum.count(&(&1 == a))
end
