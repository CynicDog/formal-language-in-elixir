defmodule Chapter1.Ex1_01 do
  @moduledoc """
  ## Exercise 1.1

  For the two DFAs M1 and M2 drawn on p. 83, give (a) the start state,
  (b) the set of accept states, (c) the sequence of states on input `aabb`,
  (d) whether `aabb` is accepted, (e) whether ε is accepted.

  ### Solution

  The diagrams are transcribed into `m1/0` and `m2/0`; `answers/1` then
  *computes* each part instead of reading it off the picture.

  | | M1 | M2 |
  |---|---|---|
  | (a) start | q1 | q1 |
  | (b) accept | {q2} | {q1, q4} |
  | (c) run on `aabb` | q1, q2, q3, q1, q1 | q1, q1, q1, q2, q4 |
  | (d) accepts `aabb`? | no | yes |
  | (e) accepts ε? | no | yes |

  Part (e) needs no computation: on ε a DFA never moves, so it accepts ε iff
  its start state is an accept state.
  """
  use Chapter1.Exercise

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
