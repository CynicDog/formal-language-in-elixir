defmodule Chapter01.Question29 do
  use Chapter01.Question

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
