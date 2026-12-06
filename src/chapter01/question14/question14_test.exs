defmodule Chapter01.Question14Test do
  use LangCase, async: true
  alias Chapter01.Question14

  doctest Chapter01.Question14

  alias Chapter01.Question06

  test "(a) swapping accept states complements every DFA of 1.6" do
    for part <- Question06.parts() do
      assert_language(DFA.complement(Question06.dfa(part)), &(not Question06.spec(part, &1)), ~w[0 1], 8)
    end
  end

  test "(b) but not an NFA" do
    n = Question14.n()
    assert_language(n, &Regex.match?(~r/^a*$/, &1), ["a"], 6)
    # The complement of a* over {a} is empty, yet the swapped NFA accepts "a".
    assert NFA.accepts?(Question14.swap(n), "a")
    assert NFA.accepts?(n, "a")
    # The correct construction does give ∅.
    assert DFA.empty?(Question14.nfa_complement(n))
  end
end
