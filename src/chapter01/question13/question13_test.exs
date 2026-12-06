defmodule Chapter01.Question13Test do
  use LangCase, async: true
  alias Chapter01.Question13

  doctest Chapter01.Question13

  test "five-state DFA for F" do
    assert DFA.size(Question13.dfa()) == 5
    assert_minimal(Question13.dfa())
    assert_language(Question13.dfa(), &Question13.spec/1, ~w[0 1], 11)
  end

  test "four-state NFA for the complement, which really is the complement" do
    assert NFA.size(Question13.complement_nfa()) == 4
    assert_language(Question13.complement_nfa(), &(not Question13.spec(&1)), ~w[0 1], 11)

    assert DFA.equivalent?(
             Question13.dfa(),
             DFA.complement(NFA.to_dfa(Question13.complement_nfa()))
           )
  end
end
