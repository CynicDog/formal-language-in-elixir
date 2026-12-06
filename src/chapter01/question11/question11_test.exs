defmodule Chapter01.Question11Test do
  use LangCase, async: true
  alias Chapter01.Question11

  doctest Chapter01.Question11

  alias Chapter01.Question07

  test "one accept state, same language, for every NFA of 1.7" do
    for part <- Question07.parts() do
      n = Question07.nfa(part)
      n1 = Question11.single_accept(n)
      assert MapSet.size(n1.accept) == 1
      assert NFA.equivalent?(n, n1), "part #{part}"
    end
  end
end
