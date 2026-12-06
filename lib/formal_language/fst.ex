defmodule FormalLanguage.FST do
  @moduledoc """
  Finite state transducers — Exercises 1.24–1.27.

  **Formal definition (Exercise 1.25).** A finite state transducer is a
  5-tuple `(Q, Σ, Γ, δ, q0)` where

    1. Q is a finite set of states,
    2. Σ is a finite input alphabet,
    3. Γ is a finite output alphabet,
    4. δ : Q × Σ → Q × Γ is the transition function,
    5. q0 ∈ Q is the start state.

  There are no accept states.

  **Computation.** On input w = w1 w2 ⋯ wn the transducer *outputs*
  y = y1 y2 ⋯ yn ∈ Γ* if there is a sequence of states r0, r1, …, rn with

    1. r0 = q0, and
    2. δ(ri, w(i+1)) = (r(i+1), y(i+1)) for i = 0, …, n − 1.

  Because δ is a function, r0 … rn and y are uniquely determined by w.

  Here δ is stored as `%{q => %{a => {q', b}}}`.

      iex> alias FormalLanguage.FST
      iex> t = FST.new(start: :q1, delta: %{q1: %{"0" => {:q1, "1"}, "1" => {:q1, "0"}}})
      iex> FST.output(t, "0011")
      "1100"
  """

  alias FormalLanguage.Words

  @enforce_keys [:states, :input_alphabet, :output_alphabet, :delta, :start]
  defstruct @enforce_keys

  @type t :: %__MODULE__{}

  @doc "Build an FST from `start:` and `delta:` (alphabets inferred unless given)."
  @spec new(keyword) :: t
  def new(opts) do
    delta =
      Map.new(Keyword.fetch!(opts, :delta), fn {q, row} ->
        {q,
         Enum.reduce(row, %{}, fn
           {as, out}, acc when is_list(as) -> Enum.reduce(as, acc, &Map.put(&2, &1, out))
           {a, out}, acc -> Map.put(acc, a, out)
         end)}
      end)

    outs = for {_, row} <- delta, {_, {r, b}} <- row, do: {r, b}

    %__MODULE__{
      states: MapSet.new(Map.keys(delta) ++ Enum.map(outs, &elem(&1, 0))),
      input_alphabet:
        MapSet.new(
          opts[:input_alphabet] || Enum.flat_map(delta, fn {_, row} -> Map.keys(row) end)
        ),
      output_alphabet: MapSet.new(opts[:output_alphabet] || Enum.map(outs, &elem(&1, 1))),
      delta: delta,
      start: Keyword.fetch!(opts, :start)
    }
  end

  @doc "δ(q, a) = {q', b}."
  def step(t, q, a), do: Map.fetch!(Map.fetch!(t.delta, q), a)

  @doc """
  The full computation: the states r0 … rn entered and the output y.

      {[r0, r1, …, rn], y}
  """
  @spec run(t, String.t()) :: {[term], String.t()}
  def run(t, w) do
    {states, out} =
      w
      |> Words.symbols()
      |> Enum.map_reduce(t.start, fn a, q ->
        {r, b} = step(t, q, a)
        {{r, b}, r}
      end)
      |> elem(0)
      |> Enum.unzip()

    {[t.start | states], Enum.join(out)}
  end

  @doc "Just the output string."
  @spec output(t, String.t()) :: String.t()
  def output(t, w), do: t |> run(w) |> elem(1)

  @doc "δ as a text table with `next/output` cells (Exercise 1.26's format)."
  @spec table(t) :: String.t()
  def table(t) do
    sigma = Words.sort(t.input_alphabet)
    show = &FormalLanguage.Show.state/1

    rows =
      for q <- Enum.sort(t.states) do
        mark = if q == t.start, do: "→", else: " "

        [
          mark <> show.(q)
          | Enum.map(sigma, fn a ->
              {r, b} = step(t, q, a)
              "#{show.(r)}/#{b}"
            end)
        ]
      end

    FormalLanguage.Show.grid([[" δ" | sigma] | rows])
  end
end
