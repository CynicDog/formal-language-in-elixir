defmodule FormalLanguage.LibraryTest do
  use LangCase, async: true

  doctest FormalLanguage.Words
  doctest FormalLanguage.DFA
  doctest FormalLanguage.NFA
  doctest FormalLanguage.RegExp
  doctest FormalLanguage.FST
  doctest FormalLanguage.Pumping
  doctest FormalLanguage.Recipes

  @ab ~w[a b]

  describe "DFA" do
    test "new/1 rejects a partial transition function" do
      assert_raise ArgumentError, ~r/undefined/, fn ->
        DFA.new(start: :q, accept: [], alphabet: @ab, delta: %{q: %{"a" => :q}})
      end
    end

    test "complement, product and minimisation agree with set operations" do
      even_a = Recipes.mod(@ab, "a", 2, &(&1 == 0))
      has_bb = Recipes.contains(@ab, "bb")
      e? = &(rem(Words.count_symbol(&1, "a"), 2) == 0)
      b? = &String.contains?(&1, "bb")

      assert_language(DFA.complement(even_a), &(not e?.(&1)), @ab)
      assert_language(DFA.intersection(even_a, has_bb), &(e?.(&1) and b?.(&1)), @ab)
      assert_language(DFA.union(even_a, has_bb), &(e?.(&1) or b?.(&1)), @ab)
      assert_language(DFA.difference(even_a, has_bb), &(e?.(&1) and not b?.(&1)), @ab)

      min = DFA.minimize(DFA.intersection(even_a, has_bb))
      assert DFA.size(min) == 6
      assert DFA.equivalent?(min, DFA.intersection(even_a, has_bb))
    end

    test "compare/2 returns a shortest distinguishing word" do
      assert DFA.compare(Recipes.contains(@ab, "ab"), Recipes.contains(@ab, "ba")) ==
               {:differ, "ab"}
    end

    test "recipes" do
      assert_language(Recipes.ends_with(@ab, "aba"), &String.ends_with?(&1, "aba"), @ab)
      assert_language(Recipes.starts_with(@ab, "ab"), &String.starts_with?(&1, "ab"), @ab)
      assert_language(Recipes.finite(@ab, ["", "ab"]), &(&1 in ["", "ab"]), @ab)
      assert_language(Recipes.contains(@ab, "abab"), &String.contains?(&1, "abab"), @ab)
    end
  end

  describe "NFA" do
    test "union, concat and star follow Theorems 1.45, 1.47, 1.49" do
      a = RegExp.to_nfa("a*b", @ab)
      b = RegExp.to_nfa("ba", @ab)
      in_a = &Regex.match?(~r/^a*b$/, &1)
      in_b = &(&1 == "ba")

      assert_language(NFA.union(a, b), &(in_a.(&1) or in_b.(&1)), @ab)
      assert_language(NFA.concat(a, b), &Chapter01.Spec.concat?(in_a, in_b, &1), @ab)
      assert_language(NFA.star(a), &Chapter01.Spec.star?(in_a, &1), @ab)
    end

    test "subset construction preserves the language, full or reachable" do
      n = RegExp.to_nfa("(a ∪ b)*a(a ∪ b)", @ab)
      spec = &(String.length(&1) >= 2 and String.at(&1, -2) == "a")
      assert_language(NFA.to_dfa(n), spec, @ab)
      assert DFA.size(DFA.minimize(NFA.to_dfa(n))) == 4
    end
  end

  describe "RegExp" do
    test "parse and print round-trip" do
      for src <- ["(0 ∪ 1)*000(0 ∪ 1)*", "a*b(a ∪ ba*b)*", "ε ∪ 0", "∅*", "(ab)+", "ΣΣ0Σ*"] do
        assert src |> RegExp.parse!() |> RegExp.to_string() == src
      end
    end

    test "| is accepted for ∪ and precedence is star > concat > union" do
      assert RegExp.parse!("a|bc*") ==
               {:union, {:sym, "a"}, {:concat, {:sym, "b"}, {:star, {:sym, "c"}}}}
    end

    test "syntax errors raise" do
      assert_raise ArgumentError, fn -> RegExp.parse!("(ab") end
      assert_raise ArgumentError, fn -> RegExp.parse!("a ∪") end
    end
  end

  describe "GNFA (Lemma 1.60)" do
    test "DFA → regex → DFA round trip on random-ish machines" do
      for src <- ["(ab ∪ b)*a", "a*b*", "(a ∪ b)*abb", "b(bb)*(aa)*", "∅", "ε"] do
        m = RegExp.to_dfa(src, @ab)
        assert RegExp.equivalent?(GNFA.to_regex(m), src, @ab), src
      end
    end
  end

  describe "Pumping" do
    test "every split satisfies the lemma's conditions" do
      for {x, y, z} <- Pumping.splits("aabbb", 3) do
        assert x <> y <> z == "aabbb"
        assert String.length(y) > 0 and String.length(x <> y) <= 3
      end
    end
  end
end
