defmodule Chapter01.Question07 do
  use Chapter01.Question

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
  def spec(:b, w), do: Chapter01.Question06.spec(:c, w)
  def spec(:c, w), do: Chapter01.Question06.spec(:l, w)
  def spec(:d, w), do: w == "0"
  def spec(:e, w), do: Regex.match?(~r/^0*1*0+$/, w)
  def spec(:f, w), do: Regex.match?(~r/^1*(001+)*$/, w)
  def spec(:g, w), do: w == ""
  def spec(:h, w), do: Regex.match?(~r/^0*$/, w)

  @impl true
  def diagrams, do: for(p <- @parts, do: {"(#{p}) — #{required(p)} states", nfa(p)})
end
