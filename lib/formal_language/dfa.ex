defmodule FormalLanguage.DFA do
  @moduledoc """
  Deterministic finite automata — Definition 1.5.

  A DFA is a 5-tuple `(Q, Σ, δ, q0, F)`:

    * `states`   — Q, a finite set of states (any Elixir terms)
    * `alphabet` — Σ, a finite set of one-grapheme strings
    * `delta`    — δ : Q × Σ → Q, stored as `%{q => %{a => q'}}`
    * `start`    — q0 ∈ Q
    * `accept`   — F ⊆ Q

  Build one with `new/1`. In a transition row a key may be a *list* of symbols,
  which is the `a,b` label on a state-diagram arrow:

      iex> alias FormalLanguage.DFA
      iex> m = DFA.new(start: :q1, accept: [:q2],
      ...>   delta: %{q1: %{"a" => :q2, "b" => :q1}, q2: %{["a", "b"] => :q1}})
      iex> DFA.accepts?(m, "ba")
      true
      iex> DFA.run(m, "bab")
      [:q1, :q1, :q2, :q1]

  Besides running machines this module implements the closure constructions
  from the chapter: complement (Exercise 1.14), the product construction for ∩
  and ∪ (footnote 3, p. 46), plus minimisation and equivalence checking, which
  the tests use to compare a hand-built answer with a reference machine.
  """

  alias FormalLanguage.{NFA, Words}

  @enforce_keys [:states, :alphabet, :delta, :start, :accept]
  defstruct @enforce_keys

  @type state :: term
  @type t :: %__MODULE__{
          states: MapSet.t(state),
          alphabet: MapSet.t(String.t()),
          delta: %{state => %{String.t() => state}},
          start: state,
          accept: MapSet.t(state)
        }

  # ---------------------------------------------------------------------------
  # Construction
  # ---------------------------------------------------------------------------

  @doc """
  Builds and validates a DFA.

  Options: `:delta` (required), `:start` (required), `:accept` (required),
  `:alphabet` and `:states` (inferred from `:delta` when omitted).

  Raises `ArgumentError` unless δ is a *total* function Q × Σ → Q.
  """
  @spec new(keyword) :: t
  def new(opts) do
    delta =
      Map.new(Keyword.fetch!(opts, :delta), fn {q, row} -> {q, expand_row(row)} end)

    alphabet =
      MapSet.new(opts[:alphabet] || Enum.flat_map(delta, fn {_, row} -> Map.keys(row) end))

    states =
      MapSet.new(
        opts[:states] ||
          Enum.flat_map(delta, fn {q, row} -> [q | Map.values(row)] end) ++
            [Keyword.fetch!(opts, :start)]
      )

    dfa = %__MODULE__{
      states: states,
      alphabet: alphabet,
      delta: delta,
      start: Keyword.fetch!(opts, :start),
      accept: MapSet.new(Keyword.fetch!(opts, :accept))
    }

    validate!(dfa)
  end

  defp expand_row(row) do
    Enum.reduce(row, %{}, fn
      {symbols, q}, acc when is_list(symbols) -> Enum.reduce(symbols, acc, &Map.put(&2, &1, q))
      {a, q}, acc -> Map.put(acc, a, q)
    end)
  end

  defp validate!(%__MODULE__{} = m) do
    unless MapSet.member?(m.states, m.start),
      do: raise(ArgumentError, "start state #{inspect(m.start)} is not in Q")

    unless MapSet.subset?(m.accept, m.states),
      do: raise(ArgumentError, "accept states must be a subset of Q")

    for q <- m.states, a <- m.alphabet do
      case get_in(m.delta, [q, a]) do
        nil ->
          raise ArgumentError, "δ(#{inspect(q)}, #{inspect(a)}) is undefined; a DFA's δ is total"

        r ->
          unless MapSet.member?(m.states, r),
            do: raise(ArgumentError, "δ(#{inspect(q)}, #{inspect(a)}) = #{inspect(r)} ∉ Q")
      end
    end

    m
  end

  @doc """
  Builds a DFA from a step function over an abstract state space, the way
  one *designs* a DFA in Section 1.1: decide what to remember (the state),
  then how each symbol updates it.

  `step.(q, a)` gives the next state and `accept?.(q)` decides F. States are
  discovered by search from `start`, so only reachable ones are created —
  the state space must be finite.
  """
  @spec from_step(term, Enumerable.t(), (term, String.t() -> term), (term -> boolean)) :: t
  def from_step(start, alphabet, step, accept?) do
    sigma = Words.sort(alphabet)
    {delta, seen} = explore([start], MapSet.new([start]), %{}, sigma, step)

    %__MODULE__{
      states: seen,
      alphabet: MapSet.new(sigma),
      delta: delta,
      start: start,
      accept: seen |> Enum.filter(accept?) |> MapSet.new()
    }
  end

  defp explore([], seen, delta, _sigma, _step), do: {delta, seen}

  defp explore([q | rest], seen, delta, sigma, step) do
    row = Map.new(sigma, &{&1, step.(q, &1)})
    fresh = row |> Map.values() |> Enum.uniq() |> Enum.reject(&MapSet.member?(seen, &1))
    explore(rest ++ fresh, Enum.into(fresh, seen), Map.put(delta, q, row), sigma, step)
  end

  # ---------------------------------------------------------------------------
  # Computation (p. 40)
  # ---------------------------------------------------------------------------

  @doc "δ(q, a)."
  @spec step(t, state, String.t()) :: state
  def step(%__MODULE__{delta: delta}, q, a) do
    case delta do
      %{^q => %{^a => r}} -> r
      _ -> raise ArgumentError, "symbol #{inspect(a)} is not in Σ"
    end
  end

  @doc "The extended transition function δ*(q, w)."
  @spec step_word(t, state, String.t()) :: state
  def step_word(m, q, w), do: w |> Words.symbols() |> Enum.reduce(q, &step(m, &2, &1))

  @doc "The sequence of states r0, r1, …, rn the machine goes through on `w`."
  @spec run(t, String.t()) :: [state]
  def run(m, w) do
    w
    |> Words.symbols()
    |> Enum.scan(m.start, &step(m, &2, &1))
    |> then(&[m.start | &1])
  end

  @doc "Does `m` accept `w`?"
  @spec accepts?(t, String.t()) :: boolean
  def accepts?(m, w), do: MapSet.member?(m.accept, step_word(m, m.start, w))

  @doc "The number of states |Q|."
  @spec size(t) :: non_neg_integer
  def size(m), do: MapSet.size(m.states)

  # ---------------------------------------------------------------------------
  # Closure constructions
  # ---------------------------------------------------------------------------

  @doc "Swap accept and non-accept states: recognises the complement (Ex. 1.14a)."
  @spec complement(t) :: t
  def complement(m), do: %{m | accept: MapSet.difference(m.states, m.accept)}

  @doc """
  The product construction of footnote 3 (p. 46) / Theorem 1.25.

  Q = Q1 × Q2, δ((r1, r2), a) = (δ1(r1, a), δ2(r2, a)), start (q1, q2), and
  (r1, r2) is accepting iff `combine.(r1 ∈ F1, r2 ∈ F2)`.  The full Cartesian
  product is built — exactly as the textbook does — even if some pairs are
  unreachable.
  """
  @spec product(t, t, (boolean, boolean -> boolean)) :: t
  def product(m1, m2, combine) do
    unless MapSet.equal?(m1.alphabet, m2.alphabet),
      do: raise(ArgumentError, "product construction needs a common alphabet")

    states = for r1 <- m1.states, r2 <- m2.states, into: MapSet.new(), do: {r1, r2}

    delta =
      Map.new(states, fn {r1, r2} = r ->
        {r, Map.new(m1.alphabet, &{&1, {step(m1, r1, &1), step(m2, r2, &1)}})}
      end)

    accept =
      states
      |> Enum.filter(fn {r1, r2} ->
        combine.(MapSet.member?(m1.accept, r1), MapSet.member?(m2.accept, r2))
      end)
      |> MapSet.new()

    %__MODULE__{
      states: states,
      alphabet: m1.alphabet,
      delta: delta,
      start: {m1.start, m2.start},
      accept: accept
    }
  end

  @doc "L(m1) ∩ L(m2) by the product construction."
  def intersection(m1, m2), do: product(m1, m2, &(&1 and &2))

  @doc "L(m1) ∪ L(m2) by the product construction."
  def union(m1, m2), do: product(m1, m2, &(&1 or &2))

  @doc "L(m1) \\ L(m2)."
  def difference(m1, m2), do: product(m1, m2, &(&1 and not &2))

  @doc "L(m1) △ L(m2): the words on which the two machines disagree."
  def symmetric_difference(m1, m2), do: product(m1, m2, &(&1 != &2))

  @doc "View the DFA as an NFA (every DFA is an NFA)."
  @spec to_nfa(t) :: NFA.t()
  def to_nfa(m) do
    delta =
      Map.new(m.delta, fn {q, row} -> {q, Map.new(row, fn {a, r} -> {a, MapSet.new([r])} end)} end)

    %NFA{states: m.states, alphabet: m.alphabet, delta: delta, start: m.start, accept: m.accept}
  end

  # ---------------------------------------------------------------------------
  # Analysis
  # ---------------------------------------------------------------------------

  @doc "States reachable from the start state, in breadth-first order."
  @spec reachable_states(t) :: [state]
  def reachable_states(m) do
    sigma = Words.sort(m.alphabet)
    bfs([m.start], MapSet.new([m.start]), [m.start], fn q -> Enum.map(sigma, &step(m, q, &1)) end)
  end

  defp bfs([], _seen, order, _next), do: Enum.reverse(order)

  defp bfs([q | queue], seen, order, next) do
    fresh = q |> next.() |> Enum.uniq() |> Enum.reject(&MapSet.member?(seen, &1))
    bfs(queue ++ fresh, Enum.into(fresh, seen), Enum.reverse(fresh, order), next)
  end

  @doc "Drop unreachable states."
  @spec trim(t) :: t
  def trim(m) do
    keep = MapSet.new(reachable_states(m))

    %{
      m
      | states: keep,
        delta: Map.take(m.delta, MapSet.to_list(keep)),
        accept: MapSet.intersection(m.accept, keep)
    }
  end

  @doc """
  A shortest accepted word (shortlex-least among the shortest), or `nil` if
  L(m) = ∅.
  """
  @spec shortest_word(t) :: String.t() | nil
  def shortest_word(m) do
    sigma = Words.sort(m.alphabet)
    search([{m.start, ""}], MapSet.new([m.start]), m, sigma)
  end

  defp search([], _seen, _m, _sigma), do: nil

  defp search([{q, w} | queue], seen, m, sigma) do
    if MapSet.member?(m.accept, q) do
      w
    else
      {queue, seen} =
        Enum.reduce(sigma, {queue, seen}, fn a, {queue, seen} ->
          r = step(m, q, a)

          if MapSet.member?(seen, r),
            do: {queue, seen},
            else: {queue ++ [{r, w <> a}], MapSet.put(seen, r)}
        end)

      search(queue, seen, m, sigma)
    end
  end

  @doc "Is L(m) = ∅?"
  @spec empty?(t) :: boolean
  def empty?(m), do: shortest_word(m) == nil

  @doc """
  `:equal` if L(m1) = L(m2), otherwise `{:differ, w}` where `w` is a shortest
  word on which they disagree.
  """
  @spec compare(t, t) :: :equal | {:differ, String.t()}
  def compare(m1, m2) do
    case shortest_word(symmetric_difference(m1, m2)) do
      nil -> :equal
      w -> {:differ, w}
    end
  end

  @doc "Do the two DFAs recognise the same language?"
  @spec equivalent?(t, t) :: boolean
  def equivalent?(m1, m2), do: compare(m1, m2) == :equal

  @doc "Is L(m1) ⊆ L(m2)?"
  @spec subset?(t, t) :: boolean
  def subset?(m1, m2), do: empty?(difference(m1, m2))

  @doc """
  The minimal DFA for L(m) (Moore's partition refinement, cf. Problem 1.52).

  Unreachable states are removed and equivalent states merged. The result is
  relabelled with integers `0, 1, …` in breadth-first order from the start.
  """
  @spec minimize(t) :: t
  def minimize(m) do
    m = trim(m)
    sigma = Words.sort(m.alphabet)

    initial =
      Map.new(m.states, fn q -> {q, if(MapSet.member?(m.accept, q), do: 1, else: 0)} end)

    block = refine(m, sigma, initial)

    delta =
      Enum.reduce(m.states, %{}, fn q, acc ->
        Map.put_new(acc, block[q], Map.new(sigma, &{&1, block[step(m, q, &1)]}))
      end)

    %__MODULE__{
      states: MapSet.new(Map.values(block)),
      alphabet: m.alphabet,
      delta: delta,
      start: block[m.start],
      accept: MapSet.new(m.accept, &block[&1])
    }
    |> relabel()
  end

  defp refine(m, sigma, block) do
    signature = fn q -> {block[q], Enum.map(sigma, &block[step(m, q, &1)])} end
    ids = m.states |> Enum.map(signature) |> Enum.uniq() |> Enum.with_index() |> Map.new()
    next = Map.new(m.states, &{&1, ids[signature.(&1)]})

    if map_size(ids) == block |> Map.values() |> Enum.uniq() |> length(),
      do: next,
      else: refine(m, sigma, next)
  end

  @doc """
  Rename states to `0, 1, …` (or through `name.(index)`) in breadth-first
  order from the start; unreachable states are numbered last.
  """
  @spec relabel(t, (non_neg_integer -> term)) :: t
  def relabel(m, name \\ & &1) do
    reach = reachable_states(m)
    order = reach ++ Enum.sort(Enum.reject(m.states, &(&1 in reach)))
    ren = order |> Enum.with_index() |> Map.new(fn {q, i} -> {q, name.(i)} end)

    %__MODULE__{
      states: MapSet.new(order, &ren[&1]),
      alphabet: m.alphabet,
      delta:
        Map.new(m.delta, fn {q, row} -> {ren[q], Map.new(row, fn {a, r} -> {a, ren[r]} end)} end),
      start: ren[m.start],
      accept: MapSet.new(m.accept, &ren[&1])
    }
  end

  @doc """
  The transition table of δ as text, start state marked `→` and accept
  states `*` — the "formal description" format of Exercise 1.2.
  """
  @spec table(t) :: String.t()
  def table(m) do
    sigma = Words.sort(m.alphabet)
    rows = reachable_states(m) ++ Enum.sort(Enum.reject(m.states, &(&1 in reachable_states(m))))
    show = &FormalLanguage.Show.state/1

    lines =
      for q <- rows do
        mark = if(q == m.start, do: "→", else: " ") <> if(q in m.accept, do: "*", else: " ")
        [mark <> show.(q) | Enum.map(sigma, &show.(step(m, q, &1)))]
      end

    FormalLanguage.Show.grid([["  δ" | sigma] | lines])
  end
end
