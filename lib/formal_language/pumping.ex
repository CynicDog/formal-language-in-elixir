defmodule FormalLanguage.Pumping do
  @moduledoc """
  The pumping lemma (Theorem 1.70) as an executable game.

  > If A is regular, there is a p such that every s ∈ A with |s| ≥ p can be
  > split s = xyz with (1) xyⁱz ∈ A for every i ≥ 0, (2) |y| > 0, (3) |xy| ≤ p.

  A proof that A is *not* regular is a strategy in a game against an
  adversary: the adversary picks p, we pick s ∈ A with |s| ≥ p, the adversary
  picks a legal split, and we must answer with an i that pumps out of A.

  Code cannot quantify over every p, but it can *check our strategy* for each
  concrete p by trying every legal split. That is what `refute/4` does: it is
  a mechanical audit of the case analysis in a pumping-lemma proof.
  """

  alias FormalLanguage.Words

  @type split :: {String.t(), String.t(), String.t()}

  @doc """
  All splits s = xyz with |y| > 0 and |xy| ≤ p (conditions 2 and 3).

      iex> FormalLanguage.Pumping.splits("abc", 2)
      [{"", "a", "bc"}, {"", "ab", "c"}, {"a", "b", "c"}]
  """
  @spec splits(String.t(), pos_integer) :: [split]
  def splits(s, p) do
    syms = Words.symbols(s)
    n = length(syms)

    for xy <- 1..min(p, n)//1, x <- 0..(xy - 1)//1 do
      {Enum.join(Enum.take(syms, x)), Enum.join(Enum.slice(syms, x, xy - x)),
       Enum.join(Enum.drop(syms, xy))}
    end
  end

  @doc "xyⁱz."
  @spec pump(split, non_neg_integer) :: String.t()
  def pump({x, y, z}, i), do: x <> String.duplicate(y, i) <> z

  @doc """
  Audit a pumping-lemma proof for one value of p.

  Given the membership test of A and the chosen string `s` (which must be in
  A with |s| ≥ p), returns `{:ok, kills}` when *every* legal split is pumped
  out of A by some i ∈ `0..max_i`, with `kills` pairing each split with its
  witness i. Returns `{:survives, split}` if some split stays in A for all
  tried i — i.e. the chosen s does not work (see Exercise 1.30).
  """
  @spec refute((String.t() -> boolean), String.t(), pos_integer, keyword) ::
          {:ok, [{split, non_neg_integer}]} | {:survives, split}
  def refute(member?, s, p, opts \\ []) do
    max_i = Keyword.get(opts, :max_i, 3)

    unless member?.(s) and String.length(s) >= p,
      do: raise(ArgumentError, "s must be in A and have length ≥ p")

    Enum.reduce_while(splits(s, p), {:ok, []}, fn split, {:ok, kills} ->
      case Enum.find(0..max_i, &(not member?.(pump(split, &1)))) do
        nil -> {:halt, {:survives, split}}
        i -> {:cont, {:ok, [{split, i} | kills]}}
      end
    end)
    |> case do
      {:ok, kills} -> {:ok, Enum.reverse(kills)}
      other -> other
    end
  end

  @doc """
  A split of `s` that stays in A for every i ∈ `0..max_i`, or `nil`.
  """
  @spec pumpable_split((String.t() -> boolean), String.t(), pos_integer, non_neg_integer) ::
          split | nil
  def pumpable_split(member?, s, p, max_i \\ 4) do
    Enum.find(splits(s, p), fn split -> Enum.all?(0..max_i, &member?.(pump(split, &1))) end)
  end
end
