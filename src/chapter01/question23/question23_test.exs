defmodule Chapter01.Question23Test do
  use LangCase, async: true
  alias Chapter01.Question23

  doctest Chapter01.Question23

  test "B = B⁺ iff BB ⊆ B, on examples where both sides vary" do
    results =
      for src <- ["a*", "a+", "(aa)*", "a", "a ∪ b", "Σ*b", "ε", "∅", "(ab)*", "b*a*", "a(a ∪ b)*", "aa*b*"],
          do: {src, Question23.check(src)}

    for {src, {left, right}} <- results, do: assert(left == right, src)
    # make sure the examples exercise both truth values
    assert Enum.any?(results, &match?({_, {true, true}}, &1))
    assert Enum.any?(results, &match?({_, {false, false}}, &1))
  end
end
