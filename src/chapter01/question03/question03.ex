defmodule Chapter01.Question03 do
  use Chapter01.Question

  def m do
    DFA.new(
      start: :q3,
      accept: [:q3],
      delta: %{
        q1: %{"u" => :q1, "d" => :q2},
        q2: %{"u" => :q1, "d" => :q3},
        q3: %{"u" => :q2, "d" => :q4},
        q4: %{"u" => :q3, "d" => :q5},
        q5: %{"u" => :q4, "d" => :q5}
      }
    )
  end

  @doc "The language of M without automata: floors 1..5, start and finish on 3."
  def elevator?(w) do
    w
    |> Words.symbols()
    |> Enum.reduce(3, fn
      "u", floor -> max(floor - 1, 1)
      "d", floor -> min(floor + 1, 5)
    end)
    |> Kernel.==(3)
  end

  @impl true
  def diagrams, do: [{"M", m()}]
end
