defmodule Chapter1.Ex1_07 do
  @moduledoc """
  ## Exercise 1.7

  Give NFAs with the specified number of states. Σ = {0, 1}.

  | part | language | states |
  |---|---|---|
  | a | w ends with `00` | 3 |
  | b | Exercise 1.6c (contains `0101`) | 5 |
  | c | Exercise 1.6l (even # of 0s, or exactly two 1s) | 6 |
  | d | {0} | 2 |
  | e | 0\\*1\\*0⁺ | 3 |
  | f | 1\\*(001⁺)\\* | 3 |
  | g | {ε} | 1 |
  | h | 0\\* | 1 |

  ### Solution

  Nondeterminism lets the machine *guess*:

    * **(a)** loop in q1 on anything, guess that the final `00` starts now.
    * **(b)** the same trick: loop, guess where `0101` begins, then loop in
      the accept state. Compare the 5-state DFA of 1.6c, which needs its
      fall-back arrows; here a wrong guess just dies.
    * **(c)** ε-branch to two independent sub-machines — a 2-state 0-parity
      counter and a 3-state "exactly two 1s" counter — plus the start
      state: 1 + 2 + 3 = 6. Missing arrows (a third 1) simply kill a branch.
    * **(d)** q1 --0--> q2. No dead state is needed in an NFA.
    * **(e)** q1 loops on 0, ε to q2 which loops on 1, then a 0 into
      accepting q3 which loops on 0.
    * **(f)** q1 is the start *and* accept state with a loop on 1; the cycle
      q1 --0--> q2 --0--> q3 --1--> q1 reads one `001`, and the loop on q1
      supplies the remaining 1s of `1⁺`.
    * **(g)** a single accepting state with no arrows.
    * **(h)** a single accepting state with a 0-loop.
  """
  use Chapter1.Exercise

  @parts ~w[a b c d e f g h]a
  def parts, do: @parts
  @all ["0", "1"]

  def nfa(:a),
    do:
      NFA.new(
        start: :q1,
        accept: [:q3],
        delta: %{q1: %{@all => [:q1], "0" => [:q2]}, q2: %{"0" => [:q3]}}
      )

  def nfa(:b) do
    NFA.new(
      start: :q1,
      accept: [:q5],
      delta: %{
        q1: %{@all => [:q1], "0" => [:q2]},
        q2: %{"1" => [:q3]},
        q3: %{"0" => [:q4]},
        q4: %{"1" => [:q5]},
        q5: %{@all => [:q5]}
      }
    )
  end

  def nfa(:c) do
    NFA.new(
      start: :s,
      accept: [:even0, :ones2],
      delta: %{
        s: %{eps: [:even0, :ones0]},
        even0: %{"0" => [:odd0], "1" => [:even0]},
        odd0: %{"0" => [:even0], "1" => [:odd0]},
        ones0: %{"0" => [:ones0], "1" => [:ones1]},
        ones1: %{"0" => [:ones1], "1" => [:ones2]},
        ones2: %{"0" => [:ones2]}
      }
    )
  end

  def nfa(:d),
    do: NFA.new(start: :q1, accept: [:q2], alphabet: @all, delta: %{q1: %{"0" => [:q2]}})

  def nfa(:e) do
    NFA.new(
      start: :q1,
      accept: [:q3],
      delta: %{
        q1: %{"0" => [:q1], eps: [:q2]},
        q2: %{"1" => [:q2], "0" => [:q3]},
        q3: %{"0" => [:q3]}
      }
    )
  end

  def nfa(:f) do
    NFA.new(
      start: :q1,
      accept: [:q1],
      delta: %{q1: %{"1" => [:q1], "0" => [:q2]}, q2: %{"0" => [:q3]}, q3: %{"1" => [:q1]}}
    )
  end

  def nfa(:g), do: NFA.new(start: :q1, accept: [:q1], alphabet: @all, delta: %{})

  def nfa(:h),
    do: NFA.new(start: :q1, accept: [:q1], alphabet: @all, delta: %{q1: %{"0" => [:q1]}})

  @doc "The required number of states."
  def required(part), do: Map.fetch!(%{a: 3, b: 5, c: 6, d: 2, e: 3, f: 3, g: 1, h: 1}, part)

  @doc "Direct definition of each language, for testing."
  def spec(:a, w), do: String.ends_with?(w, "00")
  def spec(:b, w), do: Chapter1.Ex1_06.spec(:c, w)
  def spec(:c, w), do: Chapter1.Ex1_06.spec(:l, w)
  def spec(:d, w), do: w == "0"
  def spec(:e, w), do: Regex.match?(~r/^0*1*0+$/, w)
  def spec(:f, w), do: Regex.match?(~r/^1*(001+)*$/, w)
  def spec(:g, w), do: w == ""
  def spec(:h, w), do: Regex.match?(~r/^0*$/, w)

  @impl true
  def diagrams, do: for(p <- @parts, do: {"(#{p}) — #{required(p)} states", nfa(p)})
end
