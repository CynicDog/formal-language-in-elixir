defmodule Chapter1.Ex1_24 do
  @moduledoc """
  ## Exercise 1.24

  A *finite state transducer* (FST) is a DFA that outputs a symbol on every
  transition instead of accepting or rejecting. Given T1 and T2 drawn on
  p. 87, give the sequence of states entered and the output on each input.

  ### Solution

  T1 (input {0,1,2}, output {0,1}): `q1` outputs 0 on 0 and 1 and moves to
  `q2` on 2 outputting 1; `q2` outputs 1 on 1 and 2 and returns to `q1` on
  0 outputting 0. In other words T1 outputs 1 exactly while it is "after a 2
  and before the next 0".

  T2 (input {a,b}, output {0,1}) is a triangle q1 → q2 → q3 on `a` and
  q1 → q3 → q2 → q1 on `b`; it outputs 0 exactly when it enters `q1`.

  | part | machine, input | states | output |
  |---|---|---|---|
  | a | T1, `011` | q1, q1, q1, q1 | `000` |
  | b | T1, `211` | q1, q2, q2, q2 | `111` |
  | c | T1, `121` | q1, q1, q2, q2 | `011` |
  | d | T1, `0202` | q1, q1, q2, q1, q2 | `0101` |
  | e | T2, `b` | q1, q3 | `1` |
  | f | T2, `bbab` | q1, q3, q2, q3, q2 | `1111` |
  | g | T2, `bbbbbb` | q1, q3, q2, q1, q3, q2, q1 | `110110` |
  | h | T2, ε | q1 | ε |

  Every row is computed by `FST.run/2`; the test pins them down.
  """
  use Chapter1.Exercise

  def t1 do
    FST.new(
      start: :q1,
      delta: %{
        q1: %{"0" => {:q1, "0"}, "1" => {:q1, "0"}, "2" => {:q2, "1"}},
        q2: %{"0" => {:q1, "0"}, "1" => {:q2, "1"}, "2" => {:q2, "1"}}
      }
    )
  end

  def t2 do
    FST.new(
      start: :q1,
      delta: %{
        q1: %{"a" => {:q2, "1"}, "b" => {:q3, "1"}},
        q2: %{"a" => {:q3, "1"}, "b" => {:q1, "0"}},
        q3: %{"a" => {:q1, "0"}, "b" => {:q2, "1"}}
      }
    )
  end

  @inputs [
    a: {:t1, "011"},
    b: {:t1, "211"},
    c: {:t1, "121"},
    d: {:t1, "0202"},
    e: {:t2, "b"},
    f: {:t2, "bbab"},
    g: {:t2, "bbbbbb"},
    h: {:t2, ""}
  ]

  def inputs, do: @inputs

  @doc "`{states, output}` for a part."
  def answer(part) do
    {machine, w} = @inputs[part]
    FST.run(apply(__MODULE__, machine, []), w)
  end

  @impl true
  def diagrams, do: [{"T1", t1()}, {"T2", t2()}]
end
