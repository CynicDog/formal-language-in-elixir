defmodule Chapter01.Question24Test do
  use LangCase, async: true
  alias Chapter01.Question24

  doctest Chapter01.Question24

  test "runs of T1 and T2" do
    expected = %{
      a: {~w[q1 q1 q1 q1]a, "000"},
      b: {~w[q1 q2 q2 q2]a, "111"},
      c: {~w[q1 q1 q2 q2]a, "011"},
      d: {~w[q1 q1 q2 q1 q2]a, "0101"},
      e: {~w[q1 q3]a, "1"},
      f: {~w[q1 q3 q2 q3 q2]a, "1111"},
      g: {~w[q1 q3 q2 q1 q3 q2 q1]a, "110110"},
      h: {[:q1], ""}
    }

    for {part, _} <- Question24.inputs(), do: assert(Question24.answer(part) == expected[part], "#{part}")
  end

  test "the worked examples in the text" do
    assert FST.run(Question24.t1(), "2212011") == {~w[q1 q2 q2 q2 q2 q1 q1 q1]a, "1111000"}
    assert FST.output(Question24.t2(), "abbb") == "1011"
  end
end
