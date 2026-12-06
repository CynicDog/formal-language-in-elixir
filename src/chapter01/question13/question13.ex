defmodule Chapter01.Question13 do
  use Chapter01.Question

  @all ["0", "1"]

  def dfa do
    DFA.new(
      start: :none,
      accept: [:none, :diff, :same, :both],
      delta: %{
        none: %{"0" => :none, "1" => :diff},
        diff: %{"0" => :same, "1" => :both},
        same: %{"0" => :diff, "1" => :dead},
        both: %{"0" => :both, "1" => :dead},
        dead: %{@all => :dead}
      }
    )
  end

  @doc "Four-state NFA for the complement of F."
  def complement_nfa do
    NFA.new(
      start: :q1,
      accept: [:q4],
      delta: %{
        q1: %{@all => [:q1], "1" => [:q2]},
        q2: %{@all => [:q3]},
        q3: %{@all => [:q2], "1" => [:q4]},
        q4: %{@all => [:q4]}
      }
    )
  end

  def spec(w) do
    ones = for {"1", i} <- Enum.with_index(Words.symbols(w)), do: i
    not Enum.any?(for i <- ones, j <- ones, i < j, do: rem(j - i - 1, 2) == 1)
  end

  @impl true
  def diagrams, do: [{"NFA for the complement of F", complement_nfa()}, {"DFA for F", dfa()}]
end
