defmodule Chapter01.Question01Test do
  use LangCase, async: true
  alias Chapter01.Question01

  doctest Chapter01.Question01

  test "answers match the book's selected solution (p. 94)" do
    assert Question01.answers(Question01.m1()) ==
             %{a: :q1, b: [:q2], c: [:q1, :q2, :q3, :q1, :q1], d: false, e: false}

    assert Question01.answers(Question01.m2()) ==
             %{a: :q1, b: [:q1, :q4], c: [:q1, :q1, :q1, :q2, :q4], d: true, e: true}
  end
end
