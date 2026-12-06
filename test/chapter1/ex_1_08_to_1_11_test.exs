defmodule Chapter1.Ex1_08To11Test do
  use LangCase, async: true
  alias Chapter1.{Ex1_07, Ex1_08, Ex1_09, Ex1_10, Ex1_11}

  for {mod, label} <- [
        {Ex1_08, "1.8 union"},
        {Ex1_09, "1.9 concatenation"},
        {Ex1_10, "1.10 star"}
      ] do
    describe label do
      for part <- mod.parts() do
        test "(#{part})" do
          mod = unquote(mod)
          part = unquote(part)
          assert_language(mod.nfa(part), &mod.spec(part, &1), ~w[0 1], 9)
        end
      end
    end
  end

  test "1.8 — union adds exactly one state" do
    assert Enum.map(Ex1_08.parts(), &NFA.size(Ex1_08.nfa(&1))) == [9, 10]
  end

  test "1.9b — anything concatenated with ∅ is ∅" do
    assert DFA.empty?(NFA.to_dfa(Ex1_09.nfa(:b)))
  end

  test "1.10c — ∅* = {ε}" do
    assert DFA.equivalent?(NFA.to_dfa(Ex1_10.nfa(:c)), RegExp.to_dfa("ε", ~w[0 1]))
  end

  test "1.11 — one accept state, same language, for every NFA of 1.7" do
    for part <- Ex1_07.parts() do
      n = Ex1_07.nfa(part)
      n1 = Ex1_11.single_accept(n)
      assert MapSet.size(n1.accept) == 1
      assert NFA.equivalent?(n, n1), "part #{part}"
    end
  end
end
