defmodule Chapter01.Question08Test do
  use LangCase, async: true
  alias Chapter01.Question08

  doctest Chapter01.Question08

  for part <- Question08.parts() do
    test "(#{part}) union" do
      part = unquote(part)
      assert_language(Question08.nfa(part), &Question08.spec(part, &1), ~w[0 1], 9)
    end
  end

  test "union adds exactly one state" do
    assert Enum.map(Question08.parts(), &NFA.size(Question08.nfa(&1))) == [9, 10]
  end
end
