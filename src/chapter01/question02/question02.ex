defmodule Chapter01.Question02 do
  use Chapter01.Question
  alias Chapter01.Question01

  @doc "The 5-tuple (Q, Σ, δ, q0, F) with δ as a list of `{{q, a}, q'}`."
  def formal(%DFA{} = m) do
    delta = for {q, row} <- m.delta, {a, r} <- row, do: {{q, a}, r}
    {Enum.sort(m.states), Enum.sort(m.alphabet), Enum.sort(delta), m.start, Enum.sort(m.accept)}
  end

  @doc "The formal description as text."
  def describe(name, %DFA{} = m) do
    {q, sigma, _, q0, f} = formal(m)
    set = &("{" <> Enum.map_join(&1, ", ", fn x -> FormalLanguage.Show.state(x) end) <> "}")

    "#{name} = (#{set.(q)}, #{set.(sigma)}, δ, #{FormalLanguage.Show.state(q0)}, #{set.(f)})\n\n" <>
      DFA.table(m)
  end

  def m1, do: Question01.m1()
  def m2, do: Question01.m2()
end
