defmodule Chapter01.Question19Test do
  use LangCase, async: true
  alias Chapter01.Question19

  doctest Chapter01.Question19

  for part <- Question19.parts() do
    test "(#{part}) Lemma 1.55 NFA" do
      part = unquote(part)
      assert_language(Question19.nfa(part), &Question19.spec(part, &1), ~w[0 1], 10)
    end
  end

  test "state counts" do
    assert Enum.map([:a, :b, :c], &NFA.size(Question19.nfa(&1))) == [18, 15, 2]
  end
end
