defmodule Chapter01.Question16Test do
  use LangCase, async: true
  alias Chapter01.Question16

  doctest Chapter01.Question16

  defp set(xs), do: MapSet.new(xs)

  test "(a) table" do
    d = Question16.dfa(:a)
    assert d.start == set([1])
    assert DFA.step(d, set([1]), "a") == set([1, 2])
    assert DFA.step(d, set([1]), "b") == set([2])
    assert DFA.step(d, set([1, 2]), "b") == set([1, 2])
    assert DFA.step(d, set([2]), "a") == set([])
    assert DFA.step(d, set([2]), "b") == set([1])
    assert d.accept == set([set([1]), set([1, 2])])
  end

  test "(b) table — start is the ε-closure {1, 2}" do
    d = Question16.dfa(:b)
    assert d.start == set([1, 2])
    assert DFA.step(d, set([1, 2]), "a") == set([1, 2, 3])
    assert DFA.step(d, set([1, 2]), "b") == set([])
    assert DFA.step(d, set([1, 2, 3]), "b") == set([2, 3])
    assert DFA.step(d, set([2, 3]), "a") == set([1, 2])
    assert DFA.size(d) == 4
  end

  test "the DFAs are equivalent to the NFAs, and so is the full power-set DFA" do
    for p <- [:a, :b] do
      n = Question16.nfa(p)
      assert_language(Question16.dfa(p), &NFA.accepts?(n, &1), ~w[a b], 10)
      full = NFA.to_dfa(n, full: true)
      assert DFA.size(full) == Integer.pow(2, NFA.size(n))
      assert DFA.equivalent?(full, Question16.dfa(p))
    end
  end
end
