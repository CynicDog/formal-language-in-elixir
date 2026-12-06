defmodule Chapter01.Question05Test do
  use LangCase, async: true
  alias Chapter01.Question05

  doctest Chapter01.Question05

  for part <- Question05.parts() do
    test "(#{part}) complement" do
      part = unquote(part)
      assert_language(Question05.dfa(part), &Question05.spec(part, &1), ~w[a b], 9)
    end
  end
end
