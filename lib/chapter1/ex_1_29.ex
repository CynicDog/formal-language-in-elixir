defmodule Chapter1.Ex1_29 do
  @moduledoc """
  ## Exercise 1.29

  Use the pumping lemma to show that these languages are not regular.

    a. A1 = {0ⁿ1ⁿ2ⁿ | n ≥ 0}
    b. A2 = {www | w ∈ {a, b}\\*}
    c. A3 = {a^(2ⁿ) | n ≥ 0}   (strings of a's whose length is a power of 2)

  ### Solution

  Each proof is by contradiction: assume A is regular with pumping length p,
  pick s ∈ A with |s| ≥ p, and show that *every* split s = xyz with
  |y| > 0 and |xy| ≤ p can be pumped out of A.

  **(a)** s = 0ᵖ1ᵖ2ᵖ. Since |xy| ≤ p, y lies inside the leading 0s, so
  y = 0ᵏ with k ≥ 1. Then xy²z = 0^(p+k)1ᵖ2ᵖ has more 0s than 1s, so it is
  not in A1. (Even without condition 3: if y has one kind of symbol, pumping
  unbalances the counts; if it has two kinds, xy²z has them out of order.)

  **(b)** s = aᵖb aᵖb aᵖb = www with w = aᵖb. Again y = aᵏ, k ≥ 1, inside
  the first block. Suppose xy²z = a^(p+k)b aᵖb aᵖb were uuu for some u.
  It has exactly three b's, so u has exactly one; it ends in `b`, so u
  ends in `b`; hence u = aᵐb and uuu = aᵐb aᵐb aᵐb, whose three a-blocks
  are equal — but ours are p+k, p, p. Contradiction.

  (Choosing s = aᵖaᵖaᵖ would fail: y = aaa pumps fine. The `b`s are what
  make the string rigid.)

  **(c)** s = a^(2ᵖ). Here condition 3 bounds the *size* of y:
  1 ≤ |y| ≤ |xy| ≤ p < 2ᵖ. So

      2ᵖ < |xy²z| = 2ᵖ + |y| < 2ᵖ + 2ᵖ = 2^(p+1),

  and no power of 2 lies strictly between 2ᵖ and 2^(p+1). So xy²z ∉ A3.

  ### Auditing the proofs

  `witness/2` is the string chosen for a given p. For concrete p,
  `FormalLanguage.Pumping.refute/4` tries *every* legal split and confirms
  that some i ∈ {0, …, 3} pumps it out of the language — a mechanical check
  of the case analysis above (the test does p = 1…6). It is not a proof for
  all p; the argument above is.
  """
  use Chapter1.Exercise

  def member?(:a, w), do: Regex.match?(~r/^0*1*2*$/, w) and balanced?(w, ~w[0 1 2])
  def member?(:b, w), do: thirds_equal?(w)

  def member?(:c, w) do
    n = String.length(w)
    Regex.match?(~r/^a+$/, w) and Bitwise.band(n, n - 1) == 0
  end

  defp balanced?(w, syms),
    do: syms |> Enum.map(&Words.count_symbol(w, &1)) |> Enum.uniq() |> length() == 1

  defp thirds_equal?(w) do
    n = String.length(w)
    k = div(n, 3)

    rem(n, 3) == 0 and
      String.slice(w, 0, k) == String.slice(w, k, k) and
      String.slice(w, k, k) == String.slice(w, 2 * k, k)
  end

  @doc "The string s chosen in the proof, for pumping length p."
  def witness(:a, p),
    do: String.duplicate("0", p) <> String.duplicate("1", p) <> String.duplicate("2", p)

  def witness(:b, p), do: String.duplicate(String.duplicate("a", p) <> "b", 3)
  def witness(:c, p), do: String.duplicate("a", Integer.pow(2, p))
end
