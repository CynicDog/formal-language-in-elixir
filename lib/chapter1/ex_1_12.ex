defmodule Chapter1.Ex1_12 do
  @moduledoc """
  ## Exercise 1.12

  D = {w | w has an even number of a's and an odd number of b's and does not
  contain the substring `ab`}. Give a DFA with five states for D and a
  regular expression for it.

  ### Solution

  First simplify D, as the book suggests. "No `ab`" means once an `a`
  appears no `b` may follow, so w ∈ b\\*a\\*. Within that shape the counts are
  independent: an odd number of b's followed by an even number of a's.

      D = b(bb)*(aa)*

  The DFA reads the b-block and then the a-block:

  | state | meaning | on `b` | on `a` |
  |---|---|---|---|
  | `even_b` (start) | even # of b's, no a yet | `odd_b` | `dead` |
  | `odd_b` (accept) | odd # of b's, even (zero) a's | `even_b` | `odd_a` |
  | `odd_a` | in the a-block, odd # of a's | `dead` | `even_a` |
  | `even_a` (accept) | in the a-block, even ≥ 2 a's | `dead` | `odd_a` |
  | `dead` | | `dead` | `dead` |

  `even_b --a--> dead` because the b-count can no longer change and it is
  even. `odd_b` and `even_a` cannot be merged: `b` is allowed after the
  first and fatal after the second. The test checks this DFA is minimal.
  """
  use Chapter1.Exercise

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
