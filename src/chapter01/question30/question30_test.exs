defmodule Chapter01.Question30Test do
  use LangCase, async: true
  alias Chapter01.Question30

  doctest Chapter01.Question30

  test "0^p1^p pumps in 0*1* but not in {0^n1^n}" do
    for p <- 1..8 do
      assert {"", "0", _} = Question30.pumpable_split(p)
      assert {:ok, _} = Pumping.refute(&Question30.b?/1, Question30.s(p), p)
    end
  end
end
