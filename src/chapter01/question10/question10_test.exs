defmodule Chapter01.Question10Test do
  use LangCase, async: true
  alias Chapter01.Question10

  doctest Chapter01.Question10

  for part <- Question10.parts() do
    test "(#{part}) star" do
      part = unquote(part)
      assert_language(Question10.nfa(part), &Question10.spec(part, &1), ~w[0 1], 9)
    end
  end

  test "(b) 001001 is in the star although it has two 1s" do
    refute Chapter01.Question06.spec(:j, "001001")
    assert NFA.accepts?(Question10.nfa(:b), "001001")
  end

  test "(c) ∅* = {ε}" do
    assert DFA.equivalent?(NFA.to_dfa(Question10.nfa(:c)), RegExp.to_dfa("ε", ~w[0 1]))
  end
end
