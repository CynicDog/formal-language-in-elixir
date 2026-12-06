defmodule Chapter01.Question03Test do
  use LangCase, async: true
  alias Chapter01.Question03

  doctest Chapter01.Question03

  test "the DFA is a saturating elevator that must return to floor 3" do
    assert_language(Question03.m(), &Question03.elevator?/1, ~w[u d], 10)
    assert DFA.accepts?(Question03.m(), "uuuudd")
    refute DFA.accepts?(Question03.m(), "uuud")
  end
end
