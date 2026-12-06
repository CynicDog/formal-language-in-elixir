defmodule Chapter1.Ex1_13 do
  @moduledoc """
  ## Exercise 1.13

  F = strings over {0, 1} that do not contain a pair of 1s separated by an
  odd number of symbols. Give a five-state DFA for F (hint: first find a
  four-state NFA for the complement).

  ### Solution

  Two 1s at positions i < j are separated by j − i − 1 symbols; that is odd
  iff j − i is even, i.e. iff **i and j have the same parity**. So

      w ∈ F  ⇔  w has at most one 1 at odd positions and at most one at even positions.

  **NFA for the complement** (4 states): loop in `q1`, guess the first 1,
  then bounce between `q2`/`q3` to count the gap modulo 2, and from `q3`
  (gap odd) read the second 1 into accepting `q4`, which loops.

  **DFA for F** (5 states). Absolute parity does not matter, only the parity
  *relative to the 1 already seen*, which cuts the obvious 8 states to 5:

  | state | meaning | on `0` | on `1` |
  |---|---|---|---|
  | `none` (start) | no 1 yet | `none` | `diff` |
  | `diff` | one 1; next position has the *other* parity | `same` | `both` |
  | `same` | one 1; next position has the *same* parity | `diff` | `dead` |
  | `both` | a 1 at each parity used | `both` | `dead` |
  | `dead` | | `dead` | `dead` |

  All but `dead` accept. The test checks that this DFA is minimal and that it
  is exactly the complement of the NFA (via the subset construction).
  """
  use Chapter1.Exercise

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
