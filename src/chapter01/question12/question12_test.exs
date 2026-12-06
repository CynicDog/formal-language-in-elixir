defmodule Chapter01.Question12Test do
  use LangCase, async: true
  alias Chapter01.Question12

  doctest Chapter01.Question12

  test "five-state DFA and b(bb)*(aa)*" do
    assert DFA.size(Question12.dfa()) == 5
    assert_minimal(Question12.dfa())
    assert_language(Question12.dfa(), &Question12.spec/1, ~w[a b], 10)
    assert_regex(Question12.regex(), &Question12.spec/1, ~w[a b], 10)
  end
end
