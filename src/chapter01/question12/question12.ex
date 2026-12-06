defmodule Chapter01.Question12 do
  use Chapter01.Question

  def dfa do
    DFA.new(
      start: :even_b,
      accept: [:odd_b, :even_a],
      delta: %{
        even_b: %{"b" => :odd_b, "a" => :dead},
        odd_b: %{"b" => :even_b, "a" => :odd_a},
        odd_a: %{"b" => :dead, "a" => :even_a},
        even_a: %{"b" => :dead, "a" => :odd_a},
        dead: %{["a", "b"] => :dead}
      }
    )
  end

  def regex, do: RegExp.parse!("b(bb)*(aa)*")

  def spec(w) do
    rem(Words.count_symbol(w, "a"), 2) == 0 and rem(Words.count_symbol(w, "b"), 2) == 1 and
      not String.contains?(w, "ab")
  end

  @impl true
  def diagrams, do: [{"D — five states", dfa()}]
end
