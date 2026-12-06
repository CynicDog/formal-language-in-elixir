defmodule Chapter1.Ex1_16To22Test do
  use LangCase, async: true
  alias Chapter1.{Ex1_06, Ex1_16, Ex1_17, Ex1_18, Ex1_19, Ex1_20, Ex1_21, Ex1_22}

  defp set(xs), do: MapSet.new(xs)

  describe "1.16 — subset construction" do
    test "(a) table" do
      d = Ex1_16.dfa(:a)
      assert d.start == set([1])
      assert DFA.step(d, set([1]), "a") == set([1, 2])
      assert DFA.step(d, set([1]), "b") == set([2])
      assert DFA.step(d, set([1, 2]), "b") == set([1, 2])
      assert DFA.step(d, set([2]), "a") == set([])
      assert DFA.step(d, set([2]), "b") == set([1])
      assert d.accept == set([set([1]), set([1, 2])])
    end

    test "(b) table — start is the ε-closure {1, 2}" do
      d = Ex1_16.dfa(:b)
      assert d.start == set([1, 2])
      assert DFA.step(d, set([1, 2]), "a") == set([1, 2, 3])
      assert DFA.step(d, set([1, 2]), "b") == set([])
      assert DFA.step(d, set([1, 2, 3]), "b") == set([2, 3])
      assert DFA.step(d, set([2, 3]), "a") == set([1, 2])
      assert DFA.size(d) == 4
    end

    test "the DFAs are equivalent to the NFAs, and so is the full power-set DFA" do
      for p <- [:a, :b] do
        n = Ex1_16.nfa(p)
        assert_language(Ex1_16.dfa(p), &NFA.accepts?(n, &1), ~w[a b], 10)
        full = NFA.to_dfa(n, full: true)
        assert DFA.size(full) == Integer.pow(2, NFA.size(n))
        assert DFA.equivalent?(full, Ex1_16.dfa(p))
      end
    end
  end

  test "1.17 — 4-state NFA and its 7-state reachable DFA" do
    assert NFA.size(Ex1_17.nfa()) == 4
    assert DFA.size(Ex1_17.dfa()) == 7
    assert DFA.equivalent?(Ex1_17.dfa(), RegExp.to_dfa(Ex1_17.regex(), ~w[0 1]))
    spec = &Chapter1.Spec.star?(fn u -> u in ~w[01 001 010] end, &1)
    assert_language(Ex1_17.dfa(), spec, ~w[0 1], 12)
  end

  describe "1.18 — regular expressions for 1.6" do
    for part <- Ex1_18.parts() do
      test "(#{part})" do
        part = unquote(part)
        assert_regex(Ex1_18.regex(part), &Ex1_06.spec(part, &1), ~w[0 1], 9)
      end
    end
  end

  describe "1.19 — Lemma 1.55" do
    for part <- Ex1_19.parts() do
      test "(#{part})" do
        part = unquote(part)
        assert_language(Ex1_19.nfa(part), &Ex1_19.spec(part, &1), ~w[0 1], 10)
      end
    end

    test "state counts" do
      assert Enum.map([:a, :b, :c], &NFA.size(Ex1_19.nfa(&1))) == [18, 15, 2]
    end
  end

  test "1.20 — members and non-members" do
    for {part, {src, members, others}} <- Ex1_20.table() do
      for w <- members,
          do: assert(RegExp.matches?(src, w, ~w[a b]), "#{part}: #{inspect(w)} ∈ #{src}")

      for w <- others,
          do: refute(RegExp.matches?(src, w, ~w[a b]), "#{part}: #{inspect(w)} ∉ #{src}")
    end
  end

  describe "1.21 — Lemma 1.60" do
    test "(a) gives a*b(ba*b ∪ a)*, the strings with an odd number of b's" do
      assert RegExp.to_string(Ex1_21.regex(:a)) == "a*b(ba*b ∪ a)*"
      assert_regex(Ex1_21.regex(:a), &(rem(Words.count_symbol(&1, "b"), 2) == 1), ~w[a b], 10)
    end

    test "(b) default order" do
      assert RegExp.to_string(Ex1_21.regex(:b)) == "(a ∪ b)a*b((a(a ∪ b) ∪ b)a*b)*(a ∪ ε) ∪ ε"
    end

    test "every elimination order gives an equivalent expression" do
      for p <- [:a, :b], order <- permutations(Enum.sort(Ex1_21.dfa(p).states)) do
        m = Ex1_21.dfa(p)

        assert DFA.equivalent?(RegExp.to_dfa(Ex1_21.regex(p, order), ~w[a b]), m),
               "#{p} #{inspect(order)}"
      end
    end

    defp permutations([]), do: [[]]
    defp permutations(xs), do: for(x <- xs, rest <- permutations(xs -- [x]), do: [x | rest])
  end

  test "1.22 — comment language: DFA, regex and definition agree" do
    sigma = Ex1_22.alphabet()
    assert_language(Ex1_22.dfa(), &Ex1_22.spec/1, sigma, 8)
    assert_regex(Ex1_22.regex(), &Ex1_22.spec/1, sigma, 8)
    assert_minimal(Ex1_22.dfa())
    refute Ex1_22.spec("/#/")
    assert DFA.accepts?(Ex1_22.dfa(), "/##/")
    refute DFA.accepts?(Ex1_22.dfa(), "/#a#/#/")
  end
end
