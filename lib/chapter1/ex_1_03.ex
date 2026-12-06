defmodule Chapter1.Ex1_03 do
  @moduledoc """
  ## Exercise 1.3

  M = ({q1,…,q5}, {u, d}, δ, q3, {q3}) with δ given by a table. Draw M.

  ### Solution

  The diagram is generated from `m/0` (see `docs/chapter1`). It helps to
  *read* the machine: the states form a line q1 – q2 – q3 – q4 – q5, `u`
  moves one step toward q1 and `d` one step toward q5, and both ends are
  sticky (δ(q1, u) = q1, δ(q5, d) = q5).

  So M is a saturating up/down counter that starts in the middle and accepts
  when it ends back in the middle — an elevator on a five-floor building
  that must finish on the floor it started from. `elevator?/1` states that
  directly, and the test checks M against it.
  """
  use Chapter1.Exercise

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
