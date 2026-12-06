defmodule Chapter01.Question17 do
  use Chapter01.Question

  def nfa do
    NFA.new(
      start: :q,
      accept: [:q],
      delta: %{
        q: %{"0" => [:x]},
        x: %{"1" => [:q, :y], "0" => [:z]},
        y: %{"0" => [:q]},
        z: %{"1" => [:q]}
      }
    )
  end

  def dfa, do: NFA.to_dfa(nfa())

  def regex, do: RegExp.parse!("(01 ∪ 001 ∪ 010)*")

  @impl true
  def diagrams, do: [{"(a) NFA", nfa()}, {"(b) DFA, reachable part", dfa()}]
end
