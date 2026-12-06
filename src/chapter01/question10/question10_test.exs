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

  test "(c) ∅* = {ε}" do
    assert DFA.equivalent?(NFA.to_dfa(Question10.nfa(:c)), RegExp.to_dfa("ε", ~w[0 1]))
  end
end
