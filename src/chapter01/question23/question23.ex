defmodule Chapter01.Question23 do
  use Chapter01.Question

  @doc "`{b == b_plus, bb ⊆ b}` decided exactly with DFAs."
  def check(source, alphabet \\ ["a", "b"]) do
    nfa_b = RegExp.to_nfa(source, alphabet)
    b = nfa_b |> NFA.to_dfa()
    b_plus = NFA.concat(nfa_b, NFA.star(nfa_b)) |> NFA.to_dfa()
    bb = NFA.concat(nfa_b, nfa_b) |> NFA.to_dfa()
    {DFA.equivalent?(b, b_plus), DFA.subset?(bb, b)}
  end
end
