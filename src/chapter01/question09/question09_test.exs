defmodule Chapter01.Question09Test do
  use LangCase, async: true
  alias Chapter01.Question09

  doctest Chapter01.Question09

  for part <- Question09.parts() do
    test "(#{part}) concatenation" do
      part = unquote(part)
      assert_language(Question09.nfa(part), &Question09.spec(part, &1), ~w[0 1], 9)
    end
  end

  test "(b) anything concatenated with ∅ is ∅" do
    assert DFA.empty?(NFA.to_dfa(Question09.nfa(:b)))
  end
end
