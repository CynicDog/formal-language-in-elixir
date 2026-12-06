defmodule Chapter1.Ex1_12To15Test do
  use LangCase, async: true
  alias Chapter1.{Ex1_06, Ex1_12, Ex1_13, Ex1_14, Ex1_15}

  test "1.12 — five-state DFA and b(bb)*(aa)*" do
    assert DFA.size(Ex1_12.dfa()) == 5
    assert_minimal(Ex1_12.dfa())
    assert_language(Ex1_12.dfa(), &Ex1_12.spec/1, ~w[a b], 10)
    assert_regex(Ex1_12.regex(), &Ex1_12.spec/1, ~w[a b], 10)
  end

  test "1.13 — five-state DFA for F, four-state NFA for its complement" do
    assert DFA.size(Ex1_13.dfa()) == 5
    assert_minimal(Ex1_13.dfa())
    assert_language(Ex1_13.dfa(), &Ex1_13.spec/1, ~w[0 1], 11)

    assert NFA.size(Ex1_13.complement_nfa()) == 4
    assert_language(Ex1_13.complement_nfa(), &(not Ex1_13.spec(&1)), ~w[0 1], 11)
    assert DFA.equivalent?(Ex1_13.dfa(), DFA.complement(NFA.to_dfa(Ex1_13.complement_nfa())))
  end

  test "1.14a — swapping accept states complements every DFA of 1.6" do
    for part <- Ex1_06.parts() do
      assert_language(DFA.complement(Ex1_06.dfa(part)), &(not Ex1_06.spec(part, &1)), ~w[0 1], 8)
    end
  end

  test "1.14b — but not an NFA" do
    n = Ex1_14.n()
    assert_language(n, &Regex.match?(~r/^a*$/, &1), ["a"], 6)
    # The complement of a* over {a} is empty, yet the swapped NFA accepts "a".
    assert NFA.accepts?(Ex1_14.swap(n), "a")
    assert NFA.accepts?(n, "a")
    # The correct construction does give ∅.
    assert DFA.empty?(Ex1_14.nfa_complement(n))
  end

  test "1.15 — the flawed star construction accepts a ∉ (a*b)*" do
    assert Ex1_15.counterexample(Ex1_15.n1()) == "a"
    assert NFA.accepts?(Ex1_15.bad_star(Ex1_15.n1()), "a")
    refute Chapter1.Spec.star?(&Regex.match?(~r/^a*b$/, &1), "a")
  end
end
