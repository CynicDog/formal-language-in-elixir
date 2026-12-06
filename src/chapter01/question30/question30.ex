defmodule Chapter01.Question30 do
  use Chapter01.Question

  def zero_star_one_star?(w), do: Regex.match?(~r/^0*1*$/, w)

  def b?(w),
    do: zero_star_one_star?(w) and Words.count_symbol(w, "0") == Words.count_symbol(w, "1")

  def s(p), do: String.duplicate("0", p) <> String.duplicate("1", p)

  @doc "A split of 0ᵖ1ᵖ that pumps within 0*1*."
  def pumpable_split(p), do: Pumping.pumpable_split(&zero_star_one_star?/1, s(p), p)
end
