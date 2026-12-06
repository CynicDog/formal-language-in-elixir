defmodule Chapter01.Question11 do
  use Chapter01.Question

  @doc "The construction N ↦ N'."
  def single_accept(%NFA{} = n) do
    t = NFA.tag(n, :old)
    delta = Enum.reduce(t.accept, t.delta, &NFA.add_arrow(&2, &1, :eps, :q_accept))

    %NFA{
      t
      | states: MapSet.put(t.states, :q_accept),
        delta: delta,
        accept: MapSet.new([:q_accept])
    }
  end

  @impl true
  def diagrams do
    n = Chapter01.Question07.nfa(:c)
    [{"N = Exercise 1.7c (two accept states)", n}, {"N' — single accept state", single_accept(n)}]
  end
end
