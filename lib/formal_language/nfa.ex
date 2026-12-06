defmodule FormalLanguage.NFA do
  @moduledoc """
  Nondeterministic finite automata — Definition 1.37.

  An NFA is a 5-tuple `(Q, Σ, δ, q0, F)` with δ : Q × Σ_ε → P(Q). Here
  δ is stored as `%{q => %{a => MapSet}}`, where `a` is a symbol or the atom
  `:eps` for ε. Missing entries mean ∅.

      iex> alias FormalLanguage.NFA
      iex> n = NFA.new(start: 1, accept: [3],
      ...>   delta: %{1 => %{["0", "1"] => [1], "1" => [2]}, 2 => %{"0" => [3]}})
      iex> NFA.accepts?(n, "0110")
      true
      iex> NFA.accepts?(n, "0101")
      false

  The regular operations are implemented exactly as in the proofs of
  Theorems 1.45 (union), 1.47 (concatenation) and 1.49 (star), and `to_dfa/2`
  is the subset construction of Theorem 1.39.

  The combining constructions need disjoint state sets, so they *tag* states:
  the states of the first machine become `{1, q}`, those of the second
  `{2, q}`, and fresh states get atom names. `relabel/2` gives tidy names.
  """

  alias FormalLanguage.{DFA, Words}

  @enforce_keys [:states, :alphabet, :delta, :start, :accept]
  defstruct @enforce_keys

  @type state :: term
  @type t :: %__MODULE__{
          states: MapSet.t(state),
          alphabet: MapSet.t(String.t()),
          delta: %{state => %{(String.t() | :eps) => MapSet.t(state)}},
          start: state,
          accept: MapSet.t(state)
        }

  @doc """
  Builds an NFA. Rows map a symbol (or list of symbols, or `:eps`) to a list
  of target states. Options as in `FormalLanguage.DFA.new/1`; additionally
  `:states` lets you add states that have no transitions at all.
  """
  @spec new(keyword) :: t
  def new(opts) do
    delta =
      opts
      |> Keyword.fetch!(:delta)
      |> Map.new(fn {q, row} -> {q, expand_row(row)} end)

    alphabet =
      MapSet.new(
        opts[:alphabet] ||
          Enum.flat_map(delta, fn {_, row} -> row |> Map.keys() |> List.delete(:eps) end)
      )

    start = Keyword.fetch!(opts, :start)
    accept = MapSet.new(Keyword.fetch!(opts, :accept))

    states =
      MapSet.new(
        (opts[:states] || []) ++
          Enum.flat_map(delta, fn {q, row} -> [q | Enum.flat_map(row, fn {_, rs} -> rs end)] end) ++
          [start | MapSet.to_list(accept)]
      )

    %__MODULE__{states: states, alphabet: alphabet, delta: delta, start: start, accept: accept}
  end

  defp expand_row(row) do
    Enum.reduce(row, %{}, fn {key, targets}, acc ->
      key
      |> List.wrap()
      |> Enum.reduce(acc, fn a, acc ->
        Map.update(acc, a, MapSet.new(targets), &MapSet.union(&1, MapSet.new(targets)))
      end)
    end)
  end

  # ---------------------------------------------------------------------------
  # Computation
  # ---------------------------------------------------------------------------

  @doc "δ(q, a) for a ∈ Σ_ε."
  @spec targets(t, state, String.t() | :eps) :: MapSet.t(state)
  def targets(n, q, a), do: get_in(n.delta, [q, a]) || MapSet.new()

  @doc "E(R): the states reachable from R along zero or more ε-arrows."
  @spec closure(t, Enumerable.t()) :: MapSet.t(state)
  def closure(n, states), do: grow(n, Enum.to_list(states), MapSet.new(states))

  defp grow(_n, [], seen), do: seen

  defp grow(n, [q | rest], seen) do
    fresh = n |> targets(q, :eps) |> Enum.reject(&MapSet.member?(seen, &1))
    grow(n, fresh ++ rest, Enum.into(fresh, seen))
  end

  @doc "One step of the parallel simulation: E(⋃_{r∈R} δ(r, a))."
  @spec step_set(t, MapSet.t(state), String.t()) :: MapSet.t(state)
  def step_set(n, set, a) do
    closure(n, Enum.flat_map(set, &MapSet.to_list(targets(n, &1, a))))
  end

  @doc "The sets of states the NFA is in before and after each symbol of `w`."
  @spec run(t, String.t()) :: [MapSet.t(state)]
  def run(n, w) do
    start = closure(n, [n.start])
    w |> Words.symbols() |> Enum.scan(start, &step_set(n, &2, &1)) |> then(&[start | &1])
  end

  @doc "Does some branch of the computation end in an accept state?"
  @spec accepts?(t, String.t()) :: boolean
  def accepts?(n, w) do
    final = List.last(run(n, w))
    not MapSet.disjoint?(final, n.accept)
  end

  @doc "|Q|."
  @spec size(t) :: non_neg_integer
  def size(n), do: MapSet.size(n.states)

  @doc "Every transition as `{from, symbol_or_eps, to}`."
  @spec transitions(t) :: [{state, String.t() | :eps, state}]
  def transitions(n) do
    for {q, row} <- n.delta, {a, rs} <- row, r <- rs, do: {q, a, r}
  end

  # ---------------------------------------------------------------------------
  # Regular operations: Theorems 1.45, 1.47, 1.49
  # ---------------------------------------------------------------------------

  @doc """
  Theorem 1.45 — union. A new start state `:s` with ε-arrows to the start
  states of N1 and N2; F = F1 ∪ F2.
  """
  @spec union(t, t) :: t
  def union(n1, n2) do
    {t1, t2} = {tag(n1, 1), tag(n2, 2)}

    %__MODULE__{
      states: t1.states |> MapSet.union(t2.states) |> MapSet.put(:s),
      alphabet: MapSet.union(n1.alphabet, n2.alphabet),
      delta:
        t1.delta
        |> Map.merge(t2.delta)
        |> Map.put(:s, %{eps: MapSet.new([t1.start, t2.start])}),
      start: :s,
      accept: MapSet.union(t1.accept, t2.accept)
    }
  end

  @doc """
  Theorem 1.47 — concatenation. Start at q1, keep F2, and add an ε-arrow
  from every accept state of N1 to the start state of N2.
  """
  @spec concat(t, t) :: t
  def concat(n1, n2) do
    {t1, t2} = {tag(n1, 1), tag(n2, 2)}

    t1_delta =
      Enum.reduce(t1.accept, t1.delta, fn f, delta -> add_arrow(delta, f, :eps, t2.start) end)

    %__MODULE__{
      states: MapSet.union(t1.states, t2.states),
      alphabet: MapSet.union(n1.alphabet, n2.alphabet),
      delta: Map.merge(t1_delta, t2.delta),
      start: t1.start,
      accept: t2.accept
    }
  end

  @doc """
  Theorem 1.49 — star. A new accepting start state `:s` with an ε-arrow to
  the old start, and ε-arrows from every old accept state back to the old
  start.
  """
  @spec star(t) :: t
  def star(n) do
    t = tag(n, 1)

    delta =
      t.accept
      |> Enum.reduce(t.delta, fn f, delta -> add_arrow(delta, f, :eps, t.start) end)
      |> add_arrow(:s, :eps, t.start)

    %__MODULE__{
      states: MapSet.put(t.states, :s),
      alphabet: n.alphabet,
      delta: delta,
      start: :s,
      accept: MapSet.put(t.accept, :s)
    }
  end

  @doc "Add the arrow q --a--> r to a transition map."
  def add_arrow(delta, q, a, r) do
    Map.update(delta, q, %{a => MapSet.new([r])}, fn row ->
      Map.update(row, a, MapSet.new([r]), &MapSet.put(&1, r))
    end)
  end

  @doc "Rename every state q to `{tag, q}`."
  @spec tag(t, term) :: t
  def tag(n, tag), do: rename(n, &{tag, &1})

  @doc "Rename states through an injective function."
  @spec rename(t, (state -> state)) :: t
  def rename(n, f) do
    %__MODULE__{
      states: MapSet.new(n.states, f),
      alphabet: n.alphabet,
      delta:
        Map.new(n.delta, fn {q, row} ->
          {f.(q), Map.new(row, fn {a, rs} -> {a, MapSet.new(rs, f)} end)}
        end),
      start: f.(n.start),
      accept: MapSet.new(n.accept, f)
    }
  end

  @doc """
  Rename states to `name.(0), name.(1), …` in breadth-first order from the
  start state (default: `q0, q1, …` as strings).
  """
  @spec relabel(t, (non_neg_integer -> state)) :: t
  def relabel(n, name \\ &"q#{&1}") do
    sigma = [:eps | Words.sort(n.alphabet)]
    reach = bfs([n.start], [n.start], n, sigma)
    order = reach ++ (n.states |> Enum.reject(&(&1 in reach)) |> Enum.sort())
    ren = order |> Enum.with_index() |> Map.new(fn {q, i} -> {q, name.(i)} end)
    rename(n, &Map.fetch!(ren, &1))
  end

  defp bfs([], order, _n, _sigma), do: Enum.reverse(order)

  defp bfs([q | queue], order, n, sigma) do
    fresh =
      sigma
      |> Enum.flat_map(&(n |> targets(q, &1) |> Enum.sort()))
      |> Enum.uniq()
      |> Enum.reject(&(&1 in order))

    bfs(queue ++ fresh, Enum.reverse(fresh, order), n, sigma)
  end

  # ---------------------------------------------------------------------------
  # Theorem 1.39 — subset construction
  # ---------------------------------------------------------------------------

  @doc """
  Theorem 1.39: an equivalent DFA whose states are *sets* of NFA states.

    * start state E({q0})
    * δ'(R, a) = E(⋃_{r∈R} δ(r, a))
    * R is accepting iff it contains an accept state of N

  By default only the subsets reachable from the start are built (as in
  Exercise 1.17b). Pass `full: true` for the whole power set P(Q), which is
  what the proof literally constructs.
  """
  @spec to_dfa(t, keyword) :: DFA.t()
  def to_dfa(n, opts \\ []) do
    sigma = Words.sort(n.alphabet)
    start = closure(n, [n.start])
    accept? = &(not MapSet.disjoint?(&1, n.accept))

    if opts[:full] do
      subsets = power_set(Enum.sort(n.states))

      %DFA{
        states: MapSet.new(subsets),
        alphabet: MapSet.new(sigma),
        delta: Map.new(subsets, fn r -> {r, Map.new(sigma, &{&1, step_set(n, r, &1)})} end),
        start: start,
        accept: subsets |> Enum.filter(accept?) |> MapSet.new()
      }
    else
      DFA.from_step(start, sigma, &step_set(n, &1, &2), accept?)
    end
  end

  defp power_set([]), do: [MapSet.new()]

  defp power_set([x | xs]) do
    rest = power_set(xs)
    rest ++ Enum.map(rest, &MapSet.put(&1, x))
  end

  @doc "Do the two NFAs recognise the same language? (via subset construction)"
  @spec equivalent?(t, t) :: boolean
  def equivalent?(n1, n2), do: DFA.equivalent?(to_dfa(n1), to_dfa(n2))
end
