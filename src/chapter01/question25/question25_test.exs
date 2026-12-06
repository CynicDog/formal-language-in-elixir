defmodule Chapter01.Question25Test do
  use LangCase, async: true
  alias Chapter01.Question25

  doctest Chapter01.Question25

  test "an FST is a 5-tuple (Q, Σ, Γ, δ, q0)" do
    {q, sigma, gamma, _delta, q0} = Question25.components(Chapter01.Question24.t1())
    assert {q, sigma, gamma, q0} == {MapSet.new(~w[q1 q2]a), MapSet.new(~w[0 1 2]), MapSet.new(~w[0 1]), :q1}
  end
end
