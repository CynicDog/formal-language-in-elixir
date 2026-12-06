defmodule Chapter1.Ex1_23To30Test do
  use LangCase, async: true
  alias Chapter1.{Ex1_23, Ex1_24, Ex1_25, Ex1_26, Ex1_27, Ex1_28, Ex1_29, Ex1_30}

  test "1.23 — B = B⁺ iff BB ⊆ B, on examples where both sides vary" do
    results =
      for src <- [
            "a*",
            "a+",
            "(aa)*",
            "a",
            "a ∪ b",
            "Σ*b",
            "ε",
            "∅",
            "(ab)*",
            "b*a*",
            "a(a ∪ b)*",
            "aa*b*"
          ],
          do: {src, Ex1_23.check(src)}

    for {src, {left, right}} <- results, do: assert(left == right, src)
    # make sure the examples exercise both truth values
    assert Enum.any?(results, &match?({_, {true, true}}, &1))
    assert Enum.any?(results, &match?({_, {false, false}}, &1))
  end

  test "1.24 — runs of T1 and T2" do
    expected = %{
      a: {~w[q1 q1 q1 q1]a, "000"},
      b: {~w[q1 q2 q2 q2]a, "111"},
      c: {~w[q1 q1 q2 q2]a, "011"},
      d: {~w[q1 q1 q2 q1 q2]a, "0101"},
      e: {~w[q1 q3]a, "1"},
      f: {~w[q1 q3 q2 q3 q2]a, "1111"},
      g: {~w[q1 q3 q2 q1 q3 q2 q1]a, "110110"},
      h: {[:q1], ""}
    }

    for {part, _} <- Ex1_24.inputs(), do: assert(Ex1_24.answer(part) == expected[part], "#{part}")
  end

  test "1.24 — the worked examples in the text" do
    assert FST.run(Ex1_24.t1(), "2212011") == {~w[q1 q2 q2 q2 q2 q1 q1 q1]a, "1111000"}
    assert FST.output(Ex1_24.t2(), "abbb") == "1011"
  end

  test "1.25/1.26 — formal descriptions" do
    {q, sigma, gamma, _delta, q0} = Ex1_25.components(Ex1_24.t1())

    assert {q, sigma, gamma, q0} ==
             {MapSet.new(~w[q1 q2]a), MapSet.new(~w[0 1 2]), MapSet.new(~w[0 1]), :q1}

    assert Ex1_26.describe(:t2) =~ "T2 = ({q1, q2, q3}, {a, b}, {0, 1}, δ, q1)"
    assert Ex1_26.describe(:t2) =~ "q2/1"
  end

  test "1.27 — invert odd positions" do
    assert FST.output(Ex1_27.t(), "0000111") == "1010010"
    for w <- Words.upto(~w[0 1], 10), do: assert(FST.output(Ex1_27.t(), w) == Ex1_27.spec(w))
  end

  describe "1.28 — Lemma 1.55" do
    for part <- Ex1_28.parts() do
      test "(#{part})" do
        part = unquote(part)
        assert_language(Ex1_28.nfa(part), &Ex1_28.spec(part, &1), ~w[a b], 10)
      end
    end
  end

  describe "1.29 — every split of the chosen string pumps out of the language" do
    for part <- [:a, :b, :c] do
      test "(#{part}) for p = 1..6" do
        part = unquote(part)

        for p <- 1..6 do
          s = Ex1_29.witness(part, p)
          assert {:ok, kills} = Pumping.refute(&Ex1_29.member?(part, &1), s, p)
          assert length(kills) == length(Pumping.splits(s, p))
        end
      end
    end

    test "(b) the naive choice s = a^3p fails" do
      p = 3
      s = String.duplicate("a", 3 * p)
      assert {:survives, _} = Pumping.refute(&Ex1_29.member?(:b, &1), s, p)
    end
  end

  test "1.30 — 0^p1^p pumps in 0*1* but not in {0^n1^n}" do
    for p <- 1..8 do
      assert {"", "0", _} = Ex1_30.pumpable_split(p)
      assert {:ok, _} = Pumping.refute(&Ex1_30.b?/1, Ex1_30.s(p), p)
    end
  end
end
