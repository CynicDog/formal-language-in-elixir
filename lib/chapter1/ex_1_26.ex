defmodule Chapter1.Ex1_26 do
  @moduledoc """
  ## Exercise 1.26

  Using Exercise 1.25, give formal descriptions of T1 and T2.

  ### Solution

      T1 = ({q1, q2}, {0, 1, 2}, {0, 1}, δ1, q1)
      T2 = ({q1, q2, q3}, {a, b}, {0, 1}, δ2, q1)

  where δ(q, a) = (r, b) is written `r/b`:

         δ1 │ 0     │ 1     │ 2                δ2 │ a     │ b
      ──────┼───────┼───────┼──────        ──────┼───────┼──────
        →q1 │ q1/0  │ q1/0  │ q2/1           →q1 │ q2/1  │ q3/1
         q2 │ q1/0  │ q2/1  │ q2/1            q2 │ q3/1  │ q1/0
                                                q3 │ q1/0  │ q2/1

  `describe/1` prints these from the machines of Exercise 1.24.
  """
  use Chapter1.Exercise
  alias Chapter1.Ex1_24

  def describe(:t1), do: describe("T1", Ex1_24.t1())
  def describe(:t2), do: describe("T2", Ex1_24.t2())

  defp describe(name, t) do
    set =
      &("{" <>
          (&1 |> Enum.sort() |> Enum.map_join(", ", fn x -> FormalLanguage.Show.state(x) end)) <>
          "}")

    "#{name} = (#{set.(t.states)}, #{set.(t.input_alphabet)}, #{set.(t.output_alphabet)}, δ, #{t.start})\n\n" <>
      FST.table(t)
  end
end
