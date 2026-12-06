defmodule Chapter01.Question15Test do
  use LangCase, async: true
  alias Chapter01.Question15

  doctest Chapter01.Question15

  test "the flawed star construction accepts a ∉ (a*b)*" do
    assert Question15.counterexample(Question15.n1()) == "a"
    assert NFA.accepts?(Question15.bad_star(Question15.n1()), "a")
    refute Chapter01.Spec.star?(&Regex.match?(~r/^a*b$/, &1), "a")
  end
end
