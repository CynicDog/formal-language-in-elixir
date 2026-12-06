defmodule Chapter01.Question17Test do
  use LangCase, async: true
  alias Chapter01.Question17

  doctest Chapter01.Question17

  test "4-state NFA and its 7-state reachable DFA" do
    assert NFA.size(Question17.nfa()) == 4
    assert DFA.size(Question17.dfa()) == 7
    assert DFA.equivalent?(Question17.dfa(), RegExp.to_dfa(Question17.regex(), ~w[0 1]))
    spec = &Chapter01.Spec.star?(fn u -> u in ~w[01 001 010] end, &1)
    assert_language(Question17.dfa(), spec, ~w[0 1], 12)
  end
end
