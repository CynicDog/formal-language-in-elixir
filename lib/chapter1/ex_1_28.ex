defmodule Chapter1.Ex1_28 do
  @moduledoc """
  ## Exercise 1.28

  Convert these regular expressions to NFAs with the procedure of
  **Theorem 1.54** (i.e. Lemma 1.55). Σ = {a, b}.

    a. a(abb)\\* ∪ b
    b. a⁺ ∪ (ab)⁺
    c. (a ∪ b⁺)a⁺b⁺

  ### Solution

  Same procedure as Exercise 1.19; R⁺ is expanded as RR\\* before building.
  `nfa/1` returns the NFAs (with relabelled states q0, q1, …) and
  `docs/chapter1` draws them. Their languages, stated directly:

    a. `b`, or `a` followed by zero or more copies of `abb`
    b. one or more a's, or one or more copies of `ab`
    c. (`a` or a run of b's), then a run of a's, then a run of b's

  The tests compare the NFAs with these descriptions (using Elixir's own
  `Regex` as an independent oracle).
  """
  use Chapter1.Exercise

  @sources %{a: "a(abb)* ∪ b", b: "a+ ∪ (ab)+", c: "(a ∪ b+)a+b+"}

  def parts, do: Map.keys(@sources)
  def source(part), do: @sources[part]
  def nfa(part), do: RegExp.to_nfa(@sources[part], ["a", "b"]) |> NFA.relabel()

  def spec(:a, w), do: Regex.match?(~r/^(a(abb)*|b)$/, w)
  def spec(:b, w), do: Regex.match?(~r/^(a+|(ab)+)$/, w)
  def spec(:c, w), do: Regex.match?(~r/^(a|b+)a+b+$/, w)

  @impl true
  def diagrams, do: for(p <- parts(), do: {"(#{p}) #{source(p)}", nfa(p)})
end
