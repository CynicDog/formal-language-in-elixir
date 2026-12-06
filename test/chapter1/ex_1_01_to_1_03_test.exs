defmodule Chapter1.Ex1_01To03Test do
  use LangCase, async: true
  alias Chapter1.{Ex1_01, Ex1_02, Ex1_03}

  test "1.1 — answers match the book's selected solution (p. 94)" do
    assert Ex1_01.answers(Ex1_01.m1()) ==
             %{a: :q1, b: [:q2], c: [:q1, :q2, :q3, :q1, :q1], d: false, e: false}

    assert Ex1_01.answers(Ex1_01.m2()) ==
             %{a: :q1, b: [:q1, :q4], c: [:q1, :q1, :q1, :q2, :q4], d: true, e: true}
  end

  test "1.2 — formal descriptions" do
    {q, sigma, delta, q0, f} = Ex1_02.formal(Ex1_02.m1())
    assert {q, sigma, q0, f} == {[:q1, :q2, :q3], ["a", "b"], :q1, [:q2]}
    assert {{:q2, "b"}, :q3} in delta
    assert length(delta) == 6

    {q, _, delta, _, f} = Ex1_02.formal(Ex1_02.m2())
    assert {q, f} == {[:q1, :q2, :q3, :q4], [:q1, :q4]}
    assert {{:q4, "b"}, :q4} in delta

    assert Ex1_02.describe("M1", Ex1_02.m1()) =~ "M1 = ({q1, q2, q3}, {a, b}, δ, q1, {q2})"
  end

  test "1.3 — the DFA is a saturating elevator that must return to floor 3" do
    assert_language(Ex1_03.m(), &Ex1_03.elevator?/1, ~w[u d], 10)
    assert DFA.accepts?(Ex1_03.m(), "uuuudd")
    refute DFA.accepts?(Ex1_03.m(), "uuud")
  end
end
