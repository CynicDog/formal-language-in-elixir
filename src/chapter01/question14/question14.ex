defmodule Chapter01.Question14 do
  use Chapter01.Question

  @doc "The counterexample NFA of part (b)."
  def n do
    NFA.new(start: :q0, accept: [:q0], delta: %{q0: %{"a" => [:q0, :q1]}})
  end

  @doc "Swap accept states of an NFA (the wrong construction)."
  def swap(%NFA{} = n), do: %NFA{n | accept: MapSet.difference(n.states, n.accept)}

  @doc "The right construction: subset construction, then complement the DFA."
  def nfa_complement(%NFA{} = n), do: n |> NFA.to_dfa() |> DFA.complement()

  @impl true
  def diagrams, do: [{"N, recognising a*", n()}, {"swap(N) recognises a⁺, not ∅", swap(n())}]
end
