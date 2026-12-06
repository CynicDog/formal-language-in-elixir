defmodule Chapter1.Ex1_04To07Test do
  use LangCase, async: true
  alias Chapter1.{Ex1_04, Ex1_05, Ex1_06, Ex1_07}

  describe "1.4 — intersections by the product construction" do
    for part <- Ex1_04.parts() do
      test "(#{part})" do
        part = unquote(part)
        assert_language(Ex1_04.dfa(part), &Ex1_04.spec(part, &1), ~w[a b], 9)
      end
    end

    test "product sizes and minimal sizes" do
      sizes =
        for p <- Ex1_04.parts(),
            do: {DFA.size(Ex1_04.dfa(p)), DFA.size(DFA.minimize(Ex1_04.dfa(p)))}

      assert sizes == [{12, 12}, {12, 10}, {8, 7}, {6, 5}, {9, 4}, {4, 3}, {4, 4}]
    end
  end

  describe "1.5 — complements" do
    for part <- Ex1_05.parts() do
      test "(#{part})" do
        part = unquote(part)
        assert_language(Ex1_05.dfa(part), &Ex1_05.spec(part, &1), ~w[a b], 9)
      end
    end
  end

  describe "1.6 — DFA design" do
    for part <- Ex1_06.parts() do
      test "(#{part}) is correct and minimal" do
        part = unquote(part)
        assert_language(Ex1_06.dfa(part), &Ex1_06.spec(part, &1), ~w[0 1], 10)
        assert_minimal(Ex1_06.dfa(part))
      end
    end
  end

  describe "1.7 — NFAs with a given number of states" do
    for part <- Ex1_07.parts() do
      test "(#{part})" do
        part = unquote(part)
        n = Ex1_07.nfa(part)
        assert NFA.size(n) == Ex1_07.required(part)
        assert_language(n, &Ex1_07.spec(part, &1), ~w[0 1], 10)
      end
    end
  end
end
