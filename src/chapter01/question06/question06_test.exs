defmodule Chapter01.Question06Test do
  use LangCase, async: true
  alias Chapter01.Question06

  doctest Chapter01.Question06

  for part <- Question06.parts() do
    test "(#{part}) is correct and minimal" do
      part = unquote(part)
      assert_language(Question06.dfa(part), &Question06.spec(part, &1), ~w[0 1], 10)
      assert_minimal(Question06.dfa(part))
    end
  end
end
