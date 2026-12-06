defmodule Chapter01.Question26Test do
  use LangCase, async: true
  alias Chapter01.Question26

  doctest Chapter01.Question26

  test "formal descriptions of T1 and T2" do
    assert Question26.describe(:t1) =~ "T1 = ({q1, q2}, {0, 1, 2}, {0, 1}, δ, q1)"
    assert Question26.describe(:t2) =~ "T2 = ({q1, q2, q3}, {a, b}, {0, 1}, δ, q1)"
    assert Question26.describe(:t2) =~ "q2/1"
  end
end
