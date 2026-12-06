defmodule Chapter01.Question27 do
  use Chapter01.Question

  def t do
    FST.new(
      start: :odd,
      delta: %{
        odd: %{"0" => {:even, "1"}, "1" => {:even, "0"}},
        even: %{"0" => {:odd, "0"}, "1" => {:odd, "1"}}
      }
    )
  end

  @doc "The intended behaviour, written without a machine."
  def spec(w) do
    w
    |> Words.symbols()
    |> Enum.with_index(1)
    |> Enum.map_join(fn
      {a, i} when rem(i, 2) == 0 -> a
      {"0", _} -> "1"
      {"1", _} -> "0"
    end)
  end

  @impl true
  def diagrams, do: [{"T", t()}]
end
