defmodule Chapter01.Question02Test do
  use LangCase, async: true
  alias Chapter01.Question02

  doctest Chapter01.Question02

  test "formal descriptions" do
    {q, sigma, delta, q0, f} = Question02.formal(Question02.m1())
    assert {q, sigma, q0, f} == {[:q1, :q2, :q3], ["a", "b"], :q1, [:q2]}
    assert {{:q2, "b"}, :q3} in delta
    assert length(delta) == 6

    {q, _, delta, _, f} = Question02.formal(Question02.m2())
    assert {q, f} == {[:q1, :q2, :q3, :q4], [:q1, :q4]}
    assert {{:q4, "b"}, :q4} in delta

    assert Question02.describe("M1", Question02.m1()) =~ "M1 = ({q1, q2, q3}, {a, b}, δ, q1, {q2})"
  end
end
