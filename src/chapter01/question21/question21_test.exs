defmodule Chapter01.Question21Test do
  use LangCase, async: true
  alias Chapter01.Question21

  doctest Chapter01.Question21

  test "(a) gives a*b(ba*b ∪ a)*, the strings with an odd number of b's" do
    assert RegExp.to_string(Question21.regex(:a)) == "a*b(ba*b ∪ a)*"
    assert_regex(Question21.regex(:a), &(rem(Words.count_symbol(&1, "b"), 2) == 1), ~w[a b], 10)
  end

  test "(b) default order" do
    assert RegExp.to_string(Question21.regex(:b)) ==
             "(a ∪ b)a*b((a(a ∪ b) ∪ b)a*b)*(a ∪ ε) ∪ ε"
  end

  test "every elimination order gives an equivalent expression" do
    for p <- [:a, :b], order <- permutations(Enum.sort(Question21.dfa(p).states)) do
      m = Question21.dfa(p)
      assert DFA.equivalent?(RegExp.to_dfa(Question21.regex(p, order), ~w[a b]), m), "#{p} #{inspect(order)}"
    end
  end

  defp permutations([]), do: [[]]
  defp permutations(xs), do: for(x <- xs, rest <- permutations(xs -- [x]), do: [x | rest])
end
