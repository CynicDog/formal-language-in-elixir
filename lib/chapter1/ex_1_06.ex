defmodule Chapter1.Ex1_06 do
  @moduledoc """
  ## Exercise 1.6

  Give state diagrams of DFAs for the following languages over Σ = {0, 1}.

  | part | language |
  |---|---|
  | a | begins with 1 and ends with 0 |
  | b | contains at least three 1s |
  | c | contains the substring `0101` |
  | d | has length ≥ 3 and its third symbol is 0 |
  | e | starts with 0 and has odd length, or starts with 1 and has even length |
  | f | does not contain the substring `110` |
  | g | length is at most 5 |
  | h | any string except `11` and `111` |
  | i | every odd position is a 1 |
  | j | at least two 0s and at most one 1 |
  | k | {ε, 0} |
  | l | an even number of 0s, or exactly two 1s |
  | m | the empty set |
  | n | all strings except the empty string |

  ### Solution

  Each DFA is written out by hand in `dfa/1`, with state names that say what
  the state *remembers* — the design method of Section 1.1. The tests check
  each machine against `spec/2` on all strings of length ≤ 10 **and** check
  that it is minimal (so no hand-built machine has redundant states).

  Highlights:

    * **(c)** States record how much of `0101` has been matched. On a
      mismatch we do not restart from scratch: after `010` + `0` the suffix
      `0` is still a valid start, so we fall back to `m1`, not `m0`.
    * **(e)** Only three states! "Started with 0, odd length so far" and
      "started with 1, even length so far" behave identically from then on
      (both accept now, and flip with every symbol), so they merge into one
      state `:yes`; likewise for `:no`.
    * **(i)** Positions are 1-based, so the 1st, 3rd, 5th, … symbols must be
      1s; even positions are free.
    * **(l)** The union of "0-parity" (2 states) and "number of 1s capped
      at 3" (4 states) — a product with 8 states, all distinguishable.
    * **(m)** One non-accepting state with self-loops; **(n)** two states.
  """
  use Chapter1.Exercise

  @parts ~w[a b c d e f g h i j k l m n]a
  def parts, do: @parts

  @all ["0", "1"]

  def dfa(:a) do
    DFA.new(
      start: :start,
      accept: [:last0],
      delta: %{
        start: %{"1" => :last1, "0" => :dead},
        last1: %{"0" => :last0, "1" => :last1},
        last0: %{"0" => :last0, "1" => :last1},
        dead: %{@all => :dead}
      }
    )
  end

  def dfa(:b) do
    DFA.new(
      start: :ones0,
      accept: [:ones3],
      delta: %{
        ones0: %{"0" => :ones0, "1" => :ones1},
        ones1: %{"0" => :ones1, "1" => :ones2},
        ones2: %{"0" => :ones2, "1" => :ones3},
        ones3: %{@all => :ones3}
      }
    )
  end

  def dfa(:c) do
    # m_k: the longest suffix read so far that is a prefix of 0101 has length k
    DFA.new(
      start: :m0,
      accept: [:m4],
      delta: %{
        m0: %{"0" => :m1, "1" => :m0},
        m1: %{"0" => :m1, "1" => :m2},
        m2: %{"0" => :m3, "1" => :m0},
        m3: %{"0" => :m1, "1" => :m4},
        m4: %{@all => :m4}
      }
    )
  end

  def dfa(:d) do
    DFA.new(
      start: :len0,
      accept: [:yes],
      delta: %{
        len0: %{@all => :len1},
        len1: %{@all => :len2},
        len2: %{"0" => :yes, "1" => :no},
        yes: %{@all => :yes},
        no: %{@all => :no}
      }
    )
  end

  def dfa(:e) do
    DFA.new(
      start: :start,
      accept: [:yes],
      delta: %{
        start: %{"0" => :yes, "1" => :no},
        yes: %{@all => :no},
        no: %{@all => :yes}
      }
    )
  end

  def dfa(:f) do
    # how much of 110 is pending: "", "1", "11"; or :found (dead)
    DFA.new(
      start: :none,
      accept: [:none, :one, :two],
      delta: %{
        none: %{"0" => :none, "1" => :one},
        one: %{"0" => :none, "1" => :two},
        two: %{"0" => :found, "1" => :two},
        found: %{@all => :found}
      }
    )
  end

  def dfa(:g) do
    delta =
      Map.new(0..5, fn n -> {:"len#{n}", %{@all => :"len#{n + 1}"}} end)
      |> Map.put(:len6, %{@all => :len6})

    DFA.new(start: :len0, accept: Enum.map(0..5, &:"len#{&1}"), delta: delta)
  end

  def dfa(:h) do
    DFA.new(
      start: :eps,
      accept: [:eps, :w1, :other],
      delta: %{
        eps: %{"0" => :other, "1" => :w1},
        w1: %{"0" => :other, "1" => :w11},
        w11: %{"0" => :other, "1" => :w111},
        w111: %{@all => :other},
        other: %{@all => :other}
      }
    )
  end

  def dfa(:i) do
    DFA.new(
      start: :next_odd,
      accept: [:next_odd, :next_even],
      delta: %{
        next_odd: %{"1" => :next_even, "0" => :dead},
        next_even: %{@all => :next_odd},
        dead: %{@all => :dead}
      }
    )
  end

  def dfa(:j) do
    # z<zeros, capped at 2>o<ones>; a second 1 is fatal
    DFA.new(
      start: :z0o0,
      accept: [:z2o0, :z2o1],
      delta: %{
        z0o0: %{"0" => :z1o0, "1" => :z0o1},
        z1o0: %{"0" => :z2o0, "1" => :z1o1},
        z2o0: %{"0" => :z2o0, "1" => :z2o1},
        z0o1: %{"0" => :z1o1, "1" => :dead},
        z1o1: %{"0" => :z2o1, "1" => :dead},
        z2o1: %{"0" => :z2o1, "1" => :dead},
        dead: %{@all => :dead}
      }
    )
  end

  def dfa(:k) do
    DFA.new(
      start: :eps,
      accept: [:eps, :zero],
      delta: %{eps: %{"0" => :zero, "1" => :dead}, zero: %{@all => :dead}, dead: %{@all => :dead}}
    )
  end

  def dfa(:l) do
    zeros_even = Recipes.mod(@all, "0", 2, &(&1 == 0))
    two_ones = Recipes.count(@all, "1", 3, &(&1 == 2))
    DFA.union(zeros_even, two_ones)
  end

  def dfa(:m), do: DFA.new(start: :q, accept: [], delta: %{q: %{@all => :q}})

  def dfa(:n) do
    DFA.new(
      start: :eps,
      accept: [:nonempty],
      delta: %{eps: %{@all => :nonempty}, nonempty: %{@all => :nonempty}}
    )
  end

  @doc "Direct definition of each language, for testing."
  def spec(part, w) do
    n = String.length(w)
    zeros = Words.count_symbol(w, "0")
    ones = Words.count_symbol(w, "1")

    case part do
      :a ->
        String.starts_with?(w, "1") and String.ends_with?(w, "0")

      :b ->
        ones >= 3

      :c ->
        String.contains?(w, "0101")

      :d ->
        n >= 3 and String.at(w, 2) == "0"

      :e ->
        (String.starts_with?(w, "0") and rem(n, 2) == 1) or
          (String.starts_with?(w, "1") and rem(n, 2) == 0)

      :f ->
        not String.contains?(w, "110")

      :g ->
        n <= 5

      :h ->
        w not in ["11", "111"]

      :i ->
        w |> Words.symbols() |> Enum.take_every(2) |> Enum.all?(&(&1 == "1"))

      :j ->
        zeros >= 2 and ones <= 1

      :k ->
        w in ["", "0"]

      :l ->
        rem(zeros, 2) == 0 or ones == 2

      :m ->
        false

      :n ->
        w != ""
    end
  end

  @impl true
  def diagrams, do: for(p <- @parts, do: {"(#{p})", dfa(p)})
end
