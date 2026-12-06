defmodule Chapter1.Ex1_27 do
  @moduledoc """
  ## Exercise 1.27

  Give an FST over {0, 1} whose output equals the input on even positions
  and is inverted on odd positions. E.g. `0000111` ↦ `1010010`.

  ### Solution

  Two states that remember the parity of the *next* position:

  | state | 0 | 1 |
  |---|---|---|
  | → `odd` | `even`/1 | `even`/0 |
  | `even` | `odd`/0 | `odd`/1 |

  On an odd position the symbol is flipped, on an even one copied, and the
  state alternates. (Positions are 1-based, as in the example.)
  """
  use Chapter1.Exercise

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
