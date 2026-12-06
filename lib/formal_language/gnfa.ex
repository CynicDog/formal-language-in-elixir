defmodule FormalLanguage.GNFA do
  @moduledoc """
  Generalized NFAs and the state-elimination procedure of Lemma 1.60.

  A GNFA (Definition 1.64) is a 5-tuple `(Q, Σ, δ, q_start, q_accept)` with
  δ : (Q − {q_accept}) × (Q − {q_start}) → R, i.e. every arrow is labelled by
  a regular expression. Here `edges` maps `{qi, qj}` to that expression;
  a missing pair means ∅.

  `CONVERT(G)` from the proof:

    1. If G has two states, return the label R(q_start, q_accept).
    2. Otherwise pick q_rip ∉ {q_start, q_accept} and, for every
       qi ∈ Q' − {q_accept} and qj ∈ Q' − {q_start}, relabel
       `δ'(qi, qj) = (R1)(R2)*(R3) ∪ (R4)` with
       R1 = δ(qi, q_rip), R2 = δ(q_rip, q_rip), R3 = δ(q_rip, qj), R4 = δ(qi, qj).
    3. Return CONVERT(G').

  The labels are built with the simplifying constructors of
  `FormalLanguage.RegExp` (∅ ∪ R = R, εR = R, ∅R = ∅, ∅* = ε, …), which keeps
  the result readable without changing its language.
  """

  alias FormalLanguage.{DFA, RegExp, Words}

  @enforce_keys [:states, :edges]
  defstruct [:states, :edges, start: :start, accept: :accept]

  @type t :: %__MODULE__{states: [term], edges: %{{term, term} => RegExp.t()}}

  @doc """
  Turn a DFA into a GNFA: add a new start state with an ε-arrow to the old
  start, a new accept state with ε-arrows from the old accept states, and
  merge parallel arrows into unions (missing arrows are ∅).
  """
  @spec from_dfa(DFA.t()) :: t
  def from_dfa(%DFA{} = m) do
    inner =
      for q <- m.states, a <- Words.sort(m.alphabet), reduce: %{} do
        acc ->
          key = {q, DFA.step(m, q, a)}
          Map.update(acc, key, {:sym, a}, &RegExp.union(&1, {:sym, a}))
      end

    edges =
      Enum.reduce(m.accept, Map.put(inner, {:start, m.start}, :eps), fn f, acc ->
        Map.put(acc, {f, :accept}, :eps)
      end)

    %__MODULE__{states: [:start | sort_states(m.states)] ++ [:accept], edges: edges}
  end

  defp sort_states(states), do: Enum.sort(states)

  @doc "The label of the arrow qi → qj (∅ if absent)."
  @spec label(t, term, term) :: RegExp.t()
  def label(g, qi, qj), do: Map.get(g.edges, {qi, qj}, :empty)

  @doc "Remove `q_rip`, repairing every other arrow (step 2 of CONVERT)."
  @spec rip(t, term) :: t
  def rip(%__MODULE__{} = g, q_rip) when q_rip not in [:start, :accept] do
    rest = List.delete(g.states, q_rip)
    r2_star = RegExp.star(label(g, q_rip, q_rip))

    edges =
      for qi <- rest, qi != :accept, qj <- rest, qj != :start, into: %{} do
        r1 = label(g, qi, q_rip)
        r3 = label(g, q_rip, qj)
        r4 = label(g, qi, qj)
        {{qi, qj}, RegExp.union(RegExp.concat(RegExp.concat(r1, r2_star), r3), r4)}
      end

    %__MODULE__{g | states: rest, edges: Map.reject(edges, fn {_, r} -> r == :empty end)}
  end

  @doc """
  Every intermediate GNFA, starting from `from_dfa(m)` and ripping states in
  `order` (default: the DFA's states in sorted order).
  """
  @spec steps(DFA.t(), [term] | nil) :: [{term | nil, t}]
  def steps(m, order \\ nil) do
    order = order || sort_states(m.states)

    Enum.scan(order, {nil, from_dfa(m)}, fn q, {_, g} -> {q, rip(g, q)} end)
    |> then(&[{nil, from_dfa(m)} | &1])
  end

  @doc "Lemma 1.60: a regular expression equivalent to the DFA."
  @spec to_regex(DFA.t(), [term] | nil) :: RegExp.t()
  def to_regex(m, order \\ nil) do
    {_, g} = m |> steps(order) |> List.last()
    label(g, :start, :accept)
  end
end
