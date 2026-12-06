defmodule Chapter01.Question26 do
  use Chapter01.Question
  alias Chapter01.Question24

  def describe(:t1), do: describe("T1", Question24.t1())
  def describe(:t2), do: describe("T2", Question24.t2())

  defp describe(name, t) do
    set =
      &("{" <>
          (&1 |> Enum.sort() |> Enum.map_join(", ", fn x -> FormalLanguage.Show.state(x) end)) <>
          "}")

    "#{name} = (#{set.(t.states)}, #{set.(t.input_alphabet)}, #{set.(t.output_alphabet)}, δ, #{t.start})\n\n" <>
      FST.table(t)
  end
end
