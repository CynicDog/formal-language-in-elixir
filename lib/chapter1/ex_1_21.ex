defmodule Chapter1.Ex1_21 do
  @moduledoc """
  ## Exercise 1.21

  Use the procedure of **Lemma 1.60** to convert the two DFAs drawn on p. 86
  to regular expressions.

  ### Solution

  Lemma 1.60: turn the DFA into a GNFA (new start state with ε to the old
  start, new accept state with ε from the old accept states, ∅ on missing
  arrows), then rip out states one at a time, relabelling
  qi → qj with (R1)(R2)\\*(R3) ∪ (R4).

  **(a)** States 1 (start; loop `a`) and 2 (accept; loop `a`), with
  1 --b--> 2 and 2 --b--> 1. Ripping 1 then 2:

    * rip 1: start → 2 becomes `a*b`, and 2 → 2 becomes `ba*b ∪ a`
    * rip 2: start → accept becomes `a*b(ba*b ∪ a)*`

  So (a) = **a\\*b(ba\\*b ∪ a)\\*** — the strings with an odd number of b's.

  **(b)** States 1 (start, accept), 2, 3 (accept); 1 --a,b--> 2, 2 loops on
  `a`, 2 --b--> 3, 3 --b--> 2, 3 --a--> 1. Ripping 1, 2, 3 in order:

      ε ∪ (a ∪ b)a*b((a(a ∪ b) ∪ b)a*b)*(a ∪ ε)

  Read it as: ε (stay in 1), or go 1 → 2 → 3 and then loop back to 3 any
  number of times (via 1 or directly via 2), finally either stop in 3 or
  take `a` to 1. Ripping in the order 3, 2, 1 instead gives

      ((a ∪ b)(bb ∪ a)*ba)*((a ∪ b)(bb ∪ a)*b ∪ ε)

  The elimination order changes the *shape* of the answer but never its
  language; the tests check every order.

  `steps/1` returns every intermediate GNFA so the elimination can be
  followed by hand.
  """
  use Chapter1.Exercise

  def dfa(:a) do
    DFA.new(
      start: 1,
      accept: [2],
      delta: %{1 => %{"a" => 1, "b" => 2}, 2 => %{"a" => 2, "b" => 1}}
    )
  end

  def dfa(:b) do
    DFA.new(
      start: 1,
      accept: [1, 3],
      delta: %{1 => %{["a", "b"] => 2}, 2 => %{"a" => 2, "b" => 3}, 3 => %{"a" => 1, "b" => 2}}
    )
  end

  def regex(part, order \\ nil), do: GNFA.to_regex(dfa(part), order)

  @doc "The GNFA labels after each rip, as printable `{ripped, [{from, to, regex}]}`."
  def steps(part, order \\ nil) do
    for {ripped, g} <- GNFA.steps(dfa(part), order) do
      edges =
        for {{qi, qj}, r} <- Enum.sort(g.edges), do: {qi, qj, RegExp.to_string(r)}

      {ripped, edges}
    end
  end

  @impl true
  def diagrams, do: [{"(a)", dfa(:a)}, {"(b)", dfa(:b)}]
end
