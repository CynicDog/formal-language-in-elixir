defmodule Chapter01.Question28Test do
  use LangCase, async: true
  alias Chapter01.Question28

  doctest Chapter01.Question28

  for part <- Question28.parts() do
    test "(#{part}) Lemma 1.55 NFA" do
      part = unquote(part)
      assert_language(Question28.nfa(part), &Question28.spec(part, &1), ~w[a b], 10)
    end
  end
end
