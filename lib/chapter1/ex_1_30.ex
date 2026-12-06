defmodule Chapter1.Ex1_30 do
  @moduledoc """
  ## Exercise 1.30

  Find the error in this "proof" that 0\\*1\\* is not regular: *assume it is,
  let p be its pumping length, take s = 0ᵖ1ᵖ ∈ 0\\*1\\*; Example 1.73 shows s
  cannot be pumped; contradiction.*

  ### Solution

  Example 1.73 shows that s cannot be pumped **in B = {0ⁿ1ⁿ}** — pumping
  breaks the *equality* of the counts. Whether a string can be pumped depends
  on the language: in 0\\*1\\* the counts need not be equal, and s pumps
  easily. Take x = ε, y = 0, z = 0^(p−1)1ᵖ; then xyⁱz = 0^(p−1+i)1ᵖ ∈ 0\\*1\\*
  for every i ≥ 0, and |y| = 1 > 0, |xy| = 1 ≤ p.

  So the claimed contradiction never happens; the "proof" imported a fact
  about one language into another.

  `pumpable_split/1` finds such a split mechanically, and the same search
  fails for B (where no split survives).
  """
  use Chapter1.Exercise

  def zero_star_one_star?(w), do: Regex.match?(~r/^0*1*$/, w)

  def b?(w),
    do: zero_star_one_star?(w) and Words.count_symbol(w, "0") == Words.count_symbol(w, "1")

  def s(p), do: String.duplicate("0", p) <> String.duplicate("1", p)

  @doc "A split of 0ᵖ1ᵖ that pumps within 0*1*."
  def pumpable_split(p), do: Pumping.pumpable_split(&zero_star_one_star?/1, s(p), p)
end
