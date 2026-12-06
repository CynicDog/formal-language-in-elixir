defmodule Chapter01.Question07Test do
  use LangCase, async: true
  alias Chapter01.Question07

  doctest Chapter01.Question07

  for part <- Question07.parts() do
    test "(#{part}) has the required number of states and the right language" do
      part = unquote(part)
      n = Question07.nfa(part)
      assert NFA.size(n) == Question07.required(part)
      assert_language(n, &Question07.spec(part, &1), ~w[0 1], 10)
    end
  end
end
