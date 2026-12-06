defmodule Chapter01.Question01 do
  use Chapter01.Question

  @doc "M1 from the diagram on p. 83."
  def m1 do
    DFA.new(
      start: :q1,
      accept: [:q2],
      delta: %{
        q1: %{"a" => :q2, "b" => :q1},
        q2: %{["a", "b"] => :q3},
        q3: %{"a" => :q2, "b" => :q1}
      }
    )
  end

  @doc "M2 from the diagram on p. 83."
  def m2 do
    DFA.new(
      start: :q1,
      accept: [:q1, :q4],
      delta: %{
        q1: %{"a" => :q1, "b" => :q2},
        q2: %{"a" => :q3, "b" => :q4},
        q3: %{"a" => :q2, "b" => :q1},
        q4: %{"a" => :q3, "b" => :q4}
      }
    )
  end

  @doc "Parts (a)–(e) for a machine."
  def answers(m) do
    %{
      a: m.start,
      b: m.accept |> Enum.sort(),
      c: DFA.run(m, "aabb"),
      d: DFA.accepts?(m, "aabb"),
      e: DFA.accepts?(m, "")
    }
  end

  @impl true
  def diagrams, do: [{"M1", m1()}, {"M2", m2()}]
end
