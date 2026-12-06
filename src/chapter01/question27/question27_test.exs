defmodule Chapter01.Question27Test do
  use LangCase, async: true
  alias Chapter01.Question27

  doctest Chapter01.Question27

  test "invert odd positions" do
    assert FST.output(Question27.t(), "0000111") == "1010010"
    for w <- Words.upto(~w[0 1], 10), do: assert(FST.output(Question27.t(), w) == Question27.spec(w))
  end
end
