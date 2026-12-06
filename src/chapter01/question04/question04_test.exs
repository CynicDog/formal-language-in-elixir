defmodule Chapter01.Question04Test do
  use LangCase, async: true
  alias Chapter01.Question04

  doctest Chapter01.Question04

  for part <- Question04.parts() do
    test "(#{part}) product DFA recognises the intersection" do
      part = unquote(part)
      assert_language(Question04.dfa(part), &Question04.spec(part, &1), ~w[a b], 9)
    end
  end

  test "product sizes and minimal sizes" do
    sizes =
      for p <- Question04.parts(),
          do: {DFA.size(Question04.dfa(p)), DFA.size(DFA.minimize(Question04.dfa(p)))}

    assert sizes == [{12, 12}, {12, 10}, {8, 7}, {6, 5}, {9, 4}, {4, 3}, {4, 4}]
  end
end
