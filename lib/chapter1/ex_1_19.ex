defmodule Chapter1.Ex1_19 do
  @moduledoc """
  ## Exercise 1.19

  Use the procedure of **Lemma 1.55** to convert these regular expressions to
  NFAs: (a) (0 ∪ 1)\\*000(0 ∪ 1)\\*, (b) (((00)\\*(11)) ∪ 01)\\*, (c) ∅\\*.

  ### Solution

  Lemma 1.55 works by structural recursion on the expression: two-state NFAs
  for symbols, then Theorems 1.45/1.47/1.49 for ∪, concatenation and star.
  `RegExp.to_nfa/2` follows it literally, so the NFAs are big and full of
  ε-arrows — that is the point of the exercise; nobody would design them by
  hand. State counts produced:

  | part | NFA states | language |
  |---|---|---|
  | a | 18 | strings containing `000` |
  | b | 15 | strings that split into blocks `(00)ᵏ11` and `01` |
  | c | 2 | {ε} |

  For (c): ∅ is a single non-accepting state; star adds a new accepting start
  state with an ε-arrow to it. The machine accepts only ε — which is right,
  because ∅\\* = {ε} (the star of any language contains ε).

  The tests compare each NFA with a direct definition of its language that
  uses no automata at all.
  """
  use Chapter1.Exercise

  @sources %{a: "(0 ∪ 1)*000(0 ∪ 1)*", b: "(((00)*(11)) ∪ 01)*", c: "∅*"}

  def parts, do: Map.keys(@sources)
  def source(part), do: @sources[part]
  def nfa(part), do: RegExp.to_nfa(@sources[part], ["0", "1"]) |> NFA.relabel()

  def spec(:a, w), do: String.contains?(w, "000")
  def spec(:b, w), do: Chapter1.Spec.star?(&Regex.match?(~r/^((00)*11|01)$/, &1), w)
  def spec(:c, w), do: w == ""

  @impl true
  def diagrams, do: for(p <- parts(), do: {"(#{p}) #{source(p)}", nfa(p)})
end
