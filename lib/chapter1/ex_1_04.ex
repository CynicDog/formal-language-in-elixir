defmodule Chapter1.Ex1_04 do
  @moduledoc """
  ## Exercise 1.4

  Each language is the intersection of two simpler ones. Build DFAs for the
  simpler languages and combine them with the product construction of
  footnote 3 (p. 46). Σ = {a, b}.

  | part | language | = left ∩ right |
  |---|---|---|
  | a | ≥ 3 a's and ≥ 2 b's | `#a ≥ 3` ∩ `#b ≥ 2` |
  | b | exactly 2 a's and ≥ 2 b's | `#a = 2` ∩ `#b ≥ 2` |
  | c | even # of a's and one or two b's | `#a even` ∩ `#b ∈ {1,2}` |
  | d | even # of a's and each a followed by ≥ 1 b | `#a even` ∩ `no a without a b right after` |
  | e | starts with a and at most one b | `starts with a` ∩ `#b ≤ 1` |
  | f | odd # of a's and ends with b | `#a odd` ∩ `ends with b` |
  | g | even length and odd # of a's | `|w| even` ∩ `#a odd` |

  ### Solution

  The building blocks are the textbook design patterns (see
  `FormalLanguage.Recipes`): a *capped counter* remembers min(#a, k), a
  *parity* bit remembers #a mod 2. `parts/1` returns the two DFAs and
  `dfa/1` is their product: states are pairs `(r1, r2)` and a pair accepts
  iff both components do.

  The product is built in full, as in the proof, so it may contain states
  that could be merged (the book points this out for parts (b) and (d)).
  `DFA.minimize/1` performs exactly that merging; the test suite records the
  sizes:

  | part | \\|left\\| × \\|right\\| = product | minimal DFA |
  |---|---|---|
  | a | 4 × 3 = 12 | 12 |
  | b | 4 × 3 = 12 | 10 |
  | c | 2 × 4 = 8 | 7 |
  | d | 2 × 3 = 6 | 5 |
  | e | 3 × 3 = 9 | 4 |
  | f | 2 × 2 = 4 | 3 |
  | g | 2 × 2 = 4 | 4 |

  In (b) the three pairs `(3, _)` ("too many a's") reject forever and
  collapse into one dead state; in (c) and (d) the "too many b's" / "an `a`
  was not followed by `b`" pairs collapse likewise; in (e) every pair whose
  first component is "did not start with a" is dead; in (f) the pairs
  `(even, ends in b)` and `(even, doesn't)` are equivalent, because the
  next symbol decides both components anew.
  """
  use Chapter1.Exercise

  @sigma ~w[a b]
  @parts ~w[a b c d e f g]a

  def parts(:a),
    do: {Recipes.count(@sigma, "a", 3, &(&1 >= 3)), Recipes.count(@sigma, "b", 2, &(&1 >= 2))}

  def parts(:b),
    do: {Recipes.count(@sigma, "a", 3, &(&1 == 2)), Recipes.count(@sigma, "b", 2, &(&1 >= 2))}

  def parts(:c),
    do: {Recipes.mod(@sigma, "a", 2, &(&1 == 0)), Recipes.count(@sigma, "b", 3, &(&1 in 1..2))}

  def parts(:d), do: {Recipes.mod(@sigma, "a", 2, &(&1 == 0)), each_a_followed_by_b()}
  def parts(:e), do: {Recipes.starts_with(@sigma, "a"), Recipes.count(@sigma, "b", 2, &(&1 <= 1))}
  def parts(:f), do: {Recipes.mod(@sigma, "a", 2, &(&1 == 1)), Recipes.ends_with(@sigma, "b")}

  def parts(:g),
    do: {Recipes.mod(@sigma, nil, 2, &(&1 == 0)), Recipes.mod(@sigma, "a", 2, &(&1 == 1))}

  @doc """
  {w | each a in w is followed by at least one b}: after an `a` we owe a
  `b`; a second `a` before paying is fatal.
  """
  def each_a_followed_by_b do
    DFA.new(
      start: :ok,
      accept: [:ok],
      delta: %{
        ok: %{"a" => :owe, "b" => :ok},
        owe: %{"a" => :dead, "b" => :ok},
        dead: %{["a", "b"] => :dead}
      }
    )
  end

  @doc "The product DFA for a part."
  def dfa(part) do
    {left, right} = parts(part)
    DFA.intersection(left, right)
  end

  @doc "Direct definition of each language, for testing."
  def spec(part, w) do
    a = Words.count_symbol(w, "a")
    b = Words.count_symbol(w, "b")

    case part do
      :a -> a >= 3 and b >= 2
      :b -> a == 2 and b >= 2
      :c -> rem(a, 2) == 0 and b in 1..2
      :d -> rem(a, 2) == 0 and not String.contains?(w <> "$", ["aa", "a$"])
      :e -> String.starts_with?(w, "a") and b <= 1
      :f -> rem(a, 2) == 1 and String.ends_with?(w, "b")
      :g -> rem(String.length(w), 2) == 0 and rem(a, 2) == 1
    end
  end

  def parts, do: @parts

  @impl true
  def diagrams do
    for p <- @parts, do: {"(#{p}) product DFA — states are (left, right) pairs", dfa(p)}
  end
end
