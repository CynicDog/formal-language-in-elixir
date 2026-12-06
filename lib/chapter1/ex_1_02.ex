defmodule Chapter1.Ex1_02 do
  @moduledoc """
  ## Exercise 1.2

  Give the formal description of the machines M1 and M2 of Exercise 1.1.

  ### Solution

  A formal description is the 5-tuple of Definition 1.5. `formal/1` returns
  it as data and `describe/1` prints it:

      M1 = ({q1, q2, q3}, {a, b}, δ1, q1, {q2})
      M2 = ({q1, q2, q3, q4}, {a, b}, δ2, q1, {q1, q4})

        δ1 │ a  │ b         δ2 │ a  │ b
      ─────┼────┼───      ─────┼────┼───
        q1 │ q2 │ q1        q1 │ q1 │ q2
        q2 │ q3 │ q3        q2 │ q3 │ q4
        q3 │ q2 │ q1        q3 │ q2 │ q1
                            q4 │ q3 │ q4

  In the struct, δ is literally a finite function: the map
  `%{q => %{a => q'}}`.
  """
  use Chapter1.Exercise
  alias Chapter1.Ex1_01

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

  def m1, do: Ex1_01.m1()
  def m2, do: Ex1_01.m2()
end
